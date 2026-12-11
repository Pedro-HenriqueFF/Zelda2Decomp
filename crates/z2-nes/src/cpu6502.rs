//! NMOS 6502 (2A03: decimal mode has no effect). Official opcodes only;
//! illegal opcodes error so traces fail loudly instead of drifting.

use std::fmt;

pub trait Bus6502 {
    fn read(&mut self, addr: u16) -> u8;
    fn write(&mut self, addr: u16, value: u8);
}

#[derive(Debug)]
pub enum CpuError {
    IllegalOpcode { opcode: u8, pc: u16 },
}

impl fmt::Display for CpuError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::IllegalOpcode { opcode, pc } => {
                write!(f, "illegal opcode {opcode:#04x} at pc={pc:#06x}")
            }
        }
    }
}

impl std::error::Error for CpuError {}

pub const FLAG_C: u8 = 0x01;
pub const FLAG_Z: u8 = 0x02;
pub const FLAG_I: u8 = 0x04;
pub const FLAG_D: u8 = 0x08;
pub const FLAG_B: u8 = 0x10;
pub const FLAG_U: u8 = 0x20;
pub const FLAG_V: u8 = 0x40;
pub const FLAG_N: u8 = 0x80;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
#[allow(dead_code)] // Imp/Rel are resolved by dedicated opcode arms, kept for completeness.
enum Mode {
    Imp,
    Acc,
    Imm,
    Zp,
    ZpX,
    ZpY,
    Abs,
    AbsX,
    AbsY,
    Izx,
    Izy,
    Rel,
    Ind,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Op {
    Adc,
    And,
    Asl,
    Bit,
    Cmp,
    Cpx,
    Cpy,
    Dec,
    Eor,
    Inc,
    Lda,
    Ldx,
    Ldy,
    Ora,
    Rol,
    Ror,
    Sbc,
    Sta,
    Stx,
    Sty,
    Lsr,
}

impl Op {
    fn is_store(self) -> bool {
        matches!(self, Op::Sta | Op::Stx | Op::Sty)
    }
    fn is_rmw(self) -> bool {
        matches!(
            self,
            Op::Asl | Op::Lsr | Op::Rol | Op::Ror | Op::Inc | Op::Dec
        )
    }
}

fn decode(opcode: u8) -> Option<(Op, Mode)> {
    use Mode::*;
    use Op::*;
    Some(match opcode {
        0x69 => (Adc, Imm),
        0x65 => (Adc, Zp),
        0x75 => (Adc, ZpX),
        0x6d => (Adc, Abs),
        0x7d => (Adc, AbsX),
        0x79 => (Adc, AbsY),
        0x61 => (Adc, Izx),
        0x71 => (Adc, Izy),
        0x29 => (And, Imm),
        0x25 => (And, Zp),
        0x35 => (And, ZpX),
        0x2d => (And, Abs),
        0x3d => (And, AbsX),
        0x39 => (And, AbsY),
        0x21 => (And, Izx),
        0x31 => (And, Izy),
        0x0a => (Asl, Acc),
        0x06 => (Asl, Zp),
        0x16 => (Asl, ZpX),
        0x0e => (Asl, Abs),
        0x1e => (Asl, AbsX),
        0x24 => (Bit, Zp),
        0x2c => (Bit, Abs),
        0xc9 => (Cmp, Imm),
        0xc5 => (Cmp, Zp),
        0xd5 => (Cmp, ZpX),
        0xcd => (Cmp, Abs),
        0xdd => (Cmp, AbsX),
        0xd9 => (Cmp, AbsY),
        0xc1 => (Cmp, Izx),
        0xd1 => (Cmp, Izy),
        0xe0 => (Cpx, Imm),
        0xe4 => (Cpx, Zp),
        0xec => (Cpx, Abs),
        0xc0 => (Cpy, Imm),
        0xc4 => (Cpy, Zp),
        0xcc => (Cpy, Abs),
        0xc6 => (Dec, Zp),
        0xd6 => (Dec, ZpX),
        0xce => (Dec, Abs),
        0xde => (Dec, AbsX),
        0x49 => (Eor, Imm),
        0x45 => (Eor, Zp),
        0x55 => (Eor, ZpX),
        0x4d => (Eor, Abs),
        0x5d => (Eor, AbsX),
        0x59 => (Eor, AbsY),
        0x41 => (Eor, Izx),
        0x51 => (Eor, Izy),
        0xe6 => (Inc, Zp),
        0xf6 => (Inc, ZpX),
        0xee => (Inc, Abs),
        0xfe => (Inc, AbsX),
        0xa9 => (Lda, Imm),
        0xa5 => (Lda, Zp),
        0xb5 => (Lda, ZpX),
        0xad => (Lda, Abs),
        0xbd => (Lda, AbsX),
        0xb9 => (Lda, AbsY),
        0xa1 => (Lda, Izx),
        0xb1 => (Lda, Izy),
        0xa2 => (Ldx, Imm),
        0xa6 => (Ldx, Zp),
        0xb6 => (Ldx, ZpY),
        0xae => (Ldx, Abs),
        0xbe => (Ldx, AbsY),
        0xa0 => (Ldy, Imm),
        0xa4 => (Ldy, Zp),
        0xb4 => (Ldy, ZpX),
        0xac => (Ldy, Abs),
        0xbc => (Ldy, AbsX),
        0x09 => (Ora, Imm),
        0x05 => (Ora, Zp),
        0x15 => (Ora, ZpX),
        0x0d => (Ora, Abs),
        0x1d => (Ora, AbsX),
        0x19 => (Ora, AbsY),
        0x01 => (Ora, Izx),
        0x11 => (Ora, Izy),
        0x2a => (Rol, Acc),
        0x26 => (Rol, Zp),
        0x36 => (Rol, ZpX),
        0x2e => (Rol, Abs),
        0x3e => (Rol, AbsX),
        0x4a => (Lsr, Acc),
        0x46 => (Lsr, Zp),
        0x56 => (Lsr, ZpX),
        0x4e => (Lsr, Abs),
        0x5e => (Lsr, AbsX),
        0x6a => (Ror, Acc),
        0x66 => (Ror, Zp),
        0x76 => (Ror, ZpX),
        0x6e => (Ror, Abs),
        0x7e => (Ror, AbsX),
        0xe9 => (Sbc, Imm),
        0xe5 => (Sbc, Zp),
        0xf5 => (Sbc, ZpX),
        0xed => (Sbc, Abs),
        0xfd => (Sbc, AbsX),
        0xf9 => (Sbc, AbsY),
        0xe1 => (Sbc, Izx),
        0xf1 => (Sbc, Izy),
        0x85 => (Sta, Zp),
        0x95 => (Sta, ZpX),
        0x8d => (Sta, Abs),
        0x9d => (Sta, AbsX),
        0x99 => (Sta, AbsY),
        0x81 => (Sta, Izx),
        0x91 => (Sta, Izy),
        0x86 => (Stx, Zp),
        0x96 => (Stx, ZpY),
        0x8e => (Stx, Abs),
        0x84 => (Sty, Zp),
        0x94 => (Sty, ZpX),
        0x8c => (Sty, Abs),
        _ => return None,
    })
}

fn mode_cycles(mode: Mode, op: Op, page_crossed: bool) -> u8 {
    match mode {
        Mode::Imp | Mode::Acc | Mode::Imm | Mode::Rel => 2,
        Mode::Zp => {
            if op.is_rmw() {
                5
            } else {
                3
            }
        }
        Mode::ZpX | Mode::ZpY => {
            if op.is_rmw() {
                6
            } else {
                4
            }
        }
        Mode::Abs => {
            if op.is_rmw() {
                6
            } else {
                4
            }
        }
        Mode::AbsX | Mode::AbsY => {
            if op.is_rmw() {
                7
            } else if op.is_store() || page_crossed {
                5
            } else {
                4
            }
        }
        Mode::Izx => 6,
        Mode::Izy => {
            if op.is_store() || op.is_rmw() || page_crossed {
                6
            } else {
                5
            }
        }
        Mode::Ind => 5,
    }
}

#[derive(Clone, Copy, Debug)]
pub struct Cpu {
    pub a: u8,
    pub x: u8,
    pub y: u8,
    pub sp: u8,
    pub pc: u16,
    pub status: u8,
}

impl Default for Cpu {
    fn default() -> Self {
        Self::new()
    }
}

impl Cpu {
    pub fn new() -> Self {
        Self {
            a: 0,
            x: 0,
            y: 0,
            sp: 0xfd,
            pc: 0,
            status: FLAG_I | FLAG_U,
        }
    }

