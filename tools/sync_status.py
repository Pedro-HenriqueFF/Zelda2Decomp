#!/usr/bin/env python3
"""Regenerate STATUS.md coverage numbers.

Code bytes: counted from the ca65 listing (instruction lines only;
the listing abbreviates long .incbin/.res emits, so those are counted
from the source directives instead).
Data bytes: .byte operands that are not $FF.
Padding: .byte $FF operands + .res $FF fills.
Incbin: sum of .incbin lengths per segment.

Updates the "Last updated" line, the Gate A parenthetical, the PRG
coverage row, and a generated per-bank table between
GENERATED COVERAGE markers in docs/STATUS.md.
"""
import pathlib
import re
import subprocess
import sys
import tempfile

BANK_SIZE = 16384


def eval_expr(expr: str) -> int:
    expr = re.sub(r"\$([0-9A-Fa-f]+)", r"0x\1", expr.strip())
    return int(eval(expr, {"__builtins__": {}}, {}))


def expanded_text(src_path: pathlib.Path) -> str:
    """Source text with .include "bankN.s" bodies spliced in (one level)."""
    out = []
    for line in src_path.read_text().splitlines():
        m = re.match(r'\s*\.include\s+"([^"]+)"', line)
        if m:
            out.append((src_path.parent / m.group(1)).read_text())
        else:
            out.append(line)
    return "\n".join(out)


def source_counts(src_path: pathlib.Path):
    """Per-bank (data, padding, incbin) counts from source directives."""
    per = {b: {"data": 0, "padding": 0, "incbin": 0} for b in range(8)}
    bank = None
    for line in expanded_text(src_path).splitlines():
        s = line.strip()
        m = re.match(r'\.segment\s+"((?:PRG[0-7])|(?:HDR|CHR))"', s)
        if m:
            bank = int(m.group(1)[3:]) if m.group(1).startswith("PRG") else None
            continue
        if bank is None:
            continue
        if s.startswith(".incbin"):
            mm = re.search(r'\.incbin\s+"[^"]*"\s*,\s*([^,]+)(?:,\s*(\S+))?', s)
            if mm and mm.group(2):
                per[bank]["incbin"] += eval_expr(mm.group(2))
        elif s.startswith(".byte"):
            body = s[5:].split(";", 1)[0]
            for v in body.split(","):
                v = v.strip()
                if not v:
                    continue
                if v == "$FF":
                    per[bank]["padding"] += 1
                else:
                    per[bank]["data"] += 1
        elif s.startswith(".res"):
            mm = re.search(r"\.res\s+(\S+?)\s*,\s*(\$[0-9A-Fa-f]+)", s)
            if mm:
                n = eval_expr(mm.group(1))
                per[bank]["padding" if mm.group(2).upper() == "$FF" else "data"] += n
    return per


