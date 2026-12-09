; Zelda II (USA) — matching skeleton.
; Untouched regions are .incbin'd from the local ROM copy (build/rom.nes,
; gitignored) so the rebuild stays byte-identical while routines are
; progressively replaced with real asm, one bank/routine at a time.
; Offsets: header 16, then 8x16K PRG banks, then 128K CHR.

.segment "HDR"
.incbin "build/rom.nes", 0, 16

.segment "PRG0"
.incbin "build/rom.nes", 16, $4000

.segment "PRG1"
.incbin "build/rom.nes", $4010, $4000

.segment "PRG2"
.incbin "build/rom.nes", $8010, $4000

.segment "PRG3"
.incbin "build/rom.nes", $C010, $4000

.segment "PRG4"
.incbin "build/rom.nes", $10010, $4000

.segment "PRG5"
.incbin "build/rom.nes", $14010, $4000

.segment "PRG6"
.incbin "build/rom.nes", $18010, $4000

.segment "PRG7"
.incbin "build/rom.nes", $1C010, $4000

.segment "CHR"
.incbin "build/rom.nes", $20010, $20000
