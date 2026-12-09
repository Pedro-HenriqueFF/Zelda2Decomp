//! Joypad state. Internal bit layout is ours; `to_nes_byte` converts to the
//! NES controller shift-register order used by hardware/traces:
//! A, B, Select, Start, Up, Down, Left, Right (bit0..bit7).

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Input {
    bits: u8,
}

pub const BUTTON_A: u8 = 1 << 0;
pub const BUTTON_B: u8 = 1 << 1;
pub const BUTTON_SELECT: u8 = 1 << 2;
pub const BUTTON_START: u8 = 1 << 3;
pub const BUTTON_UP: u8 = 1 << 4;
pub const BUTTON_DOWN: u8 = 1 << 5;
pub const BUTTON_LEFT: u8 = 1 << 6;
pub const BUTTON_RIGHT: u8 = 1 << 7;

impl Input {
    pub const EMPTY: Self = Self { bits: 0 };

    /// Builds from internal bits; unknown bits are masked to the 8 buttons.
    pub fn from_bits(bits: u8) -> Self {
        Self { bits }
    }

    pub fn bits(&self) -> u8 {
        self.bits
    }

    pub fn pressed(&self, button: u8) -> bool {
        self.bits & button != 0
    }

    pub fn with(mut self, button: u8) -> Self {
        self.bits |= button;
        self
    }

    /// NES controller byte: bit0 (first shifted out) = A … bit7 = Right.
    /// Internal layout is defined in this same order, so this is the identity.
    pub fn to_nes_byte(self) -> u8 {
        self.bits
    }

    /// Inverse of `to_nes_byte` (the layouts coincide by construction).
    pub fn from_nes_byte(byte: u8) -> Self {
        Self::from_bits(byte)
    }
}

/// A fixed joypad-per-frame script for golden traces.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct InputScript {
    frames: Vec<u8>, // NES-order bytes, one per frame
}

impl InputScript {
    pub fn new(frames: Vec<u8>) -> Self {
        Self { frames }
    }

    pub fn frames(&self) -> &[u8] {
        &self.frames
    }

    /// Input for `frame`; frames past the end hold the last input (scripts in
    /// traces always state their length explicitly in STATUS evidence).
    pub fn at(&self, frame: usize) -> u8 {
        match self.frames.get(frame) {
            Some(byte) => *byte,
            None => self.frames.last().copied().unwrap_or(0),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn nes_byte_round_trip_and_order() {
        let input = Input::EMPTY.with(BUTTON_A).with(BUTTON_LEFT);
        assert_eq!(input.to_nes_byte(), 0b0100_0001);
        assert_eq!(Input::from_nes_byte(0b0100_0001), input);
        assert!(input.pressed(BUTTON_A));
        assert!(!input.pressed(BUTTON_B));
    }

    #[test]
    fn script_holds_last_frame_past_end() {
        let script = InputScript::new(vec![0x01, 0x02]);
        assert_eq!(script.at(0), 0x01);
        assert_eq!(script.at(5), 0x02);
        assert_eq!(InputScript::default().at(3), 0);
    }
}
