//! Reactive input-search harness (Q2 trace tooling).
//!
//! Replays a seed script (default: the minimal-walk name-entry script),
//! then drives the game with a per-screen greedy direction policy:
//! hold a direction (also through encounter/battle load stages — a zero
//! input soft-locks them), rotate direction when blocked for 90 walking
//! frames. Prints screen/stage transitions; stops early if a candidate
//! town screen (mode $0706==1 or $0707!=0 after gameplay entry) is
//! reached. Writes the full per-frame input script (record_golden
//! format) to the output file so a golden can be recorded/replayed
//! from it verbatim.
//!
//! Usage: search_inputs <max_frames> [seed_script] [out_script.txt]
//! Seed script format: "150:08,153:00,..." (byte held until next entry).
//! Empty seed argument = default seed.
//!
//! Env experiment knobs (all off by default):
//!   SEARCH_PROBE=1        dump Link/enemy RAM every 10f in walk stages
//!   SEARCH_STAGE5=<hex>   joypad byte forced during stage 5
//!   SEARCH_STAGE5_PULSE=1 sword pulses during stage 5
//!   SEARCH_FIRST=<hex>    first direction tried on each new screen
//!   SEARCH_JUMP_AT=<hex>  strike once $CC crosses this in walk
//!   SEARCH_JUMP_COMBO=<hex>  joypad byte for that strike (default 11=Up+A)
//!   SEARCH_ATK_DELAY=<n>  extra A-only strike n frames after jump
//!   SEARCH_WALK_A=1       hold sword while walking with enemy active
//!   SEARCH_FIRST39=<hex>  first direction on screen 39 (bird avoidance)
//!
//! Findings 2026-12-10 (screen39 bird): seed+hold reproduces the golden
//! spawn->39 transition (f1305), then the bird encounter (stage 11
//! contact f1449 -> stages 16,1,2,3,4,5) kills Link at ~f1632 under
//! every tried policy: passive, A-hold, Right+A, sword pulses, B-jump
//! hold, jump-attacks at $CC=60..E0, Up+A variants, stage5 overrides
//! 01/03/11/20/40/81. A-hold/zero-input freezes stage 5 forever (needs
//! direction held). Town entry needs frame-timed combat search or a
//! stage-9-window study — see STATUS Limitations.
//!
//! Update 2026-12-10 (fine sweep): $CC thresholds step-8 (70..F0),
//! combos 02/03/11/21, attack delays 0-20f, held walk sword, stage5
//! 21/82 — death frame invariant (~f1632/f1645). Avoidance works:
//! SEARCH_FIRST39=10/40 exits screen39 back to spawn alive. Remaining
//! hypotheses: stage-9/10 window inputs, entry-state variants, beam
//! search. See STATUS Limitations.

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

