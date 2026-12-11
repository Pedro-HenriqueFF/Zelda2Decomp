//! Headless trace runner: fixed joypad-per-frame inputs → per-frame state
//! digests. Digest format is specified in docs/GOLDEN.md (FNV-1a, tagged
//! regions) and pinned by known-vector tests.

use crate::bus::NesBus;
use crate::cpu6502::{Cpu, CpuError};
use crate::rom::Rom;
use std::collections::BTreeMap;
use std::fmt;

const TAG_RAM: u8 = 1;
const TAG_SRAM: u8 = 2;
const TAG_CIRAM: u8 = 3;
const TAG_PALETTE: u8 = 4;
const TAG_OAM: u8 = 5;
const TAG_MAPPER: u8 = 6;
const TAG_CPU: u8 = 7;
const TAG_APU: u8 = 8;
const TAG_FRAMEBUFFER: u8 = 9;

pub fn fnv1a64(data: &[u8]) -> u64 {
    // Identical copy of z2-core::digest (crates are intentionally independent;
    // docs/GOLDEN.md is the shared spec, known vectors pin both copies).
    let mut hash: u64 = 0xcbf2_9ce4_8422_2325;
    for byte in data {
        hash ^= u64::from(*byte);
        hash = hash.wrapping_mul(0x0000_0100_0000_01b3);
    }
    hash
}

fn fnv1a64_tagged(tag: u8, data: &[u8], into: u64) -> u64 {
    let mut hash = into ^ u64::from(tag).wrapping_mul(0x9e37_79b9_7f4a_7c15);
    for byte in data {
        hash ^= u64::from(*byte);
        hash = hash.wrapping_mul(0x0000_0100_0000_01b3);
    }
    hash ^ (data.len() as u64).wrapping_mul(0x0000_0100_0000_01b3)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct FrameRecord {
    pub frame: u64,
    pub input: u8,
    pub state_digest: u64,
    pub framebuffer_digest: u64,
    pub observable_digest: u64,
    pub pc: u16,
    pub cycles_total: u64,
}

#[derive(Debug)]
pub enum TraceError {
    Cpu(CpuError),
    StepLimit { frame: u64 },
}

impl fmt::Display for TraceError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Cpu(e) => write!(f, "cpu error: {e}"),
            Self::StepLimit { frame } => {
                write!(f, "step limit exceeded in frame {frame} (CPU stuck?)")
            }
        }
    }
}

impl std::error::Error for TraceError {}

impl From<CpuError> for TraceError {
    fn from(e: CpuError) -> Self {
        Self::Cpu(e)
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Diff {
    pub frame: u64,
    pub input: u8,
    pub expected: u64,
    pub actual: u64,
}

impl fmt::Display for Diff {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "first diff at frame {} (input {:#04x}): expected {:#018x}, actual {:#018x}",
            self.frame, self.input, self.expected, self.actual
        )
    }
}

pub fn compare(expected: &[FrameRecord], actual: &[FrameRecord]) -> Result<(), Diff> {
    let n = expected.len().min(actual.len());
    for i in 0..n {
        let (e, a) = (expected[i], actual[i]);
        if e.input != a.input || e.state_digest != a.state_digest {
            return Err(Diff {
                frame: e.frame,
                input: e.input,
                expected: e.state_digest,
                actual: a.state_digest,
            });
        }
    }
    if expected.len() != actual.len() {
        let e = expected.get(n);
        let a = actual.get(n);
        return Err(Diff {
            frame: e.map_or(a.map_or(n as u64, |x| x.frame), |x| x.frame),
            input: e.map_or(a.map_or(0, |x| x.input), |x| x.input),
            expected: e.map_or(0, |x| x.state_digest),
            actual: a.map_or(0, |x| x.state_digest),
        });
    }
    Ok(())
}

#[derive(Clone)]
pub struct Runner {
    pub cpu: Cpu,
    pub bus: NesBus,
    cycles_total: u64,
    /// Optional PC ranges ((lo, hi) inclusive CPU addrs) whose instruction
    /// fetches are counted per (PRG bank, addr). Empty = off (zero cost).
    pc_watch_ranges: Vec<(u16, u16)>,
    /// (bank, addr) -> (hit count, first frame index within the run call)
    pc_watch_hits: BTreeMap<(u8, u16), (u64, u64)>,
}

impl Runner {
    pub fn new(rom: Rom) -> Self {
        let mut bus = NesBus::new(rom);
        let mut cpu = Cpu::new();
        cpu.reset(&mut bus);
        Self {
            cpu,
            bus,
            cycles_total: 0,
            pc_watch_ranges: Vec::new(),
            pc_watch_hits: BTreeMap::new(),
        }
    }

    /// Watch inclusive CPU ranges for instruction-fetch hits (keyed by
    /// (PRG bank, addr) so $8000-window hits are bank-disambiguated).
    pub fn set_pc_watch(&mut self, ranges: Vec<(u16, u16)>) {
        self.pc_watch_ranges = ranges;
        self.pc_watch_hits.clear();
    }

