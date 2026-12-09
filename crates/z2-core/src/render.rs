//! Scanline renderer shared by the port (`Machine`) and the reference
//! emulator (`z2-nes` PPU delegates here, so both render identically).
//!
//! Scanline-granular: renders one visible line from the loopy-`v` snapshot
//! supplied by the caller. Mid-scanline scroll writes therefore take effect
//! from the next scanline (documented v1 approximation; the sprite-0 split
//! line is the known residual — see docs/STATUS.md).

use crate::Mirroring;

pub struct ScanlineParams<'a> {
    pub ciram: &'a [u8; 0x800],
    pub palette: &'a [u8; 0x20],
    pub oam: &'a [u8; 256],
    pub control: u8,
    pub mask: u8,
    pub v: u16,
    pub fine_x: u8,
    pub mirroring: Mirroring,
}

#[derive(Clone, Copy, Debug, Default)]
pub struct RenderOutcome {
    pub sprite0_hit: bool,
    pub sprite_overflow: bool,
}

fn ciram_index(addr: u16, mirroring: Mirroring) -> usize {
    let a = addr & 0x0fff;
    let page = match mirroring {
        Mirroring::OneScreenLower => 0,
        Mirroring::OneScreenUpper => 1,
        Mirroring::Vertical => usize::from((a >> 10) & 1),
        Mirroring::Horizontal => usize::from((a >> 11) & 1),
    };
    page * 0x400 + usize::from(a & 0x03ff)
}

fn palette_index(addr: u16) -> usize {
    let mut idx = usize::from(addr & 0x1f);
    if matches!(idx, 0x10 | 0x14 | 0x18 | 0x1c) {
        idx -= 0x10;
    }
    idx
}

fn palette_entry(palette: &[u8; 0x20], mask: u8, index: usize) -> u8 {
    let v = palette[palette_index(0x3f00 + (index as u16 & 0x1f))];
    if mask & 0x01 != 0 {
        v & 0x30
    } else {
        v
    }
}

fn vram_read(p: &ScanlineParams, addr: u16, chr_read: &dyn Fn(u16) -> u8) -> u8 {
    match addr {
        0x0000..=0x1fff => chr_read(addr),
        0x2000..=0x3eff => {
            let folded = if addr >= 0x3000 { addr - 0x1000 } else { addr };
            p.ciram[ciram_index(folded, p.mirroring)]
        }
        _ => p.palette[palette_index(addr)],
    }
}

pub fn render_scanline(
    p: &ScanlineParams,
    scanline: usize,
    chr_read: &dyn Fn(u16) -> u8,
    framebuffer: &mut [u8],
) -> RenderOutcome {
    let mut outcome = RenderOutcome::default();
    if scanline >= 240 || framebuffer.len() < 256 * 240 {
        return outcome;
    }
    let row_start = scanline * 256;
    let backdrop = palette_entry(p.palette, p.mask, 0);
    let rendering_enabled = p.mask & 0x18 != 0;
    if !rendering_enabled {
        framebuffer[row_start..row_start + 256].fill(backdrop);
        return outcome;
    }
    let show_bg = p.mask & 0x08 != 0;
    let show_spr = p.mask & 0x10 != 0;
    let hide_bg_left = p.mask & 0x02 == 0;
    let hide_spr_left = p.mask & 0x04 == 0;

    // --- Background layer ---
    let mut bg_opaque = [false; 256];
    let mut bg_value = [0u8; 256];
    if show_bg {
        let mut vv = p.v;
        let fine_y = (vv >> 12) & 0x07;
        let pat_base: u16 = if p.control & 0x10 != 0 { 0x1000 } else { 0 };
        for tile_idx in 0..33u32 {
            let nt_addr = 0x2000 | (vv & 0x0fff);
            let tile = vram_read(p, nt_addr, chr_read);
            let coarse_x = vv & 0x1f;
            let coarse_y = (vv >> 5) & 0x1f;
            let at_addr =
                0x23c0 | (vv & 0x0c00) | (((coarse_y >> 2) & 0x07) << 3) | ((coarse_x >> 2) & 0x07);
            let at = vram_read(p, at_addr, chr_read);
            let shift = ((coarse_y & 0x02) << 1) | (coarse_x & 0x02);
            let pal = (at >> shift) & 0x03;
            let pat = pat_base + u16::from(tile) * 16 + fine_y;
            let lo = chr_read(pat);
            let hi = chr_read(pat + 8);
            for px in 0..8u32 {
                let x_signed = tile_idx as i32 * 8 + px as i32 - i32::from(p.fine_x);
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
                    bg_value[x] = palette_entry(p.palette, p.mask, usize::from(pal * 4 + colour));
                }
            }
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
    if show_spr {
        let large = p.control & 0x20 != 0;
        let height: i32 = if large { 16 } else { 8 };
        let spr_pat_base: u16 = if p.control & 0x08 != 0 { 0x1000 } else { 0 };
        let mut in_range = 0u32;
        for i in 0..64usize {
            let y_byte = i32::from(p.oam[i * 4]);
            let raw_row = scanline as i32 - (y_byte + 1);
            if !(0..height).contains(&raw_row) {
                continue;
            }
            in_range += 1;
            if in_range > 8 {
                outcome.sprite_overflow = true;
                break;
            }
            let tile = p.oam[i * 4 + 1];
            let attr = p.oam[i * 4 + 2];
            let sx = p.oam[i * 4 + 3];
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
                    spr_value[x] =
                        palette_entry(p.palette, p.mask, usize::from(16 + pal * 4 + colour));
                    spr_behind[x] = attr & 0x20 != 0;
                }
            }
        }
    }

    if show_bg && show_spr {
        for x in 0..255 {
            if bg_opaque[x] && spr0_opaque[x] {
                outcome.sprite0_hit = true;
                break;
            }
        }
    }

    for x in 0..256 {
        let mut px = backdrop;
        if bg_opaque[x] {
            px = bg_value[x];
        }
        if spr_opaque[x] && !(spr_behind[x] && bg_opaque[x]) {
            px = spr_value[x];
        }
        framebuffer[row_start + x] = px;
    }
    outcome
}