    pub fn reset(&mut self, bus: &mut dyn Bus6502) {
        self.sp = self.sp.wrapping_sub(3);
        self.status |= FLAG_I;
        self.status |= FLAG_U;
        self.status &= !FLAG_B;
        self.pc = self.read16(bus, 0xfffc);
    }

    pub fn flag(&self, flag: u8) -> bool {
        self.status & flag != 0
    }

    fn set_flag(&mut self, flag: u8, on: bool) {
        if on {
            self.status |= flag;
        } else {
            self.status &= !flag;
        }
        self.status |= FLAG_U;
        self.status &= !FLAG_B;
    }

    fn set_zn(&mut self, value: u8) {
        self.set_flag(FLAG_Z, value == 0);
        self.set_flag(FLAG_N, value & 0x80 != 0);
    }

    fn fetch(&mut self, bus: &mut dyn Bus6502) -> u8 {
        let v = bus.read(self.pc);
        self.pc = self.pc.wrapping_add(1);
        v
    }

    fn fetch16(&mut self, bus: &mut dyn Bus6502) -> u16 {
        let lo = u16::from(self.fetch(bus));
        let hi = u16::from(self.fetch(bus));
        (hi << 8) | lo
    }

    fn read16(&self, bus: &mut dyn Bus6502, addr: u16) -> u16 {
        let lo = u16::from(bus.read(addr));
        let hi = u16::from(bus.read(addr.wrapping_add(1)));
        (hi << 8) | lo
    }

