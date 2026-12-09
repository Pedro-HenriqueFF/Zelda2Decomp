//! Screen-record staging port: the `$C4CB` setup chain that turns a
//! ROM screen record into the four SRAM tile buffers at `$6000`
//! (`$6000/$60D0/$61A0/$6270`, each `$D0` bytes: 16 cols × 12 tile
//! rows + 1 attribute row), written into a caller SRAM image
//! (offset 0 = `$6000`).
//!
//! Ported routines (bank 7 unless noted, disassembly-verified):
//! - `$C755` main interpreter: record bytes accumulate `$010A`; each
//!   placement (`$C82B`) expands a `$0731` tile pattern from table
//!   `$C735` through the bank1 `$81A3` lookup table into the buffer
//!   selected by `$C947` (`$6000 + ($0717&3)*$D0`).
//! - `$C89D` overlay interpreter: byte pairs (cmd, param); `$C912`
//!   dispatch (param hi-nibble via bank1 `$80EE`, table at `$8107`)
//!   to bank1 handlers `$81F3/$8201/$821D/$8217`; `$C927` dispatch
//!   (param < $10 via bank1 `$812F`, table at `$8133`) to `$8340`.
//! - Primitives `$DEE7` (horizontal write + buffer wrap), `$DF56`
//!   (vertical write; A afterwards = y+$10, which `$821D` stores to
//!   `$0730`), `$DF4C` (cmd += $10), `$C944/$C947` buffer select,
//!   `$8247` (bank1) tile setup from `$81B7/$81D5` tables by
//!   `rec[1]` carry.
//!
//! Provenance: tables/record below are ROM bytes at the bank
//! addresses in comments (record: bank1 `$8CB5`, traced live in the
//! z2-nes reference with bank=1 at `$C755` entry — not bank5).
//! Validated by Python simulation reproducing all 832 buffer bytes
//! of the z2-nes probe dump (frames 590/600/650) and then by the
//! unit-test digest in this module.
//!
//! Scope limits (errors returned instead of guessing):
//! - `$0707 != 0` dispatch modes unsupported (helper `$81A3` is the
//!   `$0707`=0 target; other screen types use other bank1 helpers).
//! - `$C912/$C927` targets other than `$81F3/$8201/$821D/$8217/$8340`.
//! - `$C9A5` object-spawn side effects (param == $0F) not modelled:
//!   it writes no buffer bytes; its extra record byte is consumed.
//! - `record` must include the few bytes past `$072E` that hardware
//!   reads on backtrack/E0 paths (pass a window, e.g. length+8).

use core::fmt;

/// Bytes of the four `$6000` buffers (`$6000..$6340`).
pub const BUFFER_IMAGE_LEN: usize = 0x340;
const BUF_BASE: [usize; 4] = [0x000, 0x0D0, 0x1A0, 0x270];

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum StagingError {
    RecordTooShort,
    UnsupportedMode(u8),
    UnsupportedDispatch(u16),
    SramOutOfRange,
    MalformedRecord,
}

impl fmt::Display for StagingError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::RecordTooShort => write!(f, "record window too short"),
            Self::UnsupportedMode(m) => write!(f, "unsupported $0707 mode {m}"),
            Self::UnsupportedDispatch(t) => write!(f, "unsupported dispatch target {t:#06x}"),
            Self::SramOutOfRange => write!(f, "staging write outside SRAM image"),
            Self::MalformedRecord => write!(f, "record did not terminate"),
        }
    }
}

impl std::error::Error for StagingError {}

type Result<T> = core::result::Result<T, StagingError>;

struct Stager<'a> {
    rec: &'a [u8],
    sram: &'a mut [u8],
}

