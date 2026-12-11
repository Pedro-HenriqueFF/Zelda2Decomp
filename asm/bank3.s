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
; --- Hand asm: bank3 $82C9 routines ($82C9-$83C9).
; $82C9 overlap/head bytes (lda $82C9,x table):
        .byte $EA, $90, $8F, $EA, $8E, $8D
; $82CF:
        ldx #$05
        lda $0730
        and #$0F
        ora #$90
        sta $0730
g82db:
        jsr $C944
g82de:
        lda $82C9,x
        sta ($0E),y
        dex
        jsr $DF58
        and #$F0
        cmp #$C0
        bcc g82de
        inc $0730
        cpx #$FF
        bne g82db
        rts
; $82F5:
        jsr $C944
g82f8:
        lda #$49
        sta ($0E),y
        iny
        lda #$49
        jsr $DF4A
        tay
        and #$F0
        cmp #$B0
        bcc g82f8
        rts
; $830A:
        lda $0730
        and #$0F
        ora #$B0
        sta $0730
        lda #$40
        sta $00
g8318:
        lda $0731
        and #$0F
        tax
        jsr $C944
g8321:
        lda $00
        jsr $DEE7
        dex
        bpl g8321
        lda #$92
        sta $00
        jsr $DF4C
        and #$F0
        cmp #$D0
        bcc g8318
        rts
; $8337 table bytes:
        .byte $D3, $CC, $CC
; $833A:
        lda $0731
        and #$0F
        sta $0731
        lda $0730
        and #$0F
        ora #$40
        sta $0730
g834c:
        ldx #$02
        jsr $C944
g8351:
        lda $8337,x
        sta ($0E),y
        iny
        dex
        bpl g8351
        jsr $DF4C
        dec $0731
        bpl g834c
        rts
; $8363 table bytes:
        .byte $92, $56, $51
; $8366:
        lda #$02
        sta $00
        lda $0730
        and #$0F
        ora #$A0
        sta $0730
g8374:
        ldx $00
        lda $8363,x
        sta $01
        lda $0731
        and #$0F
        tax
        jsr $C944
g8384:
        lda $01
        jsr $DEE7
        dex
        bpl g8384
        jsr $DF4C
        dec $00
        bpl g8374
        rts
; $8393 table bytes (lda $8394,x):
        .byte $53, $8B, $8A, $89, $54, $91, $91, $8C, $EA, $91, $91, $8C, $58, $91, $91, $8C
; $83A3:
        lda #$00
        beq g83b3
        lda #$01
        bne g83b3
        lda #$02
        bne g83b3
        lda #$03
g83b3:
        asl a
        asl a
        ora #$03
        tax
        lda #$03
        sta $00
        jsr $C944
g83bd:
        lda $8394,x
        jsr $DF56
        dex
        dec $00
        bpl g83bd
        rts
; --- Hand asm: bank3 $83CA pattern blob + $850C routine ($83CA-$8519).
        .byte $42, $42, $42, $42, $42, $42, $FF, $FF, $37, $37, $37, $37, $37, $37, $FF, $FF
        .byte $45, $45, $45, $45, $45, $FF, $45, $FF, $5F, $5F, $5F, $5F, $3C, $3D, $3E, $3F
        .byte $3D, $3D, $3F, $3F, $49, $40, $4A, $40, $40, $41, $40, $40, $40, $47, $40, $48
        .byte $49, $FF, $4A, $FF, $55, $55, $55, $F4, $55, $55, $F4, $F4, $55, $F4, $55, $55
        .byte $F4, $F4, $55, $55, $FF, $FF, $FF, $FF, $98, $99, $98, $99, $A5, $A5, $A6, $A6
        .byte $8E, $8F, $90, $91, $AF, $B0, $B1, $B2, $2C, $2D, $F5, $F5, $F5, $F5, $2E, $2F
        .byte $9A, $9B, $9A, $9B, $57, $56, $F4, $57, $56, $56, $56, $56, $56, $58, $56, $59
        .byte $58, $FF, $59, $FF, $B3, $B4, $B5, $B6, $B5, $B6, $B7, $B8, $B7, $B8, $F4, $F4
        .byte $F4, $5B, $5B, $5A, $5A, $5A, $5A, $5A, $5A, $5C, $5A, $5D, $5C, $FF, $5D, $FF
        .byte $54, $54, $54, $54, $55, $55, $55, $55, $43, $43, $43, $43, $43, $43, $FF, $FF
        .byte $46, $46, $46, $46, $46, $FF, $46, $FF, $38, $39, $3A, $3B, $39, $39, $3B, $3B
        .byte $F4, $F4, $F4, $F4, $FD, $FD, $FD, $FD, $FE, $FE, $FE, $FE, $FF, $FF, $FF, $FF
        .byte $F4, $74, $F4, $75, $F4, $75, $F4, $75, $F4, $7A, $77, $78, $7B, $75, $79, $75
        .byte $F4, $75, $F4, $76, $AD, $AE, $F4, $F4, $28, $29, $2A, $2B, $F4, $F4, $F4, $30
        .byte $30, $31, $31, $30, $30, $49, $31, $4A, $F4, $31, $F4, $F4, $30, $30, $31, $31
        .byte $F4, $50, $F4, $51, $60, $60, $61, $61, $F4, $5B, $5B, $5A, $5A, $5A, $5A, $5A
        .byte $57, $56, $F4, $57, $56, $56, $56, $56, $5E, $5E, $5E, $5E, $5E, $5E, $5E, $5E
        .res $26, $FF
        .byte $A2, $86, $A2, $86, $CA, $83, $2E, $84, $FF, $FF, $FF, $FF
; $850C:
        pha
        and #$C0
        clc
        rol a
        rol a
        rol a
        tay
        dey
        pla
        cmp $870E,y
        rts
; --- Hand asm: bank3 $851A data + $8647 routines ($851A-$86A1).
        .byte $54, $EA, $58, $59, $00, $00, $92, $00, $00, $C0, $89, $C0, $89, $F6, $89, $28
        .byte $8A, $28, $8A, $48, $8A, $76, $8A, $90, $8A, $C4, $8A, $E8, $8A, $10, $8B, $48
        .byte $8B, $00, $A0, $2C, $A0, $5A, $A0, $8C, $A0, $C4, $A0, $00, $A1, $44, $A1, $80
        .byte $A1, $BC, $A1, $C6, $A1, $EA, $A1, $14, $A2, $82, $8B, $C2, $9C, $F0, $90, $F0
        .byte $90, $C2, $9C, $C2, $9C, $C2, $9C, $C2, $9C, $C2, $9C, $C2, $9C, $C2, $9C, $C2
        .byte $9C, $48, $9B, $48, $9B, $48, $9B, $48, $9B, $48, $9B, $48, $9B, $48, $9B, $48
        .byte $9B, $48, $9B, $48, $9B, $74, $9B, $7D, $9B, $F0, $90, $F0, $90, $F0, $90, $F0
        .byte $90, $F0, $90, $F0, $90, $F0, $90, $F0, $90, $F0, $90, $F0, $90, $F0, $90, $F0
        .byte $90, $66, $8A, $C2, $9C, $C2, $9C, $00, $70, $00, $70, $0D, $70, $18, $70, $18
        .byte $70, $25, $70, $33, $70, $36, $70, $41, $70, $4C, $70, $57, $70, $62, $70, $91
        .byte $70, $9C, $70, $A9, $70, $B2, $70, $BF, $70, $C8, $70, $D5, $70, $E4, $70, $EF
        .byte $70, $F0, $70, $F0, $70, $0F, $71, $32, $70, $32, $70, $0C, $71, $EF, $70, $7B
        .byte $70, $80, $70, $85, $70, $70, $70, $01, $71, $06, $71, $09, $71, $1D, $71, $75
        .byte $70, $75, $70, $75, $70, $75, $70, $75, $70, $75, $70, $75, $70, $75, $70, $78
        .byte $70, $78, $70, $EF, $70, $EF, $70, $6D, $70, $32, $70, $32, $70, $32, $70, $EF
        .byte $70, $EF, $70, $EF, $70, $EF, $70, $32, $70, $EF, $70, $1A, $71, $EF, $70, $8E
        .byte $70, $00, $70, $00, $70, $42, $42, $42, $55, $42, $42, $55, $55, $55, $40, $40
        .byte $40, $E9, $40, $40, $CB, $CB, $E9, $40, $40, $40, $53, $40, $40, $53, $53, $53
        .byte $40, $40, $40, $53, $40, $40, $53, $53, $53, $1F, $28, $31, $3A
; $8647:
        ldx $010C
        lda $8643,x
        sta $0C
        lda #$86
        sta $0D
        ldy #$08
        lda ($0C),y
        sta $010D
        rts
; $865B:
        lda $010A
        sta $0757
        rts
; $8663:
        ldx #$00
        beq g866a
        cmp $C6
        ldx #$01
g866a:
        jsr $C944
        lda #$C4
        sta ($0E),y
        iny
        lda $8666,x
        sta ($0E),y
        rts
; $867A:
        ldx #$02
        bne g8687
        ldx #$00
        beq g8687
        .byte $DC, $4A, $DD
        ldx #$01
g8687:
        jsr $C944
        lda $8680,x
        sta ($0E),y
        rts
; $8690:
        pha
        pha
        .byte $47
        lsr $46
        ldx #$04
        jsr $C944
g8698:
        lda $868E,x
        sta ($0E),y
        iny
        dex
        bpl g8698
        rts
; --- Hand asm: bank3 $86A2 pattern blob end ($86A2-$889F).
        .byte $F4, $F4, $F4, $F4, $F0, $F0, $F1, $F1, $52, $53, $53, $52, $53, $53, $54, $54
        .byte $F4, $F4, $F4, $F4, $4C, $4D, $4E, $4F, $62, $63, $62, $F4, $62, $F4, $62, $F4
        .byte $62, $F4, $62, $63, $60, $61, $60, $61, $6C, $6D, $6E, $6F, $69, $68, $69, $68
        .byte $6A, $6B, $6A, $F4, $6A, $F4, $6A, $6B, $44, $44, $44, $44, $44, $44, $FF, $FF
        .byte $C3, $C3, $C4, $C4, $F4, $7C, $F4, $7C, $46, $FF, $46, $FF, $4B, $4B, $4B, $4B
        .byte $4B, $4B, $4B, $4B, $70, $71, $72, $73, $7D, $F4, $7D, $F4, $46, $46, $46, $46
        .byte $46, $46, $46, $46, $42, $42, $42, $42, $42, $42, $42, $42, $53, $FF, $E5, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FD, $FC, $FC, $FC, $FD, $00, $00
        .byte $08, $07, $00, $00, $FD, $FD, $FC, $FC, $FC, $FD, $00, $00, $14, $13, $00, $00
        .byte $FD, $FC, $00, $00, $1C, $1B, $00, $00, $20, $1F, $00, $00, $FD, $FD, $00, $00
        .byte $28, $27, $00, $00, $2C, $2B, $00, $00, $FD, $FD, $00, $00, $34, $33, $00, $00
        .byte $38, $37, $00, $00, $FD, $FD, $00, $00, $40, $3F, $00, $00, $44, $43, $00, $00
        .byte $FD, $FC, $00, $00, $4C, $4B, $00, $00, $50, $4F, $00, $00, $FD, $FD, $00, $00
        .byte $58, $57, $00, $00, $5C, $5B, $00, $00, $FD, $FC, $00, $00, $FC, $00, $00, $00
        .byte $00, $00, $00, $4D, $4D, $00, $00, $00, $00, $00, $05, $00, $09, $00, $12, $14
        .byte $00, $1F, $1B, $1D, $1A, $00, $60, $2C, $00, $00, $39, $32, $00, $00, $56, $46
        .byte $00, $57, $58, $50, $4A, $5D, $5A, $59, $58, $C1, $00, $00, $00, $C5, $00, $00
        .byte $00, $C9, $00, $00, $00, $CD, $00, $00, $00, $D1, $00, $00, $00, $D5, $00, $00
        .byte $00, $6A, $00, $00, $00, $DD, $00, $00, $00, $E1, $00, $00, $00, $E5, $00, $00
        .byte $00, $E9, $00, $00, $00, $50, $00, $00, $00, $07, $90, $00, $00, $13, $94, $00
        .byte $00, $21, $98, $00, $00, $27, $9C, $00, $00, $37, $A0, $00, $00, $3F, $A4, $00
        .byte $00, $00, $00, $00, $00, $5E, $AC, $00, $00, $29, $B0, $00, $00, $43, $B4, $00
        .byte $00, $49, $B8, $00, $00, $00, $00, $00, $00, $FC, $FC, $FC, $FC, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $71, $C0, $00, $00, $73, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $75, $C4, $76, $00, $00, $00, $00, $00, $7B
        .byte $79, $00, $7A, $00, $78, $00, $C8, $00, $00, $00, $00, $00, $CC, $00, $E0, $00
        .byte $00, $7E, $00, $00, $00, $00, $00, $82, $00, $00, $00, $00, $D0, $00, $81, $00
        .byte $00, $00, $00, $00, $D4, $00, $00, $00, $E4, $00, $00, $86, $00, $00, $E8, $8B
        .byte $00, $00, $6A, $00, $00, $BC, $00, $00, $00, $00, $00, $85, $88, $8F, $8E, $00
        .byte $8D, $00, $8C, $DC, $00, $7D, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        .byte $A8, $00, $00, $00, $00
        .res $19, $FF