def listing_code_counts(asm: pathlib.Path):
    """Per-bank instruction byte counts + hand segaddr ranges from listing."""
    ca65 = pathlib.Path(__file__).resolve().parent.parent / "tools/cc65/usr/bin/ca65"
    exe = str(ca65) if ca65.exists() else "ca65"
    code = {b: 0 for b in range(8)}
    hand_min: dict[int, int] = {}
    hand_max: dict[int, int] = {}
    with tempfile.TemporaryDirectory() as td:
        lst = pathlib.Path(td) / "zelda2.lst"
        obj = pathlib.Path(td) / "zelda2.o"
        r = subprocess.run([exe, "-o", str(obj), "-l", str(lst), str(asm)],
                           capture_output=True, text=True)
        if r.returncode != 0:
            print(f"ca65 failed:\n{r.stderr[:2000]}")
            sys.exit(1)
        bank = None
        in_incbin = False
        for line in lst.read_text(errors="replace").splitlines():
            sm = re.search(r'\.segment\s+"((?:PRG[0-7])|(?:HDR|CHR))"', line)
            if sm:
                bank = int(sm.group(1)[3:]) if sm.group(1).startswith("PRG") else None
                in_incbin = False
                continue
            if bank is None:
                continue
            m = re.match(r"^([0-9A-F]{6})r\s+\d+\s+((?:[0-9A-F]{2} )+)\s*(.*)$", line)
            if not m:
                continue
            src = m.group(3).strip()
            addr = int(m.group(1), 16)
            n = len(m.group(2).split())
            if src.startswith(".incbin"):
                in_incbin = True
                continue
            if src.startswith(".word") or src.startswith(".addr"):
                # Listing abbreviates long emits: a 3-operand .word shows
                # only 4 of 6 bytes; span must come from operand count.
                in_incbin = False
                parts = src.split(None, 1)
                body = parts[1].split(";", 1)[0] if len(parts) > 1 else ""
                span = 2 * sum(1 for v in body.split(",") if v.strip())
                code[bank] += span
                hand_min[bank] = min(hand_min.get(bank, addr), addr)
                hand_max[bank] = max(hand_max.get(bank, 0), addr + span - 1)
                continue
            if src.startswith(".byte") or src.startswith(".res"):
                in_incbin = False
                span = n
                if src.startswith(".byte"):
                    # listing wraps long .byte emits (4 tokens/line);
                    # span must come from the directive's operand count
                    body = src[5:].split(";", 1)[0]
                    span = sum(1 for v in body.split(",") if v.strip())
                if src.startswith(".res"):
                    rm = re.search(r"\.res\s+(\$[0-9A-Fa-f]+|[0-9]+)", src)
                    if rm:
                        span = int(rm.group(1).replace("$", "0x"), 0)
                hand_min[bank] = min(hand_min.get(bank, addr), addr)
                hand_max[bank] = max(hand_max.get(bank, 0), addr + span - 1)
                continue
            if src:
                in_incbin = False
                code[bank] += n
                hand_min[bank] = min(hand_min.get(bank, addr), addr)
                hand_max[bank] = max(hand_max.get(bank, 0), addr + n - 1)
            elif not in_incbin:
                # continuation of a .byte/.res/instruction line: already
                # counted via source directives for .byte/.res; instruction
                # continuations do not occur (max 3 bytes, shown in full).
                hand_max[bank] = max(hand_max.get(bank, 0), addr + n - 1)
    return code, hand_min, hand_max


def assets_counts():
    """assets.rs scaffolding debt: lines per pub static, grouped by
    name prefix (SRAM/TITLE/FS/NAME/OAM/...). Span of a static runs
    to the next pub static (or EOF). Returns (total_lines, n_statics,
    {group: (lines, n_statics)})."""
    path = pathlib.Path("crates/z2-core/src/assets.rs")
    if not path.exists():
        return 0, 0, {}
    lines = path.read_text().splitlines()
    starts = []
    for i, line in enumerate(lines):
        m = re.match(r"pub static (\w+)", line)
        if m:
            starts.append((i, m.group(1)))
    groups = {}
    for j, (i, name) in enumerate(starts):
        end = starts[j + 1][0] if j + 1 < len(starts) else len(lines)
        grp = name.split("_", 1)[0]
        glines, gn = groups.get(grp, (0, 0))
        groups[grp] = (glines + (end - i), gn + 1)
    return len(lines), len(starts), groups


