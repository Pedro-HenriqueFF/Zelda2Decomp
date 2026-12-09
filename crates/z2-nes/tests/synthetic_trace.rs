#![allow(clippy::expect_used, clippy::unwrap_used, clippy::panic)]
//! Synthetic-ROM trace: proves the harness end-to-end (CPU executes, frame
//! timer advances, digests are stable across runs) without the real ROM.

use z2_nes::rom::Rom;
use z2_nes::trace::{compare, Runner};

fn synthetic_rom() -> Rom {
    let mut v = vec![0u8; 16];
    v[0..4].copy_from_slice(b"NES\x1a");
    v[4] = 1; // 16K PRG (bank 0 is both switchable and fixed-last)
    v[5] = 1; // 8K CHR
    v[6] = 0x10; // mapper 1
    v.resize(16 + 0x4000 + 0x2000, 0);
    // Program at PRG offset 0 (CPU $8000):
    //   LDX #$00; loop: INX; STX $10; STX $6000; JMP loop
    let prog: [u8; 11] = [
        0xa2, 0x00, // LDX #$00
        0xe8, //       loop: INX
        0x86, 0x10, // STX $10
        0x8e, 0x00, 0x60, // STX $6000
        0x4c, 0x02, 0x80, // JMP $8002
    ];
    v[16..16 + prog.len()].copy_from_slice(&prog);
    // Reset vector at PRG offset $3FFC → CPU $FFFC (fixed bank).
    v[16 + 0x3ffc] = 0x00;
    v[16 + 0x3ffd] = 0x80;
    // NMI/IRQ vectors → RTI at $8002 region is unsafe; point at JMP loop start.
    v[16 + 0x3ffa] = 0x02;
    v[16 + 0x3ffb] = 0x80;
    v[16 + 0x3ffe] = 0x02;
    v[16 + 0x3fff] = 0x80;
    Rom::parse(&v).expect("synthetic rom parses")
}

#[test]
fn synthetic_trace_is_deterministic_and_progresses() {
    let inputs = [0u8, 0x01, 0x01];
    let mut r1 = Runner::new(synthetic_rom());
    let t1 = r1.run_frames(&inputs, 200_000).expect("trace runs");
    assert_eq!(t1.len(), 3);
    // $10 and SRAM mirror X increments; both must have moved from zero.
    assert_ne!(r1.bus.ram_byte(0x10), 0);
    assert_eq!(r1.bus.sram()[0], r1.bus.ram_byte(0x10));

    let mut r2 = Runner::new(synthetic_rom());
    let t2 = r2.run_frames(&inputs, 200_000).expect("trace runs");
    compare(&t1, &t2).expect("identical inputs give identical traces");
}
