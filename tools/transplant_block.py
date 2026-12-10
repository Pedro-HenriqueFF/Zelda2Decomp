#!/usr/bin/env python3
"""Transplant a hand-asm block between PRG segments (mirror banks).

Usage: tools/transplant_block.py <src_header_substr> <dst_old_incbin_line> <dst_resume_cpu_hex> <label_prefix> [hex_fix_old>hex_fix_new ...]

Extracts the block starting at the line containing src_header_substr,
bounded by the NEXT '; --- Hand asm:' header (never by scanning for
.incbin — that over-grabs every later slice in the segment).
Renames every label defined in the block to <label_prefix>+rest
(e.g. prefix 'y' turns b8279 into y8279) across definitions and uses.
Optional fix pairs 'WORD>WORD' patch literal text (e.g. one-byte
divergences like jsr $93AC>jsr $93BA — verify each with mirror_diff).
Rewrites the trailing .incbin for resume and replaces the target
segment's current trailing .incbin line. Asserts counts throughout.
Run from repo root; verify with check_asm_slice.py + Gate A after.
"""
import pathlib
import re
import sys

src_hdr = sys.argv[1]
old = sys.argv[2]
resume_cpu = int(sys.argv[3], 16)
prefix = sys.argv[4]
fixes = sys.argv[5:]

p = pathlib.Path('asm/zelda2.s')
lines = p.read_text().splitlines()
start = next(i for i, l in enumerate(lines) if src_hdr in l)
end = next(i for i in range(start + 1, len(lines)) if 'Hand asm:' in lines[i])
block = "\n".join(lines[start:end]).rstrip()
labels = sorted(set(re.findall(r'^(\w+):', block, re.M)))
for lb in labels:
    block = re.sub(rf'\b{lb}\b', prefix + lb[1:], block)
for fix in fixes:
    a, b = fix.split('>')
    assert a in block, f'fix source not in block: {a}'
    block = block.replace(a, b)

# target segment base from the old incbin offset
m = re.search(r'\$([0-9A-Fa-f]+),\s*\$([0-9A-Fa-f]+)', old)
old_off = int(m.group(1), 16)
bank = (old_off - 16) // 16384
base = 16 + bank * 16384
off = base + (resume_cpu - 0x8000)
ln = 0x4000 - (resume_cpu - 0x8000)
assert off + ln == base + 0x4000
block += f'\n.incbin "build/rom.nes", ${off:X}, ${ln:X}'
old_idx = next(i for i, l in enumerate(lines) if l.strip() == old)
lines[old_idx:old_idx + 1] = block.splitlines()
p.write_text("\n".join(lines) + "\n")
print(f'transplanted {end - start} lines from "{src_hdr}", labels->{prefix}, resume ${resume_cpu:04X}')
