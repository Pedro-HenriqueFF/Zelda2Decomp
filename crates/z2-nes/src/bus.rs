//! CPU bus: 2K RAM (mirrored), PPU regs, APU-reg write log, joypad,
//! MMC1 cart space + SRAM. Frame timing is dot-based (341 dots/line,
//! 262 lines): visible scanlines render at their start boundary from the
//! loopy-`v` snapshot, vblank/NMI latch at scanline 241, vertical copy +
//! flag clears at prerender (frame wrap). Odd-frame dot skip ignored (v1).

use crate::cpu6502::Bus6502;
use crate::mmc1::Mmc1;
use crate::ppu::Ppu;
use crate::rom::Rom;

pub const NTSC_CYCLES_PER_FRAME: u64 = 29781;
const DOTS_PER_LINE: u64 = 341;
const DOTS_PER_FRAME: u64 = 262 * DOTS_PER_LINE;
const DOT_VBLANK_START: u64 = 241 * DOTS_PER_LINE;

#[derive(Clone, Copy, Debug, Default)]
pub struct Joypad {
    /// Current NES-order button byte (A=bit0 .. Right=bit7).
    pub buttons: u8,
    strobe: bool,
    shift_index: u8, // 0..=7 while shifting; bit reads 1 after that
}

impl Joypad {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn set_buttons(&mut self, nes_byte: u8) {
        self.buttons = nes_byte;
    }

    pub fn write(&mut self, value: u8) {
        self.strobe = value & 1 != 0;
        if self.strobe {
            self.shift_index = 0;
        }
    }

    pub fn read(&mut self) -> u8 {
        if self.strobe {
            self.shift_index = 0;
            return self.buttons & 1;
        }
        if self.shift_index >= 8 {
            return 1;
        }
        let bit = (self.buttons >> self.shift_index) & 1;
        self.shift_index += 1;
        bit
    }
}

#[derive(Clone)]
pub struct NesBus {
    pub rom: Rom,
    pub mapper: Mmc1,
    pub ppu: Ppu,
    ram: [u8; 0x800],
    sram: [u8; 0x2000],
    joypad1: Joypad,
    joypad2: Joypad,
    /// APU register writes ($4000-$4017) recorded for digesting/traces.
    pub apu_writes: Vec<(u16, u8)>,
    /// Optional diagnostic log of CPU writes to $2000-$2007 and mapper regs:
    /// (addr, value, v-at-write, dot_in_frame).
    pub ppu_write_log: Vec<(u16, u8, u16, u64)>,
    pub log_ppu_writes: bool,
    /// Optional diagnostic: record (addr, value) of CPU writes whose
    /// address falls in this inclusive range (inert when None).
    pub write_watch: Option<(u16, u16)>,
    pub write_watch_log: Vec<(u16, u8)>,
    pub dot_in_frame: u64,
    pub frames_completed: u64,
    nmi_pending: bool,
    stall_cycles: u64,
}

impl NesBus {
    pub fn new(rom: Rom) -> Self {
        Self {
            rom,
            mapper: Mmc1::new(),
            ppu: Ppu::new(),
            ram: [0; 0x800],
            sram: [0; 0x2000],
            joypad1: Joypad::new(),
            joypad2: Joypad::new(),
            apu_writes: Vec::new(),
            ppu_write_log: Vec::new(),
            log_ppu_writes: false,
            write_watch: None,
            write_watch_log: Vec::new(),
            dot_in_frame: 0,
            frames_completed: 0,
            nmi_pending: false,
            stall_cycles: 0,
        }
    }

    pub fn set_input(&mut self, nes_byte: u8) {
        self.joypad1.set_buttons(nes_byte);
    }

    pub fn ram(&self) -> &[u8] {
        &self.ram
    }

    pub fn sram(&self) -> &[u8] {
        &self.sram
    }

    pub fn ram_byte(&self, addr: u16) -> u8 {
        self.ram[usize::from(addr & 0x07ff)]
    }

    pub fn take_nmi(&mut self) -> bool {
        let pending = self.nmi_pending;
        self.nmi_pending = false;
        pending
    }

    /// CPU cycles stolen by OAM DMA since the last call (513 per transfer;
    /// the odd-cycle 514 variant is a v1 simplification).
    pub fn take_dma_stall(&mut self) -> u64 {
        let stall = self.stall_cycles;
        self.stall_cycles = 0;
        stall
    }

    /// Side-effect-free CPU-space read for diagnostics/traces.
    pub fn cpu_peek(&self, addr: u16) -> u8 {
        self.peek(addr)
    }

