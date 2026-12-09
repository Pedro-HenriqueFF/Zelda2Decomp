//! PPU register + VRAM state (Phase 0: no pixel rendering yet).
//!
//! Registers, loopy scroll/address registers, CIRAM, palette RAM and OAM are
//! modelled so boot code that manipulates $2000-$2007 behaves statefully.
//! Pattern-table pixels and sprite evaluation land with the rendering unit.

use crate::mmc1::Mirroring;

#[derive(Clone, Debug)]
pub struct Ppu {
    control: u8,
    mask: u8,
    oam_addr: u8,
    pub oam: [u8; 256],
    /// Loopy `v` (current VRAM address) and `t` (transfer), fine x.
    v: u16,
    t: u16,
    fine_x: u8,
    write_toggle: bool,
    vblank: bool,
    sprite0_hit: bool,
    sprite_overflow: bool,
    ciram: [u8; 0x800],
    palette: [u8; 0x20],
}

impl Default for Ppu {
    fn default() -> Self {
        Self::new()
    }
}

impl Ppu {
    pub fn new() -> Self {
        Self {
            control: 0,
            mask: 0,
            oam_addr: 0,
            oam: [0; 256],
            v: 0,
            t: 0,
            fine_x: 0,
            write_toggle: false,
            vblank: false,
            sprite0_hit: false,
            sprite_overflow: false,
            ciram: [0; 0x800],
            palette: [0; 0x20],
        }
    }

    pub fn control(&self) -> u8 {
        self.control
    }

    pub fn vram_addr(&self) -> u16 {
        self.v
    }

    pub fn mask(&self) -> u8 {
        self.mask
    }

    pub fn vblank(&self) -> bool {
        self.vblank
    }

    pub fn set_vblank(&mut self, on: bool) {
        self.vblank = on;
    }

    pub fn set_sprite0_hit(&mut self, on: bool) {
        self.sprite0_hit = on;
    }

