//! Diagnostic: run the ROM with a scripted input sequence and dump frames
//! in the dump_frames layout (regions + .fb sibling).
//! Usage: probe_inputs <frames> <out.bin> <script>
//! script: comma list `frame:bytehex` (byte held until next entry), e.g.
//! `150:08,153:00,180:01,183:00,250:80,260:00` (Start pulse, A pulse, Right tap)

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

pub fn parse_script(spec: &str) -> Vec<(usize, u8)> {
    let mut out = Vec::new();
    for part in spec.split(',') {
        let part = part.trim();
        if part.is_empty() {
            continue;
        }
        if let Some((f, b)) = part.split_once(':') {
            if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                out.push((f, b));
            }
        }
    }
    out.sort_by_key(|(f, _)| *f);
    out
}

fn main() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let frames: usize = args.first().and_then(|s| s.parse().ok()).unwrap_or(600);
    let out = args
        .get(1)
        .cloned()
        .unwrap_or_else(|| "build/oracle/probe.bin".to_string());
    let script_spec = args.get(2).cloned().unwrap_or_default();
    let script = parse_script(&script_spec);

    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    rom.verify_expected_hash().map_err(|e| e.to_string())?;
    if let Some(parent) = PathBuf::from(&out).parent() {
        std::fs::create_dir_all(parent).map_err(|e| e.to_string())?;
    }
    let mut buf = Vec::with_capacity(frames * 14624);
    let mut fb_buf = Vec::with_capacity(frames * 256 * 240);
    let mut runner = Runner::new(rom);
    let mut input: u8 = 0;
    let mut idx = 0;
    for frame in 0..frames {
        while idx < script.len() && script[idx].0 == frame {
            input = script[idx].1;
            idx += 1;
        }
        let trace = runner
            .run_frames(&[input], 500_000)
            .map_err(|e| e.to_string())?;
        let _ = trace;
        buf.extend_from_slice(runner.bus.ram());
        buf.extend_from_slice(runner.bus.sram());
        for addr in 0x2000u16..0x3000u16 {
            buf.push(runner.bus.ppu_read_memory(addr));
        }
        for addr in 0x3f00u16..0x3f20u16 {
            buf.push(runner.bus.ppu_read_memory(addr));
        }
        buf.extend_from_slice(&runner.bus.ppu.oam);
        fb_buf.extend_from_slice(runner.bus.ppu.framebuffer());
    }
    std::fs::write(&out, &buf).map_err(|e| e.to_string())?;
    std::fs::write(format!("{out}.fb"), &fb_buf).map_err(|e| e.to_string())?;
    eprintln!("wrote {frames} frames to {out}");
    Ok(())
}
