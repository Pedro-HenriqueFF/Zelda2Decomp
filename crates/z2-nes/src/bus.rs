//! CPU bus: 2K RAM (mirrored), PPU regs, APU-reg write log, joypad,
//! MMC1 cart space + SRAM. Frame timing is a Phase-0 stub model: vblank is
//! asserted for the tail of each 29781-cycle frame and NMI latched on entry.
//! Rendering-cycle accuracy (scanline timing) arrives with the PPU unit.

use crate::cpu6502::Bus6502;
use crate::mmc1::Mmc1;
use crate::ppu::Ppu;
use crate::rom::Rom;

pub const NTSC_CYCLES_PER_FRAME: u64 = 29781;
const VBLANK_START_CYCLE: u64 = 27394;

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
    /// Optional diagnostic log of CPU writes to $2000-$2007 (addr, value, v-at-write).
    pub ppu_write_log: Vec<(u16, u8, u16)>,
    pub log_ppu_writes: bool,
    pub cycle_in_frame: u64,
    pub frames_completed: u64,
    nmi_pending: bool,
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
            cycle_in_frame: 0,
            frames_completed: 0,
            nmi_pending: false,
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

    /// Advance the stub frame timer by CPU cycles.
    pub fn tick(&mut self, cycles: u64) {
        let mut remaining = cycles;
        while remaining > 0 {
            let to_vblank = VBLANK_START_CYCLE.saturating_sub(self.cycle_in_frame);
            let to_frame_end = NTSC_CYCLES_PER_FRAME - self.cycle_in_frame;
            if self.cycle_in_frame < VBLANK_START_CYCLE && remaining >= to_vblank {
                self.cycle_in_frame += to_vblank;
                remaining -= to_vblank;
                self.ppu.set_vblank(true);
                if self.ppu.control() & 0x80 != 0 {
                    self.nmi_pending = true;
                }
                continue;
            }
            if remaining >= to_frame_end {
                self.cycle_in_frame = 0;
                remaining -= to_frame_end;
                self.frames_completed += 1;
                self.ppu.set_vblank(false);
                continue;
            }
            self.cycle_in_frame += remaining;
            remaining = 0;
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
                self.ppu.read_data(mirroring, |a| {
                    mapper
                        .chr_offset(a, chr_len)
                        .and_then(|off| chr.get(off).copied())
                        .unwrap_or(0)
                })
            }
            _ => self.ppu.read_register(index),
        }
    }

    fn write_ppu_register(&mut self, index: u8, value: u8) {
        match index {
            7 => {
                let mirroring = self.mapper.mirroring();
                self.ppu.write_data(value, mirroring);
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
        match addr {
            0x0000..=0x1fff => {
                let idx = usize::from(addr & 0x07ff);
                self.ram[idx] = value;
            }
            0x2000..=0x3fff => {
                let index = (addr & 7) as u8;
                if self.log_ppu_writes && index <= 7 {
                    self.ppu_write_log.push((addr, value, self.ppu.vram_addr()));
                }
                self.write_ppu_register(index, value);
            }
            0x4000..=0x4013 => self.apu_writes.push((addr, value)),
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
            0x8000..=0xffff => self.mapper.write(addr, value),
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
    fn frame_timer_asserts_vblank_once_per_frame() {
        let mut bus = NesBus::new(tiny_rom());
        bus.tick(27394);
        assert!(bus.ppu.vblank());
        bus.tick(NTSC_CYCLES_PER_FRAME);
        assert_eq!(bus.frames_completed, 1);
    }
}
