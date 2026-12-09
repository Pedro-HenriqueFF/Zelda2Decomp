//! Diagnostic: watch writes to the $0300 stream-buffer page during a
//! scripted run; per frame report writer PCs, address range, count,
//! and $D2EC upload entries (parsed blocks).
//! Usage: trace_stream <from_frame> <to_frame> <script>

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

fn word(r: &Runner, lo: u16, hi: u16) -> u16 {
    u16::from(r.bus.ram_byte(lo)) | (u16::from(r.bus.ram_byte(hi)) << 8)
}

fn parse_blocks(r: &Runner, start: u16) -> String {
    let read = |a: u16| {
        if a >= 0x8000 {
            r.bus.cpu_peek(a)
        } else {
            r.bus.ram_byte(a)
        }
    };
    let mut ptr = start;
    let mut out: Vec<String> = Vec::new();
    for _ in 0..8 {
        let tag = read(ptr);
        if tag == 0xFF {
            out.push("END".to_string());
            break;
        }
        if tag == 0x4C {
            let lo = read(ptr.wrapping_add(1));
            let hi = read(ptr.wrapping_add(2));
            out.push(format!("JMP${:02x}{:02x}", hi, lo));
            ptr = u16::from_le_bytes([lo, hi]);
            continue;
        }
        let lo = read(ptr.wrapping_add(1));
        let ctrl = read(ptr.wrapping_add(2));
        let n: u16 = if ctrl & 0x3F == 0 {
            256
        } else {
            u16::from(ctrl & 0x3F)
        };
        let d0 = read(ptr.wrapping_add(3));
        out.push(format!(
            "blk${:02x}{:02x}c{:02x}n{}d{:02x}",
            tag, lo, ctrl, n, d0
        ));
        ptr = ptr.wrapping_add(3).wrapping_add(n);
    }
    out.join(" ")
}

