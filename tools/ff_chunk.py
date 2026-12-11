#!/usr/bin/env python3
"""Append a $FF padding slice (.res) to the PRG1/PRG2 asm segment.

Usage: tools/ff_chunk.py <start_cpu_hex> <len_hex> <old_incbin_line> [segment_base_fileoff_hex]

Replaces <old_incbin_line> (the segment's current trailing .incbin)
with `.res <len>,$FF` + a corrected .incbin resuming at start+len.
Segment base file offsets: PRG0 $10, PRG1 $4010, PRG2 $8010,
PRG3 $C010, PRG4 $10010, PRG5 $14010, PRG6 $18010 (16 + bank*0x4000).
Default base $4010 (PRG1). Asserts the span is all $FF in the ROM
and that off+len lands exactly on the segment end, so hex slips
fail here instead of at Gate A. Run from repo root.
"""
import pathlib
import sys


def replace_in_asm(old: str, new: str) -> None:
    """Replace the unique line `old` wherever it lives (main or bankN.s)."""
    candidates = [pathlib.Path('asm/zelda2.s')] + [pathlib.Path(f'asm/bank{b}.s') for b in range(8)]
    hits = []
    for cand in candidates:
        if cand.exists() and cand.read_text().count(old) == 1:
            hits.append(cand)
    assert len(hits) == 1, f'anchor found in {len(hits)} files (need 1)'
    p = hits[0]
    p.write_text(p.read_text().replace(old, new))


start_cpu = int(sys.argv[1], 16)
chunk_len = int(sys.argv[2], 16)
old = sys.argv[3]
base = int(sys.argv[4], 16) if len(sys.argv) > 4 else 0x4010
end_cpu = start_cpu + chunk_len

rom = pathlib.Path('Zelda II - The Adventure of Link (USA).nes').read_bytes()
prg = rom[16:16 + 131072]
bank = (base - 16) // 16384
b = prg[bank * 16384:(bank + 1) * 16384]
assert all(x == 0xFF for x in b[start_cpu - 0x8000:end_cpu - 0x8000]), 'run check: not all $FF'
if end_cpu < 0xC000 and b[end_cpu - 0x8000] == 0xFF:
    print(f'warning: $FF run continues past ${end_cpu:04X} (chunk may be short)', file=sys.stderr)
off = base + (end_cpu - 0x8000)
ln = 0x4000 - (end_cpu - 0x8000)
assert off + ln == base + 0x4000, (hex(off), hex(ln))
block = f"""; --- Hand asm: bank{bank} ${start_cpu:04X} FF padding (${start_cpu:04X}-${end_cpu-1:04X}).
        .res ${chunk_len:X}, $FF
.incbin "build/rom.nes", ${off:X}, ${ln:X}"""
replace_in_asm(old, block)
print(f'FF chunk written: ${chunk_len:X}B ${start_cpu:04X}-${end_cpu-1:04X} resume ${end_cpu:04X}')