    fn push(&mut self, bus: &mut dyn Bus6502, value: u8) {
        bus.write(0x0100 | u16::from(self.sp), value);
        self.sp = self.sp.wrapping_sub(1);
    }

    fn pull(&mut self, bus: &mut dyn Bus6502) -> u8 {
        self.sp = self.sp.wrapping_add(1);
        bus.read(0x0100 | u16::from(self.sp))
    }

    fn normalized(status: u8) -> u8 {
        (status | FLAG_U) & !FLAG_B
    }

    /// Hardware interrupt sequence (7 cycles). `vector` = $FFFA (NMI) or $FFFE (IRQ/BRK).
    pub fn interrupt(&mut self, bus: &mut dyn Bus6502, vector: u16) -> u8 {
        self.push(bus, (self.pc >> 8) as u8);
        self.push(bus, self.pc as u8);
        let pushed = Self::normalized(self.status);
        self.push(bus, pushed);
        self.set_flag(FLAG_I, true);
        self.pc = self.read16(bus, vector);
        7
    }

    fn compare(&mut self, reg: u8, value: u8) {
        let result = reg.wrapping_sub(value);
        self.set_flag(FLAG_C, reg >= value);
        self.set_zn(result);
    }

    fn shift(&mut self, op: Op, value: u8) -> u8 {
        match op {
            Op::Asl => {
                self.set_flag(FLAG_C, value & 0x80 != 0);
                let r = value << 1;
                self.set_zn(r);
                r
            }
            Op::Lsr => {
                self.set_flag(FLAG_C, value & 1 != 0);
                let r = value >> 1;
                self.set_zn(r);
                r
            }
            Op::Rol => {
                let carry = value >> 7;
                let r = (value << 1) | if self.flag(FLAG_C) { 1 } else { 0 };
                self.set_flag(FLAG_C, carry != 0);
                self.set_zn(r);
                r
            }
            Op::Ror => {
                let carry = value & 1;
                let r = (value >> 1) | if self.flag(FLAG_C) { 0x80 } else { 0 };
                self.set_flag(FLAG_C, carry != 0);
                self.set_zn(r);
                r
            }
            _ => value,
        }
    }