// NES joypad byte bits (as consumed by Runner::bus.set_input).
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
    let seed_spec = match args.get(1) {
        Some(s) if !s.is_empty() => s.clone(),
        _ => SEED_DEFAULT.to_string(),
    };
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
    let mut dir_idx: usize;
    let mut last_progress: (u8, u8, u8, u8) = (0, 0, 0, 0);
    let mut frames_no_progress = 0u32;
    let mut prev_screen: u16 = u16::MAX;
    let mut prev_stage_now: u8 = 0xFF;
    let mut nonwalk_frames: u32 = 0;
    let mut deaths = 0u32;
    let mut dead_frames = 0u32;
    let probe = std::env::var("SEARCH_PROBE").is_ok();
    let stage5_pulse = std::env::var("SEARCH_STAGE5_PULSE").is_ok();
    // Per-screen first direction override (screen 39 bird-avoidance tests).
    let first39_idx = std::env::var("SEARCH_FIRST39")
        .ok()
        .and_then(|s| u8::from_str_radix(&s, 16).ok())
        .and_then(|b| DIRS.iter().position(|d| *d == b));
    let jump_combo: u8 = std::env::var("SEARCH_JUMP_COMBO")
        .ok()
        .and_then(|s| u8::from_str_radix(&s, 16).ok())
        .unwrap_or(0x11);
    let jump_at: Option<u8> = std::env::var("SEARCH_JUMP_AT")
        .ok()
        .and_then(|s| u8::from_str_radix(&s, 16).ok());
    let mut jump_fired = false;
    let mut jump_frame: u64 = 0;
    let walk_a_hold = std::env::var("SEARCH_WALK_A").is_ok();
    let atk_delay: u64 = std::env::var("SEARCH_ATK_DELAY")
        .ok()
        .and_then(|s| s.parse().ok())
        .unwrap_or(0);
    let stage5_override: Option<u8> = std::env::var("SEARCH_STAGE5")
        .ok()
        .and_then(|s| u8::from_str_radix(&s, 16).ok());
    // First direction tried on each new screen (SEARCH_FIRST=<hex joypad>).
    let first_idx = std::env::var("SEARCH_FIRST")
        .ok()
        .and_then(|s| u8::from_str_radix(&s, 16).ok())
        .and_then(|b| DIRS.iter().position(|d| *d == b))
        .unwrap_or(0);
    dir_idx = first_idx;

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
            // Rotate only while walking (stages 9/11): rotating during
            // battle/load stages flips Link into the enemy (death loop
            // found 2026-12-10). The golden holds Right through battles.
            let stage_pre = r.bus.ram_byte(0x736);
            if frames_no_progress > 90 && (stage_pre == 9 || stage_pre == 11) {
                dir_idx = (dir_idx + 1) % DIRS.len();
                frames_no_progress = 0;
                eprintln!("f{frame}: blocked, rotate -> dir {dir_idx}");
            }
            let stage_now = r.bus.ram_byte(0x736);
            if probe && (stage_now == 9 || stage_now == 11) && frame % 10 == 0 {
                let slots: Vec<String> = (0..6u16)
                    .map(|s| {
                        format!(
                            "[{} st={:02x} x={:02x} y={:02x}]",
                            s,
                            r.bus.ram_byte(0xB6 + s),
                            r.bus.ram_byte(0x4E + s),
                            r.bus.ram_byte(0x2A + s)
                        )
                    })
                    .collect();
                eprintln!(
                    "f{frame} PROBE $70={:02x} $73={:02x} $74={:02x} $29={:02x} $CC={:02x} $72A={:02x} $72C={:02x} {}",
                    r.bus.ram_byte(0x70),
                    r.bus.ram_byte(0x73),
                    r.bus.ram_byte(0x74),
                    r.bus.ram_byte(0x29),
                    r.bus.ram_byte(0xCC),
                    r.bus.ram_byte(0x72A),
                    r.bus.ram_byte(0x72C),
                    slots.join(" ")
                );
            }
            if stage_now != prev_stage_now {
                eprintln!("f{frame}: stage {prev_stage_now}->{stage_now} screen={screen}");
                prev_stage_now = stage_now;
            }
            // Always hold the current direction: encounter/battle load
            // stages (16,1,2,3,4,5) ignore a zero input badly — freezing
            // input there soft-locks the battle (found 2026-12-10: death
            // at f991, stage 5 forever). The golden holds Right through.
            let mut inp = DIRS[dir_idx];
            if stage_now == 5 && r.bus.ram_byte(0x70) == 0 {
                nonwalk_frames += 1;
            } else {
                nonwalk_frames = 0;
            }
            if nonwalk_frames > 240 && nonwalk_frames % 60 < 5 {
                inp = 0x08; // Start (joypad bit3) — confirm CONTINUE if truly dead
            }
            // Stage-5 (encounter battle) input override for experiments:
            // SEARCH_STAGE5=<hex byte>. Defaults to holding direction.
            // Findings 2026-12-10: A-hold freezes stage 5 forever;
            // Right+A and walk-stage pulses die identically to passive.
            if stage_now == 5 {
                if let Some(b) = stage5_override {
                    inp = b;
                }
                if stage5_pulse && frame % 12 < 3 {
                    inp |= 0x01; // sword edge pulses while moving
                }
            }
            // Timed jump-attack (A+B) in walk stages once Link X ($CC)
            // crosses SEARCH_JUMP_AT while an enemy slot is active.
            let walking_now = stage_now == 9 || stage_now == 11;
            let enemy_active = (0xB6..=0xBB).any(|a| r.bus.ram_byte(a) != 0);
            if walking_now && enemy_active && !jump_fired {
                if jump_at.is_some_and(|t| r.bus.ram_byte(0xCC) >= t) {
                    inp |= jump_combo; // default Up+A (0x11), env SEARCH_JUMP_COMBO
                    jump_fired = true;
                    jump_frame = frame;
                    eprintln!("f{frame}: jump-attack at $CC={:02x}", r.bus.ram_byte(0xCC));
                }
            } else if !enemy_active {
                jump_fired = false;
            }
            if atk_delay > 0 && frame == jump_frame + atk_delay && walking_now {
                inp |= 0x01; // delayed mid-air sword strike
            }
            if walk_a_hold && walking_now && enemy_active {
                inp |= 0x01; // held sword during walk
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
                dir_idx = first_idx;
                if screen == 39 {
                    if let Some(i) = first39_idx {
                        dir_idx = i;
                    }
                }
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
