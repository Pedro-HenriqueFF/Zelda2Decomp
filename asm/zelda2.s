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
.incbin "build/rom.nes", $1C010, $3F70
; --- Hand asm: $FF70 RESET + MMC1 serial helpers ($FF70-$FFDF).
; Absolute jsr/jmp operands are literals (segments are file-offset
; based in the cfg); labels are used only for relative branches.
reset:
        sei
        cld
        ldx #$00
        stx $2000
        inx
reset_wait:
        lda $2002
        bpl reset_wait
        dex
        beq reset_wait
        txs
        stx $8000
        stx $A000
        stx $C000
        stx $E000
        lda #$0F
        jsr $FF9D
        jsr $FFB1
        lda #$07
        jsr $FFCC
        jmp $C000
; $FF9D: MMC1 serial write (5 bits, LSB first) to $8000.
        sta $8000
        lsr a
        sta $8000
        lsr a
        sta $8000
        lsr a
        sta $8000
        lsr a
        sta $8000
        rts
; $FFB1: MMC1 serial write to $A000.
        sta $A000
        lsr a
        sta $A000
        lsr a
        sta $A000
        lsr a
        sta $A000
        lsr a
        sta $A000
        rts
; $FFC5: serial-write 0 to $E000 (entry used for bank-0 select).
        lda #$00
        beq serial_e000
; $FFC9: serial-write $0769 (current bank latch) to $E000.
        lda $0769
serial_e000:
        sta $E000
        lsr a
        sta $E000
        lsr a
        sta $E000
        lsr a
        sta $E000
        lsr a
        sta $E000
        rts
.incbin "build/rom.nes", $1C010 + $3FE0, $20

.segment "CHR"
.incbin "build/rom.nes", $20010, $20000