    /// Resolve addressing mode. Returns (value-for-reads-or-address, crossed).
    /// For Imm, the returned value is the operand itself.
    fn resolve(&mut self, bus: &mut dyn Bus6502, mode: Mode) -> (u16, bool) {
        match mode {
            Mode::Imm => (u16::from(self.fetch(bus)), false),
            Mode::Zp => (u16::from(self.fetch(bus)), false),
            Mode::ZpX => (u16::from(self.fetch(bus).wrapping_add(self.x)), false),
            Mode::ZpY => (u16::from(self.fetch(bus).wrapping_add(self.y)), false),
            Mode::Abs => (self.fetch16(bus), false),
            Mode::AbsX => {
                let base = self.fetch16(bus);
                let addr = base.wrapping_add(u16::from(self.x));
                (addr, base >> 8 != addr >> 8)
            }
            Mode::AbsY => {
                let base = self.fetch16(bus);
                let addr = base.wrapping_add(u16::from(self.y));
                (addr, base >> 8 != addr >> 8)
            }
            Mode::Izx => {
                let zp = self.fetch(bus).wrapping_add(self.x);
                (self.read16(bus, u16::from(zp)), false)
            }
            Mode::Izy => {
                let zp = self.fetch(bus);
                let base = self.read16(bus, u16::from(zp));
                let addr = base.wrapping_add(u16::from(self.y));
                (addr, base >> 8 != addr >> 8)
            }
            Mode::Ind => {
                let ptr = self.fetch16(bus);
                let lo = u16::from(bus.read(ptr));
                // 6502 page-wrap bug preserved: high byte wraps within page.
                let hi_addr = (ptr & 0xff00) | (ptr.wrapping_add(1) & 0x00ff);
                let hi = u16::from(bus.read(hi_addr));
                ((hi << 8) | lo, false)
            }
            Mode::Imp | Mode::Acc | Mode::Rel => (0, false),
        }
    }

    fn branch(&mut self, cond: bool, bus: &mut dyn Bus6502) -> u8 {
        let offset = self.fetch(bus) as i8;
        if !cond {
            return 2;
        }
        let before = self.pc;
        self.pc = self.pc.wrapping_add(offset as i16 as u16);
        if before >> 8 != self.pc >> 8 {
            4
        } else {
            3
        }
    }

