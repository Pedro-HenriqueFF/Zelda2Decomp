; --- Hand asm: bank3 $8000 data + $80EE routines ($8000-$817D).
        .byte $5C, $9B, $48, $9B, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $22, $30
        .byte $12, $16, $22, $30, $29, $0F, $22, $27, $17, $0F, $22, $30, $10, $0F, $22, $30
        .byte $12, $16, $22, $30, $28, $0F, $22, $28, $18, $0F, $22, $30, $26, $0F, $22, $30
        .byte $12, $16, $22, $37, $2A, $0F, $22, $30, $1C, $0F, $22, $30, $1A, $0F, $22, $30
        .byte $12, $16, $22, $30, $30, $30, $22, $30, $27, $0F, $22, $30, $10, $0F, $13, $30
        .byte $12, $16, $13, $30, $27, $0F, $13, $39, $19, $0F, $13, $30, $12, $0F, $02, $30
        .byte $12, $16, $02, $01, $17, $0F, $02, $10, $00, $0F, $02, $30, $10, $0F, $0F, $30
        .byte $12, $16, $0F, $30, $29, $17, $0F, $30, $16, $21, $0F, $26, $16, $0F, $0F, $30
        .byte $12, $16, $0F, $2C, $1C, $0C, $0F, $30, $16, $21, $0F, $26, $16, $07, $0F, $30
        .byte $12, $16, $0F, $30, $29, $17, $0F, $30, $16, $21, $0F, $26, $16, $0F, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $0F, $16, $36, $FF, $0F, $13, $36, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $06, $16, $36, $FF, $03, $10, $36, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $0F, $1C, $2C, $FF, $0F, $15, $25, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $0F, $2A, $30, $FF, $0F, $16, $26, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $11, $21, $30, $FF, $07, $16, $30
; $80EE:
        ldx #$00
        beq g8104
        ldx #$01
        bne g8104
        ldx #$02
        bne g8104
; $80FA table bytes:
        .byte $84, $CF, $57, $55, $85, $D0, $52, $55, $A2, $03
g8104:
        lda $80FA,x
        sta $00
        lda $80FE,x
        sta $01
        lda #$01
        pha
        lda $00
        sta $0112
g8116:
        lda $0731
        and #$0F
        tax
        jsr $C944
g811f:
        lda $0112
        jsr $DEE7
        dex
        bpl g811f
        jsr $DF4C
        pla
        tax
        dex
        bmi g813a
        txa
        pha
        lda $01
        sta $0112
        jmp $8116
g813a:
        rts
; $813B:
        ldx #$00
        beq g8157
        ldx #$01
        bne g8157
        ldx #$02
        bne g8157
        ldx #$03
        bne g8157
; $814B table bytes:
        .byte $80, $CD, $4E, $CB, $82, $81, $CE, $4F, $CB, $83
        ldx #$04
g8157:
        lda $814B,x
        sta $00
        lda $8150,x
        sta $01
g8161:
        lda $0731
        and #$0F
        tax
        jsr $C944
g816a:
        lda $00
        jsr $DEE7
        dex
        bne g816a
        lda $01
        jsr $DF4A
        and #$F0
        cmp #$B0
        bne g8161
        rts
; --- Hand asm: bank3 $817E routines ($817E-$82C0).
; $817E:
        ldx #$00
        beq g818e
        ldx #$01
        bne g818e
; $8186 table-overlap instructions (also read via lda $8186,x / lda $8189,x):
        stx $D1
        .byte $87
        stx $D2
        dey
        ldx #$02
g818e:
        jsr $C944
g8191:
        lda $8186,x
        jsr $DF56
        lda $8189,x
        sta ($0E),y
        tya
        clc
        adc #$20
        tay
        and #$F0
        cmp #$A0
        bcc g8191
        rts
; $81A4:
        lda #$02
        sta $04
        lda $0730
        and #$0F
        ora #$20
        sta $0730
g81b6:
        lda $0731
        and #$0F
        tax
        jsr $C944
g81bf:
        lda #$44
        jsr $DEE7
        dex
        bpl g81bf
        jsr $DF4C
        inc $0730
        dec $04
        bpl g81b6
        rts
; $81CB:
        lda #$02
        sta $04
        lda $0730
        and #$0F
        ora #$20
        sta $0730
g81e0:
        lda $0731
        and #$0F
        tax
        jsr $C944
g81e9:
        lda #$44
        jsr $DEE7
        dex
        bpl g81e9
        jsr $DF4C
        dec $0731
        dec $04
        bpl g81e0
        rts
; $81FC data blob:
        .byte $C1, $C1, $C1, $C1, $C1, $C1, $C0, $44, $44, $D6, $D6, $D6, $C2, $C1, $C1, $C1
        .byte $C0, $44, $D6, $D6, $D6, $C3, $C1, $C1, $C1, $C1, $C0, $D6, $D6, $D6, $CA, $C8
        .byte $C8, $C8, $C8, $C7, $D6, $D6, $D6, $C9, $C8, $C8, $C8, $C7, $44, $C8, $C8, $C8
        .byte $C8, $C8, $C8, $C7, $44, $44, $C1, $C1, $C1, $C1, $C1, $C1, $E7, $44, $44, $C1
        .byte $C1, $C1, $C1, $C1, $C1, $C1, $E7, $44, $E8, $E8, $E8, $E8, $E8, $E8, $E8, $E8
        .byte $E7, $E6, $E6, $E6, $E6, $E6, $E6, $E6, $E6, $E5, $C8, $C8, $C8, $C8, $C8, $C8
        .byte $C8, $E5, $44, $C8, $C8, $C8, $C8, $C8, $C8, $E5
        .byte $44, $44, $1A, $35, $50, $6B
; $826C:
        ldy #$00
        beq g827a
        ldy #$01
        bne g827a
        ldy #$02
        bne g827a
        ldy #$03
g827a:
        ldx $8268,y
        lda #$1A
        sta $00
        lda $0730
        and #$0F
        ora #$20
        sta $0730
        jsr $C944
g828c:
        lda $81FC,x
        cmp #$44
        beq g82dc
        sta ($0E),y
g82dc:
        dec $00
        dex
        jsr $DF58
        cmp #$B0
        bcc g828c
        inc $0730
        ldy $0730
        lda $00
        cmp #$FF
        bne g828c
        rts
; $82AC table bytes:
        .byte $4D, $4C, $4B, $4B
; $82B0:
        ldx #$03
        jsr $C944
g82b6:
        lda $82AE,x
        sta ($0E),y
        iny
        dex
        lda $82AE,x
        jsr $DF4A
        tay
        dex
        bpl g82b6
        rts
.incbin "build/rom.nes", $C2D9, $3D37

