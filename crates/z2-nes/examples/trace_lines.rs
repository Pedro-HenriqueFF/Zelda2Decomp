//! Diagnostic: print PPU scroll state at each scanline boundary in one frame.
//! Usage: trace_lines <target_frame> <script>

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
    let target: u64 = args.first().and_then(|s| s.parse().ok()).unwrap_or(200);
    let spec = args.get(1).cloned().unwrap_or_default();
    let mut script: Vec<(u64, u8)> = Vec::new();
    for part in spec.split(',') {
        if let Some((f, b)) = part.split_once(':') {
            if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                script.push((f, b));
            }
        }
    }
    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    let mut r = Runner::new(rom);
    let mut input: u8 = 0;
    let mut next_seg = 0u64;
    let mut sidx = 0usize;
    loop {
        let frame = r.bus.frames_completed;
        if frame > target {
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
        let cycles = r.cpu.step(&mut r.bus).map_err(|e| e.to_string())?;
        let stall = r.bus.take_dma_stall();
        r.bus.tick(u64::from(cycles) + stall);
        if frame == target {
            let seg = r.bus.dot_in_frame / 341;
            if seg != next_seg {
                next_seg = seg;
                let v = r.bus.ppu.vram_addr();
                let t = r.bus.ppu.temp_addr();
                println!(
                    "seg {:3} v={:#06x} (fy{} cy{} nt{} cx{}) t={:#06x} ctrl={:#04x} mask={:#04x} finex={}",
                    seg,
                    v,
                    (v >> 12) & 7,
                    (v >> 5) & 31,
                    (v >> 10) & 3,
                    v & 31,
                    t,
                    r.bus.ppu.control(),
                    r.bus.ppu.mask(),
                    r.bus.ppu.fine_x()
                );
                if seg % 48 == 0 {
                    println!(
                        "  chr={:?} mmc1ctrl={:#04x} prgbank={}",
                        r.bus.mapper.chr_banks(),
                        r.bus.mapper.control(),
                        r.bus.mapper.prg_bank_reg()
                    );
                }
            }
        }
    }
    Ok(())
}
