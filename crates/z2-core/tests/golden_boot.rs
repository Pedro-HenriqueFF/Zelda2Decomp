//! Port golden replay: `Core` must reproduce the z2-nes recorded goldens
//! frame-by-frame (observable digest + framebuffer digest, docs/GOLDEN.md v2).
//! Requires the local gitignored ROM; passes silently without it.

#![allow(clippy::expect_used, clippy::unwrap_used, clippy::panic)]

use std::path::PathBuf;
use z2_core::{Core, Input};

struct GoldenRow {
    frame: u64,
    input: u8,
    fb: u64,
    observable: u64,
}

fn parse_golden(name: &str) -> Vec<GoldenRow> {
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("../z2-nes/tests/goldens")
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
        out.push(GoldenRow {
            frame: cols[0].parse().expect("frame"),
            input: u8::from_str_radix(cols[1], 16).expect("input"),
            fb: u64::from_str_radix(cols[3], 16).expect("fb"),
            observable: u64::from_str_radix(cols[4], 16).expect("observable"),
        });
    }
    out
}

fn load_rom() -> Option<(Vec<u8>, Vec<u8>)> {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let rd = std::fs::read_dir(&root).ok()?;
    for entry in rd.flatten() {
        let path = entry.path();
        if path.extension().is_some_and(|e| e == "nes") {
            let bytes = std::fs::read(&path).ok()?;
            if bytes.len() == 262160 && bytes[0..4] == [0x4e, 0x45, 0x53, 0x1a] {
                let prg = bytes[16..16 + 131072].to_vec();
                let chr = bytes[16 + 131072..16 + 262144].to_vec();
                return Some((prg, chr));
            }
        }
    }
    None
}

fn run_golden(name: &str) {
    let rows = parse_golden(name);
    let Some((prg, chr)) = load_rom() else {
        assert!(
            std::env::var_os("Z2_REQUIRE_ROM").is_none(),
            "Z2_REQUIRE_ROM is set but no local .nes ROM was found at the repo root"
        );
        eprintln!(
            "no local .nes ROM; skipping golden {name} (set Z2_REQUIRE_ROM=1 to fail instead)"
        );
        return;
    };
    let mut core = Core::new(prg, chr);
    for row in &rows {
        let fb = core.step_frame(Input::from_nes_byte(row.input));
        let fb_digest = fb.digest();
        let obs = core.observable_digest();
        assert_eq!(
            fb_digest, row.fb,
            "golden {name} framebuffer diff at frame {}: expected {:#018x}, actual {:#018x}",
            row.frame, row.fb, fb_digest
        );
        assert_eq!(
            obs, row.observable,
            "golden {name} observable diff at frame {}: expected {:#018x}, actual {:#018x}",
            row.frame, row.observable, obs
        );
    }
}

#[test]
fn boot_zero_port_golden() {
    run_golden("boot_zero.txt");
}

#[test]
fn start_file_select_port_golden() {
    run_golden("start_file_select.txt");
}

#[test]
fn name_registration_port_golden() {
    run_golden("name_registration.txt");
}

#[test]
fn next_screen_port_golden() {
    // Supersedes overworld_walk port replay (shared prefix to f700;
    // diff assets are script-specific after diverging inputs).
    run_golden("next_screen.txt");
}