; --- Hand asm: bank3 $88A0 enemy table ($88A0-$8BB0).
; Bank3 boot-copy table (1,021/1,024 bytes differ from bank1 twin by ROM scan).
        .byte $0D, $7A, $22, $7F, $23, $79, $60, $72, $94, $70, $E3, $7A, $DF, $0B, $7D, $17
        .byte $7F, $23, $72, $92, $70, $E3, $75, $E2, $0D, $78, $22, $7F, $23, $7D, $51, $70
        .byte $E3, $73, $D6, $7A, $DD, $0D, $7F, $23, $79, $58, $7E, $5F, $75, $97, $70, $E3
        .byte $76, $E2, $01, $03, $7C, $22, $0B, $79, $17, $7F, $23, $7B, $58, $74, $A0, $70
        .byte $E3, $0B, $7F, $23, $75, $54, $71, $D0, $70, $E3, $7A, $E2, $0B, $78, $21, $7F
        .byte $23, $70, $5F, $70, $E3, $71, $D5, $0B, $78, $18, $7F, $23, $7E, $62, $79, $9D
        .byte $70, $E3, $0B, $7F, $23, $73, $60, $73, $97, $70, $E3, $79, $E1, $03, $74, $51
        .byte $05, $73, $50, $7C, $8E, $03, $7C, $4F, $03, $7C, $4D, $05, $75, $50, $75, $CE
        .byte $05, $75, $52, $7A, $8E, $09, $7A, $21, $75, $4D, $7A, $8B, $75, $CD, $03, $7C
        .byte $0D, $0B, $7F, $23, $70, $62, $75, $9F, $70, $E3, $76, $D1, $0D, $7B, $17, $7F
        .byte $23, $79, $5D, $72, $A1, $70, $E3, $72, $D6, $09, $7D, $18, $7F, $23, $70, $E3
        .byte $76, $E2, $0D, $74, $21, $7F, $23, $74, $60, $76, $90, $70, $E3, $73, $D5, $09
        .byte $7F, $23, $77, $9D, $70, $E3, $78, $CC, $0D, $79, $18, $7F, $23, $79, $57, $7C
        .byte $A0, $70, $E3, $78, $E1, $0F, $74, $22, $7F, $23, $75, $55, $71, $51, $7C, $9E
        .byte $70, $E3, $75, $D8, $0B, $79, $17, $7F, $23, $77, $5F, $76, $DD, $70, $E3, $01
        .byte $11, $78, $06, $5A, $06, $68, $46, $5A, $46, $68, $86, $5A, $86, $68, $C6, $78
        .byte $C6, $05, $75, $4E, $38, $8A, $03, $6D, $A2, $03, $79, $CC, $03, $76, $E1, $0B
        .byte $78, $06, $5A, $46, $68, $86, $76, $C6, $77, $E1, $03, $79, $52, $03, $79, $E2
        .byte $36, $60, $A0, $01, $F7, $10, $F2, $10, $F1, $06, $F2, $11, $24, $26, $40, $56
        .byte $51, $C1, $52, $C0, $80, $01, $52, $C1, $F3, $11, $62, $3C, $80, $6C, $81, $B0
        .byte $82, $B0, $85, $00, $F6, $13, $34, $2C, $50, $5C, $51, $C1, $52, $C1, $52, $C1
        .byte $52, $C1, $83, $00, $F7, $01, $32, $60, $A0, $01, $F0, $00, $F4, $13, $66, $36
        .byte $80, $66, $81, $B0, $82, $00, $82, $B0, $F3, $11, $64, $28, $80, $58, $81, $C0
        .byte $82, $C0, $83, $01, $F4, $11, $68, $28, $80, $58, $81, $C0, $83, $00, $83, $C0
        .byte $F3, $11, $F3, $06, $F3, $11, $F3, $10, $20, $60, $A0, $09, $F8, $06, $5A, $29
        .byte $60, $29, $81, $97, $84, $00, $5B, $27, $60, $27, $81, $95, $83, $01, $58, $29
        .byte $60, $29, $81, $97, $84, $00, $FA, $01, $1E, $60, $A0, $09, $F0, $00, $78, $73
        .byte $82, $01, $5C, $27, $60, $27, $81, $95, $82, $00, $57, $29, $60, $29, $81, $97
        .byte $84, $00, $E3, $00, $F6, $06, $10, $00, $A0, $11, $82, $E2, $A3, $F6, $F2, $08
        .byte $F1, $07, $F1, $09, $85, $E2, $1A, $60, $A0, $11, $FC, $06, $F8, $15, $E2, $00
        .byte $6C, $22, $80, $72, $81, $01, $F3, $77, $69, $22, $80, $72, $81, $01, $F3, $01
        .byte $34, $60, $A0, $11, $F0, $00, $36, $24, $50, $54, $51, $C1, $82, $00, $F3, $63
        .byte $36, $24, $50, $54, $51, $C1, $82, $01, $63, $24, $80, $74, $83, $00, $F3, $67
        .byte $A9, $0A, $A1, $0A, $A2, $0A, $A1, $0A, $A1, $0A, $A2, $0A, $F2, $63, $66, $74
        .byte $83, $01, $F4, $01, $24, $60, $A0, $11, $F0, $00, $F6, $69, $3C, $2A, $50, $5A
        .byte $51, $C1, $52, $C0, $80, $00, $52, $C1, $52, $C1, $52, $C1, $F4, $67, $6A, $26
        .byte $80, $76, $83, $00, $F5, $67, $F9, $06, $28, $60, $A0, $19, $F8, $06, $6A, $78
        .byte $81, $A0, $83, $00, $83, $A0, $37, $2C, $50, $7C, $51, $C1, $52, $C1, $82, $00
        .byte $52, $C1, $52, $C1, $52, $C1, $65, $7A, $81, $00, $84, $A0, $82, $A0, $F6, $01
        .byte $38, $60, $A0, $19, $F0, $00, $34, $28, $50, $78, $51, $C1, $53, $C0, $80, $00
        .byte $53, $C1, $63, $28, $80, $68, $81, $C0, $82, $C0, $82, $C0, $82, $C0, $18, $72
        .byte $01, $0D, $E1, $00, $6B, $46, $80, $76, $81, $C0, $82, $00, $30, $03, $82, $C0
        .byte $6A, $28, $80, $78, $87, $00, $FC, $01, $3A, $60, $A0, $19, $F0, $00, $66, $7C
        .byte $81, $A0, $82, $A0, $82, $01, $84, $A0, $82, $A0, $35, $36, $50, $66, $51, $A1
        .byte $52, $A0, $80, $00, $52, $A1, $62, $32, $80, $62, $81, $00, $32, $36, $50, $66
        .byte $51, $A1, $52, $A0, $80, $00, $52, $A1, $67, $76, $81, $A0, $82, $A0, $82, $00
        .byte $F8, $06, $0C, $00, $A0, $09, $F0, $1F, $64, $27, $80, $97, $83, $01, $AD, $0A
        .byte $01, $8D, $58, $07, $60, $AD, $31, $07, $29, $0F, $AA, $AD, $30, $07, $29, $0F
        .byte $09, $A0, $8D, $30, $07, $20, $44, $C9, $A9, $45, $20, $E7, $DE, $CA, $10, $F8
        .byte $60
; --- Hand asm: bank3 $8BB1 FF padding ($8BB1-$90EF).
        .res $53F, $FF
; --- Hand asm: bank3 $90F0 idx0 records ($90F0-$9133).
; Records $90F0; next $9134.
        .byte $44, $20, $18, $30, $F0, $00, $F1, $3F, $52, $8F, $71, $A0, $72, $A0, $F4, $26
        .byte $74, $A0, $A1, $05, $F1, $4E, $70, $A0, $90, $08, $A2, $05, $51, $89, $F1, $26
        .byte $F9, $01, $F3, $00, $F1, $3F, $52, $8C, $A1, $09, $72, $A0, $74, $A0, $74, $A0
        .byte $A1, $05, $F1, $4E, $50, $8C, $90, $08, $72, $A0, $A0, $05, $F4, $26, $F0, $04
        .byte $A3, $09, $F4, $03
; --- Hand asm: bank3 $9134 FF padding ($9134-$93FF).
        .res $2CC, $FF
; --- Hand asm: bank3 $9400 dispatch/data tables + $95AD rts ($9400-$95AD).
; $9400 word runs ($95AD shared-rts x11 head, $976B/$9756/$9743 runs, $9878/$9ABD
; update words), $70xx/$03xx-style byte tables; $95AD is the shared init rts.
        .byte $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95
        .byte $AD, $95, $AD, $95, $AD, $95, $AD, $95, $00, $00, $00, $00, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $30, $00, $00, $00, $08, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD
        .byte $95, $AD, $95, $AD, $95, $6B, $97, $6B, $97, $6B, $97, $6B, $97, $6B, $97, $6B
        .byte $97, $6B, $97, $6B, $97, $6B, $97, $6B, $97, $6B, $97, $56, $97, $56, $97, $56
        .byte $97, $56, $97, $6B, $97, $6B, $97, $6B, $97, $6B, $97, $6B, $97, $6B, $97, $43
        .byte $97, $43, $97, $43, $97, $43, $97, $6B, $97, $6B, $97, $B2, $96, $1E, $D9, $59
        .byte $D9, $91, $D9, $A8, $96, $0C, $DA, $2B, $DA, $CF, $DA, $53, $DB, $78, $98, $78
        .byte $98, $93, $97, $83, $97, $BD, $9A, $93, $97, $93, $97, $A9, $97, $93, $97, $93
        .byte $97, $93, $97, $D4, $97, $D4, $97, $D4, $97, $D4, $97, $D4, $97, $D4, $97, $78
        .byte $98, $78, $98, $78, $98, $78, $98, $78, $98, $78, $98, $78, $98, $78, $98, $BD
        .byte $9A, $BD, $9A, $E0, $96, $40, $40, $40, $C2, $C0, $80, $C6, $C3, $00, $00, $80
        .byte $C0, $00, $18, $10, $20, $34, $08, $18, $10, $08, $18, $00, $00, $18, $10, $08
        .byte $18, $00, $10, $2C, $2C, $00, $00, $00, $00, $00, $00, $00, $02, $00, $00, $03
        .byte $00, $01, $02, $00, $00, $00, $83, $83, $01, $82, $83, $82, $02, $03, $03, $02
        .byte $02, $01, $03, $02, $02, $03, $03, $02, $02, $03, $00, $00, $00, $01, $01, $04
        .byte $00, $01, $01, $01, $01, $0C, $0C, $0C, $0C, $00, $0C, $0C, $0C, $0C, $0C, $0C
        .byte $0C, $0C, $0C, $0C, $0C, $0C, $0C, $0C, $0C, $0C, $0C, $0C, $0C, $0C, $00, $00
        .byte $00, $86, $86, $86, $06, $06, $06, $06, $00, $80, $80, $80, $80, $80, $80, $80
        .byte $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
        .byte $80, $80, $80, $80, $80, $DD, $F0, $12, $F1, $3A, $F1, $7E, $F1, $91, $EF, $91
        .byte $EF, $F2, $EF, $7E, $F1, $E8, $9A, $E8, $9A, $7E, $F1, $91, $EF, $AD, $95, $E8
        .byte $9A, $E8, $9A, $C8, $9A, $E8, $9A, $E8, $9A, $E8, $9A, $E8, $9A, $E8, $9A, $E8
        .byte $9A, $E8, $9A, $E8, $9A, $E8, $9A, $E8, $9A, $E8, $9A, $E8, $9A, $E8, $9A, $E8
        .byte $9A, $E8, $9A, $E8, $9A, $E8, $9A, $AD, $95, $AD, $95, $AD, $95
; $95AD:
        rts
; --- Hand asm: bank3 $95AE data ($95AE-$96A7).
; $95AE 18B zero run, $95C0 word runs ($95AD x10, $DAD8/$E2E0 ptr pairs, $9630-$9694
; init-body words), odd/byte tables; code resumes $96A8.
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        .byte $00, $00, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95
        .byte $AD, $95, $AD, $95, $AD, $95, $D8, $DA, $E0, $E2, $D8, $DA, $E4, $E6, $DC, $DE
        .byte $E0, $E2, $DC, $DE, $E4, $E6, $E8, $EA, $F0, $F2, $E8, $EA, $EC, $EE, $F4, $F6
        .byte $F8, $FA, $F4, $F6, $FC, $FE, $D0, $D2, $D4, $D6, $74, $76, $D4, $D6, $65, $67
        .byte $F0, $F2, $C0, $C2, $C4, $C6, $C0, $C2, $C8, $CA, $F5, $F5, $B0, $BA, $F5, $F5
        .byte $BC, $BE, $11, $13, $15, $17, $19, $1B, $1D, $1F, $01, $03, $05, $07, $09, $0B
        .byte $0D, $0F, $62, $64, $CC, $CE, $30, $96, $44, $96, $58, $96, $6C, $96, $80, $96
        .byte $94, $96, $28, $10, $20, $10, $08, $3C, $10, $08, $18, $00, $00, $18, $10, $08
        .byte $18, $00, $2C, $08, $18, $00, $44, $10, $20, $2C, $2C, $2C, $2C, $08, $2C, $2C
        .byte $00, $18, $10, $08, $18, $00, $2C, $2C, $18, $3C, $44, $2C, $20, $10, $3C, $3C
        .byte $3C, $3C, $18, $3C, $00, $18, $10, $08, $18, $00, $34, $08, $18, $00, $28, $2C
        .byte $20, $10, $08, $18, $10, $08, $18, $00, $00, $18, $10, $08, $18, $00, $34, $08
        .byte $3C, $00, $48, $34, $20, $34, $34, $34, $34, $34, $18, $34, $00, $18, $10, $08
        .byte $18, $00, $10, $08, $18, $3C, $28, $10, $20, $10, $08, $18, $10, $08, $18, $00
        .byte $00, $18, $10, $08, $18, $00, $10, $3C, $18, $00
; --- Hand asm: bank3 $96A8 routines ($96A8-$9780).
; $96A8 ($C9 gate -> jmp $DD3D/$DB53), $96B2 dedup scan ($B6,y/$A1,y vs $A1,x ->
; $96C8 jsr $DD3D), $96D0-$96E3 overlap table bytes (read via $96D0/$96D3/$96DC/$96DE,y),
; $96E4 free-slot scan, $96F0 spawn-init ($051B,x&3 -> $A1,x via $96D0,y; $072C/$072A +
; $96DC/$96DE,y -> $4E,x/$3C,x; $60,x=y+1; $96D3,y -> $71,x; jsr $976B), $9740 shared
; rts, $9741 table bytes, $9743 facing routine (jsr $DC91, $969A,y -> $71,x, jmp $976B),
; $9757 ($2A,x-8, $AF,x=$80, $4E,x+$9740,y), $976B init tail to rts $9780.
        lda $C9
        beq h96af
        jmp $DD3D
h96af:  jmp $DB53
        ldy #$05
h96b4:  cpy $10
        beq h96c4
        lda $B6,y
        beq h96c4
        lda $A1,y
        cmp $A1,x
        beq h96c8
h96c4:  dey
        bpl h96b4
        rts
h96c8:  tya
        tax
        jsr $DD3D
        ldx $10
        rts
; $96D0-$96E3 overlap table bytes:
        .byte $19, $1A, $1B, $1C, $10, $F0, $0C, $F4, $08, $F8, $0C, $F4, $E0, $08, $FF, $01, $F6, $AF, $D0, $0B
        ldx #$05
h96e6:  lda $B6,x
        beq h96f0
        dex
        bpl h96e6
        ldx $10
        rts
h96f0:  lda $051B,x
        sta $02
        and #$03
        tay
        asl a
        sta $00
        lda $96D0,y
        sta $A1,x
        lda #$01
        sta $B6,x
        lda #$FF
        sta $BC,x
        lda #$01
        sta $1A,x
        lsr a
        sta $AF,x
        lda #$B0
        sta $2A,x
        lda $F7
        and #$03
        bne h971b
        lda $02