    fn peek(&self, addr: u16) -> u8 {
        match addr {
            0x0000..=0x1fff => self.ram[usize::from(addr & 0x07ff)],
            0x6000..=0x7fff => self.sram[usize::from(addr - 0x6000)],
            0x8000..=0xffff => match self.mapper.prg_offset(addr, self.rom.prg().len()) {
                Some(off) => self.rom.read_prg_byte(off).unwrap_or(0),
                None => 0,
            },
            _ => 0,
        }
    }

    fn oam_dma(&mut self, page: u8) {
        let base = u16::from(page) << 8;
        for i in 0..256u16 {
            self.ppu.oam[i as usize] = self.peek(base.wrapping_add(i));
        }
        self.apu_writes.push((0x4014, page));
        self.stall_cycles += 513;
    }

    fn chr_read(&self, addr: u16) -> u8 {
        match self.mapper.chr_offset(addr, self.rom.chr().len()) {
            Some(off) => self.rom.read_chr_byte(off).unwrap_or(0),
            None => 0,
        }
    }

    pub fn ppu_read_memory(&self, addr: u16) -> u8 {
        let mirroring = self.mapper.mirroring();
        self.ppu.read_memory(addr, mirroring, |a| self.chr_read(a))
    }

    /// Advance PPU timing by CPU cycles (1 CPU cycle = 3 PPU dots),
    /// rendering each visible scanline at its start boundary.
    pub fn tick(&mut self, cycles: u64) {
        let mut dots = cycles * 3;
        while dots > 0 {
            let seg = self.dot_in_frame / DOTS_PER_LINE;
            let seg_start = seg * DOTS_PER_LINE;
            let mut target = (seg_start + DOTS_PER_LINE).min(DOTS_PER_FRAME);
            // Mid-line event at dot 256 (Y-increment + X-copy in hardware),
            // so $2006/$2005 writes after dot 256 apply to the next line
            // without disturbing this line's increment (sprite-0 splits).
            let mid = seg_start + 256;
            if (1..=240).contains(&seg) && self.dot_in_frame < mid {
                target = target.min(mid);
            }
            let step = dots.min(target - self.dot_in_frame);
            self.dot_in_frame += step;
            dots -= step;
            if self.dot_in_frame < target {
                break;
            }
            if self.dot_in_frame == mid && (1..=240).contains(&seg) {
                if self.ppu.rendering_enabled() {
                    self.ppu.increment_y();
                    self.ppu.copy_horizontal();
                }
                continue;
            }
            // Boundary reached.
            if self.dot_in_frame >= DOTS_PER_FRAME {
                self.dot_in_frame -= DOTS_PER_FRAME;
                self.frames_completed += 1;
                self.ppu.set_vblank(false);
                self.ppu.clear_sprite0_hit();
                if self.ppu.rendering_enabled() {
                    self.ppu.copy_vertical();
                }
            } else if self.dot_in_frame == DOT_VBLANK_START {
                self.ppu.set_vblank(true);
                if self.ppu.control() & 0x80 != 0 {
                    self.nmi_pending = true;
                }
            } else {
                let entered = self.dot_in_frame / DOTS_PER_LINE; // 1..=240 -> visible line entered-1
                if (1..=240).contains(&entered) {
                    let line = (entered - 1) as usize;
                    let mirroring = self.mapper.mirroring();
                    let chr = self.rom.chr();
                    let mapper = &self.mapper;
                    let chr_read = |a: u16| {
                        mapper
                            .chr_offset(a, chr.len())
                            .and_then(|off| chr.get(off).copied())
                            .unwrap_or(0)
                    };
                    self.ppu.render_scanline(line, mirroring, &chr_read);
                }
            }
        }
    }

    /// $2007 access during an active visible scanline also increments Y
    /// (hardware fetch side effect; verified empirically vs FCEUX for the
    /// sprite-0 split: two $2007 reads shift fine-Y by exactly 2).
    fn data_access_rendering_quirk(&mut self) {
        let visible = (DOTS_PER_LINE..DOT_VBLANK_START).contains(&self.dot_in_frame);
        if visible && self.ppu.rendering_enabled() {
            self.ppu.increment_y();
        }
    }

    fn read_ppu_register(&mut self, index: u8) -> u8 {
        match index {
            2 => self.ppu.read_status(),
            4 => self.ppu.read_register(4),
            7 => {
                let mirroring = self.mapper.mirroring();
                // Closure needs &self while ppu mutates: pattern fetched by
                // cloning the CHR offset logic through read_data with a
                // function that recomputes from mapper + rom references.
                let chr_len = self.rom.chr().len();
                let mapper = self.mapper.clone();
                let chr = self.rom.chr().to_vec();
                let value = self.ppu.read_data(mirroring, |a| {
                    mapper
                        .chr_offset(a, chr_len)
                        .and_then(|off| chr.get(off).copied())
                        .unwrap_or(0)
                });
                self.data_access_rendering_quirk();
                value
            }
            _ => self.ppu.read_register(index),
        }
    }

