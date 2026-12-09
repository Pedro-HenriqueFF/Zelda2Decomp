//! Diagnostic: summarise CPU writes to $2006/$2007 during boot.
//! Usage: cargo run -p z2-nes --example trace_ppu_writes -- [frames]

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
        .unwrap_or(8);
    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    let mut runner = Runner::new(rom);
    runner.bus.log_ppu_writes = true;
    runner
        .run_frames(&vec![0u8; frames], 500_000)
        .map_err(|e| e.to_string())?;
    let log = &runner.bus.ppu_write_log;
    println!("total PPU-reg writes: {}", log.len());
    println!("-- raw writes around first $2006 (addr val v_before) --");
    let first6 = log.iter().position(|(a, _, _)| a & 7 == 6).unwrap_or(0);
    for (i, (addr, val, v)) in log
        .iter()
        .enumerate()
        .skip(first6.saturating_sub(10))
        .take(25)
    {
        println!("{i:3} ${addr:04x} = {val:#04x}  v={v:#06x}");
    }
    println!("-- summarised $2006/$2007 runs --");
    let mut i = 0;
    while i < log.len() {
        let (addr, val, v) = log[i];
        match addr & 7 {
            6 => println!("$2006 write {:#04x} (v_before={:#06x})", val, v),
            0 => println!("$2000 write {:#04x} (v_before={:#06x})", val, v),
            7 => {
                let start = i;
                let v_start = v;
                let mut first_vals = Vec::new();
                while i < log.len() && log[i].0 & 7 == 7 {
                    if first_vals.len() < 40 {
                        first_vals.push(log[i].1);
                    }
                    i += 1;
                }
                let count = i - start;
                print!("$2007 x{} from v={:#06x} first:", count, v_start);
                for val in first_vals {
                    print!(" {val:02x}");
                }
                println!();
                continue;
            }
            _ => {}
        }
        i += 1;
    }
    println!("final palette: {:?}", runner.bus.ppu.palette());
    Ok(())
}
