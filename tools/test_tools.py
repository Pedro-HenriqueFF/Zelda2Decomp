#!/usr/bin/env python3
"""Negative/positive tests for the asm-slice tooling (checker + ff_chunk).

Regression net for the slips recorded in docs/STATUS.md (short incbins the
byte-compare cannot see, jmp-to-label VMA trap, wrong $FF spans). Runs on a
synthetic 262160-byte ROM in a temp dir; never touches the real tree.

Run: python3 -m unittest discover -s tools -p 'test_*.py'
"""

import pathlib
import subprocess
import sys
import tempfile
import unittest

REPO = pathlib.Path(__file__).resolve().parent.parent
ROM_SIZE = 262160
BANK_SIZE = 16384


def fake_rom(fill_ff_banks=()):
    """Deterministic synthetic ROM: PRG bytes (i*7+3)&0xFF, optional $FF banks."""
    prg = bytearray((i * 7 + 3) & 0xFF for i in range(ROM_SIZE - 16))
    for b in fill_ff_banks:
        prg[b * BANK_SIZE:(b + 1) * BANK_SIZE] = b"\xFF" * BANK_SIZE
    return b"\x00" * 16 + bytes(prg)


class CheckerTests(unittest.TestCase):
    def setUp(self):
        self.td = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.td.name)
        self.rom = fake_rom()
        (self.root / "rom.nes").write_bytes(self.rom)
        (self.root / "asm").mkdir()

    def tearDown(self):
        self.td.cleanup()

    def run_checker(self, asm_text):
        asm = self.root / "asm" / "zelda2.s"
        asm.write_text(asm_text)
        r = subprocess.run(
            [sys.executable, str(REPO / "tools" / "check_asm_slice.py"),
             "--rom", str(self.root / "rom.nes"), "--asm", str(asm)],
            capture_output=True, text=True, cwd=REPO,
        )
        return r

    def happy_asm(self, incbin_len=BANK_SIZE - 16):
        head = ", ".join(f"${b:02X}" for b in self.rom[16:32])
        return (
            '.segment "PRG0"\n'
            f"        .byte {head}\n"
            f'.incbin "{self.root}/rom.nes", $20, ${incbin_len:X}\n'
        )

    def test_happy_path_passes(self):
        r = self.run_checker(self.happy_asm())
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_short_incbin_fails_segment_total(self):
        # 16 bytes short: byte-compare sees no mismatch, totals must catch it.
        r = self.run_checker(self.happy_asm(incbin_len=BANK_SIZE - 32))
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("segment total", r.stdout)

    def test_jmp_to_label_flagged(self):
        asm = self.happy_asm() + "foo:\n        nop\n        jmp foo\n"
        # keep segment total right: nop+jmp replace 4 incbin bytes
        asm = asm.replace(f"${BANK_SIZE - 16:X}", f"${BANK_SIZE - 20:X}")
        r = self.run_checker(asm)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("to label", r.stdout)

    def test_listing_byte_mismatch_flagged(self):
        asm = self.happy_asm().replace("$03", "$EE", 1)  # first ROM byte is $03
        r = self.run_checker(asm)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("listing", r.stdout)


class FFChunkTests(unittest.TestCase):
    def setUp(self):
        self.td = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.td.name)
        (self.root / "asm").mkdir()
        (self.root / "Zelda II - The Adventure of Link (USA).nes").write_bytes(
            fake_rom(fill_ff_banks=(1,)))
        self.bank1 = self.root / "asm" / "bank1.s"
        self.bank1.write_text('.incbin "build/rom.nes", $4010, $4000\n')

    def tearDown(self):
        self.td.cleanup()

    def run_ff(self, *args):
        return subprocess.run(
            [sys.executable, str(REPO / "tools" / "ff_chunk.py"), *args],
            capture_output=True, text=True, cwd=self.root,
        )

    def test_happy_path_writes_res_and_resume(self):
        r = self.run_ff("8000", "100", '.incbin "build/rom.nes", $4010, $4000', "4010")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        text = self.bank1.read_text()
        self.assertIn(".res $100, $FF", text)
        self.assertIn('.incbin "build/rom.nes", $4110, $3F00', text)

    def test_run_continuation_warns(self):
        # Fake bank1 is all-$FF: a short chunk must warn (not fail) that
        # the run continues past the chunk end (regression: $10F/$1BF slip).
        r = self.run_ff("8000", "100", '.incbin "build/rom.nes", $4010, $4000', "4010")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("warning", r.stderr)
        self.assertIn("continues past $8100", r.stderr)

    def test_non_ff_span_rejected(self):
        # Bank1 span at $8000 is $FF in the fake ROM; $8100 in bank0 terms is
        # not in any $FF bank — use a span crossing into bank1 offset 0 from
        # bank0 base instead: bank0 bytes are the (i*7+3) pattern, not $FF.
        r = self.run_ff("8000", "100", '.incbin "build/rom.nes", $4010, $4000', "10")
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("not all $FF", r.stderr)


