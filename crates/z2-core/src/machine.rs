//! NES hardware-facing state for the native port: work RAM, SRAM, VRAM
//! (CIRAM + mirroring), palette, OAM (+ DMA from the $0200 shadow page),
//! PPU registers with loopy scroll semantics, and scanline rendering via
//! the shared `render` module. Game logic (in `Core`) drives this through
//! the same register writes the original 6502 code performs.

use crate::render::{render_scanline, ScanlineParams};
use crate::{Framebuffer, Mirroring};

#[derive(Clone)]
pub struct Machine {
    pub ram: [u8; 0x800],
    pub sram: [u8; 0x2000],
    ciram: [u8; 0x800],
    palette: [u8; 0x20],
    pub oam: [u8; 256],
    pub control: u8,
    pub mask: u8,
    pub oam_addr: u8,
    v: u16,
    t: u16,
    fine_x: u8,
    toggle: bool,
    pub mirroring: Mirroring,
    pub sprite0_hit: bool,
    pub sprite_overflow: bool,
    vblank: bool,
    /// True while rendering visible lines (for the $2007-during-rendering
    /// Y-increment quirk).
    pub(crate) in_visible: bool,
    pub framebuffer: Framebuffer,
    chr: Vec<u8>,
    chr_banks: (u8, u8),
    chr_mode_4k: bool,
}

impl Machine {
    pub fn new(chr: Vec<u8>) -> Self {
        Self {
            ram: [0; 0x800],
            sram: [0; 0x2000],
            ciram: [0; 0x800],
            palette: [0; 0x20],
            oam: [0; 256],
            control: 0,
            mask: 0,
            oam_addr: 0,
            v: 0,
            t: 0,
            fine_x: 0,
            toggle: false,
            mirroring: Mirroring::Horizontal,
            sprite0_hit: false,
            sprite_overflow: false,
            vblank: false,
            in_visible: false,
            framebuffer: Framebuffer::new(0),
            chr,
            chr_banks: (0, 0),
            chr_mode_4k: false,
        }
    }

    pub fn set_chr_banks(&mut self, bank0: u8, bank1: u8, mode_4k: bool) {
        self.chr_banks = (bank0, bank1);
        self.chr_mode_4k = mode_4k;
    }

    fn chr_read(&self, addr: u16) -> u8 {
        let off = if self.chr_mode_4k {
            let units = (self.chr.len() / 0x1000).max(1);
            let bank = if addr < 0x1000 {
                self.chr_banks.0
            } else {
                self.chr_banks.1
            };
            usize::from(bank) % units * 0x1000 + usize::from(addr & 0x0fff)
        } else {
            let units = (self.chr.len() / 0x2000).max(1);
            usize::from(self.chr_banks.0) % units * 0x2000 + usize::from(addr & 0x1fff)
        };
        self.chr.get(off).copied().unwrap_or(0)
    }

    pub fn rendering_enabled(&self) -> bool {
        self.mask & 0x18 != 0
    }

    fn ciram_index(&self, addr: u16) -> usize {
        let a = addr & 0x0fff;
        let page = match self.mirroring {
            Mirroring::OneScreenLower => 0,
            Mirroring::OneScreenUpper => 1,
            Mirroring::Vertical => usize::from((a >> 10) & 1),
            Mirroring::Horizontal => usize::from((a >> 11) & 1),
        };
        page * 0x400 + usize::from(a & 0x03ff)
    }

    fn palette_index(&self, addr: u16) -> usize {
        let mut idx = usize::from(addr & 0x1f);
        if matches!(idx, 0x10 | 0x14 | 0x18 | 0x1c) {
            idx -= 0x10;
        }
        idx
    }

    pub fn vram_read(&self, addr: u16) -> u8 {
        match addr {
            0x0000..=0x1fff => self.chr_read(addr),
            0x2000..=0x3eff => {
                let folded = if addr >= 0x3000 { addr - 0x1000 } else { addr };
                self.ciram[self.ciram_index(folded)]
            }
            _ => self.palette[self.palette_index(addr)],
        }
    }

