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


if __name__ == "__main__":
    unittest.main()
