; --- Hand asm: bank2 $8000 data + $80EE routine ($8000-$8132).
        .byte $62, $8C, $7A, $8C, $8E, $8C, $A2, $8C, $BC, $8C, $CE, $8C, $00, $00, $0F, $30
        .byte $12, $16, $0F, $36, $16, $07, $0F, $00, $10, $30, $0F, $23, $03, $0F, $0F, $30
        .byte $12, $16, $0F, $37, $27, $06, $0F, $27, $16, $0F, $0F, $30, $10, $00, $22, $30
        .byte $12, $16, $22, $29, $17, $09, $22, $30, $36, $27, $22, $30, $10, $00, $21, $30
        .byte $12, $16, $21, $30, $00, $0F, $21, $29, $19, $09, $21, $30, $10, $00, $0F, $30
        .byte $12, $16, $0F, $17, $07, $08, $0F, $29, $19, $09, $0F, $30, $10, $00, $21, $30
        .byte $12, $16, $21, $37, $18, $0F, $21, $29, $1C, $0C, $21, $30, $10, $00, $03, $30
        .byte $12, $16, $03, $19, $09, $0F, $03, $27, $16, $0F, $03, $30, $00, $0F, $21, $30
        .byte $12, $16, $21, $37, $18, $0F, $21, $30, $11, $01, $21, $30, $10, $00, $0F, $30
        .byte $12, $16, $0F, $12, $01, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $0F, $16, $30, $FF, $0F, $2C, $30, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $07, $16, $30, $FF, $0C, $2C, $30, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $0F, $1C, $2C, $FF, $0F, $15, $25, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $0F, $2A, $30, $FF, $0F, $16, $26, $FF, $01
        .byte $21, $11, $FF, $16, $27, $30, $FF, $0F, $0F, $0F, $FF, $0F, $0F, $0F
; $80EE:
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
        bne x8103
        txa
        clc
        adc #$0F
        tax
x8103:
        txa
        jsr $D385
; $8107 inline dispatch table:
        .byte $8F, $93, $F3, $81, $F3, $81, $F3, $81, $01, $82, $01, $82, $01, $82, $01, $82
        .byte $01, $82, $01, $82, $01, $82, $01, $82, $17, $82, $1D, $82, $1D, $82, $1D, $82
        .byte $8A, $82, $65, $82, $D5, $82, $BA, $82, $8A
        jsr $D385
; --- Hand asm: bank2 $8133 data + $81A6 routine ($8133-$81F2).
        .byte $F9, $82, $EE, $82, $F2, $82, $C8, $82, $13, $83, $C1, $82, $40, $83, $40, $83
        .byte $31, $83, $52, $83, $58, $83, $58, $83, $58, $83, $58, $83, $58, $83, $58, $83
        .byte $42, $42, $54, $52, $42, $42, $55, $53, $53, $40, $40, $8D, $90, $40, $40, $8D
        .byte $8C, $90, $40, $40, $40, $80, $40, $40, $40, $89, $89, $40, $40, $40, $87, $40
        .byte $40, $40, $91, $91, $40, $40, $40, $8A, $40, $40, $40, $8F, $8F, $51, $51, $54
        .byte $52, $51, $51, $55, $53, $53, $40, $40, $40, $C9, $40, $40, $8B, $8B, $C9, $40
        .byte $40, $54, $52, $40, $40, $55, $53, $53, $53, $5C, $65, $6E, $77, $80, $89, $92
        .byte $AE, $0C, $01
; $81A6:
        lda $819B,x
        sta $0C
        lda #$81
        sta $0D
        ldy #$08
        lda ($0C),y
        sta $010D
        rts
; $81B7 data:
        .byte $40, $40, $8C, $8D, $8C, $8D, $C0, $C1, $8D, $8E, $61, $61, $40, $40, $81, $81
        .byte $82, $82, $50, $50, $8B, $8B, $51, $51, $61, $61, $4C, $4B, $86, $85, $40, $40
        .byte $52, $53, $53, $55, $4D, $5D, $54, $54, $61, $61, $60, $60, $81, $81, $82, $82
        .byte $40, $40, $8B, $8B, $51, $51, $61, $61, $52, $53, $59, $5A
; --- Hand asm: bank2 $81F3 routines ($81F3-$8264).
; $81F3:
        jsr $8201
        lda $00
        sta $0112
        jsr $DF4C
        jmp $8204
; $8201:
        jsr $8247
x8204:
        lda $0731
        and #$0F
        tax
        jsr $C944
x820d:
        lda $0112
        jsr $DEE7
        dex
        bpl x820d
        rts
; $8217:
        jsr $8247
        jmp $8234
; $821D:
        jsr $8247
        jsr $C944
        lda $0112
        jsr $DF56
        sta $0730
        dec $0731
        lda $00
        sta $0112