    /// Execute one instruction; returns cycles consumed.
    pub fn step(&mut self, bus: &mut dyn Bus6502) -> Result<u8, CpuError> {
        let opcode_pc = self.pc;
        let opcode = self.fetch(bus);
        match opcode {
            0x00 => {
                // BRK: padding byte skipped, PC pushed past it.
                self.pc = self.pc.wrapping_add(1);
                self.push(bus, (self.pc >> 8) as u8);
                self.push(bus, self.pc as u8);
                self.push(bus, self.status | FLAG_B | FLAG_U);
                self.set_flag(FLAG_I, true);
                self.pc = self.read16(bus, 0xfffe);
                return Ok(7);
            }
            0x40 => {
                // RTI: pulled PC is the exact return address (no +1).
                let s = self.pull(bus);
                self.status = Self::normalized(s);
                let lo = u16::from(self.pull(bus));
                let hi = u16::from(self.pull(bus));
                self.pc = (hi << 8) | lo;
                return Ok(6);
            }
            0x60 => {
                // RTS: pulled PC + 1 (JSR pushed address of its last byte).
                let lo = u16::from(self.pull(bus));
                let hi = u16::from(self.pull(bus));
                self.pc = ((hi << 8) | lo).wrapping_add(1);
                return Ok(6);
            }
            0x20 => {
                let target = self.fetch16(bus);
                let ret = self.pc.wrapping_sub(1);
                self.push(bus, (ret >> 8) as u8);
                self.push(bus, ret as u8);
                self.pc = target;
                return Ok(6);
            }
            0x4c => {
                self.pc = self.fetch16(bus);
                return Ok(3);
            }
            0x6c => {
                let (target, _) = self.resolve(bus, Mode::Ind);
                self.pc = target;
                return Ok(5);
            }
            0x10 => return Ok(self.branch(!self.flag(FLAG_N), bus)),
            0x30 => return Ok(self.branch(self.flag(FLAG_N), bus)),
            0x50 => return Ok(self.branch(!self.flag(FLAG_V), bus)),
            0x70 => return Ok(self.branch(self.flag(FLAG_V), bus)),
            0x90 => return Ok(self.branch(!self.flag(FLAG_C), bus)),
            0xb0 => return Ok(self.branch(self.flag(FLAG_C), bus)),
            0xd0 => return Ok(self.branch(!self.flag(FLAG_Z), bus)),
            0xf0 => return Ok(self.branch(self.flag(FLAG_Z), bus)),
            0x08 => {
                let v = self.status | FLAG_B | FLAG_U;
                self.push(bus, v);
                return Ok(3);
            }
            0x28 => {
                let v = self.pull(bus);
                self.status = Self::normalized(v);
                return Ok(4);
            }
            0x48 => {
                let v = self.a;
                self.push(bus, v);
                return Ok(3);
            }
            0x68 => {
                let v = self.pull(bus);
                self.a = v;
                self.set_zn(v);
                return Ok(4);
            }
            0x18 => {
                self.set_flag(FLAG_C, false);
                return Ok(2);
            }
            0x38 => {
                self.set_flag(FLAG_C, true);
                return Ok(2);
            }
            0x58 => {
                self.set_flag(FLAG_I, false);
                return Ok(2);
            }
            0x78 => {
                self.set_flag(FLAG_I, true);
                return Ok(2);
            }
            0xb8 => {
                self.set_flag(FLAG_V, false);
                return Ok(2);
            }
            0xd8 => {
                self.set_flag(FLAG_D, false);
                return Ok(2);
            }
            0xf8 => {
                self.set_flag(FLAG_D, true);
                return Ok(2);
            }
            0xaa => {
                self.x = self.a;
                let v = self.x;
                self.set_zn(v);
                return Ok(2);
            }
            0xa8 => {
                self.y = self.a;
                let v = self.y;
                self.set_zn(v);
                return Ok(2);
            }
            0x8a => {
                self.a = self.x;
                let v = self.a;
                self.set_zn(v);
                return Ok(2);
            }
            0x98 => {
                self.a = self.y;
                let v = self.a;
                self.set_zn(v);
                return Ok(2);
            }
            0xba => {
                self.x = self.sp;
                let v = self.x;
                self.set_zn(v);
                return Ok(2);
            }
            0x9a => {
                self.sp = self.x;
                return Ok(2);
            }
            0xe8 => {
                self.x = self.x.wrapping_add(1);
                let v = self.x;
                self.set_zn(v);
                return Ok(2);
            }
            0xc8 => {
                self.y = self.y.wrapping_add(1);
                let v = self.y;
                self.set_zn(v);
                return Ok(2);
            }
            0xca => {
                self.x = self.x.wrapping_sub(1);
                let v = self.x;
                self.set_zn(v);
                return Ok(2);
            }
            0x88 => {
                self.y = self.y.wrapping_sub(1);
                let v = self.y;
                self.set_zn(v);
                return Ok(2);
            }
            0xea => return Ok(2),
            _ => {}
        }

        let Some((op, mode)) = decode(opcode) else {
            return Err(CpuError::IllegalOpcode {
                opcode,
                pc: opcode_pc,
            });
        };

        if mode == Mode::Acc {
            let r = self.shift(op, self.a);
            self.a = r;
            return Ok(2);
        }

        let (operand_addr, crossed) = self.resolve(bus, mode);
        let cycles = mode_cycles(mode, op, crossed);
        // Stores must NOT read the operand address: hardware doesn't, and a
        // phantom read has side effects on memory-mapped IO (e.g. $2007
        // would increment the VRAM address, $4016 would shift the joypad).
        let value = if mode == Mode::Imm {
            operand_addr as u8
        } else if op.is_store() {
            0
        } else {
            bus.read(operand_addr)
        };

        match op {
            Op::Lda => {
                self.a = value;
                self.set_zn(value);
            }
            Op::Ldx => {
                self.x = value;
                self.set_zn(value);
            }
            Op::Ldy => {
                self.y = value;
                self.set_zn(value);
            }
            Op::Sta => bus.write(operand_addr, self.a),
            Op::Stx => bus.write(operand_addr, self.x),
            Op::Sty => bus.write(operand_addr, self.y),
            Op::Adc => {
                let sum = u16::from(self.a) + u16::from(value) + u16::from(self.flag(FLAG_C));
                let result = sum as u8;
                self.set_flag(FLAG_V, !(self.a ^ value) & (self.a ^ result) & 0x80 != 0);
                self.set_flag(FLAG_C, sum > 0xff);
                self.a = result;
                self.set_zn(result);
            }
            Op::Sbc => {
                let borrow = if self.flag(FLAG_C) { 0 } else { 1 };
                let result = self.a.wrapping_sub(value).wrapping_sub(borrow);
                self.set_flag(
                    FLAG_C,
                    u16::from(self.a) >= u16::from(value) + u16::from(borrow),
                );
                self.set_flag(FLAG_V, (self.a ^ value) & (self.a ^ result) & 0x80 != 0);
                self.a = result;
                self.set_zn(result);
            }
            Op::And => {
                self.a &= value;
                let v = self.a;
                self.set_zn(v);
            }
            Op::Ora => {
                self.a |= value;
                let v = self.a;
                self.set_zn(v);
            }
            Op::Eor => {
                self.a ^= value;
                let v = self.a;
                self.set_zn(v);
            }
            Op::Cmp => self.compare(self.a, value),
            Op::Cpx => self.compare(self.x, value),
            Op::Cpy => self.compare(self.y, value),
            Op::Bit => {
                self.set_flag(FLAG_Z, self.a & value == 0);
                self.set_flag(FLAG_N, value & 0x80 != 0);
                self.set_flag(FLAG_V, value & 0x40 != 0);
            }
            Op::Inc => {
                let r = value.wrapping_add(1);
                self.set_zn(r);
                bus.write(operand_addr, r);
            }
            Op::Dec => {
                let r = value.wrapping_sub(1);
                self.set_zn(r);
                bus.write(operand_addr, r);
            }
            Op::Asl | Op::Lsr | Op::Rol | Op::Ror => {
                let r = self.shift(op, value);
                bus.write(operand_addr, r);
            }
        }
        Ok(cycles)
    }

