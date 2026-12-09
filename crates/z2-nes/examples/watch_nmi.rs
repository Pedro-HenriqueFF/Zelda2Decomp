//! Diagnostic: count NMI entries and executions of INC $0012 at $C182.
//! Usage: cargo run -p z2-nes --example watch_nmi -- [frames]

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
        .unwrap_or(30);
    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    let mut r = Runner::new(rom);
    let mut nmis = 0u64;
    let mut inc12_hits = 0u64;
    let mut handler_hits = 0u64;
    for frame in 0..frames {
        let target = r.bus.frames_completed + 1;
        let mut steps = 0usize;
        while r.bus.frames_completed < target {
            steps += 1;
            if steps > 500_000 {
                return Err("step limit".to_string());
            }
            if r.bus.take_nmi() {
                nmis += 1;
                let c = r.cpu.interrupt(&mut r.bus, 0xfffa);
                r.bus.tick(u64::from(c));
                handler_hits += 1;
                continue;
            }
            if r.cpu.pc == 0xc182 {
                inc12_hits += 1;
            }
            let pc_before = r.cpu.pc;
            let cycles = r.cpu.step(&mut r.bus).map_err(|e| e.to_string())?;
            if pc_before == 0xc182 {
                eprintln!(
                    "  frame {frame} INC $12 exec: $12={:#04x} (after step) nmi_count={nmis}",
                    r.bus.ram_byte(0x12)
                );
            }
            let stall = r.bus.take_dma_stall();
            r.bus.tick(u64::from(cycles) + stall);
        }
        eprintln!(
            "frame {frame}: $12={:#04x} $FF={:#04x} nmis={nmis} inc12_hits={inc12_hits} pc={:#06x} prgbank={} ctrl={:#04x} chr={:?} ppu2000={:#04x} spr0={}",
            r.bus.ram_byte(0x12),
            r.bus.ram_byte(0xff),
            r.cpu.pc,
            r.bus.mapper.prg_bank_reg(),
            r.bus.mapper.control(),
            r.bus.mapper.chr_banks(),
            r.bus.ppu.control(),
            r.bus.ppu.sprite0_hit()
        );
    }
    println!("nmis={nmis} inc12_hits={inc12_hits} handler_entries={handler_hits}");
    Ok(())
}