impl Stager<'_> {
    fn rec_at(&self, y: u8) -> Result<u8> {
        self.rec
            .get(usize::from(y))
            .copied()
            .ok_or(StagingError::RecordTooShort)
    }

    fn put(&mut self, idx: usize, val: u8) -> Result<()> {
        self.sram
            .get_mut(idx)
            .map(|slot| *slot = val)
            .ok_or(StagingError::SramOutOfRange)
    }

    fn get(&self, idx: usize) -> Result<u8> {
        self.sram
            .get(idx)
            .copied()
            .ok_or(StagingError::SramOutOfRange)
    }

    /// `$C988`: if cmd hi == $E0, `$010A = (cmd&3)<<4`, y += 2,
    /// cmd = rec[y]. Returns (a010a, cmd, y).
    fn c988(&self, cmd: u8, a010a: u8, y: u8) -> Result<(u8, u8, u8)> {
        if cmd & 0xF0 == 0xE0 {
            let y = y.wrapping_add(2);
            Ok((((cmd & 0x03) << 4), self.rec_at(y)?, y))
        } else {
            Ok((a010a, cmd, y))
        }
    }

    /// `$DEE7`: write val at (e,y); y += 1; on column wrap
    /// (y&$F == 0) e += $D0 and y = cmd&$F0.
    fn dee7(&mut self, e: usize, y: u8, cmd: u8, val: u8) -> Result<(usize, u8)> {
        self.put(e + usize::from(y), val)?;
        let y = y.wrapping_add(1);
        if y & 0x0F != 0 {
            Ok((e, y))
        } else {
            Ok((e + 0xD0, cmd & 0xF0))
        }
    }

    /// `$DF56`: write val at (e,y); returns y+$10 (also the A value
    /// afterwards, which `$821D` stores into `$0730`).
    fn df56(&mut self, e: usize, y: u8, val: u8) -> Result<u8> {
        self.put(e + usize::from(y), val)?;
        Ok(y.wrapping_add(0x10))
    }

    /// `$C82B` tile placement: expand tile_type pattern from `$C735`
    /// via the lookup table at `look_off` into buffer `frame&3`.
    fn place(
        &mut self,
        frame: u8,
        col: u8,
        tile_type: u8,
        flag486: u8,
        look_off: usize,
        attr: u8,
    ) -> Result<()> {
        let mut y = tile_type.wrapping_mul(2);
        let mut a0 = col;
        let (mut mask, mut cnt): (u8, i32) = if flag486 != 0 {
            a0 |= 0x20;
            (0x38, 3)
        } else {
            (0xE0, 5)
        };
        let base = BUF_BASE[usize::from(frame & 3)];
        loop {
            let bits = C735
                .get(usize::from(y))
                .copied()
                .ok_or(StagingError::MalformedRecord)?;
            let idx = usize::from((bits & mask) >> cnt);
            let tile = LOOK_REGION
                .get(look_off + idx)
                .copied()
                .ok_or(StagingError::MalformedRecord)?;
            if tile != 0x40 {
                if tile == 0x42 {
                    if self.get(base + usize::from(a0))? == 0x40 {
                        self.put(base + usize::from(a0), tile)?;
                    }
                } else {
                    self.put(base + usize::from(a0), tile)?;
                }
            }
            a0 = a0.wrapping_add(0x10);
            mask >>= 1;
            cnt -= 1;
            if cnt >= 0 {
                continue;
            }
            y = y.wrapping_add(1);
            if y & 1 == 1 {
                mask = 0xE0;
                cnt = 5;
                continue;
            }
            self.put(base + usize::from(a0), attr)?;
            return Ok(());
        }
    }

    /// `$C755` main interpreter phase.
    fn phase755(&mut self) -> Result<()> {
        let len = self.rec_at(0)?;
        let b2 = self.rec_at(2)?;
        let mut a010a: u8 = 0;
        let mut b010b: u8 = 0;
        let mut tile_type = b2 & 0x0F;
        let mut flag486 = b2 & 0x80;
        // bank1 $81A3 helper: $0C = $8100|LOOK_BASES[$010C], attr = look[8].
        let mode010c = (b2 & 0x70) >> 4;
        let base_lo = LOOK_BASES
            .get(usize::from(mode010c))
            .copied()
            .ok_or(StagingError::MalformedRecord)?;
        let look_off = usize::from(base_lo.wrapping_sub(0x53));
        let attr = LOOK_REGION
            .get(look_off + 8)
            .copied()
            .ok_or(StagingError::MalformedRecord)?;

        #[derive(PartialEq)]
        enum Pc {
            Reload,
            LoadCmd,
            Compare,
            EqCmd,
            Skip,
            Place,
        }
        let mut pc = Pc::Reload;
        let mut y: u8 = 4;
        let mut y_stored: u8 = 4;
        let mut cmd: u8 = 0;
        for _ in 0..100_000 {
            match pc {
                Pc::Reload => {
                    y = y_stored;
                    pc = Pc::LoadCmd;
                }
                Pc::LoadCmd => {
                    cmd = self.rec_at(y)?;
                    let (na, nc, ny) = self.c988(cmd, a010a, y)?;
                    a010a = na;
                    cmd = nc;
                    y = ny;
                    a010a = a010a.wrapping_add(cmd & 0x0F);
                    cmd = (cmd & 0xF0) | (a010a & 0x0F);
                    pc = Pc::Compare;
                }
                Pc::Compare => {
                    pc = if a010a == b010b {
                        Pc::EqCmd
                    } else if (a010a.wrapping_sub(b010b) as i8) >= 0 {
                        Pc::Place
                    } else {
                        Pc::Skip
                    };
                }
                Pc::EqCmd => {
                    if cmd & 0xF0 == 0xD0 {
                        y = y.wrapping_add(1);
                        let nxt = self.rec_at(y)?;
                        tile_type = nxt & 0x0F;
                        flag486 = nxt & 0x80;
                        y = y.wrapping_add(1);
                    } else if y < len {
                        y = y.wrapping_add(1);
                        if self.rec_at(y)? == 0x0F {
                            y = y.wrapping_add(1);
                        }
                        y = y.wrapping_add(1);
                    }
                    pc = Pc::Place;
                }
                Pc::Skip => {
                    y = y.wrapping_add(1);
                    if self.rec_at(y)? == 0x0F {
                        y = y.wrapping_add(1);
                    }
                    y = y.wrapping_add(1);
                    if y < len {
                        pc = Pc::LoadCmd;
                    } else {
                        y = y.wrapping_sub(1);
                        if self.rec_at(y)? == 0x0F {
                            y = y.wrapping_sub(1);
                        }
                        y = y.wrapping_sub(1);
                        pc = Pc::Place;
                    }
                }
                Pc::Place => {
                    y_stored = y;
                    self.place(b010b >> 4, b010b & 0x0F, tile_type, flag486, look_off, attr)?;
                    b010b = b010b.wrapping_add(1);
                    if b010b == 0x40 {
                        return Ok(());
                    }
                    pc = if (a010a.wrapping_sub(b010b) as i8) >= 0 {
                        Pc::Compare
                    } else {
                        Pc::Reload
                    };
                }
            }
        }
        Err(StagingError::MalformedRecord)
    }

    /// bank1 `$8247`: tile pair ($0112, $00) from `$81B7/$81D5`
    /// tables (index = x*2), selected by carry of `rec[1]<<1`.
    fn setup8247(&self, x: u8) -> (u8, u8) {
        let x2 = usize::from(x.wrapping_mul(2));
        let carry = self.rec.get(1).copied().unwrap_or(0) >> 7;
        let lo_base = if carry != 0 { 0x1E } else { 0x00 };
        let take = SETUP_TABLES.get(lo_base + x2).copied().unwrap_or(0);
        let second = SETUP_TABLES.get(lo_base + x2 + 1).copied().unwrap_or(0);
        (take, second)
    }

    fn loop_dee7(&mut self, param: u8, cmd: u8, frame: u8, val: u8) -> Result<()> {
        let mut e = BUF_BASE[usize::from(frame & 3)];
        let mut y = cmd;
        for _ in 0..=u32::from(param & 0x0F) {
            let (ne, ny) = self.dee7(e, y, cmd, val)?;
            e = ne;
            y = ny;
        }
        Ok(())
    }

    fn loop_df56(&mut self, nibble: u8, start_y: u8, frame: u8, val: u8) -> Result<()> {
        let e = BUF_BASE[usize::from(frame & 3)];
        let mut y = start_y;
        for _ in 0..=u32::from(nibble) {
            y = self.df56(e, y, val)?;
        }
        Ok(())
    }

    /// `$C89D` overlay interpreter phase.
    fn phase89d(&mut self) -> Result<()> {
        let len = self.rec_at(0)?;
        let mut a010a: u8 = 0;
        let mut y: u8 = 4;
        for _ in 0..100_000 {
            let mut cmd = self.rec_at(y)?;
            let (na, nc, ny) = self.c988(cmd, a010a, y)?;
            a010a = na;
            cmd = nc;
            y = ny;
            y = y.wrapping_add(1);
            let param = self.rec_at(y)?;
            y = y.wrapping_add(1);
            let mut stored = y;
            a010a = a010a.wrapping_add(cmd & 0x0F);
            cmd = (cmd & 0xF0) | (a010a & 0x0F);
            let frame = a010a >> 4;
            if cmd & 0xF0 == 0xD0 {
                if stored == len {
                    return Ok(());
                }
                y = stored;
                continue;
            }
            if param & 0xF0 != 0 {
                let mut idx = (param >> 4).wrapping_sub(1);
                if cmd & 0xF0 == 0xF0 {
                    idx = idx.wrapping_add(15);
                }
                let off = usize::from(idx) * 2;
                let tgt_lo = DISPATCH_WINDOW
                    .get(off)
                    .copied()
                    .ok_or(StagingError::MalformedRecord)?;
                let tgt_hi = DISPATCH_WINDOW
                    .get(off + 1)
                    .copied()
                    .ok_or(StagingError::MalformedRecord)?;
                let target = u16::from_le_bytes([tgt_lo, tgt_hi]);
                match target {
                    0x8201 => {
                        let (take, _) = self.setup8247(idx);
                        self.loop_dee7(param, cmd, frame, take)?;
                    }
                    0x81F3 => {
                        let (take, second) = self.setup8247(idx);
                        self.loop_dee7(param, cmd, frame, take)?;
                        let cmd2 = cmd.wrapping_add(0x10);
                        self.loop_dee7(param, cmd2, frame, second)?;
                    }
                    0x821D => {
                        let (take, second) = self.setup8247(idx);
                        let e = BUF_BASE[usize::from(frame & 3)];
                        let y2 = self.df56(e, cmd, take)?;
                        let param2 = param.wrapping_sub(1);
                        self.loop_df56(param2 & 0x0F, y2, frame, second)?;
                    }
                    0x8217 => {
                        let (take, _) = self.setup8247(idx);
                        self.loop_df56(param & 0x0F, cmd, frame, take)?;
                    }
                    other => return Err(StagingError::UnsupportedDispatch(other)),
                }
            } else if param == 0x0F {
                // $C9A5: object staging (no buffer writes); consumes
                // one extra record byte via `inc $072F`.
                stored = stored.wrapping_add(1);
            } else {
                let off = 0x2C + usize::from(param) * 2;
                let tgt_lo = DISPATCH_WINDOW
                    .get(off)
                    .copied()
                    .ok_or(StagingError::MalformedRecord)?;
                let tgt_hi = DISPATCH_WINDOW
                    .get(off + 1)
                    .copied()
                    .ok_or(StagingError::MalformedRecord)?;
                let target = u16::from_le_bytes([tgt_lo, tgt_hi]);
                if target != 0x8340 {
                    return Err(StagingError::UnsupportedDispatch(target));
                }
                let e = BUF_BASE[usize::from(frame & 3)];
                self.put(e + usize::from(cmd), 0x4E)?;
                let y2 = cmd.wrapping_add(1);
                self.put(e + usize::from(y2), 0x4F)?;
            }
            y = stored;
            if y == len {
                return Ok(());
            }
        }
        Err(StagingError::MalformedRecord)
    }
}