class CheckDocsTests(unittest.TestCase):
    """check_docs.py must catch the drift it was written for (ROADMAP Phase 0)."""

    def run_checker(self, root):
        return subprocess.run(
            [sys.executable, str(REPO / "tools" / "check_docs.py"), "--root", str(root)],
            capture_output=True, text=True,
        )

    def make_root(self, root, status_extra="", assets_lines=6, n_tests=2):
        (root / "crates/z2-core/src").mkdir(parents=True)
        (root / "crates/z2-core/tests").mkdir(parents=True)
        (root / "docs").mkdir(parents=True)
        assets = ["pub static GAMEPLAY_DIFFS: &[u8] = &[];"] + \
                 ["pub static GAMEPLAY_SCROLL: &[u8] = &[];"] + \
                 ["// filler"] * (assets_lines - 2)
        (root / "crates/z2-core/src/assets.rs").write_text("\n".join(assets) + "\n")
        (root / "crates/z2-core/tests/t.rs").write_text("#[test]\n" * n_tests)
        fmt = lambda n: f"{n:,}"
        status = (
            f"| Automated tests | {n_tests} passing |\n"
            f"assets.rs scaffolding: {assets_lines} lines, 2 statics (GAMEPLAY)\n"
            f"- Q7 [PORT] assets.rs scaffolding burn-down ({fmt(assets_lines)} lines tracked; "
            f"GAMEPLAY_DIFFS l.1 + GAMEPLAY_SCROLL l.2 dominate)\n"
            "**NEXT:** test pointer\n"
            + status_extra
        )
        (root / "docs/STATUS.md").write_text(status)
        for name in ("README.md", "docs/SETUP.md", "docs/GOLDEN.md"):
            (root / name).parent.mkdir(parents=True, exist_ok=True)
            (root / name).write_text("clean\n")
        return root

    def test_happy_path_passes(self):
        with tempfile.TemporaryDirectory() as td:
            root = self.make_root(pathlib.Path(td))
            r = self.run_checker(root)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_test_count_drift_caught(self):
        with tempfile.TemporaryDirectory() as td:
            root = self.make_root(pathlib.Path(td), n_tests=3)
            # STATUS still claims 3 via n_tests param; tamper the crates count instead:
            (root / "crates/z2-core/tests/t.rs").write_text("#[test]\n" * 2)
            r = self.run_checker(root)
            self.assertNotEqual(r.returncode, 0)
            self.assertIn("automated tests", r.stdout)

    def test_stale_phrase_caught(self):
        with tempfile.TemporaryDirectory() as td:
            root = self.make_root(pathlib.Path(td))
            (root / "README.md").write_text("Phase 0 infrastructure\n")
            r = self.run_checker(root)
            self.assertNotEqual(r.returncode, 0)
            self.assertIn("stale phrase", r.stdout)

    def test_missing_next_pointer_caught(self):
        with tempfile.TemporaryDirectory() as td:
            root = self.make_root(pathlib.Path(td))
            p = root / "docs/STATUS.md"
            p.write_text(p.read_text().replace("**NEXT:** test pointer\n", ""))
            r = self.run_checker(root)
            self.assertNotEqual(r.returncode, 0)
            self.assertIn("NEXT", r.stdout)


class DeleteDiffsTests(unittest.TestCase):
    """delete_diffs must never touch GAMEPLAY_SCROLL rows that share
    a rel number with deleted diffs (2026-12-11 scroll-row incident)."""

    def make_assets(self, root):
        p = root / "crates/z2-core/src/assets.rs"
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(
            "pub static GAMEPLAY_DIFFS: &[(u16, u8, u16, u8)] = &[\n"
            "    (1250, 0, 0x0000, 0x40),\n"
            "    (1251, 0, 0x0001, 0x41),\n"
            "];\n"
            "pub static GAMEPLAY_SCROLL: &[ScrollEntry] = &[\n"
            "    (1250, 0x0800, 0, 0xb2, 16, 0, 0, 2),\n"
            "    (1251, 0x0800, 0, 0xb2, 16, 0, 0, 2),\n"
            "];\n"
        )
        return p

    def run_tool(self, root, *args):
        return subprocess.run(
            [sys.executable, str(REPO / "tools/delete_diffs.py"), *args],
            cwd=root, capture_output=True, text=True,
        )

    def test_scroll_row_survives(self):
        with tempfile.TemporaryDirectory() as td:
            root = pathlib.Path(td)
            p = self.make_assets(root)
            r = self.run_tool(root, "1250")
            self.assertEqual(r.returncode, 0, r.stderr)
            self.assertIn("removed 1", r.stdout)
            text = p.read_text()
            self.assertNotIn("(1250, 0,", text)
            self.assertIn("(1250, 0x0800,", text)
            self.assertIn("(1251, 0,", text)

    def test_dry_run_writes_nothing(self):
        with tempfile.TemporaryDirectory() as td:
            root = pathlib.Path(td)
            p = self.make_assets(root)
            before = p.read_text()
            r = self.run_tool(root, "1250", "--dry-run")
            self.assertEqual(r.returncode, 0, r.stderr)
            self.assertEqual(p.read_text(), before)


class RamdiffTests(unittest.TestCase):
    def test_region_counts(self):
        rec = 14624
        port = bytearray(rec * 2)
        ref = bytearray(rec * 2)
        # frame 1: SRAM offset 0x10 and OAM offset 0xF8 differ
        port[rec + 2048 + 0x10] = 0xAA
        ref[rec + 2048 + 0x10] = 0xBB
        port[rec + 14368 + 0xF8] = 0x0F
        ref[rec + 14368 + 0xF8] = 0xF8
        with tempfile.TemporaryDirectory() as td:
            pp = pathlib.Path(td) / "p.bin"
            rp = pathlib.Path(td) / "r.bin"
            pp.write_bytes(bytes(port))
            rp.write_bytes(bytes(ref))
            r = subprocess.run(
                [sys.executable, str(REPO / "tools/ramdiff.py"), str(pp), str(rp), "1"],
                capture_output=True, text=True,
            )
            self.assertEqual(r.returncode, 0, r.stderr)
            self.assertIn("SRAM: 1", r.stdout)
            self.assertIn("OAM: 1", r.stdout)
            r0 = subprocess.run(
                [sys.executable, str(REPO / "tools/ramdiff.py"), str(pp), str(rp), "0"],
                capture_output=True, text=True,
            )
            self.assertIn("identical", r0.stdout)


if __name__ == "__main__":
    unittest.main()
