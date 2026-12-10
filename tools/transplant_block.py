#!/usr/bin/env python3
"""Transplant a hand-asm block between PRG segments (mirror banks).

Usage: tools/transplant_block.py <src_header_substr> <dst_old_incbin_line> <dst_resume_cpu_hex> <label_prefix> [hex_fix_old>hex_fix_new ...]

Extracts the block starting at the line containing src_header_substr,
bounded by the NEXT '; --- Hand asm:' header in the same file (never
by scanning for .incbin — that over-grabs every later slice).
Renames every label defined in the block to <label_prefix>+rest
(e.g. prefix 'y' turns b8279 into y8279) across definitions and uses.
Optional fix pairs 'WORD>WORD' patch literal text (e.g. one-byte
divergences like jsr $93AC>jsr $93BA — verify each with mirror_diff).
Rewrites the trailing .incbin for resume and replaces the target
segment's current trailing .incbin line (found in whichever of
asm/zelda2.s or asm/bankN.s contains it). Asserts counts throughout.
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

candidates = [pathlib.Path('asm/zelda2.s')] + [pathlib.Path(f'asm/bank{b}.s') for b in range(8)]

# locate source block
block = None
for cand in candidates:
    if not cand.exists():
        continue
    lines = cand.read_text().splitlines()
    hits = [i for i, l in enumerate(lines) if src_hdr in l]
    if not hits:
        continue
    assert len(hits) == 1, f'header found {len(hits)}x in {cand}'
    start = hits[0]
    end = next((i for i in range(start + 1, len(lines)) if 'Hand asm:' in lines[i]), len(lines))
    block = "\n".join(lines[start:end]).rstrip()
    break
assert block is not None, f'header not found: {src_hdr}'

labels = sorted(set(re.findall(r'^(\w+):', block, re.M)))
for lb in labels:
    block = re.sub(rf'\b{lb}\b', prefix + lb[1:], block)
for fix in fixes:
    a, b = fix.split('>')
    assert a in block, f'fix source not in block: {a}'
    block = block.replace(a, b)

m = re.search(r'\$([0-9A-Fa-f]+),\s*\$([0-9A-Fa-f]+)', old)
old_off = int(m.group(1), 16)
bank = (old_off - 16) // 16384
base = 16 + bank * 16384
off = base + (resume_cpu - 0x8000)
ln = 0x4000 - (resume_cpu - 0x8000)
assert off + ln == base + 0x4000
block += f'\n.incbin "build/rom.nes", ${off:X}, ${ln:X}'

hits = [c for c in candidates if c.exists() and c.read_text().count(old) == 1]
assert len(hits) == 1, f'anchor found in {len(hits)} files (need 1)'
dst = hits[0]
dst.write_text(dst.read_text().replace(old, block))
print(f'transplanted {len(block.splitlines())} lines from "{src_hdr}", labels->{prefix}, resume ${resume_cpu:04X} into {dst}')