/// Build the four `$6000` screen buffers for one screen record into
/// `sram` (offset 0 corresponds to CPU `$6000`; needs >= `$340`
/// bytes). `mode0707` is `$0707` (0 = overworld screens).
///
/// `$C4CB` prefix included: buffers are filled with `$40` (or `$42`
/// when `rec[2]&$70 == 0`) before interpretation, exactly as the
/// hardware setup does. Bytes past `$6340` in `sram` are untouched.
pub fn build_screen_buffers(record: &[u8], mode0707: u8, sram: &mut [u8]) -> Result<()> {
    if mode0707 != 0 {
        return Err(StagingError::UnsupportedMode(mode0707));
    }
    if record.len() < 4 || sram.len() < BUFFER_IMAGE_LEN {
        return Err(StagingError::RecordTooShort);
    }
    let fill = if record[2] & 0x70 != 0 { 0x40 } else { 0x42 };
    for slot in sram.iter_mut().take(BUFFER_IMAGE_LEN) {
        *slot = fill;
    }
    let mut stager = Stager { rec: record, sram };
    stager.phase755()?;
    stager.phase89d()
}

// ---- ROM tables (provenance: bank addresses in comments) ----

/// Bank7 `$C735` tile-pattern table (64 bytes; first 32 are patterns,
/// hardware reads past into following code for large tile types).
pub const C735: [u8; 64] = [
    0xc1, 0x83, 0xc1, 0x87, 0xc1, 0x8f, 0xc1, 0x9f, 0xc1, 0xbf, 0xc1, 0x7f, 0xc3, 0xff, 0xc7, 0xff,
    0xe0, 0x03, 0xf0, 0x03, 0xf8, 0x03, 0xfc, 0x03, 0xfe, 0x83, 0xff, 0xc3, 0xff, 0xe3, 0xff, 0xff,
    0xa9, 0x00, 0x8d, 0x0a, 0x01, 0x8d, 0x0b, 0x01, 0x8d, 0x17, 0x07, 0xa0, 0x02, 0xb1, 0xd4, 0x29,
    0x0f, 0x8d, 0x31, 0x07, 0xb1, 0xd4, 0x29, 0x80, 0x8d, 0x86, 0x04, 0xb1, 0xd4, 0x29, 0x70, 0x4a,
];

