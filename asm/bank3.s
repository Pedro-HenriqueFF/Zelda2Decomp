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
.incbin "build/rom.nes", $C6B2, $395E

