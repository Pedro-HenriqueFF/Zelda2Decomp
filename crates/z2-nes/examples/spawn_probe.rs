//! Diagnostic: log every $D625 spawn-check entry (frame, X, $10 slot,
//! $0732/$0734 buf/col) while replaying a transition script.
//! Usage: cargo run -p z2-nes --example spawn_probe -- <frames> <script> [from_frame]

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
    let from: u64 = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(1300);
    let mut changes: Vec<(usize, u8)> = Vec::new();
    for part in spec.split(',') {
        if let Some((f, b)) = part.split_once(':') {
            if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                changes.push((f, b));
            }
        }
    }
    changes.sort_by_key(|(f, _)| *f);
    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    rom.verify_expected_hash().map_err(|e| e.to_string())?;
    let mut r = Runner::new(rom);
    let mut cur = 0u8;
    let mut idx = 0usize;
    let mut prev_pc: u16 = 0;
    for f in 0..frames {
        while idx < changes.len() && changes[idx].0 == f {
            cur = changes[idx].1;
            idx += 1;
        }
        r.bus.set_input(cur);
        let target = r.bus.frames_completed + 1;
        let mut steps = 0usize;
        while r.bus.frames_completed < target {
            if steps >= 500_000 {
                return Err("step limit".to_string());
            }
            let pc = r.cpu.pc;
            if pc == 0xD65D && prev_pc != 0xD65D && (f as u64) >= from {
                let sp = usize::from(r.cpu.sp);
                let ret = u16::from(r.bus.ram_byte(0x100 + ((sp + 1) & 0xFF) as u16))
                    | (u16::from(r.bus.ram_byte(0x100 + ((sp + 2) & 0xFF) as u16)) << 8);
                eprintln!(
                    "f{f} ACTIVATION inc$B6 X={} $10={} $0732={} $0734={:02x} $02={} $00={} $01={:02x} ret=${ret:04x}",
                    r.cpu.x,
                    r.bus.ram_byte(0x10),
                    r.bus.ram_byte(0x732),
                    r.bus.ram_byte(0x734),
                    r.bus.ram_byte(0x02),
                    r.bus.ram_byte(0x00),
                    r.bus.ram_byte(0x01),
                );
            }
            if pc == 0xD625 && prev_pc != 0xD625 && (f as u64) >= from {
                eprintln!(
                    "f{f} pc=D625 X={} $10={} $0732={} $0734={:02x} $0733={} $0735={:02x} B6={:?}",
                    r.cpu.x,
                    r.bus.ram_byte(0x10),
                    r.bus.ram_byte(0x732),
                    r.bus.ram_byte(0x734),
                    r.bus.ram_byte(0x733),
                    r.bus.ram_byte(0x735),
                    (0..6u16)
                        .map(|s| r.bus.ram_byte(0xB6 + s))
                        .collect::<Vec<_>>()
                );
            }
            prev_pc = pc;
            if r.bus.take_nmi() {
                let c = r.cpu.interrupt(&mut r.bus, 0xfffa);
                r.bus.tick(u64::from(c));
                steps += 1;
                continue;
            }
            let cycles = r.cpu.step(&mut r.bus).map_err(|e| e.to_string())?;
            r.bus.tick(u64::from(cycles));
            steps += 1;
        }
    }
    Ok(())
}
