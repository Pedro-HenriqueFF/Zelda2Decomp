//! Record a golden trace (docs/GOLDEN.md). Regeneration requires a
//! root-cause note in docs/STATUS.md — never re-bless silently.
//! Usage: cargo run -p z2-nes --example record_golden -- <out.txt> <frames> <start_pulse_frame|-1> [pulse_len]

use std::path::PathBuf;
use z2_nes::rom::Rom;
use z2_nes::trace::Runner;

fn find_rom() -> Result<Vec<u8>, String> {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let rd = std::fs::read_dir(&root).map_err(|e| e.to_string())?;
    for entry in rd.flatten() {
        let path = entry.path();
        if path.extension().is_some_and(|ext| ext == "nes") {
            return std::fs::read(&path).map_err(|e| e.to_string());
        }
    }
    Err("no .nes ROM at repo root".to_string())
}

fn main() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let out = args
        .first()
        .cloned()
        .unwrap_or_else(|| "golden.txt".to_string());
    let frames: usize = args.get(1).and_then(|s| s.parse().ok()).unwrap_or(180);
    let pulse_at: i64 = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(-1);
    let pulse_len: usize = args.get(3).and_then(|s| s.parse().ok()).unwrap_or(3);

    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    rom.verify_expected_hash().map_err(|e| e.to_string())?;
    if let Some(parent) = PathBuf::from(&out).parent() {
        if !parent.as_os_str().is_empty() {
            std::fs::create_dir_all(parent).map_err(|e| e.to_string())?;
        }
    }
    let mut inputs = vec![0u8; frames];
    let pulse_arg = args.get(2).cloned().unwrap_or_default();
    if pulse_arg.contains(':') {
        // Generic script: "150:08,153:00,..." byte held until next entry.
        let mut cur: u8 = 0;
        let mut entries: Vec<(usize, u8)> = Vec::new();
        for part in pulse_arg.split(',') {
            if let Some((f, b)) = part.split_once(':') {
                if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                    entries.push((f, b));
                }
            }
        }
        entries.sort_by_key(|(f, _)| *f);
        let mut idx = 0;
        for (i, slot) in inputs.iter_mut().enumerate() {
            while idx < entries.len() && entries[idx].0 == i {
                cur = entries[idx].1;
                idx += 1;
            }
            *slot = cur;
        }
    } else if pulse_at >= 0 {
        let start = pulse_at as usize;
        let end = (start + pulse_len).min(frames);
        for input in &mut inputs[start..end] {
            *input = 0x08; // NES Start button
        }
    }
    let mut runner = Runner::new(rom);
    let trace = runner
        .run_frames(&inputs, 500_000)
        .map_err(|e| e.to_string())?;
    let mut text = String::new();
    text.push_str("# Zelda II golden trace v1 (docs/GOLDEN.md)\n");
    text.push_str(&format!(
        "# frames={frames} start_pulse_at={pulse_at} pulse_len={pulse_len}\n"
    ));
    if pulse_arg.contains(':') {
        text.push_str(&format!("# script={pulse_arg}\n"));
    }
    text.push_str(
        "# columns: frame input_hex state_digest_hex framebuffer_digest_hex observable_digest_hex\n",
    );
    for rec in &trace {
        text.push_str(&format!(
            "{} {:02x} {:016x} {:016x} {:016x}\n",
            rec.frame, rec.input, rec.state_digest, rec.framebuffer_digest, rec.observable_digest
        ));
    }
    std::fs::write(&out, text).map_err(|e| e.to_string())?;
    eprintln!("recorded {} frames to {out}", trace.len());
    Ok(())
}
