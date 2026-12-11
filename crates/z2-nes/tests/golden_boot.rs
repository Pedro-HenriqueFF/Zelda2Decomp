//! Recorded input-trace goldens (docs/GOLDEN.md): zero-input boot and
//! Start-press → file-select. Digests + input scripts only, never ROM bytes.
//! Regenerate with: cargo run -p z2-nes --example record_golden -- <out> <frames> <start|-1> [len]
//! Requires the local gitignored ROM; passes silently without it (like real_rom.rs).

#![allow(clippy::expect_used, clippy::unwrap_used, clippy::panic)]

use std::path::PathBuf;
use z2_nes::rom::Rom;
use z2_nes::trace::{compare, FrameRecord, Runner};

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

fn parse_golden(name: &str) -> Vec<FrameRecord> {
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("tests/goldens")
        .join(name);
    let text = std::fs::read_to_string(&path).expect("golden file readable");
    let mut out = Vec::new();
    for line in text.lines() {
        let line = line.trim();
        if line.is_empty() || line.starts_with('#') {
            continue;
        }
        let cols: Vec<&str> = line.split_whitespace().collect();
        assert_eq!(cols.len(), 5, "golden line must have 5 columns: {line}");
        out.push(FrameRecord {
            frame: cols[0].parse().expect("frame number"),
            input: u8::from_str_radix(cols[1], 16).expect("input hex"),
            state_digest: u64::from_str_radix(cols[2], 16).expect("state digest hex"),
            framebuffer_digest: u64::from_str_radix(cols[3], 16).expect("fb digest hex"),
            observable_digest: u64::from_str_radix(cols[4], 16).expect("observable digest hex"),
            pc: 0,
            cycles_total: 0,
        });
    }
    assert!(!out.is_empty(), "golden {name} must not be empty");
    out
}

fn run_golden(name: &str) -> (Vec<FrameRecord>, Vec<FrameRecord>) {
    let expected = parse_golden(name);
    let Some(bytes) = find_rom() else {
        assert!(
            std::env::var_os("Z2_REQUIRE_ROM").is_none(),
            "Z2_REQUIRE_ROM is set but no local .nes ROM was found at the repo root"
        );
        eprintln!(
            "no local .nes ROM; skipping golden {name} (set Z2_REQUIRE_ROM=1 to fail instead)"
        );
        return (expected, Vec::new());
    };
    let rom = Rom::parse(&bytes).expect("rom parses");
    rom.verify_expected_hash().expect("exact USA ROM hash");
    let inputs: Vec<u8> = expected.iter().map(|r| r.input).collect();
    let mut runner = Runner::new(rom);
    let actual = runner
        .run_frames(&inputs, 500_000)
        .expect("golden scenario runs within step limit");
    compare(&expected, &actual).unwrap_or_else(|diff| panic!("golden {name} mismatch: {diff}"));
    for (e, a) in expected.iter().zip(actual.iter()) {
        assert_eq!(
            e.framebuffer_digest, a.framebuffer_digest,
            "golden {name} framebuffer diff at frame {}: expected {:#018x}, actual {:#018x}",
            e.frame, e.framebuffer_digest, a.framebuffer_digest
        );
        assert_eq!(
            e.observable_digest, a.observable_digest,
            "golden {name} observable diff at frame {}: expected {:#018x}, actual {:#018x}",
            e.frame, e.observable_digest, a.observable_digest
        );
    }
    (expected, actual)
}

#[test]
fn boot_zero_golden() {
    let (expected, actual) = run_golden("boot_zero.txt");
    if actual.is_empty() {
        return; // no ROM in this environment
    }
    assert_eq!(expected.len(), 180);
    assert!(expected.iter().all(|r| r.input == 0));
    // Title screen reached: framebuffer still animating at the end
    // (last 16 frames are not all identical).
    let fbs: Vec<u64> = actual[actual.len() - 16..]
        .iter()
        .map(|r| r.framebuffer_digest)
        .collect();
    assert!(fbs.windows(2).any(|w| w[0] != w[1]));
}

#[test]
fn name_registration_golden() {
    let (expected, actual) = run_golden("name_registration.txt");
    if actual.is_empty() {
        return;
    }
    assert_eq!(expected.len(), 600);
    // Screen changed after the FS Start press (frame 180) into the game.
    assert_ne!(
        actual[170].framebuffer_digest, actual[250].framebuffer_digest,
        "framebuffer must change after entering the game"
    );
}

#[test]
fn gameplay_entry_golden() {
    let (expected, actual) = run_golden("gameplay_entry.txt");
    if actual.is_empty() {
        return;
    }
    assert_eq!(expected.len(), 950);
    // Reached gameplay: framebuffer at 800 (walking) differs from name screen at 250.
    assert_ne!(
        actual[250].framebuffer_digest, actual[800].framebuffer_digest,
        "framebuffer must change from name registration to gameplay"
    );
}

#[test]
fn overworld_walk_golden() {
    let (expected, actual) = run_golden("overworld_walk.txt");
    if actual.is_empty() {
        return;
    }
    assert_eq!(expected.len(), 1600);
    // Jumped (800) and paused (1000) frames differ from plain walking (700).
    assert_ne!(
        actual[700].framebuffer_digest,
        actual[820].framebuffer_digest
    );
    assert_ne!(
        actual[900].framebuffer_digest,
        actual[1050].framebuffer_digest
    );
}

#[test]
fn next_screen_golden() {
    let (expected, actual) = run_golden("next_screen.txt");
    if actual.is_empty() {
        return;
    }
    assert_eq!(expected.len(), 2400);
    // Reached the second screen: framebuffer at 2000 differs from spawn at 800.
    assert_ne!(
        actual[800].framebuffer_digest, actual[2000].framebuffer_digest,
        "framebuffer must change after walking into the next screen"
    );
}

#[test]
fn start_file_select_golden() {
    let (expected, actual) = run_golden("start_file_select.txt");
    if actual.is_empty() {
        return;
    }
    assert_eq!(expected.len(), 360);
    // Script integrity: Start held exactly frames 150..=152, nothing else.
    for rec in &expected {
        let want = if (150..=152).contains(&rec.frame) {
            0x08
        } else {
            0x00
        };
        assert_eq!(rec.input, want, "input script at frame {}", rec.frame);
    }
    // Screen changed after the press and settled into the file-select
    // two-state blink (exactly 2 distinct framebuffers in the last 32 frames).
    assert_ne!(
        actual[149].framebuffer_digest, actual[200].framebuffer_digest,
        "framebuffer must change after Start press"
    );
    let mut distinct: Vec<u64> = actual[actual.len() - 32..]
        .iter()
        .map(|r| r.framebuffer_digest)
        .collect();
    distinct.sort_unstable();
    distinct.dedup();
    assert_eq!(
        distinct.len(),
        2,
        "file-select end state should blink between 2 frames"
    );
}