/// Bank1 `$8107..$8153`: `$80EE` dispatch words (offset 0) followed
/// by `$812F` dispatch words (offset $2C == $8133-$8107).
pub const DISPATCH_WINDOW: [u8; 76] = [
    0x00, 0x00, 0xf3, 0x81, 0xf3, 0x81, 0xf3, 0x81, 0x01, 0x82, 0x01, 0x82, 0x01, 0x82, 0x01, 0x82,
    0x01, 0x82, 0x01, 0x82, 0x01, 0x82, 0x01, 0x82, 0x17, 0x82, 0x1d, 0x82, 0x1d, 0x82, 0x1d, 0x82,
    0x8a, 0x82, 0x65, 0x82, 0xd5, 0x82, 0xba, 0x82, 0x8a, 0x20, 0x85, 0xd3, 0xf9, 0x82, 0xee, 0x82,
    0xf2, 0x82, 0xc8, 0x82, 0x13, 0x83, 0xc1, 0x82, 0x40, 0x83, 0x40, 0x83, 0x31, 0x83, 0x52, 0x83,
    0x58, 0x83, 0x58, 0x83, 0x58, 0x83, 0x58, 0x83, 0x58, 0x83, 0x58, 0x83,
];

/// Bank1 `$8153..$819B`: eight 9-byte tile lookup tables (8 tile
/// values + 1 attribute byte at +8), selected by `$010C`.
pub const LOOK_REGION: [u8; 72] = [
    0x42, 0x42, 0x54, 0x52, 0x42, 0x42, 0x55, 0x53, 0x53, 0x40, 0x40, 0x8d, 0x90, 0x40, 0x40, 0x8d,
    0x8c, 0x90, 0x40, 0x40, 0x40, 0x80, 0x40, 0x40, 0x40, 0x89, 0x89, 0x40, 0x40, 0x40, 0x87, 0x40,
    0x40, 0x40, 0x91, 0x91, 0x40, 0x40, 0x40, 0x8a, 0x40, 0x40, 0x40, 0x8f, 0x8f, 0x51, 0x51, 0x54,
    0x52, 0x51, 0x51, 0x55, 0x53, 0x53, 0x40, 0x40, 0x40, 0xc9, 0x40, 0x40, 0x8b, 0x8b, 0xc9, 0x40,
    0x40, 0x54, 0x52, 0x40, 0x40, 0x55, 0x53, 0x53,
];