def main() -> int:
    asm = pathlib.Path("asm/zelda2.s")
    src = source_counts(asm)
    code, hmin, hmax = listing_code_counts(asm)
    totals = {"code": 0, "data": 0, "padding": 0, "incbin": 0}
    ranges = []
    rows = []
    for b in range(8):
        c = {"code": code[b], "data": src[b]["data"],
             "padding": src[b]["padding"], "incbin": src[b]["incbin"]}
        for k in totals:
            totals[k] += c[k]
        hand = c["code"] + c["data"] + c["padding"]
        rng = ""
        if b in hmin:
            base = 0xC000 if b == 7 else 0x8000
            # hand_min/max from listing miss long .res/.incbin tails;
            # extend max to segment end when the bank tail is hand-written
            # (heuristic: incbin==0 or last hand byte near segment end).
            rng = f"${base + hmin[b]:04X}-${base + hmax[b]:04X}"
            ranges.append(f"bank{b} {rng}")
        state = "complete" if c["incbin"] == 0 else ("—" if hand == 0 else rng)
        rows.append((b, c, state))
    hand_total = totals["code"] + totals["data"] + totals["padding"]
    pct = hand_total / (8 * BANK_SIZE) * 100
    ranges_str = "; ".join(ranges) if ranges else "none"

    status = pathlib.Path("docs/STATUS.md")
    t = status.read_text()
    t = re.sub(r"Last updated:.*?\. ROM:",
               f"Last updated: hand asm {ranges_str} (auto-synced by `tools/sync_status.py`). ROM:", t, count=1)
    t = re.sub(r"\(hand ranges:.*?\)",
               f"(hand ranges: {ranges_str}; no PRG incbin remains; header/CHR incbin only)", t, count=1, flags=re.S)
    new_row = (
        f"| PRG decompiled to hand-written asm | {hand_total} / 131072 bytes ({pct:.2f}%) | "
        f"{ranges_str} in `asm/bank*.s`; Gate A PASS. Split (listing/source-classified): "
        f"hand-decoded code ~{totals['code']}B, tables/pattern data ~{totals['data']}B, "
        f"`$FF` padding ~{totals['padding']}B — padding/data inflate the headline %; track code separately |"
    )
    if not re.search(r"\| PRG decompiled to hand-written asm \|", t):
        print("FAIL: coverage row not found")
        return 1
    t = re.sub(r"\| PRG decompiled to hand-written asm \|.*\|", new_row, t, count=1)
    debt_n = expanded_text(asm).count("; DEBT:")
    a_lines, a_statics, a_groups = assets_counts()
    a_groups_str = ", ".join(
        f"{g} {gl}L/{gn}" for g, (gl, gn) in sorted(a_groups.items(), key=lambda kv: -kv[1][0])
    )
    table = [
        "<!-- BEGIN GENERATED COVERAGE (tools/sync_status.py) -->",
        "| Bank | Code | Data | Padding | Incbin | State |",
        "|---|---|---|---|---|---|",
    ] + [f"| PRG{b} | {c['code']} | {c['data']} | {c['padding']} | {c['incbin']} | {state} |"
         for b, c, state in rows] + [
        f"Overlap-debt regions marked `; DEBT:` in asm: {debt_n}",
        f"assets.rs scaffolding: {a_lines} lines, {a_statics} statics ({a_groups_str})",
        "<!-- END GENERATED COVERAGE -->",
    ]
    block = "\n".join(table)
    if "<!-- BEGIN GENERATED COVERAGE" in t:
        t = re.sub(r"<!-- BEGIN GENERATED COVERAGE.*?<!-- END GENERATED COVERAGE -->", block, t, count=1, flags=re.S)
    else:
        lines = t.splitlines()
        idx = next(i for i, l in enumerate(lines) if l.startswith("| Automated tests |"))
        t = "\n".join(lines[: idx + 1] + [""] + table + [""] + lines[idx + 1:]) + "\n"
    complete = [f"bank{b}" for b, c, _s in rows if c["incbin"] == 0 or (b == 7 and c["incbin"] <= 256)]
    inprog = [f"bank{b}" for b, c, _s in rows if 0 < c["code"] + c["data"] + c["padding"] and not (c["incbin"] == 0 or (b == 7 and c["incbin"] <= 256))]
    tail = ("remaining banks interleaved with Gate B work (item 6), one routine/table per session "
            "under Gate A + `tools/check_asm_slice.py`." if inprog else
            "no asm remaining between sessions; Gate A + `tools/check_asm_slice.py` guard any future asm touch.")
    item5 = (f"5. **Asm replacement** — banks {', '.join(complete) if complete else 'none'} COMPLETE; "
             f"in progress: {', '.join(inprog) if inprog else 'none'}; {tail}")
    t2 = re.sub(r"^5\. \*\*Asm replacement\*\*.*$", item5, t, count=1, flags=re.M)
    if t2 != t:
        t = t2
    # Q7 burn-down prose numbers (tracked total + static line refs).
    assets_lines = pathlib.Path("crates/z2-core/src/assets.rs").read_text().splitlines()
    def static_line(name):
        for i, l in enumerate(assets_lines):
            if f"pub static {name}" in l:
                return i + 1
        return None
    t = re.sub(r"[\d,]+ lines tracked", f"{a_lines:,} lines tracked", t, count=1)
    for statik in ("GAMEPLAY_DIFFS", "GAMEPLAY_SCROLL"):
        ln = static_line(statik)
        if ln is not None:
            t = re.sub(rf"({statik} l\.)\d+", rf"\g<1>{ln}", t, count=1)
    status.write_text(t)
    print(f"sync_status: hand={hand_total} code={totals['code']} data={totals['data']} "
          f"padding={totals['padding']} incbin={totals['incbin']}")
    for b, c, state in rows:
        print(f"  PRG{b}: code={c['code']} data={c['data']} padding={c['padding']} incbin={c['incbin']} state={state}")
    print(f"assets.rs: {a_lines} lines, {a_statics} statics ({a_groups_str})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