    fn write_ppu_register(&mut self, index: u8, value: u8) {
        match index {
            7 => {
                let mirroring = self.mapper.mirroring();
                self.ppu.write_data(value, mirroring);
                self.data_access_rendering_quirk();
            }
            _ => self.ppu.write_register(index, value),
        }
    }
}

impl Bus6502 for NesBus {
    fn read(&mut self, addr: u16) -> u8 {
        match addr {
            0x0000..=0x1fff => self.ram[usize::from(addr & 0x07ff)],
            0x2000..=0x3fff => {
                let index = (addr & 7) as u8;
                self.read_ppu_register(index)
            }
            0x4016 => self.joypad1.read(),
            0x4017 => self.joypad2.read(),
            0x4000..=0x4017 => 0,
            0x4018..=0x401f => 0,
            0x6000..=0x7fff => self.sram[usize::from(addr - 0x6000)],
            0x8000..=0xffff => match self.mapper.prg_offset(addr, self.rom.prg().len()) {
                Some(off) => self.rom.read_prg_byte(off).unwrap_or(0),
                None => 0,
            },
            _ => 0,
        }
    }

    fn write(&mut self, addr: u16, value: u8) {
        if let Some((lo, hi)) = self.write_watch {
            if (lo..=hi).contains(&addr) {
                self.write_watch_log.push((addr, value));
            }
        }
        match addr {
            0x0000..=0x1fff => {
                let idx = usize::from(addr & 0x07ff);
                self.ram[idx] = value;
            }
            0x2000..=0x3fff => {
                let index = (addr & 7) as u8;
                if self.log_ppu_writes {
                    self.ppu_write_log
                        .push((addr, value, self.ppu.vram_addr(), self.dot_in_frame));
                }
                self.write_ppu_register(index, value);
            }
            0x4000..=0x4013 => self.apu_writes.push((addr, value)),
            0x4014 => self.oam_dma(value),
            0x4015 => self.apu_writes.push((addr, value)),
            0x4016 => self.joypad1.write(value),
            0x4017 => {
                self.apu_writes.push((addr, value));
                self.joypad2.write(value);
            }
            0x6000..=0x7fff => {
                let idx = usize::from(addr - 0x6000);
                self.sram[idx] = value;
            }
            0x8000..=0xffff => {
                if self.log_ppu_writes {
                    self.ppu_write_log
                        .push((addr, value, self.ppu.vram_addr(), self.dot_in_frame));
                }
                self.mapper.write(addr, value);
            }
            _ => {}
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::rom::Rom;

    fn tiny_rom() -> Rom {
        let mut v = vec![0u8; 16];
        v[0..4].copy_from_slice(b"NES\x1a");
        v[4] = 1;
        v[5] = 1;
        v[6] = 0x10;
        v.resize(16 + 0x4000 + 0x2000, 0);
        Rom::parse(&v).unwrap()
    }

    #[test]
    fn joypad_strobe_and_shift_order() {
        let mut j = Joypad::new();
        j.set_buttons(0b1000_0001); // A + Right
        j.write(1);
        assert_eq!(j.read(), 1); // A (strobe held)
        j.write(0);
        let seq: Vec<u8> = (0..8).map(|_| j.read()).collect();
        assert_eq!(seq, vec![1, 0, 0, 0, 0, 0, 0, 1]);
        assert_eq!(j.read(), 1); // exhausted reads 1
    }

    #[test]
    fn ram_mirroring_and_sram() {
        let mut bus = NesBus::new(tiny_rom());
        bus.write(0x0005, 0xaa);
        assert_eq!(bus.read(0x0805), 0xaa);
        assert_eq!(bus.read(0x1005), 0xaa);
        bus.write(0x6001, 0xbb);
        assert_eq!(bus.read(0x6001), 0xbb);
        assert_eq!(bus.ram_byte(0x0005), 0xaa);
    }

    #[test]
    fn oam_dma_copies_page_and_stalls_cpu() {
        let mut bus = NesBus::new(tiny_rom());
        for i in 0..256u16 {
            bus.write(0x0200 + i, (i as u8) ^ 0x5a);
        }
        bus.write(0x4014, 0x02);
        assert_eq!(bus.ppu.oam[0], 0x5a);
        assert_eq!(bus.ppu.oam[0xff], 0xa5);
        assert_eq!(bus.take_dma_stall(), 513);
        assert_eq!(bus.take_dma_stall(), 0);
    }

    #[test]
    fn frame_timer_asserts_vblank_once_per_frame() {
        let mut bus = NesBus::new(tiny_rom());
        bus.tick(27394);
        assert!(bus.ppu.vblank());
        bus.tick(NTSC_CYCLES_PER_FRAME);
        assert_eq!(bus.frames_completed, 1);
    }
}