/// Bank1 `$819B`: low bytes of the eight lookup-table bases
/// (`$8100 + entry`), indexed by `$010C` ($8153, $815C, ..., $8192).
pub const LOOK_BASES: [u8; 8] = [0x53, 0x5c, 0x65, 0x6e, 0x77, 0x80, 0x89, 0x92];

/// Bank1 `$81B7..$82D5`: `$8247` setup tables (`$81B7` carry-0 and
/// `$81D5` carry-1, overlapping word pairs).
pub const SETUP_TABLES: [u8; 286] = [
    0x40, 0x40, 0x8c, 0x8d, 0x8c, 0x8d, 0xc0, 0xc1, 0x8d, 0x8e, 0x61, 0x61, 0x40, 0x40, 0x81, 0x81,
    0x82, 0x82, 0x50, 0x50, 0x8b, 0x8b, 0x51, 0x51, 0x61, 0x61, 0x4c, 0x4b, 0x86, 0x85, 0x40, 0x40,
    0x52, 0x53, 0x53, 0x55, 0x4d, 0x5d, 0x54, 0x54, 0x61, 0x61, 0x60, 0x60, 0x81, 0x81, 0x82, 0x82,
    0x40, 0x40, 0x8b, 0x8b, 0x51, 0x51, 0x61, 0x61, 0x52, 0x53, 0x59, 0x5a, 0x20, 0x01, 0x82, 0xa5,
    0x00, 0x8d, 0x12, 0x01, 0x20, 0x4c, 0xdf, 0x4c, 0x04, 0x82, 0x20, 0x47, 0x82, 0xad, 0x31, 0x07,
    0x29, 0x0f, 0xaa, 0x20, 0x44, 0xc9, 0xad, 0x12, 0x01, 0x20, 0xe7, 0xde, 0xca, 0x10, 0xf7, 0x60,
    0x20, 0x47, 0x82, 0x4c, 0x34, 0x82, 0x20, 0x47, 0x82, 0x20, 0x44, 0xc9, 0xad, 0x12, 0x01, 0x20,
    0x56, 0xdf, 0x8d, 0x30, 0x07, 0xce, 0x31, 0x07, 0xa5, 0x00, 0x8d, 0x12, 0x01, 0xad, 0x31, 0x07,
    0x29, 0x0f, 0xaa, 0x20, 0x44, 0xc9, 0xad, 0x12, 0x01, 0x20, 0x56, 0xdf, 0xca, 0x10, 0xf7, 0x60,
    0x8a, 0x0a, 0xaa, 0xa0, 0x01, 0xb1, 0xd4, 0x0a, 0xbd, 0xd5, 0x81, 0xb0, 0x03, 0xbd, 0xb7, 0x81,
    0x8d, 0x12, 0x01, 0xbd, 0xd6, 0x81, 0xb0, 0x03, 0xbd, 0xb8, 0x81, 0x85, 0x00, 0x60, 0x20, 0x47,
    0xc9, 0xad, 0x30, 0x07, 0x29, 0x0f, 0x09, 0x90, 0x8d, 0x30, 0x07, 0xa8, 0xad, 0x31, 0x07, 0x29,
    0x0f, 0xaa, 0xa9, 0x47, 0x91, 0x0e, 0x98, 0x38, 0xe9, 0x10, 0xa8, 0xca, 0xd0, 0xf4, 0xa9, 0x46,
    0x91, 0x0e, 0x60, 0xad, 0x30, 0x07, 0x29, 0x0f, 0x09, 0xa0, 0x8d, 0x30, 0x07, 0xa9, 0x80, 0x8d,
    0x12, 0x01, 0xad, 0x31, 0x07, 0x29, 0x0f, 0xaa, 0x20, 0x44, 0xc9, 0xad, 0x12, 0x01, 0x20, 0xe7,
    0xde, 0xca, 0x10, 0xf7, 0xa9, 0x89, 0x8d, 0x12, 0x01, 0x20, 0x4c, 0xdf, 0x29, 0xf0, 0xc9, 0xd0,
    0x90, 0xe0, 0x60, 0xad, 0x0a, 0x01, 0x8d, 0x57, 0x07, 0x60, 0xad, 0x0a, 0x01, 0x8d, 0x58, 0x07,
    0x60, 0x20, 0x44, 0xc9, 0xa9, 0x5b, 0x20, 0x56, 0xdf, 0xa9, 0x5c, 0x91, 0x0e, 0x60,
];

