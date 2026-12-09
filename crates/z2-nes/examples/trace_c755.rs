//! Diagnostic: log $C755/$C89D interpreter entries, $C819 dispatch
//! targets, $C82B placement calls, and SRAM buffers after $C755 returns.
//! Usage: trace_c755 <from_frame> <to_frame> <script> [c82b]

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

fn word(r: &Runner, lo: u16, hi: u16) -> u16 {
    u16::from(r.bus.ram_byte(lo)) | (u16::from(r.bus.ram_byte(hi)) << 8)
}

fn main() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let from: u64 = args.first().and_then(|s| s.parse().ok()).unwrap_or(460);
    let to: u64 = args.get(1).and_then(|s| s.parse().ok()).unwrap_or(700);
    let spec = args.get(2).cloned().unwrap_or_default();
    let log_c82b = args.get(3).is_some_and(|s| s == "c82b");
    let mut script: Vec<(u64, u8)> = Vec::new();
    for part in spec.split(',') {
        if let Some((f, b)) = part.split_once(':') {
            if let (Ok(f), Ok(b)) = (f.parse(), u8::from_str_radix(b, 16)) {
                script.push((f, b));
            }
        }
    }
    script.sort_by_key(|(f, _)| *f);
    let rom = Rom::parse(&find_rom()?).map_err(|e| e.to_string())?;
    let mut r = Runner::new(rom);
    let mut input: u8 = 0;
    let mut sidx = 0usize;
    let mut prev_pc: u16 = 0;
    let mut c82b_count = 0u64;
    loop {
        let frame = r.bus.frames_completed;
        if frame > to {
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
        let pc = r.cpu.pc;
        if frame >= from && frame >= 580 && prev_pc == 0xd397 {
            println!(
                "f{} D385 dispatch -> {:#06x} ($0C={:#06x}) $0730={:#04x} $0731={:#04x} $010A={} $0717={} bank={}",
                frame, pc, word(&r, 0x0c, 0x0d), r.bus.ram_byte(0x730),
                r.bus.ram_byte(0x731), r.bus.ram_byte(0x10a), r.bus.ram_byte(0x717),
                r.bus.mapper.prg_bank_reg()
            );
        }
        if frame >= from {
            match pc {
                0xc755 | 0xc89d if prev_pc != pc => {
                    let d4 = word(&r, 0xd4, 0xd5);
                    let rec: Vec<String> = (0..16)
                        .map(|i| format!("{:02x}", r.bus.cpu_peek(d4.wrapping_add(i))))
                        .collect();
                    println!(
                        "f{} ENTER {:#06x} from {:#06x} D4={:#06x} D6={:#06x} $0707={} $0561={} bank={} rec={}",
                        frame, pc, prev_pc, d4, word(&r, 0xd6, 0xd7),
                        r.bus.ram_byte(0x707), r.bus.ram_byte(0x561),
                        r.bus.mapper.prg_bank_reg(), rec.join(" ")
                    );
                }
                0xc912 | 0xc927 if prev_pc != pc => {
                    println!(
                        "f{} ENTER {:#06x} $0730={:#04x} $0731={:#04x} $010A={} $0717={} bank={}",
                        frame,
                        pc,
                        r.bus.ram_byte(0x730),
                        r.bus.ram_byte(0x731),
                        r.bus.ram_byte(0x10a),
                        r.bus.ram_byte(0x717),
                        r.bus.mapper.prg_bank_reg()
                    );
                }
                0xc819 if prev_pc != pc => {
                    let idx = r.bus.ram_byte(0x707);
                    let base = 0xc81f + u16::from(idx) * 2;
                    let tgt = u16::from(r.bus.cpu_peek(base))
                        | (u16::from(r.bus.cpu_peek(base + 1)) << 8);
                    let tb: Vec<String> = (0..8)
                        .map(|i| format!("{:02x}", r.bus.cpu_peek(tgt.wrapping_add(i))))
                        .collect();
                    println!(
                        "f{} C819 dispatch $0707={} -> {:#06x} bytes={} bank={}",
                        frame,
                        idx,
                        tgt,
                        tb.join(" "),
                        r.bus.mapper.prg_bank_reg()
                    );
                }
                0xc82b if prev_pc != pc => {
                    c82b_count += 1;
                    if log_c82b {
                        let c = word(&r, 0x0c, 0x0d);
                        let look: Vec<String> = (0..16)
                            .map(|i| format!("{:02x}", r.bus.cpu_peek(c.wrapping_add(i))))
                            .collect();
                        println!(
                            "f{} C82B#{} $0731={:#04x} $0486={:#04x} $010B={} $0A={} $0E={:#06x} $0C={:#06x} look={}",
                            frame, c82b_count, r.bus.ram_byte(0x731), r.bus.ram_byte(0x486),
                            r.bus.ram_byte(0x10b), r.bus.ram_byte(0x0a),
                            word(&r, 0x0e, 0x0f), c, look.join(" ")
                        );
                    }
                }
                _ => {}
            }
            // $C755 returns via rts at $C818: detect leaving it.
            if prev_pc == 0xc818 && pc != 0xc818 {
                let s = r.bus.sram();
                let nz4 = [0x6000usize, 0x60d0, 0x61a0, 0x6270]
                    .into_iter()
                    .map(|b| {
                        s[b - 0x6000..b - 0x6000 + 0xd0]
                            .iter()
                            .filter(|&&x| x != 0x40 && x != 0x42)
                            .count()
                    })
                    .collect::<Vec<_>>();
                println!(
                    "f{} C755 RETURN to {:#06x} $072E={} $010A={} $010B={} sram-nonfill={:?} sram6000-16={}",
                    frame, pc, r.bus.ram_byte(0x72e), r.bus.ram_byte(0x10a), r.bus.ram_byte(0x10b),
                    nz4,
                    s[0..16].iter().map(|x| format!("{x:02x}")).collect::<Vec<_>>().join(" ")
                );
            }
        }
        prev_pc = pc;
        let cycles = r.cpu.step(&mut r.bus).map_err(|e| e.to_string())?;
        let stall = r.bus.take_dma_stall();
        r.bus.tick(u64::from(cycles) + stall);
    }
    println!("total C82B calls: {c82b_count}");
    Ok(())
}
