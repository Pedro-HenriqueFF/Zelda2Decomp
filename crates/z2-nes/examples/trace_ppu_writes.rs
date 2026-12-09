//! Diagnostic: PPU/mapper writes during one steady-state frame, with the
//! scanline (dot_in_frame / 341) at which each landed. Shows mid-frame
//! sprite-0 split actions. Usage:
//! cargo run -p z2-nes --example trace_ppu_writes -- [frames]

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
        .unwrap_or(25);
    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    let mut runner = Runner::new(rom);
    runner.bus.log_ppu_writes = true;
    // Run all but last frame unlogged would need toggling; log is small enough.
    runner
        .run_frames(&vec![0u8; frames], 500_000)
        .map_err(|e| e.to_string())?;
    let log = &runner.bus.ppu_write_log;
    // Print writes from the last frame only: dot_in_frame resets each frame,
    // so take entries after the last wrap — approximated by scanning from the
    // end while dot is non-decreasing backwards to a reset.
    let mut start = log.len();
    let mut prev_dot = u64::MAX;
    while start > 0 {
        let dot = log[start - 1].3;
        if dot > prev_dot {
            break;
        }
        prev_dot = dot;
        start -= 1;
    }
    println!(
        "last-frame writes: {} (total log {})",
        log.len() - start,
        log.len()
    );
    for (addr, val, v, dot) in &log[start..] {
        let line = dot / 341;
        if (120..=170).contains(&line) || *addr >= 0x8000 {
            println!(
                "line {:3} dot-in-line {:3} ${addr:04x} = {val:#04x} v={v:#06x}",
                line,
                dot % 341,
                addr = addr,
                val = val,
                v = v
            );
        }
    }
    println!(
        "end state: chr={:?} prgbank={} ctrl={:#04x} mask={:#04x}",
        runner.bus.mapper.chr_banks(),
        runner.bus.mapper.prg_bank_reg(),
        runner.bus.ppu.control(),
        runner.bus.ppu.mask()
    );
    Ok(())
}