fn main() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let from: u64 = args.first().and_then(|s| s.parse().ok()).unwrap_or(580);
    let to: u64 = args.get(1).and_then(|s| s.parse().ok()).unwrap_or(700);
    let spec = args.get(2).cloned().unwrap_or_default();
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
    let wlo: u16 = args
        .get(3)
        .and_then(|s| u16::from_str_radix(s.trim_start_matches("0x"), 16).ok())
        .unwrap_or(0x300);
    let whi: u16 = args
        .get(4)
        .and_then(|s| u16::from_str_radix(s.trim_start_matches("0x"), 16).ok())
        .unwrap_or(0x3FF);
    r.bus.write_watch = Some((wlo, whi));
    r.bus.log_ppu_writes = true;
    let mut input: u8 = 0;
    let mut sidx = 0usize;
    let mut prev_pc: u16 = 0;
    let mut last736: u8 = 0;
    let mut wr_by_pc: std::collections::BTreeMap<u16, u32> = std::collections::BTreeMap::new();
    let mut cur_frame_flush: u64 = 0;
    let mut cur_frame = 0u64;
    let mut writers: BTreeMap<u16, u8> = BTreeMap::new();
    let mut wcount = 0usize;
    let mut wmin: u16 = 0xFFFF;
    let mut wmax: u16 = 0;
    let flush = |r: &Runner,
                 writers: &BTreeMap<u16, u8>,
                 wcount: usize,
                 wmin: u16,
                 wmax: u16,
                 frame: u64| {
        if frame >= from && wcount > 0 {
            let pcs: Vec<String> = writers
                .iter()
                .map(|(p, b)| format!("{p:#06x}@b{b}"))
                .collect();
            println!(
                "f{} WRITES n={} ${:04x}-${:04x} pcs={} $0736={} $0725={} $071B={} $071F={} $0720={} $0722={} $0717={} $072F={}",
                frame, wcount, wmin, wmax, pcs.join(","),
                r.bus.ram_byte(0x736), r.bus.ram_byte(0x725), r.bus.ram_byte(0x71b),
                r.bus.ram_byte(0x71f), r.bus.ram_byte(0x720), r.bus.ram_byte(0x722),
                r.bus.ram_byte(0x717), r.bus.ram_byte(0x72f)
            );
        }
    };
    loop {
        let frame = r.bus.frames_completed;
        if frame > to {
            break;
        }
        if frame != cur_frame {
            if frame >= from && frame <= to {
                println!(
                    "f{} STATE $FD={} $FC={} $072A={} $072B={} $072C={} $072D={} $0732={} $0733={} $0734={} $0735={} $0561={} $0736={} $0740={} spr0=(y{} t{} x{})",
                    frame, r.bus.ram_byte(0xfd), r.bus.ram_byte(0xfc),
                    r.bus.ram_byte(0x72a), r.bus.ram_byte(0x72b), r.bus.ram_byte(0x72c), r.bus.ram_byte(0x72d),
                    r.bus.ram_byte(0x732), r.bus.ram_byte(0x733), r.bus.ram_byte(0x734), r.bus.ram_byte(0x735),
                    r.bus.ram_byte(0x561), r.bus.ram_byte(0x736), r.bus.ram_byte(0x740),
                    r.bus.ram_byte(0x200), r.bus.ram_byte(0x201), r.bus.ram_byte(0x203)
                );
            }
            flush(&r, &writers, wcount, wmin, wmax, cur_frame);
            writers.clear();
            wcount = 0;
            wmin = 0xFFFF;
            wmax = 0;
            cur_frame = frame;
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
        if frame >= from && (pc == 0x99b8 || pc == 0x99aa || pc == 0x99bd) && prev_pc != pc {
            let sp = r.cpu.sp;
            let delta = r.bus.ram_byte(0x100 + u16::from(sp) + 1);
            println!(
                "f{} 99B8 entry pc={:#06x} from {:#06x} A={} $00={} stack_delta={} $072C={} vel={:?}",
                frame,
                pc,
                prev_pc,
                r.cpu.a,
                r.bus.ram_byte(0),
                delta,
                r.bus.ram_byte(0x72c),
                (0..8).map(|i| r.bus.ram_byte(0x7dc + i)).collect::<Vec<_>>()
            );
        }
        if frame >= from && pc == 0xcdb8 && prev_pc != 0xcdb8 {
            println!(
                "f{} CDB8 $0706={} $0707={} CD27byte={}",
                frame,
                r.bus.ram_byte(0x706),
                r.bus.ram_byte(0x707),
                r.bus.cpu_peek(0xcd27 + u16::from(r.bus.ram_byte(0x706)))
            );
        }
        if frame >= from && pc == 0xcdcf && prev_pc != 0xcdcf {
            println!(
                "f{} CDCF ptr={:#06x}",
                frame,
                u16::from(r.bus.ram_byte(2)) | (u16::from(r.bus.ram_byte(3)) << 8)
            );
        }
        if frame >= from && (pc == 0x9963 || pc == 0xc9a5 || pc == 0xd625) && prev_pc != pc {
            println!(
                "f{} ENTRY9963 from {:#06x} pc={:#06x} $00={} $EC={} $0721={}",
                frame,
                prev_pc,
                pc,
                r.bus.ram_byte(0),
                r.bus.ram_byte(0xec),
                r.bus.ram_byte(0x721)
            );
        }
        if frame >= from && pc == 0x9977 && prev_pc != 0x9977 {
            println!(
                "f{} 9977 entry from {:#06x} $00={} $0721={} $0720={} $072C={}",
                frame,
                prev_pc,
                r.bus.ram_byte(0),
                r.bus.ram_byte(0x721),
                r.bus.ram_byte(0x720),
                r.bus.ram_byte(0x72c)
            );
        }
        if frame >= from && pc == 0x9a04 && prev_pc != 0x9a04 {
            println!(
                "f{} 9A04 entry $0740={} $0722={} $0720={} $0732={} $0733={} $0734={} $0735={}",
                frame,
                r.bus.ram_byte(0x740),
                r.bus.ram_byte(0x722),
                r.bus.ram_byte(0x720),
                r.bus.ram_byte(0x732),
                r.bus.ram_byte(0x733),
                r.bus.ram_byte(0x734),
                r.bus.ram_byte(0x735)
            );
        }
        if frame >= from && prev_pc == 0xd397 && (word(&r, 0x0c, 0x0d) & 0xff00) == 0x9a00 {
            println!(
                "f{} 9A04 dispatch -> {:#06x} $0740={} $0722={}",
                frame,
                pc,
                r.bus.ram_byte(0x740),
                r.bus.ram_byte(0x722)
            );
        }
        if frame >= from && pc == 0x9aea && prev_pc != 0x9aea {
            println!(
                "f{} 9AEA entry A={:#04x} Y={} $071D={:#04x} $05={} $0740={} bank={}",
                frame,
                r.cpu.a,
                r.cpu.y,
                r.bus.ram_byte(0x71d),
                r.bus.ram_byte(5),
                r.bus.ram_byte(0x740),
                r.bus.mapper.prg_bank_reg()
            );
        }
        if frame >= from && pc == 0xa5a4 && prev_pc != 0xa5a4 {
            println!(
                "f{} A5A4 entry A={:#04x} $00={} $01={}",
                frame,
                r.cpu.a,
                r.bus.ram_byte(0),
                r.bus.ram_byte(1)
            );
        }
        if frame >= from && prev_pc == 0xa5e2 {
            println!(
                "f{} A5A4 exit A={:#04x} X={} Y={:#04x} $00={:#04x} $01={:#04x}",
                frame,
                r.cpu.a,
                r.cpu.x,
                r.cpu.y,
                r.bus.ram_byte(0),
                r.bus.ram_byte(1)
            );
        }
        if frame >= from && [0xd0fc, 0xd082, 0xd120].contains(&pc) && prev_pc != pc {
            println!(
                "f{} ENTRY {:#06x} from {:#06x} $0736={} $0725={} $00={}",
                frame,
                pc,
                prev_pc,
                r.bus.ram_byte(0x736),
                r.bus.ram_byte(0x725),
                r.bus.ram_byte(0)
            );
        }
        if frame >= from && pc == 0xfed0 && prev_pc != 0xfed0 {
            let desc: Vec<String> = (0..13)
                .map(|i| format!("{:02x}", r.bus.ram_byte(0x464 + i)))
                .collect();
            println!(
                "f{} FED0 entry $00={} $01={} $03={} $04={} $05={} $071D={:#04x} $0740={} $0769={} bank={} desc={}",
                frame, r.bus.ram_byte(0), r.bus.ram_byte(1), r.bus.ram_byte(3),
                r.bus.ram_byte(4), r.bus.ram_byte(5), r.bus.ram_byte(0x71d),
                r.bus.ram_byte(0x740), r.bus.ram_byte(0x769),
                r.bus.mapper.prg_bank_reg(), desc.join(" ")
            );
        }
        if frame >= from && pc == 0xd2ec && prev_pc != 0xd2ec {
            let ptr = word(&r, 0, 1);
            let raw: Vec<String> = (0..24)
                .map(|i| format!("{:02x}", r.bus.cpu_peek(ptr.wrapping_add(i))))
                .collect();
            println!(
                "f{} D2EC ptr={:#06x} $0725={} $0736={} blocks: {} raw24={}",
                frame,
                ptr,
                r.bus.ram_byte(0x725),
                r.bus.ram_byte(0x736),
                parse_blocks(&r, ptr),
                raw.join(" ")
            );
        }
        prev_pc = pc;
        let cycles = r.cpu.step(&mut r.bus).map_err(|e| e.to_string())?;
        if frame >= from {
            let s736 = r.bus.ram_byte(0x736);
            if s736 != last736 {
                println!(
                    "f{} STAGE ${:x}->${:x} pc={:#06x} $0725={} $0722={}",
                    frame,
                    last736,
                    s736,
                    pc,
                    r.bus.ram_byte(0x725),
                    r.bus.ram_byte(0x722)
                );
                last736 = s736;
            }
        }
        for (addr, _val) in r.bus.write_watch_log.drain(..) {
            if frame >= from && whi.wrapping_sub(wlo) <= 32 {
                println!("f{frame} W pc={pc:#06x} ${addr:04x}={_val:#04x}");
            }
            writers
                .entry(pc)
                .or_insert_with(|| r.bus.mapper.prg_bank_reg());
            wcount += 1;
            wmin = wmin.min(addr);
            wmax = wmax.max(addr);
        }
        {
            let mut shown = 0;
            for (addr, val, vram, _dot) in r.bus.ppu_write_log.drain(..) {
                if frame >= from
                    && frame <= to
                    && (addr & 7) == 7
                    && (0x2000..0x3000).contains(&vram)
                {
                    *wr_by_pc.entry(pc).or_insert(0) += 1;
                    if shown < 6 {
                        println!("f{frame} PPU-WR pc={pc:#06x} vram=${vram:04x} val={val:#04x}");
                        shown += 1;
                    }
                }
            }
            if frame != cur_frame_flush {
                if !wr_by_pc.is_empty() && cur_frame_flush >= from {
                    let parts: Vec<String> = wr_by_pc
                        .iter()
                        .map(|(p, n)| format!("{p:#06x}x{n}"))
                        .collect();
                    println!("f{} PPU-WRITERS {}", cur_frame_flush, parts.join(" "));
                }
                wr_by_pc.clear();
                cur_frame_flush = frame;
            }
        }
        let stall = r.bus.take_dma_stall();
        r.bus.tick(u64::from(cycles) + stall);
    }
    Ok(())
}
