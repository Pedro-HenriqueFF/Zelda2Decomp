#!/usr/bin/env python3
"""Same-frame shadow-vs-machine OAM probe.

Compares port shadow OAM (RAM $0200-$02FF in a ram_dump record)
against reference machine OAM (probe OAM slice) at the SAME
frame (record N covers NMI+main of frame N in both dumps; the
+N1 comparison fabricates X/tile residuals — see ramdiff.py).

Usage: python3 tools/shadow_probe.py <port.bin> <ref.bin> <f0-f1> [<f0-f1>...]
Frames are dump record indices (0-based). Prints per-entry
mismatch byte counts and first bad frame per entry.
"""
import pathlib
import sys

REC = 14624
SHADOW_OFF = 0x200
MACH_OFF = 10240 + 4096 + 32


def probe(port: bytes, ref: bytes, f0: int, f1: int) -> dict:
    bad = {}
    for f in range(f0, f1 + 1):
        s = port[f * REC + SHADOW_OFF: f * REC + SHADOW_OFF + 256]
        m = ref[f * REC + MACH_OFF: f * REC + MACH_OFF + 256]
        if len(s) < 256 or len(m) < 256:
            break
        for i in range(256):
            if s[i] != m[i]:
                e = bad.setdefault(i // 4, [0, f])
                e[0] += 1
    return bad


def main(argv) -> int:
    if len(argv) < 4:
        print(__doc__)
        return 2
    port = pathlib.Path(argv[1]).read_bytes()
    ref = pathlib.Path(argv[2]).read_bytes()
    for spec in argv[3:]:
        a, b = spec.split("-")
        bad = probe(port, ref, int(a), int(b))
        label = f"frames {a}-{b}"
        if not bad:
            print(f"{label}: shadow exact")
        else:
            items = ", ".join(
                f"e{e}:{n}@{f}" for e, (n, f) in sorted(bad.items())
            )
            print(f"{label}: {items}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
