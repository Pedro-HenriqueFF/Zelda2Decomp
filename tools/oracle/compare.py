#!/usr/bin/env python3
"""Compare ours.bin vs fceux.bin frame records (layout in dump_frames.rs).

Verdict is at the best frame lag in -4..+4 (boot phase differs by emulator:
power-on scanline/frame counting), frames >= skip, excluding:
- OAM region (no FCEUX Lua readback), and
- RAM stack page $0100-$01FF (emulator-defined power-on pattern).
Exit 1 if any counted byte differs at the best lag.
"""
import sys

REGIONS = [("RAM", 0, 2048), ("SRAM", 2048, 8192), ("NT", 10240, 4096),
           ("PAL", 14336, 32), ("OAM", 14368, 256)]
EXCLUDE = {"RAM": [(0x100, 0x200)]}
REC = 14624


def evaluate(ours, ext, frames, skip, lag):
    """ours[f] vs ext[f-lag]. Returns (total, {region: (nbytes, nframes, first)})."""
    excl = {name: EXCLUDE.get(name, []) for name, _, _ in REGIONS}
    per = {}
    total = 0
    for name, off, size in REGIONS:
        if name == "OAM":
            continue
        ranges = excl[name]
        nbytes = 0
        nframes = 0
        first = None
        for fr in range(skip, frames):
            g = fr - lag
            if not (0 <= g < frames):
                continue
            a = ours[fr * REC + off: fr * REC + off + size]
            b = ext[g * REC + off: g * REC + off + size]
            if a == b:
                continue
            idx = [i for i in range(size) if a[i] != b[i]
                   and not any(lo <= i < hi for lo, hi in ranges)]
            if idx:
                nbytes += len(idx)
                nframes += 1
                if first is None:
                    i = idx[0]
                    first = (fr, i, a[i], b[i])
        per[name] = (nbytes, nframes, first)
        total += nbytes
    return total, per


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

    best = None
    for lag in range(-4, 5):
        total, per = evaluate(ours, ext, frames, skip, lag)
        print(f"lag {lag:+d}: {total} differing bytes (frames>={skip})")
        if best is None or total < best[0]:
            best = (total, lag, per)
    total, lag, per = best
    print(f"best lag {lag:+d}")
    for name, _, _ in REGIONS:
        if name == "OAM":
            print("OAM: SKIPPED (no FCEUX readback)")
            continue
        nbytes, nframes, first = per[name]
        if first:
            fr, i, av, bv = first
            print(f"{name}: {nbytes} differing bytes in {nframes} frames; "
                  f"first at ours-frame {fr} offset {i:#x}: ours={av:#04x} fceux={bv:#04x}")
        else:
            print(f"{name}: MATCH")
    # Framebuffer (palette indices) at the chosen lag, plus best FB lag for info.
    fb_total = 0
    ours_fb_path = sys.argv[1] + ".fb"
    ext_fb_path = sys.argv[2] + ".fb"
    try:
        ours_fb = open(ours_fb_path, "rb").read()
        ext_fb = open(ext_fb_path, "rb").read()
    except OSError:
        ours_fb = ext_fb = None
    if ours_fb is not None and ext_fb is not None and len(ours_fb) == len(ext_fb):
        fb_rec = 256 * 240
        fb_frames = len(ours_fb) // fb_rec

        def fb_diff(lg):
            n = 0
            first = None
            for fr in range(skip, fb_frames):
                g = fr - lg
                if not (0 <= g < fb_frames):
                    continue
                a = ours_fb[fr * fb_rec:(fr + 1) * fb_rec]
                b = ext_fb[g * fb_rec:(g + 1) * fb_rec]
                if a != b:
                    idx = [i for i in range(fb_rec) if a[i] != b[i]]
                    n += len(idx)
                    if first is None and idx:
                        i = idx[0]
                        first = (fr, i, a[i], b[i])
            return n, first

        fb_total, fb_first = fb_diff(lag)
        best_fb = min((fb_diff(lg)[0], lg) for lg in range(-4, 5))
        if fb_first:
            fr, i, av, bv = fb_first
            print(f"FB: {fb_total} differing pixels at lag {lag:+d} "
                  f"(best fb lag {best_fb[1]:+d} with {best_fb[0]}); "
                  f"first at ours-frame {fr} y={i // 256} x={i % 256}: ours={av:#04x} fceux={bv:#04x}")
        else:
            print(f"FB: MATCH at lag {lag:+d}")
        total += fb_total
    else:
        print("FB: SKIPPED (no .fb dumps)")
    print("RESULT:", "MATCH" if total == 0 else f"{total} bytes differ at best lag")
    return 0 if total == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
