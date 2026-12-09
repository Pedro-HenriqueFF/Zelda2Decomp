//! Diagnostic: log $D2EC upload calls (entry ptr $00/$01, $0725, $0561,
//! mapper banks) during a scripted run.
//! Usage: trace_upload <from_frame> <to_frame> <script>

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
    let from: u64 = args.first().and_then(|s| s.parse().ok()).unwrap_or(460);
    let to: u64 = args.get(1).and_then(|s| s.parse().ok()).unwrap_or(700);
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
        if frame >= from && pc_before == 0xd2ec && prev_pc != 0xd2ec {
            let ptr = u16::from(r.bus.ram_byte(0)) | (u16::from(r.bus.ram_byte(1)) << 8);
            println!(
                "f{} D2EC entry from {:#06x} ptr={:#06x} $0725={} $0561={} prgbank={} chr={:?} mmc1={:#04x}",
                frame,
                prev_pc,
                ptr,
                r.bus.ram_byte(0x725),
                r.bus.ram_byte(0x561),
                r.bus.mapper.prg_bank_reg(),
                r.bus.mapper.chr_banks(),
                r.bus.mapper.control()
            );
        }
        prev_pc = pc_before;
        let cycles = r.cpu.step(&mut r.bus).map_err(|e| e.to_string())?;
        let stall = r.bus.take_dma_stall();
        r.bus.tick(u64::from(cycles) + stall);
    }
    Ok(())
}
