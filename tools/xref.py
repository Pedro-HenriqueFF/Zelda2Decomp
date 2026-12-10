#!/usr/bin/env python3
"""Find JSR/JMP instruction sites targeting a CPU address, per PRG bank.

Usage: tools/xref.py <target_cpu_addr_hex> [--rom PATH]

Scans each 16K PRG bank for opcode bytes 0x20 (JSR abs) / 0x4C (JMP abs)
followed by the target little-endian word. Bank context matters: a
$8000-$BFFF target only executes in the bank mapped at call time, so
hits are reported grouped by containing bank. Byte-pattern hits inside
data are possible (false positives); verify at the site before use.
"""
import pathlib
import sys

ROM = "Zelda II - The Adventure of Link (USA).nes"


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    target = int(sys.argv[1].lstrip("$"), 16)
    rom_path = ROM
    if "--rom" in sys.argv:
        rom_path = sys.argv[sys.argv.index("--rom") + 1]
    prg = pathlib.Path(rom_path).read_bytes()[16:16 + 131072]
    lo, hi = target & 0xFF, (target >> 8) & 0xFF
    hits = 0
    for bank in range(8):
        base = bank * 16384
        cpu_base = 0xC000 if bank == 7 else 0x8000
        for i in range(16384 - 2):
            op = prg[base + i]
            if op in (0x20, 0x4C) and prg[base + i + 1] == lo and prg[base + i + 2] == hi:
                kind = "JSR" if op == 0x20 else "JMP"
                print(f"bank{bank} ${cpu_base + i:04X}: {kind} ${target:04X}")
                hits += 1
    print(f"{hits} hit(s) for ${target:04X}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
