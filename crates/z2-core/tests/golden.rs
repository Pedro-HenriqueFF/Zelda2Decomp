#![allow(clippy::expect_used, clippy::unwrap_used, clippy::panic)]
//! Golden-harness demo against a test-local deterministic stand-in.
//! Real port goldens replace the stand-in as each slice lands; the harness
//! (compare + first-diff reporting) is what is being proven here.

use z2_core::golden::{compare, ExpectedFrame};
use z2_core::{Framebuffer, Input, BUTTON_A};

fn run_stand_in(inputs: &[u8]) -> Vec<ExpectedFrame> {
    // Stand-in "simulation": framebuffer fill = frame index + button A press.
    let mut out = Vec::new();
    for (i, byte) in inputs.iter().enumerate() {
        let input = Input::from_nes_byte(*byte);
        let fill = (i as u8).wrapping_add(if input.pressed(BUTTON_A) { 1 } else { 0 });
        let fb = Framebuffer::new(fill);
        out.push(ExpectedFrame {
            frame: i as u64,
            input: *byte,
            digest: fb.digest(),
        });
    }
    out
}

#[test]
fn golden_harness_matches_and_reports_diff() {
    let inputs = [0x00, 0x01, 0x01, 0x00];
    let expected = run_stand_in(&inputs);
    let actual = run_stand_in(&inputs);
    compare(&expected, &actual).expect("stand-in matches its golden");

    let mut tampered = actual.clone();
    tampered[2].digest ^= 1;
    let diff = compare(&expected, &tampered).expect_err("tamper must be caught");
    assert_eq!(diff.frame, 2);
}
