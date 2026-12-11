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

    if std::env::var("SEARCH_BEAM").is_ok() {
        return run_beam(&mut r, &seed, &out_path);
    }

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

/// Beam search over the screen39 bird encounter (Q6, 2026-12-11).
/// Snapshots the runner at bird contact (default f1449), then expands
/// 12-frame action segments, keeping the best `SEARCH_BEAM_WIDTH`
/// nodes scored by (alive, kills, $0774 damage dealt, scroll
/// progress, all-enemies-clear bonus). Death = stage-09 reload entry
/// (respawn signature; $70==0 flashes at every stage-5 entry and
/// stage 01 is battle START — both falsified as death criteria by
/// probe 2026-12-11). Success = town candidate ($0706==1 or
/// $0707!=0), $0561 change, or survival to SEARCH_BEAM_END. Writes
/// the best full script to out_path in record_golden format.
fn run_beam(r: &mut Runner, seed: &[(u64, u8)], out_path: &str) -> Result<(), String> {
    let env_u64 = |k: &str, d: u64| {
        std::env::var(k)
            .ok()
            .and_then(|s| s.parse().ok())
            .unwrap_or(d)
    };
    let start = env_u64("SEARCH_BEAM_START", 1449);
    let seg = env_u64("SEARCH_BEAM_SEG", 12) as usize;
    let width = env_u64("SEARCH_BEAM_WIDTH", 24) as usize;
    let end = env_u64("SEARCH_BEAM_END", 2400);
    let actions: [u8; 13] = [
        0x80, 0x81, 0x82, 0x83, 0x90, 0x91, 0x00, 0x40, 0x41, 0x10, 0x11, 0x20, 0x21,
    ];
    // Prefix: seed transitions held until next entry.
    let mut prefix = vec![0u8; start as usize];
    {
        let mut cur = 0u8;
        let mut idx = 0usize;
        for (i, slot) in prefix.iter_mut().enumerate() {
            while idx < seed.len() && seed[idx].0 == i as u64 {
                cur = seed[idx].1;
                idx += 1;
            }
            *slot = cur;
        }
    }
    r.run_frames(&prefix, 500_000).map_err(|e| e.to_string())?;
    eprintln!(
        "beam: snapped at f{start} stage={:02x} $70={:02x} $CC={:02x}",
        r.bus.ram_byte(0x736),
        r.bus.ram_byte(0x70),
        r.bus.ram_byte(0xCC)
    );
    #[derive(Clone)]
    struct Node {
        runner: Runner,
        acts: Vec<u8>,
        /// $70 has been nonzero since snapshot (stage-5 entries reset
        /// $70=0 for 1f every time; death is a later zero-crossing).
        seen_hp: bool,
        /// Enemy slots cleared (active->$B6==0 transitions) so far.
        kills: u32,
        /// Type-weighted kill score (type13/33 kills unlock the exit).
        kill_score: i64,
        /// Cumulative enemy HP damage dealt ($0774 drops; hit gradient).
        dmg: i64,
        /// Previous frame's $0774 (shared enemy HP pool, $E2EF).
        prev774: u8,
        /// Previous frame's active-slot bitmask ($B6+s>0), for kill edges.
        prev_active: u8,
    }
    let score = |r: &Runner, kill_score: i64, dmg: i64| -> i64 {
        // Kill-reward + progress (2026-12-11: beam4 progress-only died
        // at the right edge to the type13 pair; sword kills on the
        // edge blockers must be rewarded or the beam never fights).
        let cc = i64::from(r.bus.ram_byte(0xCC));
        let scroll = i64::from(r.bus.ram_byte(0x72C)) + 256 * i64::from(r.bus.ram_byte(0x72A));
        let mut best = 255i64;
        let mut any_enemy = false;
        for s in 0..6u16 {
            if r.bus.ram_byte(0xB6 + s) > 0 {
                any_enemy = true;
                let d =
                    (i16::from(r.bus.ram_byte(0x2A + s)) - i16::from(r.bus.ram_byte(0xCC))).abs();
                best = best.min(i64::from(d));
            }
        }
        let clear_bonus = if any_enemy { 0 } else { 100_000 };
        clear_bonus + kill_score + dmg * 50 + scroll * 10 + cc - best
    };
    let active_mask = |r: &Runner| -> u8 {
        let mut m = 0u8;
        for s in 0..6u16 {
            if r.bus.ram_byte(0xB6 + s) > 0 {
                m |= 1 << s;
            }
        }
        m
    };
    let town = |r: &Runner| r.bus.ram_byte(0x706) == 1 || r.bus.ram_byte(0x707) != 0;
    let init_screen = r.bus.ram_byte(0x561);
    let write_script = |acts: &[u8]| -> Result<(), String> {
        let mut inputs = prefix.clone();
        for &a in acts {
            for _ in 0..seg {
                if (inputs.len() as u64) < end {
                    inputs.push(a);
                }
            }
        }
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
        std::fs::write(out_path, &script).map_err(|e| e.to_string())?;
        eprintln!("beam: wrote {} frames to {out_path}", inputs.len());
        Ok(())
    };
    let init_mask = active_mask(r);
    let mut beam = vec![Node {
        runner: r.clone(),
        acts: Vec::new(),
        seen_hp: r.bus.ram_byte(0x70) != 0,
        kills: 0,
        kill_score: 0,
        dmg: 0,
        prev774: r.bus.ram_byte(0x774),
        prev_active: init_mask,
    }];
    let mut frame = start;
    while frame < end {
        let this_seg = seg.min((end - frame) as usize);
        let mut cand: Vec<(i64, Node)> = Vec::new();
        let mut best_dead: Option<(i64, Node)> = None;
        for node in std::mem::take(&mut beam) {
            for &a in &actions {
                let mut nr = node.runner.clone();
                // Step frame-by-frame: death ($70==0 in stage 5) is a
                // 1-2f transient at the death transition, so segment-end
                // sampling lets nodes "die and respawn" inside a segment
                // (found 2026-12-11: first beam run gamed the check).
                // Stage-5 entry also flashes $70=0 for 1f, so death =
                // zero-crossing after $70 was seen nonzero (node.seen_hp).
                let mut dead = false;
                let mut seen_hp = node.seen_hp;
                let mut kills = node.kills;
                let mut kill_score = node.kill_score;
                let mut dmg = node.dmg;
                let mut prev774 = node.prev774;
                let mut prev_active = node.prev_active;
                let mut prev_stage = node.runner.bus.ram_byte(0x736);
                for _ in 0..this_seg {
                    nr.run_frames(&[a], 500_000).map_err(|e| e.to_string())?;
                    let hp0 = nr.bus.ram_byte(0x70) == 0;
                    let stage_now = nr.bus.ram_byte(0x736);
                    // Death = reload entry (stage 09 after leaving it).
                    // Earlier candidates falsified by probes: $70==0 in
                    // stage 5 flashes 1f at EVERY battle entry, and
                    // stage 01 is battle START (beam7 died on all actions
                    // within 25f via encounter re-init from the f5600
                    // snapshot). Respawn reload is the objective-level
                    // failure for the town search.
                    if stage_now == 9 && prev_stage != 9 && frame > start {
                        dead = true;
                        break;
                    }
                    if !hp0 {
                        seen_hp = true;
                    }
                    prev_stage = stage_now;
                    let cur_active = active_mask(&nr);
                    let cleared = prev_active & !cur_active;
                    kills += cleared.count_ones();
                    // Type-weighted: edge type13s and bird33 unlock the
                    // exit (6000/20000); children 3000 (beam5 baseline).
                    for s in 0..6u16 {
                        if cleared & (1 << s) != 0 {
                            kill_score += match nr.bus.ram_byte(0xA1 + s) {
                                33 => 20_000,
                                13 => 6_000,
                                _ => 3_000,
                            };
                        }
                    }
                    prev_active = cur_active;
                    let cur774 = nr.bus.ram_byte(0x774);
                    if cur774 < prev774 {
                        dmg += i64::from(prev774 - cur774);
                    }
                    prev774 = cur774;
                }
                let mut acts = node.acts.clone();
                acts.push(a);
                if town(&nr) {
                    eprintln!(
                        "beam: TOWN CANDIDATE at f{} (score {})",
                        frame + this_seg as u64,
                        score(&nr, kill_score, dmg)
                    );
                    write_script(&acts)?;
                    return Ok(());
                }
                if nr.bus.ram_byte(0x561) != init_screen {
                    eprintln!(
                        "beam: NEW SCREEN ${:02x} (was ${init_screen:02x}) at f{} (score {})",
                        nr.bus.ram_byte(0x561),
                        frame + this_seg as u64,
                        score(&nr, kill_score, dmg)
                    );
                    write_script(&acts)?;
                    return Ok(());
                }
                let cand_node = Node {
                    runner: nr,
                    acts,
                    seen_hp,
                    kills,
                    kill_score,
                    dmg,
                    prev774,
                    prev_active,
                };
                if dead {
                    let s = i64::try_from(frame).unwrap_or(0) * 1000 + i64::from(kills);
                    if best_dead.as_ref().is_none_or(|(bs, _)| s > *bs) {
                        best_dead = Some((s, cand_node));
                    }
                } else {
                    let s = score(&cand_node.runner, cand_node.kill_score, cand_node.dmg);
                    cand.push((s, cand_node));
                }
            }
        }
        if cand.is_empty() {
            if let Some((df, node)) = best_dead {
                eprintln!("beam: all nodes dead; best death frame ~f{df}");
                write_script(&node.acts)?;
            }
            return Ok(());
        }
        cand.sort_by_key(|x| std::cmp::Reverse(x.0));
        eprintln!(
            "beam f{}: best score {} hp={:02x} kills={} dmg={} alive={}",
            frame + this_seg as u64,
            cand[0].0,
            cand[0].1.runner.bus.ram_byte(0x70),
            cand[0].1.kills,
            cand[0].1.dmg,
            cand.len()
        );
        cand.truncate(width);
        beam = cand.into_iter().map(|(_, n)| n).collect();
        frame += this_seg as u64;
    }
    eprintln!("beam: survived to f{end}");
    if let Some(best) = beam.first() {
        write_script(&best.acts)?;
    }
    Ok(())
}
