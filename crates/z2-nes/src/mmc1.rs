//! MMC1 (mapper 1) serial-register mapper.
//!
//! Registers are loaded one bit per CPU write to $8000-$FFFF (bit0 of the
//! value), committing after 5 bits to the register selected by address bits
//! 13-14. Writing a value with bit7 set resets the shift register and forces
//! PRG mode 3 (fix last bank at $C000).

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Mirroring {
    OneScreenLower,
    OneScreenUpper,
    Vertical,
    Horizontal,
}

#[derive(Clone, Debug)]
pub struct Mmc1 {
    shift: u8,
    bit_count: u8,
    control: u8,   // bits0-1 mirroring, bits2-3 PRG mode, bit4 CHR mode
    chr_bank0: u8, // $A000-$BFFF: 8K bank (mode 0) or 4K bank at $0000 (mode 1)
    chr_bank1: u8, // $C000-$DFFF: 4K bank at $1000 (mode 1 only)
    prg_bank: u8,  // $E000-$FFFF: bits0-3 bank, bit4 SRAM-related (see STATUS)
}

impl Default for Mmc1 {
    fn default() -> Self {
        Self::new()
    }
}

impl Mmc1 {
    pub fn new() -> Self {
        Self {
            shift: 0,
            bit_count: 0,
            control: 0x0c, // PRG mode 3 after reset, CHR 8K, mirroring 0
            chr_bank0: 0,
            chr_bank1: 0,
            prg_bank: 0,
        }
    }

    pub fn write(&mut self, addr: u16, value: u8) {
        if value & 0x80 != 0 {
            self.shift = 0;
            self.bit_count = 0;
            self.control |= 0x0c;
            return;
        }
        self.shift |= (value & 1) << self.bit_count;
        self.bit_count += 1;
        if self.bit_count == 5 {
            let reg = (addr >> 13) & 0x3;
            let val = self.shift & 0x1f;
            match reg {
                0 => self.control = val,
                1 => self.chr_bank0 = val,
                2 => self.chr_bank1 = val,
                _ => self.prg_bank = val,
            }
            self.shift = 0;
            self.bit_count = 0;
        }
    }

    pub fn control(&self) -> u8 {
        self.control
    }

    pub fn chr_banks(&self) -> (u8, u8) {
        (self.chr_bank0, self.chr_bank1)
    }

    pub fn prg_bank_reg(&self) -> u8 {
        self.prg_bank
    }

    pub fn mirroring(&self) -> Mirroring {
        match self.control & 0x03 {
            0 => Mirroring::OneScreenLower,
            1 => Mirroring::OneScreenUpper,
            2 => Mirroring::Vertical,
            _ => Mirroring::Horizontal,
        }
    }

    /// Byte offset into PRG ROM for a CPU address $8000-$FFFF.
    pub fn prg_offset(&self, addr: u16, prg_len: usize) -> Option<usize> {
        if addr < 0x8000 || prg_len == 0 {
            return None;
        }
        let banks = prg_len / 0x4000;
        if banks == 0 {
            return None;
        }
        let upper = addr >= 0xc000;
        let mode = (self.control >> 2) & 0x3;
        let bank = match mode {
            0 | 1 => {
                // 32K mode: even base bank at $8000, next at $C000.
                let base = usize::from(self.prg_bank & 0x0e);
                if upper {
                    base + 1
                } else {
                    base
                }
            }
            2 => {
                if upper {
                    usize::from(self.prg_bank & 0x0f)
                } else {
                    0
                }
            }
            _ => {
                if upper {
                    banks - 1
                } else {
                    usize::from(self.prg_bank & 0x0f)
                }
            }
        };
        let bank = bank % banks;
        Some(bank * 0x4000 + usize::from(addr & 0x3fff))
    }

