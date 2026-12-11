//! Diagnostic: log every write to the given RAM addresses with
//! (frame, bank, pc, addr, old->new, x/y/a) while replaying a
//! script. Generalization of watch_b6 for arbitrary watch sets.
//! Usage: cargo run -p z2-nes --example watch_ram -- <frames> <script> <from_frame> [to_frame] <addr,addr,...>
//! (addrs are hex without `$`, e.g. `205,221,225` for $0205/$0221/$0225)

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
    let from: usize = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(0);
    let to: usize = args.get(3).and_then(|s| s.parse().ok()).unwrap_or(frames);
    let watch: Vec<u16> = args
        .get(4)
        .map(|s| {
            s.split(',')
                .filter_map(|a| u16::from_str_radix(a.trim(), 16).ok())
                .collect()
        })
        .unwrap_or_default();
    if watch.is_empty() {
        return Err("no watch addrs (arg5: comma-separated hex)".to_string());
    }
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
    let mut prev = vec![0u8; watch.len()];
    for i in 0..frames {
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
                prev[s] = runner.bus.ram_byte(wa);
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
            if (from..to).contains(&i) {
                for (s, &wa) in watch.iter().enumerate() {
                    let nv = runner.bus.ram_byte(wa);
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
