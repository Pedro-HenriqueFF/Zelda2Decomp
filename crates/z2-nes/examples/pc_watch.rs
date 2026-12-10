//! PC-hit evidence for asm entry analysis (overlap-debt regions etc.).
//!
//! Replays a fixed input script (default: minimal-walk script, byte held
//! until next entry) while counting instruction fetches inside watched
//! CPU ranges, keyed by (PRG bank, addr) with first-hit frame. Distinct
//! hit addresses inside a "data" region reveal true entry points (and
//! fallthrough paths) that static xref cannot see.
//!
//! Usage: pc_watch <frames> [seed_spec|""] [lo-hi ...]
//! Default ranges: the 4 remaining DEBT regions
//!   962E-9677 9678-971E 9D7B-9D90 A830-A859

use std::collections::BTreeMap;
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

const SEED_DEFAULT: &str = "150:08,153:00,180:08,183:00,250:01,255:00,270:01,275:00,290:01,295:00,320:04,325:00,340:04,345:00,360:04,365:00,380:08,383:00,460:08,463:00,700:80";

fn parse_spec(spec: &str, frames: usize) -> Vec<u8> {
    let mut changes: Vec<(usize, u8)> = Vec::new();
    for part in spec.split(',') {
        if let Some((f, b)) = part.split_once(':') {
            if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                changes.push((f, b));
            }
        }
    }
    changes.sort_by_key(|(f, _)| *f);
    let mut inputs = vec![0u8; frames];
    let mut cur = 0u8;
    let mut idx = 0;
    for (f, inp) in inputs.iter_mut().enumerate() {
        while idx < changes.len() && changes[idx].0 == f {
            cur = changes[idx].1;
            idx += 1;
        }
        *inp = cur;
    }
    inputs
}

fn parse_range(s: &str) -> Option<(u16, u16)> {
    let (lo, hi) = s.split_once('-')?;
    Some((
        u16::from_str_radix(lo.trim_start_matches('$'), 16).ok()?,
        u16::from_str_radix(hi.trim_start_matches('$'), 16).ok()?,
    ))
}

fn main() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let frames: usize = args.first().and_then(|s| s.parse().ok()).unwrap_or(2400);
    let spec = match args.get(1) {
        Some(s) if !s.is_empty() => s.clone(),
        _ => SEED_DEFAULT.to_string(),
    };
    let mut ranges: Vec<(u16, u16)> = args.iter().skip(2).filter_map(|s| parse_range(s)).collect();
    if ranges.is_empty() {
        ranges = vec![
            (0x962E, 0x9677),
            (0x9678, 0x971E),
            (0x9D7B, 0x9D90),
            (0xA830, 0xA859),
        ];
    }

    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    rom.verify_expected_hash().map_err(|e| e.to_string())?;
    let mut r = Runner::new(rom);
    r.set_pc_watch(ranges.clone());
    let inputs = parse_spec(&spec, frames);
    r.run_frames(&inputs, 100_000).map_err(|e| e.to_string())?;

    let hits: &BTreeMap<(u8, u16), (u64, u64)> = r.pc_watch_hits();
    for &(lo, hi) in &ranges {
        let in_range: Vec<((u8, u16), (u64, u64))> = hits
            .iter()
            .filter(|((_, addr), _)| *addr >= lo && *addr <= hi)
            .map(|(k, v)| (*k, *v))
            .collect();
        let total: u64 = in_range.iter().map(|(_, (c, _))| *c).sum();
        println!(
            "range ${lo:04X}-${hi:04X}: {total} hits, {} distinct addrs",
            in_range.len()
        );
        for ((bank, addr), (count, first)) in &in_range {
            println!("  bank{bank} ${addr:04X}: {count} hits, first f{first}");
        }
    }
    Ok(())
}