x8234:
        lda $0731
        and #$0F
        tax
        jsr $C944
b823f:
        lda $0112
        jsr $DF56
        dex
        bpl b823f
        rts
; $8247:
        txa
        asl a
        tax
        ldy #$01
        lda ($D4),y
        asl a
        lda $81D5,x
        bcs x8257
        lda $81B7,x
x8257:
        sta $0112
        lda $81D6,x
        bcs x8262
        lda $81B8,x
x8262:
        sta $00
        rts
; --- Hand asm: bank2 $8265 routines ($8265-$838E) [byte-identical to bank1 slice; labels y-prefixed].
        jsr $C947
        lda $0730
        and #$0F
        ora #$90
        sta $0730
        tay
        lda $0731
        and #$0F
        tax
y8279:
        lda #$47
        sta ($0E),y
        tya
        sec
        sbc #$10
        tay
        dex
        bne y8279
        lda #$46
        sta ($0E),y
        rts
; $828B:
        lda $0730
        and #$0F
        ora #$A0
        sta $0730
        lda #$80
        sta $0112
y8299:
        lda $0731
        and #$0F
        tax
        jsr $C944
y82a2:
        lda $0112
        jsr $DEE7
        dex
        bpl y82a2
        lda #$89
        sta $0112
        jsr $DF4C
        and #$F0
        cmp #$D0
        bcc y8299
        rts
; $82B6:
        lda $010A
        sta $0757
        rts
; $82BA:
        lda $010A
        sta $0758
        rts
; $82BE:
        jsr $C944
        lda #$5B
        jsr $DF56
        lda #$5C
        sta ($0E),y
        rts
; $82C9:
        jsr $C947
        lda $0730
        and #$0F
        ora #$90
        tay
        lda #$49
        sta ($0E),y
        tya
        sec
        sbc #$10
        tay
        lda #$48
        sta ($0E),y
        rts
; $82E9:
        ldx #$00
        beq y82fb
        ldx #$01
        bne y82fb
        .byte $C6, $C7, $C5, $A2, $02
y82fb:
        jsr $C944
        lda $82F6,x
        sta ($0E),y
y8303:
        rts
        .byte $56, $57, $57, $58, $FF, $59, $40, $40, $59, $FF, $5A, $40, $40, $5A, $FF
; $8313:
        ldx #$00
y8315:
        jsr $C944
y8318:
        lda $8304,x
        cmp #$FF
        beq y8326
        jsr $DEE7
        inx
        jmp $8318
y8326:
        cpx #$0E
        beq y8303
        jsr $DF4C
        inx
        jmp $8315
; $8332:
        jsr $C944
y8334:
        lda #$40
        jsr $DF56
        and #$F0
        cmp #$D0
        bcc y8334
        rts
; $8342:
        jsr $C944
        ldx #$01
        lda #$4E
        bne y834b
y8349:
        lda #$4F
y834b:
        sta ($0E),y
        iny
        dex
        bpl y8349
        rts
; $8354:
        ldx #$00
        beq y835c
        .byte $C3, $C4
        ldx #$01
y835c:
        jsr $C944
        lda #$C2
        sta ($0E),y
        iny
        lda $8356,x
        sta ($0E),y
        rts
; $836C:
        lda $0706
        cmp #$02
        bne y838e
        lda $73
        cmp #$64
        bne y8387
        lda $74
        cmp #$2D
        bne y8387
        lda #$0B
        sta $0725
        inc $01
        inc $01
        jmp $DF79
y8387:
        lda $0563
        cmp #$0F
        .byte $F0, $01
y838e:
        rts
; --- Hand asm: bank2 $838F routines + $8395/$8409 tables ($838F-$84FF) [mirror of bank1 slice; sole diff jsr $93BA @ $83E1; labels y-prefixed].
        jsr $83A1
        jmp $DF79
        .byte $0A, $00, $00, $82, $6C, $6C, $00, $00, $82, $6C, $6C, $FF
; $83A1:
        jsr $DF01
        lda #$00
        sta $7D
        ldy #$0B
y83aa:
        lda $8395,y
        sta $0301,y
        dey
        bpl y83aa
        lda $79
        sta $0302
        sta $0307
        lda $7A
        sta $0303
        clc
        adc #$01
        sta $0308
        lda $76
        sta $00
        lda $75
        sta $01
        rts
; $83CF:
        lda $00
        cmp #$40
        bcs y8404
        lda $01
        sec
        sbc #$1E
        sta $04
        cmp #$4B
        bcs y8404
        jsr $93BA
        inc $00
        lda #$00
        sta $03
        ldx #$03