/// Spawn-screen record window: bank1 `$8CB5`, 80 bytes (record
/// length byte is `$36` = 54; window covers hardware reads past
/// the logical end). Traced entry: `$D4=$8CB5`, bank 1, `$0707`=0,
/// `$0561`=0.
pub const SPAWN_RECORD: [u8; 80] = [
    0x36, 0x40, 0x68, 0x00, 0x20, 0x4f, 0x22, 0xf8, 0x23, 0xf8, 0x23, 0xf8, 0x23, 0xf8, 0x23, 0xf8,
    0xe1, 0x00, 0x20, 0x4f, 0xa0, 0xbf, 0x21, 0xf7, 0x91, 0xbb, 0x81, 0xb9, 0xa0, 0xa9, 0x21, 0xf5,
    0x90, 0xa7, 0x81, 0xa5, 0x72, 0x06, 0x24, 0xf5, 0x23, 0xf7, 0x22, 0x4f, 0x21, 0xf8, 0x23, 0xf8,
    0x23, 0xf8, 0x23, 0xf8, 0x23, 0xf8, 0x1c, 0xc0, 0xc2, 0x11, 0x84, 0xe1, 0x81, 0xe1, 0xf5, 0x41,
    0xf2, 0x32, 0x86, 0xe1, 0x81, 0xe1, 0xf3, 0x41, 0xf8, 0x32, 0xf2, 0x41, 0x8a, 0xe1, 0x81, 0xe1,
];