    pub fn vram_write(&mut self, addr: u16, value: u8) {
        match addr {
            0x2000..=0x3eff => {
                let folded = if addr >= 0x3000 { addr - 0x1000 } else { addr };
                let idx = self.ciram_index(folded);
                self.ciram[idx] = value;
            }
            0x3f00..=0x3fff => {
                let idx = self.palette_index(addr);
                self.palette[idx] = value;
            }
            _ => {}
        }
    }

    /// Logical nametable bytes $2000-$2FFF (mirroring applied) for digests.
    pub fn logical_nametables(&self) -> Vec<u8> {
        (0x2000u16..0x3000u16).map(|a| self.vram_read(a)).collect()
    }

    pub fn palette(&self) -> &[u8] {
        &self.palette
    }

    pub fn read_status(&mut self) -> u8 {
        let mut status = 0;
        if self.vblank {
            status |= 0x80;
        }
        if self.sprite0_hit {
            status |= 0x40;
        }
        if self.sprite_overflow {
            status |= 0x20;
        }
        self.vblank = false;
        self.toggle = false;
        status
    }

    pub fn write_register(&mut self, index: u8, value: u8) {
        match index {
            0 => {
                self.control = value;
                self.t = (self.t & !0x0c00) | (u16::from(value & 0x03) << 10);
            }
            1 => self.mask = value,
            3 => self.oam_addr = value,
            4 => {
                self.oam[usize::from(self.oam_addr)] = value;
                self.oam_addr = self.oam_addr.wrapping_add(1);
            }
            5 => {
                if !self.toggle {
                    self.t = (self.t & !0x001f) | u16::from(value >> 3);
                    self.fine_x = value & 0x07;
                } else {
                    self.t = (self.t & !0x03e0) | (u16::from(value >> 3) << 5);
                    self.t = (self.t & !0x7000) | (u16::from(value & 0x07) << 12);
                }
                self.toggle = !self.toggle;
            }
            6 => {
                if !self.toggle {
                    self.t = (self.t & 0x00ff) | (u16::from(value & 0x3f) << 8);
                } else {
                    self.t = (self.t & 0xff00) | u16::from(value);
                    self.v = self.t;
                }
                self.toggle = !self.toggle;
            }
            _ => {}
        }
    }

    fn data_quirk(&mut self) {
        if self.in_visible && self.rendering_enabled() {
            self.increment_y();
        }
    }

    pub fn read_data(&mut self) -> u8 {
        let value = self.vram_read(self.v);
        let step = if self.control & 0x04 != 0 { 32 } else { 1 };
        self.v = self.v.wrapping_add(step) & 0x3fff;
        self.data_quirk();
        value
    }

    pub fn write_data(&mut self, value: u8) {
        self.vram_write(self.v, value);
        let step = if self.control & 0x04 != 0 { 32 } else { 1 };
        self.v = self.v.wrapping_add(step) & 0x3fff;
        self.data_quirk();
    }

    pub fn increment_y(&mut self) {
        if self.v & 0x7000 != 0x7000 {
            self.v += 0x1000;
            return;
        }
        self.v &= !0x7000;
        let coarse_y = (self.v >> 5) & 0x1f;
        if coarse_y == 29 {
            self.v &= !(0x1f << 5);
            self.v ^= 0x0800;
        } else if coarse_y == 31 {
            self.v &= !(0x1f << 5);
        } else {
            self.v += 1 << 5;
        }
    }

    pub fn copy_horizontal(&mut self) {
        self.v = (self.v & !0x041f) | (self.t & 0x041f);
    }

    pub fn copy_vertical(&mut self) {
        self.v = self.t;
    }

    pub fn vram_addr(&self) -> u16 {
        self.v
    }

    pub fn set_scroll(&mut self, t: u16, fine_x: u8) {
        self.t = t;
        self.fine_x = fine_x;
        self.toggle = false;
    }

