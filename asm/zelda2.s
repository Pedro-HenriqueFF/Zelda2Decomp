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
.incbin "build/rom.nes", $1C010, $7B
; --- Hand asm: $C07B NMI handler ($C07B-$C1B5).
; The head's two outward branches (to the $C060 save-tail and
; the $C077 plp/jmp tail, both before this block) are encoded
; as raw displacements; all other branches use local labels.
nmi:
        php
        bit $0100
        .byte $10, $DF             ; bpl $C060 (save regs tail)
        .byte $50, $F4             ; bvc $C077 (plp; jmp $A610)
        plp
        pha
        lda $FF
        and #$7C
        ora $0747
        sta $FF
        sta $2000
        lda $0727
        beq nmi_body
nmi_body:
        ldy #$00
        lda $FE
        and #$E0
        ldy $0726
        bne nmi_mask
        lda $FE
        ora #$18
        ora $0768
nmi_mask:
        sta $FE
        and #$E1
        sta $2001
        ldx $2002
        lda #$00
        sta $2005
        sta $2005
        sta $2003
        lda #$02
        sta $4014
        lda $07AE
        beq nmi_upload
        jsr $FD82
nmi_upload:
        lda $0725
        asl a
        tax
        lda $C03D,x
        sta $00
        lda $C03E,x
        sta $01
        jsr $D2EC
        lda #$3F
        sta $2006
        ldy #$00
        sty $2006
        sty $2006
        sty $2006
        lda $0768
        bne nmi_tail
        lda $FF
        sta $2000
        ldx $2002
        lda $FD
        sta $2005
        lda $FC
        sta $2005
nmi_tail:
        lda $FE
        sta $2001
        ldx $0725
        beq nmi_stream
        iny
        cpx #$01
        beq nmi_dec
        iny
        lda #$00
        cpx #$02
        bne nmi_store
nmi_dec:
        dec $0725
nmi_stream:
        ldx $C05D,y
        lda #$00
        sta $0301,x
        lda #$FF
        sta $0302,x
        lda $0725
nmi_store:
        sta $0725
        jsr $C1C1
        lda $F7
        sta $0744
        jsr $D346
        lda $DE
        beq nmi_c146
        lda $0763
        ora $0764
        bne nmi_after
nmi_c146:
        lda $0729
        beq nmi_after
        jsr $C1CD
nmi_after:
        lda $074C
        beq nmi_c164
        cmp #$02
        bcc nmi_exit
        lda $0524
        cmp #$03
        bcc nmi_c169
        cmp #$07
        bcs nmi_c169
        bcc nmi_exit
nmi_c164:
        lda $0524
        bne nmi_exit
nmi_c169:
        ldx #$0C
        dec $0500
        bpl nmi_loop1
        lda #$14
        sta $0500
        ldx #$18
nmi_loop1:
        lda $0501,x
        beq nmi_next
        dec $0501,x
nmi_next:
        dex
        bpl nmi_loop1
        .byte $EE, $12, $00       ; inc $0012 (absolute in ROM)
        ldx #$00
        ldy #$09
        lda $051A
        and #$02
        sta $00
        lda $051B
        and #$02
        eor $00
        clc
        beq nmi_ror_clear
        sec
nmi_ror_clear:
        ror $051A,x
        inx
        dey
        bne nmi_ror_clear
        jsr $D250
        jsr $C2CA
nmi_exit:
        lda $2002
        lda $FF
        ora #$80
        sta $FF
        sta $2000
        pla
        rti
; --- Hand asm: $C1B6 CHR-bank cycler + $C1CD walk check.
chr_cycle:
        lda $07AB
        clc
        adc #$D8
        sta $07AB
        bcc chr_cycle_done
        lda #$06
        jsr $FFCC
        jsr $9000
        jmp $FFC5
chr_cycle_done:
        rts
walk_check:
        jsr $FFC5
        lda $0736
        cmp #$0B
        bne walk_check_c220
        jsr $C1DD
        jmp $FFC9
walk_gate:
        jsr $CF30
        cmp #$01
        bne walk_gate_c206
        lda $056B
        cmp #$02
        bne walk_gate_c206
        lda $0561
        cmp #$06
        bne walk_gate_c206
        lda $3B
        cmp #$02
        bcc walk_gate_c206
        lda $0796
        lsr a
        bcc walk_gate_c206
        lda #$01
        sta $0524
        jmp $A7AB
walk_gate_c206:
        lda $0524
        beq walk_gate_c218
        lda $074C
        cmp #$02
        bcs walk_gate_c218
        jsr $D250
        jsr $968D
walk_gate_c218:
        lda $074C
        bne walk_gate_c233
        jmp $9D91
walk_check_c220:
        lda $0524
        ldy $0567
        bne walk_check_c23a
        jsr $D385
        .byte $56, $A2, $0F, $A3, $9C, $A1, $34, $A3 ; $D385 table
