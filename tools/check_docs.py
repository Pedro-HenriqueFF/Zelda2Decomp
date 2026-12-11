#!/usr/bin/env python3
"""Docs-number drift checker (ROADMAP Phase 0).

Verifies hand-written numbers in docs/STATUS.md against live counts, and
guards a regression list of stale phrases in README/SETUP/GOLDEN:

- Automated-tests total in STATUS vs the count of #[test] fns in crates/.
- Generated assets line (lines + statics) vs assets.rs reality
  (this catches a forgotten `tools/sync_status.py` run).
- Q7 burn-down prose: tracked-line total + GAMEPLAY_DIFFS/GAMEPLAY_SCROLL
  line refs vs assets.rs reality.
- A NEXT: pointer line exists under STATUS "Next units".
- Stale phrases (docs that were once true, now false) must not reappear.

Exit 0 = PASS. Run: python3 tools/check_docs.py [--root DIR]
"""

import argparse
import pathlib
import re
import sys

STALE_PHRASES = {
    "README.md": [
        "Phase 0 infrastructure",
        "not yet implemented",
    ],
    "docs/SETUP.md": [
        "ca65 must be on PATH",
        "TITLE/OAM statics via their",
    ],
    "docs/GOLDEN.md": [
        "(when they exist)",
    ],
    "docs/STATUS.md": [
        "$C690 generic computation pending",
        "$D625` enemy loop\n  skipped in driver",
    ],
}


def count_tests(root: pathlib.Path) -> int:
    n = 0
    for p in (root / "crates").rglob("*.rs"):
        n += p.read_text(errors="replace").count("#[test]")
    return n


def assets_stats(root: pathlib.Path):
    lines = (root / "crates/z2-core/src/assets.rs").read_text().splitlines()
    statics = sum(1 for ln in lines if ln.startswith("pub static "))
    refs = {}
    for name in ("GAMEPLAY_DIFFS", "GAMEPLAY_SCROLL"):
        refs[name] = next(
            (i + 1 for i, ln in enumerate(lines) if f"pub static {name}" in ln),
            None,
        )
    return len(lines), statics, refs


def collect_errors(root: pathlib.Path) -> list:
    errors = []
    status_path = root / "docs/STATUS.md"
    if not status_path.is_file():
        return [f"missing {status_path}"]
    status = status_path.read_text()

    # Automated-tests total vs live #[test] count.
    m = re.search(r"\| Automated tests \| (\d+) passing", status)
    actual_tests = count_tests(root)
    if not m:
        errors.append("STATUS: automated-tests row not found")
    elif int(m.group(1)) != actual_tests:
        errors.append(
            f"STATUS: automated tests says {m.group(1)}, live #[test] count is {actual_tests}"
        )

    # Generated assets line vs assets.rs reality.
    a_lines, a_statics, refs = assets_stats(root)
    m = re.search(r"assets\.rs scaffolding: ([\d,]+) lines, (\d+) statics", status)
    if not m:
        errors.append("STATUS: generated assets line not found (run tools/sync_status.py)")
    else:
        if int(m.group(1).replace(",", "")) != a_lines:
            errors.append(
                f"STATUS: generated assets lines {m.group(1)} != actual {a_lines} "
                "(run tools/sync_status.py)"
            )
        if int(m.group(2)) != a_statics:
            errors.append(
                f"STATUS: generated assets statics {m.group(2)} != actual {a_statics} "
                "(run tools/sync_status.py)"
            )

    # Q7 burn-down prose numbers.
    q7 = next(
        (ln for ln in status.splitlines() if "assets.rs scaffolding burn-down" in ln),
        "",
    )
    m = re.search(r"\(([\d,]+) lines tracked", q7)
    if not m:
        errors.append("STATUS: Q7 line tracked-total not found")
    elif int(m.group(1).replace(",", "")) != a_lines:
        errors.append(f"STATUS: Q7 tracked total {m.group(1)} != actual {a_lines}")
    for name, actual in refs.items():
        m = re.search(rf"{name} l\.(\d+)", q7)
        if not m:
            errors.append(f"STATUS: Q7 line ref for {name} not found")
        elif int(m.group(1)) != actual:
            errors.append(f"STATUS: Q7 {name} l.{m.group(1)} != actual line {actual}")

    # NEXT pointer under Next units.
    if not any(ln.startswith("**NEXT:**") for ln in status.splitlines()):
        errors.append("STATUS: no **NEXT:** pointer line (see ROADMAP Phase 0)")

    # Stale-phrase regression list.
    for rel, phrases in STALE_PHRASES.items():
        p = root / rel
        if not p.is_file():
            errors.append(f"missing {p}")
            continue
        text = p.read_text()
        for phrase in phrases:
            if phrase in text:
                errors.append(f"{rel}: stale phrase present: {phrase!r}")
    return errors


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(pathlib.Path(__file__).resolve().parent.parent))
    args = ap.parse_args()
    root = pathlib.Path(args.root)
    errors = collect_errors(root)
    if errors:
        print("check_docs: FAIL")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("check_docs: PASS (STATUS numbers + stale-phrase list clean)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
