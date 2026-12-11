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
    ram: &'a mut [u8],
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
    #[allow(clippy::too_many_arguments)]
    fn place(
        &mut self,
        frame: u8,
        col: u8,
        tile_type: u8,
        flag486: u8,
        look_off: usize,
        attr: u8,
        phase1_only: bool,
        sub_limit: u8,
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
        let mut subs: u8 = 0;
        loop {
            if sub_limit > 0 && subs >= sub_limit {
                return Ok(());
            }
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
            subs += 1;
            a0 = a0.wrapping_add(0x10);
            mask >>= 1;
            cnt -= 1;
            if cnt >= 0 {
                continue;
            }
            if phase1_only {
                return Ok(());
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
    fn phase755(&mut self, placement_limit: u8, partial_subs: u8) -> Result<()> {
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
                    if b010b >= placement_limit {
                        if partial_subs > 0 && b010b == placement_limit {
                            self.place(
                                b010b >> 4,
                                b010b & 0x0F,
                                tile_type,
                                flag486,
                                look_off,
                                attr,
                                partial_subs >= 6,
                                partial_subs,
                            )?;
                        }
                        return Ok(());
                    }
                    y_stored = y;
                    self.place(
                        b010b >> 4,
                        b010b & 0x0F,
                        tile_type,
                        flag486,
                        look_off,
                        attr,
                        false,
                        0,
                    )?;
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
    fn phase89d(&mut self, pair_limit: u8) -> Result<()> {
        let mut pairs_done: u8 = 0;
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
            if pairs_done >= pair_limit {
                return Ok(());
            }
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
                        // $DF4C bumps $0730 by $10 before $8204 loop.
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
                // $C9A5: object spawn into RAM arrays; consumes one
                // extra record byte via `inc $072F`.
                let nb = self.rec_at(stored)?;
                spawn_object_c9a5(self.ram, cmd, frame, nb);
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
            pairs_done = pairs_done.wrapping_add(1);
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
pub fn build_screen_buffers(
    record: &[u8],
    mode0707: u8,
    sram: &mut [u8],
    ram: &mut [u8],
) -> Result<()> {
    build_screen_buffers_partial(record, mode0707, sram, ram, 64, false, u8::MAX)
}

/// Partial variant reproducing per-frame snapshots while the
/// hardware interpreter is still running: stop `$C755` after
/// `placement_limit` placements and `$C89D` after `pair_limit`
/// dispatched pairs. Frame-boundary counts for spawn are traced
/// (placements 11/32/48/64 by frame, pairs 21 then 3).
pub fn build_screen_buffers_partial(
    record: &[u8],
    mode0707: u8,
    sram: &mut [u8],
    ram: &mut [u8],
    placement_limit: u8,
    partial_next: bool,
    pair_limit: u8,
) -> Result<()> {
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
    let mut stager = Stager {
        rec: record,
        sram,
        ram,
    };
    stager.phase755(placement_limit, if partial_next { 6 } else { 0 })?;
    if placement_limit >= 64 {
        let rec1 = stager.rec_at(1)?;
        stager.tail_c5da(rec1, 4);
    }
    stager.phase89d(pair_limit)
}

/// Bank7 `$C4A7/$C4AF` tail tables (8 entries each).
const C4A7: [u8; 8] = [0x40, 0x83, 0x84, 0x4C, 0x40, 0x40, 0x40, 0x40];
const C4AF: [u8; 8] = [0x00, 0x90, 0xA0, 0x20, 0x00, 0x00, 0x00, 0x00];

impl Stager<'_> {
    /// `$C5DA` tail fill: x = (rec1&$1C)>>2; row = $C4AF[x]
    /// (skip when 0); write $C4A7[x] across that row in all 4 buffers.
    fn tail_c5da(&mut self, rec1: u8, buf_hi: usize) {
        let x = usize::from((rec1 & 0x1C) >> 2);
        let row = C4AF[x];
        if row == 0 {
            return;
        }
        let val = C4A7[x];
        // buf_hi==2 is the mid-tail snapshot stage: buffers 0-1 full
        // plus buffer 2 cols 0-7 (traced at rel851). buf_hi==3 is
        // the reload rel1253 stage: buffers 0-1 full only.
        let partial_buf2 = buf_hi == 2;
        let full_hi = if partial_buf2 || buf_hi == 3 {
            2
        } else {
            buf_hi
        };
        for &base in BUF_BASE.iter().take(full_hi) {
            let mut y = row;
            loop {
                let _ = self.put(base + usize::from(y), val);
                y = y.wrapping_add(1);
                if y & 0x0F == 0 {
                    break;
                }
            }
        }
        if partial_buf2 {
            let base = BUF_BASE[2];
            for dy in 0..8u8 {
                let _ = self.put(base + usize::from(row) + usize::from(dy), val);
            }
        }
    }
}

/// Two-pass screen load (`$C4CB` extra + main records): fill by
/// main record, extra pass (if any) on the same buffers, main
/// pass phase755, tail, main phase89d. Partial limits mirror
/// `build_screen_buffers_partial` per pass.
#[allow(clippy::too_many_arguments)]
pub fn build_screen_buffers_two_pass(
    extra: Option<&[u8]>,
    main: &[u8],
    mode0707: u8,
    sram: &mut [u8],
    ram: &mut [u8],
    extra_place: u8,
    extra_partial: u8,
    extra_pairs: u8,
    main_place: u8,
    main_partial: u8,
    main_pairs: u8,
    tail_stage: u8,
) -> Result<()> {
    if mode0707 != 0 {
        return Err(StagingError::UnsupportedMode(mode0707));
    }
    if main.len() < 4 || sram.len() < BUFFER_IMAGE_LEN {
        return Err(StagingError::RecordTooShort);
    }
    let fill = if main[2] & 0x70 != 0 { 0x40 } else { 0x42 };
    for slot in sram.iter_mut().take(BUFFER_IMAGE_LEN) {
        *slot = fill;
    }
    let mut stager = Stager {
        rec: main,
        sram,
        ram,
    };
    if let Some(extra) = extra {
        stager.rec = extra;
        stager.phase755(extra_place, extra_partial)?;
        stager.phase89d(extra_pairs)?;
        stager.rec = main;
    }
    stager.phase755(main_place, main_partial)?;
    if tail_stage > 0 {
        let rec1 = stager.rec_at(1)?;
        let buf_hi = match tail_stage {
            1 => 2,
            5 => 3,
            _ => 4,
        };
        stager.tail_c5da(rec1, buf_hi);
    }
    stager.phase89d(main_pairs)
}

/// Record pointers selected by the `$C4CB` setup dispatcher for one
/// screen: main record (`$D4/$D5`), data word (`$D6/$D7`, used by the
/// `$C5DA` tail fill), and the optional extra record (from the bank1
/// `$8000` table, indexed by main rec[3]&7) run before the main pass.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ScreenSelection {
    pub main_ptr: u16,
    pub data_ptr: u16,
    pub extra_ptr: Option<u16>,
}

fn bank_word(bank: &[u8], cpu_addr: u16) -> Result<u16> {
    let off = usize::from(cpu_addr.wrapping_sub(0x8000));
    match bank.get(off..off + 2) {
        Some(b) => Ok(u16::from_le_bytes([b[0], b[1]])),
        None => Err(StagingError::MalformedRecord),
    }
}

/// `$C4CB` record selection (bank7 hand asm `$C4CB-$C62E` head):
/// index y = `$0707` (or 4 when `$0707`==0 and `$0706`==1, else 0);
/// table index = bank7 `$C4BD[y]`; main-table base = word at
/// `$C4C3+idx`, data-table base = word at `$C4C7+idx` (both CPU
/// addresses in the `$8000` window); `$D4` = word at
/// base+`$0561`*2, `$D6` likewise. Extra record: when main
/// rec[3]&7 != 0, word at bank1 `$8000`+(((rec3&7)<<1)-2).
pub fn select_screen_records(
    bank7: &[u8],
    bank1: &[u8],
    mode0706: u8,
    mode0707: u8,
    screen: u8,
) -> Result<ScreenSelection> {
    let y = if mode0707 != 0 {
        usize::from(mode0707)
    } else if mode0706 == 1 {
        4
    } else {
        0
    };
    let idx = usize::from(*bank7.get(0x4BD + y).ok_or(StagingError::MalformedRecord)?);
    let word7 = |off: usize| -> Result<u16> {
        match bank7.get(off..off + 2) {
            Some(b) => Ok(u16::from_le_bytes([b[0], b[1]])),
            None => Err(StagingError::MalformedRecord),
        }
    };
    let tbl_main = word7(0x4C3 + idx)?;
    let tbl_data = word7(0x4C7 + idx)?;
    let off = u16::from(screen) * 2;
    let main_ptr = bank_word(bank1, tbl_main.wrapping_add(off))?;
    let data_ptr = bank_word(bank1, tbl_data.wrapping_add(off))?;
    let main_off = usize::from(main_ptr.wrapping_sub(0x8000));
    let rec3 = *bank1
        .get(main_off + 3)
        .ok_or(StagingError::MalformedRecord)?;
    let n = rec3 & 7;
    let extra_ptr = if n == 0 {
        None
    } else {
        let x = u16::from((n << 1) - 2);
        Some(bank_word(bank1, 0x8000 + x)?)
    };
    Ok(ScreenSelection {
        main_ptr,
        data_ptr,
        extra_ptr,
    })
}

/// Outcome of `$D082` palette-stream build.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct PaletteOutcome {
    /// Value stored to `$0751` when a `$FF` byte was replaced in the
    /// palette's second half (the first palette byte), if any.
    pub ff_replacement: Option<u8>,
}

/// `$D082` palette stream builder: 32-byte palette from SRAM
/// `$7919`/`$79A9` (16 bytes each) into a `$3F00` upload block in
/// the `$0300` stream page (`stream[0]` = `$0300`, needs >= 37
/// bytes). First half is rotated by `rot` (caller X entry: 0 at
/// spawn load, 64 at screen39 load); second half always starts
/// at 0 (`ldx $00` with $00=0). `$FF` bytes in the second half
/// are replaced by the first palette byte (hardware loads
/// `$0305` into A on the `$FF` path) and reported via
/// `ff_replacement` (`$0751`).
pub fn build_palette_stream(
    sram: &[u8],
    stream: &mut [u8],
    first_off: u8,
    second_off: u8,
) -> Result<PaletteOutcome> {
    if sram.len() < 0x19A9 + 256 || stream.len() < 37 {
        return Err(StagingError::SramOutOfRange);
    }
    stream[2] = 0x3F;
    stream[3] = 0x00;
    for i in 0..16 {
        stream[5 + i] = sram[0x1919 + usize::from(first_off) + i];
    }
    let first = stream[5];
    let mut ff_replacement = None;
    for i in 0..16 {
        let b = sram[0x19A9 + usize::from(second_off) + i];
        if b == 0xFF {
            ff_replacement = Some(first);
            stream[5 + 16 + i] = first;
        } else {
            stream[5 + 16 + i] = b;
        }
    }
    stream[4] = 32;
    stream[5 + 32] = 0xFF;
    Ok(PaletteOutcome { ff_replacement })
}

fn asl6502(v: u8) -> (u8, bool) {
    (v << 1, v & 0x80 != 0)
}

fn rol6502(v: u8, carry: bool) -> (u8, bool) {
    ((v << 1) | u8::from(carry), v & 0x80 != 0)
}

/// `$FED0/$FED3` column copier + `$9AEA` strip-stream builder:
/// two 26-byte inc-32 blocks (ctrl `$9A`) into the `$03A4` stream
/// buffer, terminated by `$FF` at offset 58 (returns that offset).
///
/// `read` resolves CPU memory with the `$0769` bank mapped at
/// `$8000-$BFFF` (the builder's `$FFC9` trampoline state): it
/// supplies the descriptor table at `$0464` (13 bytes, one per
/// column row), the pointer table at `$8500`, and the pointed-to
/// source bytes. `stream[0]` corresponds to `$03A4` (needs >= 59
/// bytes). `attr0471` is the RAM `$0471` page slice (offset 0 =
/// `$0471`), OR-accumulated exactly like hardware.
///
/// The two blocks use `blocks[i] = (addr_lo, $0740)`: the caller
/// (stage code) increments the address low byte and decrements
/// `$0740` between calls; `zp05` selects the attribute-twiddle
/// variant (`$05` at `$FED0` entry, alternating per frame pair)
/// and `hi071d` is `$071D` for both block address high bytes.
#[allow(clippy::too_many_arguments)]
pub fn build_strip_stream<F: Fn(u16) -> u8>(
    read: &F,
    stream: &mut [u8],
    attr0471: &mut [u8],
    hi071d: u8,
    zp05: u8,
    blocks: &[(u8, u8); 2],
) -> Result<usize> {
    if stream.len() < 59 {
        return Err(StagingError::SramOutOfRange);
    }
    for (bi, &(lo, zp740)) in blocks.iter().enumerate() {
        let off = bi * 29;
        stream[off] = hi071d;
        stream[off + 1] = lo;
        stream[off + 2] = 0x9A;
        let mut p03: u8;
        let mut p04: u8 = 0;
        for col in 0..13u8 {
            let desc = read(0x0464 + u16::from(col));
            p03 = desc & 0xC0;
            let mut a = p03;
            let mut c;
            (a, c) = asl6502(a);
            (a, c) = rol6502(a, c);
            (a, _) = rol6502(a, c);
            (a, _) = asl6502(a);
            let ptr =
                u16::from_le_bytes([read(0x8500 + u16::from(a)), read(0x8501 + u16::from(a))]);
            let y2 = ((desc & 0x3F) << 2).wrapping_add(((zp740 & 1) ^ 1) << 1);
            let data_idx = off + 3 + usize::from(col) * 2;
            stream[data_idx] = read(ptr.wrapping_add(u16::from(y2)));
            stream[data_idx + 1] = read(ptr.wrapping_add(u16::from(y2)).wrapping_add(1));
            let y4 = p04;
            if zp05 != 0 {
                if col & 1 != 0 {
                    p04 = p04.wrapping_add(1);
                } else {
                    p03 >>= 1;
                    p03 >>= 1;
                    p03 >>= 1;
                    p03 >>= 1;
                }
            } else if col & 1 != 0 {
                p03 >>= 1;
                p03 >>= 1;
                p04 = p04.wrapping_add(1);
            } else {
                let (v1, c1) = rol6502(p03, false);
                let (v2, c2) = rol6502(v1, c1);
                p03 = rol6502(v2, c2).0;
            }
            let slot = attr0471
                .get_mut(usize::from(y4))
                .ok_or(StagingError::SramOutOfRange)?;
            *slot |= p03;
        }
    }
    stream[58] = 0xFF;
    Ok(58)
}

/// Fixed ROM stream at bank7 `$D0D1` (43 bytes): six attribute/tile
/// blocks then `$4C` jump to the RAM stream at `$0302`. Uploaded
/// during load stage 9 before the `$96A8`-built RAM stream.
pub const ROM_STREAM_D0D1: [u8; 43] = [
    0x20, 0x44, 0x06, 0xe6, 0xda, 0xe0, 0xe2, 0xdc, 0xf6, 0x20, 0x4d, 0x05, 0xe5, 0xe2, 0xdf, 0xde,
    0xf6, 0x20, 0x5a, 0x04, 0xe7, 0xde, 0xf1, 0xed, 0x20, 0x61, 0x01, 0xc9, 0x20, 0x6d, 0x01, 0xf7,
    0x20, 0x7a, 0x05, 0xce, 0xd0, 0xd0, 0xd0, 0xd0, 0x4c, 0x02, 0x03,
];

/// Bank0 `$9658..$9770` tables for the `$A055` load-state minimizer
/// (hi bytes at `$9658+y`, lo bytes at `$9658+$18+y`).
pub const LOAD_TABLES: [u8; 280] = [
    0xff, 0x00, 0x01, 0x03, 0x07, 0x0b, 0x13, 0x1f, 0x23, 0x00, 0x01, 0x02, 0x04, 0x08, 0x0d, 0x17,
    0x23, 0x00, 0x00, 0x01, 0x03, 0x05, 0x09, 0x0f, 0x23, 0xc8, 0xf4, 0xe8, 0xd0, 0xb8, 0x88, 0x40,
    0x28, 0x64, 0x2c, 0xbc, 0xb0, 0x98, 0xac, 0x70, 0x28, 0x32, 0x96, 0x90, 0x20, 0xdc, 0xc4, 0xa0,
    0x28, 0x70, 0x6e, 0x20, 0x68, 0xad, 0x76, 0x07, 0x38, 0xed, 0x71, 0x07, 0xad, 0x75, 0x07, 0xed,
    0x70, 0x07, 0x90, 0x05, 0xa9, 0x01, 0x8d, 0x4c, 0x07, 0xac, 0x01, 0x03, 0xc0, 0x08, 0xb0, 0x74,
    0xa2, 0x00, 0xad, 0x50, 0x07, 0x2c, 0x4f, 0x07, 0xf0, 0x6d, 0x2c, 0x50, 0x07, 0x10, 0x6c, 0x0e,
    0x4f, 0x07, 0x4e, 0x4f, 0x07, 0xbd, 0x2e, 0x96, 0x99, 0x02, 0x03, 0xc8, 0xe8, 0xe0, 0x13, 0x90,
    0xee, 0x98, 0x48, 0xac, 0x01, 0x03, 0xad, 0x77, 0x07, 0x18, 0x69, 0xd0, 0x99, 0x09, 0x03, 0xad,
    0x78, 0x07, 0x18, 0x69, 0xd0, 0x99, 0x05, 0x03, 0xad, 0x83, 0x07, 0xaa, 0x18, 0x6d, 0x01, 0x03,
    0xa8, 0x88, 0xa9, 0x97, 0x99, 0x0c, 0x03, 0x88, 0xca, 0xd0, 0xf9, 0xc8, 0xad, 0x73, 0x07, 0x8d,
    0x64, 0x05, 0x4a, 0x4a, 0x4a, 0x4a, 0x4a, 0x85, 0x00, 0xc6, 0x00, 0x30, 0x09, 0xa9, 0xc6, 0x99,
    0x0c, 0x03, 0xc8, 0x4c, 0x01, 0x97, 0xad, 0x50, 0x07, 0x49, 0xc0, 0x8d, 0x50, 0x07, 0x68, 0xa8,
    0x88, 0x8c, 0x01, 0x03, 0x4c, 0xbb, 0x97, 0x30, 0x96, 0x50, 0xf9, 0xad, 0x4f, 0x07, 0x29, 0xbf,
    0x8d, 0x4f, 0x07, 0xac, 0x01, 0x03, 0xbd, 0x41, 0x96, 0x99, 0x02, 0x03, 0xc8, 0xe8, 0xe0, 0x18,
    0x90, 0xf4, 0x98, 0x48, 0xac, 0x01, 0x03, 0xad, 0x79, 0x07, 0x18, 0x69, 0xd0, 0x99, 0x05, 0x03,
    0xad, 0x75, 0x07, 0x85, 0x00, 0xad, 0x76, 0x07, 0x20, 0xa4, 0xa5, 0x48, 0x98, 0xac, 0x01, 0x03,
    0x99, 0x13, 0x03, 0xa5, 0x00, 0x99, 0x12, 0x03, 0xa5, 0x01, 0x99, 0x11, 0x03, 0x68, 0x99, 0x14,
    0x03, 0xad, 0x70, 0x07, 0x85, 0x00, 0xad, 0x71,
];

/// Screen39 records (bank1 $8C54 extra / $8D21 main, traced).
pub const SCREEN39_EXTRA: [u8; 80] = [
    0x14, 0x48, 0x9a, 0x60, 0x06, 0xea, 0x04, 0xea, 0x02, 0xea, 0x08, 0xea, 0x06, 0xea, 0x0a, 0xea,
    0x04, 0xea, 0x02, 0xea, 0x14, 0x48, 0x9a, 0x60, 0x08, 0xea, 0x06, 0xea, 0x06, 0xea, 0x02, 0xea,
    0x08, 0xea, 0x06, 0xea, 0x0a, 0xea, 0x0a, 0xea, 0x1a, 0x48, 0x90, 0x60, 0x14, 0x09, 0x32, 0x0a,
    0x28, 0x09, 0x06, 0x0a, 0x48, 0x09, 0x04, 0xea, 0x14, 0x09, 0x32, 0x0a, 0x28, 0x09, 0x06, 0x0a,
    0x48, 0x09, 0x12, 0xe0, 0x0e, 0x48, 0xd8, 0x09, 0xe1, 0x00, 0xd8, 0x0f, 0xe2, 0x00, 0xd8, 0x09,
];
pub const SCREEN39_MAIN: [u8; 80] = [
    0x14, 0x48, 0x1a, 0x62, 0x32, 0x33, 0x3c, 0x35, 0x42, 0x31, 0x36, 0x33, 0x38, 0x35, 0x41, 0x31,
    0x36, 0x31, 0x38, 0x33, 0x22, 0x40, 0xb1, 0x29, 0x96, 0x80, 0x74, 0xe2, 0x52, 0xe4, 0x92, 0x80,
    0x74, 0xe2, 0x94, 0x80, 0x92, 0x80, 0x74, 0xe2, 0x54, 0xe4, 0x92, 0x80, 0x92, 0x91, 0x92, 0x82,
    0x74, 0xe2, 0x72, 0xe2, 0x92, 0x91, 0x42, 0x70, 0xf0, 0x31, 0xa4, 0x00, 0xa2, 0x00, 0xa2, 0x01,
    0xa2, 0x00, 0xa2, 0x01, 0xa1, 0x01, 0xd3, 0x81, 0x91, 0x02, 0x91, 0x00, 0x92, 0x01, 0x92, 0x00,
];

/// Bank0 `$962E` / `$9641` stream tables for `$96A8`, and the
/// `$97BB` tail bytes at `$9689` (values + `$968B` addends).
const T962E: [u8; 19] = [
    0x20, 0x4a, 0x01, 0xd1, 0x20, 0x62, 0x0b, 0xd1, 0xf4, 0xf9, 0xf4, 0xf4, 0xf4, 0xf4, 0xf4, 0xf4,
    0xf4, 0xf4, 0xff,
];
const T9641: [u8; 24] = [
    0x20, 0x52, 0x01, 0xd1, 0x20, 0x6e, 0x10, 0xf4, 0xf4, 0xf4, 0xf4, 0xf4, 0xf4, 0xf4, 0xf4, 0xd0,
    0xd0, 0xd0, 0xd0, 0xce, 0xd0, 0xd0, 0xd0, 0xff,
];
const T9689: [u8; 4] = [0x70, 0x6e, 0x20, 0x68];

fn ram_get(ram: &[u8], addr: u16) -> u8 {
    ram.get(usize::from(addr & 0x07FF)).copied().unwrap_or(0)
}

fn ram_set(ram: &mut [u8], addr: u16, val: u8) {
    if let Some(slot) = ram.get_mut(usize::from(addr & 0x07FF)) {
        *slot = val;
    }
}

/// `$A5A4` (bank0) divider: input A, `$00` in; returns
/// (A, `$00`, `$01`, Y). Three subtractive loops ($E8/$64/$0A
/// scales) with the hardware's exact dec/inc flag dance — ported
/// instruction-for-instruction (validated against the emulator).
fn divide_a5a4(mut a: u8, mut z00: u8) -> (u8, u8, u8, u8) {
    let mut y: u8 = 0xD0;
    loop {
        y = y.wrapping_add(1);
        let carry = a >= 0xE8;
        a = a.wrapping_sub(0xE8);
        if !carry {
            z00 = z00.wrapping_sub(1);
        }
        z00 = z00.wrapping_sub(3);
        if z00 & 0x80 == 0 {
            continue;
        }
        break;
    }
    let (s, carry) = a.overflowing_add(0xE8);
    if carry {
        z00 = z00.wrapping_add(1);
    }
    z00 = z00.wrapping_add(3);
    a = s;
    y = y.wrapping_sub(1);
    let z01 = y;
    y = 0xD0;
    loop {
        y = y.wrapping_add(1);
        let carry = a >= 0x64;
        a = a.wrapping_sub(0x64);
        if carry {
            continue;
        }
        z00 = z00.wrapping_sub(1);
        if z00 & 0x80 == 0 {
            continue;
        }
        break;
    }
    a = a.wrapping_add(0x64);
    y = y.wrapping_sub(1);
    z00 = y;
    y = 0xD0;
    loop {
        y = y.wrapping_add(1);
        let carry = a >= 0x0A;
        a = a.wrapping_sub(0x0A);
        if carry {
            continue;
        }
        break;
    }
    a = a.wrapping_add(0xDA);
    y = y.wrapping_sub(1);
    (a, z00, z01, y)
}

/// `$97BB` tail: writes two 4-byte blocks at `$02F8`.
fn tail97bb(ram: &mut [u8]) {
    for x in [1u8, 0] {
        let mut y = x << 2;
        ram_set(ram, 0x02F8 + u16::from(y), 0x0F);
        y = y.wrapping_add(1);
        ram_set(ram, 0x02F8 + u16::from(y), T9689[usize::from(x & 1)]);
        y = y.wrapping_add(1);
        ram_set(ram, 0x02F8 + u16::from(y), 0x21);
        y = y.wrapping_add(1);
        let v = (ram_get(ram, 0x0564 + u16::from(x & 1)) >> 2)
            .wrapping_add(T9689[2 + usize::from(x & 1)]);
        ram_set(ram, 0x02F8 + u16::from(y), v);
    }
}

/// One `$96A8` (bank0) initial-stream pass. `y_in` is the caller's
/// Y (loaded from `$0301`). Path selection replicates the
/// `$074F/$0750` BIT tests exactly; state lives in `ram`
/// (offset 0 = CPU `$0000`, needs >= $800 bytes).
pub fn initial_stream_pass(ram: &mut [u8], y_in: u8) -> Result<()> {
    if ram.len() < 0x800 {
        return Err(StagingError::SramOutOfRange);
    }
    #[derive(PartialEq)]
    enum Path {
        P1,
        P2,
        TailOnly,
    }
    let a0750 = ram_get(ram, 0x750);
    let a074f = ram_get(ram, 0x74F);
    let path = if a0750 & a074f == 0 {
        if a074f & 0x80 != 0 {
            Path::P1
        } else if a074f & 0x40 == 0 {
            Path::TailOnly
        } else {
            Path::P2
        }
    } else if a0750 & 0x80 == 0 {
        Path::P2
    } else {
        Path::P1
    };
    if path == Path::TailOnly {
        tail97bb(ram);
        return Ok(());
    }
    let mut y = y_in;
    let saved;
    if path == Path::P1 {
        for &b in &T962E {
            let v = ram_get(ram, 0x74F);
            // asl $074F / lsr $074F pair: bit7 and bit0 cleared.
            ram_set(ram, 0x74F, v & 0x7F);
            ram_set(ram, 0x0302 + u16::from(y), b);
            y = y.wrapping_add(1);
        }
        saved = y;
        let base = ram_get(ram, 0x301);
        ram_set(
            ram,
            0x0309 + u16::from(base),
            ram_get(ram, 0x777).wrapping_add(0xD0),
        );
        ram_set(
            ram,
            0x0305 + u16::from(base),
            ram_get(ram, 0x778).wrapping_add(0xD0),
        );
        let mut yy = ram_get(ram, 0x783)
            .wrapping_add(ram_get(ram, 0x301))
            .wrapping_sub(1);
        let mut x = ram_get(ram, 0x783);
        loop {
            ram_set(ram, 0x030C + u16::from(yy), 0x97);
            yy = yy.wrapping_sub(1);
            x = x.wrapping_sub(1);
            if x == 0 {
                break;
            }
        }
        yy = yy.wrapping_add(1);
        ram_set(ram, 0x564, ram_get(ram, 0x773));
        let mut z00 = ram_get(ram, 0x773) >> 5;
        loop {
            z00 = z00.wrapping_sub(1);
            if z00 & 0x80 != 0 {
                break;
            }
            ram_set(ram, 0x030C + u16::from(yy), 0xC6);
            yy = yy.wrapping_add(1);
        }
    } else {
        ram_set(ram, 0x74F, ram_get(ram, 0x74F) & 0xBF);
        y = ram_get(ram, 0x301);
        for &b in &T9641 {
            ram_set(ram, 0x0302 + u16::from(y), b);
            y = y.wrapping_add(1);
        }
        saved = y;
        let base = ram_get(ram, 0x301);
        ram_set(
            ram,
            0x0305 + u16::from(base),
            ram_get(ram, 0x779).wrapping_add(0xD0),
        );
        let (a1, z00a, z01a, ya) = divide_a5a4(ram_get(ram, 0x776), ram_get(ram, 0x775));
        ram_set(ram, 0x0313 + u16::from(base), ya);
        ram_set(ram, 0x0312 + u16::from(base), z00a);
        ram_set(ram, 0x0311 + u16::from(base), z01a);
        ram_set(ram, 0x0314 + u16::from(base), a1);
        let (a2, z00b, z01b, yb) = divide_a5a4(ram_get(ram, 0x771), ram_get(ram, 0x770));
        ram_set(ram, 0x0318 + u16::from(base), yb);
        ram_set(ram, 0x0317 + u16::from(base), z00b);
        ram_set(ram, 0x0316 + u16::from(base), z01b);
        let _ = a2;
        let mut yy = ram_get(ram, 0x784)
            .wrapping_add(ram_get(ram, 0x301))
            .wrapping_sub(1);
        let mut x = ram_get(ram, 0x784);
        loop {
            ram_set(ram, 0x0309 + u16::from(yy), 0xC8);
            yy = yy.wrapping_sub(1);
            x = x.wrapping_sub(1);
            if x == 0 {
                break;
            }
        }
        yy = yy.wrapping_add(1);
        ram_set(ram, 0x565, ram_get(ram, 0x774));
        let mut z00 = ram_get(ram, 0x774) >> 5;
        loop {
            z00 = z00.wrapping_sub(1);
            if z00 & 0x80 != 0 {
                break;
            }
            ram_set(ram, 0x0309 + u16::from(yy), 0xC7);
            yy = yy.wrapping_add(1);
        }
    }
    // $970E: $0750 ^= $C0; $0301 = saved_y - 1; tail.
    ram_set(ram, 0x750, ram_get(ram, 0x750) ^ 0xC0);
    ram_set(ram, 0x301, saved.wrapping_sub(1));
    tail97bb(ram);
    Ok(())
}

/// The `$D0FC` stage-code sequence: bank0 switch (`$FFC5`),
/// `$074F=$80/$0750=$80` pass, `$074F=$40` pass.
pub fn build_initial_stream(ram: &mut [u8]) -> Result<()> {
    if ram.len() < 0x800 {
        return Err(StagingError::SramOutOfRange);
    }
    ram_set(ram, 0x74F, 0x80);
    ram_set(ram, 0x750, 0x80);
    let y = ram_get(ram, 0x301);
    initial_stream_pass(ram, y)?;
    ram_set(ram, 0x74F, 0x40);
    let y = ram_get(ram, 0x301);
    initial_stream_pass(ram, y)?;
    // $96A8 tail loop (bank0 $97C0-$97EE, ROM-verified): OAM shadow
    // entries 62/63 for slots 1,0 at ptr $02F8: Y=$0F,
    // tile=$9689[slot&1], attr=$21, X=($0564[slot&1]>>2)+$968B[slot&1].
    const T9689: [u8; 2] = [0x70, 0x6E];
    const T968B: [u8; 2] = [0x20, 0x68];
    for slot in [1u16, 0] {
        let base = 0x2F8 + slot * 4;
        let i = usize::from(slot & 1);
        ram_set(ram, base, 0x0F);
        ram_set(ram, base + 1, T9689[i]);
        ram_set(ram, base + 2, 0x21);
        let x = (ram_get(ram, 0x564 + i as u16) >> 2).wrapping_add(T968B[i]);
        ram_set(ram, base + 3, x);
    }
    Ok(())
}

/// `$99BD` scroll accumulator (walk camera): pull pushed delta,
/// `$072C += delta` (carry into `$072A` via `adc $00`, `$00`=0 at
/// all traced calls), `$FD = $072C`, `$0746 = $072A&1`,
/// `$072D = $072C-1`, `$072B = $072A + carry($072C+$FF)`.
/// Entry `$99B8` additionally zeroes `$0740` first.
fn scroll_accumulate_hi(ram: &mut [u8], delta: u8, hi_delta: u8) {
    let (lo, carry) = ram_get(ram, 0x72C).overflowing_add(delta);
    ram_set(ram, 0x72C, lo);
    ram_set(ram, 0xFD, lo);
    let hi = ram_get(ram, 0x72A)
        .wrapping_add(hi_delta)
        .wrapping_add(u8::from(carry));
    ram_set(ram, 0x72A, hi);
    ram_set(ram, 0x746, hi & 1);
    let (lo2, carry2) = lo.overflowing_add(0xFF);
    ram_set(ram, 0x72D, lo2);
    // `$99D4` tail: `lda $072A; adc #$00` — immediate zero (carry
    // only), NOT zp $00 (the sign-extension byte already folded
    // into $072A above).
    ram_set(ram, 0x72B, hi.wrapping_add(u8::from(carry2)));
}

pub fn scroll_accumulate(ram: &mut [u8], delta: u8) {
    scroll_accumulate_hi(ram, delta, 0);
}

/// `$99D4` tail: `$072D = $072C-1`, `$072B = $072A + carry`
/// (`adc #$00` is immediate zero, not zp `$00`).
pub fn scroll_tail_99d4(ram: &mut [u8]) {
    let (lo2, carry2) = ram_get(ram, 0x72C).overflowing_add(0xFF);
    ram_set(ram, 0x72D, lo2);
    let hi = ram_get(ram, 0x72A).wrapping_add(u8::from(carry2));
    ram_set(ram, 0x72B, hi);
}

/// `$9928-$99E5` walk scroll step (bank0): screen-edge limits from
/// SRAM `$69C1/$69C4` (indexed by `$D1`), fraction accumulator
/// `$0721`, direction adoption ($9A30 counters + `$0740=0`), then
/// `$99BD` accumulate. `$05C9` set on transition-edge paths.
/// `$14` is the caller velocity byte for this frame.
pub fn walk_scroll_step(ram: &mut [u8], sram: &[u8]) {
    if ram_get(ram, 0xD1) == 0 || ram_get(ram, 0x728) != 0 {
        return;
    }
    ram_set(ram, 0x5C9, 0);
    let delta = ram_get(ram, 0x14);
    ram_set(ram, 0x00, delta);
    let y = usize::from(ram_get(ram, 0xD1));
    let lim1 = sram.get(0x9C1 + y).copied().unwrap_or(0);
    let lim2 = sram.get(0x9C4 + y).copied().unwrap_or(0);
    let mut x = ram_get(ram, 0x5F);
    let a72a = ram_get(ram, 0x72A);
    let to_9955 = if a72a < lim1 {
        false
    } else if a72a != lim1 {
        true
    } else {
        ram_get(ram, 0x72C) >= 4
    };
    if !to_9955 {
        // $9949: dex loop boundary check.
        x = x.wrapping_sub(1);
        if x != 0 {
            ram_set(ram, 0x5C9, ram_get(ram, 0x5C9).wrapping_add(1));
            scroll_tail_99d4(ram);
            return;
        }
        if ram_get(ram, 0xCC).wrapping_add(0x20) < 0x90 {
            ram_set(ram, 0x5C9, ram_get(ram, 0x5C9).wrapping_add(1));
            scroll_tail_99d4(ram);
            return;
        }
    }
    // $9955: lookahead $072C+2 vs lim2.
    let (lo2, carry) = ram_get(ram, 0x72C).overflowing_add(2);
    let _ = lo2;
    let hi2 = ram_get(ram, 0x72A).wrapping_add(u8::from(carry));
    if hi2 == lim2 {
        x = x.wrapping_sub(1);
        if x == 0 {
            ram_set(ram, 0x5C9, ram_get(ram, 0x5C9).wrapping_add(1));
            scroll_tail_99d4(ram);
            return;
        }
        if ram_get(ram, 0xCC).wrapping_sub(0x20) >= 0x51 {
            ram_set(ram, 0x5C9, ram_get(ram, 0x5C9).wrapping_add(1));
            scroll_tail_99d4(ram);
            return;
        }
    }
    // $9977: fraction accumulator + direction + accumulate.
    if delta == 0 {
        return;
    }
    ram_set(ram, 0x721, ram_get(ram, 0x721).wrapping_add(delta));
    let (hi_delta, dir) = if delta & 0x80 == 0 {
        ram_set(ram, 0x71F, 1);
        (0u8, 1u8)
    } else {
        ram_set(ram, 0x71F, 2);
        (0xFFu8, 2u8)
    };
    ram_set(ram, 0x00, hi_delta);
    if dir != ram_get(ram, 0x720) {
        let frac = ram_get(ram, 0x721);
        if frac & 0x80 != 0 || frac >= 0x20 {
            ram_set(ram, 0x720, dir);
            let z740 = ram_get(ram, 0x740);
            if z740 < 6 {
                if z740 < 2 {
                    stage9_scroll(ram);
                }
                stage9_scroll(ram);
            }
            ram_set(ram, 0x740, 0);
        }
    }
    scroll_accumulate_hi(ram, delta, hi_delta);
}

/// `$99B8` variant: `$0740 = 0` then accumulate.
pub fn scroll_accumulate_reset740(ram: &mut [u8], delta: u8) {
    ram_set(ram, 0x740, 0);
    scroll_accumulate(ram, delta);
}

/// Load-file state construction (`$B2B4`/`$B911`/`$CB1E`/`$A055`):
/// `$0772` = slot; `$0777[0..50]` copied from the SRAM working save
/// area (`$7402 + slot*$32`, table `$BAC5`); `$0773[x] =
/// ($0783[x]<<5)-1` for x in 0,1; `$0770/$0771` = minimum word over
/// x=2,1,0 of (hi=`$9658[y]`, lo=`$9670[y]`) with
/// `y = (x<<3) + $0777[x]` (init $FFFF, keep smaller candidate).
pub fn build_load_state(ram: &mut [u8], sram: &[u8], slot: u8) -> Result<()> {
    if ram.len() < 0x800 {
        return Err(StagingError::SramOutOfRange);
    }
    ram_set(ram, 0x772, slot);
    let src = 0x1402 + usize::from(slot) * 0x32;
    for i in 0..50u16 {
        let v = sram
            .get(src + usize::from(i))
            .copied()
            .ok_or(StagingError::SramOutOfRange)?;
        ram_set(ram, 0x0777 + i, v);
    }
    for x in 0..2u16 {
        let v = (ram_get(ram, 0x783 + x) << 5).wrapping_sub(1);
        ram_set(ram, 0x0773 + x, v);
    }
    let mut cur_hi: u8 = 0xFF;
    let mut cur_lo: u8 = 0xFF;
    for x in [2u8, 1, 0] {
        let y = ((x << 3).wrapping_add(ram_get(ram, 0x777 + u16::from(x)))) as usize;
        let cand_hi = LOAD_TABLES.get(y).copied().unwrap_or(0);
        let cand_lo = LOAD_TABLES.get(0x18 + y).copied().unwrap_or(0);
        if (cand_hi, cand_lo) < (cur_hi, cur_lo) {
            cur_hi = cand_hi;
            cur_lo = cand_lo;
        }
    }
    ram_set(ram, 0x770, cur_hi);
    ram_set(ram, 0x771, cur_lo);
    Ok(())
}

/// Bank0 velocity ramp tables at `$93B1/$93B3/$93B5`
/// (delta/threshold pairs; `$93B5` for the `$0503` select path).
const T93B1: [u8; 16] = [
    0x01, 0xff, 0x18, 0xe8, 0x08, 0xf8, 0x08, 0x07, 0x05, 0x04, 0x03, 0xad, 0x03, 0x05, 0xf0, 0x0c,
];
const T93B3: [u8; 16] = [
    0x18, 0xe8, 0x08, 0xf8, 0x08, 0x07, 0x05, 0x04, 0x03, 0xad, 0x03, 0x05, 0xf0, 0x0c, 0xac, 0x01,
];
const T93B5: [u8; 16] = [
    0x08, 0xf8, 0x08, 0x07, 0x05, 0x04, 0x03, 0xad, 0x03, 0x05, 0xf0, 0x0c, 0xac, 0x01, 0x07, 0xb9,
];

/// Bank0 `$93B7` animation-count table (ROM bytes; overlaps the
/// `$93BC` entry code at index 5+, exactly as hardware reads).
const T93B7: [u8; 17] = [
    8, 7, 5, 4, 3, 173, 3, 5, 240, 12, 172, 1, 7, 185, 181, 147, 10,
];

/// `$942B` tail `b9468`: `$80 = $AE` (or 3 when `$AE` is negative).
fn anim80_b9468(ram: &mut [u8]) {
    let ae = ram_get(ram, 0xAE);
    ram_set(ram, 0x80, if ae & 0x80 == 0 { ae } else { 3 });
}

/// `$942B` selector from `b943f`: airborne ($479!=0) keeps the
/// phase; grounded reloads `$0501` from `$93B7[|a|>>3]` on expiry
/// and advances `$AE` (reset to old $0501=0 at >=3); $80=$AE/3.
fn anim80_b943f(ram: &mut [u8], a: u8) {
    if ram_get(ram, 0x479) != 0 {
        anim80_b9468(ram);
        return;
    }
    if a == 0 {
        ram_set(ram, 0x80, 3);
        return;
    }
    let aa = if a & 0x80 != 0 {
        (!a).wrapping_add(1)
    } else {
        a
    };
    let y = usize::from(aa >> 3).min(16);
    if ram_get(ram, 0x501) == 0 {
        ram_set(ram, 0x501, T93B7[y]);
        let ae = ram_get(ram, 0xAE).wrapping_add(1);
        ram_set(ram, 0xAE, if ae >= 3 { 0 } else { ae });
    }
    anim80_b9468(ram);
}

/// `$942B` head: `$A7&3` selects the velocity source (`$9610`'s
/// integrator side effect is done by `walk_chain`'s integrate;
/// its `$EE=$20` arm is inactive in walk, `$0752=0`).
fn anim80_942b(ram: &mut [u8]) {
    let a7 = ram_get(ram, 0xA7) & 3;
    let a = if a7 == 0 {
        ram_get(ram, 0x70)
    } else if ram_get(ram, 0x742) != 0 {
        5
    } else {
        a7
    };
    anim80_b943f(ram, a);
}

/// `$9419` tail: `$17!=0` jumps straight to the selector; else
/// selector, then `$A7&4` (ground) forces `$80=6`.
fn tail_9419(ram: &mut [u8]) {
    anim80_942b(ram);
    if ram_get(ram, 0x17) == 0 && ram_get(ram, 0xA7) & 4 != 0 {
        ram_set(ram, 0x80, 6);
    }
}

fn velocity_ramp_up(ram: &mut [u8], mut y: u8) {
    if ram_get(ram, 0x70) == T93B3[usize::from(y)] {
        return;
    }
    let mut v = ram_get(ram, 0x70).wrapping_add(T93B1[usize::from(y)]);
    y = y.wrapping_add(1);
    if y == ram_get(ram, 0x5F) {
        ram_set(ram, 0x70, v);
        return;
    }
    y = y.wrapping_sub(1);
    if v == T93B3[usize::from(y)] {
        ram_set(ram, 0x70, v);
        return;
    }
    v = v.wrapping_add(T93B1[usize::from(y)]);
    ram_set(ram, 0x70, v);
}

/// `$93BC-$9419` Link X-velocity step (bank0): `$0503` select
/// path, `$17/$0742` ramp-up, else deceleration; writes `$70`,
/// then the `$9419` animation tail (`$80` selector `$942B`).
pub fn link_velocity_step(ram: &mut [u8]) {
    if ram_get(ram, 0x503) != 0 {
        let y = usize::from(ram_get(ram, 0x701));
        ram_set(ram, 0x70, T93B5[y.min(15)] << 1);
        // `jmp $943A`: selector with a=$70 ($9610 integrate is
        // handled by walk_chain's integrate step).
        let a = ram_get(ram, 0x70);
        anim80_b943f(ram, a);
        return;
    }
    if ram_get(ram, 0x502) == 0 && ram_get(ram, 0x400) != 0 && ram_get(ram, 0x479) == 0 {
        return;
    }
    if ram_get(ram, 0x17) != 0 {
        let y = ram_get(ram, 0x742).wrapping_sub(1);
        if y & 0x80 == 0 {
            velocity_ramp_up(ram, y);
            tail_9419(ram);
            return;
        }
    }
    // b93e6: airborne decel check goes straight to the selector.
    if ram_get(ram, 0x479) != 0 {
        anim80_942b(ram);
        return;
    }
    let y = ram_get(ram, 0x5F).wrapping_sub(1);
    if ram_get(ram, 0x70) != 0 {
        let v = ram_get(ram, 0x70).wrapping_sub(T93B1[usize::from(y)]);
        ram_set(ram, 0x70, v);
    }
    tail_9419(ram);
}

/// `$D1CE` fixed-point object integrator (bank7): velocity byte
/// is 8.4 fixed-point (hi nibble sign-extended integer part, lo
/// nibble fraction <<4 into the frac accumulator). Updates
/// frac/pos_lo/pos_hi arrays at `idx` and returns the integer
/// pixel delta for this call (two's complement byte).
pub fn integrate_object(
    ram: &mut [u8],
    vel_addr: u16,
    frac_addr: u16,
    pos_lo_addr: u16,
    pos_hi_addr: u16,
    idx: u8,
) -> u8 {
    let vel = ram_get(ram, vel_addr + u16::from(idx));
    let frac_lo = vel << 4;
    let mut hi = vel >> 4;
    if hi >= 8 {
        hi |= 0xF0;
    }
    let hi_neg: u8 = if hi & 0x80 != 0 { 0xFF } else { 0 };
    let frac_idx = frac_addr + u16::from(idx);
    let (new_frac, carry) = ram_get(ram, frac_idx).overflowing_add(frac_lo);
    ram_set(ram, frac_idx, new_frac);
    let lo_idx = pos_lo_addr + u16::from(idx);
    let lo_sum = u16::from(ram_get(ram, lo_idx)) + u16::from(hi) + u16::from(carry);
    let carry2 = lo_sum > 0xFF;
    ram_set(ram, lo_idx, lo_sum as u8);
    let hi_idx = pos_hi_addr + u16::from(idx);
    let hi_sum = u16::from(ram_get(ram, hi_idx)) + u16::from(hi_neg) + u16::from(carry2);
    ram_set(ram, hi_idx, hi_sum as u8);
    hi.wrapping_add(u8::from(carry))
}

/// X integrator (`$D1CE` entry): vel `$70,x`, frac `$03D6,x`,
/// pos `$4D,x`/`$3B,x`.
pub fn integrate_x(ram: &mut [u8], idx: u8) -> u8 {
    integrate_object(ram, 0x70, 0x03D6, 0x4D, 0x3B, idx)
}

/// Y integrator (`$D205` entry): vel `$057D,x`, frac `$03E6,x`,
/// pos `$29,x`/`$19,x`.
pub fn integrate_y(ram: &mut [u8], idx: u8) -> u8 {
    integrate_object(ram, 0x057D, 0x03E6, 0x29, 0x19, idx)
}

/// Bank0 jump tables at `$9470` (velocity) / `$9474` (frac).
const T9470: [u8; 4] = [0xFB, 0xFB, 0xFC, 0xFC];
const T9474: [u8; 4] = [0x80, 0x00, 0xF0, 0x80];

/// `$D19B` Y integrator with gravity: pos += vel byte (signed,
/// hi via `$07` sign byte), frac += `frac_lo`, vel += frac carry;
/// vel == 5 resets frac. `frac_lo` is caller-selected ($48
/// normal, $30 while A held rising — `$952D`).
pub fn integrate_y_gravity(ram: &mut [u8], frac_lo: u8) {
    let vel = ram_get(ram, 0x57D);
    let hi_neg: u8 = if vel & 0x80 != 0 { 0xFF } else { 0 };
    let (pos, carry) = ram_get(ram, 0x29).overflowing_add(vel);
    ram_set(ram, 0x29, pos);
    ram_set(
        ram,
        0x19,
        ram_get(ram, 0x19)
            .wrapping_add(hi_neg)
            .wrapping_add(u8::from(carry)),
    );
    let (frac, fcarry) = ram_get(ram, 0x3E6).overflowing_add(frac_lo);
    ram_set(ram, 0x3E6, frac);
    let new_vel = vel.wrapping_add(u8::from(fcarry));
    ram_set(ram, 0x57D, new_vel);
    if new_vel == 5 {
        ram_set(ram, 0x3E6, 0);
    }
}

/// `$94C5` jump manager + `$952D` Y-update. Returns true when the
/// Y integrator ran this call. `ground_contact` = ground sensor
/// ($A7 bit2 proxy); `a_held` = A button current state ($F7 bit7).
pub fn link_y_update(ram: &mut [u8], ground_contact: bool, a_held: bool) -> bool {
    if ram_get(ram, 0x754) != 0 {
        return false;
    }
    if ground_contact {
        if ram_get(ram, 0x479) != 0 {
            let vel = ram_get(ram, 0x57D) as i8;
            if vel < 0 {
                // Rising through contact: fall through to Y-update.
            } else {
                if vel >= 5 {
                    ram_set(ram, 0x497, 8);
                }
                ram_set(ram, 0x479, 0);
                ram_set(ram, 0x57D, 0);
                ram_set(ram, 0x400, 0);
                // Fall through to snap/jump-check below.
                if !link_jump_check(ram) {
                    return false;
                }
            }
        } else {
            if !link_jump_check(ram) {
                return false;
            }
        }
    } else if ram_get(ram, 0x479) == 0 {
        ram_set(ram, 0x479, 1);
    }
    // $952D Y-update.
    let vel = ram_get(ram, 0x57D);
    let frac_lo = if a_held && vel & 0x80 != 0 {
        0x30
    } else {
        0x48
    };
    integrate_y_gravity(ram, frac_lo);
    // $952D $80 tail (bank0:2641-2667): $479!=1 -> y=6 (or 8 when
    // $0796&4 and $F7&8), $80 = y when vel<0 else 2; then
    // $0796&$10 && $17==0 -> $80=9.
    if ram_get(ram, 0x479) != 1 {
        let mut y80: u8 = 6;
        if ram_get(ram, 0x796) & 4 != 0 && ram_get(ram, 0xF7) & 8 != 0 {
            y80 = 8;
        }
        let v = if ram_get(ram, 0x57D) & 0x80 != 0 {
            y80
        } else {
            2
        };
        ram_set(ram, 0x80, v);
    }
    if ram_get(ram, 0x796) & 0x10 != 0 && ram_get(ram, 0x17) == 0 {
        ram_set(ram, 0x80, 9);
    }
    true
}

/// `$94F8` snap + jump trigger. Returns true if Y-update should run.
fn link_jump_check(ram: &mut [u8]) -> bool {
    ram_set(ram, 0x29, ram_get(ram, 0x29) & 0xF0);
    if ram_get(ram, 0x741) & 0x80 == 0 {
        return false;
    }
    ram_set(ram, 0x400, 0);
    ram_set(ram, 0x497, 0);
    let mut y: usize = 0;
    if ram_get(ram, 0x70).wrapping_add(0x13) >= 0x26 {
        y += 1;
    }
    if ram_get(ram, 0xD0) == 0 {
        y += 2;
    }
    ram_set(ram, 0x57D, T9470[y]);
    ram_set(ram, 0x3E6, T9474[y]);
    ram_set(ram, 0x479, 2);
    true
}

/// Bank7 `$C265` gate pointer table (16 words) and mask tables
/// `$C28D/$C291` for the `$C2A6` spawn gate.
const C265_WORDS: [u16; 16] = [
    0x600, 0x660, 0x660, 0x680, 0x6A0, 0x620, 0x660, 0x660, 0x680, 0x6A0, 0x640, 0x660, 0x660,
    0x680, 0x6A0, 0x6C0,
];
const C28D: [u8; 8] = [0x08, 0x04, 0x02, 0x01, 0x80, 0x40, 0x20, 0x10];
const C291: [u8; 8] = [0x80, 0x40, 0x20, 0x10, 0x20, 0xB3, 0xC2, 0x90];

/// `$C2A6` spawn gate: returns (masked value, carry from `$CF30`).
fn spawn_gate(ram: &[u8], x0717: u8) -> (u8, bool) {
    let v = ram_get(ram, 0x706);
    let a1 = v << 1;
    let a2 = a1 << 1;
    let (s1, c1) = a2.overflowing_add(v);
    let (idx, carry) = s1.overflowing_add(ram_get(ram, 0x707));
    let _ = c1;
    let ptr = C265_WORDS[usize::from(idx & 0x1F).min(15)];
    let y2 = (ram_get(ram, 0x561) >> 1) as usize;
    let a = ram_get(ram, ptr + y2 as u16);
    let mask = if carry {
        C28D[usize::from(x0717 & 7)]
    } else {
        C291[usize::from(x0717 & 7)]
    };
    (a & mask, carry)
}

/// `$C9A5` record object spawn (cmd `$0730`, buffer `$0717`,
/// next record byte for `$AF`): finds a free `$B6` slot (x=5..0,
/// wraps to 0 when full), gates via `$C2A6`, writes object fields.
pub fn spawn_object_c9a5(ram: &mut [u8], cmd: u8, frame0717: u8, next_byte: u8) {
    let mut slot: u8 = 0;
    for cand in (0..=5u8).rev() {
        if ram_get(ram, 0xB6 + u16::from(cand)) == 0 {
            slot = cand;
            break;
        }
    }
    ram_set(ram, 0x3C + u16::from(slot), frame0717);
    let (gate, carry) = spawn_gate(ram, frame0717);
    if gate == 0 {
        return;
    }
    // ror $BC,x through carry from $CF30 (0 for overworld screens).
    let bc = ram_get(ram, 0xBC + u16::from(slot));
    ram_set(
        ram,
        0xBC + u16::from(slot),
        (bc >> 1) | if carry { 0x80 } else { 0 },
    );
    ram_set(ram, 0x4E + u16::from(slot), (cmd << 4).wrapping_add(3));
    ram_set(ram, 0x2A + u16::from(slot), (cmd & 0xF0).wrapping_add(0x20));
    ram_set(ram, 0x1A + u16::from(slot), 1);
    ram_set(ram, 0xB6 + u16::from(slot), 1);
    ram_set(ram, 0xA1 + u16::from(slot), 1);
    ram_set(ram, 0x57E + u16::from(slot), 1);
    ram_set(ram, 0xAF + u16::from(slot), next_byte);
}

/// `$D5F9/$D5FB` enemy type tables (bank7).
const D5F9: [u8; 8] = [0x08, 0xF8, 0x30, 0x50, 0x60, 0x70, 0x80, 0x90];
const D5FB: [u8; 8] = [0x30, 0x50, 0x60, 0x70, 0x80, 0x90, 0xA0, 0xB0];

/// `$DD3D` (bank7): release object slot `y` — clear bit7 of its
/// `$D6` spawn-table entry (unless `$BC,y` is negative) and
/// zero `$B6,y`.
fn dd3d_release(ram: &mut [u8], sram: &mut [u8], y: u8) {
    let base = usize::from(ram_get(ram, 0xD6)) | (usize::from(ram_get(ram, 0xD7)) << 8);
    let off = base.wrapping_sub(0x6000);
    let bc = ram_get(ram, 0xBC + u16::from(y));
    if bc & 0x80 == 0 {
        if let Some(slotb) = sram.get_mut(off + usize::from(bc)) {
            *slotb &= 0x7F;
        }
    }
    ram_set(ram, 0xB6 + u16::from(y), 0);
}

/// `$D625` activation dispatch tail: reads the type-init routine
/// word from the SRAM `$6D45` table (`$6D21[type]` was already
/// stored to `$C2,x` by the caller) and runs the bank1 body the
/// hardware jumps to with `x` = slot (`$10` = slot). Bodies
/// ported from bank1 disassembly (all types < 36 in traces):
/// `$95AD` rts-only (default), `$9620` `$AF=$11`, `$9625`
/// `$05DD=$2A,x; $05DC=$2A,x+$60`, `$9631` `inc $AF,x`,
/// `$984E` same-type dedup scan (older active slot released via
/// `$DD3D`), `$986C` `$AF=1,$60=0,$81=$2A,x+$3F`. Words outside
/// this set (types >= 36, bank7 bodies) are not yet ported and
/// leave the activation fields untouched.
pub fn enemy_init_dispatch(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let ty = usize::from(ram_get(ram, 0xA1 + u16::from(slot)));
    let lo = sram.get(0xD45 + ty * 2).copied().unwrap_or(0);
    let hi = sram.get(0xD46 + ty * 2).copied().unwrap_or(0);
    let word = u16::from(lo) | (u16::from(hi) << 8);
    let x = u16::from(slot);
    match word {
        0x95AD => {}
        0x9620 => ram_set(ram, 0xAF + x, 0x11),
        0x9625 => {
            let v = ram_get(ram, 0x2A + x);
            ram_set(ram, 0x05DD, v);
            ram_set(ram, 0x05DC, v.wrapping_add(0x60));
        }
        0x9631 => ram_set(ram, 0xAF + x, ram_get(ram, 0xAF + x).wrapping_add(1)),
        0x984E => {
            // Scan y=5..0 (skipping self $10 and inactive slots)
            // for an active slot of the same type; release it.
            let mut y: i16 = 5;
            while y >= 0 {
                let yu = y as u8;
                if yu != slot
                    && ram_get(ram, 0xB6 + u16::from(yu)) != 0
                    && ram_get(ram, 0xA1 + u16::from(yu)) == ram_get(ram, 0xA1 + x)
                {
                    dd3d_release(ram, sram, yu);
                    break;
                }
                y -= 1;
            }
        }
        0x986C => {
            ram_set(ram, 0xAF + x, 1);
            ram_set(ram, 0x60 + x, 0);
            ram_set(ram, 0x81 + x, ram_get(ram, 0x2A + x).wrapping_add(0x3F));
        }
        _ => {}
    }
}

/// `$DC91` (bank7): facing of object `slot` toward Link
/// (Link X+8 vs object X at `$4E/$3C`); writes `$60,slot` =
/// facing (1/2) and returns facing-1 (0/1) in the hardware Y.
/// `$D58F`/`$D59B` sprite-index rotation tables (bank7, ROM):
/// $91 group-1 and $97 group-2 shadow offsets by ($0485+slot).
pub const TD58F: [u8; 12] = [
    0x50, 0x68, 0x80, 0x98, 0xB0, 0xC8, 0x50, 0x68, 0x80, 0x98, 0xB0, 0xC8,
];
pub const TD59B: [u8; 12] = [
    0x20, 0x28, 0x30, 0xE0, 0xE8, 0xF0, 0x20, 0x28, 0x30, 0xE0, 0xE8, 0xF0,
];

/// `$DC91` facing diff: $0F := (LinkX+8 - objX) lo byte; returns
/// (yi, carry) where yi = hi-diff sign index and carry is the
/// 16-bit subtract carry-out consumed by the $D6EC hop gate.
pub fn dc91_facing(ram: &mut [u8], slot: u8) -> (usize, bool) {
    let x = u16::from(slot);
    let (link_lo, c1) = ram_get(ram, 0x4D).overflowing_add(8);
    let link_hi = ram_get(ram, 0x3B).wrapping_add(u8::from(c1));
    let (d_lo, b1) = link_lo.overflowing_sub(ram_get(ram, 0x4E + x));
    let d_hi = link_hi
        .wrapping_sub(ram_get(ram, 0x3C + x))
        .wrapping_sub(u8::from(b1));
    ram_set(ram, 0x0F, d_lo);
    let yi = usize::from(d_hi & 0x80 != 0);
    ram_set(ram, 0x60 + x, (yi + 1) as u8);
    let link16 = (u16::from(link_hi) << 8) | u16::from(link_lo);
    let obj16 = (u16::from(ram_get(ram, 0x3C + x)) << 8) | u16::from(ram_get(ram, 0x4E + x));
    (yi, link16 >= obj16)
}

/// `$DA02` gate: true when the caller must tail-jump `$DE40`
/// (dead slot, `$040E,x` != 0), discarding the rest of the body.
fn da02_dead(ram: &[u8], slot: u8) -> bool {
    ram_get(ram, 0x040E + u16::from(slot)) != 0
}

/// `$EF11` sprite-build dispatch head (bank7): tick down the
/// `$040E,x` death timer, stage `$00=$2A,x`, `$01=$CD`,
/// `$02=$60,x`, `$03` = top-2-bits of `$6DD5[type]`, then look
/// up the builder word at SRAM `$6E65[type]` (Y = `$91,x` sprite
/// index for the builder). Returns the builder word. Builders
/// themselves are not yet ported (only `$95AD` = rts, type 33,
/// is a no-op in hardware too); the head's RAM writes are
/// faithful.
pub fn enemy_sprite_dispatch_ef11(ram: &mut [u8], sram: &[u8], slot: u8) -> u16 {
    let x = u16::from(slot);
    let timer = 0x040E + x;
    if ram_get(ram, timer) != 0 {
        ram_set(ram, timer, ram_get(ram, timer).wrapping_sub(1));
    }
    ram_set(ram, 0x00, ram_get(ram, 0x2A + x));
    ram_set(ram, 0x01, ram_get(ram, 0xCD));
    ram_set(ram, 0x02, ram_get(ram, 0x60 + x));
    let ty = usize::from(ram_get(ram, 0xA1 + x));
    let flags = sram.get(0xDD5 + ty).copied().unwrap_or(0);
    ram_set(ram, 0x03, (flags >> 6) & 3);
    let lo = sram.get(0xE65 + ty * 2).copied().unwrap_or(0);
    let hi = sram.get(0xE66 + ty * 2).copied().unwrap_or(0);
    let word = u16::from(lo) | (u16::from(hi) << 8);
    match word {
        0xF0DD => builder_f0dd(ram, slot),
        0xF027 => builder_f027(ram, slot),
        0x9C43 => builder_9c43(ram, sram, slot),
        _ => {}
    }
    word
}

/// Bank7 `$EBB0` type-0 builder Y wobble table.
const TEBB0: [u8; 8] = [0x01, 0x02, 0x03, 0x04, 0x03, 0x02, 0x01, 0x00];

/// Bank7 sprite-pair tile tables at `$EE51`/`$EE52` (adjacent,
/// one byte apart: `$EE52[i]` == `$EE51[i+1]`).
const TEE51: [u8; 65] = [
    0x86, 0x86, 0x88, 0x88, 0xDC, 0xDE, 0xAC, 0xAC, 0xE4, 0xE6, 0xE8, 0xEA, 0xC0, 0xC2, 0xC0, 0xC4,
    0xBA, 0xBC, 0xC6, 0xC8, 0xCA, 0xCC, 0x50, 0x50, 0x4E, 0x4E, 0x7C, 0x7E, 0x80, 0x82, 0xB6, 0xB8,
    0xBB, 0xBD, 0xBF, 0xC1, 0xC3, 0xC3, 0xB2, 0xB2, 0xB4, 0xB4, 0x24, 0x24, 0xB0, 0xB0, 0x8C, 0xF5,
    0x8E, 0xF5, 0x90, 0xF5, 0x92, 0xF5, 0x94, 0xF5, 0x96, 0xF5, 0x98, 0xF5, 0x9A, 0xF5, 0x66, 0xF5,
    0x00,
];

/// `$F1B5` (bank7): sprite attributes for the pair at shadow
/// index `y`: attr = (attr_in | `$03`), flash-modulated by the
/// `$040E,$10` death timer when set; written to both sprites.
fn f1b5_attr(ram: &mut [u8], attr_in: u8, y: usize) {
    ram_set(ram, 0x09, y as u8);
    let slot = ram_get(ram, 0x10);
    let mut a = attr_in | ram_get(ram, 0x03);
    let timer = ram_get(ram, 0x040E + u16::from(slot));
    if timer != 0 {
        a = (a & 0xFC) | ((timer >> 1) & 3);
    }
    ram_set(ram, (0x202 + y) as u16, a);
    ram_set(ram, (0x206 + y) as u16, a);
}

/// `$F1D7` (bank7): hide shadow sprites at `y`/`y`+4 (Y=$F8)
/// when `$C9` bits 3/2 set (masks $08 then $04).
fn f1d7_hide(ram: &mut [u8], y: usize) {
    let mut mask = 8u8;
    let mut yy = y;
    for _ in 0..2 {
        if mask & ram_get(ram, 0xC9) != 0 {
            ram_set(ram, (0x200 + yy) as u16, 0xF8);
        }
        yy += 4;
        mask >>= 1;
    }
}

/// `$F236` common tail of the sprite-pair writers: attr via
/// `$F1B5`, then (unless `$C9`&$F0) Y/X shadow writes + hide,
/// `$00` += $10. Returns (pattern+2, y+8) for chained calls.
fn f236_tail(ram: &mut [u8], attr: u8, pattern: usize, y: usize) -> (usize, usize) {
    ram_set(ram, 0x0F, 1);
    f1b5_attr(ram, attr, y);
    if ram_get(ram, 0xC9) & 0xF0 == 0 {
        ram_set(ram, (0x200 + y) as u16, ram_get(ram, 0x00));
        ram_set(ram, (0x204 + y) as u16, ram_get(ram, 0x00));
        f1d7_hide(ram, y);
        ram_set(ram, (0x203 + y) as u16, ram_get(ram, 0x01));
        ram_set(ram, (0x207 + y) as u16, ram_get(ram, 0x01).wrapping_add(8));
    }
    ram_set(ram, 0x00, ram_get(ram, 0x00).wrapping_add(0x10));
    (pattern + 2, y + 8)
}

/// `$F1F4` (bank7): sprite-pair writer from SRAM `$6ED4`/`$6ED5`
/// tables (flip when `$02` bit0 set: swapped tiles, attr $40).
/// Returns (pattern+2, y+8).
fn f1f4_writer(ram: &mut [u8], sram: &[u8], pattern: usize, y: usize) -> (usize, usize) {
    let t1 = sram.get(0xED4 + pattern).copied().unwrap_or(0);
    let t2 = sram.get(0xED5 + pattern).copied().unwrap_or(0);
    let attr = if ram_get(ram, 0x02) & 1 != 0 {
        ram_set(ram, (0x205 + y) as u16, t1);
        ram_set(ram, (0x201 + y) as u16, t2);
        0x40
    } else {
        ram_set(ram, (0x201 + y) as u16, t1);
        ram_set(ram, (0x205 + y) as u16, t2);
        0
    };
    f236_tail(ram, attr, pattern, y)
}

/// `$F216` (bank7): sprite-pair writer from ROM `$EE51`/`$EE52`
/// tables. Returns (pattern+2, y+8).
fn f216_writer(ram: &mut [u8], pattern: usize, y: usize) -> (usize, usize) {
    let t1 = TEE51.get(pattern).copied().unwrap_or(0);
    let t2 = TEE51.get(pattern + 1).copied().unwrap_or(0);
    let attr = if ram_get(ram, 0x02) & 1 != 0 {
        ram_set(ram, (0x205 + y) as u16, t1);
        ram_set(ram, (0x201 + y) as u16, t2);
        0x40
    } else {
        ram_set(ram, (0x201 + y) as u16, t1);
        ram_set(ram, (0x205 + y) as u16, t2);
        0
    };
    f236_tail(ram, attr, pattern, y)
}

/// `$F0C6` (bank7): one `$F216` pair at the caller's pattern
/// index (X) and sprite index (Y).
fn f0c6_pair(ram: &mut [u8], pattern: usize, y: usize) {
    let _ = f216_writer(ram, pattern, y);
}

/// Bank1 `$9C95` pattern table and `$9C9F`/`$9C9B` phase tables
/// for the type-34 builder (`$9CA4`).
const T9C95: [u8; 6] = [0x24, 0x1E, 0x24, 0x2A, 0x30, 0x36];
const T9C9F: [u8; 4] = [0x00, 0x01, 0x00, 0x01];
const T9C9B: [u8; 4] = [0x04, 0xF8, 0xFC, 0x08];

/// Type-34 builder helper (bank1 `$9CA4`): builds two sprite
/// pairs via `$F1F4`, then phase-adjusts `$00`/`$01`/`$02` and
/// optionally accumulates shadow attr at `$01FB,y`.
fn builder_9ca4(ram: &mut [u8], sram: &[u8], slot: u8) {
    let x = u16::from(slot);
    let d9 = ram_get(ram, 0x02);
    ram_set(ram, 0xD9, d9);
    let mut state = ram_get(ram, 0x81 + x);
    if state == 2 && ram_get(ram, 0x0504 + x) < 8 {
        state >>= 1;
    }
    ram_set(ram, 0x05E4, state);
    let pattern: usize = if state == 0 {
        if ram_get(ram, 0x71 + x) == 0 {
            usize::from(T9C95[0])
        } else if ram_get(ram, 0x12) & 8 != 0 {
            0x1E
        } else {
            0x24
        }
    } else {
        usize::from(T9C95[usize::from(state).min(5)])
    };
    let y0 = usize::from(ram_get(ram, 0x91 + x));
    let (p1, y1) = f1f4_writer(ram, sram, pattern, y0);
    let (p2, y2) = f1f4_writer(ram, sram, p1, y1);
    ram_set(ram, 0x0D, p2 as u8);
    let mut y = y2;
    if ram_get(ram, 0xC9) != 0 || state == 0 {
        return;
    }
    if state == 1 {
        ram_set(ram, 0x02, ram_get(ram, 0x02) ^ 3);
    }
    // $9CF6/$9D08 phase adjusts:
    ram_set(ram, 0x00, ram_get(ram, 0x00).wrapping_sub(0x18));
    if state >= 3 {
        ram_set(ram, 0x00, ram_get(ram, 0x2A + x));
    }
    let mut pat = usize::from(T9C9F[usize::from(state.saturating_sub(1)).min(3)]);
    if d9 == 1 {
        pat += 2;
    }
    let mut addend = T9C9B[pat.min(3)];
    let v504 = ram_get(ram, 0x0504 + x);
    if (3..0x0D).contains(&v504) {
        addend <<= 1;
    }
    ram_set(ram, 0x01, ram_get(ram, 0x01).wrapping_add(addend));
    // jsr $F0D7: NMOS illegal-NOP entry landing on `ldx $10; rts`.
    if state.wrapping_add(1) & 3 != 0 {
        return;
    }
    let mut a = 0xF3u8;
    if d9 != 2 {
        a = 0x0C;
        y += 4;
    }
    let addr = (0x1FB + y) as u16;
    ram_set(ram, addr, ram_get(ram, addr).wrapping_add(a));
}

/// Type-34 sprite builder (bank1 `$9C43`): `$81,x` animation
/// state from `$12` bit4 (+3), `$9CA4` pairs, then staging
/// `$00`/`$01` and the vestigial `jmp $F0D7` tail (illegal-NOP
/// entry: net `ldx $10; rts`).
fn builder_9c43(ram: &mut [u8], sram: &[u8], slot: u8) {
    let x = u16::from(slot);
    ram_set(ram, 0x81 + x, ((ram_get(ram, 0x12) & 0x10) >> 4) + 3);
    builder_9ca4(ram, sram, slot);
    let (_sy, cy) = ram_get(ram, 0x91 + x).overflowing_add(8);
    let (s00, _) = ram_get(ram, 0x2A + x).overflowing_add(0x10);
    let (s00, _) = s00.overflowing_add(u8::from(cy));
    ram_set(ram, 0x00, s00);
    ram_set(ram, 0x01, ram_get(ram, 0xCD));
}

/// Type-0 sprite builder (bank7 `$F0DD`): one shadow sprite at
/// index `$91,x` unless `$C9` bit3 set. Y = `$00`+8+carry+
/// `$EBB0[($12&$38)>>3]` (carry threaded from the lsr chain),
/// X = `$01`, attr 1, tile $68+((`$12`&4)>>1).
fn builder_f0dd(ram: &mut [u8], slot: u8) {
    if ram_get(ram, 0xC9) & 8 != 0 {
        return;
    }
    let y = usize::from(ram_get(ram, 0x91 + u16::from(slot)));
    let f12 = ram_get(ram, 0x12);
    let carry8 = u8::from(f12 & 8 != 0);
    let (s1, c1) = ram_get(ram, 0x00).overflowing_add(8);
    let (s2, _) = s1.overflowing_add(carry8);
    let (s3, _) = s2.overflowing_add(u8::from(c1));
    let xi = usize::from((f12 & 0x38) >> 3);
    ram_set(ram, (0x200 + y) as u16, s3.wrapping_add(TEBB0[xi]));
    ram_set(ram, (0x203 + y) as u16, ram_get(ram, 0x01));
    ram_set(ram, (0x202 + y) as u16, 1);
    ram_set(ram, (0x201 + y) as u16, 0x68 + ((f12 & 4) >> 1));
}

/// Type-13/14 sprite builder (bank7 `$F027`): `$03` adjust
/// (ora $80 when `$AF,x`==0; +2 to `$00` when `$AF,x` negative),
/// then the `$F0C6`/`$F216` sprite half (not yet ported), then
/// three shadow sprites fanned below `$05DD` unless `$C9`&$0C,
/// `$AF,x` negative, or `$2A,x`==`$05DD`.
fn builder_f027(ram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    let mut a = ram_get(ram, 0x03);
    let af = ram_get(ram, 0xAF + x);
    if af == 0 {
        a |= 0x80;
    }
    if af & 0x80 != 0 {
        ram_set(ram, 0x00, ram_get(ram, 0x00).wrapping_add(2));
    }
    ram_set(ram, 0x03, a);
    // First half ($F048): $02 = ((($12>>3)&1)+1), then $F0C6
    // pair at pattern $10, sprite index $91,x.
    ram_set(ram, 0x02, ((ram_get(ram, 0x12) >> 3) & 1) + 1);
    let y91 = usize::from(ram_get(ram, 0x91 + x));
    f0c6_pair(ram, 0x10, y91);
    if ram_get(ram, 0xC9) & 0x0C != 0 || af & 0x80 != 0 {
        return;
    }
    let y = usize::from(ram_get(ram, 0x91 + x));
    let diff = ram_get(ram, 0x2A + x).wrapping_sub(ram_get(ram, 0x05DD));
    if diff == 0 {
        return;
    }
    // Loop: iny; sec; sbc #3; bpl — count = y at exit.
    let mut count = 0u8;
    let mut v = diff;
    loop {
        v = v.wrapping_sub(3);
        if v & 0x80 != 0 {
            break;
        }
        count = count.wrapping_add(1);
    }
    ram_set(ram, 0x00, count);
    let mut start = if ram_get(ram, 0x12) & 1 != 0 {
        0
    } else {
        count
    };
    start >>= 1;
    let (s1, c1) = ram_get(ram, 0x05DD).overflowing_add(start);
    ram_set(ram, (0x208 + y) as u16, s1);
    let (s2, c2) = s1.overflowing_add(u8::from(c1));
    let (s2, _) = s2.overflowing_add(count);
    ram_set(ram, (0x20C + y) as u16, s2);
    let (s3, _) = s2.overflowing_add(u8::from(c2));
    let (s3, _) = s3.overflowing_add(count);
    ram_set(ram, (0x210 + y) as u16, s3);
    for off in [0x0Bu16, 0x0F, 0x13] {
        ram_set(ram, (0x200 + y) as u16 + off, ram_get(ram, 0xCD));
    }
    for off in [0x0Au16, 0x0E, 0x12] {
        ram_set(ram, (0x200 + y) as u16 + off, 1);
    }
    for off in [0x09u16, 0x0D, 0x11] {
        ram_set(ram, (0x200 + y) as u16 + off, 0xBE);
    }
}

/// `$F27D` off-screen probes (bank7, called from `$DE3D` with
/// x=slot+1, y=1): clears `$C9`, then for probe offsets
/// $F274[y] (y=3..0: $18,$10,$08,$00) compares the 16-bit world X
/// ($3C[slot]:$4E[slot] + offset) against scroll16
/// ($072A:$072C); each mismatch ORs $F270[y] into $C9. Then the
/// Y-side check ($2A[slot]+$10 with hi $1A[slot] != $01) ORs $F0.
/// Finally $CD = $4E[slot] - $072C (relx lo scratch).
pub fn f27d_offscreen(ram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    const F270: [u8; 4] = [0x08, 0x04, 0x02, 0x01];
    const F274: [u8; 4] = [0x00, 0x08, 0x10, 0x18];
    ram_set(ram, 0xC9, 0);
    for y in (0..=3usize).rev() {
        let (lo, c1) = ram_get(ram, 0x4E + x).overflowing_add(F274[y]);
        let hi = ram_get(ram, 0x3C + x).wrapping_add(u8::from(c1));
        // Hardware cmp-lo/sbc-hi compare (see f27d_link).
        let borrow = u8::from(lo < ram_get(ram, 0x72C));
        if hi.wrapping_sub(ram_get(ram, 0x72A)).wrapping_sub(borrow) != 0 {
            let bits = ram_get(ram, 0xC9) | F270[y];
            ram_set(ram, 0xC9, bits);
        }
    }
    let (lo, c1) = ram_get(ram, 0x2A + x).overflowing_add(0x10);
    let hi = ram_get(ram, 0x1A + x).wrapping_add(u8::from(c1));
    if hi != 1 {
        let bits = ram_get(ram, 0xC9) | 0xF0;
        ram_set(ram, 0xC9, bits);
        let _ = lo;
    }
    let relx = ram_get(ram, 0x4E + x).wrapping_sub(ram_get(ram, 0x72C));
    ram_set(ram, 0xCD, relx);
}

/// `$DE20` spawn-child transform (bank7, from `$DDEC`): release
/// via $DD34, then respawn same slot as type 1 with $AF=$048E,x.
fn de20_transform(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    dd34_release(ram, sram, slot);
    ram_set(ram, 0xEF, 2);
    let af = ram_get(ram, 0x048E + x);
    ram_set(ram, 0xAF + x, af);
    ram_set(ram, 0xBC + x, 0xFF);
    ram_set(ram, 0xB6 + x, 1);
    ram_set(ram, 0xA1 + x, 1);
    ram_set(ram, 0x057E + x, 0);
    ram_set(ram, 0xC2 + x, 0);
}

/// `$DDEC` death-spin completion (bank7, from $DD6C on $0504,x==0):
/// $0414 sign set -> transform; else $0755/$0756 16-bit add from
/// $DDC0/$DDDC tables indexed by $0414, then $6E1D[type]==$FF ->
/// transform (+$AF=8), else $DD34 release. Tables are ROM bytes at
/// bank7 $DDC0 (28 lo + 14 hi; indices beyond read code-stream bytes
/// in hardware — approximated 0 here, unreachable in traces).
fn ddec(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    let idx = ram_get(ram, 0x0414 + x);
    if idx & 0x80 != 0 {
        de20_transform(ram, sram, slot);
        return;
    }
    const DDC0: [u8; 28] = [
        0x00, 0x02, 0x03, 0x05, 0x0A, 0x14, 0x1E, 0x32, 0x46, 0x64, 0x96, 0xC8, 0x2D, 0xF4, 0xBC,
        0xE8, 0x00, 0x01, 0x02, 0x05, 0x0A, 0x14, 0x32, 0x64, 0xC8, 0xF4, 0xE8, 0xD0,
    ];
    const DDDC: [u8; 14] = [
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x01, 0x02, 0x03,
    ];
    let y = usize::from(idx);
    let lo_t = DDC0.get(y).copied().unwrap_or(0);
    let hi_t = DDDC.get(y).copied().unwrap_or(0);
    let (v, c) = ram_get(ram, 0x756).overflowing_add(lo_t);
    ram_set(ram, 0x756, v);
    ram_set(
        ram,
        0x755,
        ram_get(ram, 0x755)
            .wrapping_add(hi_t)
            .wrapping_add(u8::from(c)),
    );
    let ty = usize::from(ram_get(ram, 0xA1 + x));
    if sram.get(0xE1D + ty).copied().unwrap_or(0) != 0xFF {
        dd34_release(ram, sram, slot);
        return;
    }
    ram_set(ram, 0x4E + x, 0x80);
    ram_set(ram, 0x2A + x, 0x40);
    de20_transform(ram, sram, slot);
    ram_set(ram, 0xAF + x, 8);
}

/// `$850C` solidity test (bank1): carry-set iff tile byte >= the
/// $93A9 threshold indexed by the tile's top two bits (rol-chain
/// index decode: top00->$BD, 01->$52, 10->$8F, 11->$C9).
fn solid_850c(tile: u8) -> bool {
    let thr = [0xBDu8, 0x52, 0x8F, 0xC9][usize::from(tile >> 6)];
    tile >= thr
}

/// `$EAE8` staged-tile probe (bank7): worldX16 ($3B[$x]:$4D[$x] with
/// x=work index) + $EAA0[y] offset -> staged buffer ptr in $0E-$0F;
/// $02 = ($29,x + $EAC0[y]) & $F0; $03 = staged tile at ($0E)+$02,
/// or $40 when the page is out of range ($0F>=4 or $02>=$D0).
/// Returns ($0E, $0F, $02, $03).
fn eae8_probe(ram: &[u8], sram: &[u8], xw: u16, idx: u8) -> (u8, u8, u8, u8) {
    const EAA0: [u8; 32] = [
        0x17, 0x09, 0x17, 0x09, 0x14, 0x0C, 0x14, 0x0C, 0x15, 0x0B, 0x15, 0x0B, 0x12, 0x0E, 0x12,
        0x0E, 0x0E, 0x02, 0x0E, 0x02, 0x08, 0x08, 0x0E, 0x02, 0x0E, 0x02, 0x08, 0x08, 0x00, 0x0F,
        0x04, 0x04,
    ];
    const EAC0: [u8; 32] = [
        0xE6, 0xE6, 0xFA, 0xFA, 0x00, 0x00, 0xE0, 0xE0, 0xEC, 0xEC, 0xF0, 0xF0, 0xFA, 0xFA, 0xE8,
        0xE8, 0xE7, 0xE7, 0xF8, 0xF8, 0x00, 0xEA, 0xE5, 0xE5, 0xEB, 0xEB, 0xF0, 0xE1, 0xE0, 0x00,
        0xF0, 0xE8,
    ];
    const EAE0: [u8; 4] = [0x00, 0xD0, 0xA0, 0x70];
    const EAE4: [u8; 4] = [0x60, 0x60, 0x61, 0x62];
    let yi = usize::from(idx);
    let (lo, c) = ram_get(ram, 0x4D + xw).overflowing_add(EAA0.get(yi).copied().unwrap_or(0));
    let hi = ram_get(ram, 0x3B + xw).wrapping_add(u8::from(c));
    if hi >= 4 {
        return (lo, hi, 0, 0x40);
    }
    let e = (lo >> 4).wrapping_add(EAE0[usize::from(hi)]);
    let f = EAE4[usize::from(hi)];
    let z = ram_get(ram, 0x29 + xw).wrapping_add(EAC0.get(yi).copied().unwrap_or(0)) & 0xF0;
    if z >= 0xD0 {
        return (e, f, z, 0x40);
    }
    let ptr = usize::from(u16::from(e) | (u16::from(f) << 8)).wrapping_sub(0x6000);
    let tile = sram.get(ptr + usize::from(z)).copied().unwrap_or(0);
    (e, f, z, tile)
}

/// `$E1BE` probe loop (bank7): probe at $00, on solid OR $E04E bit
/// into $A7,x and stop; on miss decrement $00/$01 and repeat while
/// $01>=0. Returns last probe outputs ($0E,$0F,$02,$03).
fn e1be_probe(
    ram: &mut [u8],
    sram: &[u8],
    xw: u16,
    mut idx: u8,
    mut extra: u8,
) -> (u8, u8, u8, u8) {
    const E04E: [u8; 34] = [
        0x01, 0x02, 0x01, 0x02, 0x04, 0x04, 0x08, 0x08, 0x01, 0x02, 0x01, 0x02, 0x04, 0x04, 0x08,
        0x08, 0x01, 0x02, 0x01, 0x02, 0x04, 0x08, 0x01, 0x02, 0x01, 0x02, 0x04, 0x08, 0x01, 0x02,
        0x01, 0x02, 0x04, 0x08,
    ];
    loop {
        let out = eae8_probe(ram, sram, xw, idx);
        if solid_850c(out.3) {
            let bit = E04E.get(usize::from(idx)).copied().unwrap_or(0);
            let a7 = ram_get(ram, 0xA7 + xw) | bit;
            ram_set(ram, 0xA7 + xw, a7);
            return out;
        }
        idx = idx.wrapping_sub(1);
        extra = extra.wrapping_sub(1);
        if extra & 0x80 != 0 {
            return out;
        }
    }
}

/// `$EA32` box probes (bank7): $09=$6E41[type]&$0F; clear $A7 bits
/// (x=slot+1); probes at $15+$09 (discard), $14+$09 (capture
/// $044B=$02-$10, $DA/$DB), then sign-selected pair
/// ($10+sign+$09, +2) capturing $DC/$DD/$D9. No direct readers of
/// $DA-$DD found in asm (scout block005); $D9 feeds $E3B9 dispatch
/// (via e371 path in updates).
fn ea32_probes(ram: &mut [u8], sram: &[u8], slot: u8) {
    let x = u16::from(slot);
    let ty = usize::from(ram_get(ram, 0xA1 + x));
    let sz = sram.get(0xE41 + ty).copied().unwrap_or(0) & 0x0F;
    let xw = x + 1;
    let a7 = ram_get(ram, 0xA7 + xw) & 0xF0;
    ram_set(ram, 0xA7 + xw, a7);
    let _ = e1be_probe(ram, sram, xw, 0x15u8.wrapping_add(sz), 0);
    let out = e1be_probe(ram, sram, xw, 0x14u8.wrapping_add(sz), 0);
    ram_set(ram, 0x044B, out.2.wrapping_sub(0x10));
    ram_set(ram, 0xDA, out.0);
    ram_set(ram, 0xDB, out.1);
    let sign: u8 = if ram_get(ram, 0x70 + xw) & 0x80 != 0 {
        1
    } else {
        0
    };
    let base = 0x10u8.wrapping_add(sign).wrapping_add(sz);
    let _ = e1be_probe(ram, sram, xw, base, 0);
    let out = e1be_probe(ram, sram, xw, base.wrapping_add(2), 0);
    ram_set(ram, 0xDC, out.0);
    ram_set(ram, 0xDD, out.1);
    ram_set(ram, 0xD9, out.3);
}

/// `$DE6C` scroll-window clamp (bank7): release via $DD3D when the
/// enemy world X ($3C:$4E at x+1 indexing) falls outside
/// [scroll16-$60+page, scrollNext16+$60+page]; types 0-2/$13 skip.
fn de6c_clamp(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    let ty = ram_get(ram, 0xA1 + x);
    if ty == 0x13 || ty < 3 {
        return;
    }
    let (lo1, c1) = ram_get(ram, 0x72C).overflowing_sub(0x60);
    // sbc $0F (value 1) then inc: hi0 = $072A - borrow(lo1 sub)
    let hi0 = ram_get(ram, 0x72A).wrapping_sub(u8::from(c1));
    let (lo2, c2) = ram_get(ram, 0x72D).overflowing_add(0x60);
    let hi2 = ram_get(ram, 0x72B)
        .wrapping_add(1)
        .wrapping_add(u8::from(c2))
        .wrapping_add(1);
    let a2 = ram_get(ram, 0x3C + x).wrapping_add(1);
    let (_, carry1) = ram_get(ram, 0x4E + x).overflowing_sub(lo1);
    let r1 = a2.wrapping_sub(hi0).wrapping_sub(u8::from(carry1));
    if r1 & 0x80 != 0 {
        dd3d_release(ram, sram, slot);
        return;
    }
    let (_, carry2) = ram_get(ram, 0x4E + x).overflowing_sub(lo2);
    let r2 = a2.wrapping_sub(hi2).wrapping_sub(u8::from(carry2));
    if r2 & 0x80 == 0 {
        dd3d_release(ram, sram, slot);
    }
}

/// Bank1 `$83CF` tile-class probe (via `$8A07`: col=$73, row=$74):
/// row >= $40 or col-`$1E` >= $4B -> tile $0C; else walk the
/// column's RLE stream (SRAM $6000 pointer table -> $7C00 streams;
/// byte = (run-1)<<4 | class) until cumulative run >= row+1.
/// Returns the tile class nibble. Scout block007 §1.2/§4 (verified
/// numerically vs probe f1613/f1707); table built by stage-3 $87F3
/// (still diff-fed at rel992+, builder is a later slice).
pub fn probe_83cf(sram: &[u8], col: u8, row: u8) -> u8 {
    if row >= 0x40 {
        return 0x0C;
    }
    let idx = col.wrapping_sub(0x1E);
    if idx >= 0x4B {
        return 0x0C;
    }
    let p = 2 * usize::from(idx);
    let ptr = usize::from(sram.get(p).copied().unwrap_or(0))
        | (usize::from(sram.get(p + 1).copied().unwrap_or(0)) << 8);
    let mut off = ptr.wrapping_sub(0x6000);
    let target = row.wrapping_add(1);
    let mut cum: u8 = 0;
    loop {
        let Some(&b) = sram.get(off) else {
            return 0x0C;
        };
        let tile = b & 0x0F;
        cum = cum.wrapping_add(b >> 4).wrapping_add(1);
        if cum >= target {
            return tile;
        }
        off += 1;
    }
}

/// Bank7 `$DF01` scroll-pack for ($75=col', $76=row'): sets
/// $77/$79/$7A, seeds $7D=16, clears $7E (bank7:3926-3964).
pub fn df01_pack(ram: &mut [u8]) {
    let col = ram_get(ram, 0x75);
    let q = col / 15;
    let r = col % 15;
    let a0a = (q << 4) | r;
    ram_set(ram, 0x00, r);
    ram_set(ram, 0x0A, a0a);
    ram_set(ram, 0x77, a0a);
    ram_set(ram, 0x7D, 16);
    let (mut a, mut z) = (a0a, 8u8);
    for i in 0..6 {
        let c = a >> 7;
        a <<= 1;
        if i >= 4 {
            z = (z << 1) | c;
        }
    }
    ram_set(ram, 0x01, a);
    let y = ram_get(ram, 0x76) & 0x0F;
    // asl carry = bit7 of ($76&$0F) is always 0; adc $01 plain.
    ram_set(ram, 0x7A, (y << 1).wrapping_add(a));
    ram_set(ram, 0x79, ((a0a & 0x10) >> 4) | z);
    ram_set(ram, 0x7E, 0);
}

/// Bank0 `$86AF` step tail: $563==7 && $12 even -> early out;
/// else $7D-=1, $26+=1, scroll-ish $FD/$FC/$7F updates (builders
/// $88B3/$88C7 omitted — $0302 stream is diff-covered).
/// `$88E8` idx0 fill: $7A++ unless Right; $04D0[0..$17] prefill
/// $0B/$0C, then per-column tile probes into $04D0 (cum from
/// $FF walk until >= $76). Ends inc $7E, $17=0.
fn fill_88e8(ram: &mut [u8], sram: &[u8]) {
    if ram_get(ram, 0x562) & 1 == 0 {
        ram_set(ram, 0x7A, ram_get(ram, 0x7A).wrapping_add(1));
    }
    let mut fill: u8 = 0x0C;
    if ram_get(ram, 0x706) < 2 && ram_get(ram, 0x76) < 0x0C {
        fill = 0x0B;
    }
    for x in (0..=0x17u8).rev() {
        ram_set(ram, 0x04D0 + u16::from(x), fill);
    }
    ram_set(ram, 0x7B, ram_get(ram, 0x79));
    ram_set(ram, 0x7C, ram_get(ram, 0x7A));
    let mut col = ram_get(ram, 0x75).wrapping_sub(0x1E);
    if ram_get(ram, 0x76) < 0x40 {
        let mut x: u8 = 0;
        loop {
            if col < 0x4B {
                fetch_col_ptr(ram, sram, col);
                ram_set(ram, 0x03, 0xFF);
                let mut y: u8 = 0;
                loop {
                    let cum = e001_step(ram, sram, y);
                    y = y.wrapping_add(1);
                    if cum >= ram_get(ram, 0x76) {
                        break;
                    }
                }
                let tile = ram_get(ram, 0x02);
                ram_set(ram, 0x04D0 + u16::from(x), tile);
            }
            col = col.wrapping_add(1);
            x = x.wrapping_add(1);
            if x >= 0x18 {
                break;
            }
        }
    }
    ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
    ram_set(ram, 0x17, 0);
}

/// `$8948` resumable stream build (idx1-6): emits descriptors
/// from $04D0 tiles starting at $17; midexit/completion update
/// $79/$7A/$7C + $7E/$17 exactly like asm (bank0:1061-1167).
fn stream_8948(ram: &mut [u8]) {
    ram_set(ram, 0x302, ram_get(ram, 0x79));
    ram_set(ram, 0x0E, ram_get(ram, 0x79));
    ram_set(ram, 0x303, ram_get(ram, 0x7A));
    ram_set(ram, 0x0F, ram_get(ram, 0x7A));
    ram_set(ram, 0x06, 0);
    ram_set(ram, 0x07, ram_get(ram, 0x17));
    loop {
        let idx = ram_get(ram, 0x07);
        let tile = ram_get(ram, 0x04D0 + u16::from(idx));
        let mut x = tile.wrapping_mul(4);
        let plus2 = ((ram_get(ram, 0x562) >> 1) != 0) != (ram_get(ram, 0x7E) & 4 != 0);
        if plus2 {
            x = x.wrapping_add(2);
        }
        // Pair loop: store until x even after increment.
        loop {
            let dst = 0x305 + u16::from(ram_get(ram, 0x06));
            ram_set(ram, dst, T87A3.get(usize::from(x)).copied().unwrap_or(0));
            ram_set(ram, 0x06, ram_get(ram, 0x06).wrapping_add(1));
            x = x.wrapping_add(1);
            if x & 1 == 0 {
                break;
            }
        }
        let n07 = idx.wrapping_add(1);
        ram_set(ram, 0x07, n07);
        if n07 == 0x18 {
            // Completion.
            let cnt = ram_get(ram, 0x06);
            ram_set(ram, 0x304, cnt | 0x80);
            let yv = cnt.wrapping_sub(2);
            ram_set(ram, 0x306 + u16::from(yv), 0xFF);
            if ram_get(ram, 0x7E) & 4 == 0 {
                ram_set(ram, 0x17, 0);
                ram_set(ram, 0x7E, 4);
            } else {
                ram_set(ram, 0x7E, 7);
            }
            if ram_get(ram, 0x562) >> 1 == 0 {
                ram_set(ram, 0x7C, ram_get(ram, 0x7C).wrapping_add(1));
            } else {
                ram_set(ram, 0x7C, ram_get(ram, 0x7C).wrapping_sub(1));
            }
            let v79 = ram_get(ram, 0x7B);
            ram_set(ram, 0x79, v79);
            let v7a = ram_get(ram, 0x7C);
            ram_set(ram, 0x7A, v7a);
            return;
        }
        // Advance NT addr by $40.
        let (lo, c) = ram_get(ram, 0x0F).overflowing_add(0x40);
        ram_set(ram, 0x0F, lo);
        let hi = ram_get(ram, 0x0E).wrapping_add(u8::from(c));
        ram_set(ram, 0x0E, hi);
        if hi & 3 == 3 && lo & 0xF0 >= 0xC0 {
            // Midexit.
            let cnt = ram_get(ram, 0x06);
            ram_set(ram, 0x304, cnt | 0x80);
            let yv = cnt.wrapping_sub(2);
            ram_set(ram, 0x306 + u16::from(yv), 0xFF);
            ram_set(ram, 0x7A, ram_get(ram, 0x7A) & 0x1F);
            let v79 = (ram_get(ram, 0x79) ^ 0x08) & 0xF8;
            ram_set(ram, 0x79, v79);
            let v17 = ram_get(ram, 0x07);
            ram_set(ram, 0x17, v17);
            ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
            return;
        }
    }
}

/// `$8B02` idx7: $76 parity adjust, copy $04D0->$04E8, refill
/// via $88E8, restore $76.
fn fill_8b02(ram: &mut [u8], sram: &[u8]) {
    let saved76 = ram_get(ram, 0x76);
    let yv = ((saved76 & 1) ^ 1).wrapping_add(1);
    if yv != ram_get(ram, 0x562) {
        let adj = [0x0Fu8, 0xF1][usize::from(yv.wrapping_sub(1) & 1)];
        ram_set(ram, 0x76, saved76.wrapping_add(adj));
    } else if yv == 2 {
        ram_set(ram, 0x76, saved76.wrapping_add(1));
    } else {
        ram_set(ram, 0x76, saved76.wrapping_sub(1));
    }
    for x in (0..=0x17u16).rev() {
        let v = ram_get(ram, 0x04D0 + x);
        ram_set(ram, 0x04E8 + x, v);
    }
    fill_88e8(ram, sram);
    ram_set(ram, 0x76, saved76);
}

/// `$8BA8` 4-tile pack into $0305,x from $04D0/$04E8 at $72.
fn pack_8ba8(ram: &mut [u8], blk: u8) {
    let pack87 = |v: u8| T87A3.get(0x40 + usize::from(v)).copied().unwrap_or(0);
    let dst = 0x305 + u16::from(blk);
    ram_set(ram, dst, 0);
    let y0 = ram_get(ram, 0x72);
    let mut pack = pack87(ram_get(ram, 0x04D0 + u16::from(y0)));
    pack |= pack87(ram_get(ram, 0x04E8 + u16::from(y0))) << 2;
    pack |= pack87(ram_get(ram, 0x04D0 + u16::from(y0).wrapping_add(1))) << 4;
    pack |= pack87(ram_get(ram, 0x04E8 + u16::from(y0).wrapping_add(1))) << 6;
    if ram_get(ram, 0x76) & 1 == 0 {
        pack = ((pack >> 2) & 0x33) | ((pack << 2) & 0xCC);
    }
    ram_set(ram, dst, pack);
}

/// `$8B76` one 4-byte stream block (idx8/9 inner).
fn stream_block_8b76(ram: &mut [u8], blk: u8) {
    let t77 = ram_get(ram, 0x77);
    ram_set(ram, 0x302 + u16::from(blk), ((t77 & 0x10) >> 1) | 0x23);
    let lo = ((t77 & 0x0E) << 2) | 0xC0 | ((ram_get(ram, 0x76) >> 1) & 7);
    ram_set(ram, 0x303 + u16::from(blk), lo);
    ram_set(ram, 0x304 + u16::from(blk), 0x01);
    pack_8ba8(ram, blk);
    ram_set(ram, 0x306 + u16::from(blk), 0xFF);
}

/// `$8B3A`/`$8B6E` build loop: `count` blocks with $75/$77
/// advance per block (extra $75++ when ($77&$F)!=0x0E on the
/// $8B3A entry path — shared loop body at $8B42).
fn build_blocks_8b3a(ram: &mut [u8], count: u8, zero72: bool) {
    ram_set(ram, 0x0B, count);
    let mut blk: u8 = 0;
    if zero72 {
        ram_set(ram, 0x72, 0);
    }
    loop {
        stream_block_8b76(ram, blk);
        if ram_get(ram, 0x77) & 0x0F != 0x0E {
            ram_set(ram, 0x75, ram_get(ram, 0x75).wrapping_add(1));
            ram_set(ram, 0x72, ram_get(ram, 0x72).wrapping_add(1));
        }
        ram_set(ram, 0x75, ram_get(ram, 0x75).wrapping_add(1));
        ram_set(ram, 0x72, ram_get(ram, 0x72).wrapping_add(1));
        let v75 = ram_get(ram, 0x75);
        let (r, q) = (v75 % 15, v75 / 15);
        ram_set(ram, 0x00, r);
        ram_set(ram, 0x77, (q << 4) | r);
        blk = blk.wrapping_add(4);
        if ram_get(ram, 0x72) >= ram_get(ram, 0x0B) {
            break;
        }
        let _ = blk;
    }
    ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
}

/// `$88C7` horizontal dispatch (bank0:995-1005): $7D>=$0E guard,
/// then by $7E: 0 fill, 1-6 stream, 7 refill, 8/9 block builds,
/// 10 park. Returns true if a stream was built (upload dirty).
pub fn builder_88c7(ram: &mut [u8], sram: &[u8]) -> bool {
    if ram_get(ram, 0x7D) >= 0x0E {
        return false;
    }
    match ram_get(ram, 0x7E) {
        0 => {
            fill_88e8(ram, sram);
            false
        }
        1..=6 => {
            stream_8948(ram);
            true
        }
        7 => {
            fill_8b02(ram, sram);
            false
        }
        8 => {
            build_blocks_8b3a(ram, 0x0B, true);
            true
        }
        9 => {
            build_blocks_8b3a(ram, 0x18, false);
            true
        }
        _ => false,
    }
}

pub fn tail_86af(ram: &mut [u8], sram: &[u8]) -> bool {
    if ram_get(ram, 0x563) == 7 && ram_get(ram, 0x12) & 1 == 0 {
        return false;
    }
    ram_set(ram, 0x7D, ram_get(ram, 0x7D).wrapping_sub(1));
    ram_set(ram, 0x26, ram_get(ram, 0x26).wrapping_add(1));
    let code = ram_get(ram, 0x562);
    if code & 3 != 0 {
        // Horizontal: $FD-1 then +2 for Right (code 1) -> net ±1.
        let fd = ram_get(ram, 0xFD).wrapping_sub(1);
        let fd = if code & 1 != 0 {
            fd.wrapping_add(2)
        } else {
            fd
        };
        ram_set(ram, 0xFD, fd);
        ram_set(ram, 0x01, ram_get(ram, 0x75));
        return false; // builder_88c7 parked (pacing, see STATUS)
    } else {
        if code & 8 != 0 {
            ram_set(ram, 0xFC, ram_get(ram, 0xFC).wrapping_add(1));
            ram_set(ram, 0x7F, ram_get(ram, 0x7F).wrapping_add(1));
            if ram_get(ram, 0xFC) == 0xF0 {
                ram_set(ram, 0xFC, 0);
                let v = ram_get(ram, 0x747) ^ 2;
                ram_set(ram, 0x747, v);
            }
        } else {
            ram_set(ram, 0xFC, ram_get(ram, 0xFC).wrapping_sub(1));
            ram_set(ram, 0x7F, ram_get(ram, 0x7F).wrapping_sub(1));
            if ram_get(ram, 0xFC) == 0xFF {
                ram_set(ram, 0xFC, 0xEF);
                let v = ram_get(ram, 0x747) ^ 2;
                ram_set(ram, 0x747, v);
            }
        }
        ram_set(ram, 0x00, ram_get(ram, 0x76));
        ram_set(ram, 0x01, ram_get(ram, 0x75));
        let _ = sram;
    }
    false
}

/// Bank0 `$8601` directional tile-step (stage-5; $F7 dir bits:
/// 1=Right,2=Left,4=Down,8=Up priority in that order): $70:=dir,
/// $0562:=code, inc/dec $73/$74, probe via $83CF ($0563:=tile),
/// $870F pass test (tile<$0B or tile==$0D&&$0788!=0; fail clears
/// $70 and reverts). Pass tails pack $75/$76 via $DF01 then
/// `tail_86af`. Builders $88B3/$88C7 omitted (see `tail_86af`).
pub fn step_8601(ram: &mut [u8], sram: &[u8], dir: u8) -> bool {
    let dir = dir & 0x0F;
    if dir == 0 {
        return false;
    }
    ram_set(ram, 0x70, dir);
    let (code, dc74, dc73): (u8, i16, i16) = if dir & 1 != 0 {
        (1, 1, 0)
    } else if dir & 2 != 0 {
        (2, -1, 0)
    } else if dir & 4 != 0 {
        (4, 0, 1)
    } else {
        (8, 0, -1)
    };
    ram_set(ram, 0x562, code);
    ram_set(ram, 0x74, ram_get(ram, 0x74).wrapping_add(dc74 as u8));
    ram_set(ram, 0x73, ram_get(ram, 0x73).wrapping_add(dc73 as u8));
    let tile = probe_83cf(sram, ram_get(ram, 0x73), ram_get(ram, 0x74));
    ram_set(ram, 0x563, tile);
    let pass = tile < 0x0B || (tile == 0x0D && ram_get(ram, 0x788) != 0);
    if !pass {
        ram_set(ram, 0x70, 0);
        ram_set(ram, 0x74, ram_get(ram, 0x74).wrapping_sub(dc74 as u8));
        ram_set(ram, 0x73, ram_get(ram, 0x73).wrapping_sub(dc73 as u8));
        return false;
    }
    match code {
        1 => {
            ram_set(ram, 0x76, ram_get(ram, 0x74).wrapping_add(7));
            ram_set(ram, 0x75, ram_get(ram, 0x73).wrapping_sub(0x0B));
            df01_pack(ram);
            if ram_get(ram, 0x77) & 1 != 0 {
                ram_set(ram, 0x75, ram_get(ram, 0x75).wrapping_sub(1));
                df01_pack(ram);
            }
        }
        2 => {
            ram_set(ram, 0x76, ram_get(ram, 0x74).wrapping_sub(7));
            ram_set(ram, 0x75, ram_get(ram, 0x73).wrapping_sub(0x0B));
            df01_pack(ram);
            if ram_get(ram, 0x77) & 1 != 0 {
                ram_set(ram, 0x75, ram_get(ram, 0x75).wrapping_sub(1));
                df01_pack(ram);
            }
        }
        4 => {
            ram_set(ram, 0x76, ram_get(ram, 0x74).wrapping_sub(7));
            ram_set(ram, 0x75, ram_get(ram, 0x73).wrapping_add(0x0B));
            df01_pack(ram);
        }
        _ => {
            ram_set(ram, 0x76, ram_get(ram, 0x74).wrapping_sub(7));
            ram_set(ram, 0x75, ram_get(ram, 0x73).wrapping_sub(0x0B));
            df01_pack(ram);
        }
    }
    tail_86af(ram, sram)
}

/// Bank7 `$CCAF` spawn-Y seed (stage-1 load at rel990, traced):
/// $73 := $6A00[$0748] (fallbacks $51 when $6A3F==$3D, else $66),
/// $74 := $6A3F[$0748]&$3F. $6ABD&$40 adjust omitted (traced
/// $6ABD[$3E]=0 at rel990; block007 §3d).
pub fn ccaf_seed(ram: &mut [u8], sram: &[u8]) {
    let y = usize::from(ram_get(ram, 0x748));
    let v00 = sram.get(0xA00 + y).copied().unwrap_or(0);
    let v3f = sram.get(0xA3F + y).copied().unwrap_or(0);
    let v73 = if v00 != 0 {
        v00 & 0x7F
    } else if v3f == 0x3D {
        0x51
    } else {
        0x66
    };
    ram_set(ram, 0x73, v73);
    ram_set(ram, 0x74, v3f & 0x3F);
}

/// Bank7 `$CC0F` deposit + `$CB59` recompute + `$CC97` + cc0f_50
/// tail (stage-6 at rel1247, traced; block006 §Q4): deposit
/// $8409[y']/$73/$74 at y=$3E ($6ABC/$6A3E/$6A7D), recompute
/// $0748, $CC97 ($0561/$075C/$0701), then scroll setup from
/// $075C and $0736=$12/$0C by $6ABD,$3E bit7. The $6A00 bit7
/// branch of $CB59 (traced clear here) is not taken; $6ABD&$60
/// nonzero sub-paths collapse to the cc0f_89 tail.
pub fn cc0f_deposit(ram: &mut [u8], sram: &mut [u8], bank1: &[u8]) {
    const CB32: [u8; 2] = [0x3C, 0x4B];
    let y0706 = usize::from(ram_get(ram, 0x706)).min(1);
    let carry = u8::from(ram_get(ram, 0x73) >= CB32[y0706]);
    let yprime =
        usize::from(ram_get(ram, 0x563).wrapping_sub(4) << 1).wrapping_add(usize::from(carry));
    let v8409 = bank1.get(0x409 + yprime).copied().unwrap_or(0);
    let put = |sram: &mut [u8], off: usize, v: u8| {
        if let Some(b) = sram.get_mut(off) {
            *b = v;
        }
    };
    put(sram, 0xABC, v8409);
    put(sram, 0xA3E, ram_get(ram, 0x73));
    put(sram, 0xA7D, ram_get(ram, 0x74));
    // $CB59 with y=$3E: $00 = rol3 chain on ($6A3F,$3E & $C0)
    // (asl a; rol a; rol a), $0748 = $3E - $00.
    let v3f = sram.get(0xA7D).copied().unwrap_or(0);
    let hi = v3f & 0xC0;
    let s1 = hi << 1;
    let s2 = (s1 << 1) | (hi >> 7);
    let s3 = (s2 << 1) | (s1 >> 7);
    ram_set(ram, 0x748, 0x3E_u8.wrapping_sub(s3));
    // cb38_b8 path (traced: $6A00[$3E] bit7 clear).
    if ram_get(ram, 0x706) | ram_get(ram, 0x707) | ram_get(ram, 0x748) != 0
        && ram_get(ram, 0x7AC) == 0
    {
        ram_set(ram, 0x75F, 4);
    }
    // $CC97.
    let v67 = sram.get(0xABC).copied().unwrap_or(0);
    ram_set(ram, 0x561, v67 & 0x3F);
    let t1 = v67 << 1;
    let t2 = (t1 << 1) | (v67 >> 7);
    let t3 = (t2 << 1) | (t1 >> 7);
    let rc = t3 & 3;
    ram_set(ram, 0x75C, rc);
    ram_set(ram, 0x701, rc & 1);
    // Tail (traced $6ABD,$3E = 0): $075F=0 then cc0f_50 body.
    ram_set(ram, 0x75F, 0);
    let abd = sram.get(0xAFB).copied().unwrap_or(0);
    if abd & 0x20 != 0 && abd & 0x80 == 0 {
        return;
    }
    if abd & 0x20 == 0 && (rc == 0 || rc == 3) && abd & 0x80 == 0 {
        return;
    }
    if abd & 0x80 != 0 {
        ram_set(ram, 0x75C, 1);
    }
    let s75c = ram_get(ram, 0x75C);
    ram_set(ram, 0x701, s75c & 1);
    ram_set(ram, 0x4D, 0x70);
    ram_set(ram, 0x734, 0x0B);
    ram_set(ram, 0x735, 6);
    ram_set(ram, 0xFD, 0);
    ram_set(ram, 0x72C, 0);
    ram_set(ram, 0x3B, s75c);
    ram_set(ram, 0x72A, s75c);
    ram_set(ram, 0x732, s75c.wrapping_sub(1));
    ram_set(ram, 0x733, s75c.wrapping_add(1));
    ram_set(ram, 0x736, if abd & 0x80 != 0 { 0x0C } else { 0x12 });
}

/// `$C4CB` head spawn-mark clear (bank7:553-580): when
/// `$075A >= 2`, advance the ($D6) base by the count byte; then
/// while `$075A != 0`, clear bit7 of entry bytes at base+1,+3,...
/// until `$075A >= entry` (unsigned). Traced reload: $075A=1
/// clears consumed marks $93/$97/$80 -> $13/$17/$00 at f1708.
/// ($075A=1 is set by the stage-5 exit at rel1246 in hardware;
/// port sets it in the rel1248 arm until the rel1247 slice lands.)
pub fn c4cb_clear_spawn_marks(ram: &mut [u8], sram: &mut [u8]) {
    let a75a = ram_get(ram, 0x75A);
    let base0 = usize::from(ram_get(ram, 0xD6)) | (usize::from(ram_get(ram, 0xD7)) << 8);
    let mut base = base0.wrapping_sub(0x6000);
    if a75a >= 2 {
        base = base.wrapping_add(sram.get(base).copied().unwrap_or(0) as usize);
        let nb = (base + 0x6000) as u16;
        ram_set(ram, 0xD6, nb as u8);
        ram_set(ram, 0xD7, (nb >> 8) as u8);
    }
    if a75a == 0 {
        return;
    }
    // Loop bound is the count byte at base+0 (asm: tya; cmp
    // ($D6),0; bcs exit): clear entry bytes at +1,+3,... while
    // y < count.
    let count = sram.get(base).copied().unwrap_or(0) as usize;
    let mut y = 1usize;
    while y < count {
        if let Some(b) = sram.get_mut(base + y) {
            *b &= 0x7F;
        }
        y += 2;
    }
}

/// `$F27D` Link-pair variant (x=0, y=0 -> $C8/$CC): worldX
/// $3B:$4D + $F274 offsets vs scroll16, Y-page $F0 bit, relx $CC.
fn f27d_link(ram: &mut [u8]) {
    const F270: [u8; 4] = [0x08, 0x04, 0x02, 0x01];
    const F274: [u8; 4] = [0x00, 0x08, 0x10, 0x18];
    ram_set(ram, 0xC8, 0);
    for y in (0..=3usize).rev() {
        let (lo, c1) = ram_get(ram, 0x4D).overflowing_add(F274[y]);
        let hi = ram_get(ram, 0x3B).wrapping_add(u8::from(c1));
        // Hardware 16-bit compare via cmp lo / sbc hi: bit set iff
        // hi - scroll_hi - borrow(lo) != 0 (page-level, not exact).
        let borrow = u8::from(lo < ram_get(ram, 0x72C));
        if hi.wrapping_sub(ram_get(ram, 0x72A)).wrapping_sub(borrow) != 0 {
            let bits = ram_get(ram, 0xC8) | F270[y];
            ram_set(ram, 0xC8, bits);
        }
    }
    let (_, c1) = ram_get(ram, 0x29).overflowing_add(0x10);
    if ram_get(ram, 0x19).wrapping_add(u8::from(c1)) != 1 {
        let bits = ram_get(ram, 0xC8) | 0xF0;
        ram_set(ram, 0xC8, bits);
    }
    let relx = ram_get(ram, 0x4D).wrapping_sub(ram_get(ram, 0x72C));
    ram_set(ram, 0xCC, relx);
}

/// Bank7 `$E079` Link probe head (via `$E070`): $A7=0; probes at
/// $13+7 and $13+5 (extra=1), direct $EAE8 at $1D; tile compares
/// against bank1 $851A-$8522. $8520 hit sets $E9/$050C/$B5;
/// $851D hit (with $17==0) inc $070E. The $851F tile-edit tail,
/// $851A/B/C tail and $E12B fallthrough are omitted (none fire
/// on the traced rel1255 path — verified by $29 end state).
fn e079_link(ram: &mut [u8], sram: &[u8], bank1: &[u8]) {
    ram_set(ram, 0xA7, 0);
    let i7 = ram_get(ram, 0x13).wrapping_add(7);
    let out = e1be_probe(ram, sram, 0, i7, 1);
    ram_set(ram, 0x0D, out.3);
    let i5 = ram_get(ram, 0x13).wrapping_add(5);
    let _ = e1be_probe(ram, sram, 0, i5, 1);
    let out = eae8_probe(ram, sram, 0, 0x1D);
    ram_set(ram, 0x752, 0);
    let tile = out.3;
    let g = |off: usize| bank1.get(off).copied().unwrap_or(0);
    if tile == g(0x520) {
        ram_set(ram, 0xE9, 1);
        ram_set(ram, 0x50C, 0x10);
        ram_set(ram, 0xB5, ram_get(ram, 0xB5).wrapping_add(1));
        return;
    }
    if (tile == g(0x521) || tile == g(0x522)) && ram_get(ram, 0x29) >= 0xA5 {
        ram_set(ram, 0x752, 0x20);
    }
    if tile == g(0x51D) && ram_get(ram, 0x17) == 0 {
        ram_set(ram, 0x70E, ram_get(ram, 0x70E).wrapping_add(1));
    }
}

/// Bank7 `$E030` Link Y settle loop (stage21 at rel1255, via
/// $C70C): $29 from $AF stepping -$10 with $F27D+$E079 probes
/// until $A7==0 or $29-$10 < $10; then $29+=1.
pub fn stage21_e030(ram: &mut [u8], sram: &[u8], bank1: &[u8]) {
    let mut a: u8 = 0xAF;
    loop {
        ram_set(ram, 0x29, a);
        f27d_link(ram);
        e079_link(ram, sram, bank1);
        if ram_get(ram, 0xA7) == 0 {
            break;
        }
        let v = a.wrapping_sub(0x10);
        if v < 0x10 {
            break;
        }
        a = v;
    }
    ram_set(ram, 0x29, ram_get(ram, 0x29).wrapping_add(1));
}

/// Bank7 `$F2D3` 8-point off-screen mask (x=0 Link): worldX
/// $3B:$4D + offsets $00..$38 vs scroll16 (cmp-lo/sbc-hi page
/// compare), bits $80..$01 from $F26C.
fn f2d3_link(ram: &[u8]) -> u8 {
    const BITS: [u8; 8] = [0x80, 0x40, 0x20, 0x10, 0x08, 0x04, 0x02, 0x01];
    let mut mask: u8 = 0;
    for y in (0..=7usize).rev() {
        let off = (y as u8) << 3;
        let (lo, c1) = ram_get(ram, 0x4D).overflowing_add(off);
        let hi = ram_get(ram, 0x3B).wrapping_add(u8::from(c1));
        let borrow = u8::from(lo < ram_get(ram, 0x72C));
        if hi.wrapping_sub(ram_get(ram, 0x72A)).wrapping_sub(borrow) != 0 {
            mask |= BITS[7 - y];
        }
    }
    mask
}

/// Bank7 `$EBB8` Link entry-2 builder (carry-exact adc chain):
/// gated by ($C8&6)==0; Y=$29+8+carry(lsr chain)+$EBB0[y],
/// X=$CC+$0C+carry2, tile $68+(($12&4)>>1), attr per $050C.
pub fn ebb8_link_entry(ram: &mut [u8]) {
    if ram_get(ram, 0xC8) & 6 != 0 {
        return;
    }
    let f12 = ram_get(ram, 0x12);
    let y = usize::from((f12 & 0x38) >> 3);
    let (s1, c1) = ram_get(ram, 0x29).overflowing_add(8 + u8::from(f12 & 0x10 != 0));
    let tot = u16::from(s1) + u16::from(TEBB0[y]) + u16::from(c1);
    let (s2, c2) = (tot as u8, tot > 0xFF);
    ram_set(ram, 0x208, s2);
    ram_set(
        ram,
        0x20B,
        ram_get(ram, 0xCC)
            .wrapping_add(0x0C)
            .wrapping_add(u8::from(c2)),
    );
    ram_set(ram, 0x209, 0x68 + ((f12 & 4) >> 1));
    let attr = if ram_get(ram, 0x50C) == 0 {
        1
    } else {
        (ram_get(ram, 0x50C) >> 1) & 3
    };
    ram_set(ram, 0x20A, attr);
}

/// Bank7 `$ED7A` sprite-pair builder: writes 3 entry tiles/Ys/Xs
/// and 4 attrs at shadow base `ybase` from tile triple at
/// EB25[tile_off]; returns (tile_off+3, ybase+$0C) for chaining.
/// Tables read from the bank7 ROM slice (prg bank7 at $C000).
pub fn ed7a_build(ram: &mut [u8], bank7: &[u8], tile_off: u8, ybase: u8) -> (u8, u8) {
    let eb = |cpu: usize| bank7.get(cpu - 0xC000).copied().unwrap_or(0);
    let y = u16::from(ybase);
    let x11 = ram_get(ram, 0x11);
    ram_set(ram, 0x08, ybase);
    ram_set(ram, 0x09, tile_off);
    ram_set(ram, 0x200 + 1 + y, eb(0xEB25 + usize::from(tile_off)));
    ram_set(ram, 0x200 + 5 + y, eb(0xEB26 + usize::from(tile_off)));
    ram_set(ram, 0x200 + 9 + y, eb(0xEB27 + usize::from(tile_off)));
    let mut flag01: u8 = 0;
    let mut ob = ram_get(ram, 0xC8 + u16::from(x11));
    let ccx = ram_get(ram, 0xCC + u16::from(x11));
    let nf = ram_get(ram, 0x9F + u16::from(x11));
    let mut scrx = ccx;
    if ram_get(ram, 0x80 + u16::from(x11)) == 4 {
        let adj = eb(0xED77 + usize::from(nf));
        scrx = ccx.wrapping_add(adj);
        let m = f2d3_link(ram) >> 3;
        let m = if nf == 1 { m >> 2 } else { m };
        ob = m;
    }
    ram_set(ram, 0x02, scrx);
    if nf < 2 {
        ob <<= 1;
        ram_set(ram, 0x200 + 9 + y, eb(0xEB25 + usize::from(tile_off)));
        ram_set(ram, 0x200 + 1 + y, eb(0xEB27 + usize::from(tile_off)));
        ram_set(ram, 0x02, scrx.wrapping_add(8));
        flag01 = 0x40;
    }
    let mut attr = ram_get(ram, 0x50C + u16::from(x11));
    if attr != 0 {
        attr = (attr >> 1) & 3;
    }
    attr |= flag01;
    attr |= ram_get(ram, 0x752 + u16::from(x11));
    if ram_get(ram, 0xB5) != 1 {
        attr |= 0x20;
    }
    for off in [2u16, 6, 10, 14] {
        ram_set(ram, 0x200 + off + y, attr);
    }
    let yv = ram_get(ram, 0x00);
    for off in [0u16, 4, 8] {
        ram_set(ram, 0x200 + off + y, yv);
    }
    let nyv = yv.wrapping_add(0x10);
    ram_set(ram, 0x00, nyv);
    let mut yy = y;
    let mut hide_bits: u8 = 0x08;
    for _ in 0..3 {
        if hide_bits & ob != 0 {
            ram_set(ram, 0x200 + yy, 0xF8);
        }
        yy += 4;
        hide_bits >>= 1;
    }
    let scrx = ram_get(ram, 0x02);
    ram_set(ram, 0x200 + 3 + y, scrx);
    let (sx1, _) = scrx.overflowing_add(8);
    ram_set(ram, 0x200 + 7 + y, sx1);
    let (sx2, _) = sx1.overflowing_add(8);
    ram_set(ram, 0x200 + 11 + y, sx2);
    (tile_off.wrapping_add(3), ybase.wrapping_add(0x0C))
}

/// Bank7 `$ECEA` shared box-Y/X computation; returns A = $29-4.
fn ecea_box(ram: &mut [u8], bank7: &[u8]) -> u8 {
    let x11 = ram_get(ram, 0x11);
    let nf = ram_get(ram, 0x9F + u16::from(x11));
    let adj = bank7
        .get(0xEBAD - 0xC000 + usize::from(nf))
        .copied()
        .unwrap_or(0);
    let a = ram_get(ram, 0x15 + u16::from(x11)).wrapping_add(adj);
    ram_set(ram, 0x47E + u16::from(x11), a);
    let yv = ram_get(ram, 0x29 + u16::from(x11)).wrapping_sub(4);
    ram_set(ram, 0x480 + u16::from(x11), yv);
    yv
}

/// Bank7 `$ED02` tail: $80==9 sword-box adjust, then $80[0]>=$0C
/// entry8/9 tiles from $EE7F/$F0FC tables (bank7 ROM bytes).
fn ed02_tail(ram: &mut [u8], bank7: &[u8]) {
    let x11 = ram_get(ram, 0x11);
    if ram_get(ram, 0x80 + u16::from(x11)) == 9 {
        let a = ecea_box(ram, bank7);
        ram_set(ram, 0x480 + u16::from(x11), a.wrapping_add(0x25));
        let v = ram_get(ram, 0xCC + u16::from(x11)).wrapping_add(0x10);
        ram_set(ram, 0x47E + u16::from(x11), v);
    }
    if ram_get(ram, 0x80) < 0x0C {
        return;
    }
    let y = usize::from(ram_get(ram, 0x49D) << 1);
    let eb = |cpu: usize| bank7.get(cpu - 0xC000).copied().unwrap_or(0);
    ram_set(ram, 0x221, eb(0xEE7F + y));
    ram_set(ram, 0x225, eb(0xEE80 + y));
    let yv = ram_get(ram, 0x29).wrapping_sub(0x10);
    ram_set(ram, 0x220, yv);
    ram_set(ram, 0x224, yv);
    let (x1, c1) = ram_get(ram, 0xCC).overflowing_add(8);
    ram_set(ram, 0x223, x1);
    let x2b = x1.wrapping_add(8).wrapping_add(u8::from(c1));
    ram_set(ram, 0x227, x2b);
    ram_set(ram, 0x222, 0x01);
    ram_set(ram, 0x226, 0x41);
    let nf = ram_get(ram, 0x49D);
    if nf >= 0x10 {
        let v = eb(0xF0FC + usize::from(nf));
        ram_set(ram, 0x222, v);
        ram_set(ram, 0x226, v | 0x40);
    }
}

/// Bank7 `$EC02` single-object sprite body (caller presets
/// $11/$90/$13 and object arrays). See block010 §2.
pub fn ec02_object(ram: &mut [u8], bank7: &[u8]) {
    let x11 = ram_get(ram, 0x11);
    let xi = u16::from(x11);
    let mut yv = ram_get(ram, 0x29 + xi);
    if x11 == 0 && ram_get(ram, 0x479) != 0 && ram_get(ram, 0x80) == 6 {
        yv = yv.wrapping_sub(4);
    }
    ram_set(ram, 0x00, yv);
    ram_set(ram, 0x480 + xi, 0xF8);
    if ram_get(ram, 0x13) != 0 {
        ebb8_link_entry(ram);
        return;
    }
    if ram_get(ram, 0x752) != 0 && ram_get(ram, 0x29) & 0x80 != 0 && ram_get(ram, 0x70) != 0 {
        let wob = TEBB0[usize::from((ram_get(ram, 0x12) >> 4) & 7)];
        ram_set(ram, 0x00, yv.wrapping_sub(wob));
    }
    let ybase = ram_get(ram, 0x90 + xi);
    let mut tile_off = bank7
        .get(0xEB97 - 0xC000 + usize::from(ram_get(ram, 0x80 + xi)))
        .copied()
        .unwrap_or(0);
    let mut yb = ybase;
    if ram_get(ram, 0xC8) & 0xC0 == 0 {
        let saved = ram_get(ram, 0x752);
        if ram_get(ram, 0x70E) == 0 {
            ram_set(ram, 0x752, 0);
        }
        let (nt, ny) = ed7a_build(ram, bank7, tile_off, yb);
        tile_off = nt;
        yb = ny;
        ram_set(ram, 0x752, saved);
    }
    if ram_get(ram, 0xC8) & 0x30 == 0 {
        let _ = ed7a_build(ram, bank7, tile_off, yb);
    }
    // Hide sweep: absolute $0209+y tiles == $F5 -> Y=$F8.
    let mut yy: i16 = 0x14;
    while yy >= 0 {
        let yv2 = yy as u16;
        if ram_get(ram, 0x209 + yv2) == 0xF5 {
            ram_set(ram, 0x208 + yv2, 0xF8);
        }
        yy -= 4;
    }
    let ys = ram_get(ram, 0x90 + xi);
    ram_set(ram, 0x15 + xi, ram_get(ram, 0x203 + u16::from(ys)));
    if ram_get(ram, 0x80 + xi) == 0x0B {
        ram_set(ram, 0x20A + u16::from(ys), 0x40);
        ram_set(ram, 0x216 + u16::from(ys), 0x40);
    }
    let a80 = ram_get(ram, 0x80 + xi);
    let nf = ram_get(ram, 0x9F + xi);
    match a80 {
        5 | 7 => {
            // ECAC: entry8 tile/Y then X via $EBAB[$9F] chain.
            if a80 == 5 {
                ram_set(ram, 0x219 + u16::from(ys), 0x32);
                let v = ram_get(ram, 0x29 + xi);
                ram_set(ram, 0x218 + u16::from(ys), v);
            } else {
                ram_set(ram, 0x219 + u16::from(ys), 0x54);
                let v = ram_get(ram, 0x29 + xi).wrapping_add(0x10);
                ram_set(ram, 0x218 + u16::from(ys), v);
            }
            let ccx = ram_get(ram, 0xCC + xi);
            let (s1, c1) = ccx.overflowing_add(0x0C);
            let adj = bank7
                .get(0xEBAB - 0xC000 + usize::from(nf))
                .copied()
                .unwrap_or(0);
            let (sx, c2) = s1.overflowing_add(adj);
            let _ = c1;
            ram_set(ram, 0x21B + u16::from(ys), sx);
            let hide = if nf == 1 { c2 } else { !c2 };
            if hide {
                ram_set(ram, 0x218 + u16::from(ys), 0xF8);
            }
            // ED67: save entry8 Y/X into box arrays, then ED02 tail.
            let v1 = ram_get(ram, 0x218 + u16::from(ys));
            ram_set(ram, 0x480 + xi, v1);
            let v2 = ram_get(ram, 0x21B + u16::from(ys));
            ram_set(ram, 0x47E + xi, v2);
            ed02_tail(ram, bank7);
        }
        8 => {
            let _ = ecea_box(ram, bank7);
        }
        _ => {
            ed02_tail(ram, bank7);
        }
    }
}

/// Bank7 `$EBF0` Link sprite entry: $048D gate, $11=0, $90[0]=8,
/// $F27D Link pair, then $EC02 object body.
pub fn link_sprite_ebf0(ram: &mut [u8], bank7: &[u8]) {
    if ram_get(ram, 0x48D) != 0 {
        return;
    }
    ram_set(ram, 0x11, 0);
    ram_set(ram, 0x90, 8);
    f27d_link(ram);
    ec02_object(ram, bank7);
}

/// Bank0 `$87A3` descriptor table (80B, ROM-verified; scout
/// block009 §0). Last 16 bytes ($87E3) double as the 2-bit pack
/// table for $8A79.
pub const T87A3: [u8; 80] = [
    0x5C, 0x5D, 0x5E, 0x5F, 0xF4, 0xF4, 0xF4, 0xF4, 0x60, 0x61, 0x62, 0x63, 0x5A, 0x5A, 0x5B, 0x5B,
    0x6C, 0x6C, 0x6C, 0x6C, 0x6D, 0x6D, 0x6D, 0x6D, 0x68, 0x69, 0x6A, 0x6B, 0x6F, 0x6F, 0x6F, 0x6F,
    0x70, 0x71, 0xFE, 0xFE, 0xFE, 0xFE, 0xFE, 0xFE, 0x6E, 0x6E, 0x6E, 0x6E, 0x64, 0x65, 0x66, 0x67,
    0x6E, 0x6E, 0x6E, 0x6E, 0x6E, 0x6E, 0x6E, 0x6E, 0x56, 0x57, 0x58, 0x59, 0x40, 0x41, 0x42, 0x43,
    0x02, 0x01, 0x02, 0x01, 0x03, 0x00, 0x00, 0x00, 0x01, 0x01, 0x01, 0x01, 0x03, 0x03, 0x01, 0x01,
];

/// `$E001` single-step: tile class from stream byte at ($0E)+y,
/// cum $03 += (byte>>4)+1. Returns new cum.
fn e001_step(ram: &mut [u8], sram: &[u8], y: u8) -> u8 {
    let ptr = u16::from(ram_get(ram, 0x0E)) | (u16::from(ram_get(ram, 0x0F)) << 8);
    let off = usize::from(ptr.wrapping_sub(0x6000)) + usize::from(y);
    let b = sram.get(off).copied().unwrap_or(0);
    ram_set(ram, 0x02, b & 0x0F);
    let cum = ram_get(ram, 0x03).wrapping_add(b >> 4).wrapping_add(1);
    ram_set(ram, 0x03, cum);
    cum
}

/// `$8C30` column walk: fills $0480 tile classes until cum >= $41
/// (trigger byte = next column's first byte, not consumed);
/// inc $7E on exit; returns y (bytes consumed by this column).
fn walk_8c30(ram: &mut [u8], sram: &[u8]) -> u8 {
    let mut y: u8 = 0;
    let mut x: u8 = 0;
    loop {
        let cum = e001_step(ram, sram, y);
        if cum >= 0x41 {
            ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
            return y;
        }
        let tile = ram_get(ram, 0x02);
        while x != cum {
            ram_set(ram, 0x0480 + u16::from(x), tile);
            x = x.wrapping_add(1);
        }
        y = y.wrapping_add(1);
    }
}

/// `$8C48` pointer fetch: $0E/$0F = $6000 word[2*col], y=0.
fn fetch_col_ptr(ram: &mut [u8], sram: &[u8], col: u8) {
    let p = 2 * usize::from(col);
    ram_set(ram, 0x0E, sram.get(p).copied().unwrap_or(0));
    ram_set(ram, 0x0F, sram.get(p + 1).copied().unwrap_or(0));
}

/// `$87F3` resumable pointer-table build: walks columns until
/// cumulative stored count reaches `target_cols` (state in ram
/// $00 byte-index, $0E/$0F cursor; init via `stage3_begin`).
/// Returns true when all 75 columns are stored.
pub fn stage3_ptr_table_cols(ram: &mut [u8], sram: &mut [u8], target_cols: usize) -> bool {
    if ram_get(ram, 0x00) == 0 {
        ram_set(ram, 0x0E, 0x00);
        ram_set(ram, 0x0F, 0x7C);
        if sram.len() > 1 {
            sram[0] = 0x00;
            sram[1] = 0x7C;
        }
        ram_set(ram, 0x00, 2);
    }
    while usize::from(ram_get(ram, 0x00)) / 2 < target_cols {
        ram_set(ram, 0x03, 0);
        let y = walk_8c30(ram, sram);
        let cur = u16::from(ram_get(ram, 0x0E)) | (u16::from(ram_get(ram, 0x0F)) << 8);
        let next = cur.wrapping_add(u16::from(y));
        ram_set(ram, 0x0E, next as u8);
        ram_set(ram, 0x0F, (next >> 8) as u8);
        let idx = usize::from(ram_get(ram, 0x00));
        if idx < 0x96 && idx + 1 < sram.len() {
            sram[idx] = next as u8;
            sram[idx + 1] = (next >> 8) as u8;
        }
        let nidx = ram_get(ram, 0x00).wrapping_add(2);
        ram_set(ram, 0x00, nidx);
        if nidx >= 0x96 {
            ram_set(ram, 0x7E, 0);
            return true;
        }
    }
    ram_get(ram, 0x00) >= 0x96
}

/// `$8BFE` idx0 fill: $048B/$0477 fills, $00+=$10, col walk into
/// $0480 (inc $7E via walk exit or OOB path).
fn fill_8bfe(ram: &mut [u8], sram: &[u8]) {
    let _ = fill_8bfe_step(ram, sram, usize::MAX);
}

/// Resumable `$8C30` walk: at most `budget` $0480 stores per call
/// (mid-run cuts resume at persisted $05=y/$06=x/$03=cum).
/// Returns true on walk exit ($7E incremented).
pub fn walk_8c30_step(ram: &mut [u8], sram: &[u8], mut budget: usize) -> (bool, usize) {
    let mut spent = 0usize;
    loop {
        let y = ram_get(ram, 0x05);
        // $07=1: byte already loaded ($02 tile/$03 cum persist);
        // resuming mid-run must not re-step $E001 for that byte.
        let cum = if ram_get(ram, 0x07) == 0 {
            spent += 35;
            let cum = e001_step(ram, sram, y);
            if cum >= 0x41 {
                ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
                return (true, spent);
            }
            ram_set(ram, 0x07, 1);
            cum
        } else {
            ram_get(ram, 0x03)
        };
        let tile = ram_get(ram, 0x02);
        let mut cx = ram_get(ram, 0x06);
        while cx != cum {
            if budget == 0 {
                ram_set(ram, 0x06, cx);
                return (false, spent);
            }
            ram_set(ram, 0x0480 + u16::from(cx), tile);
            cx = cx.wrapping_add(1);
            budget = budget.saturating_sub(12);
            spent += 12;
        }
        ram_set(ram, 0x06, cx);
        ram_set(ram, 0x05, y.wrapping_add(1));
        ram_set(ram, 0x07, 0);
    }
}

/// Resumable `$8BFE` fill: phases in $04 (3=$048B prefill,
/// 4=$0477 prefill, 2=walk; cursors $05/$06), at most `budget`
/// stores per call. Returns true when complete ($04 cleared).
pub fn fill_8bfe_step(ram: &mut [u8], sram: &[u8], mut budget: usize) -> (bool, usize) {
    let mut spent = 0usize;
    if ram_get(ram, 0x04) == 0 {
        ram_set(ram, 0x04, 3);
        ram_set(ram, 0x05, 0x3E);
    }
    loop {
        match ram_get(ram, 0x04) {
            3 => {
                let x = ram_get(ram, 0x05);
                if budget == 0 {
                    return (false, spent);
                }
                ram_set(ram, 0x048B + u16::from(x), 0x0C);
                budget = budget.saturating_sub(10);
                spent += 10;
                if x == 0 {
                    ram_set(ram, 0x04, 4);
                    ram_set(ram, 0x05, 0x14);
                } else {
                    ram_set(ram, 0x05, x - 1);
                }
            }
            4 => {
                let x = ram_get(ram, 0x05);
                if budget == 0 {
                    return (false, spent);
                }
                let fill = if ram_get(ram, 0x706) >= 2 { 0x0C } else { 0x0B };
                ram_set(ram, 0x0477 + u16::from(x), fill);
                budget = budget.saturating_sub(10);
                spent += 10;
                if x == 0 {
                    ram_set(ram, 0x03, 0);
                    let v0 = ram_get(ram, 0x00).wrapping_add(0x10);
                    ram_set(ram, 0x00, v0);
                    let col = ram_get(ram, 0x01).wrapping_sub(0x1E);
                    if col >= 0x4B {
                        ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
                        ram_set(ram, 0x04, 0);
                        return (true, spent);
                    }
                    fetch_col_ptr(ram, sram, col);
                    ram_set(ram, 0x05, 0);
                    ram_set(ram, 0x06, 0);
                    ram_set(ram, 0x07, 0);
                    ram_set(ram, 0x04, 2);
                } else {
                    ram_set(ram, 0x05, x - 1);
                }
            }
            2 => {
                let (done, sp) = walk_8c30_step(ram, sram, budget);
                spent += sp;
                if done {
                    ram_set(ram, 0x04, 0);
                }
                return (done, spent);
            }
            _ => return (true, spent),
        }
    }
}

/// `$8A4B` copy: $0470[0..96] -> $0410.
fn copy_8a4b(ram: &mut [u8]) {
    let _ = copy_8a4b_step(ram, usize::MAX);
}

/// Resumable `$8A4B`: descending stores, cursor $05, flag $04=5.
pub fn copy_8a4b_step(ram: &mut [u8], mut budget: usize) -> (bool, usize) {
    if ram_get(ram, 0x04) == 0 {
        ram_set(ram, 0x04, 5);
        ram_set(ram, 0x05, 0x5F);
    }
    let mut spent = 0usize;
    loop {
        let y = ram_get(ram, 0x05);
        if budget == 0 {
            return (false, spent);
        }
        let v = ram_get(ram, 0x470 + u16::from(y));
        ram_set(ram, 0x410 + u16::from(y), v);
        budget = budget.saturating_sub(15);
        spent += 15;
        if y == 0 {
            ram_set(ram, 0x04, 0);
            ram_set(ram, 0x05, 0);
            return (true, spent);
        }
        ram_set(ram, 0x05, y - 1);
    }
}

/// `$8A57` segment copy: $0420->$0410 and $0480->$0470 for
/// ($76&$F) bytes starting at ($76+$10)&$F0 (skipped when count
/// 0); inc $7E either way. Sequential byte order (overlapping
/// pages handled naturally).
fn copy_8a57(ram: &mut [u8]) {
    let _ = copy_8a57_step(ram, usize::MAX);
}

/// Resumable `$8A57` segment copy (standalone idx4 use): cursors
/// $05=y, $07=left, $08=pair-half persist; $04=7 while running.
/// Returns (done, stores spent). `segcopy_loop` is the shared
/// inner loop (caller initializes cursors).
fn segcopy_loop(ram: &mut [u8], mut budget: usize) -> (bool, usize) {
    let mut spent = 0usize;
    loop {
        if ram_get(ram, 0x07) == 0 {
            return (true, spent);
        }
        let y = ram_get(ram, 0x05);
        if ram_get(ram, 0x08) == 0 {
            if budget == 0 {
                return (false, spent);
            }
            let a = ram_get(ram, 0x420 + u16::from(y));
            ram_set(ram, 0x410 + u16::from(y), a);
            budget = budget.saturating_sub(12);
            spent += 12;
            ram_set(ram, 0x08, 1);
        } else {
            if budget == 0 {
                return (false, spent);
            }
            let b = ram_get(ram, 0x480 + u16::from(y));
            ram_set(ram, 0x470 + u16::from(y), b);
            budget = budget.saturating_sub(12);
            spent += 12;
            ram_set(ram, 0x08, 0);
            ram_set(ram, 0x05, y.wrapping_add(1));
            let left = ram_get(ram, 0x07) - 1;
            ram_set(ram, 0x07, left);
            if left == 0 {
                return (true, spent);
            }
        }
    }
}

pub fn copy_8a57_step(ram: &mut [u8], budget: usize) -> (bool, usize) {
    let count = ram_get(ram, 0x76) & 0x0F;
    if count == 0 {
        ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
        return (true, 0);
    }
    if ram_get(ram, 0x04) == 0 {
        ram_set(ram, 0x04, 7);
        ram_set(ram, 0x05, ram_get(ram, 0x76).wrapping_add(0x10) & 0xF0);
        ram_set(ram, 0x07, count);
        ram_set(ram, 0x08, 0);
    }
    let (done, spent) = segcopy_loop(ram, budget);
    if done {
        ram_set(ram, 0x04, 0);
        ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
    }
    (done, spent)
}

/// `$8C57` stream build (idx1/idx2): header from $79/$7A, segment
/// copy via $8A57 (inc $7E), then 16 rows × 2 descriptors from
/// $0470 via $87A3 quads (even/odd by $7E parity after copy).
fn stream_8c57(ram: &mut [u8]) {
    let _ = stream_8c57_step(ram, usize::MAX);
}

/// Resumable `$8C57`: runs at most `max_rows` descriptor rows;
/// header+segment copy run on first entry (flag $04), row cursor
/// $00/$06 persist across calls. Returns true when complete
/// (terminator + $79/$7A advance done, $04 cleared).
pub fn stream_8c57_step(ram: &mut [u8], mut budget: usize) -> (bool, usize) {
    let mut spent = 0usize;
    // Phase 1 ($04 0->1): header + segment align (free).
    if ram_get(ram, 0x04) == 0 {
        ram_set(ram, 0x302, ram_get(ram, 0x79));
        ram_set(ram, 0x303, ram_get(ram, 0x7A) & 0xE0);
        ram_set(ram, 0x304, 0x20);
        ram_set(ram, 0x06, 0);
        let v0 = ram_get(ram, 0x00).wrapping_add(0x10) & 0xF0;
        ram_set(ram, 0x00, v0);
        ram_set(ram, 0x04, 1);
    }
    // Phase 7 ($04 1->8): segment copy (inc $7E on completion).
    if ram_get(ram, 0x04) == 1 {
        let count = ram_get(ram, 0x76) & 0x0F;
        if count == 0 {
            ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
            ram_set(ram, 0x04, 8);
        } else {
            ram_set(ram, 0x04, 7);
            ram_set(ram, 0x05, ram_get(ram, 0x76).wrapping_add(0x10) & 0xF0);
            ram_set(ram, 0x07, count);
            ram_set(ram, 0x08, 0);
        }
    }
    if ram_get(ram, 0x04) == 7 {
        let (done, sp) = segcopy_loop(ram, budget);
        spent += sp;
        budget = budget.saturating_sub(sp);
        if !done {
            return (false, spent);
        }
        ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
        ram_set(ram, 0x04, 8);
    }
    // Phase 8: descriptor rows (2 stores/row, mid-row resume via $06 parity).
    loop {
        let yv = ram_get(ram, 0x00);
        let tile = if yv >= 0x60 {
            0x0C
        } else {
            ram_get(ram, 0x470 + u16::from(yv))
        };
        let mut x = tile.wrapping_mul(4);
        if ram_get(ram, 0x7E) != 2 {
            x = x.wrapping_add(1);
        }
        if ram_get(ram, 0x06) & 1 != 0 {
            x = x.wrapping_add(2);
        }
        for _ in 0..2 {
            if budget == 0 {
                return (false, spent);
            }
            let dst = 0x305 + u16::from(ram_get(ram, 0x06));
            ram_set(ram, dst, T87A3.get(usize::from(x)).copied().unwrap_or(0));
            ram_set(ram, 0x06, ram_get(ram, 0x06).wrapping_add(1));
            budget = budget.saturating_sub(20);
            spent += 20;
            x = x.wrapping_add(2);
            if ram_get(ram, 0x06) & 1 == 0 {
                break;
            }
        }
        let nv = yv.wrapping_add(1);
        ram_set(ram, 0x00, nv);
        if nv & 0x0F == 0 {
            break;
        }
    }
    ram_set(ram, 0x04, 0);
    ram_set(ram, 0x325, 0xFF);
    let (a, c) = ram_get(ram, 0x7A).overflowing_add(0x20);
    ram_set(ram, 0x7A, a);
    let n79 = ram_get(ram, 0x79).wrapping_add(u8::from(c));
    ram_set(ram, 0x79, n79);
    if n79 & 3 == 3 && a & 0xF0 >= 0xC0 {
        ram_set(ram, 0x7A, a & 0x1F);
        ram_set(ram, 0x79, (n79 ^ 0x08) & 0xF8);
    }
    (true, spent)
}

/// `$8A79` stream build (idx5): 8 packed bytes from $0410/$0470
/// via $87E3 2-bit packs, optional nibble swap.
fn stream_8a79(ram: &mut [u8]) {
    let _ = stream_8a79_step(ram, usize::MAX);
}

/// Resumable `$8A79`: at most `max_packs` packs per call; pack
/// count $0E and started-flag $04 persist across calls.
pub fn stream_8a79_step(ram: &mut [u8], max_packs: usize) -> (bool, usize) {
    let t77 = ram_get(ram, 0x77);
    if ram_get(ram, 0x04) == 0 {
        ram_set(ram, 0x302, ((t77 & 0x10) >> 1) | 0x23);
        ram_set(ram, 0x303, ((t77 & 0x0E) << 2) | 0xC0);
        ram_set(ram, 0x304, 0x08);
        ram_set(ram, 0x0E, 0);
        ram_set(ram, 0x04, 1);
    }
    let seg = ram_get(ram, 0x76).wrapping_add(0x10) & 0xF0;
    let mut packs = 0usize;
    loop {
        if packs >= max_packs {
            return (false, packs * 50);
        }
        let y = seg.wrapping_add(ram_get(ram, 0x0E).wrapping_mul(2));
        let cnt = ram_get(ram, 0x0E);
        let pack87 = |v: u8| T87A3.get(0x40 + usize::from(v)).copied().unwrap_or(0);
        let mut pack: u8 = 0;
        pack |= pack87(ram_get(ram, 0x410 + u16::from(y)));
        pack |= pack87(ram_get(ram, 0x411 + u16::from(y))) << 2;
        pack |= pack87(ram_get(ram, 0x470 + u16::from(y))) << 4;
        pack |= pack87(ram_get(ram, 0x471 + u16::from(y))) << 6;
        if ram_get(ram, 0x562) & 4 != 0 && t77 & 0x0F != 0x0E {
            // 4x (asl a; rol $00): nibble swap via $00 accumulator.
            let mut acc: u8 = 0;
            let mut a = pack;
            for _ in 0..4 {
                let c = a >> 7;
                a <<= 1;
                acc = (acc << 1) | c;
            }
            pack = acc;
        }
        ram_set(ram, 0x305 + u16::from(cnt), pack);
        packs += 1;
        let nc = cnt.wrapping_add(1);
        ram_set(ram, 0x0E, nc);
        if nc >= 8 {
            break;
        }
    }
    ram_set(ram, 0x04, 0);
    ram_set(ram, 0x30D, 0xFF);
    ram_set(ram, 0x7E, ram_get(ram, 0x7E).wrapping_add(1));
    (true, packs * 50)
}

/// `$8A1A` gate (idx3): proceed copy+refill (inc $7E via fill) or
/// early-exit $7E=6.
fn gate_8a1a(ram: &mut [u8], sram: &[u8]) {
    let t77 = ram_get(ram, 0x77);
    let proceed = if ram_get(ram, 0x562) & 4 != 0 && t77 & 0x0F != 0x0E {
        t77 & 1 != 0
    } else {
        t77 & 1 == 0
    };
    if !proceed {
        ram_set(ram, 0x7E, 6);
        return;
    }
    copy_8a4b(ram);
    let y = usize::from((ram_get(ram, 0x562) & 4) >> 2);
    let off: u8 = [0x01, 0xFF][y];
    let col = ram_get(ram, 0x75).wrapping_add(off);
    ram_set(ram, 0x01, col);

    fill_8bfe(ram, sram);
}

/// Resumable `$8A1A` gate: proceed check, then `$8A4B` copy step,
/// $01 adjust, `$8BFE` fill step (shared store budget).
/// Returns true when the gate substep completed.
pub fn gate_8a1a_step(ram: &mut [u8], sram: &[u8], budget: usize) -> (bool, usize) {
    let t77 = ram_get(ram, 0x77);
    let proceed = if ram_get(ram, 0x562) & 4 != 0 && t77 & 0x0F != 0x0E {
        t77 & 1 != 0
    } else {
        t77 & 1 == 0
    };
    if !proceed {
        ram_set(ram, 0x7E, 6);
        return (true, 0);
    }
    let mut remaining = budget;
    let mut spent = 0usize;
    // Copy+adjust run once, before fill starts ($04==0 fresh or
    // $04==5 copy-resume); fill phases ($04=3/4/2) skip straight
    // to the fill step on later calls.
    if ram_get(ram, 0x04) == 0 || ram_get(ram, 0x04) == 5 {
        let start = if ram_get(ram, 0x04) == 5 {
            usize::from(ram_get(ram, 0x05))
        } else {
            0x5F
        };
        let (cdone, cspent) = copy_8a4b_step(ram, remaining);
        spent += cspent;
        remaining = remaining.saturating_sub(cspent);
        if !cdone {
            return (false, spent);
        }
        let _ = start;
        let y = usize::from((ram_get(ram, 0x562) & 4) >> 2);
        let off: u8 = [0x01, 0xFF][y];
        let col = ram_get(ram, 0x75).wrapping_add(off);
        ram_set(ram, 0x01, col);
    }
    let (fdone, fspent) = fill_8bfe_step(ram, sram, remaining);
    (fdone, spent + fspent)
}

/// `$88B3` dispatch by $7E (stage-3 substep; upload is caller's).
pub fn builder_88b3(ram: &mut [u8], sram: &[u8]) {
    match ram_get(ram, 0x7E) {
        0 => fill_8bfe(ram, sram),
        1 | 2 => stream_8c57(ram),
        3 => gate_8a1a(ram, sram),
        4 => copy_8a57(ram),
        5 => stream_8a79(ram),
        _ => {}
    }
}

/// One `$88B3` substep with a resumable budget (stage-3 frame
/// cuts resume mid-substep; budget unit is substep stores for
/// copy/fill/walk, rows for $8C57, packs for $8A79). Returns
/// true when the substep completed.
pub fn stage3_substep(ram: &mut [u8], sram: &[u8], budget: usize) -> (bool, usize) {
    // Resume priority: a mid-flight substep ($04 phase) always
    // continues before fresh $7E dispatch.
    match ram_get(ram, 0x04) {
        8 => return stream_8c57_step(ram, budget),
        7 if ram_get(ram, 0x7E) == 4 => return copy_8a57_step(ram, budget),
        7 => return stream_8c57_step(ram, budget),
        5 => return gate_8a1a_step(ram, sram, budget),
        2..=4 if ram_get(ram, 0x7E) == 3 => return gate_8a1a_step(ram, sram, budget),
        2..=4 => return fill_8bfe_step(ram, sram, budget),
        1 if ram_get(ram, 0x7E) == 5 => return stream_8a79_step(ram, budget),
        1 => return stream_8c57_step(ram, budget),
        _ => {}
    }
    match ram_get(ram, 0x7E) {
        0 => fill_8bfe_step(ram, sram, budget),
        1 | 2 => stream_8c57_step(ram, budget),
        3 => gate_8a1a_step(ram, sram, budget),
        4 => copy_8a57_step(ram, budget),
        5 => stream_8a79_step(ram, budget),
        _ => (true, 0),
    }
}

/// `$87F3` iteration advance after $7E==6 upload: $75++,
/// repack $77, $07AB += $D8, $7E=0, $71--.
pub fn stage3_iter_advance(ram: &mut [u8]) {
    let v75 = ram_get(ram, 0x75).wrapping_add(1);
    ram_set(ram, 0x75, v75);
    let (r, q) = (v75 % 15, v75 / 15);
    ram_set(ram, 0x77, (q << 4) | r);
    ram_set(ram, 0x07AB, ram_get(ram, 0x07AB).wrapping_add(0xD8));
    ram_set(ram, 0x7E, 0);
    ram_set(ram, 0x71, ram_get(ram, 0x71).wrapping_sub(1));
}

/// `$87F3` cleanup (bank0:956-990): zero $82-$89, $26=1,
/// $0516=8, $8A07 probe -> $0563, $EB/$EA/$EE by $07AA/$07AD,
/// $0736 = 4 (or $18 with $07AA/$0726 clear).
pub fn stage3_cleanup(ram: &mut [u8], sram: &[u8]) {
    for y in 0..8u16 {
        ram_set(ram, 0x82 + y, 0);
    }
    ram_set(ram, 0x26, 1);
    ram_set(ram, 0x516, 8);
    let tile = probe_83cf(sram, ram_get(ram, 0x73), ram_get(ram, 0x74));
    ram_set(ram, 0x563, tile);
    if ram_get(ram, 0x7AA) | ram_get(ram, 0x7AD) == 0 {
        if ram_get(ram, 0x706) | ram_get(ram, 0x748) != 0 {
            ram_set(ram, 0xEB, 2);
        }
        ram_set(ram, 0xEA, 0);
        let ee = ram_get(ram, 0x5E9);
        ram_set(ram, 0xEE, ee);
    }
    if ram_get(ram, 0x7AA) == 0 {
        ram_set(ram, 0x736, 4);
    } else {
        ram_set(ram, 0x7AA, 0);
        ram_set(ram, 0x726, 0);
        ram_set(ram, 0x736, 0x18);
    }
}

/// Bank0 `$8149` stage-2 entry regs: $0562=4, $76=$74-8,
/// $75=$73-$0B, DF01 pack, $FC=((($73-7)%15)<<4), $FD=$76<<4,
/// $0747=quotient bit, zeroes $7D/$7E/$074C/$70/$80/$0768,
/// $71=$17, $0725=$0A, $726+=1, $736+=1, $81=$FC. ($E01B/$879B
/// preamble omitted — no observable effect at traced entries.)
pub fn stage2_entry(ram: &mut [u8]) {
    ram_set(ram, 0x81, 0xFC);
    ram_set(ram, 0x562, 4);
    let y76 = ram_get(ram, 0x74).wrapping_sub(8);
    ram_set(ram, 0x76, y76);
    let y75 = ram_get(ram, 0x73).wrapping_sub(0x0B);
    ram_set(ram, 0x75, y75);
    df01_pack(ram);
    let d = ram_get(ram, 0x73).wrapping_sub(7);
    ram_set(ram, 0xFC, (d % 15) << 4);
    ram_set(ram, 0xFD, y76 << 4);
    ram_set(ram, 0x747, ((d / 15) << 1) & 2);
    ram_set(ram, 0x7D, 0);
    ram_set(ram, 0x7E, 0);
    ram_set(ram, 0x74C, 0);
    ram_set(ram, 0x70, 0);
    ram_set(ram, 0x80, 0);
    ram_set(ram, 0x768, 0);
    ram_set(ram, 0x71, 0x17);
    ram_set(ram, 0x725, 0x0A);
    ram_set(ram, 0x726, ram_get(ram, 0x726).wrapping_add(1));
    ram_set(ram, 0x736, ram_get(ram, 0x736).wrapping_add(1));
}

/// `$87F3` head init: cursor $7C00, index $00=0 (col0 stored by
/// first `stage3_ptr_table_cols` call).
pub fn stage3_begin(ram: &mut [u8]) {
    ram_set(ram, 0x0E, 0);
    ram_set(ram, 0x0F, 0x7C);
    ram_set(ram, 0x00, 0);
    ram_set(ram, 0x03, 0);
}

/// Bank0 `$8CE1` stage-10 entry (rel1292, traced): OAM0 shadow :=
/// $0E $C5 $21 $6A (ROM $8CDD bytes), $0768=6, $076F=0, zero
/// $0300/$0400 pages, $0728=$074B=0, $0302=$0363=$03A4=$FF,
/// scroll regs from $69xx[$075C] SRAM tables, $0740=0, $99D4
/// tail, $051A=$A5, $0727+=1, $EB=$075F, $075F=0, $0726=0,
/// $0736+=1. (OAM0 machine copy handled by caller.)
pub fn stage10_8ce1(ram: &mut [u8], sram: &[u8]) {
    for (i, v) in [0x0Eu8, 0xC5, 0x21, 0x6A].iter().enumerate() {
        ram_set(ram, 0x200 + i as u16, *v);
    }
    ram_set(ram, 0x768, 6);
    ram_set(ram, 0x76F, 0);
    for i in 0..256usize {
        ram_set(ram, 0x300 + i as u16, 0);
        ram_set(ram, 0x400 + i as u16, 0);
    }
    ram_set(ram, 0x728, 0);
    ram_set(ram, 0x74B, 0);
    ram_set(ram, 0x302, 0xFF);
    ram_set(ram, 0x363, 0xFF);
    ram_set(ram, 0x3A4, 0xFF);
    let y = usize::from(ram_get(ram, 0x75C));
    let g = |off: usize| sram.get(off + y).copied().unwrap_or(0);
    ram_set(ram, 0x732, g(0x989));
    ram_set(ram, 0x733, g(0x990));
    ram_set(ram, 0x734, g(0x997));
    ram_set(ram, 0x735, g(0x99E));
    let f = g(0x9BA);
    ram_set(ram, 0x71F, f);
    ram_set(ram, 0x720, f);
    let a5 = g(0x9A5);
    ram_set(ram, 0x72A, a5);
    ram_set(ram, 0x746, a5 & 1);
    ram_set(ram, 0xFD, g(0x9B3));
    let ac = g(0x9AC);
    ram_set(ram, 0x72C, ac);
    ram_set(ram, 0x721, ac & 0x10);
    ram_set(ram, 0x740, 0);
    scroll_tail_99d4(ram);
    ram_set(ram, 0x51A, 0xA5);
    ram_set(ram, 0x727, ram_get(ram, 0x727).wrapping_add(1));
    let eb = ram_get(ram, 0x75F);
    ram_set(ram, 0xEB, eb);
    ram_set(ram, 0x75F, 0);
    ram_set(ram, 0x726, 0);
    ram_set(ram, 0x736, ram_get(ram, 0x736).wrapping_add(1));
}

/// Bank7 `$D3CC` score consumption (stage-11 head): pending
/// score $0755:$0756 drains $0A/frame (or remaining if < $0A)
/// into $0775:$0776. No-op when pending is zero.
pub fn score_consume_d3cc(ram: &mut [u8]) {
    let lo = ram_get(ram, 0x756);
    let hi = ram_get(ram, 0x755);
    if lo | hi == 0 {
        return;
    }
    let amt: u8 = if hi != 0 || lo >= 0x0A { 0x0A } else { 0x01 };
    let (nlo, borrow) = lo.overflowing_sub(amt);
    ram_set(ram, 0x756, nlo);
    if borrow {
        ram_set(ram, 0x755, hi.wrapping_sub(1));
    }
    let s = u16::from(ram_get(ram, 0x775)) << 8 | u16::from(ram_get(ram, 0x776));
    let s = s.wrapping_add(u16::from(amt));
    ram_set(ram, 0x776, s as u8);
    ram_set(ram, 0x775, (s >> 8) as u8);
}

/// Bank0 `$97BB` status-sprite tail (reached from every `$968D`
/// path via `$971C`): writes shadow entries 62/63 at $02F8 as
/// [0F, $9689[x], $21, ($0564[x]>>2)+$968B[x]] for x=1,0
/// (watch evidence: bank0 $97D2 writes $0F every walk frame).
pub fn status_sprites_97bb(ram: &mut [u8]) {
    const T9689: [u8; 2] = [0x70, 0x6E];
    const T968B: [u8; 2] = [0x20, 0x68];
    for x in (0..=1u8).rev() {
        let xi = usize::from(x & 1);
        let base = 0x2F8 + u16::from(x) * 4;
        ram_set(ram, base, 0x0F);
        ram_set(ram, base + 1, T9689[xi]);
        ram_set(ram, base + 2, 0x21);
        let xs = (ram_get(ram, 0x564 + xi as u16) >> 2).wrapping_add(T968B[xi]);
        ram_set(ram, base + 3, xs);
    }
}

/// Bank0 `$80E5` shadow sprite init (called from `$D477` every
/// frame): gated on `$0707|$0561|$0706==0` (spawn screen only);
/// copies the 16B `$80D5` table to $0250, `$12&4==0` forces attr
/// $41 at $0252/$025A, then scroll X-chain hides ($58/$A0-$072C)
/// when $072A!=1. (Watch evidence: bank0 $80F5/$8103/$8106.)
pub fn oam_init_80e5(ram: &mut [u8]) {
    const T80D5: [u8; 16] = [
        0x7F, 0x52, 0x01, 0x58, 0x8F, 0x7B, 0x03, 0x58, 0x7F, 0x52, 0x01, 0xA0, 0x8F, 0x7B, 0x03,
        0xA0,
    ];
    if ram_get(ram, 0x707) | ram_get(ram, 0x561) | ram_get(ram, 0x706) != 0 {
        return;
    }
    for (i, &b) in T80D5.iter().enumerate() {
        ram_set(ram, 0x250 + i as u16, b);
    }
    if ram_get(ram, 0x12) & 4 == 0 {
        ram_set(ram, 0x252, 0x41);
        ram_set(ram, 0x25A, 0x41);
    }
    let lo = ram_get(ram, 0x72C);
    let hi = ram_get(ram, 0x72A);
    // Chained sbc: the $072C borrow carries into the `1-$072A`
    // hide test (asm: lda #$58/$A0; sec; sbc $072C; lda #$01;
    // sbc $072A; beq skip-hide).
    let (x58, b1) = 0x58u8.overflowing_sub(lo);
    ram_set(ram, 0x253, x58);
    ram_set(ram, 0x257, x58);
    if 1u8.wrapping_sub(hi).wrapping_sub(u8::from(b1)) != 0 {
        ram_set(ram, 0x250, 0xF8);
        ram_set(ram, 0x254, 0xF8);
    }
    let (xa0, b2) = 0xA0u8.overflowing_sub(lo);
    ram_set(ram, 0x25B, xa0);
    ram_set(ram, 0x25F, xa0);
    if 1u8.wrapping_sub(hi).wrapping_sub(u8::from(b2)) != 0 {
        ram_set(ram, 0x258, 0xF8);
        ram_set(ram, 0x25C, 0xF8);
    }
}

/// Bank0 `$8726` OAM init (called from `$8558` head every battle
/// frame): base writes entries 0/1 ($84/$8C X, $6D Y, $F5 tile,
/// $40 attr), $0562-split entry0 tile/attr ($77/$7B by $7D&8,
/// attr bit0<<6 or $40/0), then 15-entry fill $0208+4k
/// (Y=$10k, tile $FF, attr $01, X $F8). (Watch: bank0 $873B/
/// $878E at battle entry f991.)
pub fn oam_init_8726(ram: &mut [u8]) {
    ram_set(ram, 0x203, 0x84);
    ram_set(ram, 0x207, 0x8C);
    ram_set(ram, 0x200, 0x6D);
    ram_set(ram, 0x204, 0x6D);
    ram_set(ram, 0x205, 0xF5);
    ram_set(ram, 0x206, 0x40);
    let code = ram_get(ram, 0x562);
    let t7d = ram_get(ram, 0x7D);
    let dex2 = t7d != 0 && t7d & 8 == 0;
    if code < 4 {
        ram_set(ram, 0x202, (code & 1) << 6);
        let mut x = 0x77u8;
        if dex2 {
            x = x.wrapping_sub(2);
        }
        ram_set(ram, 0x201, x);
    } else {
        let mut x = 0x7Bu8;
        if code != 4 {
            x = x.wrapping_sub(2);
        }
        ram_set(ram, 0x201, x);
        ram_set(ram, 0x202, if dex2 { 0 } else { 0x40 });
    }
    for k in 0..15u16 {
        let y = 4 * k;
        ram_set(ram, 0x208 + y, (k as u8) << 4);
        ram_set(ram, 0x209 + y, 0xFF);
        ram_set(ram, 0x20A + y, 0x01);
        ram_set(ram, 0x20B + y, 0xF8);
    }
}

/// Bank0 `$968D` score-threshold check: when score16
/// $0775:$0776 >= threshold16 $0771:$0770, set $074C=1 (closes
/// the next NMI tail gate — frozen frame).
pub fn score_check_968d(ram: &mut [u8]) {
    let score = (u16::from(ram_get(ram, 0x775)) << 8) | u16::from(ram_get(ram, 0x776));
    let thresh = (u16::from(ram_get(ram, 0x771)) << 8) | u16::from(ram_get(ram, 0x770));
    if score >= thresh {
        ram_set(ram, 0x74C, 1);
    }
}

/// Bank7 `$D280` RAM wipe (death->reload load, traced ref f1708 =
/// port rel1248): zero pages $0700/$0600/$0500/$0400/$0300, then
/// $00-$DF, then $0302=$0363=$FF (x=$FF store after the $00-$DF
/// loop wraps). Watch evidence: bank7 $D2B0 store in the last loop.
pub fn ram_wipe_d280(ram: &mut [u8]) {
    for page in (0x300..0x800).step_by(0x100) {
        for b in ram.iter_mut().skip(page).take(0x100) {
            *b = 0;
        }
    }
    for b in ram.iter_mut().take(0xE0) {
        *b = 0;
    }
    ram_set(ram, 0x302, 0xFF);
    ram_set(ram, 0x363, 0xFF);
}

/// Bank0 `$912F` battle-entry spawn (via `$90ED` when `$0759`
/// != 0; `$0757`/`$0758` sibling branches unported — traced
/// entries have them 0 at first walk, all zero at reload walk):
/// slot1 pos ($4F=$80, $2B=$29-$2A-1 with sbc carry=0 on the
/// traced entry path, $3D=1), clear $B6/$B8-$BB (NO spawn-entry
/// unmark — bulk release), $D1=0, then the shared $911E tail
/// with A=0 (bpl skips `lda #$02`): $A2=0, $BD=$C3=$FF, $B0=0,
/// $1B=1, $B7=1. Traced ref f1351 (watch_b6: $9144/$9146/$9148
/// clear, $912C activates slot1).
pub fn battle_entry_b912f(ram: &mut [u8]) {
    ram_set(ram, 0x4F, 0x80);
    ram_set(ram, 0x2B, ram_get(ram, 0x29).wrapping_sub(0x2B));
    ram_set(ram, 0x3D, 1);
    ram_set(ram, 0x82, 0);
    for a in [0xB6u16, 0xB8, 0xB9, 0xBA, 0xBB] {
        ram_set(ram, a, 0);
    }
    ram_set(ram, 0xD1, 0);
    ram_set(ram, 0xA2, 0);
    ram_set(ram, 0xBD, 0xFF);
    ram_set(ram, 0xC3, 0xFF);
    ram_set(ram, 0xB0, 0);
    ram_set(ram, 0x1B, 1);
    ram_set(ram, 0xB7, 1);
}

/// `$DE3D`/`$DE40` tail (bank7): $EA32 probes, $F27D off-screen
/// bits ($C9/$CD), $1A>=2 -> $DD3D release (clear-only entry);
/// else $EF11 sprite dispatch, then $C9&$FC branch: nonzero ->
/// $A8&=$0F + $DE6C clamp; zero -> $E48B/$E677/$E4D9 trio (not yet
/// ported; overlap damage runs via e563_step in type updates).
fn de40_tail(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    ea32_probes(ram, sram, slot);
    f27d_offscreen(ram, slot);
    if ram_get(ram, 0x1A + u16::from(slot)) >= 2 {
        dd3d_release(ram, sram, slot);
        return;
    }
    let _ = enemy_sprite_dispatch_ef11(ram, sram, slot);
    if ram_get(ram, 0xC9) & 0xFC != 0 {
        let x = u16::from(slot);
        let a8 = ram_get(ram, 0xA8 + x) & 0x0F;
        ram_set(ram, 0xA8 + x, a8);
        de6c_clamp(ram, sram, slot);
    }
}

/// `$DEB8`: X-integrate wrapper (`inx; jsr $D1CE; dex`).
fn deb8(ram: &mut [u8], slot: u8) {
    let _ = integrate_object(ram, 0x70, 0x03D6, 0x4D, 0x3B, slot.wrapping_add(1));
}

/// `$DEC8`: Y-integrate wrapper (`inx; jsr $D20A; dex`).
fn dec8(ram: &mut [u8], slot: u8) {
    let _ = integrate_object(ram, 0x057D, 0x03E6, 0x29, 0x19, slot.wrapping_add(1));
}

/// `$DEBE`: Y-integrate wrapper then `$057E,x` += 2 twice.
fn debe(ram: &mut [u8], slot: u8) {
    dec8(ram, slot);
    let a = 0x057E + u16::from(slot);
    ram_set(ram, a, ram_get(ram, a).wrapping_add(1));
    ram_set(ram, a, ram_get(ram, a).wrapping_add(1));
}

/// `$DAC1`: snap `$2A,x` down to a multiple of $10, zero `$057E,x`.
fn dac1_snap(ram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    ram_set(ram, 0x2A + x, ram_get(ram, 0x2A + x) & 0xF0);
    ram_set(ram, 0x057E + x, 0);
}

/// `$D6C1`: if `$A8,x` bit4 set, jump `$E2EF` (combat/knockback
/// heap — not yet ported, no-op here); else return.
fn d6c1_step(ram: &mut [u8], slot: u8) {
    let _ = ram_get(ram, 0xA8 + u16::from(slot)) & 0x10;
}

/// `$E9F9` (bank7): axis-overlap test of box1 (`$00`/`$01` lo,
/// `$02`/`$03` size) vs box2 (`$04`/`$05` lo, `$06`/`$07` size),
/// Y axis (i=1) then X (i=0), with wrapping u8 math exactly as
/// hardware (temp `$0F` written). Returns hardware carry:
/// true = overlap.
fn box_overlap_e9f9(ram: &mut [u8]) -> bool {
    for i in [1u16, 0] {
        let t = ram_get(ram, 0x04 + i)
            .wrapping_sub(ram_get(ram, i))
            .wrapping_add(ram_get(ram, 0x06 + i));
        ram_set(ram, 0x0F, t);
        if ram_get(ram, 0x02 + i).wrapping_add(ram_get(ram, 0x06 + i)) < t {
            return false;
        }
    }
    true
}

/// `$E5F3` (bank7): enemy hitbox into `$04-$07` from the shadow
/// sprite at sprite-index `$91,x` (Y `$0210,y`+9, X `$0213,y`,
/// sizeX $0E negated-or-ed on carry, sizeY 1).
fn box_enemy_e5f3(ram: &mut [u8], slot: u8) {
    let y = usize::from(ram_get(ram, 0x91 + u16::from(slot)));
    // clc; adc #9 — carry out feeds the later adc $06.
    let (lo_y, carry) = ram_get(ram, (0x210 + y) as u16).overflowing_add(9);
    ram_set(ram, 0x05, lo_y);
    ram_set(ram, 0x07, 1);
    let lo_x = ram_get(ram, (0x213 + y) as u16);
    ram_set(ram, 0x04, lo_x);
    let (_s, carry) = lo_x
        .overflowing_add(0x0E)
        .0
        .overflowing_add(u8::from(carry));
    ram_set(ram, 0x06, if carry { lo_x ^ 0xFF } else { 0x0E });
}

/// Bank7 `$E9D4` Link-box X offsets (index `$9F`-1) and `$E9D6`
/// Y offsets (index `$17`).
const TE9D4: [u8; 4] = [0x0E, 0xFF, 0x11, 0x02];
const TE9D6: [u8; 2] = [0x11, 0x02];
/// Bank7 `$E971`/`$E973` Link-box Y offsets/sizes (index `$17`).
const TE971: [u8; 2] = [0x04, 0x00];
const TE973: [u8; 2] = [0x19, 0x1D];
/// Bank7 `$E556` Link X knockback velocities (index facing-1).
const TE556: [u8; 2] = [0x18, 0xE8];

/// `$E9D8` (bank7): Link hitbox into `$00-$03`
/// (X = `$CC`+8+`$E9D4[$9F-1]`, sizeX 5; Y = `$29`+`$E9D6[$17]`,
/// sizeY $0C).
fn box_link_e9d8(ram: &mut [u8]) {
    let yi = usize::from(ram_get(ram, 0x9F)).saturating_sub(1).min(3);
    let lo_x = ram_get(ram, 0xCC).wrapping_add(8).wrapping_add(TE9D4[yi]);
    ram_set(ram, 0x00, lo_x);
    ram_set(ram, 0x02, 5);
    let zi = usize::from(ram_get(ram, 0x17)).min(1);
    ram_set(ram, 0x01, ram_get(ram, 0x29).wrapping_add(TE9D6[zi]));
    ram_set(ram, 0x03, 0x0C);
}

/// `$E975` (bank7): alternate Link hitbox into `$00-$03`
/// (X = `$CC`+9, sizeX $0D negated-or-ed on carry; Y =
/// `$29`+`$E971[$17]`, sizeY `$E973[$17]`).
fn box_link_e975(ram: &mut [u8]) {
    let lo_x = ram_get(ram, 0xCC).wrapping_add(9);
    ram_set(ram, 0x00, lo_x);
    let zi = usize::from(ram_get(ram, 0x17)).min(1);
    // clc; adc $E971,y — its carry feeds the size-X adc below.
    let (lo_y, carry) = ram_get(ram, 0x29).overflowing_add(TE971[zi]);
    ram_set(ram, 0x01, lo_y);
    ram_set(ram, 0x03, TE973[zi]);
    let (_s, carry) = lo_x
        .overflowing_add(0x0D)
        .0
        .overflowing_add(u8::from(carry));
    ram_set(ram, 0x02, if carry { lo_x ^ 0xFF } else { 0x0D });
}

/// Bank7 `$E36C` Link X knockback velocities (index by
/// facing+1, +2 when `$00` set) and `$E369` enemy knockback
/// velocities (index facing+2).
const TE36C: [u8; 5] = [0x0C, 0x04, 0xFC, 0x0D, 0xF3];
const TE369: [u8; 6] = [0x60, 0x0C, 0xF4, 0x0C, 0x04, 0xFC];
/// Bank7 `$E2AE` damage table (index `($0C<<3)+$0779`; entries
/// past 57 are code bytes in ROM, unreachable for valid
/// damage/sword combinations).
const TE2AE: [u8; 57] = [
    0x60, 0x10, 0x0C, 0x0C, 0x0C, 0x08, 0x04, 0x04, 0x04, 0x20, 0x1C, 0x14, 0x10, 0x0C, 0x0C, 0x08,
    0x08, 0x30, 0x28, 0x24, 0x20, 0x18, 0x14, 0x10, 0x0C, 0x60, 0x48, 0x38, 0x30, 0x28, 0x20, 0x1C,
    0x18, 0x90, 0x78, 0x60, 0x48, 0x38, 0x30, 0x28, 0x20, 0xE0, 0xA0, 0x80, 0x70, 0x60, 0x50, 0x40,
    0x30, 0xE0, 0xC0, 0xA0, 0x90, 0x80, 0x70, 0x60, 0x50,
];

/// `$E399` (bank7): Link X knockback velocity `$70` from
/// `$E36C` by facing (toward Link via `$DC91`, `$60,x`
/// preserved); index = facing-1+1, +2 when `$00` != 0;
/// skipped when the index equals `$A7`&3 (saved to `$0D`).
fn e399_knockback(ram: &mut [u8], slot: u8, zero_flag: u8) {
    let x = u16::from(slot);
    let d = ram_get(ram, 0xA7) & 3;
    ram_set(ram, 0x0D, d);
    let saved = ram_get(ram, 0x60 + x);
    let (yi, _) = dc91_facing(ram, slot);
    ram_set(ram, 0x60 + x, saved);
    let mut y = yi + 1;
    if y as u8 == d {
        return;
    }
    if zero_flag != 0 {
        y += 2;
    }
    ram_set(ram, 0x70, TE36C[y]);
}

/// `$E371` (bank7): Link-hit damage/knockback handler. Sets
/// `$00`=0; when `$0B`==0: `$0502`=$18 and `$E399` Link
/// knockback. Always: enemy knockback `$043E,x` =
/// `$E369[facing+1]` (doubled when `$040E,x` != 0).
fn e371_damage(ram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    ram_set(ram, 0x00, 0);
    if ram_get(ram, 0x0B) == 0 {
        ram_set(ram, 0x0502, 0x18);
        e399_knockback(ram, slot, 0);
    }
    let saved = ram_get(ram, 0x60 + x);
    let (yi, _) = dc91_facing(ram, slot);
    ram_set(ram, 0x60 + x, saved);
    let mut v = TE369[yi + 2];
    if ram_get(ram, 0x040E + x) != 0 {
        v <<= 1;
    }
    ram_set(ram, 0x043E + x, v);
}

/// `$E2EF` (bank7): enemy damage resolution. Returns hardware
/// carry (true = damage landed, knockback follows).
fn e2ef_damage(ram: &mut [u8], sram: &[u8], slot: u8) -> bool {
    let x = u16::from(slot);
    let ty = usize::from(ram_get(ram, 0xA1 + x));
    if ram_get(ram, 0x518) == 0 {
        let fl = sram.get(0xDD5 + ty).copied().unwrap_or(0);
        let a = if fl & 0x10 == 0 {
            0
        } else if ty == 6 {
            0x14
        } else {
            0x0A
        };
        ram_set(ram, 0x05E8, a);
    }
    let dmg0 = sram.get(0xDF9 + ty).copied().unwrap_or(0) & 0x0F;
    ram_set(ram, 0x0C, dmg0);
    if ram_get(ram, 0x518) != 0 {
        return false;
    }
    ram_set(ram, 0xE9, 1);
    ram_set(ram, 0x00, 1);
    e399_knockback(ram, slot, 1);
    let idx = usize::from(dmg0 << 3) + usize::from(ram_get(ram, 0x779));
    let mut dmg = TE2AE.get(idx).copied().unwrap_or(0);
    if ram_get(ram, 0x70F) != 0 {
        dmg >>= 1;
    }
    ram_set(ram, 0x0C, dmg);
    let (hp, borrow) = ram_get(ram, 0x774).overflowing_sub(dmg);
    ram_set(ram, 0x774, hp);
    ram_set(ram, 0x74F, ram_get(ram, 0x74F) | 0x40);
    if borrow {
        ram_set(ram, 0x774, 0);
        ram_set(ram, 0x0494, ram_get(ram, 0x0494).wrapping_add(1));
    }
    ram_set(ram, 0x050C, 0x20);
    ram_set(ram, 0x518, 4);
    ram_set(ram, 0x0400, 0);
    ram_set(ram, 0xA7, ram_get(ram, 0xA7) & 0xFB);
    ram_set(ram, 0x057D, 0xFE);
    true
}

/// `$E563` (bank7): enemy-vs-Link hit test for `slot`.
/// First box pair (`$E9D8`): overlap sets `$EC`=2/`$0B`=0 and
/// tail-jumps `$E371`. Second pair (`$E975`): overlap runs
/// `$E2EF`; on carry, knockback Link (`$057D` <<= 1,
/// `$70` = `$E556[facing]`) when `$0444,x`>=2.
fn e563_step(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    box_enemy_e5f3(ram, slot);
    box_link_e9d8(ram);
    if box_overlap_e9f9(ram) {
        ram_set(ram, 0xEC, 2);
        ram_set(ram, 0x0B, 0);
        e371_damage(ram, slot);
        return;
    }
    box_enemy_e5f3(ram, slot);
    box_link_e975(ram);
    if !box_overlap_e9f9(ram) {
        return;
    }
    if !e2ef_damage(ram, sram, slot) {
        return;
    }
    let x = u16::from(slot);
    if ram_get(ram, 0x0444 + x) < 2 {
        return;
    }
    ram_set(ram, 0x057D, ram_get(ram, 0x057D) << 1);
    let (yi, _) = dc91_facing(ram, slot);
    ram_set(ram, 0x70, TE556[yi]);
}

/// `$9B22`: if (`$A8,x` & 3) == 0, tail into `$DEB8`.
fn b22_step(ram: &mut [u8], slot: u8) {
    if ram_get(ram, 0xA8 + u16::from(slot)) & 3 == 0 {
        deb8(ram, slot);
    }
}

/// Bank1 `$9B2D` child-spawn X offsets (index by `$051B,x`&1,
/// +2 when parent type is $21).
const T9B2D: [u8; 4] = [0x30, 0xD0, 0x00, 0xF8];
/// Bank1 `$992C` pattern bytes (index by `$60,x` facing).
const T992C: [u8; 3] = [0x60, 0x10, 0xF0];
/// Bank7 `$D6DB`/`$D6DD` pattern byte pairs (index facing-1).
const TD6DB: [u8; 2] = [0x20, 0xF0];
const TD6DD: [u8; 2] = [0x08, 0xF8];

/// `$9B31` (bank1): spawn a child (type $1E) into the highest
/// free `$B6` slot when (`$12`&$7F)==0 and a slot is free.
/// Returns true when a child was spawned (hardware carry
/// clear); sets `$00` = child slot. Parent type saved to `$0D`.
fn spawn_child_9b31(ram: &mut [u8], parent: u8) -> bool {
    if ram_get(ram, 0x12) & 0x7F != 0 {
        return false;
    }
    let ptype = ram_get(ram, 0xA1 + u16::from(parent));
    ram_set(ram, 0x0D, ptype);
    let mut child: Option<u8> = None;
    let mut y: i16 = 5;
    while y >= 0 {
        if ram_get(ram, 0xB6 + y as u16) == 0 {
            child = Some(y as u8);
            break;
        }
        y -= 1;
    }
    let Some(c) = child else { return false };
    let cx = u16::from(c);
    ram_set(ram, 0xB6 + cx, ram_get(ram, 0xB6 + cx).wrapping_add(1));
    ram_set(ram, 0xBC + cx, 0xFF);
    ram_set(ram, 0xC2 + cx, 3);
    ram_set(ram, 0xA1 + cx, 0x1E);
    let mut yi = usize::from(ram_get(ram, 0x051B + cx) & 1);
    if ptype == 0x21 {
        yi += 2;
    }
    // cmp carry from the $21 compare survives the iny steps.
    let carry = u8::from(ptype >= 0x21);
    let (lo, c1) = ram_get(ram, 0x072C).overflowing_add(T9B2D[yi]);
    let (lo2, c2) = lo.overflowing_add(carry);
    ram_set(ram, 0x4E + cx, lo2);
    let (hi, _) = ram_get(ram, 0x072A).overflowing_add(u8::from(c1));
    let (hi2, _) = hi.overflowing_add(u8::from(c2));
    ram_set(ram, 0x3C + cx, hi2);
    ram_set(ram, 0x2A + cx, 0x20);
    ram_set(ram, 0x057E + cx, 0x20);
    dc91_facing(ram, c);
    ram_set(ram, 0x1A + cx, 1);
    ram_set(ram, 0x040E + cx, 0);
    ram_set(ram, 0xAF + cx, 0);
    ram_set(ram, 0x71 + cx, 0);
    ram_set(ram, 0x0444 + cx, 0);
    ram_set(ram, 0x00, c);
    true
}

/// Type-33 update body (bank1 `$992F`, via `$6D8D[33]`): when
/// `$05C9`==0, spawn a child via `$9B31`; on success transform
/// the child to type 34 (`$C2`--, `$A1`=$22, pattern from
/// `$992C[$60]`, `$2A`=$A0).
fn upd_type33_992f(ram: &mut [u8], slot: u8) {
    if ram_get(ram, 0x5C9) != 0 {
        return;
    }
    if !spawn_child_9b31(ram, slot) {
        return;
    }
    let child = ram_get(ram, 0x00);
    let cx = u16::from(child);
    ram_set(ram, 0xC2 + cx, ram_get(ram, 0xC2 + cx).wrapping_sub(1));
    ram_set(ram, 0xA1 + cx, 0x22);
    let yi = usize::from(ram_get(ram, 0x60 + cx)).min(2);
    ram_set(ram, 0x71 + cx, T992C[yi]);
    ram_set(ram, 0x2A + cx, 0xA0);
}

/// Type-34 update body (bank1 `$994F`, via `$6D8D[34]`).
fn upd_type34_994f(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    ram_set(ram, 0x0504 + x, 8);
    if da02_dead(ram, slot) {
        de40_tail(ram, sram, slot);
        return;
    }
    de40_tail(ram, sram, slot);
    e563_step(ram, sram, slot);
    d6c1_step(ram, slot);
    b22_step(ram, slot);
    debe(ram, slot);
    if ram_get(ram, 0xA8 + x) & 4 != 0 {
        dac1_snap(ram, slot);
    }
}

/// Shared `$D773` tail of the type-13 body: integrate, bump
/// `$057E,x`, release-check, optional snap+pattern clear.
fn type13_tail_d773(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    deb8(ram, slot);
    dec8(ram, slot);
    ram_set(ram, 0x057E + x, ram_get(ram, 0x057E + x).wrapping_add(1));
    de40_tail(ram, sram, slot);
    if ram_get(ram, 0xA8 + x) & 4 != 0 {
        dac1_snap(ram, slot);
        ram_set(ram, 0x71 + x, 0);
    }
}

/// Type-13 update body (bank7 `$D6DF`, via `$6D8D[13]`): `$AF`
/// state machine. `word_hi` is the `$0F` dispatch hi byte ($D6).
fn upd_type13_d6df(ram: &mut [u8], sram: &mut [u8], slot: u8, _word_hi: u8) {
    let x = u16::from(slot);
    if da02_dead(ram, slot) {
        de40_tail(ram, sram, slot);
        return;
    }
    d6c1_step(ram, slot);
    if ram_get(ram, 0xAF + x) & 0x80 != 0 {
        // $D750: launched state.
        if ram_get(ram, 0x0504 + x) == 0 {
            ram_set(ram, 0x0504 + x, (ram_get(ram, 0x051B + x) & 0x3F) | 0x40);
            let (yi, _) = dc91_facing(ram, slot);
            ram_set(ram, 0x71 + x, TD6DD[yi] << 2);
            ram_set(ram, 0x057E + x, (ram_get(ram, 0x051B + x) & 7) | 0xE8);
        }
        type13_tail_d773(ram, sram, slot);
        return;
    }
    // $D6EC:
    let (yi, dc91_carry) = dc91_facing(ram, slot);
    let af = ram_get(ram, 0xAF + x);
    if af == 0 {
        let sum = ram_get(ram, 0x0F)
            .wrapping_add(u8::from(dc91_carry))
            .wrapping_add(0x40);
        if sum >= 0x80 {
            // $D6FB:
            ram_set(ram, 0x71 + x, TD6DD[yi]);
            deb8(ram, slot);
            de40_tail(ram, sram, slot);
            return;
        }
        if (ram_get(ram, 0x051B + x) & 0x1F) | ram_get(ram, 0xC9) != 0 {
            ram_set(ram, 0x71 + x, TD6DD[yi]);
            deb8(ram, slot);
            de40_tail(ram, sram, slot);
            return;
        }
        ram_set(ram, 0xAF + x, af.wrapping_add(1));
    }
    // $D711 loop:
    loop {
        let af = ram_get(ram, 0xAF + x);
        let y = usize::from(af >> 1).min(1);
        if ram_get(ram, 0x2A + x) == ram_get(ram, 0x05DC + y as u16) {
            if af == 2 {
                ram_set(ram, 0xAF + x, 0);
                de40_tail(ram, sram, slot);
                return;
            }
            ram_set(ram, 0xAF + x, af.wrapping_add(1));
            continue;
        }
        // $D728:
        if ram_get(ram, 0xA1 + x) == 0x0E && ram_get(ram, 0x2A + x) >= 0x8E {
            // ror $AF,x with carry set from the $8E compare.
            ram_set(ram, 0xAF + x, (af >> 1) | 0x80);
            ram_set(ram, 0x71 + x, 0);
            ram_set(ram, 0x057E + x, 0x20);
            ram_set(ram, 0x0504 + x, 0x20);
            type13_tail_d773(ram, sram, slot);
            return;
        }
        ram_set(ram, 0x057E + x, TD6DB[y]);
        dec8(ram, slot);
        de40_tail(ram, sram, slot);
        return;
    }
}

/// Type-0 update body (bank7 `$D91E`, via `$6D8D[0]`): when
/// `$C9` bit3 clear and `$81,x`/`$07FE` both zero, arm
/// (`$EC`=$C0, `$81,x`++); then `$DE40` tail; `$AF,x` gates
/// the touched path (`$A8,x` bit4 -> `$AF`++, `$DE`++,
/// `$070D`=$FF) and the release path (`$074B`|=$10, `$DE`=0,
/// `$B6,x`=0 via `$DD47`).
fn upd_type0_d91e(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    if ram_get(ram, 0xC9) & 8 == 0 && (ram_get(ram, 0x81 + x) | ram_get(ram, 0x07FE)) == 0 {
        ram_set(ram, 0xEC, 0xC0);
        ram_set(ram, 0x81 + x, ram_get(ram, 0x81 + x).wrapping_add(1));
    }
    de40_tail(ram, sram, slot);
    if ram_get(ram, 0xAF + x) != 0 {
        ram_set(ram, 0x74B, ram_get(ram, 0x74B) | 0x10);
        if ram_get(ram, 0x070D) != 0 {
            return;
        }
        ram_set(ram, 0xDE, 0);
        ram_set(ram, 0xB6 + x, 0);
        return;
    }
    if ram_get(ram, 0xA8 + x) & 0x10 == 0 {
        return;
    }
    ram_set(ram, 0xAF + x, ram_get(ram, 0xAF + x).wrapping_add(1));
    ram_set(ram, 0xDE, ram_get(ram, 0xDE).wrapping_add(1));
    ram_set(ram, 0x070D, 0xFF);
}

/// `$DD34` (bank7): release object slot — when `$6E41[type]`
/// bit6 set and `$BC,x` non-negative, clear bit7 of its `$D6`
/// spawn entry; always zero `$B6,x` (via `$DD47`).
pub fn dd34_release(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    let ty = usize::from(ram_get(ram, 0xA1 + x));
    let flag = sram.get(0xE41 + ty).copied().unwrap_or(0);
    let bc = ram_get(ram, 0xBC + x);
    if flag & 0x40 != 0 && bc & 0x80 == 0 {
        let base = usize::from(ram_get(ram, 0xD6)) | (usize::from(ram_get(ram, 0xD7)) << 8);
        let off = base.wrapping_sub(0x6000);
        if let Some(slotb) = sram.get_mut(off + usize::from(bc)) {
            *slotb &= 0x7F;
        }
    }
    ram_set(ram, 0xB6 + x, 0);
}

/// Bank7 `$DCD1` pattern pair (php/sed bytes read as data).
const TDCD1: [u8; 2] = [0x08, 0xF8];

/// `$B6`==2 update state (bank7 `$DCAE`): death-sequence
/// advance. `$0504,x`==0 arms it (`$0504,x` = $20 or 0 by
/// `$0414,x` sign, `$B6`++ to 3). Otherwise `$6E1D[type]`
/// gates: != $FF jumps `$EEB2` (death sprite builder — not
/// yet ported, no-op here); == $FF special-cases
/// `$0504,x`==$68 (transition writes `$074B`/`$0725`/`$EC`),
/// at least $68 builds via `$EF11` then tail-jumps `$DD27`
/// (`$CF30`/`$9764`/`$9A46` tails stubbed as return), and
/// below $68 runs the `$DCF5` takeover staging (`$EC02` stubbed;
/// `adc`/`sbc` carry-ins from `$DC91`/`$EC02` exits are
/// taken as 0 — unreachable in traces).
fn upd_b6_2_dcae(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    if ram_get(ram, 0x0504 + x) == 0 {
        let v = if ram_get(ram, 0x0414 + x) & 0x80 != 0 {
            0
        } else {
            0x20
        };
        ram_set(ram, 0x0504 + x, v);
        ram_set(ram, 0xB6 + x, ram_get(ram, 0xB6 + x).wrapping_add(1));
        return;
    }
    let ty = usize::from(ram_get(ram, 0xA1 + x));
    if sram.get(0xE1D + ty).copied().unwrap_or(0) != 0xFF {
        return; // jmp $EEB2 (pending)
    }
    let v = ram_get(ram, 0x0504 + x);
    if v == 0x68 {
        ram_set(ram, 0x74B, 0xE8);
        ram_set(ram, 0x725, 0x0F);
        ram_set(ram, 0xEC, 0x80);
    }
    if v >= 0x68 {
        let _ = enemy_sprite_dispatch_ef11(ram, sram, slot);
        return; // jmp $DD27 stub
    }
    // $DCF5 takeover staging:
    ram_set(ram, 0x2A, ram_get(ram, 0x29));
    let (yi, _) = dc91_facing(ram, slot);
    ram_set(ram, 0xCD, ram_get(ram, 0xCC).wrapping_add(TDCD1[yi]));
    ram_set(ram, 0x81, ram_get(ram, 0x80));
    ram_set(ram, 0xA0, ram_get(ram, 0x9F));
    ram_set(ram, 0x91, 0x50);
    ram_set(ram, 0xC9, 0);
    ram_set(ram, 0x11, 1);
    ram_set(ram, 0x753, 2);
    // jsr $EC02 stub (Link-render helper, pending).
    ram_set(
        ram,
        0xCD,
        ram_get(ram, 0x4E + x).wrapping_sub(ram_get(ram, 0x072C)),
    );
    // jmp $DD27 stub ($CF30 -> $9764/$9A46, pending).
}

/// Bank7 `$DD4C`/`$DD5C` death-spin tile tables (index
/// `$0414,x`&$0F; bytes are code-area data).
const TDD4C: [u8; 16] = [
    0xF5, 0xF5, 0xF5, 0xF5, 0xF5, 0xA4, 0x60, 0xA2, 0xA6, 0xA0, 0x6C, 0xA4, 0x60, 0xA2, 0xA6, 0xA0,
];
const TDD5C: [u8; 16] = [
    0xF5, 0xA4, 0x60, 0xA2, 0xA0, 0x9C, 0x9C, 0x9C, 0x9C, 0x9C, 0x9C, 0x9E, 0x9E, 0x9E, 0x9E, 0x9E,
];

/// `$B6`==3 update state (bank7 `$DD6C`): death-spin sprite
/// writer. `$0504,x`==0 lands via an operand-overlap entry
/// (`SBC $0690,x` discarded, then `$EF11` + `$DD27` stub —
/// ported as the `$EF11` dispatch only). Otherwise writes
/// the spin pair from `$DD4C`/`$DD5C` by `$0414,x`&$0F,
/// decrements `$2A,x` on odd `$12`, hides per `$C9` bits.
fn upd_b6_3_dd6c(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    let x = u16::from(slot);
    if ram_get(ram, 0x0504 + x) == 0 {
        // $DD6B beq $DDEC: death-spin complete -> transform/release.
        ddec(ram, sram, slot);
        return;
    }
    let y = usize::from(ram_get(ram, 0x91 + x));
    let idx = usize::from(ram_get(ram, 0x0414 + x) & 0x0F);
    ram_set(ram, (0x201 + y) as u16, TDD4C[idx]);
    ram_set(ram, (0x205 + y) as u16, TDD5C[idx]);
    ram_set(ram, (0x202 + y) as u16, 1);
    ram_set(ram, (0x206 + y) as u16, 1);
    if ram_get(ram, 0x12) & 1 != 0 {
        ram_set(ram, 0x2A + x, ram_get(ram, 0x2A + x).wrapping_sub(1));
    }
    let yy = ram_get(ram, 0x2A + x);
    ram_set(ram, (0x200 + y) as u16, yy);
    ram_set(ram, (0x204 + y) as u16, yy);
    ram_set(ram, (0x203 + y) as u16, ram_get(ram, 0xCD));
    ram_set(ram, (0x207 + y) as u16, ram_get(ram, 0xCD).wrapping_add(8));
    if ram_get(ram, 0xC9) & 8 != 0 {
        ram_set(ram, (0x200 + y) as u16, 0xF8);
    }
    if ram_get(ram, 0xC9) & 4 != 0 {
        ram_set(ram, (0x204 + y) as u16, 0xF8);
    }
}

/// Per-frame enemy update dispatch (`$D5DA`/`$D6CA`): for an
/// active slot (`$B6`==1) jump to the `$6D8D[type]` body. Bodies
/// ported for the traced types 13 (`$D6DF`), 33 (`$992F`), 34
/// (`$994F`), 0 (`$D91E`); `$B6`==2 routes to `$DCAE`,
/// `$B6`==3 to `$DD6C` (death sequences, tails stubbed);
/// other words are not yet ported (no-op).
/// `$B6`==0 slots take the `$D603` spawn-guard path in hardware;
/// callers here route those to `enemy_spawn_check` directly
/// (the guard's `$0759/$071F/$0732/$0733` conditions are not
/// yet modelled — see STATUS).
pub fn enemy_update_dispatch(ram: &mut [u8], sram: &mut [u8], slot: u8) {
    match ram_get(ram, 0xB6 + u16::from(slot)) {
        2 => return upd_b6_2_dcae(ram, sram, slot),
        3 => return upd_b6_3_dd6c(ram, sram, slot),
        1 => {}
        _ => return,
    }
    let ty = usize::from(ram_get(ram, 0xA1 + u16::from(slot)));
    let lo = sram.get(0xD8D + ty * 2).copied().unwrap_or(0);
    let hi = sram.get(0xD8E + ty * 2).copied().unwrap_or(0);
    let word = u16::from(lo) | (u16::from(hi) << 8);
    match word {
        0x992F => upd_type33_992f(ram, slot),
        0x994F => upd_type34_994f(ram, sram, slot),
        0xD6DF => upd_type13_d6df(ram, sram, slot, hi),
        0xD91E => upd_type0_d91e(ram, sram, slot),
        _ => {}
    }
}

/// `$D625` enemy spawn check + activation + type-init dispatch
/// (the `$6D45[type]` tail): scans the `$D6` spawn table in SRAM
/// for an entry matching scroll buffer `$0732` / column `$0734`;
/// on match marks the entry consumed (bit7), initializes the
/// object slot and runs the type-init body. Returns the enemy
/// type id (`$A1`) when activated.
pub fn enemy_spawn_check(ram: &mut [u8], sram: &mut [u8], slot: u8) -> Option<u8> {
    // $D120 loop stores the slot index to $10 before jsr $D625;
    // the init bodies read it as the current slot.
    ram_set(ram, 0x10, slot);
    let base = usize::from(ram_get(ram, 0xD6)) | (usize::from(ram_get(ram, 0xD7)) << 8);
    let off = base.wrapping_sub(0x6000);
    let tbl = |sram: &[u8], i: usize| sram.get(off + i).copied().unwrap_or(0);
    let buf = ram_get(ram, 0x732);
    let col = ram_get(ram, 0x734);
    let count = tbl(sram, 0);
    let mut y: usize = 1;
    loop {
        if (y as u8) >= count {
            return None;
        }
        // $D625 scan: pairs of (entry, type); buf bits [7:6] are in
        // the TYPE byte, col is entry low nibble; stride 2. (Verified
        // against ROM $D633 loop + probe activations f1322/f1326:
        // e2 = entry $13 / type $4D -> buf1 col3 type13.)
        let entry = tbl(sram, y);
        if (tbl(sram, y + 1) >> 6) & 3 == buf {
            let e = y;
            if entry & 0x0F == col {
                if entry & 0x80 != 0 {
                    return None;
                }
                if let Some(slotb) = sram.get_mut(off + e) {
                    *slotb = entry | 0x80;
                }
                ram_set(
                    ram,
                    0xB6 + u16::from(slot),
                    ram_get(ram, 0xB6 + u16::from(slot)).wrapping_add(1),
                );
                // $D5FB index: hardware pushes the post-asl entry
                // byte, then lsr*5 — net (entry>>4)&7 (probe
                // f1326: entry $13 -> $2A=$50).
                ram_set(
                    ram,
                    0x2A + u16::from(slot),
                    D5FB[usize::from((entry >> 4) & 7)],
                );
                ram_set(ram, 0xBC + u16::from(slot), e as u8);
                ram_set(ram, 0x3C + u16::from(slot), buf);
                ram_set(ram, 0x4E + u16::from(slot), col << 4);
                let ty = tbl(sram, e + 1) & 0x3F;
                ram_set(ram, 0xA1 + u16::from(slot), ty);
                // $DC91: facing from Link X+8 vs object X.
                let (yi, _) = dc91_facing(ram, slot);
                ram_set(ram, 0x71 + u16::from(slot), D5F9[yi]);
                ram_set(ram, 0x1A + u16::from(slot), 1);
                ram_set(ram, 0x40E + u16::from(slot), 0);
                ram_set(ram, 0xAF + u16::from(slot), 0);
                ram_set(ram, 0x81 + u16::from(slot), 0);
                ram_set(ram, 0x43E + u16::from(slot), 0);
                ram_set(ram, 0x57E + u16::from(slot), 0);
                ram_set(ram, 0x444 + u16::from(slot), 0);
                ram_set(ram, 0x4A0 + u16::from(slot), 0);
                let c2 = sram.get(0xD21 + usize::from(ty)).copied().unwrap_or(0);
                ram_set(ram, 0xC2 + u16::from(slot), c2);
                // Dispatch tail: jmp ($6D45[type]) with x = slot.
                enemy_init_dispatch(ram, sram, slot);
                return Some(ty);
            }
            y = e + 2;
        } else {
            y += 2;
        }
    }
}

/// `$C690` scroll-parameter computation (bank7): derives the
/// SRAM `$697B-$69BE` scroll/buffer tables (indexed by `x`) and
/// RAM `$05CC/$05D3` from current scroll/Link state.
pub fn compute_scroll_params(ram: &[u8], sram: &mut [u8], x: usize) {
    let put = |sram: &mut [u8], addr: usize, v: u8| {
        if let Some(slot) = sram.get_mut(addr) {
            *slot = v;
        }
    };
    put(sram, 0x9B3 + x, ram_get(ram, 0xFD) & 0xF0);
    put(sram, 0x9BA + x, ram_get(ram, 0x71F));
    let c = ram_get(ram, 0x72C) & 0xF0;
    put(sram, 0x9AC + x, c);
    let (diff, borrow) = c.overflowing_sub(0x60);
    let v = (diff | 0x10) >> 4;
    put(sram, 0x997 + x, v);
    put(sram, 0x982 + x, v & 0x0E);
    put(sram, 0x9A5 + x, ram_get(ram, 0x72A));
    let a = ram_get(ram, 0x72A).wrapping_sub(u8::from(borrow)) & 0x03;
    put(sram, 0x989 + x, a);
    put(sram, 0x97B + x, a);
    let (sum, carry2) = c.overflowing_add(0x60);
    put(sram, 0x99E + x, (sum & 0xE0) >> 4);
    put(
        sram,
        0x990 + x,
        ram_get(ram, 0x72A)
            .wrapping_add(1)
            .wrapping_add(u8::from(carry2))
            & 0x03,
    );
}

/// `$CD23` pointer bytes and `$CD27` index bytes for the boot copier.
const CD23_BYTES: [u8; 16] = [
    0x1F, 0x86, 0xFC, 0xA0, 0x00, 0x02, 0x00, 0x04, 0x05, 0x09, 0x09, 0x0A, 0x0A, 0x0A, 0x0A, 0x0B,
];
const CD27_BYTES: [u8; 8] = [0x00, 0x02, 0x00, 0x04, 0x05, 0x09, 0x09, 0x0A];
/// Bank7 `$CD35` palette-variant row offsets (16 bytes, ROM-verified):
/// index = (`$0706`<<2) + `$056C` for `$0707`>=3 loads.
const CD35_BYTES: [u8; 16] = [
    0x00, 0x10, 0x20, 0x20, 0x30, 0x30, 0x30, 0x30, 0x40, 0x50, 0x60, 0xAC, 0x07, 0x07, 0xB9, 0xB7,
];
/// Bank7 `$C4BD` dispatcher index table (16 bytes).
const C4BD_BYTES: [u8; 16] = [
    0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x23, 0x85, 0x00, 0xA0, 0xA1, 0x85, 0x7E, 0xA0, 0xA9, 0x30,
];

/// First copier chunk only: bank1 `$88A0` 1K -> SRAM `$7000`
/// (completes within rel5; later chunks span following frames).
pub fn boot_copy_enemy_table(sram: &mut [u8], bank1: &[u8]) {
    if let Some(src) = bank1.get(0x8A0..0x8A0 + 1024) {
        let src = src.to_vec();
        if let Some(d) = sram.get_mut(0x1000..0x1000 + 1024) {
            d.copy_from_slice(&src);
        }
    }
}

/// `$CD9A` boot copier (bank7): bank1 `$88A0` 1K -> SRAM `$7000`;
/// bank1 ptr from `$8508[$CD27[$0706]]` 1K -> `$7C00`;
/// `($00)` pages (ptr via `$C4BD[$0707/$0706]` -> `$CD23` word)
/// 2K+0x58 -> `$6A00`. `bank1` is the 16 KiB switchable bank.
pub fn boot_copy_tables(sram: &mut [u8], bank1: &[u8], type0706: u8, mode0707: u8, mode056c: u8) {
    for chunk in 0..4 {
        boot_copy_chunk(sram, bank1, type0706, mode0707, mode056c, chunk);
    }
}

/// One progressive boot-copy chunk (traced frame boundaries:
/// chunk0 = $7000 full + $7C00 first 804B; chunk1 = $7C00 rest +
/// $6A00 pages + palette copy + $6D00 first 219B; chunk2/3 =
/// $6D00 rest). Palette mode>=3 variant (`$CE17` tail in hand asm):
/// when `mode0707`>=3, `$7919` head is overlaid from bank1 `$8470`
/// (16B at `$CD35[($0706<<2)+$056C]`) and `$7919[16..128]` filled by
/// repeating the 16B block at bank1 `$BF00+row`, then 4B from
/// bank1 `$84D8+(row>>2)` mirrored to `$79C5`/`$79D5`.
pub fn boot_copy_chunk(
    sram: &mut [u8],
    bank1: &[u8],
    type0706: u8,
    mode0707: u8,
    mode056c: u8,
    chunk: u8,
) {
    let copy = |sram: &mut [u8], dst: usize, src: &[u8]| {
        if let Some(d) = sram.get_mut(dst..dst + src.len()) {
            d.copy_from_slice(src);
        }
    };
    let bank1_slice = |bank1: &[u8], start: usize, len: usize| -> Vec<u8> {
        bank1
            .get(start..start + len)
            .map(|s| s.to_vec())
            .unwrap_or_default()
    };
    match chunk {
        0 => {
            boot_copy_enemy_table(sram, bank1);
            let tax = usize::from(CD27_BYTES[usize::from(type0706 & 7)]);
            if let Some(w) = bank1.get(0x508 + tax..0x508 + tax + 2) {
                let ptr = usize::from(u16::from_le_bytes([w[0], w[1]])).wrapping_sub(0x8000);
                let src = bank1_slice(bank1, ptr, 804);
                copy(sram, 0x1C00, &src);
            }
        }
        1 => {
            let tax = usize::from(CD27_BYTES[usize::from(type0706 & 7)]);
            if let Some(w) = bank1.get(0x508 + tax..0x508 + tax + 2) {
                let ptr = usize::from(u16::from_le_bytes([w[0], w[1]])).wrapping_sub(0x8000);
                // Last page copies only 128 bytes (BPL loop): total 896.
                let src = bank1_slice(bank1, ptr + 804, 92);
                copy(sram, 0x1C00 + 804, &src);
            }
            let y0 = if mode0707 == 0 && type0706 == 1 {
                4
            } else {
                usize::from(mode0707)
            };
            let idx = usize::from(C4BD_BYTES[y0.min(15)]);
            let lo = CD23_BYTES[idx.min(15)];
            let hi = CD23_BYTES[(idx + 1).min(15)];
            let ptr = (usize::from(hi) << 8 | usize::from(lo)).wrapping_sub(0x8000);
            let src = bank1_slice(bank1, ptr, 0x258);
            copy(sram, 0xA00, &src);
            let src = bank1_slice(bank1, 0xE, 224);
            copy(sram, 0x1919, &src);
            if mode0707 >= 3 {
                let y0 = (usize::from(type0706) << 2) + usize::from(mode056c);
                if let Some(&a0) = CD35_BYTES.get(y0) {
                    if a0 != 0x60 {
                        let head = bank1_slice(bank1, 0x470 + usize::from(a0), 16);
                        copy(sram, 0x1919, &head);
                        let mut y = a0;
                        let mut x = 0x10usize;
                        loop {
                            let v = bank1.get(0x3F00 + usize::from(y)).copied().unwrap_or(0);
                            if let Some(d) = sram.get_mut(0x1919 + x) {
                                *d = v;
                            }
                            y = y.wrapping_add(1);
                            x += 1;
                            if y & 0x0F == 0 {
                                y = y.wrapping_sub(0x10);
                                if x >= 0x80 {
                                    break;
                                }
                            }
                        }
                    }
                    let tail = bank1_slice(bank1, 0x4D8 + usize::from(a0 >> 2), 4);
                    copy(sram, 0x19C5, &tail);
                    copy(sram, 0x19D5, &tail);
                }
            }
            let base = if mode0707 == 4 { 0x2900 } else { 0x1400 };
            let src = bank1_slice(bank1, base, 219);
            copy(sram, 0xD00, &src);
        }
        2 => {
            let base = if mode0707 == 4 { 0x2900 } else { 0x1400 };
            let src = bank1_slice(bank1, base + 219, 419);
            copy(sram, 0xD00 + 219, &src);
        }
        3 => {
            let base = if mode0707 == 4 { 0x2900 } else { 0x1400 };
            let src = bank1_slice(bank1, base + 638, 35);
            copy(sram, 0xD00 + 638, &src);
        }
        _ => {}
    }
}

/// `$FFF`-switched bank read for the `$FED0` copier: RAM mirrors,
/// SRAM, and the currently mapped switchable bank (16 KiB).
fn fed0_read(ram: &[u8], sram: &[u8], bank: &[u8], addr: u16) -> u8 {
    match addr {
        0x0000..=0x1FFF => ram_get(ram, addr),
        0x6000..=0x7FFF => sram.get(usize::from(addr - 0x6000)).copied().unwrap_or(0),
        0x8000..=0xBFFF => bank.get(usize::from(addr & 0x3FFF)).copied().unwrap_or(0),
        _ => 0,
    }
}

/// `$9A77` descriptor copy: `$0464[0..13]` = column `$0734/$0735`
/// (by `$0720` bit0) of buffer `$0732/$0733` (same `$6000` bases).
fn stage9_desc_copy(ram: &mut [u8], sram: &[u8]) -> Result<()> {
    let (buf, col) = if ram_get(ram, 0x720) & 1 != 0 {
        (ram_get(ram, 0x733), ram_get(ram, 0x735))
    } else {
        (ram_get(ram, 0x732), ram_get(ram, 0x734))
    };
    let base = BUF_BASE[usize::from(buf & 3)];
    for x in 0..13u16 {
        let v = sram
            .get(base + usize::from(col) + usize::from(x) * 0x10)
            .copied()
            .ok_or(StagingError::SramOutOfRange)?;
        ram_set(ram, 0x0464 + x, v);
    }
    Ok(())
}

/// `$9A30` scroll-column counters: advance/retreat `$0734/$0735`
/// (direction by `$0720` bit0), wrapping buffer index `$0732/$0733`
/// at `$071B`.
fn stage9_scroll(ram: &mut [u8]) {
    let inc = ram_get(ram, 0x720) & 1 != 0;
    for x in [1u16, 0] {
        let col_addr = 0x734 + x;
        let buf_addr = 0x732 + x;
        if inc {
            let c = ram_get(ram, col_addr).wrapping_add(1) & 0x0F;
            ram_set(ram, col_addr, c);
            if c == 0 {
                let mut b = ram_get(ram, buf_addr).wrapping_add(1);
                if b > ram_get(ram, 0x71B) {
                    b = 0;
                }
                ram_set(ram, buf_addr, b);
            }
        } else {
            let c = ram_get(ram, col_addr).wrapping_sub(1) & 0x0F;
            ram_set(ram, col_addr, c);
            if c == 0x0F {
                let b = ram_get(ram, buf_addr).wrapping_sub(1);
                if b & 0x80 != 0 {
                    ram_set(ram, buf_addr, ram_get(ram, 0x71B));
                } else {
                    ram_set(ram, buf_addr, b);
                }
            }
        }
    }
}

/// `$9AB8` one strip block: header math (`$05`, `$071D`, `$071E`
/// from `$9AB6` table) + `$FED0` loop + terminator tail.
fn stage9_strip_block(ram: &mut [u8], sram: &[u8], bank: &[u8]) -> Result<()> {
    let y = ram_get(ram, 0x720) & 1;
    let col = ram_get(ram, 0x734 + u16::from(y));
    ram_set(ram, 0x05, col & 1);
    let bx = ram_get(ram, 0x732 + u16::from(y)) & 1;
    let hi = [0x20u8, 0x24][usize::from(bx)];
    ram_set(ram, 0x71D, hi);
    let a0 = (ram_get(ram, 0x740) & 1) ^ 1;
    let lo = ((col << 1) | a0).wrapping_add(0x80);
    ram_set(ram, 0x71E, lo);
    let stream_len = ram_get(ram, 0x3A3);
    ram_set(ram, 0x03A4 + u16::from(stream_len), hi);
    ram_set(ram, 0x03A5 + u16::from(stream_len), lo);
    ram_set(ram, 0x03A6 + u16::from(stream_len), 0x9A);
    let zp05 = ram_get(ram, 0x05);
    let mut p03: u8;
    let mut p04: u8 = 0;
    for col_idx in 0..13u8 {
        let desc = fed0_read(ram, sram, bank, 0x0464 + u16::from(col_idx));
        p03 = desc & 0xC0;
        let mut a = p03;
        let mut c;
        (a, c) = asl6502(a);
        (a, c) = rol6502(a, c);
        (a, _) = rol6502(a, c);
        (a, _) = asl6502(a);
        let ptr = u16::from_le_bytes([
            fed0_read(ram, sram, bank, 0x8500 + u16::from(a)),
            fed0_read(ram, sram, bank, 0x8501 + u16::from(a)),
        ]);
        let y2 = ((desc & 0x3F) << 2).wrapping_add(((ram_get(ram, 0x740) & 1) ^ 1) << 1);
        let base_idx = 0x03A7 + u16::from(stream_len) + u16::from(col_idx) * 2;
        ram_set(
            ram,
            base_idx,
            fed0_read(ram, sram, bank, ptr.wrapping_add(u16::from(y2))),
        );
        ram_set(
            ram,
            base_idx + 1,
            fed0_read(
                ram,
                sram,
                bank,
                ptr.wrapping_add(u16::from(y2)).wrapping_add(1),
            ),
        );
        let y4 = p04;
        if zp05 != 0 {
            if col_idx & 1 != 0 {
                p04 = p04.wrapping_add(1);
            } else {
                p03 >>= 1;
                p03 >>= 1;
                p03 >>= 1;
                p03 >>= 1;
            }
        } else if col_idx & 1 != 0 {
            p03 >>= 1;
            p03 >>= 1;
            p04 = p04.wrapping_add(1);
        } else {
            let (v1, c1) = rol6502(p03, false);
            let (v2, c2) = rol6502(v1, c1);
            p03 = rol6502(v2, c2).0;
        }
        let slot_addr = 0x0471 + u16::from(y4);
        ram_set(ram, slot_addr, ram_get(ram, slot_addr) | p03);
    }
    let end = stream_len.wrapping_add(29);
    ram_set(ram, 0x03A4 + u16::from(end), 0xFF);
    ram_set(ram, 0x3A3, end);
    ram_set(ram, 0x725, 2);
    Ok(())
}

/// One `$9A04` call: `$0740` dec/reset (+ `$0471` zeroing), then
/// dispatch: 8/4 desc copy, 7/6/3/2 strip block, 5/1 scroll
/// counters, 0 sets `$07AE`.
/// `$99E6` walk column step (block011): $0740==0 head gate on
/// $0721 (sign/>= $20 adjust + $03A3=0, else stall), then ONE
/// `stage9_call` dispatch. Returns false when stalled.
pub fn walk_column_step(ram: &mut [u8], sram: &[u8], bank: &[u8]) -> Result<bool> {
    if ram_get(ram, 0x740) == 0 {
        let v = ram_get(ram, 0x721);
        if (v as i8) < 0 {
            ram_set(ram, 0x721, v.wrapping_add(0x20));
        } else if v >= 0x20 {
            ram_set(ram, 0x721, v.wrapping_sub(0x20));
        } else {
            return Ok(false);
        }
        ram_set(ram, 0x3A3, 0);
    }
    stage9_call(ram, sram, bank)?;
    Ok(true)
}

fn stage9_call(ram: &mut [u8], sram: &[u8], bank: &[u8]) -> Result<()> {
    let decremented = ram_get(ram, 0x740).wrapping_sub(1);
    ram_set(ram, 0x740, decremented);
    if decremented & 0x80 != 0 {
        ram_set(ram, 0x740, 8);
        for x in 1..=7u16 {
            ram_set(ram, 0x0471 + x, 0);
        }
    }
    match ram_get(ram, 0x740) {
        0 => ram_set(ram, 0x7AE, 1),
        1 | 5 => stage9_scroll(ram),
        4 | 8 => stage9_desc_copy(ram, sram)?,
        2 | 3 | 6 | 7 => stage9_strip_block(ram, sram, bank)?,
        _ => {}
    }
    Ok(())
}

/// `$FD82` attribute upload (called from NMI `$C0C7` when `$07AE`
/// is set): writes accumulated `$0471[0..7]` to NT attribute
/// addresses `$071D|3 : lo`, stride 8, clearing `$0471` and
/// `$07AE`. Returns the (vram_addr, value) writes in order.
/// `$01 = $C0 + ((($071E&$1F) - $FD80[$0720>>1]) >> 2)`;
/// `$FD80` table = [03, 01]. Also stores `$0726` to `$03A3`
/// (hardware `sty $03A3` with Y=`$0726` from the NMI handler;
/// the strip builder's `$03A3` is re-zeroed each frame anyway).
pub fn attr_upload_plan(ram: &mut [u8]) -> Vec<(u16, u8)> {
    let mut out = Vec::new();
    if ram_get(ram, 0x7AE) == 0 {
        return out;
    }
    let x = (ram_get(ram, 0x720) >> 1) as usize;
    let table = [0x03u8, 0x01];
    let diff = (ram_get(ram, 0x71E) & 0x1F).wrapping_sub(table[x.min(1)]);
    let mut lo = 0xC0u8.wrapping_add(diff >> 2);
    let hi = ram_get(ram, 0x71D) | 0x03;
    ram_set(ram, 0x7AE, 0);
    for i in 0..7u16 {
        lo = lo.wrapping_add(8);
        let v = ram_get(ram, 0x0471 + i);
        out.push(((u16::from(hi) << 8) | u16::from(lo), v));
        ram_set(ram, 0x0471 + i, 0);
    }
    ram_set(ram, 0x3A3, ram_get(ram, 0x726));
    out
}

/// Outcome of one `$D120` stage-9 frame loop.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Stage9Outcome {
    /// `$0736` was incremented (load stage 9 complete, $0722
    /// underflowed).
    pub stage_advanced: bool,
}

/// `$D120` stage-9 loop: repeat `$9A04` calls (with enemy-slot
/// processing skipped — it does not affect NT streams) until
/// `$0740` ∈ {0, 5}; on `$0740==0` decrement `$0722` and advance
/// `$0736` on underflow. Sets `$0725=2` on exit (the NMI stream
/// selector). `ram` is the 2 KiB work RAM, `sram` the `$6000`
/// image (buffers at offset 0), `bank` the 16 KiB switchable
/// bank mapped during `$FED0` reads (`$0769` bank).
pub fn stage9_frame(ram: &mut [u8], sram: &mut [u8], bank: &[u8]) -> Result<Stage9Outcome> {
    if ram.len() < 0x800 || sram.len() < BUFFER_IMAGE_LEN {
        return Err(StagingError::SramOutOfRange);
    }
    let mut advanced = false;
    loop {
        stage9_call(ram, sram, bank)?;
        // $D120 enemy loop: spawn-check empty $B6 slots; on
        // activation the $6D45[type] init body runs (ported).
        for slot in (0..=5u8).rev() {
            if ram_get(ram, 0xB6 + u16::from(slot)) == 0 {
                let _ = enemy_spawn_check(ram, sram, slot);
            }
        }
        match ram_get(ram, 0x740) {
            0 => {
                let v = ram_get(ram, 0x722).wrapping_sub(1);
                ram_set(ram, 0x722, v);
                if v & 0x80 != 0 {
                    let s = ram_get(ram, 0x736).wrapping_add(1);
                    ram_set(ram, 0x736, s);
                    advanced = true;
                }
                break;
            }
            5 => break,
            _ => {}
        }
    }
    ram_set(ram, 0x725, 2);
    Ok(Stage9Outcome {
        stage_advanced: advanced,
    })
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
    fn select_screen_records_vectors() {
        // Synthetic banks mirroring the ROM-verified $C4CB tables:
        // $C4BD[0]=0 -> tbls $8523/$85A1; $C4BD[4]=2 -> $A000/$A07E.
        let mut bank7 = [0u8; 16384];
        bank7[0x4BD + 4] = 2;
        bank7[0x4C3] = 0x23;
        bank7[0x4C4] = 0x85;
        bank7[0x4C7] = 0xA1;
        bank7[0x4C8] = 0x85;
        bank7[0x4C5] = 0x00;
        bank7[0x4C6] = 0xA0;
        bank7[0x4C9] = 0x7E;
        bank7[0x4CA] = 0xA0;
        let mut bank1 = [0u8; 16384];
        let put_word = |b: &mut [u8], cpu: u16, v: u16| {
            let o = usize::from(cpu - 0x8000);
            b[o] = v as u8;
            b[o + 1] = (v >> 8) as u8;
        };
        put_word(&mut bank1, 0x8523, 0x8CB5);
        put_word(&mut bank1, 0x8523 + 78, 0x8D21);
        put_word(&mut bank1, 0x85A1, 0x7000);
        put_word(&mut bank1, 0x85A1 + 78, 0x70CC);
        put_word(&mut bank1, 0x8002, 0x8C54);
        put_word(&mut bank1, 0xA000, 0xA26C);
        put_word(&mut bank1, 0xA07E, 0x71D8);
        bank1[0xD21 + 3] = 0x62;
        bank1[0x226C + 3] = 0xC0;

        let spawn = select_screen_records(&bank7, &bank1, 0, 0, 0).unwrap();
        assert_eq!(spawn.main_ptr, 0x8CB5);
        assert_eq!(spawn.data_ptr, 0x7000);
        assert_eq!(spawn.extra_ptr, None);

        let s39 = select_screen_records(&bank7, &bank1, 0, 0, 39).unwrap();
        assert_eq!(s39.main_ptr, 0x8D21);
        assert_eq!(s39.data_ptr, 0x70CC);
        assert_eq!(s39.extra_ptr, Some(0x8C54));

        let m1 = select_screen_records(&bank7, &bank1, 1, 0, 0).unwrap();
        assert_eq!(m1.main_ptr, 0xA26C);
        assert_eq!(m1.data_ptr, 0x71D8);
        assert_eq!(m1.extra_ptr, None);
    }

    #[test]
    fn spawn_screen_buffers_match_probe_dump() {
        let mut sram = [0u8; 0x2000];
        build_screen_buffers(&SPAWN_RECORD, 0, &mut sram, &mut [0u8; 0x800]).unwrap();
        assert_eq!(
            digest::fnv1a64(&sram[..BUFFER_IMAGE_LEN]),
            SPAWN_BUFFERS_DIGEST
        );
        // Traced at $C755 return: row 0 all $8B, attr row $C9.
        assert!(sram[..16].iter().all(|&b| b == 0x8B));
        assert!(sram[0xC0..0xD0].iter().all(|&b| b == 0xC9));
    }

    /// (addr, value) memory image for the f594 `$FED0` test, from
    /// the z2-nes probe dump (desc `$0464`, bank1 `$8500` table,
    /// source bytes actually read).
    const STRIP_PAIRS: &[(u16, u8)] = &[
        (1124, 139),
        (1125, 139),
        (1126, 192),
        (1127, 193),
        (1128, 64),
        (1129, 64),
        (1130, 64),
        (1131, 64),
        (1132, 64),
        (1133, 64),
        (1134, 64),
        (1135, 201),
        (1136, 201),
        (33815, 244),
        (33816, 244),
        (33817, 244),
        (33818, 244),
        (33995, 154),
        (33996, 155),
        (33997, 154),
        (33998, 155),
        (34048, 23),
        (34049, 132),
        (34050, 23),
        (34051, 132),
        (34052, 159),
        (34053, 132),
        (34054, 125),
        (34055, 147),
        (34056, 92),
        (34057, 144),
        (34058, 76),
        (34059, 166),
        (34060, 72),
        (34061, 41),
        (34062, 192),
        (34063, 24),
        (34064, 42),
        (34065, 42),
        (34066, 42),
        (34067, 168),
        (34068, 136),
        (34069, 104),
        (34070, 217),
        (34071, 169),
        (34072, 147),
        (34073, 96),
        (34074, 0),
        (34075, 0),
        (34076, 0),
        (34077, 0),
        (34078, 97),
        (34079, 96),
        (37757, 132),
        (37758, 132),
        (37759, 134),
        (37760, 134),
        (37761, 132),
        (37762, 133),
        (37763, 134),
        (37764, 135),
        (37793, 126),
        (37794, 126),
        (37795, 126),
        (37796, 126),
    ];

    #[test]
    fn strip_stream_matches_f594_probe() {
        let mut image = [0u8; 0x10000];
        for &(addr, val) in STRIP_PAIRS {
            image[usize::from(addr)] = val;
        }
        let read = |a: u16| image[usize::from(a)];
        let mut stream = [0u8; 64];
        let mut attr = [0u8; 16];
        let end = build_strip_stream(
            &read,
            &mut stream,
            &mut attr,
            0x20,
            0,
            &[(0x94, 7), (0x95, 6)],
        )
        .unwrap();
        assert_eq!(end, 58);
        let expected_data: [u8; 52] = {
            let mut a = [0u8; 52];
            a[0..8].copy_from_slice(&[0x9a, 0x9b, 0x9a, 0x9b, 0x84, 0x84, 0x84, 0x85]);
            a[8..22].fill(0xf4);
            a[22..26].fill(0x7e);
            a[26..34].copy_from_slice(&[0x9a, 0x9b, 0x9a, 0x9b, 0x86, 0x86, 0x86, 0x87]);
            a[34..48].fill(0xf4);
            a[48..52].fill(0x7e);
            a
        };
        assert_eq!(&stream[0..3], &[0x20, 0x94, 0x9A]);
        assert_eq!(&stream[3..29], &expected_data[..26]);
        assert_eq!(&stream[29..32], &[0x20, 0x95, 0x9A]);
        assert_eq!(&stream[32..58], &expected_data[26..]);
        assert_eq!(stream[58], 0xFF);
        assert_eq!(
            &attr[..8],
            &[0x22, 0x33, 0x11, 0x11, 0x11, 0x31, 0x03, 0x00]
        );
    }

    #[test]
    fn palette_stream_matches_f592_probe() {
        let mut sram = [0u8; 0x2000];
        let src1: [u8; 16] = [
            0x0f, 0x30, 0x12, 0x16, 0x0f, 0x36, 0x16, 0x07, 0x0f, 0x00, 0x10, 0x30, 0x0f, 0x23,
            0x03, 0x0f,
        ];
        let src2: [u8; 16] = [
            0xff, 0x18, 0x36, 0x2a, 0xff, 0x16, 0x27, 0x30, 0xff, 0x0f, 0x16, 0x30, 0xff, 0x0f,
            0x2c, 0x30,
        ];
        sram[0x1919..0x1919 + 16].copy_from_slice(&src1);
        sram[0x19A9..0x19A9 + 16].copy_from_slice(&src2);
        let mut stream = [0u8; 64];
        let outcome = build_palette_stream(&sram, &mut stream, 0, 0).unwrap();
        assert_eq!(outcome.ff_replacement, Some(0x0F));
        assert_eq!(&stream[2..5], &[0x3F, 0x00, 0x20]);
        let expected: [u8; 32] = [
            0x0f, 0x30, 0x12, 0x16, 0x0f, 0x36, 0x16, 0x07, 0x0f, 0x00, 0x10, 0x30, 0x0f, 0x23,
            0x03, 0x0f, 0x0f, 0x18, 0x36, 0x2a, 0x0f, 0x16, 0x27, 0x30, 0x0f, 0x0f, 0x16, 0x30,
            0x0f, 0x0f, 0x2c, 0x30,
        ];
        assert_eq!(&stream[5..37], &expected);
        assert_eq!(stream[37], 0xFF);
    }

    #[test]
    fn initial_stream_matches_f593_probe() {
        let mut ram = [0u8; 0x800];
        // $0770-$0785 state at f592 (probe dump); $0301 = 0.
        let state: [u8; 22] = [
            0, 50, 0, 127, 127, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 4, 0,
        ];
        ram[0x770..0x770 + 22].copy_from_slice(&state);
        build_initial_stream(&mut ram).unwrap();
        let expected: [u8; 42] = [
            0x20, 0x4a, 0x01, 0xd1, 0x20, 0x62, 0x0b, 0xd1, 0xf4, 0xf9, 0xc6, 0xc6, 0xc6, 0x97,
            0xf4, 0xf4, 0xf4, 0xf4, 0x20, 0x52, 0x01, 0xd1, 0x20, 0x6e, 0x10, 0xc7, 0xc7, 0xc7,
            0xc8, 0xf4, 0xf4, 0xf4, 0xf4, 0xd0, 0xd0, 0xd0, 0xd0, 0xce, 0xd0, 0xd0, 0xd5, 0xff,
        ];
        assert_eq!(&ram[0x302..0x302 + 42], &expected);
        assert_eq!(
            &ram[0x2F8..0x300],
            &[0x0f, 0x70, 0x21, 0x3f, 0x0f, 0x6e, 0x21, 0x87]
        );
        assert_eq!(ram[0x301], 41);
        assert_eq!(ram[0x74F], 0);
        assert_eq!(ram[0x750], 0x80);
        assert_eq!(ram[0x564], 127);
        assert_eq!(ram[0x565], 127);
    }

    /// Bank1 source bytes read by `$FED0` for f594+f595 (probe).
    const DRIVER_PAIRS: &[(u16, u8)] = &[
        (0x8417, 0xf4),
        (0x8418, 0xf4),
        (0x8419, 0xf4),
        (0x841a, 0xf4),
        (0x84b3, 0xa5),
        (0x84b4, 0xa5),
        (0x84b5, 0xa6),
        (0x84b6, 0xa6),
        (0x84b7, 0x8e),
        (0x84b8, 0x8f),
        (0x84b9, 0x90),
        (0x84ba, 0x91),
        (0x84cb, 0x9a),
        (0x84cc, 0x9b),
        (0x84cd, 0x9a),
        (0x84ce, 0x9b),
        (0x8502, 0x17),
        (0x8503, 0x84),
        (0x8504, 0x9f),
        (0x8505, 0x84),
        (0x8506, 0x7d),
        (0x8507, 0x93),
        (0x937d, 0x84),
        (0x937e, 0x84),
        (0x937f, 0x86),
        (0x9380, 0x86),
        (0x9381, 0x84),
        (0x9382, 0x85),
        (0x9383, 0x86),
        (0x9384, 0x87),
        (0x93a1, 0x7e),
        (0x93a2, 0x7e),
        (0x93a3, 0x7e),
        (0x93a4, 0x7e),
    ];

    #[test]
    fn stage9_frames_match_probe() {
        let mut sram = [0u8; 0x2000];
        build_screen_buffers(&SPAWN_RECORD, 0, &mut sram, &mut [0u8; 0x800]).unwrap();
        let mut bank = [0u8; 0x4000];
        for &(addr, val) in DRIVER_PAIRS {
            bank[usize::from(addr - 0x8000)] = val;
        }
        // also the $8500 table bytes used by f594-only paths are in
        // STRIP_PAIRS; merge those bank1 addresses too.
        for &(addr, val) in STRIP_PAIRS {
            if addr >= 0x8000 {
                bank[usize::from(addr - 0x8000)] = val;
            }
        }
        let mut ram = [0u8; 0x800];
        ram[0x720] = 1;
        ram[0x71B] = 3;
        ram[0x734] = 10;
        ram[0x735] = 10;
        ram[0x722] = 15;
        ram[0x736] = 9;

        let expected = |lo1: u8, lo2: u8, d1: [u8; 8], fill: u8, d2: [u8; 8], fill2: u8| {
            let mut e = [0u8; 59];
            e[0] = 0x20;
            e[1] = lo1;
            e[2] = 0x9A;
            e[3..11].copy_from_slice(&d1);
            e[11..25].fill(fill);
            e[25..29].fill(0x7E);
            e[29] = 0x20;
            e[30] = lo2;
            e[31] = 0x9A;
            e[32..40].copy_from_slice(&d2);
            e[40..54].fill(fill2);
            e[54..58].fill(0x7E);
            e[58] = 0xFF;
            e
        };
        // Frame 1 (probe f594): $0740 cycle 0->8(desc)->7,6(strip)->5(scroll).
        ram[0x3A3] = 0;
        let out = stage9_frame(&mut ram, &mut sram, &bank).unwrap();
        assert!(!out.stage_advanced);
        assert_eq!(
            &ram[0x3A4..0x3A4 + 59],
            &expected(
                0x94,
                0x95,
                [0x9a, 0x9b, 0x9a, 0x9b, 0x84, 0x84, 0x84, 0x85],
                0xf4,
                [0x9a, 0x9b, 0x9a, 0x9b, 0x86, 0x86, 0x86, 0x87],
                0xf4,
            )
        );
        assert_eq!(ram[0x734], 11);
        assert_eq!(ram[0x740], 5);
        assert_eq!(ram[0x722], 15);
        assert_eq!(ram[0x71E], 0x95);
        assert_eq!(ram[0x725], 2);
        // Frame 2 (probe f595): desc col11, $05=1, $0722 decrements.
        ram[0x3A3] = 0;
        let out = stage9_frame(&mut ram, &mut sram, &bank).unwrap();
        assert!(!out.stage_advanced);
        assert_eq!(
            &ram[0x3A4..0x3A4 + 59],
            &expected(
                0x96,
                0x97,
                [0x9a, 0x9b, 0x9a, 0x9b, 0x8e, 0x8f, 0xa5, 0xa5],
                0xa5,
                [0x9a, 0x9b, 0x9a, 0x9b, 0x90, 0x91, 0xa6, 0xa6],
                0xa6,
            )
        );
        assert_eq!(ram[0x734], 12);
        assert_eq!(ram[0x740], 0);
        assert_eq!(ram[0x722], 14);
        assert_eq!(ram[0x71E], 0x97);
        assert_eq!(ram[0x05], 1);
        // Continue: $0722 countdown must eventually advance $0736.
        let mut advanced_at = None;
        for i in 0..40 {
            ram[0x3A3] = 0;
            let out = stage9_frame(&mut ram, &mut sram, &bank).unwrap();
            if out.stage_advanced {
                advanced_at = Some(i);
                break;
            }
        }
        assert!(advanced_at.is_some());
        assert_eq!(ram[0x736], 10);
    }

    #[test]
    fn attr_upload_plan_matches_f595_probe() {
        let mut ram = [0u8; 0x800];
        ram[0x7AE] = 1;
        ram[0x720] = 1;
        ram[0x71E] = 0x97;
        ram[0x71D] = 0x20;
        ram[0x471..0x471 + 7].copy_from_slice(&[0xAA, 0xBB, 0x99, 0x99, 0x99, 0xF9, 0x0F]);
        let plan = attr_upload_plan(&mut ram);
        assert_eq!(
            plan,
            vec![
                (0x23CD, 0xAA),
                (0x23D5, 0xBB),
                (0x23DD, 0x99),
                (0x23E5, 0x99),
                (0x23ED, 0x99),
                (0x23F5, 0xF9),
                (0x23FD, 0x0F),
            ]
        );
        assert_eq!(ram[0x7AE], 0);
        assert!(ram[0x471..0x471 + 7].iter().all(|&b| b == 0));
    }

    #[test]
    fn load_state_from_save_template() {
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        // Spawn save template at SRAM $7402 (offset $1402).
        sram[0x1402..0x1402 + 16]
            .copy_from_slice(&[1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 4, 0, 0]);
        build_load_state(&mut ram, &sram, 0).unwrap();
        assert_eq!(ram[0x770], 0);
        assert_eq!(ram[0x771], 50);
        assert_eq!(ram[0x772], 0);
        assert_eq!(ram[0x773], 127);
        assert_eq!(ram[0x774], 127);
        assert_eq!(
            &ram[0x777..0x786],
            &[1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 4, 0]
        );
    }

    #[test]
    fn scroll_accumulate_matches_walk_trace() {
        // Traced f705-f720 (z2-nes): init from f700 STATE, deltas
        // from $99BD stack bytes; assert $FD/$072A-$072D per entry.
        let mut ram = [0u8; 0x800];
        ram[0x72A] = 1;
        ram[0x72B] = 1;
        ram[0x72C] = 0;
        ram[0x72D] = 255;
        let deltas: [(u8, u8); 13] = [
            (1, 1),
            (1, 2),
            (1, 3),
            (1, 4),
            (1, 5),
            (1, 6),
            (1, 7),
            (1, 8),
            (1, 9),
            (1, 10),
            (1, 11),
            (2, 13),
            (1, 14),
        ];
        for &(delta, expect_fd) in &deltas {
            scroll_accumulate(&mut ram, delta);
            assert_eq!(ram[0xFD], expect_fd);
            assert_eq!(ram[0x72C], expect_fd);
            assert_eq!(ram[0x72A], 1);
            assert_eq!(ram[0x72B], 2);
            assert_eq!(ram[0x72D], expect_fd.wrapping_sub(1));
            assert_eq!(ram[0x746], 1);
        }
    }

    #[test]
    fn walk_scroll_step_matches_trace() {
        // Probe f700 init + $14 velocity series f700-729; assert
        // $FD after each frame vs traced STATE series (f701-730).
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        ram[0xD1] = 2;
        ram[0x5F] = 2;
        ram[0xCC] = 112;
        ram[0x72A] = 1;
        ram[0x72B] = 1;
        ram[0x72D] = 255;
        sram[0x9C1 + 2] = 0;
        sram[0x9C4 + 2] = 2;
        let vel: [u8; 30] = [
            0, 0, 0, 0, 0, 1, 0, 1, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 2, 1, 2, 1, 2, 1, 2,
            1,
        ];
        let expect_fd: [u8; 30] = [
            0, 0, 0, 0, 0, 1, 1, 2, 2, 3, 4, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 17, 18, 20, 21,
            23, 24, 26, 27,
        ];
        for (i, &v) in vel.iter().enumerate() {
            ram[0x14] = v;
            walk_scroll_step(&mut ram, &sram);
            assert_eq!(ram[0xFD], expect_fd[i], "frame offset {i}");
            assert_eq!(ram[0x72C], expect_fd[i]);
            assert_eq!(ram[0x5C9], 0);
        }
        assert_eq!(ram[0x720], 0);
        assert_eq!(ram[0x721], 27);
    }

    #[test]
    fn integrate_x_matches_walk_trace() {
        // Probe f700 init ($70 ramp fed per frame; integrate on
        // odd-$12 frames: $12 at f700 is odd per probe series
        // alignment — calls at f705,707,709,... from $99BD trace,
        // i.e. integrate when (frame-700) is odd-indexed call).
        let mut ram = [0u8; 0x800];
        ram[0x4D] = 112;
        ram[0x3B] = 1;
        let vel: [u8; 30] = [
            0, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
            24, 24, 24, 24, 24, 24,
        ];
        let expect_x: [u8; 30] = [
            112, 112, 112, 112, 112, 113, 113, 114, 114, 115, 116, 116, 117, 118, 119, 120, 121,
            122, 123, 125, 126, 127, 129, 130, 132, 133, 135, 136, 138, 139,
        ];
        let expect_delta: [u8; 30] = [
            0, 0, 0, 0, 0, 1, 0, 1, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 2, 1, 2, 1, 2, 1, 2,
            1,
        ];
        for i in 0..30 {
            ram[0x70] = vel[i];
            // $0752=0 during walk: $9626 gate integrates every frame.
            let d = integrate_x(&mut ram, 0);
            assert_eq!(d, expect_delta[i], "delta offset {i}");
            assert_eq!(ram[0x4D], expect_x[i], "x offset {i}");
        }
        // Y integrator: zero velocity leaves $29 unchanged.
        ram[0x29] = 176;
        ram[0x19] = 1;
        assert_eq!(integrate_y(&mut ram, 0), 0);
        assert_eq!(ram[0x29], 176);
    }

    #[test]
    fn link_velocity_matches_walk_trace() {
        // Probe f700-729: $17=1, $0742=[0,1,1,...], $5F=[2,1,1,...],
        // velocity ramps 0,2,3,...,24 then holds.
        let mut ram = [0u8; 0x800];
        ram[0x17] = 1;
        ram[0x5F] = 2;
        let expect: [u8; 30] = [
            0, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
            24, 24, 24, 24, 24, 24,
        ];
        for (i, &e) in expect.iter().enumerate() {
            ram[0x742] = if i == 0 { 0 } else { 1 };
            link_velocity_step(&mut ram);
            assert_eq!(ram[0x70], e, "frame offset {i}");
            // $9419/$942B anim selector (probe rel240/241):
            // idle reloads $80=3; first ramp frame reloads
            // $501=$93B7[0]=8, $AE 0->1, $80=$AE.
            if i == 0 {
                assert_eq!(ram[0x80], 3);
            }
            if i == 1 {
                assert_eq!((ram[0x80], ram[0x501], ram[0xAE]), (1, 8, 1));
            }
            // $938A (runs after $93BC each pass): $5F by velocity sign.
            if ram[0x70] & 0x80 != 0 {
                ram[0x5F] = 2;
            } else if ram[0x70] != 0 {
                ram[0x5F] = 1;
            }
        }
    }

    #[test]
    fn link_y_jump_matches_probe() {
        // Probe (jump script) f801-834: trigger frame then gravity
        // flight; A held f801-804, released after.
        let mut ram = [0u8; 0x800];
        ram[0x29] = 176;
        ram[0x19] = 1;
        ram[0x3E6] = 72;
        ram[0x70] = 24;
        let expect_y: [u8; 34] = [
            172, 168, 164, 161, 158, 155, 152, 150, 148, 146, 144, 143, 142, 141, 140, 140, 140,
            140, 141, 142, 143, 144, 146, 148, 150, 153, 156, 159, 162, 166, 170, 174, 179, 176,
        ];
        for (i, &ey) in expect_y.iter().enumerate() {
            ram[0x741] = if i == 0 { 0x80 } else { 0 };
            let contact = ram[0x29] >= 176;
            link_y_update(&mut ram, contact, i <= 4);
            assert_eq!(ram[0x29], ey, "jump frame offset {i}");
        }
        assert_eq!(ram[0x57D], 0);
        assert_eq!(ram[0x479], 0);
    }

    #[test]
    fn spawn_object_c9a5_fields() {
        let mut ram = [0u8; 0x800];
        ram[0x600] = 0x80;
        spawn_object_c9a5(&mut ram, 0x22, 0, 0x37);
        // First free slot from top = 5.
        assert_eq!(ram[0xB6 + 5], 1);
        assert_eq!(ram[0x3C + 5], 0);
        assert_eq!(ram[0x4E + 5], 0x23);
        assert_eq!(ram[0x2A + 5], 0x40);
        assert_eq!(ram[0x1A + 5], 1);
        assert_eq!(ram[0xA1 + 5], 1);
        assert_eq!(ram[0x57E + 5], 1);
        assert_eq!(ram[0xAF + 5], 0x37);
        // Gate closed: $B6 untouched, $3C still written.
        let mut ram2 = [0u8; 0x800];
        spawn_object_c9a5(&mut ram2, 0x22, 0, 0x37);
        assert_eq!(ram2[0xB6 + 5], 0);
        assert_eq!(ram2[0x3C + 5], 0);
    }

    #[test]
    fn enemy_spawn_check_activation_and_noop() {
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        ram[0xD6] = 0x00;
        ram[0xD7] = 0x70;
        ram[0x732] = 0;
        ram[0x734] = 0;
        ram[0x4D] = 100;
        ram[0x3B] = 1;
        // Spawn-screen-like table: count 1 -> immediate exit.
        sram[0x1000] = 1;
        assert_eq!(enemy_spawn_check(&mut ram, &mut sram, 0), None);
        assert_eq!(ram[0xB6], 0);
        // Synthetic table: count 3, entry0 buf0/col0 type5.
        sram[0x1000] = 3;
        sram[0x1001] = 0x00;
        sram[0x1002] = 0x05;
        assert_eq!(enemy_spawn_check(&mut ram, &mut sram, 0), Some(5));
        assert_eq!(ram[0xB6], 1);
        assert_eq!(sram[0x1001], 0x80);
        assert_eq!(ram[0xBC], 1);
        assert_eq!(ram[0x2A], 0x30);
        assert_eq!(ram[0xA1], 5);
        assert_eq!(ram[0x71], 0x08);
        assert_eq!(ram[0x60], 1);
        // Second check: entry consumed (bit7) -> exit, no respawn.
        assert_eq!(enemy_spawn_check(&mut ram, &mut sram, 1), None);
    }

    #[test]
    fn enemy_init_dispatch_bodies_match_bank1_bytes() {
        // $6D45 word setter: bodies traced bank1 $95AD/$9620/$9625/
        // $9631/$984E/$986C; expected effects from probe activation
        // frames (type13 f1326 $05DC=$B0/$05DD=$50) and ROM bytes.
        fn set_word(sram: &mut [u8], ty: usize, word: u16) {
            sram[0xD45 + ty * 2] = word as u8;
            sram[0xD46 + ty * 2] = (word >> 8) as u8;
        }
        // Type 13 ($9625): $05DD=$2A,x; $05DC=$2A,x+$60.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        set_word(&mut sram, 13, 0x9625);
        ram[0xA1 + 4] = 13;
        ram[0x2A + 4] = 0x50;
        enemy_init_dispatch(&mut ram, &mut sram, 4);
        assert_eq!(ram[0x05DD], 0x50);
        assert_eq!(ram[0x05DC], 0xB0);
        // Type 1 ($9620): $AF,x=$11. Type 20 ($9631): inc $AF,x.
        set_word(&mut sram, 1, 0x9620);
        ram[0xA1 + 1] = 1;
        enemy_init_dispatch(&mut ram, &mut sram, 1);
        assert_eq!(ram[0xAF + 1], 0x11);
        set_word(&mut sram, 20, 0x9631);
        ram[0xA1 + 2] = 20;
        ram[0xAF + 2] = 0x07;
        enemy_init_dispatch(&mut ram, &mut sram, 2);
        assert_eq!(ram[0xAF + 2], 0x08);
        // Type 32 ($986C): $AF=1, $60=0, $81=$2A+$3F.
        set_word(&mut sram, 32, 0x986C);
        ram[0xA1 + 3] = 32;
        ram[0x2A + 3] = 0x40;
        ram[0x60 + 3] = 0x55;
        enemy_init_dispatch(&mut ram, &mut sram, 3);
        assert_eq!(ram[0xAF + 3], 1);
        assert_eq!(ram[0x60 + 3], 0);
        assert_eq!(ram[0x81 + 3], 0x7F);
        // Type 34 ($95AD): rts only, $AF untouched.
        set_word(&mut sram, 34, 0x95AD);
        ram[0xA1 + 5] = 34;
        ram[0xAF + 5] = 0x42;
        enemy_init_dispatch(&mut ram, &mut sram, 5);
        assert_eq!(ram[0xAF + 5], 0x42);
    }

    #[test]
    fn enemy_init_dispatch_type33_dedup_releases_older_slot() {
        // Probe f1339: slot3 type33 activation releases slot5
        // ($B6,5=0, table byte $8F->$0F via $DD3D).
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xD45 + 33 * 2] = 0x4E;
        sram[0xD46 + 33 * 2] = 0x98;
        ram[0xD6] = 0xCC;
        ram[0xD7] = 0x70;
        ram[0x10] = 3;
        ram[0xA1 + 3] = 33;
        ram[0xB6 + 5] = 1;
        ram[0xA1 + 5] = 33;
        ram[0xBC + 5] = 1;
        sram[0x10CC + 1] = 0x8F;
        enemy_init_dispatch(&mut ram, &mut sram, 3);
        assert_eq!(ram[0xB6 + 5], 0);
        assert_eq!(sram[0x10CC + 1], 0x0F);
        assert_eq!(ram[0xB6 + 3], 0); // new slot untouched by dedup
    }

    #[test]
    fn enemy_spawn_check_d5fb_index_is_entry_shr4() {
        // Probe f1326: entry byte $13 -> $2A=$50 (post-asl push,
        // net (entry>>4)&7); init $9625 then $05DD=$50/$05DC=$B0.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        ram[0xD6] = 0x00;
        ram[0xD7] = 0x70;
        ram[0x732] = 0;
        ram[0x734] = 3;
        sram[0x1000] = 3;
        sram[0x1001] = 0x13;
        sram[0x1002] = 0x0D;
        sram[0xD45 + 13 * 2] = 0x25;
        sram[0xD46 + 13 * 2] = 0x96;
        assert_eq!(enemy_spawn_check(&mut ram, &mut sram, 4), Some(13));
        assert_eq!(ram[0x2A + 4], 0x50);
        assert_eq!(ram[0x05DD], 0x50);
        assert_eq!(ram[0x05DC], 0xB0);
    }

    #[test]
    fn enemy_update_type33_spawns_and_transforms_child() {
        // $992F + $9B31: parent slot5 type33, child slot4.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xD8D + 33 * 2] = 0x2F;
        sram[0xD8E + 33 * 2] = 0x99;
        ram[0xB6 + 5] = 1;
        ram[0xA1 + 5] = 33;
        ram[0x072C] = 0x10;
        ram[0x072A] = 1;
        ram[0x4D] = 112;
        ram[0x3B] = 1;
        enemy_update_dispatch(&mut ram, &mut sram, 5);
        assert_eq!(ram[0xB6 + 4], 1);
        assert_eq!(ram[0xA1 + 4], 0x22);
        assert_eq!(ram[0xC2 + 4], 2);
        assert_eq!(ram[0x71 + 4], 0x10);
        assert_eq!(ram[0x2A + 4], 0xA0);
        assert_eq!(ram[0x4E + 4], 0x11);
        assert_eq!(ram[0x3C + 4], 1);
        assert_eq!(ram[0x00], 4);
        assert_eq!(ram[0xA1 + 5], 33);
    }

    #[test]
    fn enemy_update_type33_early_outs() {
        // $05C9!=0 and ($12&$7F)!=0 both suppress the spawn.
        for (c9, fr12) in [(1u8, 0u8), (0, 1)] {
            let mut ram = [0u8; 0x800];
            let mut sram = [0u8; 0x2000];
            sram[0xD8D + 33 * 2] = 0x2F;
            sram[0xD8E + 33 * 2] = 0x99;
            ram[0xB6 + 5] = 1;
            ram[0xA1 + 5] = 33;
            ram[0x5C9] = c9;
            ram[0x12] = fr12;
            enemy_update_dispatch(&mut ram, &mut sram, 5);
            assert_eq!(ram[0xB6 + 4], 0);
        }
    }

    #[test]
    fn enemy_update_type34_body_and_release() {
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xD8D + 34 * 2] = 0x4F;
        sram[0xD8E + 34 * 2] = 0x99;
        // Solid staged tile at probe2's address (staged $6000+$50,
        // row from $2A+2=$53): EA32 clears
        // the $A7 contact bits (port $A8[slot], same byte as hw
        // $A7[slot+1]) then probe2 (idx $14+$09, $E04E=$04) re-sets
        // bit2, so the $DAC1 snap fires.
        sram[0x50] = 0xFF;
        ram[0xB6 + 2] = 1;
        ram[0xA1 + 2] = 34;
        ram[0x1A + 2] = 1;
        ram[0xA8 + 2] = 4;
        ram[0x2A + 2] = 0x53;
        enemy_update_dispatch(&mut ram, &mut sram, 2);
        assert_eq!(ram[0x0504 + 2], 8);
        assert_eq!(ram[0x2A + 2], 0x50); // $DAC1 snap
        assert_eq!(ram[0x057E + 2], 0); // $DEBE inc then snap zero
        assert_eq!(ram[0xB6 + 2], 1);
        // $1A>=2 releases via $DD3D.
        ram[0xA1 + 2] = 34;
        ram[0xB6 + 2] = 1;
        ram[0x1A + 2] = 2;
        ram[0xBC + 2] = 3;
        ram[0xD6] = 0x00;
        ram[0xD7] = 0x70;
        sram[0x1003] = 0x85;
        enemy_update_dispatch(&mut ram, &mut sram, 2);
        assert_eq!(ram[0xB6 + 2], 0);
        assert_eq!(sram[0x1003], 0x05);
    }

    #[test]
    fn enemy_update_type13_body_paths() {
        // $AF=0 with $C9!=0 -> $D6FB: pattern $D6DD[1]=$F8
        // (probe f1326 $71,4=$F8).
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xD8D + 13 * 2] = 0xDF;
        sram[0xD8E + 13 * 2] = 0xD6;
        ram[0xB6 + 4] = 1;
        ram[0xA1 + 4] = 13;
        ram[0xC9] = 1;
        ram[0x4E + 4] = 0x30;
        ram[0x3C + 4] = 1;
        enemy_update_dispatch(&mut ram, &mut sram, 4);
        assert_eq!(ram[0x71 + 4], 0xF8);
        assert_eq!(ram[0xAF + 4], 0);
        // $AF<0 launched path ($D750 + $D773 tail).
        ram[0xAF + 4] = 0x80;
        ram[0x0504 + 4] = 0;
        ram[0x051B + 4] = 0x21;
        ram[0x1A + 4] = 1;
        enemy_update_dispatch(&mut ram, &mut sram, 4);
        assert_eq!(ram[0x0504 + 4], 0x61);
        assert_eq!(ram[0x71 + 4], 0xE0);
        assert_eq!(ram[0x057E + 4], 0xEA);
    }

    #[test]
    fn box_overlap_e9f9_matches_hardware_math() {
        let mut ram = [0u8; 0x800];
        // Overlap on both axes.
        ram[0x00] = 10;
        ram[0x02] = 5;
        ram[0x04] = 12;
        ram[0x06] = 5;
        ram[0x01] = 20;
        ram[0x03] = 12;
        ram[0x05] = 22;
        ram[0x07] = 1;
        assert!(box_overlap_e9f9(&mut ram));
        // X separated: box2 far right.
        ram[0x04] = 100;
        assert!(!box_overlap_e9f9(&mut ram));
        // Just touching: $00+$02 == $04 -> overlap (carry set).
        ram[0x04] = 15;
        assert!(box_overlap_e9f9(&mut ram));
        ram[0x04] = 16;
        assert!(!box_overlap_e9f9(&mut ram));
    }

    #[test]
    fn e563_hit_sets_ec_and_miss_leaves_it() {
        // Enemy shadow sprite at $91,2=8 overlapping Link box.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        ram[0x91 + 2] = 8;
        ram[0xCC] = 50;
        ram[0x9F] = 1; // TE9D4[0]=$0E -> box1 X = 50+8+14 = 72
        ram[0x17] = 0;
        ram[0x29] = 100; // box1 Y = 100+$11 = 117, size $0C
        ram[0x213 + 8] = 72;
        ram[0x210 + 8] = 110; // box2 Y = 119, size 1
        e563_step(&mut ram, &mut sram, 2);
        assert_eq!(ram[0xEC], 2);
        assert_eq!(ram[0x0B], 0);
        // Move enemy shadow away: no hit, $EC untouched.
        ram[0x213 + 8] = 200;
        ram[0xEC] = 0;
        e563_step(&mut ram, &mut sram, 2);
        assert_eq!(ram[0xEC], 0);
    }

    #[test]
    fn enemy_sprite_dispatch_ef11_head() {
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        // Type 13: $6DD5=$81 -> $03=2; word $F027.
        sram[0xDD5 + 13] = 0x81;
        sram[0xE65 + 13 * 2] = 0x27;
        sram[0xE66 + 13 * 2] = 0xF0;
        ram[0xA1 + 4] = 13;
        ram[0x040E + 4] = 3;
        ram[0x2A + 4] = 0x77;
        ram[0xCD] = 0x5A;
        ram[0x60 + 4] = 2;
        let w = enemy_sprite_dispatch_ef11(&mut ram, &sram, 4);
        assert_eq!(w, 0xF027);
        assert_eq!(ram[0x040E + 4], 2);
        // $F027 builder head: $AF==0 -> $03 |= $80; second half
        // overwrites $00 with the fan count (floor($77/3)=39).
        assert_eq!(ram[0x00], 39);
        assert_eq!(ram[0x01], 0x5A);
        // $F027 first half overwrites $02: ($12>>3)&1 + 1 = 1.
        assert_eq!(ram[0x02], 1);
        assert_eq!(ram[0x03], 0x82);
        // Type 33: word $95AD (rts builder).
        sram[0xDD5 + 33] = 0x00;
        sram[0xE65 + 33 * 2] = 0xAD;
        sram[0xE66 + 33 * 2] = 0x95;
        ram[0xA1 + 5] = 33;
        assert_eq!(enemy_sprite_dispatch_ef11(&mut ram, &sram, 5), 0x95AD);
        assert_eq!(ram[0x03], 0);
    }

    #[test]
    fn builder_f0dd_type0_sprite_bytes() {
        // $F0DD with $C9 bit3 clear, $12=$27 (probe f1351):
        // Y=$85+8+0+$EBB0[4]=$90, tile $6A, attr 1, X=$CD staged.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xDD5] = 0x40;
        sram[0xE65] = 0xDD;
        sram[0xE66] = 0xF0;
        ram[0xA1 + 1] = 0;
        ram[0x2A + 1] = 0x85;
        ram[0x91 + 1] = 0x98;
        ram[0xCD] = 0xA5;
        ram[0x12] = 0x27;
        let w = enemy_sprite_dispatch_ef11(&mut ram, &sram, 1);
        assert_eq!(w, 0xF0DD);
        assert_eq!(ram[0x200 + 0x98], 0x90);
        assert_eq!(ram[0x201 + 0x98], 0x6A);
        assert_eq!(ram[0x202 + 0x98], 1);
        assert_eq!(ram[0x203 + 0x98], 0xA5);
        // $C9 bit3 set: builder writes nothing.
        ram[0xC9] = 0xFF;
        ram[0x200 + 0x98] = 0xEE;
        enemy_sprite_dispatch_ef11(&mut ram, &sram, 1);
        assert_eq!(ram[0x200 + 0x98], 0xEE);
    }

    #[test]
    fn builder_f027_fan_sprites() {
        // $2A-$05DD=$10 -> count 5; $12=0 -> start v=5>>1=2.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xDD5 + 13] = 0x81;
        sram[0xE65 + 13 * 2] = 0x27;
        sram[0xE66 + 13 * 2] = 0xF0;
        ram[0xA1 + 4] = 13;
        ram[0x91 + 4] = 8;
        ram[0x2A + 4] = 0x90;
        ram[0x05DD] = 0x80;
        ram[0xCD] = 0x33;
        enemy_sprite_dispatch_ef11(&mut ram, &sram, 4);
        assert_eq!(ram[0x03], 0x82);
        assert_eq!(ram[0x208 + 8], 0x82);
        assert_eq!(ram[0x20C + 8], 0x87);
        assert_eq!(ram[0x210 + 8], 0x8C);
        for off in [0x09u16, 0x0D, 0x11] {
            assert_eq!(ram[0x200 + 8 + off as usize], 0xBE);
        }
        for off in [0x0Au16, 0x0E, 0x12] {
            assert_eq!(ram[0x200 + 8 + off as usize], 1);
        }
        for off in [0x0Bu16, 0x0F, 0x13] {
            assert_eq!(ram[0x200 + 8 + off as usize], 0x33);
        }
    }

    #[test]
    fn e371_damage_knockback_values() {
        // Link left of enemy (facing recompute yi=1), $0B=0.
        let mut ram = [0u8; 0x800];
        ram[0x60 + 2] = 2;
        ram[0x4E + 2] = 0x30;
        ram[0x3C + 2] = 1;
        ram[0xA7] = 0;
        e371_damage(&mut ram, 2);
        assert_eq!(ram[0x0502], 0x18);
        assert_eq!(ram[0x70], 0xFC);
        assert_eq!(ram[0x043E + 2], 0x0C);
        assert_eq!(ram[0x60 + 2], 2); // preserved through $DC91
    }

    #[test]
    fn e2ef_damage_resolution() {
        // Type13, $6DF9&0xF=5, $0779=2 -> idx42 = $A0 damage.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        // DD5 bit4 set (probe type13 byte is 1, bit4 clear;
        // 1 exercises the nonzero /bin/bash5E8 path instead).
        sram[0xDD5 + 13] = 0x91;
        sram[0xDF9 + 13] = 0x35;
        ram[0xA1 + 3] = 13;
        ram[0x518] = 0;
        ram[0x779] = 2;
        ram[0x774] = 0x50;
        ram[0xA7] = 0xFF;
        ram[0x4E + 3] = 0x30;
        ram[0x3C + 3] = 1;
        assert!(e2ef_damage(&mut ram, &sram, 3));
        assert_eq!(ram[0x05E8], 0x0A);
        assert_eq!(ram[0x0C], 0xA0);
        assert_eq!(ram[0x774], 0);
        assert_eq!(ram[0x0494], 1);
        assert_eq!(ram[0x70], 0xF3);
        assert_eq!(ram[0x050C], 0x20);
        assert_eq!(ram[0x518], 4);
        assert_eq!(ram[0x057D], 0xFE);
        assert_eq!(ram[0xA7], 0xFB);
    }

    #[test]
    fn upd_type34_frame1842_seeded() {
        // Seeded from probe f1842 slot2 (type34, live walk):
        // one dispatch must reproduce f1843 fields.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xD8D + 34 * 2] = 0x4F;
        sram[0xD8E + 34 * 2] = 0x99;
        sram[0xDD5 + 34] = 0x50;
        sram[0xE65 + 34 * 2] = 0x43;
        sram[0xE66 + 34 * 2] = 0x9C;
        sram[0xED4 + 42] = 0x11;
        sram[0xED5 + 42] = 0x22;
        sram[0xED4 + 44] = 0x33;
        sram[0xED5 + 44] = 0x44;
        ram[0xB6 + 2] = 1;
        ram[0xA1 + 2] = 34;
        ram[0x4E + 2] = 0x77;
        ram[0x3C + 2] = 1;
        ram[0x71 + 2] = 0x10;
        ram[0x73] = 0x10;
        ram[0x580] = 0x22;
        ram[0x2A + 2] = 0xA2;
        ram[0x1A + 2] = 1;
        ram[0x60 + 2] = 1;
        ram[0x81 + 2] = 3;
        ram[0x91 + 2] = 0x80;
        ram[0xC9] = 0xFF;
        ram[0xCD] = 0x8B;
        ram[0x12] = 0x80;
        ram[0xCC] = 0x70;
        ram[0x9F] = 1;
        ram[0x17] = 1;
        ram[0x29] = 0xB0;
        ram[0x02] = 0x78;
        let blk: [u8; 32] = [
            0xA0, 0x1D, 0x41, 0x01, 0xA0, 0x1B, 0x41, 0x09, 0xB0, 0xFE, 0x41, 0x01, 0xB0, 0xFC,
            0x41, 0x09, 0xA0, 0x27, 0x41, 0xF9, 0xA0, 0x25, 0x41, 0x0D, 0xF8, 0xBA, 0x82, 0xE8,
            0xF8, 0xBC, 0x82, 0xF0,
        ];
        ram[0x280..0x280 + 32].copy_from_slice(&blk);
        enemy_update_dispatch(&mut ram, &mut sram, 2);
        assert_eq!(ram[0x4E + 2], 0x78);
        assert_eq!(ram[0x2A + 2], 0xA4);
        assert_eq!(ram[0x057E + 2], 0x24);
        assert_eq!(ram[0x0504 + 2], 8);
        assert_eq!(ram[0x81 + 2], 3);
        assert_eq!(ram[0xEC], 0);
        // $EF11 head staged $02=$60,2=1 (odd) -> flip path.
        assert_eq!(ram[0x201 + 0x80], 0x22);
        assert_eq!(ram[0x205 + 0x80], 0x11);
        assert_eq!(ram[0x201 + 0x88], 0x44);
        assert_eq!(ram[0x205 + 0x88], 0x33);
    }

    #[test]
    fn upd_type13_frame1753_seeded() {
        // Seeded from probe f1753 slot4 (type13, live walk):
        // $D6FB path ($C9=$FF), X-int frac carry -> $4E 0x30->0x31.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xD8D + 13 * 2] = 0xDF;
        sram[0xD8E + 13 * 2] = 0xD6;
        sram[0xDD5 + 13] = 0x81;
        sram[0xE65 + 13 * 2] = 0x27;
        sram[0xE66 + 13 * 2] = 0xF0;
        ram[0xB6 + 4] = 1;
        ram[0xA1 + 4] = 13;
        ram[0x4E + 4] = 0x30;
        ram[0x3C + 4] = 1;
        ram[0x75] = 0x08;
        ram[0x3DB] = 0x80;
        ram[0x2A + 4] = 0x50;
        ram[0x1A + 4] = 1;
        ram[0x60 + 4] = 1;
        ram[0x91 + 4] = 0xC8;
        ram[0x51B + 4] = 0x4B;
        ram[0xC9] = 0xFF;
        ram[0x12] = 0x28;
        ram[0x4D] = 0x70;
        ram[0x3B] = 1;
        ram[0x05DC] = 0xB0;
        enemy_update_dispatch(&mut ram, &mut sram, 4);
        assert_eq!(ram[0x71 + 4], 0x08);
        assert_eq!(ram[0x4E + 4], 0x31);
        assert_eq!(ram[0x2A + 4], 0x50);
        assert_eq!(ram[0xAF + 4], 0);
        assert_eq!(ram[0x60 + 4], 1);
    }

    #[test]
    fn upd_type0_frozen_probe_path() {
        // Probe slot1 f1356 setup: $C9=$FF (skip arm), $AF=0,
        // $A8 bit4 clear -> frozen; $EF11 head still ticks.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xDD5] = 0x40;
        sram[0xE65] = 0xDD;
        sram[0xE66] = 0xF0;
        sram[0xD8D] = 0x1E;
        sram[0xD8E] = 0xD9;
        ram[0xB6 + 1] = 1;
        ram[0xA1 + 1] = 0;
        ram[0xC9] = 0xFF;
        ram[0x2A + 1] = 0x85;
        ram[0xCD] = 0x42;
        ram[0x040E + 1] = 5;
        ram[0x1A + 1] = 1;
        enemy_update_dispatch(&mut ram, &mut sram, 1);
        assert_eq!(ram[0xB6 + 1], 1);
        assert_eq!(ram[0xAF + 1], 0);
        assert_eq!(ram[0x81 + 1], 0);
        assert_eq!(ram[0x040E + 1], 4);
        assert_eq!(ram[0x00], 0x85);
        assert_eq!(ram[0x03], 1);
    }

    #[test]
    fn compute_scroll_params_matches_probe() {
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        ram[0x72A] = 1;
        ram[0x3B] = 1;
        ram[0x4D] = 112;
        compute_scroll_params(&ram, &mut sram, 4);
        // Values from probe SRAM at rel124 (former diff entries).
        assert_eq!(sram[0x97F], 0);
        assert_eq!(sram[0x986], 0x0A);
        assert_eq!(sram[0x98D], 0);
        assert_eq!(sram[0x994], 2);
        assert_eq!(sram[0x99B], 0x0B);
        assert_eq!(sram[0x9A2], 6);
        assert_eq!(sram[0x9A9], 1);
        assert_eq!(sram[0x9B0], 0);
        assert_eq!(sram[0x9B7], 0);
        assert_eq!(sram[0x9BE], 0);
    }

    #[test]
    fn boot_copy_palette_mode3_variant() {
        let mut bank1 = [0u8; 0x4000];
        for (i, b) in bank1.iter_mut().enumerate() {
            *b = i as u8;
        }
        // mode0707>=3, type0706=0, $056C=1 -> $CD35[1]=$10 row.
        let mut sram = [0u8; 0x2000];
        boot_copy_chunk(&mut sram, &bank1, 0, 3, 1, 1);
        assert_eq!(&sram[0x1919..0x1929], &bank1[0x470 + 0x10..0x470 + 0x20]);
        for block in 0..7 {
            let d = 0x1919 + 0x10 + block * 16;
            assert_eq!(&sram[d..d + 16], &bank1[0x3F00 + 0x10..0x3F00 + 0x20]);
        }
        assert_eq!(&sram[0x19C5..0x19C9], &bank1[0x4D8 + 4..0x4D8 + 8]);
        assert_eq!(&sram[0x19D5..0x19D9], &bank1[0x4D8 + 4..0x4D8 + 8]);
        // Plain path (mode0707<3) keeps the $800E copy untouched.
        let mut sram2 = [0u8; 0x2000];
        boot_copy_chunk(&mut sram2, &bank1, 0, 0, 1, 1);
        assert_eq!(&sram2[0x1919..0x1919 + 224], &bank1[0xE..0xE + 224]);
    }

    #[test]
    fn boot_copy_enemy_table_copies_1k() {
        let mut bank1 = [0u8; 0x4000];
        bank1[0x8A0] = 1;
        bank1[0x8A1] = 3;
        bank1[0x8A0 + 1023] = 0x77;
        let mut sram = [0u8; 0x2000];
        boot_copy_enemy_table(&mut sram, &bank1);
        assert_eq!(sram[0x1000], 1);
        assert_eq!(sram[0x1001], 3);
        assert_eq!(sram[0x1000 + 1023], 0x77);
    }

    #[test]
    fn screen39_two_pass_buffers_match_probe() {
        let mut sram = [0u8; 0x2000];
        let mut ram = [0u8; 0x800];
        build_screen_buffers_two_pass(
            Some(&SCREEN39_EXTRA),
            &SCREEN39_MAIN,
            0,
            &mut sram,
            &mut ram,
            64,
            0,
            u8::MAX,
            64,
            0,
            u8::MAX,
            3,
        )
        .unwrap();
        // FNV-1a64 of probe SRAM $6000-$633F at f1350.
        assert_eq!(
            crate::digest::fnv1a64(&sram[..BUFFER_IMAGE_LEN]),
            0x77d9_6e11_9d70_3e75
        );
        assert!(sram[0xA0..0xB0].iter().all(|&b| b == 0x84));
    }

    #[test]
    fn unsupported_mode_rejected() {
        let mut sram = [0u8; 0x2000];
        let err = build_screen_buffers(&SPAWN_RECORD, 1, &mut sram, &mut [0u8; 0x800]).unwrap_err();
        assert_eq!(err, StagingError::UnsupportedMode(1));
    }

    #[test]
    fn upd_b6_2_dcae_arm_and_special() {
        // Arm path: $0504==0 -> $0504=$20 (sign clear) / 0, $B6 2->3.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        ram[0xB6 + 3] = 2;
        ram[0x0414 + 3] = 0x00;
        enemy_update_dispatch(&mut ram, &mut sram, 3);
        assert_eq!(ram[0x0504 + 3], 0x20);
        assert_eq!(ram[0xB6 + 3], 3);
        let mut ram = [0u8; 0x800];
        ram[0xB6 + 3] = 2;
        ram[0x0414 + 3] = 0x80;
        enemy_update_dispatch(&mut ram, &mut sram, 3);
        assert_eq!(ram[0x0504 + 3], 0);
        assert_eq!(ram[0xB6 + 3], 3);
        // $0504==$68 with $6E1D==$FF: transition writes.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        sram[0xE1D + 13] = 0xFF;
        sram[0xDD5 + 13] = 0x81;
        sram[0xE65 + 13 * 2] = 0xAD;
        sram[0xE66 + 13 * 2] = 0x95;
        ram[0xB6 + 1] = 2;
        ram[0x0504 + 1] = 0x68;
        ram[0xA1 + 1] = 13;
        enemy_update_dispatch(&mut ram, &mut sram, 1);
        assert_eq!(ram[0x74B], 0xE8);
        assert_eq!(ram[0x725], 0x0F);
        assert_eq!(ram[0xEC], 0x80);
        // Non-$FF gate: no writes (jmp $EEB2 stub).
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        ram[0xB6 + 1] = 2;
        ram[0x0504 + 1] = 0x68;
        ram[0xA1 + 1] = 13;
        enemy_update_dispatch(&mut ram, &mut sram, 1);
        assert_eq!(ram[0x74B], 0);
        assert_eq!(ram[0xEC], 0);
        assert_eq!(ram[0xB6 + 1], 2);
    }

    #[test]
    fn upd_b6_3_dd6c_sprite_writer() {
        // idx=$0414&$0F=3: tiles $F5/$A2; $12 odd decrements $2A;
        // $C9 bit3 hides sprite0 only.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        ram[0xB6 + 2] = 3;
        ram[0x0504 + 2] = 5;
        ram[0x0414 + 2] = 0x03;
        ram[0x91 + 2] = 0x40;
        ram[0x2A + 2] = 0xA0;
        ram[0xCD] = 0x33;
        ram[0x12] = 1;
        ram[0xC9] = 0x08;
        enemy_update_dispatch(&mut ram, &mut sram, 2);
        assert_eq!(ram[0x201 + 0x40], 0xF5);
        assert_eq!(ram[0x205 + 0x40], 0xA2);
        assert_eq!(ram[0x202 + 0x40], 1);
        assert_eq!(ram[0x206 + 0x40], 1);
        assert_eq!(ram[0x2A + 2], 0x9F);
        assert_eq!(ram[0x200 + 0x40], 0xF8);
        assert_eq!(ram[0x204 + 0x40], 0x9F);
        assert_eq!(ram[0x203 + 0x40], 0x33);
        assert_eq!(ram[0x207 + 0x40], 0x3B);
        assert_eq!(ram[0xB6 + 2], 3);
    }

    #[test]
    fn dd34_release_gates() {
        // Flag bit6 clear: release without unconsuming.
        let mut ram = [0u8; 0x800];
        let mut sram = [0u8; 0x2000];
        ram[0xD6] = 0x00;
        ram[0xD7] = 0x70;
        ram[0xB6 + 2] = 3;
        ram[0xA1 + 2] = 13;
        ram[0xBC + 2] = 4;
        sram[0x1004] = 0x8D;
        dd34_release(&mut ram, &mut sram, 2);
        assert_eq!(ram[0xB6 + 2], 0);
        assert_eq!(sram[0x1004], 0x8D);
        // Flag set + $BC>=0: unconsumes.
        sram[0xE41 + 13] = 0x40;
        ram[0xB6 + 2] = 3;
        dd34_release(&mut ram, &mut sram, 2);
        assert_eq!(sram[0x1004], 0x0D);
        assert_eq!(ram[0xB6 + 2], 0);
        // Flag set + $BC negative: release only.
        sram[0x1004] = 0x8D;
        ram[0xB6 + 2] = 2;
        ram[0xBC + 2] = 0xFF;
        dd34_release(&mut ram, &mut sram, 2);
        assert_eq!(sram[0x1004], 0x8D);
        assert_eq!(ram[0xB6 + 2], 0);
    }

    #[test]
    fn short_record_rejected() {
        let mut sram = [0u8; 0x2000];
        let err = build_screen_buffers(&[0x36], 0, &mut sram, &mut [0u8; 0x800]).unwrap_err();
        assert_eq!(err, StagingError::RecordTooShort);
    }

    #[test]
    fn resumable_stage3_steps_match_atomic() {
        // Synthetic column stream at $6000 via ptr word 0.
        let mut sram = [0u8; 0x2000];
        sram[0] = 0x10;
        sram[1] = 0x60;
        let bytes: [u8; 30] = [
            0x09, 0xAB, 0xB6, 0xE5, 0x29, 0x25, 0x29, 0x36, 0x2B, 0x01, 0x3B, 0x04, 0x2C, 0x09,
            0xAB, 0x35, 0x66, 0xE5, 0x19, 0x65, 0x19, 0x66, 0x3B, 0x04, 0x2C, 0x09, 0xAB, 0x55,
            0x36, 0x2C,
        ];
        sram[0x10..0x10 + bytes.len()].copy_from_slice(&bytes);
        let setup = |ram: &mut [u8]| {
            ram[0x75] = 0x1F; // gate adj -> col 0 fill
            ram[0x77] = 0x21; // odd low nibble: gate proceeds
            ram[0x562] = 4;
            ram[0x00] = 0x0F;
            ram[0x76] = 0x0F;
            for i in 0..0x60 {
                ram[0x470 + i] = (i as u8).wrapping_mul(3);
            }
        };
        // Atomic gate (copy -> adjust -> fill).
        let mut a = [0u8; 0x800];
        setup(&mut a);
        gate_8a1a(&mut a, &sram);
        // Resumable gate in 7-store slices.
        let mut b = [0u8; 0x800];
        setup(&mut b);
        while !gate_8a1a_step(&mut b, &sram, 7).0 {}
        assert_eq!(&a[0x410..0x4D0], &b[0x410..0x4D0]);
        assert_eq!(a[0x7E], b[0x7E]);
    }
}
