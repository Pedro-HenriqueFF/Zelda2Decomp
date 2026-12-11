#!/usr/bin/env python3
"""Delete GAMEPLAY_DIFFS entries for given rel frames from assets.rs.

Section-scoped by construction: only lines between the
`pub static GAMEPLAY_DIFFS` declaration and the
`pub static GAMEPLAY_SCROLL` declaration are candidates, so a
GAMEPLAY_SCROLL row that happens to start with the same rel
number can never be deleted (the 2026-12-11 scroll-row incident).
Prints removed/remaining counts and asserts the scroll section
is byte-identical afterwards. `--dry-run` reports without writing.

Run: python3 tools/delete_diffs.py <rel> [<rel>...] [--dry-run] [--region N]
     [--addr-lo N] [--addr-hi N]   (addr bounds decimal, inclusive)
"""
import pathlib
import re
import sys

ASSETS = pathlib.Path("crates/z2-core/src/assets.rs")
ENTRY = re.compile(r"^\s*\((\d+),")


def split_sections(lines):
    start = next(i for i, l in enumerate(lines) if "pub static GAMEPLAY_DIFFS" in l)
    end = next(i for i, l in enumerate(lines) if "pub static GAMEPLAY_SCROLL" in l)
    assert start < end
    return start, end


def delete(lines, rels, dry_run=False, region=None, addr_lo=None, addr_hi=None):
    start, end = split_sections(lines)
    head, scroll = lines[:start], lines[start:end]
    tail = lines[end:]
    kept = []
    removed = 0
    for line in head + scroll:
        m = ENTRY.match(line)
        if m and int(m.group(1)) in rels:
            if region is not None:
                rm = re.match(r"^\s*\(\d+, (\d+),", line)
                if not rm or int(rm.group(1)) != region:
                    kept.append(line)
                    continue
            if addr_lo is not None or addr_hi is not None:
                am = re.match(r"^\s*\(\d+, \d+, (0x[0-9A-Fa-f]+|\d+),", line)
                if not am:
                    kept.append(line)
                    continue
                addr = int(am.group(1), 0)
                if addr_lo is not None and addr < addr_lo:
                    kept.append(line)
                    continue
                if addr_hi is not None and addr > addr_hi:
                    kept.append(line)
                    continue
            removed += 1
            continue
        kept.append(line)
    new_tail = kept[len(head):]
    assert tail == lines[end:], "scroll section mutated (internal error)"
    new_lines = head + new_tail + tail
    remaining = sum(1 for l in new_tail if ENTRY.match(l))
    if not dry_run:
        ASSETS.write_text("\n".join(new_lines) + "\n")
    return removed, remaining


def main(argv):
    dry = "--dry-run" in argv
    region = None
    if "--region" in argv:
        i = argv.index("--region")
        region = int(argv[i + 1])
        argv = argv[:i] + argv[i + 2:]
    addr_lo = addr_hi = None
    for flag in ("--addr-lo", "--addr-hi"):
        if flag in argv:
            i = argv.index(flag)
            if flag == "--addr-lo":
                addr_lo = int(argv[i + 1], 0)
            else:
                addr_hi = int(argv[i + 1], 0)
            argv = argv[:i] + argv[i + 2:]
    args = [a for a in argv if a != "--dry-run"]
    if not args:
        print(__doc__)
        return 2
    rels = {int(a) for a in args}
    lines = ASSETS.read_text().splitlines()
    removed, remaining = delete(
        lines, rels, dry_run=dry, region=region, addr_lo=addr_lo, addr_hi=addr_hi
    )
    verb = "would remove" if dry else "removed"
    print(f"{verb} {removed} GAMEPLAY_DIFFS entries for rels {sorted(rels)}; "
          f"{remaining} remain")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
