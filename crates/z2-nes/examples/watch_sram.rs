//! Diagnostic: log every write to SRAM $6A7D (offset $0A7D) and
//! OAM $02D0/$02D4/$02E0/$02E4 Y bytes with (frame,bank,pc,old->new,x).
//! Usage: cargo run -p z2-nes --example watch_sram -- <frames> <script> <from_frame>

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
    let frames: usize = args.first().and_then(|s| s.parse().ok()).unwrap_or(1400);
    let spec = args.get(1).cloned().unwrap_or_default();
    let from: usize = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(1349);
    let mut changes: Vec<(usize, u8)> = Vec::new();
    for part in spec.split(',') {
        if let Some((f, b)) = part.split_once(':') {
            if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                changes.push((f, b));
            }
        }
    }
    changes.sort_by_key(|c| c.0);

    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    let mut runner = Runner::new(rom);
    let mut ci = 0usize;
    let mut prev = [0u8; 5];
    let watch: [u16; 5] = [0x0A7D, 0x20D0, 0x20D4, 0x20E0, 0x20E4];
    for (i, _slot) in (0..frames).enumerate() {
        let input = loop {
            if ci < changes.len() && changes[ci].0 <= i {
                let v = changes[ci].1;
                ci += 1;
                if changes[ci - 1].0 == i {
                    break v;
                }
            } else {
                break if ci == 0 { 0 } else { changes[ci - 1].1 };
            }
        };
        runner.bus.set_input(input);
        let target = runner.bus.frames_completed + 1;
        let mut steps = 0usize;
        while runner.bus.frames_completed < target {
            if steps > 2_000_000 {
                return Err("step limit".to_string());
            }
            let pc_before = runner.cpu.pc;
            for (s, &wa) in watch.iter().enumerate() {
                prev[s] = if wa < 0x8000 && wa < 0x2000 {
                    runner.bus.sram()[wa as usize]
                } else {
                    runner.bus.ppu.oam[(wa as usize) - 0x2000]
                };
            }
            if runner.bus.take_nmi() {
                let c = runner.cpu.interrupt(&mut runner.bus, 0xfffa);
                runner.bus.tick(u64::from(c));
            } else {
                let cycles = runner
                    .cpu
                    .step(&mut runner.bus)
                    .map_err(|e| e.to_string())?;
                let stall = runner.bus.take_dma_stall();
                runner.bus.tick(u64::from(cycles) + stall);
            }
            steps += 1;
            if i >= from {
                for (s, &wa) in watch.iter().enumerate() {
                    let nv = if wa < 0x2000 {
                        runner.bus.sram()[wa as usize]
                    } else {
                        runner.bus.ppu.oam[(wa as usize) - 0x2000]
                    };
                    if nv != prev[s] {
                        let bank = runner
                            .bus
                            .mapper
                            .prg_offset(pc_before, runner.bus.rom.prg().len())
                            .map(|o| (o / 16384) as u8)
                            .unwrap_or(0xFF);
                        println!(
                            "f{} bank{} ${:04X} ${:03X} {:02X}->{:02X} x={:02X} y={:02X} a={:02X}",
                            i,
                            bank,
                            pc_before,
                            wa,
                            prev[s],
                            nv,
                            runner.cpu.x,
                            runner.cpu.y,
                            runner.cpu.a
                        );
                    }
                }
            }
        }
    }
    Ok(())
}
