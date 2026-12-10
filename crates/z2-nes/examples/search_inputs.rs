//! Reactive input-search harness (Q2 trace tooling).
//!
//! Replays a seed script (default: the minimal-walk name-entry script),
//! then drives the game with a per-screen greedy direction policy:
//! hold a direction while Link's screen position/scroll advances, rotate
//! direction when blocked for 90 frames, pulse attack when an enemy slot
//! is active. Prints screen transitions; stops early if a candidate town
//! screen (mode $0706==1 or $0707!=0 after gameplay entry) is reached.
//! Writes the full per-frame input script (record_golden format) to the
//! output file so a golden can be recorded/replayed from it verbatim.
//!
//! Usage: search_inputs <max_frames> [seed_script] [out_script.txt]
//! Seed script format: "150:08,153:00,..." (byte held until next entry).

use std::path::PathBuf;
use z2_nes::rom::Rom;
use z2_nes::trace::Runner;

fn find_rom() -> Result<Vec<u8>, String> {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let rd = std::fs::read_dir(&root).map_err(|e| e.to_string())?;
    for entry in rd.flatten() {
        let path = entry.path();
        if path.extension().is_some_and(|ext| ext == "nes") {
            return Ok(std::fs::read(&path).map_err(|e| e.to_string())?);
        }
    }
    Err("no .nes ROM at repo root".to_string())
}

// NES joypad byte bits (as consumed by Runner::bus.set_input).
const BTN_A: u8 = 0x01;
const BTN_UP: u8 = 0x10;
const BTN_DOWN: u8 = 0x20;
const BTN_LEFT: u8 = 0x40;
const BTN_RIGHT: u8 = 0x80;
const DIRS: [u8; 4] = [BTN_RIGHT, BTN_UP, BTN_LEFT, BTN_DOWN];

const SEED_DEFAULT: &str = "150:08,153:00,180:08,183:00,250:01,255:00,270:01,275:00,290:01,295:00,320:04,325:00,340:04,345:00,360:04,365:00,380:08,383:00,460:08,463:00,700:80";
const SEED_END: u64 = 700;

fn main() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let max_frames: u64 = args.first().and_then(|s| s.parse().ok()).unwrap_or(20000);
    let seed_spec = args
        .get(1)
        .cloned()
        .unwrap_or_else(|| SEED_DEFAULT.to_string());
    let out_path = args
        .get(2)
        .cloned()
        .unwrap_or_else(|| "/tmp/opencode/search_script.txt".to_string());

    let mut seed: Vec<(u64, u8)> = Vec::new();
    for part in seed_spec.split(',') {
        if let Some((f, b)) = part.split_once(':') {
            if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                seed.push((f, b));
            }
        }
    }
    seed.sort_by_key(|(f, _)| *f);

    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    rom.verify_expected_hash().map_err(|e| e.to_string())?;
    let mut r = Runner::new(rom);

    let mut inputs: Vec<u8> = Vec::new();
    let mut seed_input: u8 = 0;
    let mut seed_idx = 0usize;
    let mut dir_idx = 0usize;
    let mut last_progress: (u8, u8, u8, u8) = (0, 0, 0, 0);
    let mut frames_no_progress = 0u32;
    let mut attack_cd = 0u32;
    let mut prev_screen: u16 = u16::MAX;
    let mut deaths = 0u32;
    let mut dead_frames = 0u32;

    for frame in 0..max_frames {
        let input: u8;
        if frame < SEED_END {
            while seed_idx < seed.len() && seed[seed_idx].0 == frame {
                seed_input = seed[seed_idx].1;
                seed_idx += 1;
            }
            input = seed_input;
        } else {
            let screen = u16::from(r.bus.ram_byte(0x561));
            let pos = (
                r.bus.ram_byte(0x29),
                r.bus.ram_byte(0xCC),
                r.bus.ram_byte(0x72C),
                r.bus.ram_byte(0x72A),
            );
            if pos != last_progress {
                last_progress = pos;
                frames_no_progress = 0;
            } else {
                frames_no_progress += 1;
            }
            if frames_no_progress > 90 {
                dir_idx = (dir_idx + 1) % DIRS.len();
                frames_no_progress = 0;
                eprintln!("f{frame}: blocked, rotate -> dir {dir_idx}");
            }
            let walking = r.bus.ram_byte(0x736) == 11;
            let mut inp = if walking { DIRS[dir_idx] } else { 0 };
            if attack_cd > 0 {
                attack_cd -= 1;
            }
            let enemy_active = (0xB6..=0xBB).any(|a| r.bus.ram_byte(a) != 0);
            if walking && enemy_active && attack_cd == 0 {
                inp |= BTN_A;
                attack_cd = 30;
            }
            input = inp;
            let _ = screen;
        }
        inputs.push(input);
        r.run_frames(&[input], 100_000).map_err(|e| e.to_string())?;

        if frame >= SEED_END {
            let screen = u16::from(r.bus.ram_byte(0x561));
            let m0706 = r.bus.ram_byte(0x706);
            let m0707 = r.bus.ram_byte(0x707);
            let stage = r.bus.ram_byte(0x736);
            if screen != prev_screen {
                eprintln!("f{frame}: screen {screen} (prev {prev_screen}) $0706={m0706} $0707={m0707} stage={stage}");
                prev_screen = screen;
                dir_idx = 0;
                frames_no_progress = 0;
                if m0706 == 1 || m0707 != 0 {
                    eprintln!(
                        "f{frame}: TOWN CANDIDATE screen={screen} $0706={m0706} $0707={m0707}"
                    );
                    break;
                }
            }
            if r.bus.ram_byte(0x70) == 0 && stage == 5 {
                dead_frames += 1;
                if dead_frames == 2 {
                    deaths += 1;
                    eprintln!("f{frame}: death #{deaths} (screen {screen})");
                }
            } else {
                dead_frames = 0;
            }
            if deaths > 4 {
                eprintln!("stopping after {deaths} deaths");
                break;
            }
        }
    }

    // Compress to record_golden script format (byte held until next entry).
    let mut script = String::new();
    let mut prev: Option<u8> = None;
    for (f, b) in inputs.iter().enumerate() {
        if prev != Some(*b) {
            if !script.is_empty() {
                script.push(',');
            }
            script.push_str(&format!("{f}:{b:02x}"));
            prev = Some(*b);
        }
    }
    std::fs::write(&out_path, &script).map_err(|e| e.to_string())?;
    eprintln!(
        "wrote {} frames ({} script entries) to {out_path}; final screen={} deaths={deaths}",
        inputs.len(),
        script.split(',').count(),
        prev_screen
    );
    Ok(())
}
