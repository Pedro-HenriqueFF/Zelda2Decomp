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
    let pulse_at: i64 = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(-1);
    let (prg, chr) = load_rom()?;
    let mut core = Core::new(prg, chr);
    let mut buf = Vec::with_capacity(frames * 256 * 240);
    for f in 0..frames {
        let input = if pulse_at >= 0 && (f as i64) >= pulse_at && (f as i64) < pulse_at + 3 {
            Input::from_nes_byte(0x08)
        } else {
            Input::EMPTY
        };
        let fb = core.step_frame(input);
        buf.extend_from_slice(fb.as_slice());
    }
    if let Some(parent) = PathBuf::from(&out).parent() {
        std::fs::create_dir_all(parent).map_err(|e| e.to_string())?;
    }
    std::fs::write(&out, &buf).map_err(|e| e.to_string())?;
    eprintln!("wrote {} bytes to {out}", buf.len());
    Ok(())
}