y83eb:
        lda ($0E),y
        and #$0F
        sta $02
        lda ($0E),y
        lsr a
        lsr a
        lsr a
        lsr a
        sec
        adc $03
        sta $03
        cmp $00
        bcs y8408
        iny
        jmp $83EB
y8404:
        lda #$0C
        sta $02
y8408:
        rts
; $8409 table ($8409-$84E6):
        .byte $5D, $5E, $62, $63, $67, $68, $6F, $70, $74, $75, $79, $7A, $7B, $7C, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $38, $39, $3A, $3B, $FD, $FD, $FD, $FD, $FF, $FF
        .byte $FF, $FF, $53, $53, $54, $54, $3C, $3D, $F4, $F4, $3D, $3D, $F4, $F4, $3C, $3D
        .byte $F4, $3E, $3D, $3D, $3F, $F4, $6E, $6E, $6F, $6F, $44, $45, $46, $47, $33, $45
        .byte $34, $47, $F4, $7C, $F4, $7C, $28, $2C, $29, $2C, $2A, $2C, $2B, $2C, $7F, $FE
        .byte $7F, $FE, $2C, $2D, $2E, $2F, $A1, $9F, $A2, $A0, $9D, $9E, $9F, $A0, $A1, $A3
        .byte $A2, $A4, $9D, $A3, $9E, $A4, $88, $89, $8A, $8B, $8A, $8B, $8A, $8B, $8A, $8B
        .byte $8C, $8D, $A7, $A8, $A9, $AA, $A8, $A8, $AA, $AA, $40, $40, $42, $42, $40, $41
        .byte $42, $43, $7D, $F4, $7D, $F4, $87, $F4, $87, $F4, $87, $6D, $87, $6F, $92, $93
        .byte $92, $93, $68, $69, $68, $69, $98, $99, $98, $99, $4E, $4F, $F4, $F4, $4E, $4F
        .byte $4E, $4F, $4C, $4D, $4C, $4D, $78, $79, $78, $79, $A5, $A5, $A6, $A6, $8E, $8F
        .byte $90, $91, $98, $99, $98, $99, $98, $99, $98, $99, $FE, $FE, $FE, $FE, $F4, $F4
        .byte $F4, $35, $9A, $9B, $9A, $9B, $50, $51, $52, $53, $50, $54, $52, $55, $7A, $7F
        .byte $7C, $81, $36, $36, $37, $37, $48, $49, $4A, $4B, $99, $99, $99, $99
        .res $19, $FF
; --- Hand asm: bank2 $8500 pointers + $850D tail + $851A table ($8500-$85A0).
        .byte $17, $84, $17, $84, $9F, $84, $60, $93, $46, $90, $4C, $A6, $48
; $850D:
        and #$C0
        clc
        rol a
        rol a
        rol a
        tay
        dey
        pla
        cmp $938C,y
        rts
; $851A table ($851A-$85A0):
        .byte $00, $00, $00, $00, $61, $60, $80, $87, $91, $80, $8D, $80, $8D, $84, $8F, $84
        .byte $8F, $84, $8F, $84, $8F, $0B, $8F, $8A, $8F, $7E, $8E, $62, $8E, $B4, $8E, $2E
        .byte $8E, $9B, $8F, $96, $8E, $62, $8E, $D8, $8C, $7E, $8E, $96, $8E, $D8, $8C, $7E
        .byte $8E, $62, $8E, $62, $8E, $A6, $8F, $0B, $8F, $BF, $8E, $BF, $8E, $BF, $8E, $D8
        .byte $8C, $D8, $8C, $D8, $8C, $D8, $8C, $D8, $8C, $D8, $8C, $B5, $8D, $F4, $8C, $F4
        .byte $8C, $F4, $8C, $F4, $8C, $A0, $8D, $0E, $8D, $0E, $8D, $0E, $8D, $0E, $8D, $D8
        .byte $8C, $F7, $8D, $04, $90, $F9, $8F, $30, $8D, $30, $8D, $30, $8D, $30, $8D, $DC
        .byte $8D, $52, $8D, $52, $8D, $52, $8D, $52, $8D, $27, $8F, $71, $8F, $71, $8F, $BA
        .byte $8F, $BA, $8F, $BA, $8F, $19, $90
