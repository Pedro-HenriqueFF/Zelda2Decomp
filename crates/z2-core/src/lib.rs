//! Pure, headless native port of Zelda II: shared types, the scanline
//! renderer (also used by the z2-nes reference emulator), the NES
//! hardware-facing `Machine`, and the game-logic `Core` (vertical slice:
//! boot → title → file select, proven against goldens in
//! `crates/z2-nes/tests/goldens/` — see docs/STATUS.md).

#![forbid(unsafe_code)]
#![cfg_attr(test, allow(clippy::unwrap_used, clippy::expect_used, clippy::panic))]

pub mod assets;
pub mod core;
pub mod digest;
pub mod golden;
pub mod input;
pub mod machine;
pub mod render;
pub mod staging;

pub use core::Core;

/// Nametable mirroring (MMC1 control bits 0-1), shared with z2-nes.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Mirroring {
    OneScreenLower,
    OneScreenUpper,
    Vertical,
    Horizontal,
}

pub use input::{
    Input, InputScript, BUTTON_A, BUTTON_B, BUTTON_DOWN, BUTTON_LEFT, BUTTON_RIGHT, BUTTON_SELECT,
    BUTTON_START, BUTTON_UP,
};

/// NES picture size.
pub const WIDTH: usize = 256;
pub const HEIGHT: usize = 240;

/// One frame of pixels as master-palette indices (0..=63).
///
/// This is the deterministic simulation output compared by golden traces.
/// The app maps indices to RGB on the GPU; RGB choice is presentation, indices
/// are the proven quantity.
#[derive(Clone, PartialEq, Eq)]
pub struct Framebuffer {
    pixels: [u8; WIDTH * HEIGHT],
}

impl Framebuffer {
    pub fn new(fill: u8) -> Self {
        Self {
            pixels: [fill; WIDTH * HEIGHT],
        }
    }

    pub fn get(&self, x: usize, y: usize) -> Option<u8> {
        if x >= WIDTH || y >= HEIGHT {
            return None;
        }
        self.pixels.get(y * WIDTH + x).copied()
    }

    /// Returns `false` (and writes nothing) for out-of-bounds coordinates.
    pub fn set(&mut self, x: usize, y: usize, value: u8) -> bool {
        if x >= WIDTH || y >= HEIGHT {
            return false;
        }
        match self.pixels.get_mut(y * WIDTH + x) {
            Some(slot) => {
                *slot = value;
                true
            }
            None => false,
        }
    }

    pub fn as_slice(&self) -> &[u8] {
        &self.pixels
    }

    pub fn as_slice_mut(&mut self) -> &mut [u8] {
        &mut self.pixels
    }

    /// FNV-1a digest used by golden traces (see `docs/GOLDEN.md`).
    pub fn digest(&self) -> u64 {
        digest::fnv1a64(&self.pixels)
    }
}

impl Default for Framebuffer {
    fn default() -> Self {
        Self::new(0)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn framebuffer_bounds_are_checked() {
        let mut fb = Framebuffer::new(7);
        assert_eq!(fb.get(255, 239), Some(7));
        assert_eq!(fb.get(256, 0), None);
        assert_eq!(fb.get(0, 240), None);
        assert!(fb.set(10, 20, 42));
        assert_eq!(fb.get(10, 20), Some(42));
        assert!(!fb.set(256, 20, 1));
        assert_eq!(fb.get(10, 20), Some(42));
    }

    #[test]
    fn framebuffer_digest_is_deterministic() {
        let a = Framebuffer::new(3);
        let mut b = Framebuffer::new(3);
        assert_eq!(a.digest(), b.digest());
        assert!(b.set(0, 0, 9));
        assert_ne!(a.digest(), b.digest());
    }
}
