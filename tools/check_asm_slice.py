#!/usr/bin/env python3
"""Mechanical slice checker for asm/zelda2.s (Gate A companion).

Checks, without a full rebuild:
  1. Every .incbin operand pair (file offset, length) in asm/zelda2.s
     stays inside the 262160-byte ROM image.
  2. The ca65 listing byte stream (per PRG segment) matches the ROM
     byte-for-byte at the corresponding file offset. This catches
     incbin restart/length slips and branch-target drift in the
     slice being edited before running the full Gate A rebuild.
  3. Per-segment totals: each PRG segment's emitted byte count
     (listing spans, with .byte/.res/.incbin lengths taken from the
     source directives they abbreviate) equals 16384. Catches
     incbin lengths that are merely short (no byte mismatch for
     the checker to see, but the segment underflows at link time).
  4. No jmp/jsr to a label operand: segment VMAs are file offsets,
     so label operands encode wrong absolute addresses; use a
     literal $XXXX (branches to labels are fine, they are relative).

Usage: tools/check_asm_slice.py [--rom PATH] [--segment PRG0]
Exit code 0 = clean, 1 = mismatches or arithmetic violations.
"""
import argparse
import pathlib
import re
import subprocess
import sys
import tempfile

ROM_SIZE = 262160
PRG_BASE = 16
BANK_SIZE = 16384


def eval_expr(expr: str) -> int:
    expr = expr.strip()
    expr = re.sub(r"\$([0-9A-Fa-f]+)", r"0x\1", expr)
    return int(eval(expr, {"__builtins__": {}}, {}))  # noqa: S307 - numeric literals only


def expanded_text(src: pathlib.Path) -> str:
    """Source text with .include "bankN.s" bodies spliced in (one level),
    so source-based scans cover the per-bank files. Listing-based
    checks are unaffected (ca65 resolves includes itself)."""
    out = []
    for line in src.read_text().splitlines():
        m = re.match(r'\s*\.include\s+"([^"]+)"', line)
        if m:
            inc = src.parent / m.group(1)
            out.append(inc.read_text())
        else:
            out.append(line)
    return "\n".join(out)


def check_incbins(src: pathlib.Path) -> list[str]:
    errors = []
    for i, line in enumerate(expanded_text(src).splitlines(), 1):
        s = line.strip()
        if not s.startswith(".incbin"):
            continue
        m = re.search(r'\.incbin\s+"[^"]*"\s*,\s*([^,]+)(?:,\s*(\S+))?', s)
        if not m:
            errors.append(f"line {i}: unparseable .incbin: {s}")
            continue
        off = eval_expr(m.group(1))
        length = eval_expr(m.group(2)) if m.group(2) else 0
        if off < 0 or length < 0 or off + length > ROM_SIZE:
            errors.append(
                f"line {i}: .incbin offset ${off:X} + len ${length:X} "
                f"exceeds ROM size ${ROM_SIZE:X}"
            )
    return errors


def directive_len(src_text: str) -> int | None:
    """True emitted length of a .byte/.res/.incbin directive, or None
    if the line is not one of those (listing abbreviates their bytes)."""
    s = src_text.strip()
    if s.startswith(".incbin"):
        m = re.search(r'\.incbin\s+"[^"]*"\s*,\s*([^,]+)(?:,\s*(\S+))?', s)
        if m:
            return eval_expr(m.group(2)) if m.group(2) else 0
        return None
    if s.startswith(".byte"):
        body = s[5:].split(";", 1)[0]
        return sum(1 for v in body.split(",") if v.strip())
    if s.startswith(".res"):
        m = re.search(r"\.res\s+(\S+?)\s*,", s)
        return eval_expr(m.group(1)) if m else None
    return None


def check_jmp_labels(src: pathlib.Path) -> list[str]:
    """Flag jmp/jsr with label operands (encode segment VMA, not CPU addr)."""
    text = expanded_text(src)
    labels = set(re.findall(r"^(\w+):", text, re.M))
    errors = []
    for i, line in enumerate(text.splitlines(), 1):
        code = line.split(";", 1)[0]
        for m in re.finditer(r"\b(jmp|jsr)\s+\(?([A-Za-z_]\w*)", code):
            if m.group(2) in labels:
                errors.append(
                    f"line {i}: {m.group(1)} to label '{m.group(2)}' encodes "
                    f"segment VMA; use a literal $XXXX operand"
                )
    return errors


