//! PPU register + VRAM state and scanline renderer.
//!
//! Registers and loopy scroll/address registers are modelled so boot code
//! behaves statefully. Rendering is scanline-granular: the bus calls
//! `render_scanline` at each visible scanline boundary using the current
//! loopy `v` (with a horizontal copy from `t` first), then `increment_y`.
//! Mid-scanline scroll writes therefore take effect from the next scanline
//! (hardware affects fetches mid-scanline; documented v1 approximation).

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
    /// Completed-frame pixels as palette-RAM values (0..=63), row-major 256x240.
    framebuffer: [u8; 256 * 240],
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
            framebuffer: [0; 256 * 240],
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

    pub fn framebuffer(&self) -> &[u8] {
        &self.framebuffer
    }

    pub fn sprite0_hit(&self) -> bool {
        self.sprite0_hit
    }

    pub fn clear_sprite0_hit(&mut self) {
        self.sprite0_hit = false;
        self.sprite_overflow = false;
    }

    pub fn rendering_enabled(&self) -> bool {
        self.mask & 0x18 != 0
    }

    /// Prerender vertical copy: v := t.
    pub fn copy_vertical(&mut self) {
        self.v = self.t;
    }

    /// Dot-257 horizontal copy: v coarse-X/NThorizontal := t's.
    pub fn copy_horizontal(&mut self) {
        self.v = (self.v & !0x041f) | (self.t & 0x041f);
    }

    /// End-of-scanline Y increment on loopy v.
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

    fn palette_entry(&self, index: usize) -> u8 {
        let v = self.palette[self.palette_index(0x3f00 + (index as u16 & 0x1f))];
        if self.mask & 0x01 != 0 {
            v & 0x30
        } else {
            v
        }
    }

    /// Render one visible scanline (0..240) from current VRAM/scroll state.
    pub fn render_scanline(
        &mut self,
        scanline: usize,
        mirroring: Mirroring,
        chr_read: &dyn Fn(u16) -> u8,
    ) {
        if scanline >= 240 {
            return;
        }
        let row_start = scanline * 256;
        let backdrop = self.palette_entry(0);
        if !self.rendering_enabled() {
            for px in self.framebuffer[row_start..row_start + 256].iter_mut() {
                *px = backdrop;
            }
            return;
        }
        let show_bg = self.mask & 0x08 != 0;
        let show_spr = self.mask & 0x10 != 0;
        let hide_bg_left = self.mask & 0x02 == 0;
        let hide_spr_left = self.mask & 0x04 == 0;

        // --- Background layer ---
        let mut bg_opaque = [false; 256];
        let mut bg_value = [0u8; 256];
        if show_bg {
            let mut vv = self.v;
            let fine_y = (vv >> 12) & 0x07;
            let pat_base: u16 = if self.control & 0x10 != 0 { 0x1000 } else { 0 };
            for tile_idx in 0..33u32 {
                let nt_addr = 0x2000 | (vv & 0x0fff);
                let tile = self.read_memory(nt_addr, mirroring, chr_read);
                let coarse_x = vv & 0x1f;
                let coarse_y = (vv >> 5) & 0x1f;
                let at_addr = 0x23c0
                    | (vv & 0x0c00)
                    | (((coarse_y >> 2) & 0x07) << 3)
                    | ((coarse_x >> 2) & 0x07);
                let at = self.read_memory(at_addr, mirroring, chr_read);
                let shift = ((coarse_y & 0x02) << 1) | (coarse_x & 0x02);
                let pal = (at >> shift) & 0x03;
                let pat = pat_base + u16::from(tile) * 16 + fine_y;
                let lo = chr_read(pat);
                let hi = chr_read(pat + 8);
                for px in 0..8u32 {
                    let x_signed = tile_idx as i32 * 8 + px as i32 - i32::from(self.fine_x);
                    if !(0..256).contains(&x_signed) {
                        continue;
                    }
                    let x = x_signed as usize;
                    if x < 8 && hide_bg_left {
                        continue;
                    }
                    let bit = 7 - px;
                    let colour = ((hi >> bit) & 1) * 2 + ((lo >> bit) & 1);
                    if colour != 0 {
                        bg_opaque[x] = true;
                        bg_value[x] = self.palette_entry(usize::from(pal * 4 + colour));
                    }
                }
                // Increment coarse X on the working copy.
                if coarse_x == 31 {
                    vv &= !0x1f;
                    vv ^= 0x0400;
                } else {
                    vv += 1;
                }
            }
        }

        // --- Sprite layer ---
        let mut spr_opaque = [false; 256];
        let mut spr_value = [0u8; 256];
        let mut spr_behind = [false; 256];
        let mut spr0_opaque = [false; 256];
        // Overflow latches until prerender (cleared in clear_sprite0_hit).
        if show_spr {
            let large = self.control & 0x20 != 0;
            let height: i32 = if large { 16 } else { 8 };
            let spr_pat_base: u16 = if self.control & 0x08 != 0 { 0x1000 } else { 0 };
            let mut in_range = 0u32;
            for i in 0..64usize {
                let y_byte = i32::from(self.oam[i * 4]);
                let raw_row = scanline as i32 - (y_byte + 1);
                if !(0..height).contains(&raw_row) {
                    continue;
                }
                in_range += 1;
                if in_range > 8 {
                    self.sprite_overflow = true;
                    break;
                }
                let tile = self.oam[i * 4 + 1];
                let attr = self.oam[i * 4 + 2];
                let sx = self.oam[i * 4 + 3];
                let row = if attr & 0x80 != 0 {
                    height - 1 - raw_row
                } else {
                    raw_row
                };
                let (pat_base, tile_no, row_in_tile) = if large {
                    let base: u16 = if tile & 0x01 != 0 { 0x1000 } else { 0 };
                    let tno = (tile & 0xfe) + if row >= 8 { 1 } else { 0 };
                    (base, tno, (row & 7) as u16)
                } else {
                    (spr_pat_base, tile, row as u16)
                };
                let pat = pat_base + u16::from(tile_no) * 16 + row_in_tile;
                let lo = chr_read(pat);
                let hi = chr_read(pat + 8);
                let pal = attr & 0x03;
                let flip_h = attr & 0x40 != 0;
                for px0 in 0..8u32 {
                    let px = if flip_h { 7 - px0 } else { px0 };
                    let bit = 7 - px;
                    let colour = ((hi >> bit) & 1) * 2 + ((lo >> bit) & 1);
                    if colour == 0 {
                        continue;
                    }
                    let x_signed = i32::from(sx) + px0 as i32;
                    if !(0..256).contains(&x_signed) {
                        continue;
                    }
                    let x = x_signed as usize;
                    if x < 8 && hide_spr_left {
                        continue;
                    }
                    if i == 0 {
                        spr0_opaque[x] = true;
                    }
                    if !spr_opaque[x] {
                        spr_opaque[x] = true;
                        spr_value[x] = self.palette_entry(usize::from(16 + pal * 4 + colour));
                        spr_behind[x] = attr & 0x20 != 0;
                    }
                }
            }
        }

        // --- Sprite-0 hit: opaque sprite-0 over opaque bg, x<255. ---
        if show_bg && show_spr {
            for x in 0..255 {
                if bg_opaque[x] && spr0_opaque[x] {
                    self.sprite0_hit = true;
                    break;
                }
            }
        }

        // --- Compose row. ---
        for x in 0..256 {
            let mut px = backdrop;
            if bg_opaque[x] {
                px = bg_value[x];
            }
            if spr_opaque[x] && !(spr_behind[x] && bg_opaque[x]) {
                px = spr_value[x];
            }
            self.framebuffer[row_start + x] = px;
        }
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

    /// CHR stub: tile 1 = solid colour 1 (lo plane), tile 2 = solid colour 2.
    fn stub_chr(addr: u16) -> u8 {
        let tile = addr / 16;
        let plane = (addr % 16) / 8;
        match (tile, plane) {
            (1, 0) => 0xff,
            (2, 1) => 0xff,
            _ => 0,
        }
    }

    fn render_test_ppu() -> Ppu {
        let mut p = Ppu::new();
        // NT $2000: tile1 at coarse (0,0), tile2 at (1,0); rest tile 0.
        p.write_memory(0x2000, 1, Mirroring::Horizontal);
        p.write_memory(0x2001, 2, Mirroring::Horizontal);
        // Palette: backdrop 0x0f, bg pal0 colour1=0x21, colour2=0x12.
        p.write_memory(0x3f00, 0x0f, Mirroring::Horizontal);
        p.write_memory(0x3f01, 0x21, Mirroring::Horizontal);
        p.write_memory(0x3f02, 0x12, Mirroring::Horizontal);
        // Sprite palette 0 colour1 (entry $3F11): 0x16.
        p.write_memory(0x3f11, 0x16, Mirroring::Horizontal);
        p.write_register(0, 0x00); // bg pattern $0000, 8x8 sprites
        p.write_register(1, 0x1e); // show bg+sprites incl. left 8px
        p
    }

    #[test]
    fn renders_background_tiles_and_backdrop() {
        let mut p = render_test_ppu();
        p.render_scanline(0, Mirroring::Horizontal, &stub_chr);
        let fb = p.framebuffer();
        assert_eq!(&fb[0..8], &[0x21; 8]); // tile1 solid colour1 -> pal0[1]
        assert_eq!(&fb[8..16], &[0x12; 8]); // tile2 solid colour2
        assert_eq!(fb[16], 0x0f); // tile0 transparent -> backdrop
        assert!(!p.sprite0_hit());
    }

    #[test]
    fn attribute_byte_index_uses_coarse_x_div_4() {
        // Regression: AT byte index is coarseX>>2 (4 tiles/byte), not >>4.
        let mut p = render_test_ppu();
        p.write_memory(0x2004, 1, Mirroring::Horizontal); // tile at cx=4
        p.write_memory(0x23c0, 0b01, Mirroring::Horizontal); // pal1 for cx0-3
        p.write_memory(0x23c1, 0b10, Mirroring::Horizontal); // pal2 for cx4-7
        p.write_memory(0x3f09, 0x2a, Mirroring::Horizontal); // pal2 colour1
        p.write_memory(0x3f05, 0x21, Mirroring::Horizontal); // pal1 colour1
        p.render_scanline(0, Mirroring::Horizontal, &stub_chr);
        assert_eq!(p.framebuffer()[0], 0x21); // cx0: pal1 colour1
        assert_eq!(p.framebuffer()[32], 0x2a); // cx4: pal2 colour1
    }

    #[test]
    fn sprite0_hit_set_on_opaque_overlap_not_at_x255() {
        let mut p = render_test_ppu();
        // Sprite0 at x=4,y=0 (displays scanline 1), tile1, palette0.
        p.oam[0] = 0;
        p.oam[1] = 1;
        p.oam[2] = 0;
        p.oam[3] = 4;
        p.render_scanline(0, Mirroring::Horizontal, &stub_chr);
        assert!(!p.sprite0_hit()); // sprite0 not on scanline 0
        p.render_scanline(1, Mirroring::Horizontal, &stub_chr);
        assert!(p.sprite0_hit());
        assert_eq!(p.framebuffer()[256 + 4], 0x16); // sprite colour wins (front)
    }

    #[test]
    fn increment_y_wraps_fine_then_coarse() {
        let mut p = Ppu::new();
        p.v = 0x0000;
        p.increment_y();
        assert_eq!(p.v, 0x1000); // fineY 0->1
        p.v = 0x7000 | (29 << 5); // fineY=7, coarseY=29
        p.increment_y();
        assert_eq!(p.v & 0x7000, 0);
        assert_eq!((p.v >> 5) & 0x1f, 0); // coarseY wraps 29->0
        assert_ne!(p.v & 0x0800, 0); // vertical NT toggled
    }

    #[test]
    fn rendering_disabled_fills_backdrop() {
        let mut p = render_test_ppu();
        p.write_register(1, 0x00);
        p.render_scanline(3, Mirroring::Horizontal, &stub_chr);
        assert!(p.framebuffer()[3 * 256..3 * 256 + 256]
            .iter()
            .all(|v| *v == 0x0f));
    }
}
