//! Headless reference NES (Mapper 1) used to generate/verify golden traces
//! from the original ROM. Phase 0: ROM loader, MMC1, 6502 CPU, joypad, and
//! PPU register/VRAM state. Pixel rendering and APU synthesis are later units
//! (see docs/STATUS.md) — APU register writes are recorded, not synthesised.

#![forbid(unsafe_code)]
#![cfg_attr(test, allow(clippy::unwrap_used, clippy::expect_used, clippy::panic))]

pub mod bus;
pub mod cpu6502;
pub mod mmc1;
pub mod ppu;
pub mod rom;
pub mod trace;