def check_listing(asm: pathlib.Path, rom: bytes, only_segment: str | None) -> list[str]:
    ca65 = pathlib.Path(__file__).resolve().parent.parent / "tools/cc65/usr/bin/ca65"
    exe = str(ca65) if ca65.exists() else "ca65"
    errors: list[str] = []
    compared = 0
    with tempfile.TemporaryDirectory() as td:
        lst = pathlib.Path(td) / "zelda2.lst"
        obj = pathlib.Path(td) / "zelda2.o"
        r = subprocess.run(
            [exe, "-o", str(obj), "-l", str(lst), str(asm)],
            capture_output=True, text=True,
        )
        if r.returncode != 0:
            return [f"ca65 failed during listing generation:\n{r.stderr[:2000]}"]
        bank = None
        seg_end: dict[int, int] = {}
        for line in lst.read_text(errors="replace").splitlines():
            sm = re.search(r'\.segment\s+"((?:PRG[0-7])|(?:HDR|CHR))"', line)
            if sm:
                bank = int(sm.group(1)[3:]) if sm.group(1).startswith("PRG") else None
                continue
            if bank is None:
                continue
            if only_segment and f"PRG{bank}" != only_segment:
                continue
            m = re.match(r"^([0-9A-F]{6})r\s+\d+\s+((?:[0-9A-F]{2} )+)\s(.*)$", line)
            if not m:
                continue
            addr = int(m.group(1), 16)
            dlen = directive_len(m.group(3))
            seg_end[bank] = max(seg_end.get(bank, 0), addr + (dlen if dlen is not None else len(m.group(2).split())))
            for j, tok in enumerate(m.group(2).split()):
                if addr + j >= BANK_SIZE:
                    errors.append(
                        f"PRG{bank} segaddr ${addr + j:04X} overflows "
                        f"segment (size ${BANK_SIZE:X})"
                    )
                    continue
                fileoff = PRG_BASE + bank * BANK_SIZE + addr + j
                if fileoff >= ROM_SIZE:
                    errors.append(
                        f"PRG{bank} segaddr ${addr + j:04X} beyond bank "
                        f"(fileoff ${fileoff:X})"
                    )
                    continue
                compared += 1
                want = rom[fileoff]
                got = int(tok, 16)
                if got != want:
                    cpu = (0xC000 if bank == 7 else 0x8000) + addr + j
                    errors.append(
                        f"PRG{bank} CPU ${cpu:04X}: listing {got:02X} != ROM {want:02X}"
                    )
                    if len(errors) >= 20:
                        return errors + [f"... (stopped after {compared} compared bytes)"]
        for b, end in sorted(seg_end.items()):
            if end != BANK_SIZE:
                errors.append(
                    f"PRG{b} segment total ${end:X} != ${BANK_SIZE:X} "
                    f"(incbin/directive length slip?)"
                )
        errors.insert(0, f"compared {compared} listing bytes against ROM")
    return errors


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default="Zelda II - The Adventure of Link (USA).nes")
    ap.add_argument("--asm", default="asm/zelda2.s")
    ap.add_argument("--segment", default=None, help="e.g. PRG0 (default: all PRG banks)")
    args = ap.parse_args()

    rom = pathlib.Path(args.rom).read_bytes()
    if len(rom) != ROM_SIZE:
        print(f"FAIL: ROM size {len(rom)} != {ROM_SIZE}")
        return 1
    problems = check_incbins(pathlib.Path(args.asm))
    problems += check_jmp_labels(pathlib.Path(args.asm))
    problems += [
        e for e in check_listing(pathlib.Path(args.asm), rom, args.segment)
        if not e.startswith("compared ")
    ]
    for p in problems:
        print(f"FAIL: {p}")
    if problems:
        return 1
    print("check_asm_slice: PASS (incbin arithmetic + listing-vs-ROM clean)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
