#![allow(clippy::expect_used, clippy::unwrap_used, clippy::panic)]
//! Real-ROM smoke trace. Requires the local (gitignored) ROM at the repo
//! root; silently passes in environments without it (CI without the ROM).
//! Digests printed here are PROVISIONAL (Phase-0 stub PPU timing, no pixel
//! rendering) — record them in docs/STATUS.md, do not treat as golden yet.

use std::path::PathBuf;
use z2_nes::rom::Rom;
use z2_nes::trace::Runner;

fn find_rom() -> Option<Vec<u8>> {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let rd = std::fs::read_dir(&root).ok()?;
    for entry in rd.flatten() {
        let path = entry.path();
        if path.extension().is_some_and(|e| e == "nes") {
            if let Ok(bytes) = std::fs::read(&path) {
                return Some(bytes);
            }
        }
    }
    None
}

#[test]
fn real_rom_boots_for_two_frames() {
    let Some(bytes) = find_rom() else {
        assert!(
            std::env::var_os("Z2_REQUIRE_ROM").is_none(),
            "Z2_REQUIRE_ROM is set but no local .nes ROM was found at the repo root"
        );
        eprintln!("no local .nes ROM found; skipping real-ROM smoke test (set Z2_REQUIRE_ROM=1 to fail instead)");
        return;
    };
    let rom = Rom::parse(&bytes).expect("rom parses");
    rom.verify_expected_hash().expect("exact USA ROM hash");
    assert_eq!(rom.prg_banks_16k(), 8);
    let mut runner = Runner::new(rom);
    let trace = runner
        .run_frames(&[0u8, 0u8], 500_000)
        .expect("boot executes within step limit");
    for rec in &trace {
        eprintln!(
            "frame {} input {:#04x} digest {:#018x} pc {:#06x} cycles {}",
            rec.frame, rec.input, rec.state_digest, rec.pc, rec.cycles_total
        );
    }
    assert_eq!(trace.len(), 2);
}
