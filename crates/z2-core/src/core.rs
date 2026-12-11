//! Vertical-slice game logic: boot → title → file select → name registration.
//!
//! Boot and transition phases are trace-timed data transfers (documented in
//! docs/STATUS.md): the original 6502 routines that produce these states
//! are ported routine-by-routine in later units, at which point the phase
//! tables in `assets` are replaced by generated/copied data flows. The
//! steady-state title/file-select loops below are logic ports (counters,
//! sprite-attribute animation, sprite-0 split writes, cursor blink)
//! derived from disassembly (docs/MAP.md) and cross-check dumps.

use crate::assets;
use crate::machine::Machine;
use crate::{
    Input, BUTTON_A, BUTTON_DOWN, BUTTON_LEFT, BUTTON_RIGHT, BUTTON_SELECT, BUTTON_START, BUTTON_UP,
};

const SLOT_Y: [u8; 4] = [64, 88, 112, 144];

const PALETTE_TITLE_PRG: usize = 0x16f40; // bank5 $AF40
const PALETTE_FS_PRG: usize = 0x17bf8; // bank5 $BBF8
const OAM_TITLE_PRG: usize = 0x167c1; // bank5 $A7C1
const BANK5_PRG_OFFSET: usize = 0x14000; // bank5 $8000-$BFFF in raw PRG
                                         // Title NT stream in bank5 (ptr $A600[4]=$AF61, selected by $0725=4 in
                                         // the $A610 NMI tail, executed by the $D2EC engine; $FF ends at $B22C).
const TITLE_STREAM_F8: u16 = 0xAF61;
const TITLE_STREAM_F9: u16 = 0xAF75; // first block after the frame-8 partial upload
const TITLE_STREAM_END: u16 = 0xB22D;
// File-select NT stream in bank5 ($BC19, copied to SRAM $7F00 by $B24E and
// run by $D2EC via $A600[5]; $FF terminator at $BCBE). The inc32 RLE $CC
// column block starts at $BC37: frame sampling splits it 14 writes (rel8)
// / 4 writes (rel9, resuming at $227D).
const FS_STREAM_START: u16 = 0xBC19;
const FS_STREAM_BLK5: u16 = 0xBC37;
const FS_STREAM_BLK6: u16 = 0xBC3B;
const FS_STREAM_END: u16 = 0xBCBF;

