//! iNES loader. Strict by design: exact expected size, Mapper 1 only, classic
//! iNES only (not NES 2.0). The USA Zelda II ROM is 16 + 128K PRG + 128K CHR.

use sha2::{Digest, Sha256};
use std::fmt;

pub const EXPECTED_SHA256_HEX: &str =
    "ad8c0fbcf092bf84b48e69fd3964eea4ed91bfe62abc352943d537979782680c";
pub const EXPECTED_MAPPER: u8 = 1;

#[derive(Debug)]
pub enum RomError {
    TooShort { len: usize },
    BadMagic,
    UnsupportedMapper { found: u8 },
    UnsupportedFormat { flags7: u8 },
    EmptyPrgOrChr,
    SizeMismatch { expected: usize, actual: usize },
    HashMismatch { expected: String, actual: String },
}

impl fmt::Display for RomError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::TooShort { len } => write!(f, "ROM too short: {len} bytes"),
            Self::BadMagic => write!(f, "bad iNES magic"),
            Self::UnsupportedMapper { found } => {
                write!(f, "unsupported mapper {found}, expected {EXPECTED_MAPPER}")
            }
            Self::UnsupportedFormat { flags7 } => {
                write!(
                    f,
                    "unsupported format (flags7={flags7:#04x}); NES 2.0 not supported"
                )
            }
            Self::EmptyPrgOrChr => write!(f, "PRG and CHR sizes must be non-zero"),
            Self::SizeMismatch { expected, actual } => {
                write!(
                    f,
                    "size mismatch: header says {expected} bytes, file has {actual}"
                )
            }
            Self::HashMismatch { expected, actual } => {
                write!(f, "hash mismatch: expected {expected}, actual {actual}")
            }
        }
    }
}

impl std::error::Error for RomError {}

pub fn sha256_hex(data: &[u8]) -> String {
    let digest = Sha256::digest(data);
    let mut out = String::with_capacity(64);
    for byte in digest {
        out.push_str(&format!("{byte:02x}"));
    }
    out
}

#[derive(Clone)]
pub struct Rom {
    prg: Vec<u8>,
    chr: Vec<u8>,
    sha256_hex: String,
}

impl Rom {
    pub fn parse(bytes: &[u8]) -> Result<Self, RomError> {
        if bytes.len() < 16 {
            return Err(RomError::TooShort { len: bytes.len() });
        }
        if &bytes[0..4] != b"NES\x1a" {
            return Err(RomError::BadMagic);
        }
        let flags6 = bytes[6];
        let flags7 = bytes[7];
        // NES 2.0 indicator: bits 2-3 of flags7 == 0b10.
        if flags7 & 0x0c == 0x08 {
            return Err(RomError::UnsupportedFormat { flags7 });
        }
        let mapper = (flags7 & 0xf0) | (flags6 >> 4);
        if mapper != EXPECTED_MAPPER {
            return Err(RomError::UnsupportedMapper { found: mapper });
        }
        let prg_blocks = usize::from(bytes[4]);
        let chr_blocks = usize::from(bytes[5]);
        if prg_blocks == 0 || chr_blocks == 0 {
            return Err(RomError::EmptyPrgOrChr);
        }
        let trainer = if flags6 & 0x04 != 0 { 512 } else { 0 };
        let header = 16 + trainer;
        let expected = header + prg_blocks * 0x4000 + chr_blocks * 0x2000;
        if bytes.len() != expected {
            return Err(RomError::SizeMismatch {
                expected,
                actual: bytes.len(),
            });
        }
        let prg_end = header + prg_blocks * 0x4000;
        Ok(Self {
            prg: bytes[header..prg_end].to_vec(),
            chr: bytes[prg_end..].to_vec(),
            sha256_hex: sha256_hex(bytes),
        })
    }

    pub fn verify_expected_hash(&self) -> Result<(), RomError> {
        if self.sha256_hex == EXPECTED_SHA256_HEX {
            Ok(())
        } else {
            Err(RomError::HashMismatch {
                expected: EXPECTED_SHA256_HEX.to_string(),
                actual: self.sha256_hex.clone(),
            })
        }
    }

    pub fn sha256_hex(&self) -> &str {
        &self.sha256_hex
    }

    pub fn prg(&self) -> &[u8] {
        &self.prg
    }

    pub fn chr(&self) -> &[u8] {
        &self.chr
    }

    pub fn prg_banks_16k(&self) -> usize {
        self.prg.len() / 0x4000
    }

    pub fn read_prg_byte(&self, offset: usize) -> Option<u8> {
        self.prg.get(offset).copied()
    }

    pub fn read_chr_byte(&self, offset: usize) -> Option<u8> {
        self.chr.get(offset).copied()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn synthetic_rom(prg_blocks: u8, chr_blocks: u8, mapper: u8) -> Vec<u8> {
        let mut v = vec![0u8; 16];
        v[0..4].copy_from_slice(b"NES\x1a");
        v[4] = prg_blocks;
        v[5] = chr_blocks;
        v[6] = (mapper & 0x0f) << 4;
        v[7] = mapper & 0xf0;
        v.resize(
            16 + usize::from(prg_blocks) * 0x4000 + usize::from(chr_blocks) * 0x2000,
            0xAB,
        );
        v
    }

    #[test]
    fn parses_synthetic_mapper1_rom() {
        let rom = Rom::parse(&synthetic_rom(1, 1, 1)).unwrap();
        assert_eq!(rom.prg_banks_16k(), 1);
        assert_eq!(rom.prg().len(), 0x4000);
        assert_eq!(rom.chr().len(), 0x2000);
        assert_eq!(rom.sha256_hex().len(), 64);
    }

    #[test]
    fn rejects_bad_magic_short_and_wrong_mapper() {
        assert!(matches!(Rom::parse(b"NES"), Err(RomError::TooShort { .. })));
        let mut bad = synthetic_rom(1, 1, 1);
        bad[3] = 0;
        assert!(matches!(Rom::parse(&bad), Err(RomError::BadMagic)));
        assert!(matches!(
            Rom::parse(&synthetic_rom(1, 1, 4)),
            Err(RomError::UnsupportedMapper { found: 4 })
        ));
    }

    #[test]
    fn rejects_size_mismatch_and_check_hash() {
        let mut rom_bytes = synthetic_rom(1, 1, 1);
        rom_bytes.pop();
        assert!(matches!(
            Rom::parse(&rom_bytes),
            Err(RomError::SizeMismatch { .. })
        ));
        let rom = Rom::parse(&synthetic_rom(1, 1, 1)).unwrap();
        assert!(matches!(
            rom.verify_expected_hash(),
            Err(RomError::HashMismatch { .. })
        ));
    }
}