    /// Byte offset into CHR ROM for a PPU address $0000-$1FFF.
    pub fn chr_offset(&self, addr: u16, chr_len: usize) -> Option<usize> {
        if addr >= 0x2000 || chr_len == 0 {
            return None;
        }
        if self.control & 0x10 != 0 {
            // Two 4K banks.
            let units = chr_len / 0x1000;
            if units == 0 {
                return None;
            }
            let bank = if addr < 0x1000 {
                usize::from(self.chr_bank0 & 0x1f)
            } else {
                usize::from(self.chr_bank1 & 0x1f)
            } % units;
            Some(bank * 0x1000 + usize::from(addr & 0x0fff))
        } else {
            let units = chr_len / 0x2000;
            if units == 0 {
                return None;
            }
            let bank = usize::from(self.chr_bank0 & 0x1f) % units;
            Some(bank * 0x2000 + usize::from(addr & 0x1fff))
        }
    }

    /// Register bytes for state digesting (order fixed by docs/GOLDEN.md).
    pub fn digest_bytes(&self) -> [u8; 6] {
        [
            self.shift,
            self.bit_count,
            self.control,
            self.chr_bank0,
            self.chr_bank1,
            self.prg_bank,
        ]
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn load(m: &mut Mmc1, addr: u16, value: u8) {
        for i in 0..5 {
            m.write(addr, (value >> i) & 1);
        }
    }

    #[test]
    fn serial_load_commits_after_five_bits() {
        let mut m = Mmc1::new();
        load(&mut m, 0x8000, 0b10101);
        assert_eq!(m.control(), 0b10101);
        load(&mut m, 0xa000, 3);
        assert_eq!(m.chr_banks(), (3, 0));
        load(&mut m, 0xe000, 5);
        assert_eq!(m.prg_bank_reg(), 5);
    }

    #[test]
    fn reset_write_clears_shift_and_forces_prg_mode3() {
        let mut m = Mmc1::new();
        load(&mut m, 0x8000, 0x00); // PRG mode 0
        assert_eq!(m.control() & 0x0c, 0);
        m.write(0x8000, 1); // partial bits
        m.write(0x8000, 0x80); // reset
        assert_eq!(m.control() & 0x0c, 0x0c);
        assert_eq!(m.digest_bytes()[1], 0); // bit count cleared
    }

    #[test]
    fn prg_mapping_mode3_fixed_last_bank() {
        let mut m = Mmc1::new(); // control 0x0c = mode 3
        load(&mut m, 0xe000, 2);
        let prg_len = 8 * 0x4000;
        assert_eq!(m.prg_offset(0x8000, prg_len), Some(2 * 0x4000));
        assert_eq!(m.prg_offset(0xffff, prg_len), Some(7 * 0x4000 + 0x3fff));
        assert_eq!(m.prg_offset(0x7fff, prg_len), None);
    }

    #[test]
    fn chr_mapping_8k_and_4k_modes() {
        let mut m = Mmc1::new();
        load(&mut m, 0xa000, 2);
        let chr_len = 16 * 0x2000;
        assert_eq!(m.chr_offset(0x0000, chr_len), Some(2 * 0x2000));
        assert_eq!(m.chr_offset(0x1fff, chr_len), Some(3 * 0x2000 - 1));
        // Switch to 4K mode (control bit4) with banks 4 and 5.
        load(&mut m, 0x8000, 0x1c);
        load(&mut m, 0xa000, 4);
        load(&mut m, 0xc000, 5);
        assert_eq!(m.chr_offset(0x0123, chr_len), Some(4 * 0x1000 + 0x123));
        assert_eq!(m.chr_offset(0x1123, chr_len), Some(5 * 0x1000 + 0x123));
    }

    #[test]
    fn mirroring_bits() {
        let mut m = Mmc1::new();
        load(&mut m, 0x8000, 0x0f); // mode3 + horizontal (mirroring bits = 3)
        assert_eq!(m.mirroring(), Mirroring::Horizontal);
        load(&mut m, 0x8000, 0x0e); // vertical (mirroring bits = 2)
        assert_eq!(m.mirroring(), Mirroring::Vertical);
    }
}
