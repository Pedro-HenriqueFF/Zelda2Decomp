//! Diagnostic: run the real ROM headless with zero input and print where the
//! CPU is each frame. Usage: cargo run -p z2-nes --example trace_boot -- [frames]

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
    let frames: usize = std::env::args()
        .nth(1)
        .and_then(|s| s.parse().ok())
        .unwrap_or(300);
    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    rom.verify_expected_hash().map_err(|e| e.to_string())?;
    let mut runner = Runner::new(rom);
    let inputs = vec![0u8; frames];
    let trace = runner
        .run_frames(&inputs, 500_000)
        .map_err(|e| e.to_string())?;
    let mut prev: Option<u64> = None;
    for rec in &trace {
        let changed = prev != Some(rec.state_digest);
        if changed || rec.frame % 60 == 0 {
            println!(
                "frame {:4} digest {:#018x} pc {:#06x} cycles {}",
                rec.frame, rec.state_digest, rec.pc, rec.cycles_total
            );
        }
        prev = Some(rec.state_digest);
    }
    println!(
        "completed {} frames, apu writes so far: {}",
        trace.len(),
        runner.bus.apu_writes.len()
    );
    Ok(())
}
