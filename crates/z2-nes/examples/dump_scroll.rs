//! Diagnostic: per-frame scroll state (t, fine_x, ctrl) sampled at the
//! line-23 boundary (after mid-frame $2005 writes), one line per frame.
//! Usage: dump_scroll <frames> <script>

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
    let frames: usize = args.first().and_then(|s| s.parse().ok()).unwrap_or(950);
    let spec = args.get(1).cloned().unwrap_or_default();
    let mut script: Vec<(usize, u8)> = Vec::new();
    for part in spec.split(',') {
        if let Some((f, b)) = part.split_once(':') {
            if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                script.push((f, b));
            }
        }
    }
    script.sort_by_key(|(f, _)| *f);
    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    let mut r = Runner::new(rom);
    let mut input: u8 = 0;
    let mut sidx = 0usize;
    for frame in 0..frames {
        while sidx < script.len() && script[sidx].0 == frame {
            input = script[sidx].1;
            sidx += 1;
        }
        r.bus.set_input(input);
        let mut sampled = false;
        loop {
            if r.bus.take_nmi() {
                let c = r.cpu.interrupt(&mut r.bus, 0xfffa);
                r.bus.tick(u64::from(c));
                continue;
            }
            let cycles = r.cpu.step(&mut r.bus).map_err(|e| e.to_string())?;
            let stall = r.bus.take_dma_stall();
            r.bus.tick(u64::from(cycles) + stall);
            if !sampled && r.bus.dot_in_frame >= 48 * 341 {
                sampled = true;
                println!(
                    "{} {:04x} {} {:02x} {} {} {:02x}",
                    frame,
                    r.bus.ppu.temp_addr(),
                    r.bus.ppu.fine_x(),
                    r.bus.ppu.control(),
                    r.bus.mapper.chr_banks().0,
                    r.bus.mapper.chr_banks().1,
                    r.bus.mapper.control()
                );
            }
            if r.bus.frames_completed > frame as u64 {
                break;
            }
        }
        if !sampled {
            println!("{} 0000 0 00 0 0 00", frame);
        }
    }
    Ok(())
}