    /// $2002 read: vblank/sprite0/overflow flags; clears vblank and toggle.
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
        self.write_toggle = false;
        status
    }

    pub fn write_register(&mut self, index: u8, value: u8) {
        match index {
            0 => {
                self.control = value;
                // Nametable select copied into t bits 10-11.
                self.t = (self.t & !0x0c00) | (u16::from(value & 0x03) << 10);
            }
            1 => self.mask = value,
            3 => self.oam_addr = value,
            4 => {
                self.oam[usize::from(self.oam_addr)] = value;
                self.oam_addr = self.oam_addr.wrapping_add(1);
            }
            5 => {
                if !self.write_toggle {
                    self.t = (self.t & !0x001f) | u16::from(value >> 3);
                    self.fine_x = value & 0x07;
                } else {
                    self.t = (self.t & !0x03e0) | (u16::from(value >> 3) << 5);
                    self.t = (self.t & !0x7000) | (u16::from(value & 0x07) << 12);
                }
                self.write_toggle = !self.write_toggle;
            }
            6 => {
                if !self.write_toggle {
                    self.t = (self.t & 0x00ff) | (u16::from(value & 0x3f) << 8);
                } else {
                    self.t = (self.t & 0xff00) | u16::from(value);
                    self.v = self.t;
                }
                self.write_toggle = !self.write_toggle;
            }
            7 => {
                // VRAM data write handled by bus (needs CHR/ROM region policy);
                // here only the address increment lives.
                let step = if self.control & 0x04 != 0 { 32 } else { 1 };
                self.v = self.v.wrapping_add(step) & 0x3fff;
            }
            _ => {}
        }
    }

    pub fn read_register(&mut self, index: u8) -> u8 {
        match index {
            2 => self.read_status(),
            4 => self.oam[usize::from(self.oam_addr)],
            _ => 0,
        }
    }

    fn ciram_index(&self, addr: u16, mirroring: Mirroring) -> usize {
        let a = addr & 0x0fff; // $2000-$2FFF (via $3000 mirror folded by caller)
        let page = match mirroring {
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

    /// Read from $2000-$3FFF space. Pattern region ($0000-$1FFF) is answered
    /// by the bus/CHR owner through `chr_read`.
    pub fn read_memory(&self, addr: u16, mirroring: Mirroring, chr_read: impl Fn(u16) -> u8) -> u8 {
        match addr {
            0x0000..=0x1fff => chr_read(addr),
            0x2000..=0x3eff => {
                let folded = if addr >= 0x3000 { addr - 0x1000 } else { addr };
                self.ciram[self.ciram_index(folded, mirroring)]
            }
            _ => self.palette[self.palette_index(addr)],
        }
    }

    /// Write to $2000-$3FFF. Writes to pattern space are ignored (CHR-ROM).
    pub fn write_memory(&mut self, addr: u16, value: u8, mirroring: Mirroring) {
        match addr {
            0x2000..=0x3eff => {
                let folded = if addr >= 0x3000 { addr - 0x1000 } else { addr };
                let idx = self.ciram_index(folded, mirroring);
                self.ciram[idx] = value;
            }
            0x3f00..=0x3fff => {
                let idx = self.palette_index(addr);
                self.palette[idx] = value;
            }
            _ => {}
        }
    }

    /// $2007 read/write data path used by the bus (increment included).
    pub fn read_data(&mut self, mirroring: Mirroring, chr_read: impl Fn(u16) -> u8) -> u8 {
        let value = self.read_memory(self.v, mirroring, chr_read);
        let step = if self.control & 0x04 != 0 { 32 } else { 1 };
        self.v = self.v.wrapping_add(step) & 0x3fff;
        value
    }

    pub fn write_data(&mut self, value: u8, mirroring: Mirroring) {
        self.write_memory(self.v, value, mirroring);
        let step = if self.control & 0x04 != 0 { 32 } else { 1 };
        self.v = self.v.wrapping_add(step) & 0x3fff;
    }

    pub fn ciram(&self) -> &[u8] {
        &self.ciram
    }

    pub fn palette(&self) -> &[u8] {
        &self.palette
    }

    pub fn digest_bytes(&self) -> ([u8; 256], [u8; 0x800], [u8; 0x20]) {
        (self.oam, self.ciram, self.palette)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn status_read_clears_vblank_and_toggle() {
        let mut p = Ppu::new();
        p.set_vblank(true);
        p.write_register(5, 0xff); // first scroll write sets toggle
        assert_eq!(p.read_status() & 0x80, 0x80);
        assert!(!p.vblank());
        assert!(!p.write_toggle);
    }

    #[test]
    fn scroll_and_addr_toggle_sequence() {
        let mut p = Ppu::new();
        p.write_register(6, 0x21);
        p.write_register(6, 0x00);
        assert_eq!(p.v, 0x2100);
        p.write_register(5, 0x3f); // coarse X = 7, fine X = 7 (toggle now first)
        assert_eq!(p.fine_x, 7);
        assert_eq!(p.t & 0x1f, 7);
    }

    #[test]
    fn palette_mirrors_sprite_transparents() {
        let mut p = Ppu::new();
        p.write_memory(0x3f10, 0x2a, Mirroring::Horizontal);
        assert_eq!(p.read_memory(0x3f00, Mirroring::Horizontal, |_| 0), 0x2a);
        assert_eq!(p.palette[0], 0x2a);
    }

    #[test]
    fn nametable_mirroring_horizontal_and_vertical() {
        let mut p = Ppu::new();
        p.write_memory(0x2000, 0x11, Mirroring::Horizontal);
        assert_eq!(p.read_memory(0x2400, Mirroring::Horizontal, |_| 0), 0x11);
        assert_eq!(p.read_memory(0x2800, Mirroring::Horizontal, |_| 0), 0);
        // $3000 mirrors $2000.
        assert_eq!(p.read_memory(0x3000, Mirroring::Horizontal, |_| 0), 0x11);
        // Vertical: $2000/$2800 share a page, $2400/$2C00 share the other.
        p.write_memory(0x2800, 0x22, Mirroring::Vertical);
        assert_eq!(p.read_memory(0x2000, Mirroring::Vertical, |_| 0), 0x22);
        assert_eq!(p.read_memory(0x2c00, Mirroring::Vertical, |_| 0), 0);
    }

    #[test]
    fn data_path_increments_by_1_or_32() {
        let mut p = Ppu::new();
        p.write_register(6, 0x20);
        p.write_register(6, 0x00);
        p.write_data(0x5a, Mirroring::Horizontal);
        assert_eq!(p.read_memory(0x2000, Mirroring::Horizontal, |_| 0), 0x5a);
        assert_eq!(p.v, 0x2001);
        p.write_register(0, 0x04); // increment 32
        p.write_data(0x33, Mirroring::Horizontal);
        assert_eq!(p.v, 0x2021);
    }
}