    pub fn pc_watch_hits(&self) -> &BTreeMap<(u8, u16), (u64, u64)> {
        &self.pc_watch_hits
    }

    fn note_pc_watch(&mut self, frame: u64) {
        if self.pc_watch_ranges.is_empty() {
            return;
        }
        let pc = self.cpu.pc;
        if pc < 0x8000
            || !self
                .pc_watch_ranges
                .iter()
                .any(|&(lo, hi)| pc >= lo && pc <= hi)
        {
            return;
        }
        let bank = self
            .bus
            .mapper
            .prg_offset(pc, self.bus.rom.prg().len())
            .map(|o| (o / 16384) as u8)
            .unwrap_or(0xFF);
        let e = self.pc_watch_hits.entry((bank, pc)).or_insert((0, frame));
        e.0 += 1;
    }

    pub fn state_digest(&self) -> u64 {
        let (oam, ciram, palette) = self.bus.ppu.digest_bytes();
        let mut h = fnv1a64(&[]);
        h = fnv1a64_tagged(TAG_RAM, self.bus.ram(), h);
        h = fnv1a64_tagged(TAG_SRAM, self.bus.sram(), h);
        h = fnv1a64_tagged(TAG_CIRAM, &ciram, h);
        h = fnv1a64_tagged(TAG_PALETTE, &palette, h);
        h = fnv1a64_tagged(TAG_OAM, &oam, h);
        h = fnv1a64_tagged(TAG_MAPPER, &self.bus.mapper.digest_bytes(), h);
        h = fnv1a64_tagged(TAG_CPU, &self.cpu.digest_bytes(), h);
        // APU writes influence later audible state; include the log so far.
        let mut apu_bytes = Vec::with_capacity(self.bus.apu_writes.len() * 3);
        for (addr, val) in &self.bus.apu_writes {
            apu_bytes.push(*addr as u8);
            apu_bytes.push((addr >> 8) as u8);
            apu_bytes.push(*val);
        }
        h = fnv1a64_tagged(TAG_APU, &apu_bytes, h);
        h = fnv1a64_tagged(TAG_FRAMEBUFFER, self.bus.ppu.framebuffer(), h);
        h
    }

    /// Plain FNV-1a of the framebuffer (matches z2_core::Framebuffer::digest).
    pub fn framebuffer_digest(&self) -> u64 {
        fnv1a64(self.bus.ppu.framebuffer())
    }

    /// Observable-state digest (docs/GOLDEN.md v2), shared with the port.
    pub fn observable_digest(&self) -> u64 {
        let mut nt = Vec::with_capacity(0x1000);
        for addr in 0x2000u16..0x3000u16 {
            nt.push(self.bus.ppu_read_memory(addr));
        }
        z2_core::digest::observable_digest(
            self.bus.sram(),
            &nt,
            self.bus.ppu.palette(),
            &self.bus.ppu.oam,
            self.bus.ppu.framebuffer(),
        )
    }

    pub fn run_frames(
        &mut self,
        inputs: &[u8],
        max_steps_per_frame: usize,
    ) -> Result<Vec<FrameRecord>, TraceError> {
        let mut records = Vec::with_capacity(inputs.len());
        for (i, input) in inputs.iter().enumerate() {
            self.bus.set_input(*input);
            let target = self.bus.frames_completed + 1;
            let mut steps = 0usize;
            while self.bus.frames_completed < target {
                if steps >= max_steps_per_frame {
                    return Err(TraceError::StepLimit { frame: i as u64 });
                }
                self.note_pc_watch(i as u64);
                if self.bus.take_nmi() {
                    let c = self.cpu.interrupt(&mut self.bus, 0xfffa);
                    self.cycles_total += u64::from(c);
                    self.bus.tick(u64::from(c));
                    steps += 1;
                    continue;
                }
                let cycles = self.cpu.step(&mut self.bus)?;
                let stall = self.bus.take_dma_stall();
                self.cycles_total += u64::from(cycles) + stall;
                self.bus.tick(u64::from(cycles) + stall);
                steps += 1;
            }
            records.push(FrameRecord {
                frame: i as u64,
                input: *input,
                state_digest: self.state_digest(),
                framebuffer_digest: self.framebuffer_digest(),
                observable_digest: self.observable_digest(),
                pc: self.cpu.pc,
                cycles_total: self.cycles_total,
            });
        }
        Ok(records)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn known_vector_matches_z2_core() {
        assert_eq!(fnv1a64(b"foobar"), 0x8594_4171_f739_67e8);
    }

    fn fr(frame: u64, state_digest: u64) -> FrameRecord {
        FrameRecord {
            frame,
            input: 0,
            state_digest,
            framebuffer_digest: 0,
            observable_digest: 0,
            pc: 0,
            cycles_total: 0,
        }
    }

    #[test]
    fn compare_reports_first_diff() {
        let a = vec![fr(0, 1), fr(1, 9)];
        let b = vec![fr(0, 1), fr(1, 2)];
        let err = compare(&a, &b).unwrap_err();
        assert_eq!(err.frame, 1);
        assert!(compare(&a, &a).is_ok());
    }
}
