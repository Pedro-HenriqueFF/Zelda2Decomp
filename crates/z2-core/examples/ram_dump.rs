//! Diagnostic: replay a transition script through the port and dump
//! work RAM (2048B/frame) for diffing against z2-nes probe dumps.
//! Usage: cargo run -p z2-core --example ram_dump -- <frames> <out.bin> <script>

use std::path::PathBuf;
use z2_core::{Core, Input};

fn load_rom() -> Result<(Vec<u8>, Vec<u8>), String> {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let rd = std::fs::read_dir(&root).map_err(|e| e.to_string())?;
    for entry in rd.flatten() {
        let path = entry.path();
        if path.extension().is_some_and(|e| e == "nes") {
            let bytes = std::fs::read(&path).map_err(|e| e.to_string())?;
            if bytes.len() == 262160 {
                return Ok((
                    bytes[16..16 + 131072].to_vec(),
                    bytes[16 + 131072..16 + 262144].to_vec(),
                ));
            }
        }
    }
    Err("no ROM".to_string())
}

fn main() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let frames: usize = args.first().and_then(|s| s.parse().ok()).unwrap_or(180);
    let out = args
        .get(1)
        .cloned()
        .unwrap_or_else(|| "ram.bin".to_string());
    let spec = args.get(2).cloned().unwrap_or_default();
    let mut changes: Vec<(usize, u8)> = Vec::new();
    for part in spec.split(',') {
        if let Some((f, b)) = part.split_once(':') {
            if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                changes.push((f, b));
            }
        }
    }
    changes.sort_by_key(|(f, _)| *f);
    let (prg, chr) = load_rom()?;
    let mut core = Core::new(prg, chr);
    let mut cur = 0u8;
    let mut idx = 0usize;
    let mut buf = Vec::with_capacity(frames * 14624);
    for f in 0..frames {
        while idx < changes.len() && changes[idx].0 == f {
            cur = changes[idx].1;
            idx += 1;
        }
        core.step_frame(Input::from_nes_byte(cur));
        let m = core.machine();
        buf.extend_from_slice(&m.ram[..]);
        buf.extend_from_slice(&m.sram[..]);
        buf.extend_from_slice(&m.logical_nametables());
        buf.extend_from_slice(m.palette());
        buf.extend_from_slice(&m.oam[..]);
    }
    std::fs::write(&out, &buf).map_err(|e| e.to_string())?;
    eprintln!("wrote {frames} frames to {out}");
    Ok(())
}
