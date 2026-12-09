//! Diagnostic: dump port framebuffers per frame (palette indices).
//! Usage: cargo run -p z2-core --example dump_frames -- <frames> <out.fb> [start_pulse|-1]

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
        .unwrap_or_else(|| "build/oracle/port.fb".to_string());
    let pulse_arg = args.get(2).cloned().unwrap_or_default();
    let pulse_at: i64 = pulse_arg.parse().unwrap_or(-1);
    let mut script: Vec<(usize, u8)> = Vec::new();
    if pulse_arg.contains(':') {
        for part in pulse_arg.split(',') {
            if let Some((f, b)) = part.split_once(':') {
                if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                    script.push((f, b));
                }
            }
        }
        script.sort_by_key(|(f, _)| *f);
    }
    let (prg, chr) = load_rom()?;
    let mut core = Core::new(prg, chr);
    let mut buf = Vec::with_capacity(frames * 256 * 240);
    let mut regions = Vec::with_capacity(frames * 14624);
    let mut cur: u8 = 0;
    let mut sidx = 0;
    for f in 0..frames {
        while sidx < script.len() && script[sidx].0 == f {
            cur = script[sidx].1;
            sidx += 1;
        }
        let input = if !script.is_empty() {
            Input::from_nes_byte(cur)
        } else if pulse_at >= 0 && (f as i64) >= pulse_at && (f as i64) < pulse_at + 3 {
            Input::from_nes_byte(0x08)
        } else {
            Input::EMPTY
        };
        let fb = core.step_frame(input);
        buf.extend_from_slice(fb.as_slice());
        let m = core.machine();
        regions.extend_from_slice(&m.ram);
        regions.extend_from_slice(&m.sram);
        regions.extend_from_slice(&m.logical_nametables());
        regions.extend_from_slice(m.palette());
        regions.extend_from_slice(&m.oam);
    }
    if let Some(parent) = PathBuf::from(&out).parent() {
        std::fs::create_dir_all(parent).map_err(|e| e.to_string())?;
    }
    std::fs::write(&out, &buf).map_err(|e| e.to_string())?;
    let regions_out = out.replace(".fb", ".bin");
    std::fs::write(&regions_out, &regions).map_err(|e| e.to_string())?;
    eprintln!("wrote {} bytes to {out}", buf.len());
    Ok(())
}
