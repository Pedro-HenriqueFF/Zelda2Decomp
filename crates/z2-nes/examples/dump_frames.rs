//! Dump per-frame memory regions for the independent-oracle cross-check
//! (tools/oracle/). Record layout per frame, fixed order:
//! RAM 2048 | SRAM 8192 | logical nametables $2000-$2FFF 4096 | palette 32 | OAM 256.
//! Usage: cargo run -p z2-nes --example dump_frames -- <frames> <out.bin> [start_frame]
//! `start_frame`: from this frame on, Start is held (NES byte 0x08); omit for zero input.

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
    let frames: usize = args.first().and_then(|s| s.parse().ok()).unwrap_or(120);
    let out = args
        .get(1)
        .cloned()
        .unwrap_or_else(|| "build/oracle/ours.bin".to_string());
    let start_frame: usize = args
        .get(2)
        .and_then(|s| s.parse().ok())
        .unwrap_or(usize::MAX);

    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    rom.verify_expected_hash().map_err(|e| e.to_string())?;
    if let Some(parent) = PathBuf::from(&out).parent() {
        std::fs::create_dir_all(parent).map_err(|e| e.to_string())?;
    }
    let mut buf: Vec<u8> = Vec::with_capacity(frames * (2048 + 8192 + 4096 + 32 + 256));
    let mut fb_buf: Vec<u8> = Vec::with_capacity(frames * 256 * 240);
    let mut runner = Runner::new(rom);
    for frame in 0..frames {
        let input: u8 = if frame >= start_frame { 0x08 } else { 0x00 };
        let trace = runner
            .run_frames(&[input], 500_000)
            .map_err(|e| e.to_string())?;
        let rec = trace.first().ok_or("missing frame record")?;
        if frame == 0 || frame % 30 == 0 || frame + 1 == frames {
            eprintln!(
                "frame {} digest {:#018x} pc {:#06x}",
                frame, rec.state_digest, rec.pc
            );
        }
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
    let fb_out = format!("{out}.fb");
    std::fs::write(&fb_out, &fb_buf).map_err(|e| e.to_string())?;
    eprintln!("wrote framebuffer {} bytes to {fb_out}", fb_buf.len());
    eprintln!("wrote {} bytes ({} frames) to {out}", buf.len(), frames);
    Ok(())
}