; --- Hand asm: bank2 $85A1 extra-record pointer table ($85A1-$861E).
; 63 words $7000-$71xx (one embedded $8CF4 at $85CB), parallel to bank1 $85A1.
        .byte $F6, $70, $10, $71, $5E, $71, $68, $71, $72, $71, $7C, $71, $02, $71, $00, $70
        .byte $28, $71, $32, $71, $FD, $71, $38, $71, $50, $71, $48, $71, $42, $71, $00, $70
        .byte $A6, $71, $9C, $71, $54, $71, $C8, $71, $AC, $71, $F4, $8C, $20, $70, $8E, $71
        .byte $CE, $71, $DC, $71, $EA, $71, $00, $70, $00, $70, $02, $70, $50, $70, $50, $70
        .byte $50, $70, $88, $70, $20, $70, $60, $70, $60, $70, $60, $70, $94, $70, $2E, $70
        .byte $76, $70, $76, $70, $76, $70, $00, $70, $9E, $70, $8A, $71, $00, $70, $A2, $70
        .byte $A2, $70, $A2, $70, $A2, $70, $D8, $70, $BA, $70, $BA, $70, $BA, $70, $BA, $70
        .byte $BA, $70, $F7, $71, $F7, $71, $DC, $70, $DC, $70, $FE, $70, $FA, $71
; --- Hand asm: bank2 $861F data blob + $879B routine ($861F-$87D3).
        .byte $3A, $5B, $4C, $51, $54, $60, $5D, $64, $24, $26, $38, $34, $30, $47, $4E, $4E
        .byte $4E, $4B, $4B, $4D, $4D, $51, $5B, $40, $38, $2C, $63, $44, $5B, $63, $53, $56
        .byte $63, $00, $00, $00, $00, $00, $00, $00, $A8, $B4, $80, $80, $00, $BC, $00, $A1
        .byte $00, $00, $00, $E3, $BC, $00, $C9, $00, $00, $00, $00, $00, $00, $00, $00, $0A
        .byte $36, $15, $11, $13, $18, $23, $25, $09, $0A, $3F, $18, $5B, $19, $1F, $31, $79
        .byte $02, $44, $06, $4A, $1A, $04, $35, $22, $30, $39, $0D, $04, $1B, $03, $08, $08
        .byte $00, $00, $00, $00, $00, $00, $00, $34, $07, $00, $00, $00, $57, $00, $43, $00
        .byte $3D, $00, $62, $3E, $2D, $04, $00, $00, $00, $00, $00, $00, $00, $00, $66, $6C
        .byte $02, $03, $04, $05, $00, $01, $06, $17, $07, $08, $C8, $09, $0B, $0D, $CE, $10
        .byte $D0, $13, $D4, $73, $7D, $61, $F9, $B9, $6E, $6D, $7E, $BE, $19, $18, $1A, $00
        .byte $00, $00, $00, $00, $00, $00, $28, $29, $2A, $2B, $00, $CE, $00, $D1, $00, $12
        .byte $00, $D7, $23, $24, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $40
        .byte $40, $40, $40, $40, $40, $40, $40, $00, $00, $00, $00, $00, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $40, $40, $40, $00, $00
        .byte $00, $00, $00, $00, $00, $41, $00, $00, $00, $0A, $0A, $0A, $0A, $0A, $0A, $0A
        .byte $0A, $0E, $12, $16, $00, $00, $00, $00, $00, $00, $00, $00, $FC, $FC, $FC, $FC
        .byte $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC
        .byte $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FF, $FF, $FC, $FC, $FF, $FF, $FD
        .byte $FC, $FF, $FF, $28, $27, $FF, $FF, $FC, $FC, $FF, $FF, $30, $2F, $FF, $FF, $FD
        .byte $FC, $FF, $FF, $38, $37, $FF, $FF, $FD, $FC, $FF, $FF, $40, $FC, $FF, $FF, $FD
        .byte $FC, $FF, $FF, $48, $47, $FF, $FF, $FD, $FC, $FF, $FF, $50, $4F, $FF, $FF, $FD
        .byte $FC, $FF, $FF, $FC, $FC, $FF, $FF, $FC, $FC, $FF, $FF, $FC, $FC, $FF, $FF, $FC
        .byte $FC, $FF, $FF, $FC, $FC, $FF, $FF, $FC, $FC, $FF, $FF, $FC, $FC, $FF, $FF, $FC
        .byte $0A, $7D, $08, $7F, $00, $00, $A6, $7D, $04, $05, $FF, $03
; $879B:
        ldx #$03
        lda $0706
        cmp #$02
        bne g87a8
        ldx #$01
g87a8:
        lda $8797,x
        cmp #$FF
        beq g87cb
        tay
        lda $0785,y
        beq g87cb
        lda $078D,y
        beq g87cb
        txa
        asl a
        tay
        lda $878F,y
        sta $0E
        lda $8790,y
        sta $0F
        ldy #$00
        lda #$0B
        sta ($0E),y
g87cb:
        cpx #$03
        beq g87d2
        dex
        bpl g87a8
g87d2:
        rts
; --- Hand asm: bank2 $87D3 FF padding ($87D3-$889F).
        .res $CD, $FF
.incbin "build/rom.nes", $88B0, $3760

