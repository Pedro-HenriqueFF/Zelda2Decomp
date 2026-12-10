#!/usr/bin/env python3
"""Map byte-identical ranges between two PRG banks (mirror-transplant aid).

Usage: tools/mirror_diff.py <bankN> [ref_bank] [--min-len N]

Prints maximal identical ranges between bankN and ref_bank (default
ref = bank 1, min length 16), merging ranges separated by <=8
differing bytes into near-identical ranges with the diff addresses
listed — the transplant candidates where a fixed-up copy of the
reference slice applies. Run from repo root.
"""
import pathlib
import sys

def main() -> int:
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    min_len = 16
    for a in sys.argv[1:]:
        if a.startswith('--min-len='):
            min_len = int(a.split('=')[1])
    bank_n = int(args[0]) if args else 2
    bank_r = int(args[1]) if len(args) > 1 else 1

    rom = pathlib.Path('Zelda II - The Adventure of Link (USA).nes').read_bytes()
    prg = rom[16:16 + 131072]
    bn = prg[bank_n * 16384:(bank_n + 1) * 16384]
    br = prg[bank_r * 16384:(bank_r + 1) * 16384]

    # exact identical runs
    runs = []
    i = 0
    while i < 16384:
        if bn[i] == br[i]:
            j = i
            while j < 16384 and bn[j] == br[j]:
                j += 1
            if j - i >= 4:
                runs.append([i, j - i])
            i = j
        else:
            i += 1
    # merge runs separated by <=8 diff bytes
    merged = []
    for s, ln in runs:
        if merged and s - (merged[-1][0] + merged[-1][1]) <= 8:
            merged[-1][1] = s + ln - merged[-1][0]
        else:
            merged.append([s, ln])
    total = 0
    for s, ln in merged:
        if ln < min_len:
            continue
        diffs = [0x8000 + k for k in range(s, s + ln) if bn[k] != br[k]]
        total += ln
        d = ''.join(f' ${x:04X}' for x in diffs[:12])
        more = '' if len(diffs) <= 12 else f' (+{len(diffs) - 12} more)'
        print(f'bank{bank_n}==bank{bank_r} ${0x8000 + s:04X}-${0x8000 + s + ln - 1:04X} len {ln}'
              + (f' diffs:{d}{more}' if diffs else ''))
    print(f'total near-identical coverage: {total}/16384 bytes')
    return 0

if __name__ == '__main__':
    sys.exit(main())