h971b:  and #$01
        tay
        lda $072C
        clc
        adc $96DC,y
        sta $4E,x
        lda $072A
        adc $96DE,y
        sta $3C,x
        iny
        sty $60,x
        tya
        adc $00
        tay
        lda $96D3,y
        sta $71,x
        jsr $976B
        ldx $10
        rts
; $9741 table bytes (adc $9740,y at y=1/2):
        .byte $F2, $0E
h9743:  jsr $DC91
        sty $00
        lda $A1,x
        asl a
        adc $00
        tay
        lda $969A,y
        sta $71,x
        jmp $976B
h9757:  lda $2A,x
        sec
        sbc #$08
        sta $2A,x
        lda #$80
        sta $AF,x
        ldy $60,x
        lda $4E,x
        clc
        adc $9740,y
        sta $4E,x
h976b:  lda #$00
        sta $05A5,x
        sta $05B7,x
        sta $05AB,x
        lda #$10
        sta $05B1,x
        lda #$90
        sta $05BD,x
        rts
; --- Hand asm: bank3 $9781 routines ($9781-$9877).
; $9781 bpl-overlap entry -> $9783 ($12&$80/$18 -> $81,x, $AF,x=0, jsr $9A9B/$9A8D,
; $12&$3F gate -> jsr $DC91, jmp $99B9), $97A9 variant (jsr $9A9B/$9A8D, $C9/$05A5/$0F+$20
; cmp #$40/$0479 gates -> stx $048B, jmp $9A33), $97CF inc $05C3,x entry + shared rts $97D3,
; $97D4 main update (jsr $9A9B, $AF,x bands: =0 -> $983F $2A,x+$04 approach, >0 -> jmp $9878,
; =$80 jsr $9A90 + $CC-$CD+$60 cmp #$C0 gate -> jsr $EA32/$989F, $4E,x-$9740,y -> jmp $9946;
; inc path cmp #$90/#$A0/#$B0 -> jmp $994A/$9946/$994E), $983F $05BD,x bands (jsr $E8EB ->
; $05BD,x=$E0; $71,x=0 jsr $9870 variant), $9870 tail (bne $983C / jmp $99B0).
h9781:  bpl h9783
h9783:  lda $12
        and #$80
        bne h9791
        lda $12
        and #$18
        sta $81,x
        lda #$00
h9791:  sta $AF,x
        jsr $9A9B
        jsr $9A8D
        lda $12
        and #$3F
        bne h97a2
        jsr $DC91
h97a2:  lda #$00
        sta $AF,x
        jmp $99B9
        jsr $9A9B
        jsr $9A8D
        lda $C9
        bne h97d3
        jsr $DC91
        lda $05A5,x
        bne h97d3
        lda $0F
        adc #$20
        cmp #$40
        bcs h97d3
        lda $A7
        lda $0479
        bne h97d3
        stx $048B
        jmp $9A33
h97cf:  inc $05C3,x
h97d3:  rts
        jsr $9A9B
        lda $AF,x
        beq h983f
        bpl h983c
        cmp #$80
        bne h9808
        jsr $9A90
        lda $C9
        ora $05BD,x
        bne h983b
        lda $CC
        sbc $CD
        adc #$60
        cmp #$C0
        bcs h983b
        jsr $EA32
        jsr $989F
        ldy $60,x
        lda $4E,x
        sec
        sbc $9740,y
        sta $4E,x
        jmp $9946
h9808:  inc $AF,x
        cmp #$90
        bcc h981b
        lda $AF,x
        pha
        lda #$01
        sta $AF,x
        jsr $9A8A
        pla
        sta $AF,x
h981b:  lda $AF,x
        cmp #$90
        bne h9824
        jmp $994A
h9824:  cmp #$A0
        bne h982b
        jmp $9946
h982b:  cmp #$B0
        bne h983b
        lda #$00
        sta $AF,x
        lda #$90
        sta $05BD,x
        jmp $994E
h983b:  rts
h983c:  jmp $9878
h983f:  lda $2A,x
        cmp #$B0
        bcs h9851
        lda $12
        and #$0F
        bne h9851
        lda $2A,x
        adc #$04
        sta $2A,x
h9851:  lda $05BD,x
        beq h9868
        cmp #$40
        bcs h9870
        lda $71,x
        pha
        lda #$00
        sta $71,x
        jsr $9870
        pla
        sta $71,x
        rts
h9868:  jsr $E8EB
        lda #$E0
        sta $05BD,x
h9870:  lda $05B7,x
        bne h983c
        jmp $99B0
; --- Hand asm: bank3 $9878 routines + $9922 death-stream data ($9878-$9945).
; $9878 update (jsr $9A9B/$99B9/$9A8A, $AF,x!=0 -> $98BC bands; $A1,x cmp #$0A/#$19/#$21
; gates -> jsr $EA32, $D9 cmp #$8B -> $989F $DC/$DD -> $058D/$0593,x, $4E,x+$9780,y ->
; $0599,x), rts $98BB; $98BC inc-band dispatch (cmp #$10/#$20 -> jmp $9946/$994A,
; #$40 -> jsr $98F9 + ($00),y #$54, #$70 -> jmp $9946, #$7E -> jsr $994E/$975D +
; $05BD,x=$FF fallthrough -> jsr $DD3D), $98F9 ptr-write helper ($058D/$0593,x -> ($00),y
; #$53 at $B0), $990A ($AF,x in $20-$3F & $0F==7 -> $2A,x-4, jmp $9A68), rts $9921;
; $9922-$9945 death-stream data (read via $9922,x/$9934,x by $9950 loop).
        jsr $9A9B
        jsr $99B9
        jsr $9A8A
        lda $AF,x
        bne h98bc
        jsr $9A68
        lda $A1,x
        cmp #$0A
        bcc h98bb
        cmp #$19
        bcc h9896
        cmp #$21
        bcc h98bb
h9896:  jsr $EA32
        lda $D9
        cmp #$8B
        bne h98bb
h989f:  inc $AF,x
        lda $DC
        sta $058D,x
        lda $DD
        sta $0593,x
        ldy $60,x
        lda $4E,x
        clc
        adc $9780,y
        sta $0599,x
        lda $3C,x
        sta $059F,x
h98bb:  rts
h98bc:  inc $AF,x
        cmp #$10
        bne h98c5
        jmp $9946
h98c5:  cmp #$20
        bne h98cc
        jmp $994A
h98cc:  cmp #$40
        bne h98d8
        jsr $98F9
        lda #$54
        sta ($00),y
        rts
h98d8:  cmp #$70
        bne h98df
        jmp $9946
h98df:  cmp #$7E
        bne h990a
        jsr $994E
        lda $A1,x
        cmp #$17
        bcc h98f6
        jsr $975D
        lda #$FF
        sta $05BD,x
        bne h98f9
h98f6:  jsr $DD3D
h98f9:  lda $058D,x
        sta $00
        lda $0593,x
        sta $01
        ldy #$B0
        lda #$53
        sta ($00),y
        rts
h990a:  cmp #$20
        bcc h9921
        cmp #$40
        bcs h9921
        and #$0F
        cmp #$07
        bne h991e
        lda $2A,x
        sbc #$04
        sta $2A,x
h991e:  jmp $9A68
h9921:  rts
; $9922-$9945 death-stream data:
        .byte $49, $FF, $FF, $FF, $FF, $47, $49, $FF, $FF, $FF, $FF, $47, $49, $40, $40, $41
        .byte $40, $47, $4A, $40, $40, $41, $40, $48, $4A, $FF, $FF, $FF, $FF, $48, $4A, $40
        .byte $40, $40, $40, $48
; --- Hand asm: bank3 $9946 death-stream writer ($9946-$99AF).
; Entry $9946 (ldx #$00)/ $994A (ldx #$06)/ $994E (ldx #$0C) select $9922/$9934 stream
; offset; $C9&$0C==$0C forces $0C. $995A loop x6 copies $9922,x/$9934,x -> $0305/$030E,y
; (y=$0301), then $0599,x>>3<<1+$80 -> $0303/$030C,y (+1), $059F,x&1<<2|$22 -> $0302/$030B,y,
; $86 -> $0304/$030D,y, $FF -> $0314,y, $0301 += $12+y. Ends rts $99AF.
        ldx #$00
        beq h9950
        ldx #$06
        bne h9950
        ldx #$0C
h9950:  lda $C9
        and #$0C
        cmp #$0C
        bne h995a
        ldx #$0C
h995a:  lda #$05
        sta $00
        ldy $0301
h9961:  lda $9922,x
        sta $0305,y
        lda $9934,x
        sta $030E,y
        inx
        iny
        dec $00
        bpl h9961
        ldx $10
        ldy $0301
        lda $0599,x
        lsr a
        lsr a
        lsr a
        lsr a
        asl a
        adc #$80
        sta $0303,y
        adc #$01
        sta $030C,y
        lda $059F,x
        and #$01
        asl a
        asl a
        ora #$22
        sta $0302,y
        sta $030B,y
        lda #$86
        sta $0304,y
        sta $030D,y
        lda #$FF
        sta $0314,y
        tya
        clc
        adc #$12
        sta $0301
        ldx $10
        rts
; --- Hand asm: bank3 $99B0 routines ($99B0-$9AC7).
; $99B0 entry (jsr $9A9B/$9A8A/$9A68), $99B9 main contact check (lda $C9 ora $074C gate,
; $A1,x cmp #$0A / $0479 gates -> jsr $E4D9, $A8,x&$10 gate -> stx $048B, $0736 cmp #$16
; -> $9A1D path; $AF,x cmp #$40 / $A1,x cmp #$17 gates -> jsr $98F9, $074C/$DE=4,
; inc $05C3,x, $0736=$0B, dec $075B, inc $048D, $0726=0, $B6,x/$BC,x scan loop clearing
; ($D6),y bit7) to rts $9A1C; $9A1D alt path ($05BD,x cmp #$65/#$AC bands, $00F5&$40 gate
; byte-encoded -> $074C=$DE=2, $0400=0, $80=3, $29&$F0, inc $05A5,x) to rts $9A4F;
; $9A50 ($05BD,x=$FF, $05B7,x=2, $05AB,x sign lsr, cmp $60,x -> jsr $E8EB) rts $9A67;
; $9A68 (jsr $DEB8, inc $05B1,x & $0F gate, $71,x sign -> $05AB,x∓1, $60,x set) rts $9A89;
; $9A8A (jsr $DE6C/$EF11, dec $05BD,x if nonzero) rts $9A98; $9A99 2B table;
; $9A9B ($05C3,x gate -> shared rts $9A98, pha/jsr $DC91, $9A99,y -> $9F, pla, $A1,x in
; $13-$18 -> $60,x restore, pla pla, jmp $EF11); $9ABD tail (lda #$00, sta $05BD,x,
; jsr $99B9, jmp $DE6C).
        jsr $9A9B
        jsr $9A8A
        jsr $9A68
h99b9:  lda $C9
        ora $074C
        bne h9a1c
        lda $A1,x
        cmp #$0A
        beq h99cb
        lda $0479
        bne h9a1c
h99cb:  jsr $E4D9
        lda $A8,x
        and #$10
        beq h9a1c
        stx $048B
        lda $0736
        cmp #$16
        bne h9a1d
        lda $AF,x
        cmp #$40
        bcc h9a1c
        lda $A1,x
        cmp #$17
        bcc h9a1c
        jsr $98F9
        ldy #$04
        sty $074C
        sty $DE
        inc $05C3,x
        lda #$0B
        sta $0736
        dec $075B
        inc $048D
        lda #$00
        sta $0726
        ldx #$05
h9a09:  lda $B6,x
        beq h9a17
        ldy $BC,x
        bmi h9a17
        lda ($D6),y
        ora #$80
        sta ($D6),y
h9a17:  dex
        bpl h9a09
        ldx $10
h9a1c:  rts
h9a1d:  lda $05BD,x
        cmp #$65
        bcc h9a28
        cmp #$AC
        bcc h9a4f
h9a28:  lda $AF,x
        bne h9a4f
        .byte $AD, $F5, $00
        and #$40
        beq h9a4f
        lda #$02
        sta $074C
        sta $DE
        inc $05C3,x
        lda #$00
        sta $0400
        lda #$03
        sta $80
        lda $29
        and #$F0
        sta $29
        inc $05A5,x
h9a4f:  rts
        lda #$FF
        sta $05BD,x
        lda #$02
        sta $05B7,x
        ldy $05AB,x
        bpl h9a60
        lsr a
h9a60:  cmp $60,x
        beq h9a67
        jsr $E8EB
h9a67:  rts
h9a68:  jsr $DEB8
        inc $05B1,x
        lda $05B1,x
        and #$0F
        bne h9a89
        lda #$01
        ldy $71,x
        beq h9a89
        bpl h9a84
        asl a
        dec $05AB,x
        dec $05AB,x
h9a84:  inc $05AB,x
        sta $60,x
h9a89:  rts
        jsr $DE6C
        jsr $EF11
        lda $05BD,x
        beq h9a98
        dec $05BD,x
h9a98:  rts
; $9A99 table bytes:
        .byte $02, $01
h9a9b:  lda $05C3,x
        beq h9a98
        lda $60,x
        pha
        jsr $DC91
        lda $9A99,y
        sta $9F
        pla
        ldy $A1,x
        cpy #$13
        bcc h9ab8
        cpy #$19
        bcs h9ab8
        sta $60,x
h9ab8:  pla
        pla
        jmp $EF11
        lda #$00
        sta $05BD,x
        jsr $99B9
        jmp $DE6C
; --- Hand asm: bank3 $9AC8 sprite builder gate ($9AC8-$9B47).
; $9AC8 ($049E countdown: dec x4 $00, $03=1, ldy $91,x, ldx #$4C, jmp $9B3F; else $9AE8 main:
; lda $71,x -> $09, pha $AF,x, lda $05C3,x -> $05, $6DF9,y/$6DD5,y (y=$A1,x) -> $03/tax,
; asl $03 bands: bcc $9B0A cmp #$40 bcs $9B45; asl $05 bne $9B3B; cmp #$00/#$40/#$20 gates
; -> $9B20 ($09 sign negate+1, $08/$10<<1 & $12 gate), inx x4, lsr $03, ldy $0F,
; $9B3F jsr $F1F4, jmp $F0D7; $9B45 ldx $10, rts $9B47.
        lda $049E
        beq h9ae8
        dec $049E
        lda #$00
        sta $05C3,x
        dec $00
        dec $00
        dec $00
        dec $00
        lda #$01
        sta $03
        ldy $91,x
        ldx #$4C
        jmp $9B3F
h9ae8:  lda $71,x
        sta $09
        lda $AF,x
        pha
        lda $05C3,x
        sta $05
        ldy $A1,x
        lda $6DF9,y
        sta $03
        lda $6DD5,y
        ldy $91,x
        sty $0F
        tax
        pla
        asl $03
        bcc h9b0a
        bcs h9b3b
h9b0a:  cmp #$40
        bcs h9b45
        asl $05
        bne h9b3b
        cmp #$00
        beq h9b20
        cmp #$40
        bcc h9b1c
        bcs h9b45
h9b1c:  cmp #$20
        bcc h9b37
h9b20:  lda $09
        beq h9b3b
        bpl h9b2b
        eor #$FF
        clc
        adc #$01
h9b2b:  tay
        lda #$08
        cpy #$10
        bcs h9b33
        asl a
h9b33:  and $12
        bne h9b3b
h9b37:  inx
        inx
        inx
        inx
h9b3b:  lsr $03
        ldy $0F
h9b3f:  jsr $F1F4
        jmp $F0D7
h9b45:  ldx $10
        rts
; --- Hand asm: bank3 $9B48 data tables ($9B48-$9B82).
; Pointer/pattern data (bank3 $856B word-table run + $8002 point here; no JSR/JMP xref).
        .byte $14, $20, $06, $78, $00, $D7, $D2, $04, $D2, $02, $20, $D3, $D2, $0C, $D2, $0E
        .byte $D8, $00, $DE, $0F, $18, $60, $90, $00, $14, $06, $32, $07, $21, $06, $0D, $07
        .byte $48, $06, $18, $06, $32, $07, $28, $06, $06, $07, $46, $06, $09, $20, $08, $7A
        .byte $E1, $00, $AB, $0F, $0E, $09, $20, $08, $7A, $E1, $00
; --- Hand asm: bank3 $9B83 data head + $9B86 twin routines + $D385 inline tables ($9B83-$9C10).
; $9B83-$9B85 data bytes; twin1 $9B86 (txa>>4, dex, $0730&$F0 cmp #$F0 -> +$0F adjust,
; txa, jsr $D385) + inline table1 $9B9F-$9BCA; twin2 $9BCB ($0730&$F0 cmp #$F0 -> +$10
; adjust, txa, jsr $D385) + inline table2 $9BDD-$9C10. Tables are $D385 word tables
; (byte0 dummy, words from +1).
        .byte $AB, $0F, $07
        txa
        lsr a
        lsr a
        lsr a
        lsr a
        tax
        dex
        lda $0730
        and #$F0
        cmp #$F0
        bne h9b9b
        txa
        clc
        adc #$0F
        tax
h9b9b:  txa
        jsr $D385
; $9B9F-$9BCA $D385 table1:
        .byte $EE, $80, $EE, $80, $F2, $80, $F6, $80, $3B, $81, $3F, $81, $43, $81, $47, $81
        .byte $55, $81, $7E, $81, $82, $81, $8C, $81, $02, $81, $6D, $9C, $8C, $9C, $95, $8B
        .byte $3A, $83, $A8, $81, $D2, $81, $5B, $86, $66, $83, $0A, $83
        lda $0730
        and #$F0
        cmp #$F0
        bne h9bd9
        txa
        clc
        adc #$10
        tax
h9bd9:  txa
        jsr $D385
; $9BDD-$9C10 $D385 table2:
        .byte $A4, $83, $A8, $83, $AC, $83, $B0, $83, $F5, $82, $83, $86, $62, $86, $68, $86
        .byte $B2, $82, $93, $86, $7C, $86, $56, $9C, $5C, $9C, $78, $86, $8E, $8B, $8E, $8B
        .byte $6C, $82, $70, $82, $74, $82, $78, $82, $CF, $82, $32, $9C, $11, $9C, $A1, $9C
        .byte $A5, $9C, $AC, $9C
; --- Hand asm: bank3 $9C11 routine + $9C28 data + $9C32 routine ($9C11-$9C55).
; $9C11 ($0730&$0F|$90 -> $0730, jsr $C944, lda #$E3 jsr $DF56, lda #$E4 sta ($0E),y) rts $9C27;
; $9C28-$9C31 data (read via $9C28,x); $9C32 (ldx #$09 loop: $0730 update, jsr $C944,
; lda $9C28,x jsr $DEE7, dex/bmi rts, cpx #$04 bne loop, jsr $DF4C/tay/jmp loop) rts $9C55.
        lda $0730
        and #$0F
        ora #$90
        sta $0730
        jsr $C944
        lda #$E3
        jsr $DF56
        lda #$E4
        sta ($0E),y
        rts
; $9C28-$9C31 data:
        .byte $DB, $D8, $DA, $D8, $D7, $40, $40, $D9, $40, $40
        ldx #$09
        lda $0730
        and #$0F
        ora #$90
        sta $0730
        jsr $C944
h9c41:  lda $9C28,x
        jsr $DEE7
        dex
        bmi h9c55
        cpx #$04
        bne h9c41
        jsr $DF4C
        tay
        jmp $9C41
h9c55:  rts
; --- Hand asm: bank3 $9C56 routines ($9C56-$9CA0).
; $9C56 (ldx #$00/beq $9C5E variant), $9C5A-$9C5B table head (lda $9C5A,x), $9C5C entry
; (ldx #$01, jsr $C944, lda $9C5A,x jsr $DEE7, lda $9C5A,x sta ($0E),y) rts $9C6C;
; $9C6D ($0731&$0F tax, ldy $0730, jsr $C944, #$94 sta ($0E),y loop with #$93 fill,
; tya+$10 loop) rts $9C8B; $9C8C twin (lda #$98 jsr $DEE7 loop) rts $9CA0.
        ldx #$00
        beq h9c5e
; $9C5A table head bytes:
        .byte $59, $5A
        ldx #$01
h9c5e:  jsr $C944
        lda $9C5A,x
        jsr $DEE7
        lda $9C5A,x
        sta ($0E),y
        rts
        lda $0731
        and #$0F
        tax
        ldy $0730
        jsr $C944
        lda #$94
        sta ($0E),y
        bne h9c83
h9c7f:  lda #$93
        sta ($0E),y
h9c83:  tya
        clc
        adc #$10
        tay
        dex
        bpl h9c7f
        rts
        lda $0731
        and #$0F
        tax
        ldy $0730
        jsr $C944
h9c99:  lda #$98
        jsr $DEE7
        dex
        bpl h9c99
        rts
; --- Hand asm: bank3 $9CA1 routine + $9CC2 record blob ($9CA1-$9D09).
; $9CA1 ldx-chain entries ($00/$01/$02; $9CA9-$9CAB table bytes read via lda $9CA9,x),
; $9CAE body ($0730&$0F|$90 -> $0730, tay, jsr $C944, lda $9CA9,x sta ($0E),y) rts $9CC1;
; $9CC2-$9D09 record-stream blob (.byte rows; $C755 stream extents TBD).
        ldx #$00
        beq h9cae
        ldx #$01
        bne h9cae
; $9CA9-$9CAB table bytes:
        .byte $95, $96, $97
        ldx #$02
h9cae:  lda $0730
        and #$0F
        ora #$90
        sta $0730
        tay
        jsr $C944
        lda $9CA9,x
        sta ($0E),y
        rts
; $9CC2-$9D09 record blob:
        .byte $48, $00, $18, $30, $F0, $00, $F1, $38, $52, $89, $71, $A0, $72, $A0, $A3, $05
        .byte $F1, $45, $90, $08, $A2, $05, $F1, $03, $F3, $02, $F1, $38, $52, $89, $71, $A0
        .byte $F4, $26, $F2, $44, $F3, $01, $F3, $00, $F1, $39, $52, $89, $71, $A0, $72, $A0
        .byte $72, $A0, $A0, $09, $72, $A0, $F0, $44, $F3, $03, $F3, $02, $F1, $38, $52, $89
        .byte $71, $A0, $F4, $26, $F2, $44, $F3, $01
; --- Hand asm: bank3 $9D0A FF padding ($9D0A-$9FFF).
        .res $2F6, $FF
; --- Hand asm: bank3 $A000 stream records ($A000-$A3A3).
; Records $A000/$A02C/$A05A/$A081/$A082/$A08C/$A0C4/$A100/$A144/$A180/$A1BC/$A1C6/$A1EA/$A214; next $A3A4.
        .byte $2C, $60, $A0, $01, $F4, $11, $62, $26, $80, $56, $81, $C0, $82, $00, $82, $C0
        .byte $F5, $06, $32, $3B, $50, $6B, $83, $00, $FB, $13, $36, $26, $50, $56, $51, $C0
        .byte $52, $C0, $80, $01, $52, $C0, $F7, $05, $F6, $13, $F5, $01, $2E, $60, $A0, $01
        .byte $F0, $00, $66, $38, $80, $68, $81, $B0, $82, $B0, $82, $00, $82, $B0, $33, $66
        .byte $51, $B1, $52, $B1, $52, $B0, $80, $00, $F5, $14, $F6, $05, $F6, $14, $3A, $28
        .byte $50, $58, $82, $00, $53, $C1, $52, $C1, $F6, $01, $32, $60, $A0, $01, $F0, $00
        .byte $F4, $13, $66, $36, $80, $66, $81, $B0, $82, $00, $82, $B0, $F3, $11, $64, $28
        .byte $80, $58, $81, $A0, $82, $A0, $83, $01, $F4, $11, $68, $28, $80, $58, $81, $A0
        .byte $83, $00, $83, $A0, $F3, $11, $F4, $06, $F2, $11, $F1, $10, $38, $60, $A0, $21
        .byte $F4, $06, $64, $36, $80, $66, $81, $B0, $82, $00, $82, $B0, $33, $36, $50, $66
        .byte $51, $B1, $52, $B0, $80, $00, $52, $B1, $69, $4E, $80, $5E, $81, $C0, $51, $0C
        .byte $81, $C0, $82, $C0, $86, $00, $67, $48, $80, $58, $83, $00, $82, $C0, $51, $0C
        .byte $81, $C0, $F6, $01, $3C, $60, $A0, $21, $F0, $00, $38, $48, $50, $58, $51, $C1
        .byte $52, $C0, $80, $00, $52, $C1, $21, $0C, $51, $C1, $67, $44, $80, $74, $58, $48
        .byte $70, $78, $81, $A0, $82, $A0, $82, $00, $35, $48, $50, $58, $51, $C1, $52, $C0
        .byte $80, $00, $52, $C1, $52, $C1, $55, $46, $70, $56, $44, $0B, $80, $00, $F5, $01
        .byte $44, $60, $A0, $21, $F0, $00, $36, $46, $50, $56, $51, $C0, $52, $C0, $80, $00
        .byte $21, $0C, $51, $C0, $33, $46, $50, $56, $51, $C0, $52, $C0, $80, $00, $21, $0C
        .byte $51, $C0, $33, $46, $50, $56, $51, $C0, $52, $C0, $80, $00, $21, $0C, $51, $C0
        .byte $67, $48, $80, $58, $81, $C0, $82, $01, $82, $C0, $51, $0C, $81, $C0, $65, $34
        .byte $80, $74, $FA, $06, $3C, $60, $A0, $11, $F0, $1F, $F4, $06, $72, $76, $81, $A0
        .byte $82, $00, $82, $A0, $65, $38, $80, $78, $81, $A0, $82, $A0, $82, $00, $82, $A0
        .byte $F2, $18, $31, $34, $50, $74, $51, $A1, $82, $00, $63, $7A, $85, $01, $F6, $1F
        .byte $45, $78, $51, $A1, $52, $A1, $52, $A0, $80, $00, $52, $A1, $F2, $13, $F4, $01
        .byte $3C, $60, $A0, $11, $F0, $00, $F3, $1F, $31, $3A, $50, $7A, $51, $A1, $52, $A1
        .byte $52, $A0, $80, $00, $52, $A0, $52, $A1, $55, $76, $81, $00, $82, $A0, $82, $A0
        .byte $F2, $1F, $61, $78, $81, $A0, $82, $01, $82, $A0, $82, $A0, $35, $78, $51, $A1
        .byte $52, $A1, $82, $00, $52, $A1, $F2, $1F, $F2, $05, $FC, $01, $0A, $60, $A0, $11
        .byte $F0, $00, $E1, $00, $D5, $0F, $24, $60, $A0, $29, $F6, $06, $84, $63, $92, $61
        .byte $A4, $61, $45, $62, $51, $B1, $01, $61, $89, $6B, $66, $65, $81, $01, $41, $33
        .byte $68, $68, $52, $66, $42, $64, $81, $01, $F8, $01, $2A, $60, $A0, $29, $F0, $00
        .byte $26, $38, $40, $68, $84, $01, $1C, $61, $41, $62, $80, $01, $67, $63, $83, $62
        .byte $A2, $6A, $95, $65, $62, $63, $80, $00, $11, $32, $31, $61, $54, $37, $70, $67
        .byte $84, $01, $F9, $01, $24, $60, $A0, $29, $F0, $00, $1E, $36, $30, $66, $85, $01
        .byte $51, $63, $95, $62, $82, $65, $32, $61, $40, $B1, $61, $62, $87, $6B, $66, $62
        .byte $81, $01, $51, $33, $70, $63, $FA, $06, $31, $31, $31, $31, $31, $31, $31, $31
        .byte $0B, $14, $1F, $2A, $33, $19, $24, $2F, $1E, $19, $1C, $2D, $0F, $18, $23, $2E
        .byte $0C, $0F, $1C, $30, $08, $12, $1C, $26, $20, $21, $1C, $26, $0A, $16, $1C, $26
        .byte $22, $16, $16, $26, $0A, $0F, $1C, $2B, $0D, $0D, $1C, $26, $00, $00, $00, $00
        .byte $02, $02, $02, $02, $04, $04, $04, $04, $05, $05, $05, $05, $06, $06, $06, $06
        .byte $07, $07, $07, $07, $10, $13, $1C, $27, $09, $12, $1C, $26, $0A, $11, $20, $28
        .byte $09, $12, $1B, $26, $15, $15, $15, $29, $0B, $14, $1D, $2A, $32, $32, $32, $32
        .byte $32, $32, $32, $32, $32, $32, $32, $32, $33, $0F, $25, $10, $1E, $1A, $1C, $2B
        .byte $0F, $18, $23, $2E, $0A, $0F, $1C, $26, $0A, $0F, $1C, $26, $0A, $21, $1C, $26
        .byte $0A, $17, $1C, $26, $22, $17, $17, $26, $0A, $0F, $1C, $2C, $0E, $0E, $1C, $26
        .byte $01, $01, $01, $01, $03, $03, $03, $03, $10, $10, $10, $10, $21, $21, $21, $21
        .byte $21, $21, $21, $21, $0A, $1A, $10, $2A, $0A, $1E, $1F, $00, $0F, $15, $1F, $00
        .byte $11, $11, $11, $2B, $0A, $15, $10, $00, $0C, $15, $1F, $00, $0A, $15, $28, $00
        .byte $0A, $15, $1F, $00, $0A, $15, $1F, $00, $0A, $1B, $26, $00, $0D, $15, $1F, $00
        .byte $00, $00, $00, $00, $02, $02, $02, $02, $04, $04, $04, $04, $05, $05, $05, $05
        .byte $06, $06, $06, $06, $07, $07, $07, $07, $09, $17, $24, $00, $0C, $17, $20, $00
        .byte $08, $16, $25, $00, $0A, $14, $1F, $00, $0B, $18, $23, $2A, $0A, $19, $22, $16
        .byte $2D, $2D, $2D, $2D, $2D, $2D, $2D, $2D, $00, $00, $00, $00, $0A, $15, $1F, $00
        .byte $0F, $15, $1F, $00, $12, $1D, $29, $2C, $0A, $15, $10, $00, $0A, $15, $1F, $00
        .byte $0A, $15, $1F, $00, $0A, $15, $1F, $00, $0A, $15, $1F, $00, $0A, $1C, $27, $00
        .byte $0E, $15, $1F, $00, $01, $01, $01, $01, $03, $03, $03, $03, $13, $13, $13, $13
        .byte $E9, $E5, $DE, $DA, $EC, $DE, $F4, $E5, $DE, $ED, $FD, $E6, $DE, $F4, $E1, $DE
        .byte $E5, $E9, $FD, $F2, $E8, $EE, $CF, $F4, $DC, $E8, $E6, $DE, $FD, $E2, $E7, $EC
        .byte $E2, $DD, $DE, $CF
; --- Hand asm: bank3 $A3A4 stream records ($A3A4-$A552).
; Records ; next $A553.
        .byte $FF, $E2, $F4, $DC, $DA, $E7, $FD, $EB, $DE, $EC, $ED, $E8, $EB, $DE, $FD, $F2
        .byte $E8, $EE, $EB, $F4, $E5, $E2, $DF, $DE, $CF, $FF, $EC, $ED, $E8, $E9, $F4, $DA
        .byte $E7, $DD, $FD, $EB, $DE, $EC, $ED, $F4, $E1, $DE, $EB, $DE, $CF, $FF, $E2, $F4
        .byte $DC, $DA, $E7, $F4, $E0, $E2, $EF, $DE, $FD, $F2, $E8, $EE, $F4, $E6, $DA, $E0
        .byte $E2, $DC, $CF, $FE, $DC, $E8, $E6, $DE, $F4, $DB, $DA, $DC, $E4, $FD, $DA, $E7
        .byte $F2, $ED, $E2, $E6, $DE, $CF, $FF, $E2, $F4, $DA, $E6, $F4, $E6, $EE, $DC, $E1
        .byte $FD, $ED, $E8, $E8, $F4, $DB, $EE, $EC, $F2, $FD, $ED, $E8, $F4, $ED, $DA, $E5
        .byte $E4, $F4, $ED, $E8, $FD, $DA, $F4, $EC, $ED, $EB, $DA, $E7, $E0, $DE, $EB, $CF
        .byte $FF, $E1, $DE, $E5, $E5, $E8, $36, $FF, $E1, $DE, $E5, $E5, $E8, $FD, $F2, $E8
        .byte $EE, $E7, $E0, $FD, $DF, $DE, $E5, $E5, $E8, $F0, $CF, $FF, $EC, $E8, $EB, $EB
        .byte $F2, $CF, $FD, $E2, $F4, $E4, $E7, $E8, $F0, $FD, $E7, $E8, $ED, $E1, $E2, $E7
        .byte $E0, $CF, $FF, $DE, $DA, $DC, $E1, $F4, $ED, $E8, $F0, $E7, $FD, $E1, $DA, $EC
        .byte $F4, $DA, $F4, $F0, $E2, $EC, $DE, $FD, $E6, $DA, $E7, $CF, $F4, $E5, $DE, $DA
        .byte $EB, $E7, $FD, $DF, $EB, $E8, $E6, $F4, $E1, $E2, $E6, $CF, $FF, $DF, $E2, $E7
        .byte $DD, $F4, $ED, $E1, $DE, $FD, $E1, $DE, $DA, $EB, $ED, $F4, $E2, $E7, $FD, $EC
        .byte $E8, $EE, $ED, $E1, $DE, $EB, $E7, $FD, $E9, $DA, $EB, $DA, $E9, $DA, $CF, $FF
        .byte $E8, $E7, $E5, $F2, $F4, $ED, $E1, $DE, $FD, $E1, $DA, $E6, $E6, $DE, $EB, $F4
        .byte $DC, $DA, $E7, $FD, $DD, $DE, $EC, $ED, $EB, $E8, $F2, $F4, $DA, $FD, $EB, $E8
        .byte $DA, $DD, $DB, $E5, $E8, $DC, $E4, $CF, $FF, $F0, $DE, $E5, $DC, $E8, $E6, $DE
        .byte $FD, $F4, $F4, $ED, $E8, $FD, $F4, $EB, $DA, $EE, $EB, $EE, $FF, $E0, $DE, $ED
        .byte $F4, $DC, $DA, $E7, $DD, $E5, $DE, $FD, $E2, $E7, $F4, $E9, $DA, $EB, $DA, $E9
        .byte $DA, $FD, $E9, $DA, $E5, $DA, $DC, $DE, $CF, $FD, $E0, $E8, $F4, $F0, $DE, $EC
        .byte $ED, $CF, $FF, $E0, $E8, $EB, $E2, $F2, $DA, $F4, $E8, $DF, $FD, $ED, $DA, $E7
        .byte $ED, $DA, $EB, $E2, $FD, $EC, $ED, $E8, $E5, $DE, $F4, $E8, $EE, $EB, $FD, $ED
        .byte $EB, $E8, $E9, $E1, $F2, $CF, $FF, $F2, $E8, $EE, $F4, $EC, $DA, $EF, $DE, $DD
        .byte $FD, $ED, $E1, $DE, $F4, $ED, $EB, $E8, $E9, $E1, $F2, $FE, $DC, $E8, $E6, $DE
        .byte $F4, $EC, $DE, $DE, $FD, $E6, $F2, $F4, $EE, $E7, $DC, $E5, $DE, $CF, $FF
; --- Hand asm: bank3 $A553 stream records ($A553-$A6D0).
; Records ; next $A6D1.
        .byte $E2, $E7, $F4, $E9, $DA, $EB, $DA, $E9, $DA, $FD, $DD, $DE, $EC, $DE, $EB, $ED
        .byte $F4, $EE, $EC, $DE, $FD, $ED, $E1, $E2, $EC, $F4, $E6, $DA, $E0, $E2, $DC, $FD
        .byte $ED, $E8, $F4, $EC, $EE, $EB, $EF, $E2, $EF, $DE, $FF, $E2, $F4, $DC, $DA, $E7
        .byte $E7, $E8, $ED, $FD, $E1, $DE, $E5, $E9, $F4, $F2, $E8, $EE, $FD, $DA, $E7, $F2
        .byte $E6, $E8, $EB, $DE, $CF, $FD, $E0, $E8, $F4, $E7, $E8, $F0, $CF, $FF, $E1, $DA
        .byte $E6, $E6, $DE, $EB, $CF, $CF, $CF, $FE, $EC, $E9, $DE, $DC, $ED, $DA, $DC, $E5
        .byte $DE, $FD, $EB, $E8, $DC, $E4, $CF, $CF, $CF, $FD, $DD, $DE, $DA, $ED, $E1, $F4
        .byte $E6, $ED, $E7, $CF, $FF, $DD, $E8, $F4, $E7, $E8, $ED, $F4, $E0, $E8, $FD, $EC
        .byte $E8, $EE, $ED, $E1, $FD, $F0, $E2, $ED, $E1, $E8, $EE, $ED, $F4, $DA, $FD, $DC
        .byte $DA, $E7, $DD, $E5, $DE, $CF, $FF, $DF, $E2, $E7, $DD, $F4, $E6, $DA, $E0, $E2
        .byte $DC, $FD, $E2, $E7, $F4, $DA, $F4, $DC, $DA, $EF, $DE, $FD, $EC, $E8, $EE, $ED
        .byte $E1, $F4, $E8, $DF, $FD, $ED, $E1, $DE, $F4, $DC, $DA, $EC, $ED, $E5, $DE, $CF
        .byte $FF, $ED, $E8, $F0, $E7, $FD, $F4, $E8, $DF, $FD, $EB, $EE, $ED, $E8, $FF, $E2
        .byte $F4, $DF, $E8, $EE, $E7, $DD, $F4, $DA, $FD, $E6, $E2, $EB, $EB, $E8, $EB, $FD
        .byte $EE, $E7, $DD, $DE, $EB, $F4, $ED, $E1, $DE, $FD, $ED, $DA, $DB, $E5, $DE, $CF
        .byte $FF, $E2, $F4, $E5, $E8, $EC, $ED, $FD, $E6, $F2, $F4, $E6, $E2, $EB, $EB, $E8
        .byte $EB, $CF, $FF, $E8, $E1, $36, $F4, $F2, $E8, $EE, $FD, $DF, $E8, $EE, $E7, $DD
        .byte $F4, $E6, $F2, $FD, $E6, $E2, $EB, $EB, $E8, $EB, $36, $FD, $DF, $E8, $E5, $E5
        .byte $E8, $F0, $F4, $E6, $DE, $CF, $FF, $F0, $E2, $ED, $E1, $F4, $ED, $E1, $E2, $EC
        .byte $FD, $F2, $E8, $EE, $F4, $DC, $DA, $E7, $FD, $E3, $EE, $E6, $E9, $F4, $EF, $DE
        .byte $EB, $F2, $FD, $E1, $E2, $E0, $E1, $CF, $FF, $E2, $F4, $DA, $E6, $FD, $DE, $EB
        .byte $EB, $E8, $EB, $CF, $FF, $EC, $E8, $EE, $ED, $E1, $F4, $E8, $DF, $FD, $E4, $E2
        .byte $E7, $E0, $EC, $F4, $ED, $E8, $E6, $DB, $FD, $E2, $E7, $F4, $E6, $E2, $DD, $E8
        .byte $F4, $E2, $EC, $FD, $DA, $F4, $ED, $EE, $E7, $E7, $DE, $E5, $CF, $FF
; --- Hand asm: bank3 $A6D1 stream records ($A6D1-$A84C).
; Records ; next $A84D.
        .byte $E2, $E7, $F4, $E6, $E2, $DD, $E8, $EB, $E8, $FD, $EC, $F0, $DA, $E6, $E9, $F4
        .byte $DF, $E2, $E7, $DD, $FD, $DA, $F4, $E1, $DA, $E7, $DD, $F2, $FD, $E0, $E5, $E8
        .byte $EF, $DE, $CF, $FF, $DE, $F2, $DE, $EC, $F4, $E8, $DF, $FD, $E0, $DA, $E7, $E8
        .byte $E7, $F4, $DA, $EB, $DE, $FD, $DE, $EF, $DE, $EB, $F2, $F0, $E1, $DE, $EB, $DE
        .byte $FD, $DB, $DE, $F4, $DC, $DA, $EB, $DE, $DF, $EE, $E5, $FF, $F0, $DA, $ED, $DE
        .byte $EB, $F4, $ED, $E8, $F0, $E7, $FD, $F4, $F4, $F4, $F4, $E8, $DF, $FD, $F4, $F4
        .byte $EC, $DA, $EB, $E2, $DA, $FF, $E2, $DF, $F4, $DA, $E5, $E5, $FD, $DE, $E5, $EC
        .byte $DE, $F4, $DF, $DA, $E2, $E5, $EC, $FD, $EE, $EC, $DE, $F4, $DF, $E2, $EB, $DE
        .byte $CF, $FF, $E7, $E8, $ED, $E1, $E2, $E7, $E0, $CF, $FF, $EB, $DE, $ED, $EE, $EB
        .byte $E7, $F4, $ED, $E1, $DE, $FD, $DC, $EB, $F2, $EC, $ED, $DA, $E5, $F4, $ED, $E8
        .byte $FD, $ED, $E1, $DE, $F4, $E9, $DA, $E5, $DA, $DC, $DE, $FD, $E2, $E7, $F4, $E9
        .byte $DA, $EB, $DA, $E9, $DA, $CF, $FF, $EE, $EC, $DE, $F4, $E4, $DE, $F2, $EC, $FD
        .byte $E2, $E7, $F4, $E9, $DA, $E5, $DA, $DC, $DE, $EC, $FD, $ED, $E1, $DE, $F2, $F4
        .byte $DA, $EB, $DE, $FD, $DF, $E8, $EE, $E7, $DD, $F4, $E2, $E7, $CF, $FF, $ED, $DA
        .byte $E5, $E4, $F4, $F0, $E2, $ED, $E1, $FD, $E6, $F2, $F4, $DF, $DA, $ED, $E1, $DE
        .byte $EB, $FD, $DB, $DE, $DF, $E8, $EB, $DE, $F4, $F2, $E8, $EE, $FD, $E5, $DE, $DA
        .byte $EF, $DE, $F4, $ED, $E8, $F0, $E7, $FF, $EE, $EC, $DE, $F4, $ED, $E1, $E2, $EC
        .byte $FD, $E6, $DA, $E0, $E2, $DC, $F4, $ED, $E8, $FD, $EB, $DE, $EC, $ED, $E8, $EB
        .byte $DE, $FD, $F2, $E8, $EE, $EB, $F4, $E5, $E2, $DF, $DE, $CF, $FF, $E8, $E7, $E5
        .byte $F2, $F4, $ED, $E8, $F0, $E7, $FD, $DF, $E8, $E5, $E4, $F4, $E6, $DA, $F2, $FD
        .byte $DC, $EB, $E8, $EC, $EC, $F4, $ED, $E1, $E2, $EC, $FD, $EB, $E2, $EF, $DE, $EB
        .byte $36, $FF, $F2, $E8, $EE, $F4, $E4, $E7, $E8, $F0, $FD, $DB, $DA, $E0, $EE, $34
        .byte $F4, $ED, $E1, $DE, $E7, $FD, $E2, $F4, $DC, $DA, $E7, $F4, $E1, $DE, $E5, $E9
        .byte $FD, $F2, $E8, $EE, $F4, $DC, $EB, $E8, $EC, $EC, $CF, $FF
; --- Hand asm: bank3 $A84D stream records ($A84D-$A9C3).
; Records ; next $A9C4.
        .byte $E7, $E8, $F4, $E8, $E7, $DE, $F4, $E2, $EC, $FD, $E1, $DE, $EB, $DE, $F4, $DB
        .byte $EE, $ED, $F4, $DA, $FD, $DC, $E1, $EE, $EB, $DC, $E1, $DB, $DE, $E5, $E5, $FD
        .byte $F0, $E2, $E5, $E5, $F4, $EB, $E2, $E7, $E0, $CF, $FF, $ED, $E1, $DE, $F4, $E2
        .byte $EC, $E5, $DA, $E7, $DD, $FD, $E9, $DA, $E5, $DA, $DC, $DE, $F4, $E2, $E7, $FD
        .byte $ED, $E1, $DE, $F4, $EC, $E8, $EE, $ED, $E1, $FD, $E1, $DA, $EC, $F4, $DA, $F4
        .byte $EB, $DA, $DF, $ED, $FF, $DF, $E2, $E7, $DD, $F4, $E6, $DA, $E0, $E2, $DC, $FD
        .byte $E2, $E7, $F4, $DA, $F4, $DC, $DA, $EF, $DE, $FD, $E2, $E7, $F4, $E6, $E8, $EB
        .byte $EE, $E0, $DE, $FD, $EC, $F0, $DA, $E6, $E9, $CF, $FF, $E1, $DA, $EB, $DB, $E8
        .byte $EB, $FD, $F4, $ED, $E8, $F0, $E7, $FD, $F4, $F4, $E8, $DF, $FD, $F4, $E6, $E2
        .byte $DD, $E8, $FF, $ED, $E1, $DE, $F4, $DD, $E8, $E8, $EB, $FD, $F0, $E2, $E5, $E5
        .byte $F4, $E7, $E8, $ED, $FD, $E8, $E9, $DE, $E7, $CF, $F4, $E2, $ED, $EC, $FD, $EF
        .byte $DE, $EB, $F2, $F4, $EA, $EE, $E2, $DE, $ED, $FF, $E9, $E5, $DE, $DA, $EC, $DE
        .byte $CF, $F4, $E6, $F2, $FD, $DD, $DA, $EE, $E0, $E1, $ED, $DE, $EB, $FD, $E2, $EC
        .byte $F4, $EC, $E2, $DC, $E4, $CF, $FD, $E1, $DE, $E5, $E9, $F4, $E1, $DE, $EB, $36
        .byte $FF, $ED, $E1, $DE, $F4, $F0, $DA, $ED, $DE, $EB, $FD, $E8, $DF, $F4, $E5, $E2
        .byte $DF, $DE, $36, $FD, $EA, $EE, $E2, $DC, $E4, $F4, $DC, $E8, $E6, $DE, $FD, $F0
        .byte $E2, $ED, $E1, $F4, $E6, $DE, $CF, $FF, $DA, $EC, $E4, $F4, $DE, $EB, $EB, $E8
        .byte $EB, $FD, $E8, $DF, $F4, $EB, $EE, $ED, $E8, $FD, $DA, $DB, $E8, $EE, $ED, $F4
        .byte $ED, $E1, $DE, $FD, $E9, $DA, $E5, $DA, $DC, $DE, $CF, $FF, $ED, $E1, $E2, $EC
        .byte $F4, $E6, $DA, $E0, $E2, $DC, $FD, $F0, $E8, $EB, $DD, $F4, $F0, $E2, $E5, $E5
        .byte $FD, $E0, $E2, $EF, $DE, $F4, $F2, $E8, $EE, $FD, $E9, $E8, $F0, $DE, $EB, $CF
        .byte $FF, $F0, $E1, $DE, $E7, $F4, $F2, $E8, $EE, $FD, $E3, $EE, $E6, $E9, $F4, $E9
        .byte $EB, $DE, $EC, $EC, $FD, $DD, $E8, $F0, $E7, $F0, $DA, $EB, $DD, $FD, $ED, $E8
        .byte $F4, $EC, $ED, $DA, $DB, $CF, $FF
; --- Hand asm: bank3 $A9C4 stream records ($A9C4-$AB38).
; Records ; next $AB39.
        .byte $DB, $DA, $E0, $EE, $F4, $E2, $EC, $F4, $E6, $F2, $FD, $E7, $DA, $E6, $DE, $CF
        .byte $F4, $EC, $E1, $E8, $F0, $FD, $E6, $F2, $F4, $E7, $E8, $ED, $DE, $F4, $ED, $E8
        .byte $FD, $EB, $E2, $EF, $DE, $EB, $F4, $E6, $DA, $E7, $CF, $FF, $F3, $F3, $F3, $CF
        .byte $CF, $CF, $FF, $E5, $DE, $ED, $F4, $E6, $DE, $F4, $DB, $DE, $36, $FD, $E6, $DA
        .byte $EC, $ED, $DE, $EB, $F4, $E2, $EC, $FD, $E2, $E7, $F4, $F0, $E8, $E8, $DD, $EC
        .byte $FD, $E7, $F4, $E8, $DF, $F4, $EB, $E2, $EF, $DE, $EB, $FF, $ED, $E1, $E2, $EC
        .byte $F4, $E2, $EC, $FD, $E4, $E2, $E7, $E0, $EC, $F4, $ED, $E8, $E6, $DB, $FF, $EC
        .byte $ED, $E8, $E9, $F4, $DB, $F2, $FD, $DF, $E8, $EB, $F4, $DA, $F0, $E1, $E2, $E5
        .byte $DE, $FF, $EB, $DE, $EF, $E2, $EF, $DE, $DD, $36, $FF, $EB, $DE, $EC, $ED, $F4
        .byte $E1, $DE, $EB, $DE, $CF, $FF, $E1, $E8, $F0, $F4, $DA, $DB, $E8, $EE, $ED, $FD
        .byte $ED, $E1, $DA, $ED, $34, $F4, $E2, $ED, $EC, $FD, $E6, $F2, $F4, $EC, $E9, $DE
        .byte $DC, $E2, $DA, $E5, $FD, $E6, $DE, $DD, $E2, $DC, $E2, $E7, $DE, $CF, $FF, $E2
        .byte $F4, $E4, $E7, $E8, $F0, $FD, $E7, $E8, $ED, $E1, $E2, $E7, $E0, $CF, $FF, $E9
        .byte $E5, $DE, $DA, $EC, $DE, $FD, $EC, $DA, $EF, $DE, $F4, $E8, $EE, $EB, $FD, $ED
        .byte $E8, $F0, $E7, $36, $FF, $F2, $E8, $EE, $F4, $E6, $EE, $EC, $ED, $FD, $EC, $DA
        .byte $EF, $DE, $FD, $E1, $F2, $EB, $EE, $E5, $DE, $36, $FF, $E2, $F4, $DC, $DA, $E7
        .byte $F4, $E7, $E8, $ED, $FD, $E1, $DE, $E5, $E9, $F4, $F2, $E8, $EE, $CF, $FF, $ED
        .byte $E1, $DE, $F4, $EB, $E2, $EF, $DE, $EB, $FD, $DD, $DE, $EF, $E2, $E5, $F4, $DE
        .byte $DA, $ED, $EC, $FD, $ED, $E1, $E8, $EC, $DE, $F4, $F0, $E1, $E8, $FD, $DA, $EB
        .byte $DE, $F4, $F0, $DE, $DA, $E4, $CF, $FF, $E3, $EE, $E6, $E9, $F4, $E2, $E7, $F4
        .byte $DA, $FD, $E1, $E8, $E5, $DE, $F4, $E2, $E7, $FD, $ED, $E1, $DE, $F4, $E9, $DA
        .byte $E5, $DA, $DC, $DE, $FD, $E2, $DF, $F4, $F2, $E8, $EE, $F4, $E0, $E8, $CF, $FF
        .byte $F0, $DE, $E5, $DC, $E8, $E6, $DE, $FD, $F4, $F4, $ED, $E8, $FD, $E7, $DA, $DB
        .byte $E8, $E8, $EB, $EE, $FF
; --- Hand asm: bank3 $AB39 stream records ($AB39-$ACA3).
; Records ; next $ACA4.
        .byte $F0, $DA, $E7, $ED, $F4, $ED, $E8, $FD, $E0, $DE, $ED, $F4, $EC, $E8, $E6, $DE
        .byte $FD, $F0, $DA, $ED, $DE, $EB, $34, $FF, $EC, $DE, $DE, $F4, $DA, $F4, $E6, $DA
        .byte $E7, $FD, $E2, $E7, $F4, $DD, $DA, $EB, $EE, $E7, $E2, $DA, $FD, $DB, $DE, $DF
        .byte $E8, $EB, $DE, $F4, $ED, $E1, $DE, $FD, $E2, $EC, $E5, $DA, $E7, $DD, $EC, $CF
        .byte $FF, $E2, $F4, $DA, $E6, $FD, $ED, $E1, $E2, $EB, $EC, $ED, $F2, $CF, $FF, $F2
        .byte $E8, $EE, $F4, $E1, $DA, $EF, $DE, $FD, $F0, $DA, $ED, $DE, $EB, $CF, $FD, $DC
        .byte $E8, $E6, $DE, $F4, $ED, $E8, $FD, $E6, $F2, $F4, $E1, $E8, $EE, $EC, $DE, $CF
        .byte $FF, $F0, $E2, $ED, $E1, $F4, $DB, $E8, $E8, $ED, $EC, $FD, $E2, $F4, $DC, $E8
        .byte $EE, $E5, $DD, $FD, $F0, $DA, $E5, $E4, $F4, $E8, $E7, $FD, $ED, $E1, $DE, $F4
        .byte $F0, $DA, $ED, $DE, $EB, $CF, $FF, $DE, $DA, $EC, $ED, $F4, $E8, $DF, $FD, $ED
        .byte $EB, $E2, $E9, $E5, $DE, $F4, $DE, $F2, $DE, $FD, $EB, $E8, $DC, $E4, $F4, $DA
        .byte $ED, $FD, $EC, $DE, $DA, $EC, $E1, $E8, $EB, $DE, $CF, $FF, $DC, $E8, $E6, $DE
        .byte $F4, $DB, $DA, $DC, $E4, $FD, $F0, $E1, $DE, $E7, $F4, $F2, $E8, $EE, $FD, $DA
        .byte $EB, $DE, $F4, $EB, $DE, $DA, $DD, $F2, $CF, $FF, $ED, $E1, $E2, $EC, $F4, $E6
        .byte $DA, $E0, $E2, $DC, $FD, $F0, $E2, $E5, $E5, $F4, $E6, $DA, $E4, $DE, $FD, $F2
        .byte $E8, $EE, $EB, $F4, $EC, $F0, $E8, $EB, $DD, $FD, $EC, $E1, $E8, $E8, $ED, $F4
        .byte $DF, $E2, $EB, $DE, $FF, $F2, $E8, $EE, $F4, $E4, $E7, $E8, $F0, $FD, $DA, $E5
        .byte $E5, $F4, $E2, $F4, $DC, $DA, $E7, $FD, $ED, $DE, $DA, $DC, $E1, $F4, $F2, $E8
        .byte $EE, $CF, $FD, $E0, $E8, $CF, $FF, $ED, $E1, $DE, $F4, $DD, $DE, $EF, $E2, $E5
        .byte $FD, $DD, $E8, $DE, $EC, $F4, $E7, $E8, $ED, $FD, $E5, $E2, $E4, $DE, $F4, $E7
        .byte $E8, $E2, $EC, $DE, $FF, $DA, $F4, $E9, $E8, $F0, $DE, $EB, $DF, $EE, $E5, $FD
        .byte $E4, $E7, $E2, $E0, $E1, $ED, $FD, $E5, $E2, $EF, $DE, $EC, $F4, $E2, $E7, $FD
        .byte $ED, $E1, $E2, $EC, $F4, $ED, $E8, $F0, $E7, $CF, $FF
; --- Hand asm: bank3 $ACA4 stream records ($ACA4-$AE18).
; Records ; next $AE19.
        .byte $E6, $DA, $E0, $E2, $DC, $F4, $E4, $DE, $F2, $FD, $EB, $DE, $DA, $DD, $EC, $CF
        .byte $CF, $CF, $FE, $ED, $EB, $DE, $DA, $EC, $EE, $EB, $DE, $FD, $E8, $DF, $F4, $E4
        .byte $DA, $EC, $EE, $ED, $E8, $FF, $ED, $E1, $DE, $F4, $E9, $DA, $E5, $DA, $DC, $DE
        .byte $FD, $E1, $DA, $EC, $F4, $DA, $FD, $DF, $DA, $E5, $EC, $DE, $F4, $F0, $DA, $E5
        .byte $E5, $FF, $E6, $E8, $EE, $E7, $ED, $DA, $E2, $E7, $FD, $F4, $ED, $E8, $F0, $E7
        .byte $F4, $E8, $DF, $FD, $F4, $DD, $DA, $EB, $EE, $E7, $E2, $DA, $FF, $E2, $ED, $F4
        .byte $E2, $EC, $F4, $EC, $DA, $E2, $DD, $FD, $ED, $E1, $DE, $F4, $DE, $DA, $EC, $ED
        .byte $FD, $E8, $DF, $F4, $E7, $DA, $DB, $E8, $E8, $EB, $EE, $FD, $E1, $DA, $EC, $CF
        .byte $CF, $CF, $FF, $ED, $E1, $DE, $EB, $DE, $F4, $E2, $EC, $FD, $EC, $E8, $E6, $DE
        .byte $E8, $E7, $DE, $FD, $DB, $DE, $E1, $E2, $E7, $DD, $F4, $ED, $E1, $DE, $FD, $DD
        .byte $E8, $E8, $EB, $36, $FF, $EB, $DE, $EC, $DC, $EE, $DE, $F4, $ED, $E1, $DE, $FD
        .byte $E4, $E2, $DD, $E7, $DA, $E9, $E9, $DE, $DD, $FD, $DC, $E1, $E2, $E5, $DD, $F4
        .byte $E8, $E7, $FD, $ED, $E1, $DE, $F4, $E2, $EC, $E5, $DA, $E7, $DD, $FF, $F2, $E8
        .byte $EE, $F4, $DA, $EB, $DE, $F4, $DA, $FD, $E1, $DE, $EB, $E8, $F4, $DF, $E8, $EB
        .byte $FD, $EC, $DA, $EF, $E2, $E7, $E0, $F4, $E6, $F2, $FD, $DC, $E1, $E2, $E5, $DD
        .byte $CF, $DC, $E8, $E6, $DE, $FF, $ED, $E1, $E2, $EC, $F4, $E6, $DA, $E0, $E2, $DC
        .byte $FD, $F0, $E2, $E5, $E5, $FD, $EC, $ED, $EB, $DE, $E7, $E0, $ED, $E1, $DE, $E7
        .byte $FD, $DA, $F4, $EC, $E1, $E2, $DE, $E5, $DD, $CF, $FF, $F0, $E1, $DE, $E7, $F4
        .byte $F2, $E8, $EE, $FD, $E3, $EE, $E6, $E9, $F4, $E9, $EB, $DE, $EC, $EC, $FD, $EE
        .byte $E9, $F4, $ED, $E8, $F4, $EC, $ED, $DA, $DB, $CF, $FF, $F0, $DE, $F4, $E1, $DA
        .byte $DD, $FD, $ED, $E8, $F4, $DF, $E5, $DE, $DE, $FD, $E4, $DA, $EC, $EE, $ED, $E8
        .byte $CF, $FF, $ED, $E1, $DE, $F4, $E8, $E5, $DD, $FD, $E6, $DA, $E7, $F4, $F0, $E1
        .byte $E8, $FD, $EB, $DE, $E6, $DA, $E2, $E7, $EC, $FD, $E1, $DA, $EC, $F4, $E6, $DA
        .byte $E0, $E2, $DC, $CF, $FF
; --- Hand asm: bank3 $AE19 stream records ($AE19-$AF94).
; Records ; next $AF95.
        .byte $32, $32, $32, $32, $32, $FF, $E1, $E2, $DD, $DD, $DE, $E7, $FD, $F4, $ED, $E8
        .byte $F0, $E7, $FD, $F4, $F4, $E8, $DF, $FD, $E4, $DA, $EC, $EE, $ED, $E8, $FF, $E5
        .byte $E8, $E8, $E4, $EC, $F4, $E5, $E2, $E4, $DE, $FD, $E2, $F4, $DC, $DA, $E7, $F4
        .byte $E0, $DE, $ED, $FD, $E2, $E7, $F4, $ED, $E1, $DE, $FD, $DF, $E2, $EB, $DE, $E9
        .byte $E5, $DA, $DC, $DE, $CF, $FF, $DC, $DA, $E5, $E5, $F4, $DF, $E8, $EB, $FD, $E1
        .byte $DE, $E5, $E9, $F4, $DA, $ED, $FD, $ED, $E1, $DE, $F4, $ED, $E1, $EB, $DE, $DE
        .byte $FD, $DE, $F2, $DE, $F4, $EB, $E8, $DC, $E4, $EC, $CF, $FF, $ED, $E1, $DE, $F4
        .byte $E1, $E8, $E5, $DE, $FD, $E2, $E7, $F4, $E9, $DA, $E5, $DA, $DC, $DE, $FD, $E2
        .byte $EC, $F4, $DE, $E7, $DD, $E5, $DE, $EC, $EC, $FD, $ED, $EB, $DA, $E9, $CF, $FF
        .byte $DD, $E8, $F4, $F2, $E8, $EE, $FD, $E1, $DA, $EF, $DE, $F4, $ED, $E1, $DE, $FD
        .byte $D7, $F4, $E6, $DA, $E0, $E2, $DC, $FD, $DC, $E8, $E7, $ED, $DA, $E2, $E7, $DE
        .byte $EB, $EC, $FF, $F2, $E8, $EE, $FD, $DD, $DE, $EC, $DE, $EB, $EF, $DE, $FD, $E6
        .byte $F2, $F4, $E1, $DE, $E5, $E9, $CF, $FD, $DF, $E8, $E5, $E5, $E8, $F0, $F4, $E6
        .byte $DE, $CF, $FF, $ED, $E1, $DE, $EB, $DE, $F4, $E2, $EC, $FD, $DA, $F4, $EC, $DE
        .byte $DC, $EB, $DE, $ED, $FD, $DA, $ED, $F4, $DE, $DD, $E0, $DE, $FD, $E8, $DF, $F4
        .byte $ED, $E8, $F0, $E7, $CF, $FF, $EB, $DE, $E6, $DE, $E6, $DB, $DE, $EB, $FD, $ED
        .byte $E1, $DE, $F4, $E6, $DA, $E0, $E2, $DC, $FD, $F0, $E8, $EB, $DD, $CF, $FF, $E4
        .byte $DA, $EC, $EE, $ED, $E8, $CF, $FD, $EC, $ED, $EB, $DA, $E7, $E0, $DE, $CF, $CF
        .byte $CF, $FE, $E2, $ED, $F4, $E2, $EC, $FD, $DD, $DE, $EC, $DE, $EB, $ED, $DE, $DD
        .byte $CF, $FF, $ED, $E1, $DE, $F4, $ED, $E8, $F0, $E7, $FD, $E2, $EC, $F4, $DD, $DE
        .byte $DA, $DD, $CF, $FE, $E5, $E8, $E8, $E4, $F4, $DE, $DA, $EC, $ED, $FD, $E2, $E7
        .byte $F4, $F0, $E8, $E8, $DD, $EC, $CF, $FF, $E2, $F4, $DC, $DA, $E7, $F4, $E0, $E2
        .byte $EF, $DE, $FD, $F2, $E8, $EE, $F4, $E6, $E8, $EC, $ED, $FD, $E9, $E8, $F0, $DE
        .byte $EB, $DF, $EE, $E5, $FD, $E6, $DA, $E0, $E2, $DC, $CF, $FF
; --- Hand asm: bank3 $AF95 stream records ($AF95-$AFBD).
; Records ; next $AFBE.
        .byte $F2, $E8, $EE, $F4, $DA, $EB, $DE, $FD, $E9, $DE, $EB, $EC, $E2, $EC, $ED, $DE
        .byte $E7, $ED, $FD, $DF, $E2, $E7, $DD, $F4, $E1, $DE, $DA, $EB, $ED, $FD, $E8, $EF
        .byte $DE, $EB, $F4, $E8, $DC, $DE, $DA, $E7, $FF
; --- Hand asm: bank3 $AFBE tables records ($AFBE-$B081).
; Records $B052/$B081; next $B082.
        .byte $80, $A3, $A5, $A3, $BE, $A3, $D2, $A3, $FB, $A3, $25, $A4, $2C, $A4, $40, $A4
        .byte $57, $A4, $81, $A4, $A4, $A4, $CD, $A4, $E1, $A4, $07, $A5, $2B, $A5, $53, $A5
        .byte $7E, $A5, $A1, $A5, $C8, $A5, $EA, $A5, $14, $A6, $22, $A6, $44, $A6, $56, $A6
        .byte $7A, $A6, $9C, $A6, $A8, $A6, $D1, $A6, $F5, $A6, $1D, $A7, $37, $A7, $53, $A7
        .byte $5C, $A7, $88, $A7, $AF, $A7, $D9, $A7, $FE, $A7, $23, $A8, $4D, $A8, $78, $A8
        .byte $A2, $A8, $C8, $A8, $E0, $A8, $07, $A9, $2E, $A9, $55, $A9, $79, $A9, $9E, $A9
        .byte $C4, $A9, $F0, $A9, $F7, $A9, $20, $AA, $33, $AA, $46, $AA, $4F, $AA, $5A, $AA
        .byte $83, $AA, $93, $AA, $A9, $AA, $BF, $AA, $D3, $AA, $FC, $AA, $24, $AB, $39, $AB
        .byte $51, $AB, $7A, $AB, $88, $AB, $AA, $AB, $D0, $AB, $F5, $AB, $13, $AC, $3E, $AC
        .byte $60, $AC, $7E, $AC, $A4, $AC, $CA, $AC, $E6, $AC, $01, $AD, $27, $AD, $49, $AD
        .byte $72, $AD, $9A, $AD, $BF, $AD, $DF, $AD, $F6, $AD, $19, $AE, $1F, $AE, $38, $AE
        .byte $5F, $AE, $85, $AE, $A9, $AE, $CC, $AE, $EC, $AE, $0F, $AF, $28, $AF, $4B, $AF
        .byte $71, $AF, $95, $AF
; --- Hand asm: bank3 $B082 routines + $D385 table ($B082-$B24A).
; $B082 entry (jmp $B082 from $C24C router after jsr $FFC9; $0524 cmp #$0C beq -> jsr $D385,
; else delay/PPU-wait loops, lda $0524, fallthrough to same jsr); $B0B1-$B0CA $D385 inline
; table (13 words), resume $B0CB (lda #$08 sta $EE jmp $B621); $B0D2 routine (word4;
; $B107 inc $0524 entry word0) rts $B10A; $B10B routine (jsr $B2F2, $B10E loop jsr $B15F)
; rts $B15E via $B151; $B15F routine rts $B182, $B183 dec entry (word11) -> bpl $B18B /
; jmp $B107; $B18B routine loops $B1AE/$B1CF, $B1F5 jsr $B2F2 then $B1F8 loop, tail
; jmp $B151 at $B248. Next $B24B.
        lda $0524
        cmp #$0C
        beq hb0ae
        ldy #$F0
hb08b:  nop
        dey
        bne hb08b
hb08f:  bit $2002
        bvc hb08f
        lda $FF
        ora $0746
        sta $FF
        ldx $FD
        ldy #$10
hb09f:  dey
        bne hb09f
        sta $2000
        stx $2005
        sty $2005
        lda $0524
hb0ae:  jsr $D385
; $B0B1-$B0CA $D385 table:
        .byte $07, $B1, $CB, $B0, $21, $B6, $50, $B3, $D2, $B0, $80, $B4, $21, $B6, $A2, $B6
        .byte $5B, $B7, $A6, $B7, $50, $B3, $83, $B1, $B2, $B7
; $B0CB:
        lda #$08
        sta $EE
        jmp $B621
; $B0D2:
        lda $0525
        asl a
        tay
        lda $B3F3,y
        sta $02
        lda $B3F4,y
        sta $03
        lda $B3FD,y
        sta $04
        lda $B3FE,y
        sta $05
        ldy #$0D
hb0ed:  lda ($02),y
        sta $053E,y
        lda ($04),y
        sta $054C,y
        dey
        bpl hb0ed
        jsr $B10B
        inc $0525
        lda $0525
        cmp #$05
        bcc hb10a
hb107:  inc $0524
hb10a:  rts
; $B10B:
        jsr $B2F2
hb10e:  jsr $B15F
        and #$FE
        asl a
        asl a
        adc #$C8
        jsr $B304
        lda #$0F
        sta $05
        jsr $B317
        beq hb12f
        lda $04
        bne hb13d
        lda #$3F
        sta $05
        lda #$F3
        bne hb13b
hb12f:  lda $04
        cmp #$03
        bne hb13d
        lda #$CF
        sta $05
        lda #$FC
hb13b:  sta $06
hb13d:  lda $02
        lsr a
        lda $05
        bcs hb146
        lda $06
hb146:  and $0526,x
        sta $0526,x
        jsr $B335
        bcc hb10e
        lda #$FF
        sta $0363,y
        sty $0362
        lda #$01
        sta $0725
        rts
; $B15F:
        lda $01
        clc
        adc #$78
        php
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        sta $03
        plp
        lda $00
        adc #$00
        and #$01
        asl a
        asl a
        adc #$23
        sta $0363,y
        lda $0525
        clc
        adc #$01
        sta $02
        rts
; $B183:
        dec $0525
        bpl hb18b
        jmp $B107
hb18b:  lda $072C
        clc
        adc #$78
        tax
        lda $072A
        adc #$00
        jsr $B3E5
        txa
        lsr a
        lsr a
        lsr a
        lsr a
        tay
        lda $0525
        asl a
        asl a
        asl a
        asl a
        adc #$10
        jsr $B32A
        ldx #$00
hb1ae:  lda ($0E),y
        sta $055A,x
        iny
        tya
        and #$0F
        bne hb1c4
        lda #$D0
        clc
        jsr $B32A
        tya
        sec
        sbc #$10
        tay
hb1c4:  inx
        cpx #$07
        bcc hb1ae
        lda #$00
        sta $00
        sta $01
hb1cf:  ldx $00
        lda $055A,x
        and #$C0
        asl a
        rol a
        rol a
        asl a
        tay
        jsr $DFE4
        lda $055A,x
        asl a
        asl a
        tay
        ldx $01
        jsr $C258
        iny
        jsr $C258
        stx $01
        inc $00
        cpx #$0E
        bcc hb1cf
        jsr $B2F2
        jsr $B15F
        lsr a
        clc
        adc #$01
        asl a
        asl a
        asl a
        adc #$C0
        jsr $B304
        jsr $B317
        lda #$F0
        sta $06
        lda $072C
        clc
        adc #$78
        and #$F0
        sta $07
        and #$E0
        cmp $07
        beq hb226
        lda $04
        bne hb230
        lda #$F3
        bne hb22e
hb226:  lda $04
        cmp #$03
        bne hb230
        lda #$FC
hb22e:  sta $06
hb230:  cpx #$04
        bcc hb23b
        lda $02
        lsr a
        lda $06
        bcs hb23d
hb23b:  lda #$FF
hb23d:  and $0526,x
        jsr $B335
        bcs hb248
        jmp $B1F8
hb248:  jmp $B151
; --- Hand asm: bank3 $B24B routines ($B24B-$B3B8).
; $B24B routine (jsr $B2F2; loops $B258/$B282/$B2BC) rts $B2F1; $B2F2/$B304/$B317/$B32A/
; $B335 helpers (called from $B082-$B24A slice); $B350 routine ($D385 words3/10; jsr $B3E5,
; loop $B36D/$B371/$B375 jsr $B3B9) tail jmp $B107 at $B3B6. Next $B3B9.
; $B24B:
        ldy $0362
        lda #$C0
        sta $07
        lda #$02
        sta $08
        ldx #$00
        lda $072C
        clc
        adc #$78
        and #$F0
        sta $01
        lda $072A
        adc #$00
        sta $00
        lda $01
        eor #$FF
        clc
        adc #$01
        lsr a
        lsr a
        lsr a
        lsr a
        beq hb27a
        cmp #$07
        bcc hb27c
hb27a:  lda #$07
hb27c:  sta $06
        lda #$07
        sta $03
        lda $0525
        asl a
        asl a
        asl a
        asl a
        asl a
        rol $04
        asl a
        rol $04
        clc
        adc $07
        sta $05
        lda $04
        adc #$00
        and #$03
        sta $04
        lda $01
        lsr a
        lsr a
        lsr a
        adc $05
        sta $0364,y
        lda $00
        and #$01
        asl a
        asl a
        adc #$20
        adc $04
        sta $0363,y
        lda $06
        asl a
        sta $0365,y
        iny
        iny
        iny
hb2bc:  lda $053E,x
        sta $0363,y
        inx
        lda $053E,x
        sta $0364,y
        inx
        lda $01
        clc
        adc #$10
        sta $01
        bcc hb2d5
        inc $00
hb2d5:  iny
        iny
        dec $03
        beq hb2e6
        dec $06
        bne hb2bc
        lda $03
        sta $06
        jmp $B282
hb2e6:  lda #$E0
        sta $07
        dec $08
        beq hb2f1
        jmp $B258
hb2f1:  rts
; $B2F2:
        jsr $B24B
        lda $072A
        sta $00
        lda $072C
        sta $01
        lda #$00
        sta $04
        rts
; $B304:
        adc $03
        sta $0364,y
        lda #$01
        sta $0365,y
        lda $02
        and #$FE
        asl a
        adc $04
        tax
        rts
; $B317:
        lda #$F0
        sta $06
        lda $072C
        clc
        adc #$78
        and #$F0
        sta $07
        and #$E0
        cmp $07
        rts
; $B32A:
        adc $0E
        sta $0E
        lda $0F
        adc #$00
        sta $0F
        rts
; $B335:
        sta $0366,y
        iny
        iny
        iny
        iny
        lda $01
        clc
        adc #$20
        sta $01
        lda $00
        adc #$00
        sta $00
        inc $04
        lda $04
        cmp #$04
        rts
; $B350:
        lda $072C
        clc
        adc #$78
        tax
        lda $072A
        adc #$00
        jsr $B3E5
        txa
        and #$E0
        lsr a
        lsr a
        lsr a
        lsr a
        tay
        ldx #$00
        lda #$04
        sta $00
hb36d:  lda #$00
        sta $01
hb371:  lda #$0C
        sta $02
hb375:  jsr $B3B9
        tya
        clc
        adc #$10
        tay
        asl a
        asl a
        asl a
        asl a
        bcs hb387
        inx
        inx
        inx
        inx
hb387:  dec $02
        bne hb375
        tya
        sec
        sbc #$BF
        tay
        and #$0F
        bne hb3a4
        lda $0E
        clc
        adc #$D0
        sta $0E
        bcc hb39f
        inc $0F
hb39f:  tya
        sec
        sbc #$10
        tay
hb3a4:  txa
        sec
        sbc #$18
        tax
        lda $01
        eor #$80
        sta $01
        bne hb371
        inx
        dec $00
        bne hb36d
        jmp $B107
; --- Hand asm: bank3 $B3B9 routine + $B3DD/$B3F3 tables + $B3E5/$B480 routines ($B3B9-$B4ED).
; $B3B9 routine (jsr $B375) rts $B3DC; $B3DD-$B3E4 lo/hi byte tables for $B3E5 ptr routine
; (lda $B3DD,y/$B3E1,y -> $0E/$0F); $B3F3-$B47F tables ($B3F3 word ptrs to $B407/$B415 copy
; sources, $B427/$B42B/$B42E mask tables, $B44E 25-word dispatcher ptr table); $B480
; dispatcher (jmp ($02) via $B44E,y by $A1,x-$0A), targets $B4A3/$B4BB tail jmp $B5C7.
; $B3B9:
        tya
        asl a
        asl a
        asl a
        asl a
        lda ($0E),y
        and #$C0
        bcs hb3d0
        asl a
        rol a
        rol a
        bit $01
        bpl hb3d9
        asl a
        asl a
        jmp $B3D6
hb3d0:  bit $01
        bmi hb3d6
        lsr a
        lsr a
hb3d6:  ora $0526,x
hb3d9:  sta $0526,x
        rts
; $B3DD-$B3E4 table:
        .byte $00, $D0, $A0, $70, $60, $60, $61, $62
; $B3E5:
        and #$03
        tay
        lda $B3DD,y
        sta $0E
        lda $B3E1,y
        sta $0F
        rts
; $B3F3-$B47F tables:
        .byte $07, $B4, $15, $B4, $15, $B4, $15, $B4, $15, $B4, $15, $B4, $15, $B4, $15, $B4
        .byte $15, $B4, $07, $B4, $CA, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB
        .byte $CB, $CA, $CC, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC
        .byte $BE, $AF, $26, $B0, $80, $40, $20, $10, $08, $04, $02, $00, $40, $00, $00, $00
        .byte $00, $00, $00, $01, $00, $01, $00, $00, $00, $00, $00, $00, $00, $00, $40, $00
        .byte $20, $08, $00, $00, $10, $00, $00, $01, $00, $00, $00, $B9, $B5, $B9, $B5, $C7
        .byte $B5, $A3, $B4, $EE, $B4, $18, $B5, $4E, $B5, $4E, $B5, $4E, $B5, $60, $B5, $60
        .byte $B5, $60, $B5, $60, $B5, $7D, $B5, $7D, $B5, $C7, $B5, $C7, $B5, $C7, $B5, $C7
        .byte $B5, $92, $B5, $92, $B5, $92, $B5, $92, $B5, $AE, $B5, $C7, $B5
; $B480 dispatcher:
        lda #$00
        sta $05
        sta $048C
        ldx $048B
        lda $A1,x
        sec
        sbc #$0A
        sta $00
        asl a
        tay
        lda $B44E,y
        sta $02
        lda $B44F,y
        sta $03
        ldy $056B
        jmp ($02)
; $B4A3:
        cpy #$02
        bne hb4bb
        lda $079A
        and #$08
        beq hb4b8
        lda $0796
        ora #$01
        sta $0796
        inc $05
hb4b8:  jmp $B5C7
hb4bb:  cpy #$03
        bne hb4d3
        lda $0796
        and #$10
        beq hb4cb
        inc $05
        inc $048C
hb4cb:  lda $0796
        ora #$10
        jmp $B4E8
hb4d3:  cpy #$00
        beq hb4eb
        lda $0796
        and #$04
        beq hb4e3
        inc $05
        inc $048C
hb4e3:  lda $0796
        ora #$04
        sta $0796
hb4eb:  jmp $B5C7
; --- Hand asm: bank3 $B4EE dispatch-target routines + $B5C7 tail ($B4EE-$B624).
; $B44E words4-24 targets in address order ($B4EE/$B518/$B54E/$B560/$B57D/$B592/$B5AE/
; $B5B9), each tail jmp $B5C7; $B5C7 common tail (via $B421/$B422 ptr tables by $0707)
; falls through $B621 inc $0524 rts. Next $B625 bit table.
; $B4EE:
        cpy #$03
        bne hb4fd
        lda $0796
        ora #$02
        sta $0796
        jmp $B5C7
hb4fd:  cpy #$01
        bne hb50d
        lda $0796
        and #$02
        beq hb50a
hb508:  inc $05
hb50a:  jmp $B5C7
hb50d:  cpy #$00
        beq hb50a
        lda $078A
        bne hb508
        beq hb50a
        sty $01
        inc $01
        lda $077B,y
        beq hb526
        inc $048C
        bne hb52d
hb526:  lda $0783
        cmp $01
        bcc hb54b
hb52d:  inc $05
        lda #$01
        sta $077B,y
        sty $01
        ldx #$07
        lda #$00
hb53a:  cpx $01
        beq hb541
        ora $077B,x
hb541:  dex
        bpl hb53a
        cmp #$00
        bne hb54b
        sty $0749
hb54b:  jmp $B5C7
; $B54E:
        lda $00
        sec
        sbc #$06
        tax
        lda $0797,y
        ora $B42B,x
        sta $0797,y
        jmp $B5C7
; $B560:
        cpy #$00
        beq hb579
        sty $01
        lda $00
        sec
        sbc #$09
        asl a
        asl a
        asl a
        adc $01
        tax
        lda $0797,y
        and $B42E,x
        beq hb5c7
hb579:  inc $05
        bne hb589
        ldx $074C
        cpx #$02
        beq hb589
        inc $05
        jmp $B5C7
hb589:  ldx $048B
        jsr $9A50
        jmp $B5C7
; $B592:
        lda $00
        sec
        sbc #$13
        tax
        lda $0797,y
        ora $B427,x
        sta $0797,y
        jmp $B5C7
; $B5A4:
        lda $00
        sec
        sbc #$04
        sta $00
        jmp $B5C7
; $B5AE:
        lda $0797,y
        ora #$01
        sta $0797,y
        jmp $B5C7
; $B5B9:
        lda $05A5,x
        cmp #$04
        bcc hb5c7
        lda #$04
        sta $05A5,x
        inc $05
hb5c7:  lda $00
        ldx $048C
        beq hb5d0
        lda #$0F
hb5d0:  asl a
        asl a
        sta $00
        lda $056B
        and #$03
        clc
        adc $00
        tay
        lda $A238,y
        ldx $05
        beq hb5e7
        lda $A29C,y
hb5e7:  ldx $0707
        cpx #$02
        bne hb5f8
        lda $A2DC,y
        ldx $05
        beq hb5f8
        lda $A340,y
hb5f8:  asl a
        tay
        lda $0707
        asl a
        tax
        lda $B421,x
        sta $00
        lda $B422,x
        sta $01
        lda ($00),y
        sta $0569
        iny
        lda ($00),y
        sta $056A
        lda #$2A
        sta $0566
        lda #$00
        sta $0489
        sta $048A
; $B621:
        inc $0524
        rts
; --- Hand asm: bank3 $B625 bit table + $B62D routines ($B625-$B802).
; $B625-$B62C bit table (ora $B625,y at $B630); $B62D mini-routine jmp $B5C7; $B639/$B642
; entries (beq from $B672 routine) -> $B690 jmp $B621; $B656 routine jmp $B752; $B672
; routine (beq $B621 byte-encoded) -> $B690; $B69E dec $0566 rts entry; $B6A2 routine
; (D385 word7) -> $B6DD/$B656/$B672 paths, falls through $B752 inc $0569 rts $B75A;
; $B75B (word8) rts $B7A5 via $B7A2; $B7A6 (word9) rts $B7B1/$B7A2; $B7B2 (word12) ->
; $B7F0 rts $B802. Next $B803 FF run.
; $B625-$B62C bit table:
        .byte $01, $02, $04, $08, $10, $20, $40, $80
; $B62D:
        lda $0796
        ora $B625,y
        sta $0796
        jmp $B5C7
hb639:  lda $056B
        cmp #$03
        bcs hb64a
        bcc hb690
hb642:  ldy $056B
        lda $077B,y
        beq hb690
hb64a:  lda $048C
        bne hb690
        lda #$04
        sta $EC
        jmp $B621
; $B656:
        ldy #$0B
        cmp #$FD
        beq hb65e
        ldy #$2D
hb65e:  sty $0566
        lda #$00
        sta $0489
        lda $048A
        clc
        adc #$40
        sta $048A
        jmp $B752
hb672:  lda $074C
        cmp #$04
        .byte $F0, $A8              ; beq $B621
        lda #$C0
        sta $074B
        lda #$40
        sta $049E
        ldx $048B
        lda $A1,x
        cmp #$0F
        beq hb642
        cmp #$0D
        beq hb639
hb690:  lda #$00
        sta $074B
        sta $049E
        inc $0524
        jmp $B621
hb69e:  dec $0566
        rts
; $B6A2:
        lda #$00
        sta $0766
        ldx $048B
        lda $A1,x
        cmp #$0D
        beq hb6ba
        cmp #$0F
        beq hb6ba
        lda $F5
        and #$40
        bne hb672
hb6ba:  lda $0566
        bne hb69e
        inc $0766
        ldx #$F4
        lda $0569
        sta $00
        lda $056A
        sta $01
        ldy #$00
        lda ($00),y
        cmp #$FF
        beq hb672
        cmp #$FD
        bcc hb6dd
        jmp $B656
hb6dd:  asl a
        bcc hb6ed
        asl a
        bcs hb6e7
        ldx #$33
        bcc hb6f2
hb6e7:  lda ($00),y
        ora #$C0
        bne hb6f6
hb6ed:  asl a
        bcc hb6f2
        ldx #$32
hb6f2:  lda ($00),y
        and #$3F
hb6f6:  sta $0306
        lda $0489
        asl a
        asl a
        asl a
        sta $02
        lda $072C
        clc
        adc #$88
        and #$F0
        php
        clc
        adc $02
        sta $02
        lda $072A
        adc #$00
        plp
        adc #$00
        and #$01
        asl a
        asl a
        adc #$20
        sta $03
        lda $02
        lsr a
        lsr a
        lsr a
        adc #$E0
        adc $048A
        sta $0303
        .byte $AD, $03, $00         ; lda $0003
        adc #$00
        sta $0302
        lda #$82
        sta $0304
        stx $0305
        lda #$FF
        sta $0307
        lda #$05
        sta $0301
        lda #$60
        sta $EC
        inc $0489
        lda #$05
        sta $0566
; $B752:
        inc $0569
        bne hb75a
        inc $056A
hb75a:  rts
; $B75B:
        ldx $048B
        lda $A1,x
        ldx #$00
        cmp #$0F
        beq hb776
        cmp #$0D
        beq hb776
        cmp #$18
        bcs hb76f
        inx
hb76f:  lda #$FF
        sta $070C,x
        bne hb7a2
hb776:  lda $07FC
        cmp #$04
        beq hb7a5
        lda #$10
        sta $EB
        ldx $048B
        lda $A1,x
        cmp #$0F
        bne hb7a2
        lda #$00
        sta $0524
        sta $074C
        sta $0525
        sta $DE
        sta $048D
        ldy #$05
hb79c:  sta $05C3,y
        dey
        bpl hb79c
hb7a2:  inc $0524
hb7a5:  rts
; $B7A6:
        lda $0766
        beq hb7a2
        lda $F5
        and #$40
        bne hb7a2
        rts
; $B7B2:
        ldy #$05
        lda #$00
hb7b6:  sta $05C3,y
        dey
        bpl hb7b6
        sta $DE
        sta $048D
        lda $056B
        cmp #$02
        beq hb7cc
        cmp #$05
        bne hb7f0
hb7cc:  ldx $048B
        lda $A1,x
        cmp #$19
        bcc hb7f0
        cmp #$1D
        bcs hb7f0
        lda $051C,x
        cmp #$67
        bcs hb7f0
        lda #$03
        sta $A1,x
        sta $81,x
        lda #$80
        sta $AF,x
        asl a
        sta $057E,x
        sta $71,x
hb7f0:  lda #$08
        sta $EE
        lda #$00
        sta $074C
        sta $0525
        sta $0524
        sta $0567
        rts
; --- Hand asm: bank3 $B803 FF padding ($B803-$BF6F).
        .res $76D, $FF
; --- Hand asm: bank3 $BF70 reset tail ($BF70-$BFFF) [identical to bank1/bank2 tails].
; $BF70 reset entry (RESET vector):
        sei
        cld
        ldx #$00
        stx $2000
        inx
hbf78:  lda $2002
        bpl hbf78
        dex
        beq hbf78
        txs
        stx $8000
        stx $A000
        stx $C000
        stx $E000
        lda #$0F
        jsr $BF9D
        jsr $BFB1
        lda #$07
        jsr $BFCC
        jmp $C000
; $BF9D:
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
; $BFB1:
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
; $BFC5:
        lda #$00
        beq hbfcc
        lda $0769
hbfcc:  sta $E000
        lsr a
        sta $E000
        lsr a
        sta $E000
        lsr a
        sta $E000
        lsr a
        sta $E000
        rts
        .res $1A, $FF
        .word $C07B, $BF70, $FFF0