    /// OAM DMA: copy 256 bytes from CPU page `page` (mirrored RAM) to OAM.
    pub fn oam_dma(&mut self, page: u8) {
        let base = usize::from(page) << 8;
        for i in 0..256 {
            self.oam[i] = self.ram[(base + i) & 0x07ff];
        }
    }

    /// Render lines [first, last) with current scroll state, advancing Y.
    /// Sets in_visible for the $2007 quirk duration of the segment.
    pub fn render_lines(&mut self, first: usize, last: usize) {
        self.in_visible = true;
        for line in first..last {
            self.render_line(line, true);
        }
        self.in_visible = false;
    }

    pub fn render_line(&mut self, line: usize, do_copy_horizontal: bool) {
        if do_copy_horizontal && self.rendering_enabled() {
            self.copy_horizontal();
        }
        let params = ScanlineParams {
            ciram: &self.ciram,
            palette: &self.palette,
            oam: &self.oam,
            control: self.control,
            mask: self.mask,
            v: self.v,
            fine_x: self.fine_x,
            mirroring: self.mirroring,
        };
        let chr = &self.chr;
        let banks = self.chr_banks;
        let mode4k = self.chr_mode_4k;
        let chr_read = |addr: u16| {
            let off = if mode4k {
                let units = (chr.len() / 0x1000).max(1);
                let bank = if addr < 0x1000 { banks.0 } else { banks.1 };
                usize::from(bank) % units * 0x1000 + usize::from(addr & 0x0fff)
            } else {
                let units = (chr.len() / 0x2000).max(1);
                usize::from(banks.0) % units * 0x2000 + usize::from(addr & 0x1fff)
            };
            chr.get(off).copied().unwrap_or(0)
        };
        let outcome = render_scanline(&params, line, &chr_read, self.framebuffer.as_slice_mut());
        if outcome.sprite0_hit {
            self.sprite0_hit = true;
        }
        if outcome.sprite_overflow {
            self.sprite_overflow = true;
        }
        if self.rendering_enabled() {
            self.increment_y();
        }
    }

    /// Full frame with no split: vertical copy, then all lines.
    pub fn render_frame(&mut self) {
        self.sprite0_hit = false;
        self.sprite_overflow = false;
        if self.rendering_enabled() {
            self.copy_vertical();
        }
        self.render_lines(0, 240);
    }

    /// $D2EC stream upload engine (ported from bank7 disassembly):
    /// blocks of [addr_hi, addr_lo, ctrl, data...] where ctrl bit7 =
    /// increment-32, bit6 = RLE (repeat the single data byte count
    /// times), bits5-0 = count (0 = 256). $FF ends the stream, $4C
    /// jumps to a new stream pointer (lo,hi follows). Each block
    /// resets the $2005/$2006 toggle via a $2002 read and rewrites
    /// $2000 bit2 from ctrl bit7 (other bits from current control).
    pub fn upload_stream(&mut self, mut ptr: u16, read: &dyn Fn(u16) -> u8) {
        loop {
            let tag = read(ptr);
            if tag == 0xff {
                break;
            }
            if tag == 0x4c {
                let lo = read(ptr.wrapping_add(1));
                let hi = read(ptr.wrapping_add(2));
                ptr = u16::from_le_bytes([lo, hi]);
                continue;
            }
            let _ = self.read_status();
            self.write_register(6, tag);
            let lo = read(ptr.wrapping_add(1));
            self.write_register(6, lo);
            let ctrl = read(ptr.wrapping_add(2));
            let base = (self.control & !0x04) | if ctrl & 0x80 != 0 { 0x04 } else { 0 };
            self.write_register(0, base);
            let count = ctrl & 0x3f;
            let n = if count == 0 { 256 } else { usize::from(count) };
            let mut data_ptr = ptr.wrapping_add(3);
            if ctrl & 0x40 != 0 {
                // RLE: one data byte repeated n times.
                let v = read(data_ptr);
                for _ in 0..n {
                    self.write_data(v);
                }
                data_ptr = data_ptr.wrapping_add(1);
            } else {
                for _ in 0..n {
                    let v = read(data_ptr);
                    self.write_data(v);
                    data_ptr = data_ptr.wrapping_add(1);
                }
            }
            ptr = data_ptr;
        }
    }