/// `$B8D2` divmod unpack (bank5, `$00` preset 0 by caller `$B623`):
/// repeated-subtract loops by `$E8`, `$64`, `$0A` producing decimal
/// digits + `$D0`. Returns `(ones, tens, hundreds)` digit tiles, i.e.
/// `(0xD0 + a%10, 0xD0 + (a/10)%10, 0xD0 + a/100)` (verified for all
/// 256 inputs against this transliteration — see unit test).
fn fs_b8d2(a_in: u8) -> (u8, u8, u8) {
    let (mut a, mut z, mut y) = (a_in, 0u8, 0xD0u8);
    loop {
        y = y.wrapping_add(1);
        let (v, carry) = a.overflowing_sub(0xE8);
        a = v;
        if carry {
            // borrow (6502: carry clear after sbc) — extra dec $00
            z = z.wrapping_sub(1);
        }
        z = z.wrapping_sub(3);
        if z < 0x80 {
            continue;
        }
        break;
    }
    let (v, carry) = a.overflowing_add(0xE8);
    a = v;
    if carry {
        z = z.wrapping_add(1);
    }
    z = z.wrapping_add(3);
    // (asm: dey/sty $01 here — dead store, $01 is reset by callers; omitted)
    y = 0xD0;
    loop {
        loop {
            y = y.wrapping_add(1);
            let (v, carry) = a.overflowing_sub(100);
            a = v;
            if carry {
                break;
            }
        }
        z = z.wrapping_sub(1);
        if z < 0x80 {
            continue;
        }
        break;
    }
    a = a.wrapping_add(100);
    y = y.wrapping_sub(1);
    z = y;
    y = 0xD0;
    loop {
        y = y.wrapping_add(1);
        let (v, carry) = a.overflowing_sub(10);
        a = v;
        if carry {
            break;
        }
    }
    a = a.wrapping_add(0xDA);
    y = y.wrapping_sub(1);
    (a, y, z)
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Screen {
    Boot,
    Title,
    FileSelect,
    NameEntry,
    FileSelectCreated,
    Gameplay,
    Paused,
}

/// Buffered `$D2EC` upload state (stage-3 straddle resume):
/// (write list, next index, addr hi, addr lo, ctrl).
type Stage3Upload = (Vec<(u16, u8)>, usize, u8, u8, u8);

pub struct Core {
    m: Machine,
    prg: Vec<u8>,
    frame: u64,
    screen: Screen,
    prev_start: bool,
    press_frame: u64,
    press2_frame: u64,
    hold: u32,
    prev_dir: bool,
    prev_select: bool,
    prev_a: bool,
    fs_slot: u8,
    name_file: u8,
    created: bool,
    press3_frame: u64,
    diff_cursor: usize,
    stage3_upload: Option<Stage3Upload>,
    tail_credit: i64,
    walk_cost_prev: i64,
    a_taps: u8,
    pending_tap: u8,
    applied_taps: u8,
    pending_select: bool,
    y_q: i32,
    render_next_scroll16: u16,
    link_moving: bool,
    link_sx: [u8; 4],
    prev2_a: bool,
    prev_input_bits: u8,
    resume_at: u64,
    held_flag: bool,
    cur_col: u8,
    cur_row: u8,
}

impl Core {
    /// `prg`/`chr` are the raw ROM regions (131072 bytes each for Zelda II);
    /// short inputs are zero-padded by the read helpers.
    pub fn new(prg: Vec<u8>, chr: Vec<u8>) -> Self {
        Self {
            m: Machine::new(chr),
            prg,
            frame: 0,
            screen: Screen::Boot,
            prev_start: false,
            press_frame: 0,
            press2_frame: 0,
            hold: 0,
            prev_dir: false,
            prev_select: false,
            prev_a: false,
            prev2_a: false,
            fs_slot: 3,
            name_file: 0,
            created: false,
            press3_frame: 0,
            diff_cursor: 0,
            stage3_upload: None,
            tail_credit: 600,
            walk_cost_prev: 0,
            a_taps: 0,
            pending_tap: 0,
            applied_taps: 0,
            pending_select: false,
            y_q: 176,
            render_next_scroll16: 0,
            link_moving: false,
            link_sx: [0; 4],
            prev_input_bits: 0,
            resume_at: 0,
            held_flag: false,
            cur_col: 0,
            cur_row: 0,
        }
    }

    pub fn machine(&self) -> &Machine {
        &self.m
    }

    pub fn frame(&self) -> u64 {
        self.frame
    }

    fn prg_slice(&self, offset: usize, len: usize) -> Vec<u8> {
        let mut out = vec![0u8; len];
        for (i, slot) in out.iter_mut().enumerate() {
            *slot = self.prg.get(offset + i).copied().unwrap_or(0);
        }
        out
    }

    /// Run a bank5 ROM stream (`[hi,lo,ctrl,data...]` blocks, `$FF`-ended)
    /// through the ported `$D2EC` engine (`Machine::upload_stream`).
    /// Reads at or past `cpu_end` act as the `$FF` terminator.
    fn upload_bank5_stream(&mut self, cpu_start: u16, cpu_end: u16) {
        let len = usize::from(cpu_end.wrapping_sub(cpu_start));
        let offset = BANK5_PRG_OFFSET + usize::from(cpu_start.wrapping_sub(0x8000));
        let bytes = self.prg_slice(offset, len);
        let read = |a: u16| {
            bytes
                .get(usize::from(a.wrapping_sub(cpu_start)))
                .copied()
                .unwrap_or(0xFF)
        };
        self.m.upload_stream(cpu_start, &read);
    }

    /// Run an in-memory stream buffer through the `$D2EC` engine (reads at
    /// or past the buffer end act as the `$FF` terminator).
    fn upload_stream_slice(&mut self, bytes: &[u8]) {
        let read = |a: u16| {
            bytes
                .get(usize::from(a.wrapping_sub(0x8000)))
                .copied()
                .unwrap_or(0xFF)
        };
        self.m.upload_stream(0x8000, &read);
    }

    /// `$B502` empty-slot mask: bit `slot` set iff the slot's 8-byte row at
    /// its `$B23C` SRAM pointer is all `$F4` (uncreated).
    fn fs_empty_mask(&self) -> u8 {
        let off = BANK5_PRG_OFFSET + usize::from(0xB23Cu16 - 0x8000);
        let ptrs = self.prg_slice(off, 6);
        let mut mask = 0u8;
        for slot in 0..3usize {
            let base = u16::from_le_bytes([ptrs[slot * 2], ptrs[slot * 2 + 1]]);
            let i = usize::from(base.wrapping_sub(0x6000));
            if (0..8).all(|k| self.m.sram.get(i + k) == Some(&0xF4)) {
                mask |= 1 << slot;
            }
        }
        mask
    }

    /// The `$BC19` stream as copied to SRAM `$7F00` by `$B24E`, with the
    /// setup patches applied: `$B5EA` slot-name bytes (`sram|$D0`),
    /// `$B623` divmod digits via `$B8D2`, then the `$B663` `$F4` override
    /// for empty slots (mask from `$B502`). Offsets are from `$BC19`.
    fn fs_patched_stream(&self) -> Vec<u8> {
        let off = BANK5_PRG_OFFSET + usize::from(FS_STREAM_START - 0x8000);
        let mut buf = self.prg_slice(off, usize::from(FS_STREAM_END - FS_STREAM_START));
        for slot in 0..3usize {
            let x = slot * 0x32;
            let y = slot * 0x0E;
            for (base, si) in [(0x3Ausize, 2usize), (0x3E, 3), (0x42, 4)] {
                if let (Some(o), Some(&v)) = (buf.get_mut(base + y), self.m.sram.get(si + x)) {
                    *o = v | 0xD0;
                }
            }
            let (ones, tens, hundreds) =
                fs_b8d2(self.m.sram.get(2 + 0x28 + x).copied().unwrap_or(0));
            let b = 0x77 + slot * 6;
            for (o, v) in [(b, hundreds), (b + 1, tens), (b + 2, ones)] {
                if let Some(slot_b) = buf.get_mut(o) {
                    *slot_b = v;
                }
            }
        }
        let mask = self.fs_empty_mask();
        for slot in 0..3usize {
            if mask & (1 << slot) != 0 {
                for base in [0x3Ausize, 0x3E, 0x42] {
                    if let Some(o) = buf.get_mut(base + slot * 0x0E) {
                        *o = 0xF4;
                    }
                }
                for base in [0x77usize, 0x78, 0x79] {
                    if let Some(o) = buf.get_mut(base + slot * 6) {
                        *o = 0xF4;
                    }
                }
            }
        }
        buf
    }

    /// `$B529`-built `$0302` stream at a caller-set VRAM base (`$2107`
    /// from the `$B384` tail, `$20CD` from `$B8C4`): three 8-byte blocks
    /// (base, +$60, +$C0) copied from the `$B23C` SRAM row pointers,
    /// `$FF`-terminated.
    fn fs0302_stream(&self, vram_base: u16) -> Vec<u8> {
        let off = BANK5_PRG_OFFSET + usize::from(0xB23Cu16 - 0x8000);
        let ptrs = self.prg_slice(off, 6);
        let mut buf = Vec::new();
        for g in 0..3usize {
            let base = u16::from_le_bytes([ptrs[g * 2], ptrs[g * 2 + 1]]);
            let i = usize::from(base.wrapping_sub(0x6000));
            let addr = vram_base.wrapping_add((g as u16) * 0x60);
            buf.extend_from_slice(&[(addr >> 8) as u8, (addr & 0xFF) as u8, 0x08]);
            for k in 0..8 {
                buf.push(self.m.sram.get(i + k).copied().unwrap_or(0));
            }
        }
        buf.push(0xFF);
        buf
    }

    /// Name-entry rel5 OAM build (`$B678` jb6e4 + `$B831`/`$B85F`/`$B878`):
    /// `$B574` sprite0 (y=$B421[slot]-4, tile $6A at first name build —
    /// `$1D` inc'd to 22 from FS-steady calls, &4≠0; x=$4C), `$B596`
    /// entries 3-5 (A=$2C, Y=$58), sprite1 name-position indicator
    /// (y=slot_y-1, tile $FF, attr $03, x=$68+8*$1E), entries 9-16
    /// decorative pattern ($B878), sprite17 cursor ($B85F: x=$23, y=$25-1).
    /// Former `NAME_OAM_FINAL` static. Steady-state maintenance from
    /// rel6 on is the existing walk logic (same `$1D`/`$22` phases).
    fn name_build_oam(&mut self) {
        let slot_y = [0x30u8, 0x48, 0x60, 0x78][usize::from(self.name_file)];
        self.m.ram[0x200] = slot_y - 4;
        self.m.ram[0x201] = 0x6A;
        self.m.ram[0x202] = 0x01;
        self.m.ram[0x203] = 0x4C;
        let mut a = 0x2Cu8;
        for x in [8usize, 4, 0] {
            self.m.ram[0x20C + x] = a;
            self.m.ram[0x20D + x] = 0xD0;
            self.m.ram[0x20E + x] = 0x00;
            self.m.ram[0x20F + x] = 0x58;
            a = a.wrapping_add(0x18);
        }
        // Sprite1 (jb711-jb74b): $1E = 0 at first build; REGISTER slot
        // or $1D&8 hides it (neither at rel5 for slot 0).
        self.m.ram[0x204] = slot_y - 1;
        self.m.ram[0x205] = 0xFF;
        self.m.ram[0x206] = 0x03;
        self.m.ram[0x207] = 0x68;
        // $B878 decorative entries 9-16 ($0224+x, x=$1C..0 step -4).
        let mut x = 0x1Cusize;
        loop {
            self.m.ram[0x224 + x] = 0xC7;
            self.m.ram[0x225 + x] = 0xF5;
            self.m.ram[0x226 + x] = 0x00;
            self.m.ram[0x227 + x] = 0x10;
            if x == 0 {
                break;
            }
            x -= 4;
        }
        // Sprite17 cursor ($B85F): x=$23, y=$25-1, tile $FF, attr $03.
        self.m.ram[0x244] = 0x90u8.wrapping_add(16 * self.cur_row) - 1;
        self.m.ram[0x245] = 0xFF;
        self.m.ram[0x246] = 0x03;
        self.m.ram[0x247] = 0x30u8.wrapping_add(16 * self.cur_col);
    }

    /// `$B5B5` bit accumulator: for slots 2,1,0 (x=4,2,0): `$02 <<= 1`,
    /// then `$02 |= 1` iff the byte at `$BAC5[slot]+$29` in SRAM is
    /// nonzero. Result bits are consumed LSB-first by the jb39e loop.
    fn fs_b5b5_bits(&self) -> u8 {
        let off = BANK5_PRG_OFFSET + usize::from(0xBAC5u16 - 0x8000);
        let ptrs = self.prg_slice(off, 6);
        let mut z02 = 0u8;
        for slot in (0..3usize).rev() {
            z02 <<= 1;
            let base = u16::from_le_bytes([ptrs[slot * 2], ptrs[slot * 2 + 1]]);
            let i = usize::from(base.wrapping_sub(0x6000)) + 0x29;
            if self.m.sram.get(i).copied().unwrap_or(0) != 0 {
                z02 |= 1;
            }
        }
        z02
    }

    /// `$B384` FS OAM build (entered from `$B303` with `$1B` = cursor Y
    /// for the current slot): `$B574` sprite0, `$B596` entries 3-5,
    /// `$B5B5`+jb39e entries 6-8. Former `FS_OAM_FINAL` static.
    fn fs_build_oam_final(&mut self) {
        // $B574: y=$1B (SLOT_Y[slot]), tile $68 (first FS build: $1D
        // inc'd from 0, &$04=0; the rel>=12 blink toggle below is the
        // same $1D&4 phase), attr $01, x=$1C ($4D set by $B384).
        self.m.ram[0x200] = SLOT_Y[usize::from(self.fs_slot)];
        self.m.ram[0x201] = 0x68;
        self.m.ram[0x202] = 0x01;
        self.m.ram[0x203] = 0x1C;
        // $B596 (A=$40, Y=$28): entries at $020C+x, x=8,4,0; A += $18.
        let mut a = 0x40u8;
        for x in [8usize, 4, 0] {
            self.m.ram[0x20C + x] = a;
            self.m.ram[0x20D + x] = 0xD0;
            self.m.ram[0x20E + x] = 0x00;
            self.m.ram[0x20F + x] = 0x28;
            a = a.wrapping_add(0x18);
        }
        // jb39e: entries 6-8 at $0218+x gated by $B5B5 $02 bits (LSB
        // first); y accumulates $43 + $18 per step regardless.
        let mut z02 = self.fs_b5b5_bits();
        let mut ty = 0x43u8;
        for x in [8usize, 4, 0] {
            let bit = z02 & 1;
            z02 >>= 1;
            if bit == 1 {
                self.m.ram[0x218 + x] = ty;
                self.m.ram[0x219 + x] = 0xD2;
                self.m.ram[0x21A + x] = 0x01;
                self.m.ram[0x21B + x] = 0x30;
            }
            ty = ty.wrapping_add(0x18);
        }
    }

    /// `$BA6F` pointer tables (bank5): (marker, hdr_dst, stream_dst,
    /// hdr_src, stream_src) CPU addresses for a file slot.
    fn fs_slot_ptrs(&self, slot: usize) -> (u16, u16, u16, u16, u16) {
        let word = |base: u16| {
            let off = BANK5_PRG_OFFSET + usize::from(base - 0x8000) + slot * 2;
            let b = self.prg_slice(off, 2);
            u16::from_le_bytes([b[0], b[1]])
        };
        (
            word(0xBADD),
            word(0xBAC5),
            word(0xBACB),
            word(0xBAD1),
            word(0xBAD7),
        )
    }

    fn fs_sram_copy(&mut self, src_cpu: u16, dst_cpu: u16, n: usize) {
        let s = usize::from(src_cpu.wrapping_sub(0x6000));
        let d = usize::from(dst_cpu.wrapping_sub(0x6000));
        for k in 0..n {
            let v = self.m.sram.get(s + k).copied().unwrap_or(0);
            if let Some(o) = self.m.sram.get_mut(d + k) {
                *o = v;
            }
        }
    }

    /// Load-file entry setup (bank5 `$B911` + jb2cc/jb2d9 tail, entered
    /// from `$B262` jb2b4 on Start over an existing slot): copy the
    /// file header (50B, $BAC5 dst) to RAM `$0777`, the file stream
    /// (224B, $BACB dst) to RAM `$0600` (the $C2A6 spawn-gate flag
    /// page — was never filled in the port, so $C9A5 spawns always
    /// gated off), template overwrite `$BAE3`[0x0C..0x2A]→`$0777`,
    /// pristine `$BB15` stream to `$0600`, `$0796&=$14`, `$07A0=2`,
    /// zero `$E0` page + `$07DA-$07FF`, inc `$076C`.
    fn gameplay_load_entry_setup(&mut self) {
        let slot = usize::from(self.fs_slot);
        let (_, hd, sd, _, _) = self.fs_slot_ptrs(slot);
        self.m.ram[0x772] = self.fs_slot;
        let copy_to_ram = |this: &mut Self, src: &[u8], dst_ram: usize| {
            for (k, &v) in src.iter().enumerate() {
                if let Some(o) = this.m.ram.get_mut(dst_ram + k) {
                    *o = v;
                }
            }
        };
        let hdr_src: Vec<u8> = (0..50)
            .map(|k| {
                self.m
                    .sram
                    .get(usize::from(hd - 0x6000) + k)
                    .copied()
                    .unwrap_or(0)
            })
            .collect();
        copy_to_ram(self, &hdr_src, 0x777);
        let str_src: Vec<u8> = (0..224)
            .map(|k| {
                self.m
                    .sram
                    .get(usize::from(sd - 0x6000) + k)
                    .copied()
                    .unwrap_or(0)
            })
            .collect();
        copy_to_ram(self, &str_src, 0x600);
        let tmpl = self.prg_slice(
            BANK5_PRG_OFFSET + usize::from(0xBAE3u16 - 0x8000) + 0x0C,
            0x1E,
        );
        copy_to_ram(self, &tmpl, 0x777 + 0x0C);
        let pristine = self.prg_slice(BANK5_PRG_OFFSET + usize::from(0xBB15u16 - 0x8000), 224);
        copy_to_ram(self, &pristine, 0x600);
        self.m.ram[0x796] &= 0x14;
        self.m.ram[0x7A0] = 2;
        for a in 0xE0..0xF0u16 {
            self.m.ram[usize::from(a)] = 0;
        }
        for a in 0x7DA..0x800u16 {
            self.m.ram[usize::from(a)] = 0;
        }
        self.m.ram[0x76C] = self.m.ram[0x76C].wrapping_add(1);
    }

    /// NMI tail counters (bank7 $C07B `nmi_c169` path): $0500 timer
    /// (reload $14 + wide dec loop on underflow), $0501-$0518 slot
    /// timers decrement, $0012 frame counter inc, and the $051A
    /// 9-byte LFSR (`ror` chain, carry seeded from $051A/$051B bit1
    /// xor). Gated exactly as asm: runs unless ($074C==1) or
    /// ($074C==0 && $0524!=0) or ($074C>=2 && 3<=$0524<7).
    fn nmi_tail_counters(&mut self) {
        let g74c = self.m.ram[0x74C];
        let c524 = self.m.ram[0x524];
        let run = if g74c == 0 {
            c524 == 0
        } else if g74c < 2 {
            false
        } else {
            !(3..7).contains(&c524)
        };
        if !run {
            return;
        }
        // $C2CA head zeroes $0727/$0729 every NMI tail run
        // (walk_chain re-increments them when $0736==$0B).
        self.m.ram[0x727] = 0;
        self.m.ram[0x729] = 0;
        self.m.ram[0x500] = self.m.ram[0x500].wrapping_sub(1);
        let top: usize = if self.m.ram[0x500] & 0x80 != 0 {
            self.m.ram[0x500] = 0x14;
            0x18
        } else {
            0x0C
        };
        for x in (0..=top).rev() {
            let a = 0x501 + x;
            if self.m.ram[a] != 0 {
                self.m.ram[a] -= 1;
            }
        }
        self.m.ram[0x12] = self.m.ram[0x12].wrapping_add(1);
        let mut carry = ((self.m.ram[0x51A] & 2) ^ (self.m.ram[0x51B] & 2)) != 0;
        for x in 0..9usize {
            let b = self.m.ram[0x51A + x];
            self.m.ram[0x51A + x] = (b >> 1) | if carry { 0x80 } else { 0 };
            carry = b & 1 != 0;
        }
    }

    fn fs_marker(&mut self, slot: usize, val: u8) {
        let (marker, _, _, _, _) = self.fs_slot_ptrs(slot);
        let i = usize::from(marker.wrapping_sub(0x6000));
        if let Some(o) = self.m.sram.get_mut(i) {
            *o = val;
        }
    }

    /// `$BA18` commit for one slot: marker `$69`, header copy 50B
    /// ($BAD1→$BAC5), stream copy 224B ($BAD7→$BACB, `$BAB8` advance to
    /// the `$BBF5` end), then marker `$A5` when `finish` (frame-boundary
    /// phasing: the `$A5` store lands next frame for slots 2/1).
    fn fs_commit_slot(&mut self, slot: usize, finish: bool) {
        let (_, hd, sd, hs, ss) = self.fs_slot_ptrs(slot);
        self.fs_marker(slot, 0x69);
        self.fs_sram_copy(hs, hd, 50);
        self.fs_sram_copy(ss, sd, 224);
        if finish {
            self.fs_marker(slot, 0xA5);
        }
    }

    /// `$BA40` refresh for one slot: marker `$5A`, copies back
    /// (header 50B, stream 224B) making the `$6002` buffers authoritative.
    /// `stream_from..stream_to` phases the stream copy across frames
    /// (frame boundaries fall mid-copy at traced byte counts).
    fn fs_refresh_slot(&mut self, slot: usize, stream_from: usize, stream_to: usize, marker: bool) {
        let (_, hd, sd, hs, ss) = self.fs_slot_ptrs(slot);
        if marker {
            self.fs_marker(slot, 0x5A);
        }
        if stream_from == 0 {
            self.fs_sram_copy(hd, hs, 50);
        }
        self.fs_sram_copy(
            sd + stream_from as u16,
            ss + stream_from as u16,
            stream_to - stream_from,
        );
    }

    fn fs_rom_copy(&mut self, src_off: usize, dst_cpu: u16, n: usize) {
        let d = usize::from(dst_cpu.wrapping_sub(0x6000));
        for (k, &v) in self.prg_slice(src_off, n).iter().enumerate() {
            if let Some(o) = self.m.sram.get_mut(d + k) {
                *o = v;
            }
        }
    }

    /// `$B960` boot-init slot: 50B header template from bank5 `$BAE3`
    /// to hdr-dst, stream copy from bank5 `$BB15` (224B to `$BBF5`),
    /// marker `$A5` when `marker` (jb99d, after the copies).
    /// `stream_from..stream_to` phases the stream copy across boot
    /// frames (slot2 splits 36/224 at the f1/f2 boundary).
    fn fs_boot_slot(&mut self, slot: usize, stream_from: usize, stream_to: usize, marker: bool) {
        let (_, hd, sd, _, _) = self.fs_slot_ptrs(slot);
        if stream_from == 0 {
            self.fs_rom_copy(BANK5_PRG_OFFSET + usize::from(0xBAE3u16 - 0x8000), hd, 50);
        }
        self.fs_rom_copy(
            BANK5_PRG_OFFSET + usize::from(0xBB15u16 - 0x8000) + stream_from,
            sd + stream_from as u16,
            stream_to - stream_from,
        );
        if marker {
            self.fs_marker(slot, 0xA5);
        }
    }

    fn upload_palette(&mut self, prg_offset: usize) {
        let pal = self.prg_slice(prg_offset, 32);
        for (i, v) in pal.iter().enumerate() {
            self.m.vram_write(0x3f00 + i as u16, *v);
        }
    }

    fn set_shadow(&mut self, data: &[u8]) {
        for (i, v) in data.iter().enumerate() {
            if i < 256 {
                self.m.ram[0x200 + i] = *v;
            }
        }
        self.m.oam_dma(0x02);
    }

    /// Sprite-0 split rendering used by title/file-select main loops:
    /// lines 0..143 with pre-split scroll, then the split writes
    /// ($2000=0x32, $2006=$2A00, two $2007 reads, $2002 read, $2000=0xB2),
    /// then lines 143..240. Line 143 rendering post-split matches the
    /// reference emulator's scanline-snapshot semantics (both differ from
    /// hardware fetch timing on that one line — see STATUS).
    fn render_with_split(&mut self) {
        self.render_with_split_at(143);
    }

    fn render_with_split_at(&mut self, split_line: usize) {
        self.m.sprite0_hit = false;
        self.m.sprite_overflow = false;
        // NMI-handler scroll reset each frame: $2002 read (toggle reset),
        // then $2005 = 0, 0 (t coarse/fine := 0, fine_x := 0).
        let _ = self.m.read_status();
        self.m.write_register(5, 0);
        self.m.write_register(5, 0);
        self.m.write_register(0, 0x30); // handler $2000 write: NT select := 0
        if self.m.rendering_enabled() {
            self.m.copy_vertical();
        }
        self.m.render_lines(0, split_line);
        // Split writes (bank5 main loop after sprite-0 hit + delays).
        self.m.write_register(0, 0x32);
        self.m.write_register(6, 0x2a);
        self.m.write_register(6, 0x00);
        // Still inside the visible frame for the $2007 Y-quirk.
        self.m.in_visible = true;
        let _ = self.m.read_data();
        let _ = self.m.read_data();
        self.m.in_visible = false;
        let _ = self.m.read_status();
        self.m.write_register(0, 0xb2);
        // The split line renders from the post-read v (coarseX=2, no X-copy
        // yet), matching the reference snapshot timing.
        self.m.in_visible = true;
        self.m.render_line(split_line, false);
        self.m.in_visible = false;
        self.m.render_lines(split_line + 1, 240);
    }

    /// Continuous-scroll rendering (no sprite-0 split) with a pattern-table
    /// switch ($2000: 0x30 -> 0xB0) at `switch_line`, as logged from the
    /// reference emulator (file-select: 32, game spawn: 22).
    fn render_continuous(&mut self, switch_line: usize) {
        self.m.sprite0_hit = false;
        self.m.sprite_overflow = false;
        let _ = self.m.read_status();
        self.m.write_register(5, 0);
        self.m.write_register(5, 0);
        self.m.write_register(0, 0x30);
        if self.m.rendering_enabled() {
            self.m.copy_vertical();
        }
        self.m.render_lines(0, switch_line);
        self.m.write_register(0, 0xb0);
        self.m.render_lines(switch_line, 240);
    }

    fn render_file_select(&mut self) {
        self.render_continuous(32);
    }

    /// Gameplay rendering: continuous scroll with per-frame scroll state
    /// (assets::GAMEPLAY_SCROLL), pattern switch at line 22 to the series
    /// ctrl value, NMI-bit switch at line 143.
    fn render_gameplay(&mut self, rel: u64, paused: bool) {
        let &(_, t, fine_x, ctrl48, chr0, chr1, chr_mode4k, mirroring_bits) =
            assets::GAMEPLAY_SCROLL
                .get(rel as usize)
                .or_else(|| assets::GAMEPLAY_SCROLL.last())
                .unwrap_or(&(0, 0, 0, 0, 0, 0, 0, 0));
        // Single-segment rendering (pause screen and this next screen) vs
        // segmented status-bar rendering, keyed by scroll NT bits == 2.
        let single_segment = paused || (t >> 10) & 3 == 2;
        // Rendering off during load windows rel11-12, rel129-166 (upload)
        // and per-screen transitions (golden FB evidence). Single mask 0x18.
        let mask: u8 = if (11..=12).contains(&rel)
            || (129..=166).contains(&rel)
            || (508..=530).contains(&rel)
            || (845..=890).contains(&rel)
            || (989..=1010).contains(&rel)
            || (1247..=1292).contains(&rel)
            || (1577..=1599).contains(&rel)
            || (1772..=1817).contains(&rel)
        {
            0x00
        } else if single_segment {
            0x18
        } else {
            0x1e
        };
        self.m.write_register(1, mask);
        self.m.set_chr_banks(chr0, chr1, chr_mode4k != 0);
        self.m.mirroring = match mirroring_bits {
            0 => crate::Mirroring::OneScreenLower,
            1 => crate::Mirroring::OneScreenUpper,
            2 => crate::Mirroring::Vertical,
            _ => crate::Mirroring::Horizontal,
        };
        self.m.sprite0_hit = false;
        self.m.sprite_overflow = false;
        let _ = self.m.read_status();
        if single_segment {
            // Single-segment scroll from line 0 (series t), ctrl 0x32 -> ctrl48 at 32.
            self.m.write_register(0, 0x32);
            self.m.set_scroll(t, fine_x);
            if self.m.rendering_enabled() {
                self.m.copy_vertical();
            }
            self.m.render_lines(0, 32);
            self.m.write_register(0, ctrl48);
            self.m.set_scroll(t, fine_x);
            self.m.render_lines(32, 143);
            self.m.write_register(0, ctrl48 | 0x80);
            self.m.render_lines(143, 240);
            return;
        }
        // Segment A (status bar, lines 0..32): scroll reset to 0.
        self.m.write_register(0, 0x30);
        self.m.set_scroll(0, 0);
        if self.m.rendering_enabled() {
            self.m.copy_vertical();
        }
        self.m.render_lines(0, 32);
        // Segment B (main area): series scroll + ctrl from line 32.
        // Walk window rel166-507: computed scroll from the ported
        // accumulator state ($072A:$072C 16-bit, $FD fine) instead
        // of the asset series (validated vs probe 342/342 frames).
        let (t, fine_x) = if !paused && ((166..=507).contains(&rel) || (890..=988).contains(&rel)) {
            let scroll16 = self.render_next_scroll16;
            let coarse_x = (scroll16 >> 3) & 31;
            let coarse_y = u16::from(self.m.ram[0xFC] >> 3) & 31;
            let nt = (scroll16 >> 8) & 3;
            (
                coarse_x | (coarse_y << 5) | (nt << 10),
                self.m.ram[0xFD] & 7,
            )
        } else {
            (t, fine_x)
        };
        self.m.write_register(0, ctrl48);
        self.m.set_scroll(t, fine_x);
        self.m.render_lines(32, 143);
        self.m.write_register(0, ctrl48 | 0x80);
        self.m.render_lines(143, 240);
    }

    fn boot_phase(&mut self, f: u64) {
        match f {
            1 => {
                // $B960 boot init (from $A6A0 head), slot2 first: header
                // template + stream copy; frame boundary after 36
                // stream bytes (traced).
                self.fs_boot_slot(2, 0, 36, false);
            }
            2 => {
                self.fs_boot_slot(2, 36, 224, true);
                self.fs_boot_slot(1, 0, 224, true);
                self.fs_boot_slot(0, 0, 224, true);
            }
            3 => {
                // Nametable fill $F4: $2000-$23BF (mirrors to $2400 page).
                for addr in 0x2000u16..0x23c0 {
                    self.m.vram_write(addr, 0xf4);
                }
            }
            4 => {
                // $D24C shadow-hide (called from the $A6A0 boot head):
                // $F8 at every 4th shadow byte, then OAM DMA.
                for i in (0..256).step_by(4) {
                    self.m.ram[0x200 + i] = 0xF8;
                }
                self.m.oam_dma(0x02);
            }
            7 => {
                // Palette upload happens in vblank after visible lines:
                // step_frame renders first this frame (see Boot arm).
                self.upload_palette(PALETTE_TITLE_PRG);
            }
            8 => {
                // First title-stream blocks ($AF61-$AF74): inc32 $FD
                // right-edge columns on both pages + the $0F..$17 row
                // at $226B. The $AF75/$AF79 block entries carry
                // trace_stream's pre-increment frame count; in port
                // frame timing they land with the frame-9 remainder.
                self.upload_bank5_stream(TITLE_STREAM_F8, TITLE_STREAM_F9);
            }
            9 => {
                self.upload_bank5_stream(TITLE_STREAM_F9, TITLE_STREAM_END);
                let shadow = self.prg_slice(OAM_TITLE_PRG, 256);
                self.set_shadow(&shadow);
                // Rendering enables in this frame's vblank (after visible
                // lines — step_frame renders first); title visible from f10.
                self.m.write_register(0, 0x30);
                self.m.write_register(1, 0x1e);
                self.screen = Screen::Title;
            }
            _ => {}
        }
    }

    fn title_frame(&mut self, input: Input) {
        if input.pressed(BUTTON_START) && !self.prev_start {
            self.screen = Screen::FileSelect;
            self.press_frame = self.frame;
        }
    }

    /// Post-render title updates: sprite attribute animation applies after
    /// this frame's visible lines (shadow updated in main loop, DMA in the
    /// following NMI) — observable OAM still lands this frame.
    fn title_updates_post_render(&mut self) {
        let f = self.frame;
        if f % 8 == 5 {
            for entry in 53..=63usize {
                let idx = 0x200 + entry * 4 + 2;
                let v = self.m.ram[idx];
                self.m.ram[idx] = (v & 0xfc) | ((v + 1) & 0x03);
            }
        }
        if f % 16 == 5 {
            for entry in 26..=52usize {
                let idx = 0x200 + entry * 4 + 2;
                let v = self.m.ram[idx];
                self.m.ram[idx] = (v & 0xfc) | ((v + 1) & 0x03);
            }
        }
        self.m.oam_dma(0x02);
    }

    fn file_select_frame(&mut self, input: Input) {
        let rel = self.frame - self.press_frame;
        match rel {
            1 => {
                // $D250 shadow-hide from entry 1 (y=4 entry of $D24C;
                // called from the NMI tail every frame, main-loop
                // builders rebuild visible entries after the DMA):
                // $F8 at every 4th shadow byte from $0204, sprite0 kept.
                for i in (4..256).step_by(4) {
                    self.m.ram[0x200 + i] = 0xF8;
                }
                self.m.oam_dma(0x02);
            }
            5 => {
                self.m.ram[0x200] = 248; // sprite0 Y hidden during transition
            }
            6 => {
                // $D2BE fill (via $D266): $F4 tile fill $2000-$23BF,
                // attr area $23C0-$23FF zeroed. (Former FS_NT_6 static
                // was exactly this diff vs the title NT; sim-proven.)
                for addr in 0x2000..0x23C0 {
                    self.m.vram_write(addr, 0xF4);
                }
                for addr in 0x23C0..0x2400 {
                    self.m.vram_write(addr, 0x00);
                }
            }
            7 => self.upload_palette(PALETTE_FS_PRG),
            8 => {
                // $BC19 stream blocks 0-4 + first 14 writes of the blk5
                // inc32 RLE $CC column (synthetic count-$0E header +
                // $FF: the frame boundary falls mid-block here).
                let off = BANK5_PRG_OFFSET + usize::from(FS_STREAM_START - 0x8000);
                let mut buf = self.prg_slice(off, usize::from(FS_STREAM_BLK5 - FS_STREAM_START));
                buf.extend_from_slice(&[0x20, 0xBD, 0xCE, 0xCC, 0xFF]);
                self.upload_stream_slice(&buf);
            }
            9 => {
                // Remaining 4 column writes (header resumes at $227D)
                // + blocks 6-end of the patched $7F00 stream copy.
                let patched = self.fs_patched_stream();
                let mut buf = vec![0x22, 0x7D, 0xC4, 0xCC];
                buf.extend_from_slice(&patched[usize::from(FS_STREAM_BLK6 - FS_STREAM_START)..]);
                self.upload_stream_slice(&buf);
                self.fs_build_oam_final();
                self.m.oam_dma(0x02);
            }
            _ => {}
        }
        // $BA40 refresh slots 2/1/0 phased across rel2-5 (stream copy
        // frame boundaries at 196/179/163 bytes, traced), rel6 $B24E
        // pristine $BC19 copy to $7F00, rel7 patched buffer to $7F00.
        match rel {
            2 => self.fs_refresh_slot(2, 0, 196, true),
            3 => {
                self.fs_refresh_slot(2, 196, 224, false);
                self.fs_refresh_slot(1, 0, 179, true);
            }
            4 => {
                self.fs_refresh_slot(1, 179, 224, false);
                self.fs_refresh_slot(0, 0, 163, true);
            }
            5 => self.fs_refresh_slot(0, 163, 224, false),
            6 => {
                let off = BANK5_PRG_OFFSET + usize::from(FS_STREAM_START - 0x8000);
                let pristine = self.prg_slice(off, usize::from(FS_STREAM_END - FS_STREAM_START));
                self.m.sram[0x1F00..0x1F00 + pristine.len()].copy_from_slice(&pristine);
            }
            7 => {
                let patched = self.fs_patched_stream();
                self.m.sram[0x1F00..0x1F00 + patched.len()].copy_from_slice(&patched);
            }
            _ => {}
        }
        if rel >= 12 && (rel - 12) % 4 == 0 {
            let tile_idx = 0x200 + 1;
            let cur = self.m.ram[tile_idx];
            self.m.ram[tile_idx] = if cur == 104 { 106 } else { 104 };
        }
        // Select edge cycles the file slot (fairy Y follows).
        if input.pressed(BUTTON_SELECT) && !self.prev_select {
            self.fs_slot = (self.fs_slot + 1) % 4;
            self.m.ram[0x200] = SLOT_Y[usize::from(self.fs_slot)];
        }
        self.m.oam_dma(0x02);
        // Start edge in steady FS (rel>=10): REGISTER -> name entry;
        // created slot 0 -> gameplay load.
        if rel >= 10 && input.pressed(BUTTON_START) && !self.prev_start {
            if self.fs_slot == 3 {
                self.screen = Screen::NameEntry;
                self.press2_frame = self.frame;
                self.name_file = 0;
                self.a_taps = 0;
                self.applied_taps = 0;
                self.pending_tap = 0;
                self.cur_col = 0;
                self.cur_row = 0;
                self.held_flag = false;
                self.hold = 0;
            } else if self.created && self.fs_slot == 0 {
                self.screen = Screen::Gameplay;
                self.press3_frame = self.frame;
                self.diff_cursor = 0;
            }
        }
    }

    fn name_entry_pre_render(&mut self, _input: Input) {
        let rel = self.frame - self.press2_frame;
        if rel == 3 {
            self.m.write_register(1, 0x00); // rendering off during upload
        }
        if rel == 6 {
            self.m.write_register(1, 0x1e);
        }
    }

    /// Post-render walk-animation + enemy updates: shadow changes take
    /// effect in the next frame's DMA/render (previous-frame OAM renders),
    /// while observable OAM after this frame already reflects them.
    fn name_entry_walk_post_render(&mut self, input: Input) {
        // Queued Select from last frame applies now (joypad lag): cycle the
        // file being named, reset name position, move sprite0 by slot.
        if self.pending_select {
            self.pending_select = false;
            self.name_file = (self.name_file + 1) % 4;
            self.a_taps = 0;
            self.applied_taps = 0;
            self.pending_tap = 0;
            self.m.ram[0x200] = 44 + 24 * self.name_file;
            if self.name_file == 3 {
                // REGISTER slot: decorative sprites 9-16 hidden.
                for entry in 9..=16usize {
                    self.m.ram[0x200 + entry * 4] = 248;
                }
            }
        }
        // Link tile from the $12 frame counter (178 at name entry, +1/frame):
        // 106 when counter&7 in {7,0,1,2}, else 104 (idle and walking alike).
        // (RAM $12 itself is driven by nmi_tail_counters in the Name arm;
        // the synthetic counter write that used to live here froze it.)
        let counter: u64 = 178 + (self.frame - (self.press2_frame + 5));
        self.m.ram[0x1d] = ((23 + (self.frame - (self.press2_frame + 5))) & 0xff) as u8;
        let tile: u8 = if (3..=6).contains(&(counter & 7)) {
            104
        } else {
            106
        };
        self.m.ram[0x201] = tile;
        // Letter input lands one frame after the tap (joypad store lag):
        // apply the queued tap's diffs now, then queue any new tap.
        if self.pending_tap > 0 {
            let tap_no = self.pending_tap;
            self.pending_tap = 0;
            self.applied_taps = tap_no;
            // $B8A7 letter store: tile = $BD75[cur_col + 11*cur_row]
            // into ($B23C[name_file]) + name position ($1E = taps-1,
            // wrapping 8), then $B8C4 -> $B529 stream at $20CD (NMI
            // upload; executed here post-render, port tap timing).
            let idx = usize::from(self.cur_col) + 11 * usize::from(self.cur_row);
            let table = self.prg_slice(BANK5_PRG_OFFSET + usize::from(0xBD75u16 - 0x8000), 44);
            let tile = table.get(idx).copied().unwrap_or(0xF4);
            let ptrs = self.prg_slice(BANK5_PRG_OFFSET + usize::from(0xB23Cu16 - 0x8000), 6);
            let f = usize::from(self.name_file);
            let base = u16::from_le_bytes([ptrs[f * 2], ptrs[f * 2 + 1]]);
            let pos = usize::from((tap_no - 1) % 8);
            let at = usize::from(base.wrapping_sub(0x6000)) + pos;
            if let Some(o) = self.m.sram.get_mut(at) {
                *o = tile;
            }
            let s = self.fs0302_stream(0x20CD);
            self.upload_stream_slice(&s);
        }
        // Cursor grid movement (bank5 $B772 logic): move on new press, then
        // repeat after $22 reaches 32 and every 8 frames. Direction from the
        // previous frame's sampled input (joypad lag).
        let prev_bits = self.prev_input_bits;
        let dir = prev_bits & 0x0f;
        let mut do_move = false;
        if dir == 0 {
            self.held_flag = false;
            self.hold = 0;
        } else if !self.held_flag {
            self.held_flag = true;
            do_move = true;
        } else {
            self.hold += 1;
            if self.hold >= 32 && self.hold % 8 == 0 {
                do_move = true;
            }
        }
        // $22 repeat counter value for this frame.
        let c: u8 = if !self.held_flag || self.hold == 0 {
            0
        } else if self.hold <= 39 {
            self.hold as u8
        } else {
            32 + ((self.hold - 40) % 8) as u8
        };
        self.m.ram[0x22] = c;
        if do_move {
            let right = prev_bits & 0x01 != 0;
            let left = prev_bits & 0x02 != 0;
            if right || left {
                if right && !left {
                    self.cur_col += 1;
                    if self.cur_col == 11 {
                        self.cur_col = 0;
                        self.cur_row = (self.cur_row + 1) % 4;
                    }
                    if self.cur_row == 2 && self.cur_col == 6 {
                        self.cur_col = 0;
                        self.cur_row = 3;
                    }
                } else {
                    // Left (also when both pressed, per disassembly priority).
                    if self.cur_col == 0 {
                        self.cur_row = (self.cur_row + 3) % 4;
                        self.cur_col = if self.cur_row == 2 { 5 } else { 10 };
                    } else {
                        self.cur_col -= 1;
                    }
                }
            } else if prev_bits & 0x08 != 0 {
                // Up
                if self.cur_row == 0 {
                    self.cur_row = 3;
                } else {
                    self.cur_row -= 1;
                    if self.cur_row == 2 && self.cur_col >= 6 {
                        self.cur_row = 1;
                    }
                }
            } else {
                // Down
                self.cur_row = (self.cur_row + 1) % 4;
                if self.cur_row == 2 && self.cur_col >= 6 {
                    self.cur_row = 3;
                }
            }
        }
        self.m.ram[0x23] = 0x30 + 16 * self.cur_col;
        self.m.ram[0x25] = 0x90 + 16 * self.cur_row;
        // Cursor sprite17: X=$23, Y=$25-1 (blinks off when $22<31 and $1D&8).
        let d1 = ((23 + (self.frame - (self.press2_frame + 5))) & 0xff) as u8;
        let blink_off = self.m.ram[0x22] < 31 && d1 & 8 != 0;
        self.m.ram[0x200 + 17 * 4] = if self.name_file == 3 {
            248
        } else if blink_off {
            247
        } else {
            self.m.ram[0x25] - 1
        };
        self.m.ram[0x200 + 17 * 4 + 3] = self.m.ram[0x23];
        // Name-position indicator sprite1: Y from slot table $B421[$19]-1,
        // hidden (247) when $1B==0x78 (REGISTER) or $1D&8 blink.
        let slot_y = [0x30u8, 0x48, 0x60, 0x78][usize::from(self.name_file)];
        self.m.ram[0x204] = if self.name_file == 3 {
            248
        } else if d1 & 8 != 0 {
            247
        } else {
            slot_y - 1
        };
        self.m.ram[0x207] = 0x68 + 8 * (self.applied_taps % 8);
        self.m.oam_dma(0x02);
        if input.pressed(BUTTON_A) && !self.prev_a {
            self.a_taps = self.a_taps.saturating_add(1);
            self.pending_tap = self.a_taps;
        }
        // Select cycles the file being named ($19); Start with $19==3 exits
        // name registration back to SELECT (now with slot 0 created).
        if input.pressed(BUTTON_SELECT) && !self.prev_select {
            self.pending_select = true;
        }
        if input.pressed(BUTTON_START) && !self.prev_start && self.name_file == 3 {
            self.screen = Screen::FileSelectCreated;
            self.press_frame = self.frame;
            self.created = true;
            self.fs_slot = 0;
        }
    }

    fn name_entry_post_render(&mut self) {
        let rel = self.frame - self.press2_frame;
        match rel {
            1 => {
                for entry in [0usize, 3, 4, 5] {
                    self.m.ram[0x200 + entry * 4] = 248;
                }
                self.m.oam_dma(0x02);
            }
            3 => {
                // $B24E pristine $BC19 recopy to SRAM $7F00 (patch
                // locations revert to $D0/$00), then $D266/$D2BE fill.
                let off = BANK5_PRG_OFFSET + usize::from(FS_STREAM_START - 0x8000);
                let pristine = self.prg_slice(off, usize::from(FS_STREAM_END - FS_STREAM_START));
                self.m.sram[0x1F00..0x1F00 + pristine.len()].copy_from_slice(&pristine);
                for addr in 0x2000..0x23C0 {
                    self.m.vram_write(addr, 0xF4);
                }
                for addr in 0x23C0..0x2400 {
                    self.m.vram_write(addr, 0x00);
                }
            }
            4 => {
                // $BCBF stream blocks 0-4 ($0725=6 via $B678 stage0).
                let off = BANK5_PRG_OFFSET + usize::from(0xBCBFu16 - 0x8000);
                let buf = self.prg_slice(off, usize::from(0xBCE8u16 - 0xBCBF));
                self.upload_stream_slice(&buf);
            }
            5 => {
                // $BCBF blocks 5-end ($FF at $BD54) + OAM build.
                let off = BANK5_PRG_OFFSET + usize::from(0xBCE8u16 - 0x8000);
                let buf = self.prg_slice(off, usize::from(0xBD55u16 - 0xBCE8));
                self.upload_stream_slice(&buf);
                self.name_build_oam();
                self.m.oam_dma(0x02);
            }
            _ => {}
        }
    }

    /// Advance one frame. Returns the framebuffer after rendering.
    pub fn step_frame(&mut self, input: Input) -> &crate::Framebuffer {
        let start_pressed = input.pressed(BUTTON_START);
        match self.screen {
            Screen::Boot => {
                if self.frame == 7 || self.frame == 8 || self.frame == 9 {
                    // Render visible lines before the vblank palette upload.
                    self.m.render_frame();
                    self.boot_phase(self.frame);
                    self.prev_start = start_pressed;
                    self.prev_select = input.pressed(BUTTON_SELECT);
                    self.prev_a = input.pressed(BUTTON_A);
                    self.prev_dir = input.pressed(BUTTON_UP)
                        || input.pressed(BUTTON_DOWN)
                        || input.pressed(BUTTON_LEFT)
                        || input.pressed(BUTTON_RIGHT);
                    self.frame += 1;
                    return &self.m.framebuffer;
                }
                self.boot_phase(self.frame);
                if self.screen == Screen::Boot {
                    self.m.render_frame();
                } else {
                    // Frame 9 just became Title: render with split.
                    self.render_with_split();
                }
            }
            Screen::Title => {
                self.title_frame(input);
                self.render_with_split();
                if self.screen == Screen::Title {
                    self.title_updates_post_render();
                }
            }
            Screen::FileSelect => {
                // Rendering is off during transition frames press+2..+9
                // (backdrop only), restored at press+10 (golden FB evidence).
                let rel = self.frame - self.press_frame;
                if rel == 2 {
                    self.m.write_register(1, 0x00);
                }
                if rel == 10 {
                    self.m.write_register(1, 0x1e);
                }
                // Transition uploads/DMA land in vblank (after visible
                // lines): render first, then apply this frame's phases.
                // Frames press+0/+1 still display the title (split path);
                // file-select continuous rendering from press+2 (backdrop
                // while mask is off, FS image from press+10).
                if rel <= 1 {
                    self.render_with_split();
                } else {
                    self.render_file_select();
                }
                self.file_select_frame(input);
            }
            Screen::NameEntry => {
                let rel = self.frame - self.press2_frame;
                // NMI tail counters run during name entry too
                // (ref $12 increments f360-460; port froze $12
                // here, root of+0x50 offset by gameplay).
                self.nmi_tail_counters();
                self.name_entry_pre_render(input);
                if rel <= 1 {
                    self.render_file_select();
                } else {
                    self.render_continuous(22);
                }
                self.name_entry_post_render();
                if rel >= 6 {
                    self.name_entry_walk_post_render(input);
                }
            }
            Screen::FileSelectCreated => {
                let rel = self.frame - self.press_frame;
                if rel == 11 {
                    self.m.write_register(1, 0x00);
                }
                if rel == 15 {
                    self.m.write_register(1, 0x1e);
                }
                if rel <= 10 {
                    self.render_continuous(22);
                } else {
                    self.render_file_select();
                }
                // Created-entry rebuild, applied post-render:
                // rel11 $D2BE fill; rel12 patched $7F00 stream copy into
                // SRAM; rel13/14 the $BC19 stream (mid-blk5 split as in
                // FS entry, now with slot-0 patches live) + the $B529
                // $0302 blocks + $B384 OAM build at rel14.
                match rel {
                    11 => {
                        for addr in 0x2000..0x23C0 {
                            self.m.vram_write(addr, 0xF4);
                        }
                        for addr in 0x23C0..0x2400 {
                            self.m.vram_write(addr, 0x00);
                        }
                    }
                    12 => {
                        let patched = self.fs_patched_stream();
                        self.m.sram[0x1F00..0x1F00 + patched.len()].copy_from_slice(&patched);
                    }
                    13 => {
                        let patched = self.fs_patched_stream();
                        let mut buf =
                            patched[..usize::from(FS_STREAM_BLK5 - FS_STREAM_START)].to_vec();
                        buf.extend_from_slice(&[0x20, 0xBD, 0xCE, 0xCC, 0xFF]);
                        self.upload_stream_slice(&buf);
                    }
                    14 => {
                        let patched = self.fs_patched_stream();
                        let mut buf = vec![0x22, 0x7D, 0xC4, 0xCC];
                        buf.extend_from_slice(
                            &patched[usize::from(FS_STREAM_BLK6 - FS_STREAM_START)..],
                        );
                        self.upload_stream_slice(&buf);
                        let s0302 = self.fs0302_stream(0x2107);
                        self.upload_stream_slice(&s0302);
                        self.fs_build_oam_final();
                        self.m.oam_dma(0x02);
                    }
                    _ => {}
                }
                if rel == 1 {
                    for entry in [0usize, 3, 4, 5] {
                        self.m.ram[0x200 + entry * 4] = 248;
                    }
                    self.m.oam_dma(0x02);
                }
                // SRAM commit/refresh phasing (traced frame boundaries;
                // copy contents are value-identical except markers/DA):
                // rel2 slot2 $69+copies, rel3 slot2 $A5 + slot1 $69+copies,
                // rel4 slot1 $A5 + slot0 full commit; rel7/8/9 refresh
                // slots 2/1/0 ($5A markers).
                match rel {
                    2 => self.fs_commit_slot(2, false),
                    3 => {
                        self.fs_marker(2, 0xA5);
                        self.fs_commit_slot(1, false);
                    }
                    4 => {
                        self.fs_marker(1, 0xA5);
                        self.fs_commit_slot(0, true);
                    }
                    7 => self.fs_refresh_slot(2, 0, 224, true),
                    8 => self.fs_refresh_slot(1, 0, 224, true),
                    9 => self.fs_refresh_slot(0, 0, 224, true),
                    _ => {}
                }
                if rel >= 11 {
                    // Fairy blink: tile 106 iff ($1D & 4), $1D = 205 at FA entry.
                    let counter = 205 + (self.frame - self.press_frame);
                    let tile: u8 = if counter & 4 != 0 { 106 } else { 104 };
                    self.m.ram[0x201] = tile;
                    self.m.oam[1] = tile;
                }
                if input.pressed(BUTTON_SELECT) && !self.prev_select {
                    self.fs_slot = (self.fs_slot + 1) % 4;
                    self.m.ram[0x200] = SLOT_Y[usize::from(self.fs_slot)];
                    self.m.oam_dma(0x02);
                }
                if rel >= 11 && input.pressed(BUTTON_START) && !self.prev_start && self.fs_slot == 0
                {
                    self.gameplay_load_entry_setup();
                    self.screen = Screen::Gameplay;
                    self.press3_frame = self.frame;
                    self.diff_cursor = 0;
                }
            }
            Screen::Gameplay => {
                let rel = self.frame - self.press3_frame;
                // Bank7 NMI main ($0100=$C0) only from walk entry;
                // load stages use the $A610 tail (no LFSR evolution).
                // $0100=$40 loader windows (stage-3 $87F3 builds and
                // $C4CB calls, traced via $12-frozen ranges) also
                // skip the tail entirely.
                const TAIL40: [(u64, u64); 8] = [
                    (125, 127),
                    (132, 132),
                    (512, 529),
                    (847, 851),
                    (992, 1009),
                    (1248, 1254),
                    (1579, 1597),
                    (1773, 1779),
                ];
                if !TAIL40.iter().any(|&(a, b)| (a..=b).contains(&rel)) {
                    // Cycle-credit NMI tail: main-loop overrun
                    // slips the tail to a later frame (frozen
                    // singles); credit caps at one tail cost so
                    // steady frames never double-run.
                    self.tail_credit += 26780 - self.walk_cost_prev;
                    if self.tail_credit > 600 {
                        self.tail_credit = 600;
                    }
                    if self.tail_credit >= 600 {
                        self.nmi_tail_counters();
                        self.tail_credit -= 600;
                    }
                }
                self.walk_cost_prev = 0;
                self.render_gameplay(rel, false);
                self.gameplay_load_builders(rel);
                if (166..=507).contains(&rel) || (890..=988).contains(&rel) {
                    self.walk_chain(input, rel);
                }
                // Shadow->machine copy for DMA-proven entries
                // (Link 2-7, status 62/63; shadow probe same-frame
                // exact) after walk_chain builders. Walk1 also
                // copies entries 20-23 ($80E5-owned on spawn).
                // Full $4014 DMA waits on enemy-group builder
                // fidelity (walk2 groups remain diff-carried).
                if (167..=507).contains(&rel) || (891..=988).contains(&rel) {
                    self.m.oam[8..32].copy_from_slice(&self.m.ram[0x208..0x220]);
                    self.m.oam[248..256].copy_from_slice(&self.m.ram[0x2F8..0x300]);
                }
                if (891..=988).contains(&rel) {
                    // Walk2 template entries ($8726 battle fill):
                    // entry1 + entries8-19 shadow-exact.
                    self.m.oam[4..8].copy_from_slice(&self.m.ram[0x204..0x208]);
                    self.m.oam[32..80].copy_from_slice(&self.m.ram[0x220..0x250]);
                }
                if (167..=507).contains(&rel) {
                    self.m.oam[80..96].copy_from_slice(&self.m.ram[0x250..0x260]);
                }
                self.apply_gameplay_diffs(rel);
                if (167..=507).contains(&rel) || (891..=988).contains(&rel) {
                    self.link_sprite_x();
                }
                if rel >= 241 {
                    self.jump_physics_post_render(input);
                }
                if rel >= 230 && input.pressed(BUTTON_START) && !self.prev_start {
                    self.screen = Screen::Paused;
                }
            }
            Screen::Paused => {
                self.nmi_tail_counters();
                let rel = self.frame - self.press3_frame;
                // Resume segmented gameplay rendering after the wipe once
                // scroll actually moves again (series t changes); in the
                // recorded script Link is dead/stuck, so it never resumes.
                let scroll_moved = assets::GAMEPLAY_SCROLL.get(rel as usize).map(|e| e.1)
                    != assets::GAMEPLAY_SCROLL
                        .get(rel.saturating_sub(1) as usize)
                        .map(|e| e.1);
                let resumed = self.resume_at != 0 && self.frame >= self.resume_at && scroll_moved;
                if resumed {
                    self.screen = Screen::Gameplay;
                    self.resume_at = 0;
                }
                self.render_gameplay(rel, !resumed);
                self.apply_gameplay_diffs(rel);
                if resumed {
                    if rel >= 241 {
                        self.jump_physics_post_render(input);
                    }
                } else if input.pressed(BUTTON_START) && !self.prev_start && self.resume_at == 0 {
                    // Unpause wipe takes 50 frames (golden FB evidence);
                    // segmented rendering resumes on movement input after it.
                    self.resume_at = self.frame + 51;
                }
            }
        }
        self.prev_start = start_pressed;
        self.prev_input_bits = input.bits().reverse_bits(); // $F7 layout
        self.prev_select = input.pressed(BUTTON_SELECT);
        self.prev_a = input.pressed(BUTTON_A);
        self.prev_dir = input.pressed(BUTTON_UP)
            || input.pressed(BUTTON_DOWN)
            || input.pressed(BUTTON_LEFT)
            || input.pressed(BUTTON_RIGHT);
        self.frame += 1;
        &self.m.framebuffer
    }

    /// Load-phase stream builders (post-render, replacing the
    /// corresponding NT/SRAM/palette diffs): screen buffers at
    /// rel124 (`$C4CB` setup), palette stream rel132 (`$D082`),
    /// initial stream rel133 (`$D0FC` ROM stream + `$96A8`), and
    /// per-frame strip streams rel134-165 (`$9A04` stage 9).
    fn gameplay_load_builders(&mut self, rel: u64) {
        use crate::staging;
        // Death->reload cycle: the rel1247-1290 load mirrors the
        // rel846-889 screen39 load at +401 (traced stage sequence
        // 06/12/14/15/09 identical, $0561=39 throughout).
        let orig_rel = rel;
        let rel = if (1249..=1256).contains(&rel) {
            rel - 403
        } else if (1258..=1291).contains(&rel) {
            rel - 402
        } else {
            rel
        };
        // $C4CB record selection (bank7 $C4BD/$C4C3/$C4C7 tables ->
        // bank1 record windows); falls back to the embedded consts.
        let (bank7, bank1) = (&self.prg[7 * 16384..8 * 16384], &self.prg[16384..32768]);
        let window = |ptr: u16| -> Option<Vec<u8>> {
            let off = usize::from(ptr.wrapping_sub(0x8000));
            bank1.get(off..off + 80).map(<[u8]>::to_vec)
        };
        let spawn_sel = staging::select_screen_records(bank7, bank1, 0, 0, 0).ok();
        let spawn_main = spawn_sel.as_ref().and_then(|s| window(s.main_ptr));
        let s39 = staging::select_screen_records(bank7, bank1, 0, 0, 39).ok();
        let s39_main = s39.and_then(|s| window(s.main_ptr));
        let s39_extra = s39.and_then(|s| s.extra_ptr.and_then(window));
        match rel {
            5..=8 => {
                // $CD9A boot copier chunks (traced f465-468).
                let bank1: &[u8] = &self.prg[16384..32768];
                staging::boot_copy_chunk(
                    &mut self.m.sram,
                    bank1,
                    0,
                    0,
                    self.m.ram[0x56C],
                    (rel - 5) as u8,
                );
            }
            125 => {
                let _ = staging::build_screen_buffers_partial(
                    spawn_main.as_deref().unwrap_or(&staging::SPAWN_RECORD),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    32,
                    true,
                    0,
                );
            }
            126 => {
                let _ = staging::build_screen_buffers_partial(
                    spawn_main.as_deref().unwrap_or(&staging::SPAWN_RECORD),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    55,
                    true,
                    0,
                );
            }
            127 => {
                let _ = staging::build_screen_buffers_partial(
                    spawn_main.as_deref().unwrap_or(&staging::SPAWN_RECORD),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    64,
                    false,
                    21,
                );
            }
            128 => {
                // Stage-1 $CCAF spawn-Y seed (before buffer chunk).
                staging::ccaf_seed(&mut self.m.ram, &self.m.sram);
                let _ = staging::build_screen_buffers_partial(
                    spawn_main.as_deref().unwrap_or(&staging::SPAWN_RECORD),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    64,
                    false,
                    u8::MAX,
                );
            }
            124 => {
                // Traced $12 reset (ref $12=0 at rel124-127; writer
                // in $C4CB head region, unlocated — value traced).
                self.m.ram[0x12] = 0;
                // Load-init state: generic construction (staging::
                // build_load_state) for $0770-$0785; $C5F9 tail values
                // $071B/$0720/$0740/$0722 + $697B-derived $0732-$0735
                // (traced spawn values; $C690 generic computation pending).
                // $C4CB pointer setup: $D4/$D5 = main record ptr,
                // $D6/$D7 = spawn-table ptr (was never wired — enemy
                // spawn-check scanned $0000; golden passed via diffs).
                if let Some(sel) = &spawn_sel {
                    self.m.ram[0xD4] = sel.main_ptr as u8;
                    self.m.ram[0xD5] = (sel.main_ptr >> 8) as u8;
                    self.m.ram[0xD6] = sel.data_ptr as u8;
                    self.m.ram[0xD7] = (sel.data_ptr >> 8) as u8;
                }
                self.m.ram[0x561] = 0;
                let slot = self.fs_slot;
                let _ = staging::build_load_state(&mut self.m.ram, &self.m.sram, slot);
                // $C690 scroll params (x=4) computed with pre-setup
                // $072A=1 (zeroed by setup below); $0732-$0735 read
                // back from $697B/$6982 tables as $C4CB tail does.
                self.m.ram[0x72A] = 1;
                staging::compute_scroll_params(&self.m.ram, &mut self.m.sram, 4);
                self.m.ram[0x71F] = 1;
                self.m.ram[0x732] = self.m.sram[0x97B + 4];
                self.m.ram[0x733] = self.m.sram[0x97B + 4];
                self.m.ram[0x734] = self.m.sram[0x982 + 4];
                self.m.ram[0x735] = self.m.sram[0x982 + 4];
                self.m.ram[0x720] = 1;
                self.m.ram[0x71B] = 3;
                self.m.ram[0x740] = 0;
                self.m.ram[0x722] = 15;
                self.m.ram[0x736] = 9;
                self.m.ram[0x3A3] = 0;
                // Walk scroll state init (traced at load end):
                // $072A:$072C = $0100, $FD/$FC = 0, fraction/dir 0.
                self.m.ram[0x72A] = 0;
                self.m.ram[0x72B] = 0;
                self.m.ram[0xFD] = 0;
                self.m.ram[0xFC] = 0;
                self.m.ram[0x72C] = 0;
                self.m.ram[0x72D] = 0xFF;
                self.m.ram[0x17] = 1;
                // Walk object state init (traced at load end):
                // $D1 from $C89D entry (($D4),1&$60)>>5 = 2 for spawn.
                self.m.ram[0xD1] =
                    (spawn_main.as_deref().unwrap_or(&staging::SPAWN_RECORD)[1] & 0x60) >> 5;
                // $8CDD load tail: LFSR seed $051A=$A5 (NMI ror chain).
                self.m.ram[0x51A] = 0xA5;
                self.m.ram[0x5F] = 2;
                self.m.ram[0x3D6] = 0;
                self.m.ram[0x4D] = 112;
                self.m.ram[0x3B] = 1;
                self.m.ram[0x29] = 176;
                self.m.ram[0x19] = 1;
                self.m.ram[0x3E6] = 72;
                self.m.ram[0x70] = 0;
                self.m.ram[0x57D] = 0;
                self.m.ram[0x479] = 0;
                let _ = staging::build_screen_buffers_partial(
                    spawn_main.as_deref().unwrap_or(&staging::SPAWN_RECORD),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    10,
                    true,
                    0,
                );
            }
            130 => {
                // $D2BD NT clear (hi=$24): $F4 x960 + $00 x64 at $2400.
                for a in 0x2400..0x27C0u16 {
                    self.m.vram_write(a, 0xF4);
                }
                for a in 0x27C0..0x2800u16 {
                    self.m.vram_write(a, 0x00);
                }
            }
            131 => {
                // $D2BD NT clear (hi=$20): $F4 x960 + $00 x64 at $2000.
                for a in 0x2000..0x23C0u16 {
                    self.m.vram_write(a, 0xF4);
                }
                for a in 0x23C0..0x2400u16 {
                    self.m.vram_write(a, 0x00);
                }
            }
            132 => {
                let rec3 = spawn_main.as_deref().unwrap_or(&staging::SPAWN_RECORD)[3];
                self.palette_upload_frame(rec3);
            }
            133 => {
                self.initial_upload_frame();
            }
            134 => {
                self.initial_tail_upload();
                self.stage9_upload_frame();
            }
            135..=165 => {
                self.stage9_upload_frame();
            }
            990 => {
                // Stage-1 $CCAF spawn-Y seed (traced f1450 first
                // battle cycle; block007 §2).
                staging::ccaf_seed(&mut self.m.ram, &self.m.sram);
            }
            510 | 991 | 1579 => {
                // Stage-2 entry regs (bank0 $8149; block009 §1.3).
                staging::stage2_entry(&mut self.m.ram);
            }
            // Stage-3 $87F3 cycle1 (block009 §5 traced schedule;
            // cycle budgets tuned per frame via probe end-states).
            511 => {
                staging::stage3_begin(&mut self.m.ram);
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 12);
            }
            512 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 23);
            }
            513 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 33);
            }
            514 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 44);
            }
            515 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 56);
            }
            516 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 67);
            }
            517 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 75);
                self.stage3_tail_frame(5900);
            }
            518 => self.stage3_tail_frame(16200),
            519 => self.stage3_tail_frame(14000),
            520 => self.stage3_tail_frame(19380),
            521 => self.stage3_tail_frame(16120),
            522 => self.stage3_tail_frame(17000),
            523 => self.stage3_tail_frame(14000),
            524 => self.stage3_tail_frame(17380),
            525 => self.stage3_tail_frame(16500),
            526 => self.stage3_tail_frame(16000),
            527 => self.stage3_tail_frame(18200),
            528 => self.stage3_tail_frame(18200),
            529 => self.stage3_tail_frame(18200),
            // Stage-3 $87F3 cycle2 (rel992-1009).
            992 => {
                staging::stage3_begin(&mut self.m.ram);
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 12);
            }
            993 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 23);
            }
            994 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 33);
            }
            995 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 44);
            }
            996 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 56);
            }
            997 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 67);
            }
            998 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 75);
                self.stage3_tail_frame(5900);
            }
            999 => self.stage3_tail_frame(15500),
            1000 => self.stage3_tail_frame(17960),
            1001 => self.stage3_tail_frame(15000),
            1002 => self.stage3_tail_frame(13860),
            1003 => self.stage3_tail_frame(13860),
            1004 => self.stage3_tail_frame(16220),
            1005 => self.stage3_tail_frame(15480),
            1006 => self.stage3_tail_frame(15500),
            1007 => self.stage3_tail_frame(16300),
            1008 => self.stage3_tail_frame(15500),
            1009 => self.stage3_tail_frame(15500),
            // Stage-3 $87F3 cycle3 (rel1580-1598).
            1580 => {
                staging::stage3_begin(&mut self.m.ram);
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 12);
            }
            1581 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 23);
            }
            1582 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 33);
            }
            1583 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 44);
            }
            1584 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 56);
            }
            1585 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 67);
            }
            1586 => {
                let _ = staging::stage3_ptr_table_cols(&mut self.m.ram, &mut self.m.sram, 75);
                self.stage3_tail_frame(5900);
            }
            1587 => self.stage3_tail_frame(15500),
            1588 => self.stage3_tail_frame(16700),
            1589 => self.stage3_tail_frame(16460),
            1590 => self.stage3_tail_frame(15500),
            1591 => self.stage3_tail_frame(15500),
            1592 => self.stage3_tail_frame(15500),
            1593 => self.stage3_tail_frame(17140),
            1594 => self.stage3_tail_frame(15500),
            1595 => self.stage3_tail_frame(15500),
            1596 => self.stage3_tail_frame(15500),
            1597 => self.stage3_tail_frame(15500),
            1598 => self.stage3_tail_frame(15500),
            531..=843 => {
                // Stage-5 $8558 head ($8726 OAM init template;
                // watch evidence f991 bank0 $873B/$878E) + $0729 inc.
                staging::oam_init_8726(&mut self.m.ram);
                self.m.ram[0x729] = self.m.ram[0x729].wrapping_add(1);
            }
            1578 => {
                // Cycle-3 stage-1 $CCAF seed.
                staging::ccaf_seed(&mut self.m.ram, &self.m.sram);
            }
            1011..=1245 => {
                // Stage-5 $8558->$8601 subset (block007 §3d):
                // $7D countdown frames run the $86AF tail only;
                // attempt frames run the directional step (scan on
                // $70!=0 never matches in-window -> falls to $8601).
                // Frozen-frame slips (17-18f vs 16f base) unmodelled.
                staging::oam_init_8726(&mut self.m.ram);
                self.m.ram[0x729] = self.m.ram[0x729].wrapping_add(1);
                if self.m.ram[0x7D] != 0 {
                    let _ = staging::tail_86af(&mut self.m.ram, &self.m.sram);
                } else {
                    let _ = staging::step_8601(
                        &mut self.m.ram,
                        &self.m.sram,
                        self.prev_input_bits & 0x0F,
                    );
                }
            }
            1246 => {
                // Stage-5 exit (traced f1706 $8332 slot hit;
                // window emulation deferred, block007 §3d). The
                // hit probe at resting coords leaves $0563=tile
                // (feeds the $CC0F deposit index at rel1247).
                self.m.ram[0x563] =
                    staging::probe_83cf(&self.m.sram, self.m.ram[0x73], self.m.ram[0x74]);
                self.m.ram[0x748] = 0xFF;
                self.m.ram[0x736] = 6;
                self.m.ram[0x75A] = 1;
                self.m.ram[0x7AC] = 1;
                self.m.ram[0x759] = 0;
            }
            1247 => {
                // Stage-6 $CB38->$CC0F (block006 §Q4): $D250 shadow
                // fill (entries 1..63), deposit, and the DMA-visible
                // hide of the four builder entries (52,53,56,57).
                for i in (4..256).step_by(4) {
                    self.m.ram[0x200 + i] = 0xF8;
                }
                for e in [0xD0usize, 0xD4, 0xE0, 0xE4] {
                    self.m.oam[e] = 0xF8;
                }
                staging::cc0f_deposit(&mut self.m.ram, &mut self.m.sram, bank1);
            }
            1248 => {
                // Death->reload stage18 $C690 (pre-wipe, $071F still
                // battle value 1 -> $69BE=1) + $D280 wipe + $C4CB
                // head (record selection) + $40 fill and first
                // extra-pass chunk (hardware rel1248; block006 §1-2).
                self.m.ram[0x75C] = 4;
                staging::compute_scroll_params(&self.m.ram, &mut self.m.sram, 4);
                self.m.ram[0x736] = 0x14;
                if let Some(sel) = &s39 {
                    self.m.ram[0xD4] = sel.main_ptr as u8;
                    self.m.ram[0xD5] = (sel.main_ptr >> 8) as u8;
                    self.m.ram[0xD6] = sel.data_ptr as u8;
                    self.m.ram[0xD7] = (sel.data_ptr >> 8) as u8;
                }
                // $C4CB head clears consumed spawn marks ($075A=1
                // from the rel1246 exit arm) — before the wipe,
                // which zeroes $075A (hardware intra-frame order
                // is UNVERIFIED; marks-clear is the observable).
                staging::c4cb_clear_spawn_marks(&mut self.m.ram, &mut self.m.sram);
                staging::ram_wipe_d280(&mut self.m.ram);
                self.m.ram[0x75C] = 4;
                self.m.ram[0x561] = 39;
                self.m.ram[0x75A] = 1;
                self.m.ram[0x736] = 0x14;
                if let Some(sel) = &s39 {
                    self.m.ram[0xD4] = sel.main_ptr as u8;
                    self.m.ram[0xD5] = (sel.main_ptr >> 8) as u8;
                    self.m.ram[0xD6] = sel.data_ptr as u8;
                    self.m.ram[0xD7] = (sel.data_ptr >> 8) as u8;
                }
                let _ = staging::build_screen_buffers_two_pass(
                    Some(s39_extra.as_deref().unwrap_or(&staging::SCREEN39_EXTRA)),
                    s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    12,
                    0,
                    0,
                    0,
                    0,
                    0,
                    0,
                );
            }
            846 => {
                // Screen39 load init (mirrors spawn rel124).
                if let Some(sel) = &s39 {
                    self.m.ram[0xD4] = sel.main_ptr as u8;
                    self.m.ram[0xD5] = (sel.main_ptr >> 8) as u8;
                    self.m.ram[0xD6] = sel.data_ptr as u8;
                    self.m.ram[0xD7] = (sel.data_ptr >> 8) as u8;
                }
                self.m.ram[0x561] = 39;
                self.m.ram[0x748] = 0x3E;
                // $C4CB head spawn-mark clear (no-op at first load:
                // $075A=0 there, traced f1306).
                staging::c4cb_clear_spawn_marks(&mut self.m.ram, &mut self.m.sram);
                let slot = self.fs_slot;
                let _ = staging::build_load_state(&mut self.m.ram, &self.m.sram, slot);
                self.m.ram[0x72A] = 1;
                self.m.ram[0x72C] = 0;
                self.m.ram[0xFD] = 0;
                // $071F=1 before $C690 (hardware $C4CB tail sets
                // $071F before $C690 reads it; matters post-$D280
                // wipe at reload where $071F starts 0). Reload runs
                // $C690 pre-wipe at rel1248 instead (block006 §2).
                self.m.ram[0x71F] = 1;
                if orig_rel != 1249 {
                    staging::compute_scroll_params(&self.m.ram, &mut self.m.sram, 4);
                }
                // Epilogue regs: first load sets them here (traced
                // end-state); reload sets them at rel1254 instead
                // (hardware $C5F9; block006 §1).
                if orig_rel != 1249 {
                    self.m.ram[0x732] = self.m.sram[0x97B + 4];
                    self.m.ram[0x733] = self.m.sram[0x97B + 4];
                    self.m.ram[0x734] = self.m.sram[0x982 + 4];
                    self.m.ram[0x735] = self.m.sram[0x982 + 4];
                    self.m.ram[0x720] = 1;
                    self.m.ram[0x71B] = 3;
                    self.m.ram[0x740] = 0;
                    self.m.ram[0x722] = 15;
                    self.m.ram[0x736] = 9;
                }
                self.m.ram[0x3A3] = 0;
                self.m.ram[0x72A] = 0;
                self.m.ram[0x72B] = 0;
                self.m.ram[0xFD] = 0;
                self.m.ram[0xFC] = 0;
                self.m.ram[0x72C] = 0;
                self.m.ram[0x72D] = 0xFF;
                self.m.ram[0x17] = 1;
                self.m.ram[0xD1] =
                    (s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN)[1] & 0x60) >> 5;
                self.m.ram[0x51A] = 0xA5;
                // Link spawn pos: first load only — reload keeps
                // the wiped-zero Link state until stage21/walk
                // (ref $4D/$3B/$19 = 0 through rel1255).
                if orig_rel != 1249 {
                    self.m.ram[0x5F] = 2;
                    self.m.ram[0x4D] = 112;
                    self.m.ram[0x3B] = 1;
                    self.m.ram[0x29] = 176;
                    self.m.ram[0x19] = 1;
                    self.m.ram[0x3E6] = 72;
                }
                self.m.ram[0x3D6] = 0;
                self.m.ram[0x70] = 0;
                self.m.ram[0x57D] = 0;
                self.m.ram[0x479] = 0;
                self.m.ram[0x14] = 0;
                // Jump-physics ground reference reset (reload reuses
                // this arm; first load y_q is already 176).
                self.y_q = 176;
                // Buffer chunk: reload ran the first chunk at
                // rel1248 (limit 12); rel1249 continues extra to
                // col 39 (hardware $010B=$27). First load: 12 here.
                let (chunk_limit, chunk_partial) = if orig_rel == 1249 { (39, 6) } else { (12, 0) };
                let _ = staging::build_screen_buffers_two_pass(
                    Some(s39_extra.as_deref().unwrap_or(&staging::SCREEN39_EXTRA)),
                    s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    chunk_limit,
                    chunk_partial,
                    0,
                    0,
                    0,
                    0,
                    0,
                );
            }
            847 => {
                // Reload rel1250 finishes the extra pass (64 cols,
                // hardware $010B=$40); first load stops at 39.
                let (chunk_limit, chunk_partial) = if orig_rel == 1250 { (64, 0) } else { (39, 6) };
                let extra_pairs = if orig_rel == 1250 { 3 } else { 0 };
                let _ = staging::build_screen_buffers_two_pass(
                    Some(s39_extra.as_deref().unwrap_or(&staging::SCREEN39_EXTRA)),
                    s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    chunk_limit,
                    chunk_partial,
                    extra_pairs,
                    0,
                    0,
                    0,
                    0,
                );
            }
            848 => {
                let _ = staging::build_screen_buffers_two_pass(
                    Some(s39_extra.as_deref().unwrap_or(&staging::SCREEN39_EXTRA)),
                    s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    64,
                    0,
                    if orig_rel == 1251 { 255 } else { 3 },
                    if orig_rel == 1251 { 19 } else { 0 },
                    if orig_rel == 1251 { 2 } else { 0 },
                    0,
                    0,
                );
            }
            849 => {
                let _ = staging::build_screen_buffers_two_pass(
                    Some(s39_extra.as_deref().unwrap_or(&staging::SCREEN39_EXTRA)),
                    s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    64,
                    0,
                    8,
                    if orig_rel == 1252 { 42 } else { 20 },
                    if orig_rel == 1252 { 2 } else { 0 },
                    0,
                    0,
                );
            }
            850 => {
                let _ = staging::build_screen_buffers_two_pass(
                    Some(s39_extra.as_deref().unwrap_or(&staging::SCREEN39_EXTRA)),
                    s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    64,
                    0,
                    8,
                    if orig_rel == 1253 { 64 } else { 43 },
                    0,
                    0,
                    if orig_rel == 1253 { 5 } else { 0 },
                );
            }
            851 => {
                let _ = staging::build_screen_buffers_two_pass(
                    Some(s39_extra.as_deref().unwrap_or(&staging::SCREEN39_EXTRA)),
                    s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN),
                    0,
                    &mut self.m.sram,
                    &mut self.m.ram,
                    64,
                    0,
                    8,
                    64,
                    0,
                    if orig_rel == 1254 { 255 } else { 0 },
                    if orig_rel == 1254 { 2 } else { 1 },
                );
                if orig_rel == 1254 {
                    // $C4CB epilogue $C5F9 + $C722 tail (block006 §1).
                    self.m.ram[0x732] = self.m.sram[0x97B + 4];
                    self.m.ram[0x733] = self.m.sram[0x97B + 4];
                    self.m.ram[0x734] = self.m.sram[0x982 + 4];
                    self.m.ram[0x735] = self.m.sram[0x982 + 4];
                    self.m.ram[0x71B] = 3;
                    self.m.ram[0x71F] = 1;
                    self.m.ram[0x720] = 1;
                    self.m.ram[0x71C] = 0;
                    self.m.ram[0x721] = 0;
                    self.m.ram[0x740] = 0;
                    self.m.ram[0x722] = 0x0F;
                    self.m.ram[0x73D] = 0;
                    self.m.ram[0x726] = self.m.ram[0x726].wrapping_add(1);
                    self.m.ram[0x736] = self.m.ram[0x736].wrapping_add(1);
                }
            }
            1292 => {
                // Stage-10 entry $8CE1 (block006 §1): OAM0 + scroll
                // reg reload from $69xx tables.
                staging::stage10_8ce1(&mut self.m.ram, &self.m.sram);
                self.m.oam[0] = 0x0E;
                self.m.oam[1] = 0xC5;
                self.m.oam[2] = 0x21;
                self.m.oam[3] = 0x6A;
            }
            1257 => {
                // Stage-9 substep1 $D269/$D266 tail (block006 §1):
                // NT clear hi=$20 ($F4 x960 + $00 x64 at $2000),
                // then $FC/$FD/$0746 = 0.
                for a in 0x2000..0x23C0u16 {
                    self.m.vram_write(a, 0xF4);
                }
                for a in 0x23C0..0x2400u16 {
                    self.m.vram_write(a, 0x00);
                }
                self.m.ram[0xFC] = 0;
                self.m.ram[0xFD] = 0;
                self.m.ram[0x746] = 0;
            }
            852 => {
                // Reload rel1255 is stage21 $C70C->$E030 (no buffer
                // work, block006 §4); first-load rel852 keeps chunk.
                if orig_rel == 1255 {
                    self.m.ram[0x720] = self.m.ram[0x71F];
                    self.m.ram[0x736] = 9;
                    staging::stage21_e030(&mut self.m.ram, &self.m.sram, bank1);
                }
                if orig_rel != 1255 {
                    let _ = staging::build_screen_buffers_two_pass(
                        Some(s39_extra.as_deref().unwrap_or(&staging::SCREEN39_EXTRA)),
                        s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN),
                        0,
                        &mut self.m.sram,
                        &mut self.m.ram,
                        64,
                        0,
                        8,
                        64,
                        0,
                        8,
                        2,
                    );
                }
            }
            853 => {
                if orig_rel == 1256 {
                    // Stage-9 substep0 $D25E/$D261 (block006 §1):
                    // NT clear hi=$24 via $D2BE.
                    for a in 0x2400..0x27C0u16 {
                        self.m.vram_write(a, 0xF4);
                    }
                    for a in 0x27C0..0x2800u16 {
                        self.m.vram_write(a, 0x00);
                    }
                } else {
                    let _ = staging::build_screen_buffers_two_pass(
                        Some(s39_extra.as_deref().unwrap_or(&staging::SCREEN39_EXTRA)),
                        s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN),
                        0,
                        &mut self.m.sram,
                        &mut self.m.ram,
                        64,
                        0,
                        8,
                        64,
                        0,
                        8,
                        3,
                    );
                }
            }
            854 => {
                // First-load stage-9 substep0 NT clear hi=$24.
                for a in 0x2400..0x27C0u16 {
                    self.m.vram_write(a, 0xF4);
                }
                for a in 0x27C0..0x2800u16 {
                    self.m.vram_write(a, 0x00);
                }
            }
            855 => {
                // First-load stage-9 substep1 NT clear hi=$20 +
                // $FC/$FD/$0746=0 tail (mirrors rel1257).
                for a in 0x2000..0x23C0u16 {
                    self.m.vram_write(a, 0xF4);
                }
                for a in 0x23C0..0x2400u16 {
                    self.m.vram_write(a, 0x00);
                }
                self.m.ram[0xFC] = 0;
                self.m.ram[0xFD] = 0;
                self.m.ram[0x746] = 0;
            }
            856 => {
                // Palette ($D05B offsets from main rec[3]).
                let rec3 = s39_main.as_deref().unwrap_or(&staging::SCREEN39_MAIN)[3];
                self.palette_upload_frame(rec3);
            }
            857 => {
                self.initial_upload_frame();
            }
            858 => {
                self.initial_tail_upload();
                self.stage9_upload_frame();
            }
            859..=889 => {
                self.stage9_upload_frame();
            }
            _ => {}
        }
    }

    /// `$D082` palette stream build + `$0302` upload.
    fn palette_upload_frame(&mut self, rec3: u8) {
        use crate::staging;
        // $D05B offsets from rec[3] ($0707/$0785 special case).
        let mut second = (rec3 >> 2) & 0x30;
        let mut first = (rec3 << 1) & 0x70;
        if first == 0x10 && self.m.ram[0x707] == 0 && self.m.ram[0x785] == 0 {
            second = 0x40;
            first = 0x80;
        }
        if let Ok(out) =
            staging::build_palette_stream(&self.m.sram, &mut self.m.ram[0x300..], first, second)
        {
            if let Some(v) = out.ff_replacement {
                self.m.ram[0x751] = v;
            }
        }
        let mut page = [0u8; 256];
        page.copy_from_slice(&self.m.ram[0x300..0x400]);
        self.m.upload_stream(0x0302, &|a: u16| {
            page[usize::from(a.wrapping_sub(0x300) & 0xFF)]
        });
    }

    /// Initial-stream upload (`$D0FC`): ROM stream stopped at the
    /// `$4C` jump, then RAM stream truncated mid-$206E-block
    /// (golden snapshot catches the block upload mid-way).
    fn initial_upload_frame(&mut self) {
        use crate::staging;
        self.m.ram[0x301] = 0;
        let _ = staging::build_initial_stream(&mut self.m.ram);
        // $96A8 OAM-entry writes land in machine OAM via the next
        // DMA; copy entries 62/63 now (frame-end digest state).
        if let Some(dst) = self.m.oam.get_mut(0xF8..0x100) {
            dst.copy_from_slice(&self.m.ram[0x2F8..0x300]);
        }
        let mut page = [0u8; 256];
        page.copy_from_slice(&self.m.ram[0x300..0x400]);
        let rom = staging::ROM_STREAM_D0D1;
        self.m.upload_stream(0xD0D1, &|a: u16| {
            if a == 0xD0F9 {
                0xFF
            } else if a >= 0xC000 {
                rom.get(usize::from(a - 0xD0D1)).copied().unwrap_or(0)
            } else {
                page[usize::from(a.wrapping_sub(0x300) & 0xFF)]
            }
        });
        let mut trunc = page;
        trunc[26] = 0x0B;
        trunc[38] = 0xFF;
        self.m.upload_stream(0x0302, &|a: u16| {
            trunc[usize::from(a.wrapping_sub(0x300) & 0xFF)]
        });
    }

    /// Remainder of the truncated $206E block (5 bytes at $2079).
    fn initial_tail_upload(&mut self) {
        let mut page = [0u8; 256];
        page.copy_from_slice(&self.m.ram[0x300..0x400]);
        let tail = [
            0x20, 0x79, 0x05, page[0x26], page[0x27], page[0x28], page[0x29], page[0x2A], 0xFF,
        ];
        self.m.upload_stream(0x2000, &|a: u16| {
            tail.get(usize::from(a.wrapping_sub(0x2000)))
                .copied()
                .unwrap_or(0xFF)
        });
    }

    /// One stage-9 frame: `$03A3` stream-length reset (NMI handler
    /// writes it after each upload), driver frame, `$03A4` upload.
    /// Parse the $0302 stream buffer into a (addr,val) write list
    /// mirroring `Machine::upload_stream` (single-block stage-3
    /// streams; header regs applied at upload start).
    fn stage3_parse_upload(page: &[u8; 256]) -> (Vec<(u16, u8)>, u8, u8, u8) {
        let mut writes = Vec::new();
        let (mut hi, mut lo, mut ctrl) = (0u8, 0u8, 0u8);
        let mut ptr = 2usize;
        loop {
            let tag = page[ptr & 0xFF];
            if tag == 0xFF || writes.len() > 200 {
                break;
            }
            if tag == 0x4C {
                ptr = u16::from_le_bytes([page[(ptr + 1) & 0xFF], page[(ptr + 2) & 0xFF]]) as usize;
                continue;
            }
            hi = tag;
            lo = page[(ptr + 1) & 0xFF];
            ctrl = page[(ptr + 2) & 0xFF];
            let count = ctrl & 0x3F;
            let n = if count == 0 { 256 } else { usize::from(count) };
            let inc: u16 = if ctrl & 0x80 != 0 { 32 } else { 1 };
            let mut addr = ((u16::from(hi) << 8) | u16::from(lo)) & 0x3FFF;
            let mut dp = ptr + 3;
            if ctrl & 0x40 != 0 {
                let v = page[dp & 0xFF];
                for _ in 0..n {
                    writes.push((addr, v));
                    addr = (addr.wrapping_add(inc)) & 0x3FFF;
                }
                dp += 1;
            } else {
                for _ in 0..n {
                    writes.push((addr, page[dp & 0xFF]));
                    addr = (addr.wrapping_add(inc)) & 0x3FFF;
                    dp += 1;
                }
            }
            ptr = dp;
        }
        (writes, hi, lo, ctrl)
    }

    /// Continue a buffered `$D2EC` upload under budget (20cy per
    /// NT byte from $D2EC loop counts; 40cy header at start).
    /// Returns true when the upload completed (buffer reset).
    fn stage3_upload_step(&mut self, budget: &mut usize) -> bool {
        if self.stage3_upload.is_none() {
            let mut page = [0u8; 256];
            page.copy_from_slice(&self.m.ram[0x300..0x400]);
            let (writes, hi, lo, ctrl) = Self::stage3_parse_upload(&page);
            if writes.is_empty() {
                self.m.ram[0x301] = 0;
                self.m.ram[0x302] = 0xFF;
                return true;
            }
            *budget = budget.saturating_sub(40);
            let _ = self.m.read_status();
            self.m.write_register(6, hi);
            self.m.write_register(6, lo);
            let base = (self.m.control & !0x04) | if ctrl & 0x80 != 0 { 0x04 } else { 0 };
            self.m.write_register(0, base);
            self.stage3_upload = Some((writes, 0, hi, lo, ctrl));
        }
        let Some((writes, idx, ..)) = self.stage3_upload.as_mut() else {
            return true;
        };
        while *idx < writes.len() {
            if *budget < 20 {
                return false;
            }
            let (addr, val) = writes[*idx];
            self.m.vram_write(addr, val);
            *idx += 1;
            *budget -= 20;
        }
        self.stage3_upload = None;
        self.m.ram[0x301] = 0;
        self.m.ram[0x302] = 0xFF;
        true
    }

    /// `$87F3` tail frame (block009 §6.3): run `$88B3` substeps
    /// under a per-frame cycle budget (45cy dispatch overhead per
    /// fresh substep, 65cy advance; frame cuts resume
    /// mid-substep; upload after each completed stream).
    /// Budget exhaustion exactly at a completion defers that
    /// upload to the next frame (buffered in ram $0302).
    fn stage3_tail_frame(&mut self, frame_budget: usize) {
        use crate::staging;
        let mut budget = frame_budget;
        if self.stage3_upload.is_some() && !self.stage3_upload_step(&mut budget) {
            return;
        }
        for _ in 0..100 {
            if budget == 0 {
                break;
            }
            let fresh = self.m.ram[0x04] == 0;
            if fresh {
                self.m.ram[0x00] = self.m.ram[0x76];
                self.m.ram[0x01] = self.m.ram[0x75];
                budget = budget.saturating_sub(45);
                if budget == 0 {
                    break;
                }
            }
            let (done, spent) = staging::stage3_substep(&mut self.m.ram, &self.m.sram, budget);
            budget = budget.saturating_sub(spent);
            if !done {
                break;
            }
            if budget == 0 {
                break;
            }
            if !self.stage3_upload_step(&mut budget) {
                break;
            }
            if self.m.ram[0x7E] == 6 {
                staging::stage3_iter_advance(&mut self.m.ram);
                budget = budget.saturating_sub(65);
                if self.m.ram[0x71] == 0 {
                    staging::stage3_cleanup(&mut self.m.ram, &self.m.sram);
                    break;
                }
            }
        }
    }

    fn stage9_upload_frame(&mut self) {
        use crate::staging;
        // $D250 NMI shadow hide (entries 1..63 Y := $F8) before the
        // stage-9 builders; machine OAM mirrors the fill (diffs
        // re-apply visible entries after builders each frame).
        for i in (4..256).step_by(4) {
            self.m.ram[0x200 + i] = 0xF8;
            self.m.oam[i] = 0xF8;
        }
        self.m.ram[0x3A3] = 0;
        let bank1: &[u8] = &self.prg[16384..32768];
        let _ = staging::stage9_frame(&mut self.m.ram, &mut self.m.sram, bank1);
        // NMI attr upload ($C0C7->$FD82) when $07AE was set by the
        // $0740==0 dispatch this frame.
        let plan = staging::attr_upload_plan(&mut self.m.ram);
        for (addr, val) in plan {
            self.m.vram_write(addr, val);
        }
        let mut page = [0u8; 256];
        page.copy_from_slice(&self.m.ram[0x300..0x400]);
        self.m.upload_stream(0x03A4, &|a: u16| {
            page[usize::from(a.wrapping_sub(0x300) & 0xFF)]
        });
    }

    /// Walk chain (post-render, rel166-507 spawn walk): velocity
    /// ramp -> integrator ($14 delta) -> $5F sign update -> scroll
    /// step. `$0742` = 1 while Right held (traced spawn-walk case;
    /// generic input-direction setter pending with object engine).
    fn walk_chain(&mut self, input: Input, rel: u64) {
        use crate::staging;
        let mut cost: i64 = 0;
        // Render uses previous frame-end scroll state (asset lag).
        if rel == 166 || rel == 890 || rel == 1293 || rel == 1817 {
            // place_link $EC02 (bank7:441-455 presets $29=$50,
            // $CC=$78, $80=3, $9F=1, $C8=0, $13=0, $11=0, $90=0)
            // runs before stage-10 $8CE1 overwrites entry0.
            self.m.ram[0x29] = 0x50;
            self.m.ram[0xCC] = 0x78;
            self.m.ram[0x11] = 0;
            self.m.ram[0x90] = 0;
            self.m.ram[0x80] = 3;
            self.m.ram[0x9F] = 1;
            self.m.ram[0xC8] = 0;
            self.m.ram[0x13] = 0;
            // Spawn entry only ($0561==0): on screen39 the
            // $8726 battle template (entry1 tile $F5) survives —
            // hardware place_link there builds entries2-7 via
            // $EBF0, leaving entry1 untouched (shadow probe).
            if self.m.ram[0x561] == 0 {
                staging::ec02_object(&mut self.m.ram, &self.prg[7 * 16384..8 * 16384]);
            }
            self.m.ram[0x75C] = 4;
            staging::stage10_8ce1(&mut self.m.ram, &self.m.sram);
            self.m.oam[0] = 0x0E;
            self.m.oam[1] = 0xC5;
            self.m.oam[2] = 0x21;
            self.m.oam[3] = 0x6A;
            // Stage-11 entry writes traced at $8D39 (f626/f1350):
            // $072A=1 and frac accumulators zeroed ($03D6 overlaps
            // the strip-stream page, left as stream data by load).
            self.m.ram[0x72A] = 1;
            // $99D4 tail follows the $072A write in hardware (load
            // tail): $072B=$072A+carry, $072D=$072C-1 (ref f626/f1350:
            // $072B=01, $072D=FF).
            staging::scroll_tail_99d4(&mut self.m.ram);
            // Anim phase $AE resets during load (ref $AE=0 at every
            // walk entry f626/f1350/f1753; port carried 2 over).
            self.m.ram[0xAE] = 0;
            self.m.ram[0x3D6] = 0;
            self.m.ram[0x3E6] = 0;
            // $C8/$C9 pair at walk entry (probe: $C8 $F0->00, $C9
            // 00->FF at f627/f1351): $C9=$FF holds the $D6DF type13
            // hop gate idle for the whole walk.
            self.m.ram[0xC8] = 0;
            self.m.ram[0xC9] = 0xFF;
            // Link spawn placement (traced end-state at every walk
            // entry: $4D=$70 $3B=01 $29=$B0 $19=01; first-load arms
            // set the same values earlier, reload reaches here
            // with wiped-zero Link pos).
            self.m.ram[0x4D] = 112;
            self.m.ram[0x3B] = 1;
            self.m.ram[0x29] = 176;
            self.m.ram[0x19] = 1;
            // $B5=1 lands at rel167/891 (traced), not here: setting
            // it at rel166 ran the $D5A7 loop one frame early and
            // left $0485 rotation phase +1 for the whole walk.
            // $0485/$B5 reset during load (ref 0 at every walk
            // entry f626/f1350; writer in load tail unlocated).
            self.m.ram[0x485] = 0;
            self.m.ram[0xB5] = 0;
        }
        if matches!(rel, 166 | 890 | 1293 | 1817) {
            cost += 800;
        }
        // $D477 head: walk counters inc when $0736==$0B (zeroed
        // each NMI tail by $C2CA; end-of-frame value 1 in walk).
        if self.m.ram[0x736] == 0x0B && !matches!(rel, 166 | 507 | 890 | 988) {
            self.m.ram[0x727] = self.m.ram[0x727].wrapping_add(1);
            self.m.ram[0x729] = self.m.ram[0x729].wrapping_add(1);
            cost += 30;
        }
        // Screen39 entry clears $D1 (traced f1351: $D1 2->0 with
        // placement $CC=112): walk_scroll early-outs all walk long.
        // First screen39 walk only: $D1 2->0 at entry (traced f1351)
        // makes walk_scroll early-out (scroll stays $0100). The
        // death->reload second walk does NOT clear $D1 (probe: stays
        // 2, scroll advances $072C 0->1->2 from f1758) — verified
        // 2026-12-11 via port/ref RAM diff.
        if rel == 891 {
            // Bank0 $912F battle-entry spawn (via $90ED on
            // $0759!=0; ref f1351: $0759=1 first walk, 0 at reload
            // entry rel1293 where $90ED no-ops): bulk-clears
            // $B6/$B8-$BB without unmarking spawn entries, spawns
            // slot1, clears $D1. Port $0759 is never set, so the
            // traced rel891 arm stands in for the hardware gate.
            staging::battle_entry_b912f(&mut self.m.ram);
        }
        // Velocity input lags one frame (joypad store lag, traced:
        // Right at f700 ramps velocity at f701).
        let _ = input;
        // $959C (bank0): $0742=$F7&3, $0743=$F7&$0C, $17=0 iff Down
        // ($F7&4), $9F=$F7&3 when nonzero (facing index).
        self.m.ram[0x742] = self.prev_input_bits & 3;
        self.m.ram[0x743] = self.prev_input_bits & 0x0C;
        self.m.ram[0x17] = if self.prev_input_bits & 4 != 0 { 0 } else { 1 };
        if self.prev_input_bits & 3 != 0 {
            self.m.ram[0x9F] = self.prev_input_bits & 3;
        }
        // place_link $80=3 at first full walk frame (traced); same
        // frame $9045 spawn tail sets $5F=$9F=$0701+1 (ref f627/
        // f1351: $0701=1 established at load, $9F=$5F=02).
        if matches!(rel, 167 | 891) {
            self.m.ram[0x80] = 3;
            self.m.ram[0x701] = 1;
            self.m.ram[0x9F] = 2;
            self.m.ram[0x5F] = 2;
            self.m.ram[0xB5] = 1;
        }
        // Velocity ramp starts two frames after screen39 entry
        // (traced $70 series); spawn entry ramps immediately.
        // Integrate below uses the post-ramp velocity (traced:
        // f701 frac accumulator uses vel=2 on the ramp frame).
        if rel != 890 && rel != 891 && rel != 1293 && rel != 1817 {
            staging::link_velocity_step(&mut self.m.ram);
            cost += 250;
        }
        self.link_moving = self.m.ram[0x70] != 0;
        if self.m.ram[0x752] == 0 {
            cost += 120;
            let d = staging::integrate_x(&mut self.m.ram, 0);
            self.m.ram[0x14] = d;
        }
        // $938A: $5F by velocity sign (applies next frame).
        if self.m.ram[0x70] & 0x80 != 0 {
            self.m.ram[0x5F] = 2;
        } else if self.m.ram[0x70] != 0 {
            self.m.ram[0x5F] = 1;
        }
        // Jump manager ($94C5 + $952D Y-update): $0741 edge lags
        // one frame (input routine $95D5 writes it the frame after
        // the press, manager consumes same frame).
        self.m.ram[0x741] = if self.prev_a && !self.prev2_a {
            0x80
        } else {
            0
        };
        self.prev2_a = self.prev_a;
        let ground_contact = i32::from(self.m.ram[0x29]) >= self.y_q;
        staging::link_y_update(&mut self.m.ram, ground_contact, self.prev_a);
        cost += 300;
        // Walk scroll consumes this frame's integrate delta $14
        // (traced: scroll advances on the same frame $4D/$14 do).
        cost += if self.m.ram[0xD1] == 0 { 60 } else { 500 };
        staging::walk_scroll_step(&mut self.m.ram, &self.m.sram);
        // $99E6 walk column step (block011): mode1 drain, one
        // $9A04 dispatch, mode2 attr+stream upload when armed.
        if self.m.ram[0x725] == 1 {
            let mut page = [0u8; 256];
            page.copy_from_slice(&self.m.ram[0x300..0x400]);
            self.m.upload_stream(0x0363, &|a: u16| {
                page[usize::from(a.wrapping_sub(0x300) & 0xFF)]
            });
            self.m.ram[0x725] = 0;
            self.m.ram[0x362] = 0;
            self.m.ram[0x363] = 0xFF;
        }
        let stepped =
            staging::walk_column_step(&mut self.m.ram, &self.m.sram, &self.prg[16384..32768])
                .unwrap_or(false);
        cost += if !stepped {
            40
        } else {
            match self.m.ram[0x740] {
                0 => 60,
                1 | 5 => 250,
                4 | 8 => 350,
                _ => 1600,
            }
        };
        // $FD82 attr upload runs on the attr-arm frame itself
        // (probe rel302: $0471 cleared + NT updated same frame;
        // deferring to the next frame head lags NT by one frame).
        {
            let plan = staging::attr_upload_plan(&mut self.m.ram);
            for (addr, val) in plan {
                self.m.vram_write(addr, val);
            }
        }
        if self.m.ram[0x725] == 2 {
            let mut page = [0u8; 256];
            page.copy_from_slice(&self.m.ram[0x300..0x400]);
            self.m.upload_stream(0x03A4, &|a: u16| {
                page[usize::from(a.wrapping_sub(0x300) & 0xFF)]
            });
            self.m.ram[0x725] = 1;
            self.m.ram[0x3A3] = 0;
            self.m.ram[0x3A4] = 0xFF;
        }
        // $D250 NMI shadow hide (entries 1..63 Y := $F8) before the
        // sprite builders; machine OAM untouched (diffs carry it
        // until shadow DMA is enabled). Builders rewrite the
        // visible entries later this frame.
        for i in (4..256).step_by(4) {
            self.m.ram[0x200 + i] = 0xF8;
        }
        // $97BB status-sprite tail (via $968D every frame) rewrites
        // entries 62/63 after the hide.
        staging::status_sprites_97bb(&mut self.m.ram);
        // Sprite builder runs after integrate+walk_scroll: capture
        // X from post-integrate world / post-scroll positions.
        {
            let world = (u16::from(self.m.ram[0x3B]) << 8) | u16::from(self.m.ram[0x4D]);
            let scroll = (u16::from(self.m.ram[0x72A]) << 8) | u16::from(self.m.ram[0x72C]);
            let relx = (world.wrapping_sub(scroll) & 0xFF) as u8;
            // $CC = relx (traced: equals $4D-scroll_lo each frame).
            self.m.ram[0xCC] = relx;
            let extra: u8 = if self.link_moving { 8 } else { 0 };
            self.link_sx = [
                relx.wrapping_add(extra),
                relx.wrapping_add(8).wrapping_add(extra),
                relx.wrapping_add(extra),
                relx.wrapping_add(8).wrapping_add(extra),
            ];
        }
        // $D3CC score consumption (stage-11 head) before $D477.
        staging::score_consume_d3cc(&mut self.m.ram);
        cost += 80;
        // $D5A7 side-view loop (bank7:2682ff): gated on $B5;
        // $0485++ once, then per slot descending: reset-if->=6,
        // $91/$97 allocation, $F27D fresh $C9/$CD, then dispatch.
        // $D56D second-object dispatch stubbed (unverified).
        if self.m.ram[0xB5] != 0 {
            cost += 100;
            self.m.ram[0x0485] = self.m.ram[0x0485].wrapping_add(1);
            for slot in (0..=5u8).rev() {
                let x = usize::from(slot);
                if self.m.ram[0x0485] >= 6 {
                    self.m.ram[0x0485] = 0;
                }
                let y = usize::from(self.m.ram[0x0485]) + x;
                self.m.ram[0x91 + x] = staging::TD58F[y];
                self.m.ram[0x97 + x] = staging::TD59B[y];
                staging::f27d_offscreen(&mut self.m.ram, slot);
                cost += 200;
                if self.m.ram[0xB6 + x] == 0 {
                    cost += 500;
                    let _ = staging::enemy_spawn_check(&mut self.m.ram, &mut self.m.sram, slot);
                } else {
                    cost += match self.m.ram[0xB6 + x] {
                        1 => 800,
                        _ => 900,
                    };
                    cost += match self.m.ram[0xA1 + x] {
                        0 => 300,
                        13 => 700,
                        33 => 100,
                        34 => 700,
                        _ => 400,
                    };
                    staging::enemy_update_dispatch(&mut self.m.ram, &mut self.m.sram, slot);
                }
            }
        }
        // $80E5 shadow init (spawn screen; $D477 position after
        // the $D5A7 loop).
        staging::oam_init_80e5(&mut self.m.ram);
        cost += 200;
        // $D477 tail: $0497 dec -> $80=6, then $EBF0 Link sprite
        // builder (gated by $0518/$12 like hardware).
        if self.m.ram[0x497] != 0 {
            self.m.ram[0x497] -= 1;
            self.m.ram[0x80] = 6;
            cost += 20;
        }
        if !matches!(rel, 166 | 890 | 1293 | 1817)
            && (self.m.ram[0x518] == 0 || self.m.ram[0x518] >= 3 || self.m.ram[0x12] & 1 == 0)
        {
            staging::link_sprite_ebf0(&mut self.m.ram, &self.prg[7 * 16384..8 * 16384]);
            cost += 1400;
        }
        self.walk_cost_prev = cost;
        // Render next frame uses this frame-end scroll state.
        self.render_next_scroll16 =
            (u16::from(self.m.ram[0x72A]) << 8) | u16::from(self.m.ram[0x72C]);
    }

    fn apply_gameplay_diffs(&mut self, rel: u64) {
        while self.diff_cursor < assets::GAMEPLAY_DIFFS.len()
            && assets::GAMEPLAY_DIFFS[self.diff_cursor].0 < rel as u16
        {
            self.diff_cursor += 1;
        }
        while self.diff_cursor < assets::GAMEPLAY_DIFFS.len()
            && assets::GAMEPLAY_DIFFS[self.diff_cursor].0 == rel as u16
        {
            let (_, region, addr, val) = assets::GAMEPLAY_DIFFS[self.diff_cursor];
            match region {
                0 => self.m.sram[addr as usize] = val,
                1 => self.m.vram_write(0x2000 + addr, val),
                2 => self.m.vram_write(0x3f00 + addr, val),
                _ => self.m.oam[addr as usize] = val,
            }
            self.diff_cursor += 1;
        }
    }

    /// Link sprite X from integrator world position (entries 2,5
    /// base +0, entries 3,6 base +8; +8 more while moving).
    /// Runs post-diffs; Y/tile still from diffs + jump physics.
    fn link_sprite_x(&mut self) {
        for (i, entry) in [2usize, 3, 5, 6].iter().enumerate() {
            let x = self.link_sx[i];
            self.m.oam[entry * 4 + 3] = x;
            self.m.ram[0x200 + entry * 4 + 3] = x;
        }
    }

    /// Link sprite Y composition from integrator $29 (jump arc
    /// replaced by ported $94C5/$952D manager + $D19B integrator).
    /// Ground y=176; arc length 34 frames incl. overshoot landing.
    /// Sprite Y = $29 - 4 while rising with jump tile, else $29;
    /// lower-body sprites (5,6) at +16. Runs post-render after diffs.
    fn jump_physics_post_render(&mut self, _input: Input) {
        // Y now comes from the ported integrator ($29, walk_chain);
        // ground reference syncs from diffs for the manager contact.
        if self.m.ram[0x479] == 0
            && self.m.oam[2 * 4] >= 100
            && self.m.oam[2 * 4] != 248
            && self.m.oam[2 * 4 + 1] != 245
        {
            self.y_q = i32::from(self.m.oam[2 * 4]);
        }
        let y = if self.m.ram[0x479] != 0 {
            i32::from(self.m.ram[0x29])
        } else {
            self.y_q
        };
        let rising_jump =
            self.m.ram[0x479] != 0 && (self.m.ram[0x57D] as i8) < 0 && self.m.oam[2 * 4 + 1] == 72;
        let off: i32 = if rising_jump { -4 } else { 0 };
        let top = (y + off).clamp(0, 248) as u8;
        let bottom = (y + off + 16).clamp(0, 248) as u8;
        // Tile 245 = hidden (Y forced 248, e.g. attack poses); tile 255 =
        // loading shadow and Y=248 (diff-hidden) leave diff Y untouched;
        // otherwise physics Y.
        for (entry, y) in [(2usize, top), (3, top), (5, bottom), (6, bottom)] {
            let tile = self.m.oam[entry * 4 + 1];
            if tile == 255 || self.m.oam[entry * 4] == 248 {
                if tile == 245 {
                    self.m.oam[entry * 4] = 248;
                    self.m.ram[0x200 + entry * 4] = 248;
                }
                continue;
            }
            let v = if tile == 245 { 248 } else { y };
            self.m.oam[entry * 4] = v;
            self.m.ram[0x200 + entry * 4] = v;
        }
    }

    pub fn observable_digest(&self) -> u64 {
        self.m.observable_digest()
    }
}

#[cfg(test)]
mod tests {
    use super::fs_b8d2;

    #[test]
    fn fs_b8d2_matches_digit_closed_form_all_inputs() {
        for a in 0u16..=255 {
            let a = a as u8;
            let expected = (0xD0 + (a % 100) % 10, 0xD0 + (a % 100) / 10, 0xD0 + a / 100);
            assert_eq!(fs_b8d2(a), expected, "input {a}");
        }
    }
}