#[cfg(test)]
mod tests {
    use super::*;
    use crate::digest;

    /// FNV-1a64 of SRAM `$6000..$6340` from the z2-nes probe dump
    /// (minimal-walk script, frame 590, after `$C755`+`$C89D`).
    const SPAWN_BUFFERS_DIGEST: u64 = 0x99b9_5d2c_c8ea_dc04;

    #[test]
    fn spawn_screen_buffers_match_probe_dump() {
        let mut sram = [0u8; 0x2000];
        build_screen_buffers(&SPAWN_RECORD, 0, &mut sram).unwrap();
        assert_eq!(
            digest::fnv1a64(&sram[..BUFFER_IMAGE_LEN]),
            SPAWN_BUFFERS_DIGEST
        );
        // Traced at $C755 return: row 0 all $8B, attr row $C9.
        assert!(sram[..16].iter().all(|&b| b == 0x8B));
        assert!(sram[0xC0..0xD0].iter().all(|&b| b == 0xC9));
    }

    #[test]
    fn unsupported_mode_rejected() {
        let mut sram = [0u8; 0x2000];
        let err = build_screen_buffers(&SPAWN_RECORD, 1, &mut sram).unwrap_err();
        assert_eq!(err, StagingError::UnsupportedMode(1));
    }

    #[test]
    fn short_record_rejected() {
        let mut sram = [0u8; 0x2000];
        let err = build_screen_buffers(&[0x36], 0, &mut sram).unwrap_err();
        assert_eq!(err, StagingError::RecordTooShort);
    }
}
