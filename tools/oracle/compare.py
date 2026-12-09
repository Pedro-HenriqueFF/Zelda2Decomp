#!/usr/bin/env python3
"""Compare ours.bin vs fceux.bin frame records (layout in dump_frames.rs).
Exit 1 on any diff; prints first differing frame/offset per region."""
import sys

REGIONS = [("RAM", 0, 2048), ("SRAM", 2048, 8192), ("NT", 10240, 4096),
           ("PAL", 14336, 32), ("OAM", 14368, 256)]
SKIP_REGIONS = {"OAM"}  # no FCEUX Lua OAM readback; ours-only (see dump_frames.lua)
REC = 14624

def main() -> int:
    if len(sys.argv) not in (3, 4):
        print("usage: compare.py ours.bin fceux.bin [skip_frames]"); return 2
    skip = int(sys.argv[3]) if len(sys.argv) == 4 else 0
    ours = open(sys.argv[1], "rb").read()
    ext = open(sys.argv[2], "rb").read()
    if len(ours) % REC or len(ours) != len(ext):
        print(f"size mismatch: ours={len(ours)} fceux={len(ext)} rec={REC}")
        return 1
    frames = len(ours) // REC
    total_diff = 0
    for name, off, size in REGIONS:
        if name in SKIP_REGIONS:
            print(f"{name}: SKIPPED (no FCEUX readback)")
            continue
        diffs = []
        first = None
        for fr in range(skip, frames):
            a = ours[fr*REC+off: fr*REC+off+size]
            b = ext[fr*REC+off: fr*REC+off+size]
            if a != b:
                n = sum(1 for x, y in zip(a, b) if x != y)
                diffs.append((fr, n))
                if first is None:
                    i = next(i for i in range(size) if a[i] != b[i])
                    first = (fr, i, a[i], b[i])
        nbytes = sum(n for _, n in diffs)
        total_diff += nbytes
        if first:
            fr, i, av, bv = first
            print(f"{name}: {nbytes} differing bytes in {len(diffs)} frames; "
                  f"first at frame {fr} offset {i:#x}: ours={av:#04x} fceux={bv:#04x}")
        else:
            print(f"{name}: MATCH ({frames} frames)")
    print("RESULT:", "MATCH" if total_diff == 0 else f"{total_diff} bytes differ")
    return 0 if total_diff == 0 else 1

if __name__ == "__main__":
    raise SystemExit(main())