    pub fn digest_bytes(&self) -> [u8; 8] {
        [
            self.a,
            self.x,
            self.y,
            self.sp,
            self.pc as u8,
            (self.pc >> 8) as u8,
            self.status,
            0,
        ]
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[derive(Default)]
    struct FlatBus {
        mem: Vec<u8>,
        read_log: Vec<u16>,
    }

    impl FlatBus {
        fn new(program: &[(u16, u8)]) -> Self {
            let mut bus = Self {
                mem: vec![0; 0x10000],
                read_log: Vec::new(),
            };
            bus.mem[0xfffc] = 0x00;
            bus.mem[0xfffd] = 0x80;
            for (addr, byte) in program {
                bus.mem[usize::from(*addr)] = *byte;
            }
            bus
        }
        fn put(&mut self, addr: u16, bytes: &[u8]) {
            for (i, b) in bytes.iter().enumerate() {
                self.mem[usize::from(addr) + i] = *b;
            }
        }
    }

    impl Bus6502 for FlatBus {
        fn read(&mut self, addr: u16) -> u8 {
            self.read_log.push(addr);
            self.mem[usize::from(addr)]
        }
        fn write(&mut self, addr: u16, value: u8) {
            self.mem[usize::from(addr)] = value;
        }
    }

    fn run(bus: &mut FlatBus, cpu: &mut Cpu, steps: usize) -> u32 {
        let mut cycles = 0u32;
        for _ in 0..steps {
            cycles += u32::from(cpu.step(bus).unwrap());
        }
        cycles
    }

    #[test]
    fn lda_adc_flags_and_overflow() {
        let mut bus = FlatBus::new(&[]);
        bus.put(0x8000, &[0xa9, 0x7f, 0x18, 0x69, 0x01]); // LDA #$7f; CLC; ADC #$01
        let mut cpu = Cpu::new();
        cpu.reset(&mut bus);
        run(&mut bus, &mut cpu, 3);
        assert_eq!(cpu.a, 0x80);
        assert!(cpu.flag(FLAG_V));
        assert!(cpu.flag(FLAG_N));
        assert!(!cpu.flag(FLAG_C));
    }

    #[test]
    fn jsr_rts_stack_and_branch() {
        let mut bus = FlatBus::new(&[]);
        // 8000: JSR $8006; LDA #$01; BRK-ish stop via JMP $8005... layout:
        bus.put(0x8000, &[0x20, 0x06, 0x80, 0xa9, 0x01, 0x4c, 0x05, 0x80]);
        bus.put(0x8006, &[0xa2, 0x2a, 0x60]); // LDX #$2a; RTS
        let mut cpu = Cpu::new();
        cpu.reset(&mut bus);
        run(&mut bus, &mut cpu, 4);
        assert_eq!(cpu.x, 0x2a);
        assert_eq!(cpu.a, 0x01);
        assert_eq!(cpu.pc, 0x8005);
    }

    #[test]
    fn brk_and_rti_round_trip() {
        let mut bus = FlatBus::new(&[]);
        bus.mem[0xfffe] = 0x00;
        bus.mem[0xffff] = 0x90;
        bus.put(0x8000, &[0x00, 0xea]); // BRK; padding
        bus.put(0x9000, &[0x40]); // RTI
        let mut cpu = Cpu::new();
        cpu.reset(&mut bus);
        cpu.step(&mut bus).unwrap();
        assert_eq!(cpu.pc, 0x9000);
        assert!(cpu.flag(FLAG_I));
        cpu.step(&mut bus).unwrap(); // RTI
        assert_eq!(cpu.pc, 0x8002);
    }

    #[test]
    fn stores_do_not_read_operand_address() {
        // Regression (oracle cross-check): STA must not bus-read its operand.
        // A phantom read of $2007 increments VRAM addr; of $4016 shifts joypad.
        let mut bus = FlatBus::new(&[]);
        bus.put(
            0x8000,
            &[0xa9, 0x42, 0x8d, 0x07, 0x20, 0x8d, 0x34, 0x12], // LDA #$42; STA $2007; STA $1234
        );
        let mut cpu = Cpu::new();
        cpu.reset(&mut bus);
        bus.read_log.clear();
        run(&mut bus, &mut cpu, 3);
        assert_eq!(bus.mem[0x2007], 0x42);
        assert_eq!(bus.mem[0x1234], 0x42);
        assert!(!bus.read_log.contains(&0x2007));
        assert!(!bus.read_log.contains(&0x1234));
    }

    #[test]
    fn illegal_opcode_errors() {
        let mut bus = FlatBus::new(&[]);
        bus.put(0x8000, &[0x02]);
        let mut cpu = Cpu::new();
        cpu.reset(&mut bus);
        assert!(matches!(
            cpu.step(&mut bus),
            Err(CpuError::IllegalOpcode { opcode: 0x02, .. })
        ));
    }

    #[test]
    fn store_and_indexed_load() {
        let mut bus = FlatBus::new(&[]);
        // LDA #$55; STA $1234; LDX #$04; LDA $1230,X
        bus.put(
            0x8000,
            &[0xa9, 0x55, 0x8d, 0x34, 0x12, 0xa2, 0x04, 0xbd, 0x30, 0x12],
        );
        let mut cpu = Cpu::new();
        cpu.reset(&mut bus);
        let cycles = run(&mut bus, &mut cpu, 4);
        assert_eq!(cpu.a, 0x55);
        assert_eq!(bus.mem[0x1234], 0x55);
        assert_eq!(cycles, 2 + 4 + 2 + 4);
    }
}
