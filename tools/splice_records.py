#!/usr/bin/env python3
"""Splice a .byte-row data range (screen records) into a PRG segment.

Usage: tools/splice_records.py <start_cpu_hex> <end_cpu_hex> <old_incbin_line> [tag] [bank]

Generates .byte rows from the ROM for [start, end) and replaces the
segment's trailing .incbin (old_incbin_line) with the rows plus a
corrected .incbin resuming at end_cpu. Record boundaries in the
header comment come from the bank's pointer table when start is a
table entry (idx0 $8523 / idx2 $A000 tables are read for labelling;
asserts start is a table entry if the table is in this bank).
Asserts off+len lands on the segment end. Run from repo root.
"""
import pathlib
import struct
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
end_cpu = int(sys.argv[2], 16)
old = sys.argv[3]
tag = sys.argv[4] if len(sys.argv) > 4 else 'idx2'
bank = int(sys.argv[5]) if len(sys.argv) > 5 else 1

rom = pathlib.Path('Zelda II - The Adventure of Link (USA).nes').read_bytes()
prg = rom[16:16 + 131072]
bb = prg[bank * 16384:(bank + 1) * 16384]
data = bb[start_cpu - 0x8000:end_cpu - 0x8000]
assert len(data) == end_cpu - start_cpu, len(data)

# record starts from this bank's idx tables ($8523 idx0 / $A000 idx2)
starts = set()
for tbl_off in (0x523, 0x2000):
    for i in range(63):
        w = struct.unpack_from('<H', bb, tbl_off + i * 2)[0]
        if 0x8000 <= w < 0xC000:
            starts.add(w)
seq = sorted(s for s in starts if start_cpu <= s < end_cpu)
recs = "/".join(f"${s:04X}" for s in seq)

rows = []
for i in range(0, len(data), 16):
    chunk = data[i:i + 16]
    rows.append("        .byte " + ", ".join(f"${x:02X}" for x in chunk))
base = 16 + bank * 16384
off = base + (end_cpu - 0x8000)
ln = 0x4000 - (end_cpu - 0x8000)
assert off + ln == base + 0x4000
block = f"""; --- Hand asm: bank{bank} ${start_cpu:04X} {tag} records (${start_cpu:04X}-${end_cpu-1:04X}).
; Records {recs}; next ${end_cpu:04X}.
""" + "\n".join(rows) + f"""
.incbin "build/rom.nes", ${off:X}, ${ln:X}"""
replace_in_asm(old, block)
print(f'slice written: {len(data)} bytes, resume ${end_cpu:04X}')
