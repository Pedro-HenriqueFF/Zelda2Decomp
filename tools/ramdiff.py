#!/usr/bin/env python3
"""Component-diff a port ram_dump against a reference probe dump.

Both files use the z2-core ram_dump layout (14624 B/frame):
RAM[0:2048], SRAM[2048:10240], NT[10240:14336], PAL[14336:14368],
OAM[14368:14624].

Run: python3 tools/ramdiff.py <port.bin> <ref.bin> <frame>
     python3 tools/ramdiff.py <port.bin> <ref.bin> --range A-B
Options: --max N (diffs shown per region, default 12),
         --regions RAM,SRAM,NT,PAL,OAM (subset filter).

Frame alignment: port record N and ref probe record N cover the
same frame (NMI + main of frame N). Shadow-vs-machine OAM probes
must therefore compare SAME frame: port RAM $0200 page at frame N
vs ref OAM slice at frame N (not N+1 — the +1 comparison
fabricates X/tile residuals; established 2026-12-11, walk1
rel248/420 samples).
"""
import pathlib
import sys

REC = 14624
REGIONS = [
    ("RAM", 0, 2048),
    ("SRAM", 2048, 8192),
    ("NT", 10240, 4096),
    ("PAL", 14336, 32),
    ("OAM", 14368, 256),
]


def frame_summary(port, ref, frame, regions, max_show):
    out = []
    for name, off, n in REGIONS:
        if regions and name not in regions:
            continue
        seg_p = port[frame * REC + off: frame * REC + off + n]
        seg_r = ref[frame * REC + off: frame * REC + off + n]
        d = [i for i in range(n) if seg_p[i] != seg_r[i]]
        if d:
            shown = ", ".join(
                f"{i:#x}:{seg_p[i]:02x}/{seg_r[i]:02x}" for i in d[:max_show]
            )
            out.append(f"  {name}: {len(d)} [{shown}]")
    return out


def main(argv):
    args = [a for a in argv]
    max_show = 12
    regions = None
    if "--max" in args:
        i = args.index("--max")
        max_show = int(args[i + 1])
        del args[i:i + 2]
    if "--regions" in args:
        i = args.index("--regions")
        regions = {r.strip().upper() for r in args[i + 1].split(",")}
        del args[i:i + 2]
    if len(args) < 3:
        print(__doc__)
        return 2
    port = pathlib.Path(args[0]).read_bytes()
    ref = pathlib.Path(args[1]).read_bytes()
    nframes = min(len(port), len(ref)) // REC
    if args[2].startswith("--range"):
        lo_s, hi_s = args[2].split("=", 1)[1].split("-") if "=" in args[2] else (0, 0)
        lo, hi = int(lo_s), int(hi_s)
        for f in range(max(0, lo), min(nframes, hi + 1)):
            lines = frame_summary(port, ref, f, regions, 0)
            if lines:
                counts = []
                for name, off, n in REGIONS:
                    if regions and name not in regions:
                        continue
                    seg_p = port[f * REC + off: f * REC + off + n]
                    seg_r = ref[f * REC + off: f * REC + off + n]
                    c = sum(1 for i in range(n) if seg_p[i] != seg_r[i])
                    if c:
                        counts.append(f"{name}={c}")
                print(f"f{f}: {' '.join(counts)}")
        return 0
    frame = int(args[2])
    if not (0 <= frame < nframes):
        print(f"frame {frame} out of range (0..{nframes - 1})")
        return 1
    lines = frame_summary(port, ref, frame, regions, max_show)
    if lines:
        print(f"f{frame}:")
        print("\n".join(lines))
    else:
        print(f"f{frame}: identical")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
