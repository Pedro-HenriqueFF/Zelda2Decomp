//! Diagnostic: step the name-entry screen and log writes to mode vars
//! ($0725/$0726/$0736/$073B/$073E) with the responsible PC, plus PC histogram.
//! Usage: trace_name <from_frame> <to_frame> <script>

use std::collections::HashMap;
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
    let from: u64 = args.first().and_then(|s| s.parse().ok()).unwrap_or(185);
    let to: u64 = args.get(1).and_then(|s| s.parse().ok()).unwrap_or(260);
    let spec = args.get(2).cloned().unwrap_or_default();
    let mut script: Vec<(u64, u8)> = Vec::new();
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
    let watch: [u16; 5] = [0x725, 0x726, 0x736, 0x73b, 0x73e];
    let mut hist: HashMap<u16, u64> = HashMap::new();
    let mut input: u8 = 0;
    let mut sidx = 0usize;
    let mut prev_pc: u16 = 0;
    loop {
        let frame = r.bus.frames_completed;
        if frame > to {
            break;
        }
        while sidx < script.len() && script[sidx].0 == frame {
            input = script[sidx].1;
            sidx += 1;
        }
        r.bus.set_input(input);
        if r.bus.take_nmi() {
            let c = r.cpu.interrupt(&mut r.bus, 0xfffa);
            r.bus.tick(u64::from(c));
            continue;
        }
        let pc_before = r.cpu.pc;
        if frame >= from
            && (0xb677..0xb710).contains(&pc_before)
            && !(0xb677..0xb710).contains(&prev_pc)
        {
            println!(
                "f{} enter $B677-range pc={pc_before:#06x} from {prev_pc:#06x}",
                frame
            );
        }
        prev_pc = pc_before;
        let mut before = [0u8; 5];
        if frame >= from {
            for (i, a) in watch.iter().enumerate() {
                before[i] = r.bus.ram_byte(*a);
            }
            *hist.entry(pc_before).or_insert(0) += 1;
        }
        let cycles = r.cpu.step(&mut r.bus).map_err(|e| e.to_string())?;
        let stall = r.bus.take_dma_stall();
        r.bus.tick(u64::from(cycles) + stall);
        if frame >= from {
            for (i, a) in watch.iter().enumerate() {
                let now = r.bus.ram_byte(*a);
                if now != before[i] {
                    println!(
                        "f{} pc={:#06x} ${:04x}: {:#04x} -> {:#04x}",
                        frame, pc_before, a, before[i], now
                    );
                }
            }
        }
    }
    let mut v: Vec<(u64, u16)> = hist.into_iter().map(|(pc, n)| (n, pc)).collect();
    v.sort_by(|a, b| b.cmp(a));
    println!("-- top PCs in window --");
    for (n, pc) in v.iter().take(25) {
        println!("{pc:#06x} x{n}");
    }
    println!("-- PCs in $B600-$B900 --");
    for (n, pc) in v.iter().filter(|(_, pc)| (0xb600..0xb900).contains(pc)) {
        println!("{pc:#06x} x{n}");
    }
    println!("-- PCs in $B300-$B500 (stage dispatcher) --");
    for (n, pc) in v.iter().filter(|(_, pc)| (0xb300..0xb500).contains(pc)) {
        println!("{pc:#06x} x{n}");
    }
    Ok(())
}
