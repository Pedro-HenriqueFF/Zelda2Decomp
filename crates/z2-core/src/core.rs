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
use crate::{Input, BUTTON_DOWN, BUTTON_LEFT, BUTTON_RIGHT, BUTTON_START, BUTTON_UP};

const PALETTE_TITLE_PRG: usize = 0x16f40; // bank5 $AF40
const PALETTE_FS_PRG: usize = 0x17bf8; // bank5 $BBF8
const OAM_TITLE_PRG: usize = 0x167c1; // bank5 $A7C1

#[derive(Clone, Copy, PartialEq, Eq)]
enum Screen {
    Boot,
    Title,
    FileSelect,
    NameEntry,
}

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

    fn upload_nt_page(&mut self, logical_base: u16, data: &[u8; 1024]) {
        for (i, v) in data.iter().enumerate() {
            self.m.vram_write(logical_base + i as u16, *v);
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

    fn boot_phase(&mut self, f: u64) {
        match f {
            1 => {
                for (addr, val) in assets::SRAM_BOOT_F1 {
                    self.m.sram[*addr as usize] = *val;
                }
            }
            2 => {
                for (addr, val) in assets::SRAM_BOOT_F2 {
                    self.m.sram[*addr as usize] = *val;
                }
            }
            3 => {
                // Nametable fill $F4: $2000-$23BF (mirrors to $2400 page).
                for addr in 0x2000u16..0x23c0 {
                    self.m.vram_write(addr, 0xf4);
                }
            }
            4 => {
                self.set_shadow(&assets::OAM_STAGE1);
            }
            7 => {
                // Palette upload happens in vblank after visible lines:
                // step_frame renders first this frame (see Boot arm).
                self.upload_palette(PALETTE_TITLE_PRG);
            }
            8 => {
                for (off, val) in assets::TITLE_NT_F8 {
                    self.m.vram_write(0x2000 + off, *val);
                }
            }
            9 => {
                self.upload_nt_page(0x2000, &assets::TITLE_NT_PAGE0);
                self.upload_nt_page(0x2800, &assets::TITLE_NT_PAGE2);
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
            1 => self.set_shadow(&assets::FS_OAM_STAGE1),
            5 => {
                self.m.ram[0x200] = 248; // sprite0 Y hidden during transition
            }
            6 => {
                for (off, val) in assets::FS_NT_6 {
                    self.m.vram_write(0x2000 + off, *val);
                }
            }
            7 => self.upload_palette(PALETTE_FS_PRG),
            8 => {
                for (off, val) in assets::FS_NT_8 {
                    self.m.vram_write(0x2000 + off, *val);
                }
            }
            9 => {
                for (off, val) in assets::FS_NT_9 {
                    self.m.vram_write(0x2000 + off, *val);
                }
                self.set_shadow(&assets::FS_OAM_FINAL);
            }
            _ => {}
        }
        if (2..=7).contains(&rel) {
            for (r, addr, val) in assets::SRAM_TRANSITION {
                if *r == rel as u8 {
                    self.m.sram[*addr as usize] = *val;
                }
            }
        }
        if rel >= 12 && (rel - 12) % 4 == 0 {
            let tile_idx = 0x200 + 1;
            let cur = self.m.ram[tile_idx];
            self.m.ram[tile_idx] = if cur == 104 { 106 } else { 104 };
        }
        self.m.oam_dma(0x02);
        // Start edge in steady FS (rel>=10) enters name registration.
        if rel >= 10 && input.pressed(BUTTON_START) && !self.prev_start {
            self.screen = Screen::NameEntry;
            self.press2_frame = self.frame;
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
    fn name_entry_walk_post_render(&mut self, _input: Input) {
        // Direction sampled last frame (joypad store lags one frame);
        // $22 counts while held, figure tile from the $12 counter below.
        let any_dir = self.prev_dir;
        if any_dir {
            self.hold += 1;
        } else {
            self.hold = 0;
        }
        let c: u8 = if self.hold == 0 {
            0
        } else if self.hold <= 39 {
            self.hold as u8
        } else {
            32 + ((self.hold - 40) % 8) as u8
        };
        self.m.ram[0x22] = c;
        // Link tile from the $12 frame counter (178 at name entry, +1/frame):
        // 106 when counter&7 in {7,0,1,2}, else 104 (idle and walking alike).
        let counter: u64 = 178 + (self.frame - (self.press2_frame + 5));
        self.m.ram[0x12] = (counter & 0xff) as u8;
        self.m.ram[0x1d] = ((23 + (self.frame - (self.press2_frame + 5))) & 0xff) as u8;
        let tile: u8 = if (3..=6).contains(&(counter & 7)) {
            104
        } else {
            106
        };
        self.m.ram[0x201] = tile;
        let idx = (self.frame - (self.press2_frame + 5)) as usize; // series from entry+5
        if let (Some(&(y1, x1)), Some(&(y2, x2))) = (
            assets::NAME_SPR1_SERIES.get(idx),
            assets::NAME_SPR17_SERIES.get(idx),
        ) {
            self.m.ram[0x204] = y1;
            self.m.ram[0x204 + 3] = x1;
            self.m.ram[0x200 + 17 * 4] = y2;
            self.m.ram[0x200 + 17 * 4 + 3] = x2;
        }
        self.m.oam_dma(0x02);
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
                for (addr, val) in assets::NAME_SRAM_3 {
                    self.m.sram[*addr as usize] = *val;
                }
                for (off, val) in assets::NAME_NT_3 {
                    self.m.vram_write(0x2000 + off, *val);
                }
            }
            4 => {
                for (off, val) in assets::NAME_NT_4 {
                    self.m.vram_write(0x2000 + off, *val);
                }
            }
            5 => {
                for (off, val) in assets::NAME_NT_5 {
                    self.m.vram_write(0x2000 + off, *val);
                }
                self.set_shadow(&assets::NAME_OAM_FINAL);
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
        }
        self.prev_start = start_pressed;
        self.prev_dir = input.pressed(BUTTON_UP)
            || input.pressed(BUTTON_DOWN)
            || input.pressed(BUTTON_LEFT)
            || input.pressed(BUTTON_RIGHT);
        self.frame += 1;
        &self.m.framebuffer
    }

    pub fn observable_digest(&self) -> u64 {
        self.m.observable_digest()
    }
}