    pub fn observable_digest(&self) -> u64 {
        crate::digest::observable_digest(
            &self.sram,
            &self.logical_nametables(),
            &self.palette,
            &self.oam,
            self.framebuffer.as_slice(),
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn register_toggle_and_data_path() {
        let mut m = Machine::new(vec![0; 0x2000]);
        m.write_register(6, 0x21);
        m.write_register(6, 0x00);
        assert_eq!(m.vram_addr(), 0x2100);
        m.write_data(0x5a);
        assert_eq!(m.vram_read(0x2100), 0x5a);
        assert_eq!(m.vram_addr(), 0x2101);
    }

    #[test]
    fn upload_stream_blocks_jump_and_inc32() {
        // Stream at $8000: block1 $2000 count4 data 1,2,3,4;
        // $4C jump to $8010: block2 $2000+32(ctrl inc32,count1) data 9; $FF end.
        let mut mem = vec![0u8; 0x10000];
        mem[0x8000..0x8007].copy_from_slice(&[0x20, 0x00, 0x04, 1, 2, 3, 4]);
        mem[0x8007..0x800a].copy_from_slice(&[0x4c, 0x10, 0x80]);
        mem[0x8010..0x8013].copy_from_slice(&[0x20, 0x00, 0x81]);
        mem[0x8013] = 9;
        mem[0x8014] = 0xff;
        let mut m = Machine::new(vec![0; 0x2000]);
        m.upload_stream(0x8000, &|a| mem[usize::from(a)]);
        assert_eq!(m.vram_read(0x2001), 2);
        assert_eq!(m.vram_read(0x2003), 4);
        // Block2 (inc32, count1) at $2000 overwrites the first byte.
        assert_eq!(m.vram_read(0x2000), 9);
    }

    #[test]
    fn upload_stream_count_zero_means_256() {
        let mut mem = vec![0u8; 0x10000];
        mem[0x9000..0x9003].copy_from_slice(&[0x20, 0x00, 0x00]);
        for i in 0..256 {
            mem[0x9003 + i] = i as u8;
        }
        mem[0x9003 + 256] = 0xff;
        let mut m = Machine::new(vec![0; 0x2000]);
        m.upload_stream(0x9000, &|a| mem[usize::from(a)]);
        assert_eq!(m.vram_read(0x2000), 0);
        assert_eq!(m.vram_read(0x20ff), 255);
    }

    #[test]
    fn upload_stream_rle_repeats_single_byte() {
        // Block $2000 ctrl $43 (RLE, count 3) data $AB, then $FF.
        let mut mem = vec![0u8; 0x10000];
        mem[0x8000..0x8005].copy_from_slice(&[0x20, 0x00, 0x43, 0xAB, 0xFF]);
        let mut m = Machine::new(vec![0; 0x2000]);
        m.upload_stream(0x8000, &|a| mem[usize::from(a)]);
        assert_eq!(m.vram_read(0x2000), 0xAB);
        assert_eq!(m.vram_read(0x2001), 0xAB);
        assert_eq!(m.vram_read(0x2002), 0xAB);
        assert_eq!(m.vram_read(0x2003), 0x00);
    }

    #[test]
    fn dma_copies_shadow_page() {
        let mut m = Machine::new(vec![0; 0x2000]);
        m.ram[0x200] = 0x7f;
        m.ram[0x2ff] = 0x42;
        m.oam_dma(0x02);
        assert_eq!(m.oam[0], 0x7f);
        assert_eq!(m.oam[0xff], 0x42);
    }
}
