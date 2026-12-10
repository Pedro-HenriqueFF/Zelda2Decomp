; Zelda II (USA) — matching skeleton.
; Untouched regions are .incbin'd from the local ROM copy (build/rom.nes,
; gitignored) so the rebuild stays byte-identical while routines are
; progressively replaced with real asm, one bank/routine at a time.
; Offsets: header 16, then 8x16K PRG banks, then 128K CHR.

.segment "HDR"
.incbin "build/rom.nes", 0, 16

.segment "PRG0"
.include "bank0.s"

.segment "PRG1"
.include "bank1.s"

.segment "PRG2"
.include "bank2.s"

.segment "PRG3"
.include "bank3.s"

.segment "PRG4"
.include "bank4.s"

.segment "PRG5"
.include "bank5.s"

.segment "PRG6"
.include "bank6.s"

.segment "PRG7"
.include "bank7.s"

.segment "CHR"
.incbin "build/rom.nes", $20010, $20000