walk_gate_c233:
        cmp #$02
        .byte $B0, $0E              ; bcs $C245 (next routine)
        jmp $9D54
walk_check_c23a:
        jsr $D385
        .byte $99, $A1, $15, $A3, $29, $A3, $38, $A3 ; $D385 table
; --- Hand asm: $C245 router + $C258 copy helper + $C265 tables.
        cmp #$05
        .byte $B0, $D7              ; bcs $C220
        jsr $FFC9
        jmp $B082
; $C250:
        jsr $FFC9
        jsr $C258
        jmp $FFC5
; $C258: copy two ($0E),y bytes to $053E,x/$054C,x.
        lda ($0E),y
        sta $053E,x
        iny
        lda ($0E),y
        sta $054C,x
        inx
        rts
; $C265: $0600-page pointer table (16 words, $CF30 index).
        .byte $00, $06, $60, $06, $60, $06, $80, $06
        .byte $A0, $06, $20, $06, $60, $06, $60, $06
        .byte $80, $06, $A0, $06, $40, $06, $60, $06
        .byte $60, $06, $80, $06, $A0, $06, $C0, $06
; $C285/$C289/$C28D/$C291 mask tables.
        .byte $F7, $FB, $FD, $FE
        .byte $7F, $BF, $DF, $EF
        .byte $08, $04, $02, $01
        .byte $80, $40, $20, $10
; $C295: flag word at ($00),y from $C2B3, AND-mask by carry.
        jsr $C2B3
        bcc c295_alt
        and $C285,x
        sta ($00),y
        rts
c295_alt:
        and $C289,x
        sta ($00),y
        rts
; $C2A5: same fetch, AND only (no store).
        jsr $C2B3
        bcc c2a5_alt
        and $C28D,x
        rts
c2a5_alt:
        and $C291,x
        rts
; $C2B3: $CF30 index -> $C265 word -> $00/$01 ptr; bit select
; by $0561>>1 into ($00),y; returns byte in A.
        jsr $CF30
        asl a
        tay
        lda $C265,y
        sta $00
        lda $C266,y
        sta $01
        lda $0561
        lsr a
        tay
        lda ($00),y
        rts
; --- Hand asm: $C2CA stage-dispatch stub ($D385 table).
        ldy #$00
        sty $0727
        sty $0729
        jsr $D174
        jsr $D385
        .byte $4F, $C3, $E6, $C2, $1E, $C3, $27, $CB
        .byte $64, $C3, $8D, $C3, $10, $C4
; --- Hand asm: $C2E6 stage dispatch by $0736 ($D168 index).
        jsr $D168
        jsr $D385
        .byte $40, $CD, $B3, $CC, $49, $81, $F3, $87
        .byte $2D, $C7, $58, $85, $35, $CB, $A4, $C4
        .byte $EE, $C6, $3C, $CF, $2F, $C6, $CC, $D3
        .byte $8A, $C6, $2A, $A8, $EF, $C6, $B7, $8F
        .byte $4C, $CF, $97, $C3, $3E, $C6, $44, $C6
        .byte $EE, $C6, $0C, $C7, $FC, $CF, $B1, $81
        .byte $07, $82
; --- Hand asm: $C31E stage dispatch stub + $C33C target.
        jsr $D168
        jsr $D385
        .byte $22, $C7, $42, $D0, $1A, $C7, $EE, $C9
        .byte $1B, $CA, $22, $C7, $4D, $D0, $2D, $C7
        .byte $05, $CF, $85, $CA, $76, $FE, $3C, $C3
; $C33C:
        lda #$05
        jsr $FFCC
        jsr $FFB1
        lda #$80
        sta $0100
        lda #$00
        sta $076C
        rts
; --- Hand asm: $C34F routine + $C364 dispatch stub + tails.
        jsr $FFC5
        jsr $D293
        jsr $AA08
        lda #$03
        sta $0700
        inc $0760
        inc $076C
        rts
; $C364: stage dispatch stub ($D385 by $0736 via $D168).
        jsr $D168
        jsr $D385
        .byte $76, $C3, $CB, $C4, $3C, $CF, $7C, $C3
        .byte $2F, $C6, $82, $C3
; $C378/$C37C/$C382: bank-5 dispatch tails via $C388.
        jsr $C388
        jmp $8B50
        jsr $C388
        jmp $8B69
        jsr $C388
        jmp $8BBF
; $C388:
        lda #$05
        jmp $FFCC
; --- Hand asm: $C38D/$C397 dispatch stubs + $C3A5 body.
        jsr $D168
        jsr $D385
        .byte $19, $CD, $3C, $C3
        jsr $D15C
        jsr $D385
        .byte $A5, $C3, $B5, $C3, $E6, $C3, $ED, $C3
; $C3A5:
        lda #$0C
        sta $0725
        lda #$00
        sta $0760
        inc $0726
        jmp $C3E2
.incbin "build/rom.nes", $1C010 + $3B5, $3BBB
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
