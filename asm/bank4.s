; --- Hand asm: bank4 $8000 data + $80EE/$812F $D385 dispatchers + $816A routine ($8000-$817A).
        .byte $1F, $86, $FC, $A0, $63, $A1, $E5, $82, $E5, $82, $E5, $82, $E5, $82, $22, $30
        .byte $12, $16, $22, $0F, $10, $30, $22, $27, $17, $0F, $22, $30, $10, $0F, $0F, $30
        .byte $12, $16, $0F, $00, $10, $30, $0F, $00, $16, $30, $0F, $3C, $1C, $0C, $0F, $30
        .byte $12, $16, $0F, $0C, $1C, $3C, $0F, $0C, $16, $30, $0F, $37, $27, $07, $0F, $30
        .byte $12, $16, $0F, $09, $29, $39, $0F, $09, $16, $30, $0F, $26, $16, $06, $0F, $30
        .byte $12, $16, $0F, $06, $16, $26, $0F, $06, $16, $30, $0F, $34, $24, $04, $0F, $30
        .byte $12, $16, $0F, $07, $27, $37, $0F, $07, $16, $30, $0F, $22, $12, $02, $0F, $30
        .byte $12, $16, $0F, $00, $10, $30, $0F, $00, $16, $30, $0F, $3C, $1C, $0C, $21, $30
        .byte $12, $16, $21, $37, $18, $0F, $21, $30, $11, $01, $21, $30, $1C, $0C, $0F, $30
        .byte $12, $16, $0F, $12, $01, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $06, $16, $30, $FF, $02, $21, $30, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $07, $16, $36, $FF, $00, $10, $30, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $06, $16, $30, $FF, $0C, $1C, $3C, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $0F, $1C, $2C, $FF, $0F, $15, $25, $FF, $01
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
        bne i8103
        txa
        clc
        adc #$0F
        tax
i8103:
        txa
        jsr $D385
; $8107-$812E $D385 table1:
        .byte $99, $81, $99, $81, $99, $81, $99, $81, $99, $81, $9F, $81, $9F, $81, $9F, $81
        .byte $9F, $81, $9F, $81, $C0, $81, $C6, $81, $C6, $81, $C6, $81, $B6, $82, $0E, $82
        .byte $0E, $82, $0E, $82, $0E, $82, $3E, $82
; $812F:
        txa
        jsr $D385
; $8133-$8152 $D385 table2:
        .byte $59, $82, $61, $82, $5D, $82, $97, $82, $97, $82, $45, $82, $45, $82, $CF, $82
        .byte $D5, $82, $6D, $82, $D5, $82, $D5, $82, $D5, $82, $D5, $82, $D5, $82, $D5, $82
; $8153-$8169 data:
        .byte $42, $42, $4B, $4B, $42, $42, $4B, $4B, $4B, $40, $40, $4B, $85, $40, $40, $4B
        .byte $4B, $85, $53, $5C, $AE, $0C, $01
; $816A:
        lda $8165,x
        sta $0C
        lda #$81
        sta $0D
        ldy #$08
        lda ($0C),y
        sta $010D
        rts
; --- Hand asm: bank4 $817B data + $8199 entries + $81F0 selector + $820E routine ($817B-$823D).
; $817B-$8198 $81F0 carry-clear table (lda $817B,x/$817C,x; 15 pairs):
        .byte $40, $40, $4B, $4B, $4C, $4C, $D1, $D1, $4E, $4E, $48, $4D, $4B, $4B, $CF, $D0
        .byte $4C, $4C, $47, $47, $4C, $4C, $43, $44, $40, $40, $40, $40, $40, $40
; $8199 (also $81F0 carry-set table base lda $8199,x/$819A,x; overlaps code below):
        jsr $81F0
        jmp $81AD
; $819F:
        jsr $81F0
        jsr $81AD
        lda $00
        sta $0112
        jsr $DF4C
; $81AD:
        lda $0731
        and #$0F
        tax
        jsr $C944
i81b6:
        lda $0112
        jsr $DEE7
        dex
        bpl i81b6
        rts
; $81C0:
        jsr $81F0
        jmp $81DD
; $81C6:
        jsr $81F0
        jsr $C944
        lda $0112
        jsr $DF56
        sta $0730
        dec $0731
        lda $00
        sta $0112
; $81DD:
        lda $0731
        and #$0F
        tax
        jsr $C944
i81e6:
        lda $0112
        jsr $DF56
        dex
        bpl i81e6
        rts
; $81F0:
        txa
        asl a
        tax
        ldy #$01
        lda ($D4),y
        asl a
        lda $8199,x
        bcs i8200
        lda $817B,x
i8200:
        sta $0112
        lda $819A,x
        bcs i820b
        lda $817C,x
i820b:
        sta $00
        rts
; $820E:
        lda $0730
        and #$0F
        ora #$B0
        sta $0730
        lda #$83
        sta $0112
i821d:
        lda $0731
        and #$0F
        tax
        jsr $C944
i8226:
        lda $0112
        jsr $DEE7
        dex
        bpl i8226
        lda #$84
        sta $0112
        jsr $DF4C
        and #$F0
        cmp #$D0
        bcc i821d
        rts
; --- Hand asm: bank4 $823E routines + $8259/$82CF clusters + $827E data + $8297 loop ($823E-$82E4).
; $823E:
        lda $010A
        sta $0757
        rts
; $8245:
        lda $010A
        sta $0758
        rts
; $824C:
        jsr $C944
        lda #$40
        jsr $DF56
        lda #$40
        sta ($0E),y
        rts
; $8259:
        ldx #$00
        beq i826f
; $825D:
        ldx #$01
        bne i826f
; $8261:
        ldx #$02
        bne i826f
; $8265-$826C data (lda $8265,x/$8269,x at $8272/$8278):
        .byte $80, $45, $46, $49, $81, $42, $42, $4A
; $826D:
        ldx #$03
i826f:
        jsr $C944
        lda $8265,x
        jsr $DF56
        lda $8269,x
        sta ($0E),y
i827d:
        rts
; $827E-$8296 data (lda $827E,x at $829C):
        .byte $42, $C5, $CA, $42, $FF, $42, $C6, $CB, $42, $FF, $42, $C7, $CC, $42, $FF, $C0
        .byte $C8, $CD, $C0, $FF, $C1, $C9, $CE, $C1, $FF
; $8297:
        ldx #$00
        jsr $C944
i829c:
        lda $827E,x
        cmp #$FF
        beq i82aa
        sta ($0E),y
        iny
        inx
        jmp $829C
i82aa:
        cpx #$18
        beq i827d
        jsr $DF4C
        tay
        inx
        jmp $829C
; $82B6:
i82b6:
        lda $0731
        and #$0F
        tax
        jsr $C944
i82bf:
        lda #$40
        jsr $DEE7
        dex
        bpl i82bf
        jsr $DF4C
        cmp #$D0
        bcc i82b6
        rts
; $82CF:
        ldx #$00
        beq i82d7
; $82D3-$82D4 data (lda $82D3,x at $82DF):
        .byte $C3, $C4
; $82D5:
        ldx #$01
i82d7:
        jsr $C944
        lda #$C2
        sta ($0E),y
        iny
        lda $82D3,x
        sta ($0E),y
        rts
; --- Hand asm: bank4 $82E5 blob records ($82E5-$83DB).
; Records $82E5/$831B; next $83DC.
        .byte $36, $60, $90, $00, $32, $07, $A4, $21, $50, $08, $92, $77, $02, $20, $60, $09
        .byte $80, $41, $01, $74, $23, $C6, $02, $7F, $90, $7F, $22, $C6, $24, $C6, $24, $C6
        .byte $24, $C6, $02, $74, $90, $74, $A2, $24, $D3, $0D, $D2, $0E, $80, $F1, $F0, $50
        .byte $D2, $0E, $80, $7F, $A0, $2F, $22, $60, $0E, $08, $E1, $00, $D0, $08, $20, $8F
        .byte $23, $C8, $29, $C8, $D4, $0E, $84, $05, $E3, $00, $D0, $08, $A3, $49, $92, $45
        .byte $41, $03, $D8, $0E, $90, $09, $80, $21, $F4, $F4, $F4, $F4, $F0, $F0, $F1, $F1
        .byte $68, $69, $69, $68, $8E, $8F, $90, $91, $A5, $A5, $A6, $A6, $38, $39, $3A, $3B
        .byte $34, $35, $36, $37, $64, $65, $65, $64, $68, $7C, $69, $7C, $40, $41, $42, $43
        .byte $48, $49, $4A, $4B, $64, $65, $65, $64, $BA, $BB, $BC, $BD, $7D, $69, $7D, $68
        .byte $92, $93, $92, $93, $6A, $6C, $6B, $6D, $6C, $6E, $6D, $6F, $30, $31, $30, $31
        .byte $98, $99, $98, $99, $FE, $FE, $FE, $FE, $63, $63, $63, $63, $88, $A8, $8C, $AA
        .byte $A8, $A8, $AA, $AA, $B3, $B4, $B5, $B6, $B5, $B6, $B7, $B8, $B7, $B8, $F4, $F4
        .byte $88, $A8, $8A, $70, $72, $A8, $73, $77, $A8, $76, $77, $77, $A8, $A8, $77, $7A
        .byte $A8, $A8, $77, $77, $8A, $71, $8C, $AA, $74, $78, $75, $AA, $79, $79, $AA, $AA
        .byte $79, $7B, $AA, $AA, $77, $77, $AA, $AA, $84, $84, $86, $86, $84, $85, $86, $87
        .byte $5C, $5D, $5E, $5F, $4B, $85, $D1
; --- Hand asm: bank4 $83DC FF padding ($83DC-$846F).
        .res $94, $FF
; --- Hand asm: bank4 $8470 palette table + $8500 words + $850C routine ($8470-$851D).
; $8470-$84FF data (lda $8470,y at bank7 $CE3E copy loop, 16-byte entries):
        .byte $22, $30, $12, $16, $22, $0F, $10, $30, $22, $27, $17, $0F, $22, $30, $10, $00
        .byte $22, $30, $12, $16, $22, $0F, $1C, $3C, $22, $27, $17, $0F, $22, $30, $10, $00
        .byte $22, $30, $12, $16, $22, $0F, $06, $26, $22, $27, $17, $0F, $22, $30, $10, $00
        .byte $22, $30, $12, $16, $22, $0F, $03, $23, $22, $27, $17, $0F, $22, $30, $10, $00
        .byte $22, $30, $12, $16, $22, $0F, $0A, $2A, $22, $27, $17, $0F, $22, $30, $10, $00
        .byte $22, $30, $12, $16, $22, $0F, $05, $25, $22, $27, $17, $0F, $22, $30, $10, $00
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $00, $10, $30, $FF, $0C, $1C, $3C
        .byte $FF, $0F, $06, $26, $FF, $00, $10, $30, $FF, $0F, $0A, $2A, $FF, $00, $10, $30
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
; $8500-$850B data (pointer words $833D,$833D,$8379,$8391,$FFFF,$FFFF; lda $8500,y at bank7 $DFE4/$FEE1):
        .byte $3D, $83, $3D, $83, $79, $83, $91, $83, $FF, $FF, $FF, $FF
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
        cmp $83D9,y
        rts
; $851A-$851D padding:
        .byte $00, $00, $00, $00
; --- Hand asm: bank4 $851E tables records ($851E-$861E).
; Records ; next $861F.
        .byte $4C, $4E, $83, $00, $00, $E5, $82, $06, $8D, $73, $8C, $DE, $86, $A4, $86, $39
        .byte $86, $5D, $86, $BE, $8C, $7B, $8E, $53, $8D, $25, $8D, $CE, $8D, $39, $86, $1B
        .byte $83, $E5, $82, $06, $8D, $44, $8E, $8D, $8D, $39, $86, $BE, $8C, $84, $8E, $79
        .byte $8D, $BE, $8C, $DE, $86, $BE, $8C, $30, $8E, $AA, $8D, $5D, $86, $73, $8C, $CE
        .byte $8D, $96, $8E, $CE, $8D, $52, $8E, $39, $86, $1B, $83, $E5, $82, $CE, $8D, $46
        .byte $8D, $53, $8D, $F2, $8D, $06, $8D, $1B, $83, $06, $8D, $79, $8D, $A4, $86, $73
        .byte $8C, $86, $8C, $5D, $86, $86, $86, $10, $8E, $FB, $86, $F2, $8D, $DE, $86, $25
        .byte $8D, $86, $8C, $44, $8E, $F0, $8C, $5D, $86, $25, $8D, $DE, $86, $25, $8D, $8D
        .byte $8E, $25, $8D, $00, $70, $01, $70, $E5, $71, $0F, $70, $18, $70, $1D, $70, $24
        .byte $70, $29, $70, $32, $70, $F0, $71, $37, $70, $40, $70, $47, $70, $BC, $71, $DD
        .byte $71, $4C, $70, $53, $70, $5C, $70, $CB, $71, $69, $70, $70, $70, $EA, $70, $79
        .byte $70, $80, $70, $87, $70, $92, $70, $99, $70, $AC, $70, $06, $70, $B9, $70, $E0
        .byte $71, $D5, $70, $DC, $70, $E3, $70, $C1, $71, $00, $70, $ED, $70, $FA, $70, $01
        .byte $71, $06, $71, $0D, $71, $C6, $71, $14, $71, $D8, $71, $1F, $71, $C6, $70, $26
        .byte $71, $AC, $70, $31, $71, $3E, $71, $47, $71, $50, $71, $57, $71, $5E, $71, $69
        .byte $71, $70, $71, $7B, $71, $7E, $71, $89, $71, $94, $71, $A1, $71, $AA, $71, $B1
        .byte $71
; --- Hand asm: bank4 $861F records records ($861F-$870D).
; Records $8639/$865D/$8686/$86A4/$86DE/$86FB; next $870E.
        .byte $1A, $60, $0F, $08, $D6, $08, $A2, $45, $84, $C1, $D4, $0E, $D4, $08, $E3, $00
        .byte $A8, $77, $94, $73, $50, $21, $30, $09, $D2, $0C, $24, $60, $0E, $08, $D2, $08
        .byte $43, $00, $44, $00, $44, $00, $D3, $0E, $81, $05, $D7, $08, $43, $00, $44, $00
        .byte $44, $00, $D5, $0E, $D8, $08, $43, $00, $44, $00, $44, $00, $D3, $0E, $29, $60
        .byte $0E, $08, $D2, $08, $D6, $0B, $D4, $08, $D4, $0E, $82, $05, $D2, $08, $D4, $0B
        .byte $D4, $08, $27, $C8, $61, $77, $A1, $25, $82, $F1, $F0, $50, $50, $0F, $0C, $25
        .byte $C8, $D6, $0C, $D6, $08, $D6, $0E, $1E, $60, $00, $08, $8C, $C2, $60, $09, $86
        .byte $C2, $60, $09, $86, $C2, $60, $09, $DC, $0E, $03, $F1, $F0, $50, $B0, $71, $D5
        .byte $00, $8A, $C2, $60, $09, $3A, $60, $0E, $08, $D2, $08, $42, $00, $22, $C8, $42
        .byte $00, $22, $C8, $42, $00, $22, $C8, $42, $00, $22, $C8, $42, $00, $22, $C8, $42
        .byte $00, $22, $C8, $42, $00, $D4, $0E, $07, $F1, $F0, $50, $B0, $71, $D7, $08, $42
        .byte $00, $22, $C8, $42, $00, $22, $C8, $42, $00, $22, $C8, $42, $00, $D2, $0E, $1D
        .byte $60, $0F, $08, $D2, $08, $A0, $21, $50, $9F, $70, $9F, $91, $0F, $08, $E1, $00
        .byte $72, $91, $7E, $9F, $52, $9D, $5E, $93, $70, $95, $DE, $0E, $13, $60, $08, $08
        .byte $E2, $00, $8A, $C2, $60, $09, $D6, $0F, $D6, $08, $90, $71, $80, $0F, $08
; --- Hand asm: bank4 $870E FF padding ($870E-$871A).
        .res $D, $FF
; --- Hand asm: bank4 $871B stream records ($871B-$8816).
; Records ; next $8817.
        .byte $FC, $12, $00, $FC, $FC, $1E, $00, $08, $07, $00, $00, $FC, $FC, $00, $00, $10
        .byte $0F, $00, $02, $14, $13, $00, $00, $18, $17, $2B, $00, $1C, $1B, $2C, $04, $20
        .byte $FC, $00, $00, $24, $23, $00, $00, $28, $27, $00, $1A, $FC, $FC, $00, $1E, $30
        .byte $2F, $00, $00, $34, $33, $00, $00, $FC, $FC, $4E, $00, $FC, $FC, $5A, $00, $40
        .byte $3F, $00, $00, $44, $43, $00, $00, $48, $47, $00, $00, $4C, $4B, $62, $3A, $FC
        .byte $FC, $00, $00, $54, $53, $00, $00, $58, $57, $64, $3C, $FC, $FC, $00, $00, $60
        .byte $5F, $74, $4E, $FC, $FC, $00, $5A, $68, $67, $00, $00, $6C, $6B, $7C, $00, $70
        .byte $6F, $00, $00, $FC, $FC, $00, $62, $78, $77, $00, $00, $FC, $FC, $00, $6E, $80
        .byte $7F, $00, $00, $84, $83, $00, $00, $88, $87, $00, $00, $FC, $FC, $90, $00, $FC
        .byte $FC, $00, $8E, $94, $93, $00, $00, $98, $97, $00, $00, $9C, $9B, $B2, $00, $FC
        .byte $FC, $BA, $00, $A4, $A3, $00, $00, $FC, $FC, $C2, $00, $AC, $AB, $00, $00, $B0
        .byte $AF, $00, $9F, $B4, $B3, $00, $00, $FC, $FC, $D7, $A0, $BC, $BB, $DA, $00, $C0
        .byte $BF, $00, $A8, $C4, $C3, $00, $00, $C8, $C7, $00, $00, $CC, $CB, $EB, $00, $FC
        .byte $FC, $00, $00, $D4, $D3, $00, $BA, $FC, $FC, $F3, $BE, $DC, $DB, $00, $00, $E0
        .byte $DF, $00, $00, $E4, $E3, $FB, $00, $E8, $E7, $00, $CF, $FC, $FC, $00, $00, $F0
        .byte $EF, $00, $DA, $FC, $FC, $00, $00, $F8, $F7, $00, $E6, $FC
; --- Hand asm: bank4 $8817 FF padding ($8817-$889F).
        .res $89, $FF
; --- Hand asm: bank4 $88A0 stream records ($88A0-$899F).
; Records ; next $89A0.
        .byte $01, $05, $72, $8C, $17, $CC, $09, $7A, $04, $76, $4C, $7E, $4C, $78, $DE, $09
        .byte $74, $0C, $10, $9F, $23, $C4, $45, $C4, $05, $0F, $0B, $00, $CB, $07, $0F, $0B
        .byte $13, $86, $00, $CB, $05, $15, $5F, $10, $DF, $09, $18, $06, $7A, $04, $19, $5F
        .byte $45, $C0, $05, $76, $58, $78, $9E, $09, $18, $06, $12, $4E, $1C, $46, $16, $86
        .byte $07, $78, $58, $1D, $9F, $16, $DF, $05, $70, $5E, $75, $D8, $07, $77, $46, $7C
        .byte $46, $2A, $85, $09, $1D, $0E, $70, $58, $72, $98, $0F, $8D, $0D, $40, $44, $05
        .byte $4D, $4B, $44, $46, $84, $48, $84, $01, $CD, $07, $18, $23, $01, $8D, $0E, $8D
        .byte $09, $7F, $19, $74, $99, $0A, $8D, $1C, $C5, $07, $76, $51, $19, $63, $7D, $91
        .byte $07, $14, $63, $10, $A3, $45, $C4, $0B, $76, $12, $18, $06, $77, $52, $7B, $52
        .byte $74, $D2, $07, $4F, $07, $78, $58, $73, $D8, $13, $44, $16, $1C, $23, $4F, $17
        .byte $4A, $56, $12, $A3, $45, $97, $40, $D6, $18, $E3, $4B, $D7, $0D, $1E, $06, $46
        .byte $46, $11, $86, $03, $8D, $0C, $8D, $19, $C6, $0D, $20, $96, $73, $84, $75, $84
        .byte $77, $84, $69, $84, $5D, $84, $0F, $7C, $12, $73, $43, $78, $52, $71, $83, $74
        .byte $92, $70, $D2, $07, $CD, $07, $5C, $84, $3F, $9E, $7A, $C5, $07, $50, $CC, $51
        .byte $CC, $52, $D9, $07, $1C, $23, $76, $98, $78, $D9, $03, $0B, $48, $0D, $20, $96
        .byte $77, $91, $6B, $91, $5F, $91, $43, $D1, $37, $D1, $07, $70, $46, $4E, $46, $1F
; --- Hand asm: bank4 $89A0 stream records ($89A0-$8A9F).
; Records ; next $8AA0.
        .byte $86, $05, $0B, $4A, $04, $8A, $07, $77, $59, $0C, $4D, $73, $99, $07, $7F, $18
        .byte $7D, $5A, $14, $D9, $0B, $1F, $07, $70, $58, $7E, $58, $2A, $85, $15, $D8, $07
        .byte $1F, $06, $72, $5D, $74, $DD, $0B, $2B, $06, $7D, $19, $2B, $46, $40, $C5, $38
        .byte $DE, $0D, $7B, $1D, $7D, $04, $79, $44, $7E, $5D, $75, $DD, $7A, $C4, $09, $0F
        .byte $0F, $3A, $59, $37, $99, $00, $CF, $09, $1E, $06, $7F, $0C, $73, $9A, $4A, $85
        .byte $07, $1B, $23, $17, $63, $13, $A3, $07, $7B, $1A, $19, $99, $70, $D8, $0B, $1B
        .byte $06, $70, $5D, $7F, $5D, $19, $86, $7E, $9D, $07, $13, $0E, $38, $5E, $38, $D9
        .byte $0B, $1B, $06, $70, $5D, $7F, $5D, $19, $86, $7E, $9D, $03, $7C, $5A, $0B, $79
        .byte $1D, $7D, $5D, $03, $8D, $0C, $8D, $74, $DD, $0B, $36, $0C, $73, $5D, $5B, $45
        .byte $34, $8C, $77, $9D, $0D, $7E, $19, $31, $45, $04, $4D, $31, $99, $7F, $99, $06
        .byte $CD, $09, $0B, $4A, $1B, $06, $1C, $46, $04, $8A, $07, $75, $5A, $76, $98, $1C
        .byte $C5, $0B, $0F, $1B, $79, $1D, $77, $5D, $7A, $9D, $00, $DB, $05, $6C, $60, $66
        .byte $D4, $05, $7C, $61, $66, $D4, $05, $6C, $61, $66, $D4, $0D, $0B, $4A, $79, $04
        .byte $7C, $44, $71, $84, $76, $C4, $04, $8A, $05, $4F, $07, $0B, $48, $03, $4A, $05
        .byte $05, $78, $5E, $74, $DE, $0B, $7A, $04, $76, $4C, $7E, $4C, $78, $DE, $5D, $C5
        .byte $09, $67, $04, $49, $04, $46, $C4, $68, $C4, $03, $4A, $05, $0D, $10, $50, $1B
; --- Hand asm: bank4 $8AA0 stream records ($8AA0-$8B9F).
; Records ; next $8BA0.
        .byte $4F, $10, $90, $14, $8F, $10, $D0, $2B, $C5, $05, $13, $86, $1C, $8E, $07, $7B
        .byte $5E, $7A, $83, $1F, $A3, $0D, $7F, $0B, $58, $43, $5D, $43, $51, $83, $53, $83
        .byte $70, $CB, $05, $0F, $07, $0B, $48, $09, $5C, $03, $5F, $43, $45, $9E, $54, $C3
        .byte $0B, $5C, $03, $7F, $19, $24, $43, $4F, $59, $12, $DF, $05, $7C, $59, $08, $47
        .byte $07, $7F, $1B, $7B, $85, $70, $DB, $09, $7A, $19, $7F, $0C, $72, $4C, $7F, $99
        .byte $0D, $7F, $1B, $78, $44, $7A, $44, $43, $85, $7F, $84, $70, $DB, $09, $5E, $04
        .byte $4E, $59, $57, $84, $53, $C4, $05, $7D, $19, $7F, $5A, $05, $1E, $5F, $79, $DE
        .byte $07, $4B, $5A, $4B, $99, $79, $D9, $05, $7A, $60, $66, $D4, $05, $4A, $05, $08
        .byte $47, $05, $77, $1E, $10, $9E, $0B, $7E, $1E, $72, $4C, $76, $4C, $7D, $99, $10
        .byte $CE, $05, $7F, $5D, $75, $DD, $05, $17, $63, $18, $A3, $07, $2B, $10, $3B, $43
        .byte $27, $83, $09, $7F, $0B, $73, $5D, $72, $DD, $70, $CB, $03, $16, $DF, $05, $7F
        .byte $8C, $74, $DE, $0B, $10, $50, $10, $90, $24, $9E, $10, $D0, $2B, $C5, $05, $1D
        .byte $63, $17, $A3, $05, $09, $19, $7A, $99, $05, $6B, $62, $66, $D4, $09, $5E, $86
        .byte $7E, $8C, $72, $CC, $77, $DE, $07, $14, $63, $16, $5F, $76, $9A, $07, $7F, $1B
        .byte $7B, $85, $70, $DB, $0B, $71, $5D, $76, $44, $7A, $44, $73, $DD, $75, $C4, $09
        .byte $24, $10, $29, $10, $0B, $4F, $04, $8F, $0D, $10, $50, $22, $5E, $10, $90, $16
; --- Hand asm: bank4 $8BA0 stream records ($8BA0-$8C9F).
; Records $8C73/$8C86; next $8CA0.
        .byte $9F, $10, $D0, $62, $CE, $03, $4A, $05, $0B, $1A, $23, $10, $4C, $13, $4C, $12
        .byte $E3, $18, $C7, $09, $39, $06, $38, $46, $15, $CE, $79, $C6, $07, $75, $5D, $78
        .byte $9D, $7D, $9E, $07, $7B, $1A, $2E, $45, $79, $9A, $0F, $40, $56, $7A, $5D, $4F
        .byte $57, $75, $9D, $46, $96, $73, $DD, $45, $D7, $09, $28, $0E, $7F, $1A, $4B, $4E
        .byte $7E, $9E, $09, $4F, $07, $72, $5D, $40, $C5, $75, $DD, $03, $7A, $60, $05, $7B
        .byte $1A, $79, $9A, $0B, $71, $5D, $1D, $63, $75, $9D, $72, $DD, $16, $E3, $09, $78
        .byte $07, $7F, $19, $3E, $4E, $77, $D9, $03, $76, $DA, $0D, $5A, $43, $1B, $4F, $5F
        .byte $43, $14, $8F, $5E, $83, $53, $C3, $07, $71, $5D, $70, $99, $7F, $9D, $0B, $2F
        .byte $0E, $07, $4D, $20, $8E, $08, $8D, $21, $CE, $09, $15, $63, $7F, $47, $74, $C3
        .byte $15, $CE, $03, $7A, $60, $07, $0F, $9A, $1C, $CE, $1D, $CE, $05, $1A, $06, $17
        .byte $86, $03, $11, $E3, $05, $7B, $61, $66, $D4, $09, $7F, $1B, $71, $45, $12, $99
        .byte $70, $DB, $0D, $78, $1D, $1C, $23, $7B, $5D, $72, $8C, $13, $E3, $74, $DD, $07
        .byte $71, $59, $7F, $47, $77, $99, $0D, $1E, $0E, $71, $46, $70, $86, $11, $8E, $72
        .byte $C6, $2C, $C5, $13, $60, $0E, $08, $E3, $00, $D2, $08, $A2, $23, $98, $71, $80
        .byte $0F, $08, $71, $09, $D1, $0F, $38, $60, $0F, $08, $D2, $08, $70, $95, $64, $0F
        .byte $0C, $D2, $0E, $70, $71, $D2, $08, $D6, $0E, $70, $75, $D6, $08, $80, $B2, $81
; --- Hand asm: bank4 $8CA0 records records ($8CA0-$8D45).
; Records $8CBE/$8CF0/$8D06/$8D25; next $8D46.
        .byte $B2, $81, $71, $90, $73, $D8, $0E, $80, $B2, $A3, $23, $04, $F1, $F0, $50, $A2
        .byte $23, $D7, $08, $60, $01, $76, $27, $82, $C2, $64, $0F, $08, $D2, $0E, $32, $60
        .byte $0E, $08, $D2, $0B, $D2, $09, $D2, $08, $D4, $09, $D2, $0B, $D2, $0E, $84, $05
        .byte $D2, $0B, $D2, $09, $D2, $08, $29, $C8, $D2, $0B, $D1, $0E, $A1, $25, $02, $F1
        .byte $F0, $50, $D5, $0B, $D1, $08, $21, $C8, $DA, $09, $D2, $0B, $D2, $0E, $D2, $0F
        .byte $16, $60, $08, $08, $E2, $00, $82, $C2, $60, $09, $D6, $0D, $A0, $7F, $70, $AF
        .byte $80, $AF, $E3, $00, $D8, $08, $1F, $60, $0F, $08, $D7, $0E, $80, $F1, $F0, $50
        .byte $A2, $21, $88, $05, $D3, $0D, $E2, $00, $DA, $09, $40, $01, $92, $71, $D2, $04
        .byte $D2, $06, $4D, $0F, $08, $21, $60, $0E, $08, $D2, $08, $70, $35, $7A, $35, $7A
        .byte $35, $62, $0F, $0A, $78, $35, $7A, $33, $D4, $0E, $81, $05, $08, $F1, $F0, $50
        .byte $B0, $71, $96, $09, $D1, $0F
; --- Hand asm: bank4 $8D46 records records ($8D46-$8EC2).
; Records $8D46/$8D53/$8D79/$8D8D/$8DAA/$8DCE/$8DF2/$8E10/$8E30/$8E44/$8E52/$8E7B/$8E84/$8E8D/$8E96; next $8EC3.
        .byte $0D, $60, $0D, $08, $E1, $00, $DE, $00, $D2, $06, $41, $0F, $08, $26, $60, $0E
        .byte $08, $D2, $00, $94, $75, $72, $73, $52, $71, $52, $5E, $F0, $1E, $4C, $0F, $0A
        .byte $53, $5E, $F0, $1E, $4C, $0F, $0C, $53, $59, $F0, $19, $5A, $71, $70, $73, $90
        .byte $75, $DA, $0E, $14, $60, $0E, $48, $DA, $80, $AE, $0F, $0A, $E2, $00, $30, $71
        .byte $20, $0F, $08, $E3, $00, $D2, $0E, $1D, $60, $0E, $08, $D2, $08, $94, $73, $F4
        .byte $15, $82, $37, $F4, $1F, $86, $38, $FA, $1B, $72, $37, $63, $0F, $08, $97, $74
        .byte $E3, $00, $DE, $0E, $24, $60, $0E, $08, $D4, $08, $60, $01, $6B, $02, $D1, $0E
        .byte $84, $91, $90, $91, $D6, $08, $60, $01, $6B, $02, $D1, $0E, $84, $91, $90, $91
        .byte $D6, $08, $60, $01, $6B, $02, $D1, $0E, $24, $60, $0F, $08, $D2, $0E, $05, $F1
        .byte $F0, $50, $B0, $71, $E2, $00, $D0, $08, $40, $01, $A4, $33, $94, $97, $84, $33
        .byte $94, $9B, $70, $9B, $64, $33, $54, $93, $D4, $06, $00, $73, $1E, $60, $0E, $08
        .byte $D2, $08, $98, $B1, $96, $B1, $96, $B1, $96, $B1, $96, $B1, $96, $B1, $D6, $0E
        .byte $81, $05, $A6, $71, $82, $F1, $F0, $50, $D2, $0F, $20, $60, $0E, $08, $D2, $00
        .byte $A4, $23, $F4, $1F, $82, $3F, $58, $35, $F6, $1F, $82, $33, $52, $35, $84, $3F
        .byte $56, $35, $F2, $1B, $88, $31, $A4, $23, $D8, $0E, $14, $60, $0F, $08, $07, $F1
        .byte $F0, $50, $B0, $71, $D2, $0E, $D7, $00, $E2, $00, $77, $C3, $50, $09, $0E, $60
        .byte $08, $08, $2F, $C8, $E1, $00, $2F, $C8, $E2, $00, $2F, $C8, $29, $60, $07, $08
        .byte $F0, $17, $D8, $00, $F0, $13, $40, $51, $70, $52, $A0, $53, $90, $0F, $0B, $D4
        .byte $0B, $F0, $13, $A2, $21, $F2, $1F, $A0, $2F, $E2, $00, $F0, $1F, $A0, $2F, $E3
        .byte $00, $F0, $1F, $A0, $2F, $09, $60, $00, $09, $99, $0F, $00, $89, $05, $09, $60
        .byte $00, $09, $99, $0F, $01, $89, $05, $09, $60, $00, $09, $99, $0F, $04, $89, $05
        .byte $2D, $60, $0E, $08, $E1, $00, $D0, $00, $42, $21, $90, $21, $74, $21, $44, $21
        .byte $90, $21, $74, $21, $44, $21, $90, $21, $74, $21, $44, $21, $90, $21, $74, $21
        .byte $44, $21, $90, $21, $74, $21, $D4, $02, $83, $0F, $08, $D1, $0F
; --- Hand asm: bank4 $8EC3 FF padding ($8EC3-$93FF).
        .res $53D, $FF
; --- Hand asm: bank4 $9400 tables records ($9400-$95AC).
; Records ; next $95AD.
        .byte $4E, $97, $4E, $97, $3D, $97, $4B, $97, $3D, $97, $40, $99, $B9, $98, $F8, $98
        .byte $00, $00, $00, $00, $00, $00, $67, $97, $00, $03, $41, $86, $53, $92, $A3, $80
        .byte $00, $00, $00, $00, $03, $04, $FF, $FA, $10, $00, $00, $38, $02, $02, $FA, $FA
        .byte $08, $08, $0C, $0C, $00, $00, $00, $00, $00, $10, $18, $38, $02, $02, $20, $10
        .byte $08, $20, $30, $50, $0C, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD
        .byte $95, $AA, $98, $AD, $95, $AD, $95, $AD, $95, $F4, $B9, $28, $9A, $B6, $98, $AD
        .byte $95, $AE, $98, $28, $9A, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $73, $9A, $73
        .byte $9A, $FC, $B8, $FC, $B8, $AD, $95, $AD, $95, $AD, $95, $28, $9A, $AD, $95, $AD
        .byte $95, $AD, $95, $AD, $95, $A1, $BC, $7E, $BC, $AD, $95, $AD, $95, $1E, $D9, $59
        .byte $D9, $91, $D9, $47, $DA, $0C, $DA, $3E, $B8, $D1, $99, $09, $B9, $98, $AB, $E9
        .byte $AB, $20, $BA, $C1, $9E, $BC, $BC, $BF, $B9, $D1, $99, $8F, $D7, $E1, $D7, $42
        .byte $D8, $88, $D8, $C2, $D8, $D4, $9A, $8B, $9A, $DD, $9B, $DD, $9B, $8C, $9C, $8C
        .byte $9C, $8C, $9C, $61, $B8, $BB, $B8, $C5, $B7, $57, $BA, $5A, $96, $5F, $BB, $C3
        .byte $BA, $EF, $BC, $5A, $96, $40, $40, $40, $C2, $C1, $80, $87, $57, $C0, $C0, $D5
        .byte $00, $50, $80, $87, $00, $93, $C5, $C5, $40, $00, $00, $00, $00, $47, $89, $CA
        .byte $93, $93, $4B, $87, $86, $87, $CA, $C0, $C7, $30, $30, $30, $41, $41, $20, $00
        .byte $83, $31, $31, $00, $30, $00, $30, $00, $30, $42, $41, $41, $30, $30, $30, $30
        .byte $30, $A2, $A3, $23, $31, $01, $33, $A2, $A1, $32, $33, $31, $A1, $0F, $0F, $04
        .byte $02, $01, $01, $01, $01, $01, $01, $01, $00, $80, $01, $01, $00, $01, $01, $01
        .byte $03, $06, $00, $00, $00, $80, $80, $80, $00, $01, $80, $80, $80, $07, $07, $07
        .byte $80, $96, $86, $96, $46, $46, $86, $46, $40, $90, $86, $40, $80, $40, $90, $46
        .byte $90, $06, $06, $06, $90, $90, $90, $90, $90, $00, $00, $00, $00, $00, $00, $00
        .byte $00, $C0, $C0, $80, $00, $DD, $F0, $12, $F1, $3A, $F1, $C2, $EF, $91, $EF, $AD
        .byte $95, $B0, $B7, $F2, $EF, $D2, $EF, $D2, $EF, $33, $B8, $AD, $95, $CC, $97, $EC
        .byte $98, $B0, $B7, $AD, $95, $B9, $F0, $A8, $F0, $A8, $F0, $47, $EF, $AD, $95, $AD
        .byte $95, $AD, $95, $AD, $95, $45, $9E, $45, $9E, $45, $9E, $AD, $95, $04, $B9, $7B
        .byte $BE, $E1, $97, $ED, $BD, $1D, $98, $75, $BD, $D0, $BD, $ED, $BD
; $95AD: shared rts (31 word entries in tables above point here):
        rts
; --- Hand asm: bank4 $95AE data records ($95AE-$9659).
; Records ; next $965A.
        .byte $CE, $CE, $AE, $3F, $53, $EE, $52, $61, $00, $03, $00, $02, $01, $00, $01, $01
        .byte $03, $00, $00, $00, $A2, $97, $98, $97, $A3, $97, $A3, $97, $98, $97, $B5, $97
        .byte $9F, $99, $D0, $99, $AD, $95, $41, $43, $49, $4B, $41, $43, $45, $47, $4D, $43
        .byte $51, $4B, $4D, $43, $4F, $47, $57, $59, $53, $55, $F5, $5B, $39, $3B, $8F, $91
        .byte $D0, $D2, $D4, $D6, $D8, $DA, $D4, $D6, $E0, $E2, $E4, $E6, $E0, $E2, $E8, $EA
        .byte $EC, $F5, $F0, $F2, $F4, $F6, $F0, $F2, $F8, $FA, $F0, $F2, $01, $03, $05, $05
        .byte $07, $07, $FC, $FE, $F4, $F6, $53, $55, $F0, $DE, $F4, $F6, $F0, $DE, $F8, $FA
        .byte $F0, $DE, $01, $03, $05, $05, $07, $07, $FC, $FE, $F4, $F6, $53, $55, $1B, $1D
        .byte $1F, $21, $13, $15, $1B, $1D, $1F, $21, $17, $19, $23, $25, $27, $F5, $2D, $2F
        .byte $29, $2B, $0F, $11, $13, $15, $0F, $11, $17, $19, $09, $F5, $0B, $F5, $0D, $F5
        .byte $31, $33, $45, $47, $31, $33, $49, $4B, $DC, $37, $0A, $F2
; --- Hand asm: bank4 $965A init bodies ($965A-$9700).
; $965A:
        lda $AF,x
        bne i966b
        lda $C9
        beq i966b
        lda #$40
        sta $2A,x
        lda #$00
        sta $71,x
        rts
; $966B:
i966b:
        lda #$01
        sta $0444,x
        sta $AF,x
        jsr $EF11
        jsr $E617
        lda $81,x
        beq i9695
        ldy $0504,x
        bne i9695
        cmp #$02
        bne i968c
        lda #$FF
        sta $81,x
        jmp $BC23
i968c:
        jsr $BC23
        jsr $EF11
        jsr $E563
i9695:
        lda $80
        cmp #$08
        bne i96a0
        lda #$F8
        sta $0480
i96a0:
        ldy #$01
        inx
        jsr $F27D
        ldx $10
        lda $1A,x
        cmp #$02
        bcc i96b1
        jmp $DD3D
i96b1:
        lda $C9
        and #$FC
        beq i96c0
        lda $A8,x
        and #$0F
        sta $A8,x
        jmp $DE6C
i96c0:
        jsr $E48B
        jsr $E677
        jsr $E4D9
        jsr $DEBE
        jsr $EA32
        jsr $D6C1
        jsr $DC91
        lda $A8,x
        and #$08
        beq i96e0
        lda #$02
        sta $057E,x
i96e0:
        lda $A8,x
        and #$04
        .byte $F0, $1B ; beq $9701 (next slice)
        sta $04A0,x
        jsr $9E17
        jsr $DAC1
        sta $71,x
        lda $0F
        adc #$1E
        cmp #$3C
        .byte $90, $0B ; bcc $9704 (next slice)
        ldy $60,x
        lda $9657,y
        sta $71,x
        rts
; --- Hand asm: bank4 $9701 init/update bodies ($9701-$97A2).
; $9701:
        jmp $9E2C
; $9704 (entry via prior slice bcc $9704):
        lda $057E,x
        ora $0504,x
        ora $81,x
        .byte $D0, $F2 ; bne $9700 (prev slice shared rts)
        lda $051B,x
        and #$03
        bne i9723
        ldy $A1,x
        cpy #$23
        bne i9723
        lda #$CD
        sta $057E,x
        jmp $96F9
i9723:
        cmp #$03
        bne i972b
        lda #$FF
        sta $81,x
i972b:
        jmp $BC23
; $972E:
        ldy #$04
        lda $12
        and #$10
        beq i9738
        ldy #$FC
i9738:
        sty $77,x
        jmp $9943
; $973D (dispatch entry via $9400 head words):
        ldy #$02
        lda $77,x
        bmi i9744
        dey
i9744:
        tya
        cmp $66,x
        bne i9761
        beq i975c
; $974B (dispatch entry via $9400 head words):
        jsr $BEF6
; $974E (dispatch entry via $9400 head words):
        lda $30,x
        cmp #$C5
        bcc i9759
        lda #$F4
        sta $87,x
        rts
i9759:
        jmp $9943
i975c:
        lda #$FE
        sta $0584,x
i9761:
        inc $0584,x
        jmp $9940
; $9767:
        dec $77,x
        bne i976e
        jmp $995A
i976e:
        ldy $97,x
        lda $30,x
        sta $00
        lda #$02
        sta $02
        lsr a
        sta $03
        lsr a
        sta $C9
        lda $54,x
        sbc $072C
        sta $01
        lda $77,x
        ldx #$00
        cmp #$08
        bcs i978f
        ldx #$02
i978f:
        jsr $F0C6
        lda #$41
        sta $01FE,y
        rts
; $9798 (dispatch entry via $95C2 words):
        lda $12
        and #$03
        ora $0202,y
        sta $0202,y
        rts
; --- Hand asm: bank4 $97A3 init/update bodies ($97A3-$98A9).
; $97A3 (dispatch entry via $95C2 words):
        lda $12
        asl a
        asl a
        asl a
        sec
        rol a
        asl a
        and #$83
        sta $0202,y
        rts
; $97B1-$97B4 data (lda $97B1,y table in $97B5 routine):
        .byte $02, $82, $C2, $42
; $97B5 (dispatch entry via $95C2 word):
        lda $12
        lsr a
        lsr a
        and #$03
        ldy $66,x
        dey
        bne i97c2
        eor #$03
i97c2:
        tay
        lda $97B1,y
        ldy $97,x
        sta $0202,y
        rts
; $97CC (dispatch entry via word at $957D):
        inc $00
        lda $AF,x
        ldx #$7A
        lsr a
        bcc i97d7
        ldx #$7E
i97d7:
        jsr $F1F4
        jmp $F0D7
; $97DD-$97E0 data (before $97E1 entry):
        .byte $F4, $0C, $40, $00
; $97E1 (dispatch entry via word at $95A1):
        lda $A8,x
        ldx #$22
        and #$04
        beq i97f1
        lda $12
        and #$10
        beq i97f1
        ldx #$26
i97f1:
        jsr $F1F4
        jsr $F0D7
        lda $0504,x
        beq i9814
        lda $C9
        bne i9814
        lda $2A,x
        sta $00
        lda $60,x
        tax
        lda $CD
        clc
        adc $97DC,x
        sta $01
        ldx #$2A
        jsr $F0D7
i9814:
        rts
; $9815-$981B data (adc $9816,y / adc $981A,y tables overlap):
        .byte $64, $68, $F0, $10, $10, $F0, $02
; $981C:
        inc $50A0,x
        lda $AF,x
        ldx #$58
        and #$7F
        beq i9832
        and #$07
        sec
        sbc #$03
        cmp #$03
        bcs i9832
        ldx #$5E
i9832:
        jsr $F1F4
        jsr $F1F4
        jsr $F0D7
        lda $C9
        bne i9870
        ldy $81,x
        beq i9870
        lda $2A,x
        clc
        adc #$10
        sta $00
        pha
        ldx $9814,y
        ldy #$58
        jsr $F1F4
        stx $D9
        ldx $10
        lda $60,x
        lsr a
        asl a
        adc $81,x
        tay
        pla
        sta $00
        lda $CD
        clc
        adc $9816,y
        sta $01
        ldx $D9
        ldy #$68
        jsr $F0D7
i9870:
        lda #$58
        sta $91,x
        lda $6E3D
        bmi i98a9
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $60,x
        iny
        tya
        cmp $60,x
        beq i98a9
        lda $0253
        pha
        lda $0257
        clc
        adc $981A,y
        sta $0253
        pla
        clc
        adc $981A,y
        sta $0257
        lda $0252
        eor #$40
        sta $0252
        sta $0256
i98a9:
        rts
; --- Hand asm: bank4 $98AA init bodies ($98AA-$99D0).
; $98AA (dispatch entry via word at $9451):
        lda #$F0
        bne i98b0
        lda #$E0
i98b0:
        sta $71,x
        sta $057E,x
        rts
; $98B6 (dispatch entry via word at $945D):
        asl $71,x
        rts
; $98B9 (dispatch entry via $9400 head words):
        jsr $BEF6
        lda $044C,x
        beq i98c6
        dec $044C,x
        bne i98c9
i98c6:
        jmp $995A
i98c9:
        and #$07
        bne i98d9
        lda $77,x
        beq i98d9
        bpl i98d7
        inc $77,x
        inc $77,x
i98d7:
        dec $77,x
i98d9:
        jsr $EA14
        bcc i98e9
        lda $30,x
        and #$F0
        sta $30,x
        lda #$FF
        sta $0584,x
i98e9:
        jmp $9940
; $98EC:
        lda $00
        clc
        adc #$0E
        sta $00
        ldx #$18
        jmp $F0D7
; $98F8 (dispatch entry via $9400 head words):
        jsr $EA1C
        ldy #$02
        lda $044C,x
        bne i9903
        iny
i9903:
        sty $6EBE
        bcc i9940
        tay
        bne i993c
        jsr $B869
        bcs i993c
        ldx $00
        ldy $10
        asl $C2,x
        lda #$04
        sta $A1,x
        lda $30,y
        and #$F0
        sta $2A,x
        lda #$E0
        sta $057E,x
        lda $54,y
        sta $4E,x
        lda $42,y
        sta $3C,x
        jsr $DC91
        lda $9C80,y
        sta $71,x
        ldx $10
        bpl i995a
i993c:
        lda #$F2
        bne i995c
i9940:
        inc $0584,x
        jsr $DED4
        lda $CA
        and #$FC
        beq i995f
        and #$F0
        bne i995a
        ldy $87,x
        cpy #$06
        beq i995e
        cpy #$08
        beq i995e
i995a:
        lda #$00
i995c:
        sta $87,x
i995e:
        rts
i995f:
        jsr $996A
        jsr $E48A
        jmp $E3B9
; $9968-$9969 data (ora $9967,y table overlap):
        .byte $40, $00
; $996A:
        lda $87,x
        pha
        asl a
        tay
        lda $6EC0,y
        sta $0E
        lda $6EC1,y
        sta $0F
        ldy $97,x
        lda $30,x
        sta $0200,y
        lda $CE
        sta $0203,y
        pla
        tay
        lda $6EAD,y
        pha
        lda $6EB6,y
        ldy $66,x
        ora $9967,y
        ldy $97,x
        sta $0202,y
        pla
        sta $0201,y
        jmp ($000E)
; $999F:
        ldy $044C,x
        cpy #$50
        bcs i99be
        lda #$01
        cpy #$38
        bcs i99ad
        asl a
i99ad:
        cpy #$1C
        bcs i99b2
        asl a
i99b2:
        and $12
        beq i99be
        ldy $97,x
        lda #$F8
        sta $0200,y
        rts
i99be:
        ldy $97,x
        ldx #$01
        lda $12
        and #$04
        bne i99ca
        ldx #$41
i99ca:
        txa
        sta $0202,y
        ldx $10
        rts
; --- Hand asm: bank4 $99D1 init/update bodies ($99D1-$9AA9).
; $99D1 (dispatch entry via words at $9499/$94A9):
        jsr $DA02
        jsr $DEB8
        jsr $DEC8
        jsr $DE3D
        lda $A8,x
        and #$10
        beq i99f0
        lda $0773
        sec
        sbc #$01
        bcs i99ed
        lda #$00
i99ed:
        sta $0773
i99f0:
        lda $074F
        ora #$80
        sta $074F
        jsr $D6C1
        lda $C9
        and #$0C
        bne i9a07
        lda $A8,x
        and #$03
        beq i9a0d
i9a07:
        jsr $E8EB
        jsr $DEB8
i9a0d:
        lda $C9
        and #$F0
        bne i9a19
        lda $A8,x
        and #$0C
        beq i9a27
i9a19:
        lda $057E,x
        eor #$FF
        clc
        adc #$01
        sta $057E,x
        jsr $DEC8
i9a27:
        rts
; $9A28:
        ldy #$05
i9a2a:
        cpy $10
        beq i9a3a
        lda $00B6,y
        beq i9a3a
        lda $00A1,y
        cmp $A1,x
        beq i9a3e
i9a3a:
        dey
        bpl i9a2a
        rts
i9a3e:
        tya
        tax
        jsr $DD3D
        ldx $10
        rts
; $9A46:
        lda $12
        lsr a
        bcs i9a72
        jsr $DBCE
        bcs i9a72
        lda #$0C
        sta $87,y
        lda $051B,x
        and #$1F
        adc $2A,x
        sbc #$06
        sta $30,y
        lda $051C,x
        and #$0F
        sbc #$08
        adc $4E,x
        sta $54,y
        lda #$10
        sta $77,y
i9a72:
        rts
; $9A73:
        ldx #$03
        jsr $C2A6
        ldx $10
        cmp #$00
        bne i9a82
        lda #$15
        sta $A1,x
i9a82:
        lda #$62
        sta $2A,x
        lda #$7C
        sta $4E,x
        rts
; $9A8B:
        lda $C9
        and #$08
        bne i9aa9
        ldy $91,x
        lda $2A,x
        sta $0200,y
        lda #$3D
        sta $0201,y
        lda $12
        and #$03
        sta $0202,y
        lda $CD
        sta $0203,y
i9aa9:
        rts
; --- Hand asm: bank4 $9AAA data + $9AD4/$9B2B routines ($9AAA-$9B88).
; $9AAA-$9AD3 data (triplet byte table; exact base $9AAA vs $9AB2 unresolved, no direct reads found):
        .byte $00, $00, $00, $01, $01, $01, $02, $02, $02, $03, $03, $03, $05, $05, $05, $09
        .byte $09, $09, $0F, $0F, $0F, $32, $64, $64, $2C, $2C, $2C, $BC, $BC, $BC, $E8, $E8
        .byte $E8, $DC, $DC, $DC, $C4, $C4, $C4, $A0, $A0, $A0
; $9AD4 (dispatch entry via word at $94B5):
        jsr $9B95
        lda $81,x
        beq i9ade
        jsr $9A8B
i9ade:
        lda $AF,x
        jsr $D385
; $9AE3-$9AEA $D385 table (4 words $9AEB/$9B2B/$9B47/$9B56):
        .byte $EB, $9A, $2B, $9B, $47, $9B, $56, $9B
; $9AEB ($D385 idx0 fallthrough):
        lda $C9
        bne i9b2a
        lda $0794
        beq i9b2a
        jsr $E4D9
        lda $A8,x
        and #$10
        beq i9b2a
        lda $A7
        and #$04
        beq i9b2a
        inc $AF,x
        inc $DE
        lda #$03
        sta $80
        lda #$A0
        sta $2A,x
        dec $0794
        lda #$08
        sta $EF
        lda #$80
        sta $EB
        lda $0706
        beq i9b22
        clc
        adc #$02
i9b22:
        sec
        adc $056C
        tay
        sta $078C,y
i9b2a:
        rts
; $9B2B ($D385 idx1):
        dec $2A,x
        lda $2A,x
        sta $81,x
        cmp #$62
        bne i9b46
        sta $0767
        inc $AF,x
        lda #$40
        sta $EB
        lda #$02
        sta $EC
        lda #$00
        sta $70
i9b46:
        rts
; $9B47 ($D385 idx2):
        ldy $07FB
        bne i9b55
        dey
        sty $070C
        sty $070D
        inc $AF,x
i9b55:
        rts
; $9B56 ($D385 idx3):
        lda $070C
        ora $070D
        bne i9b88
        sta $DE
        lda $0771
        sec
        sbc $0776
        sta $0756
        lda $0770
        sbc $0775
        sta $0755
        ldy $BC,x
        iny
        lda #$D5
        sta ($D6),y
        lda #$15
        sta $A1,x
        ldx #$02
        stx $EB
        inx
        jsr $C295
        ldx $10
i9b88:
        rts
; --- Hand asm: bank4 $9B89 data + $9B95 writer + $9BCD routine ($9B89-$9C3E).
; $9B89-$9B94 data (lda $9B89,y / lda $9B8D,y in $9B95 writer):
        .byte $12, $30, $2A, $16, $3F, $0C, $04, $0F, $3C, $1C, $0C, $FF
; $9B95 (entry via jsr at $9AD4):
        lda $0767
        beq i9bcc
        dec $0767
        ldy #$07
i9b9f:
        lda $9B8D,y
        sta $0302,y
        dey
        bpl i9b9f
        lda $0767
        bne i9bbe
        lda $7936
        sta $0306
        lda $7938
        sta $0308
        lda $7937
        bne i9bc4
i9bbe:
        and #$03
        tay
        lda $9B89,y
i9bc4:
        sta $0307
        lda #$07
        sta $0301
i9bcc:
        rts
; $9BCD-$9BD4 data (lda $9BCD,x table in $9BDD routine):
        .byte $06, $0A, $0D, $0F, $11, $12, $13, $13
; $9BD5-$9BDC data (lda $9BD5,x table in $9BDD routine):
        .byte $16, $14, $13, $11, $0F, $0E, $0D, $0B
; $9BDD (mid-routine dispatch entry):
        lda $12
        and #$1F
        ora $C9
        bne i9c3e
        jsr $DBCE
        bcs i9c3e
        sty $05
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $60,x
        iny
        tya
        ldy $05
        cmp $60,x
        .byte $D0, $42 ; bne $9C3F (next slice)
        sta $66,y
        lda $0F
        bpl i9c06
        eor #$FF
i9c06:
        sbc #$14
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #$08
        .byte $B0, $2F ; bcs $9C3F (next slice)
        tax
        lda $9BD5,x
        sta $0584,y
        lda $9BCD,x
        ldx $66,y
        dex
        beq i9c21
        eor #$FF
i9c21:
        sta $77,y
        ldx $10
        lda $2A,x
        adc #$05
        sta $30,y
        lda $4E,x
        adc #$04
        sta $54,y
        lda $3C,x
        sta $42,y
        lda #$01
        sta $87,y
i9c3e:
        rts
; --- Hand asm: bank4 $9C3F routines + $9C7D overlap ($9C3F-$9DED).
; $9C3F (entry via prior slice byte-encoded branches):
        lda #$00
        sta $87,y
        rts
; $9C45:
        sta $00
        ldy #$00
        lda $C2,x
        clc
i9c4c:
        sbc $00
        iny
        bcs i9c4c
        ldx #$1C
        lda #$70
        sta $00
i9c57:
        lda #$70
        dey
        bmi i9c5e
        lda #$6E
i9c5e:
        sta $02C1,x
        lda #$01
        sta $02C2,x
        lda #$10
        sta $02C3,x
        lda $00
        sta $02C0,x
        adc #$F8
        sta $00
        dex
        dex
        dex
        dex
        bpl i9c57
        ldx $10
        rts
; $9C7D-$9C86 data (lda $9C80,y / lda $9C82,x tables overlap):
        .byte $01, $03, $03, $08, $F8, $0A, $00, $1C, $1C, $60
; $9C87:
        bvc i9cc1
        sec
        cpy #$A0
        jsr $EF11
        lda $A1,x
        cmp #$18
        bcs i9c97
        lda #$1A
i9c97:
        sta $DF
        lda $81,x
        beq i9ce3
        and #$01
        bne i9cc6
        lda $DF
        cmp #$1A
        bne i9cc3
        jsr $DBCE
        bcs i9cc3
        lda #$05
        sta $87,y
        lda $81,x
        lsr a
        and #$01
        tax
        lda $9C82,x
        ldx $10
        adc $2A,x
        sta $30,y
i9cc1:
        bne i9cdf
i9cc3:
        jsr $E563
i9cc6:
        lda $0504,x
        bne i9cdc
        inc $81,x
        lda $81,x
        cmp #$03
        beq i9cdf
        cmp #$05
        bcs i9cdf
        lda #$10
        sta $0504,x
i9cdc:
        jmp $9CE3
i9cdf:
        lda #$00
        sta $81,x
i9ce3:
        jsr $E617
        jsr $EA32
        ldy #$01
        inx
        jsr $F27D
        ldx $10
        lda $1A,x
        cmp #$02
        bcc i9cfa
        jmp $DD3D
i9cfa:
        lda $C9
        and #$FC
        beq i9d0c
        lda $A8,x
        and #$0F
        sta $A8,x
        jsr $DE6C
        jmp $9D15
i9d0c:
        jsr $E48B
        jsr $E677
        jsr $E4D9
        jsr $D6C1
        jsr $DEBE
        lda $A8,x
        and #$04
        beq i9d24
        jsr $DAC1
i9d24:
        jsr $9E17
        lda $040E,x
        cmp #$02
        bne i9d38
        lda $051B,x
        and #$03
        ora #$04
        sta $0401,x
i9d38:
        lda $A1,x
        cmp #$18
        bcc i9d44
        lda $C9
        and #$0C
        bne i9d4f
i9d44:
        lda $2A,x
        sec
        sbc $29
        bcc i9d4f
        cmp #$2A
        bcc i9d52
i9d4f:
        jmp $9DEE
i9d52:
        lda $F5
        and #$40
        beq i9d67
        ldy $DF
        lda $051B,x
        and $9C65,y
        beq i9d67
        lda $17
        sta $0444,x
i9d67:
        lda $29
        cmp $2A,x
        beq i9d7b
        ldy #$01
        clc
        adc #$0A
        cmp $2A,x
        bcc i9d77
        dey
i9d77:
        tya
        sta $0444,x
i9d7b:
        jsr $DC91
        lda $9C80,y
        asl a
        sta $71,x
        ldy $DF
        lda $0F
        adc $9C6C,y
        cmp $9C70,y
        bcc i9d91
        rts
i9d91:
        ldy $70
        bne i9d9f
        ldy #$08
        lda $12
        and #$40
        bne i9d9f
        ldy #$F8
i9d9f:
        sty $71,x
        tya
        ldy $DF
        cpy #$1A
        beq i9dad
        ldy $0479
        bne i9db0
i9dad:
        asl a
        ror $71,x
i9db0:
        lda $81,x
        bne i9ded
        lda $0401,x
        beq i9dbf
        dec $0401,x
        jmp $9DD2
i9dbf:
        lda #$3F
        inc $AF,x
        and $AF,x
        bne i9ded
        lda $051B,x
        and #$0F
        bne i9dd2
        lda #$E0
        sta $AF,x
i9dd2:
        ldy #$01
        lda $051B,x
        lsr a
        bcs i9de0
        and #$02
        tay
        iny
        bne i9de6
i9de0:
        lda $17
        bne i9de6
        iny
        iny
i9de6:
        sty $81,x
        lda #$18
        sta $0504,x
i9ded:
        rts
; --- Hand asm: bank4 $9DEE variants + $9E17 sprite builder ($9DEE-$9EDF).
; $9DEE (entry via jmp at $9D4F):
        lda $AF,x
        lsr a
        bcs i9e03
        lda $0504,x
        bne i9dfb
        jsr $9E0F
i9dfb:
        ldy $60,x
        lda $9C7F,y
        sta $71,x
        rts
; $9E03:
i9e03:
        lda #$00
        sta $71,x
        lda $0504,x
        bne i9e16
        jsr $E8EB
; $9E0F (entry via jsr at $9DF8):
        lda #$50
        sta $0504,x
        inc $AF,x
i9e16:
        rts
; $9E17 (sprite builder; entry via jsr $9E17 sites):
        lda $043E,x
        beq i9e2c
        dec $043E,x
        bpl i9e27
        inc $043E,x
        inc $043E,x
i9e27:
        sta $71,x
        jsr $EA32
i9e2c:
        lda $A8,x
        and #$03
        bne i9e16
        jmp $DEB8
; $9E35-$9E44 data (lda $9E34,x/$9E38,x/$9E40,x tables overlap jmp operand byte):
        .byte $10, $12, $14, $12, $05, $F8, $04, $F8, $FB, $08, $FC, $08, $E0, $E0, $F0, $F0
; $9E45 (mid-routine dispatch entry):
        lda $0444,x
        ldy #$00
        asl a
        bne i9e4f
        ldy #$08
i9e4f:
        lda $A8,x
        and #$04
        beq i9e6c
        lda $71,x
        beq i9e6c
        bpl i9e5d
        eor #$FF
i9e5d:
        cmp #$0F
        lda #$08
        bcc i9e64
        lsr a
i9e64:
        and $12
        bne i9e6c
        iny
        iny
        iny
        iny
i9e6c:
        tya
        ldy $91,x
        tax
        jsr $F1F4
        jsr $F0D7
        lda $C9
        bne i9e16
        lda $81,x
        beq i9e16
        sta $06
        tax
        lda $00
        adc $9E40,x
        sta $00
        lda $02
        lsr a
        bcc i9e91
        inx
        inx
        inx
        inx
i9e91:
        lda $9E38,x
        ldx $10
        sty $07
        ldy $0504,x
        cpy #$03
        bcc i9ea4
        cpy #$0D
        bcs i9ea4
        asl a
i9ea4:
        adc $01
        sta $01
        ldy $07
        ldx $06
        cpx #$04
        bne i9eb6
        lda $03
        ora #$80
        sta $03
i9eb6:
        lda $9E34,x
        tax
        jmp $F0D7
; $9EBD-$9EC0 data (lda $9EBC,y table tail overlap):
        .byte $0C, $F4, $14, $EC
; $9EC1 (mid-routine dispatch entry):
        jsr $B861
        bcs i9edf
        ldx $00
        lda #$B0
        sta $2A,x
        lda #$0C
        sta $A1,x
        lda $051B,x
        and #$02
        adc $60,x
        tay
        lda $9EBC,y
        sta $71,x
        ldx $10
i9edf:
        rts
; --- Hand asm: bank4 $9EE0 FF padding ($9EE0-$9FFF).
        .res $120, $FF
; --- Hand asm: bank4 $A000 tables records ($A000-$A0FB).
; Records ; next $A0FC.
        .byte $E5, $82, $BA, $A1, $14, $A1, $26, $A3, $14, $A1, $93, $A3, $F8, $A4, $7B, $A1
        .byte $42, $A1, $63, $A1, $5C, $A3, $13, $A5, $BA, $A1, $C6, $A3, $1B, $83, $E5, $82
        .byte $7B, $A1, $42, $A1, $29, $A5, $CB, $A4, $7B, $A4, $29, $A5, $40, $A4, $63, $A4
        .byte $97, $A4, $40, $A4, $BA, $A1, $26, $A3, $1B, $83, $0A, $A3, $F4, $A2, $1E, $A5
        .byte $7B, $A1, $63, $A1, $AB, $A4, $40, $A4, $E5, $82, $7B, $A1, $58, $A6, $BA, $A1
        .byte $DA, $A6, $A1, $A1, $93, $A3, $40, $A6, $5A, $A7, $29, $A7, $BA, $A1, $BF, $A6
        .byte $F4, $A2, $5C, $A3, $26, $A3, $13, $A7, $42, $A1, $46, $A3, $FE, $A6, $29, $A7
        .byte $0A, $A3, $7D, $A6, $95, $A6, $7B, $A1, $63, $A1, $26, $A3, $40, $A7, $F9, $71
        .byte $0E, $72, $15, $72, $22, $72, $27, $72, $30, $72, $3B, $72, $40, $72, $47, $72
        .byte $50, $72, $5D, $72, $66, $72, $6B, $72, $70, $72, $77, $72, $7C, $72, $81, $72
        .byte $86, $72, $91, $72, $96, $72, $9B, $72, $A2, $72, $FC, $71, $AB, $72, $AE, $72
        .byte $B3, $72, $BE, $72, $C3, $72, $C8, $72, $09, $72, $CD, $72, $D6, $72, $DD, $72
        .byte $E4, $72, $EF, $72, $F8, $72, $05, $73, $08, $73, $13, $73, $1C, $73, $23, $73
        .byte $2A, $73, $39, $73, $42, $73, $4B, $73, $4E, $73, $53, $73, $5E, $73, $67, $73
        .byte $6A, $73, $77, $73, $7E, $73, $89, $73, $92, $73, $95, $73, $9C, $73, $09, $72
        .byte $A1, $73, $A4, $73, $A9, $73, $B2, $73, $BF, $73, $C6, $73
; $A0FC (entry via $8000 table word at $8002):
        clc
        rts
; --- Hand asm: bank4 $A0FE records records ($A0FE-$A1E2).
; Records $A114/$A142/$A163/$A17B/$A1A1/$A1BA; next $A1E3.
        .byte $0E, $10, $E1, $00, $D0, $00, $5F, $09, $70, $20, $D1, $0E, $E3, $00, $D0, $00
        .byte $A2, $45, $81, $C1, $D7, $0F, $2E, $60, $00, $10, $80, $9D, $A0, $3D, $37, $00
        .byte $87, $73, $A0, $23, $11, $C6, $83, $9F, $A0, $3F, $36, $00, $A0, $0F, $08, $8A
        .byte $9B, $A0, $3B, $A4, $0F, $0B, $31, $00, $87, $73, $A0, $73, $11, $C6, $83, $9D
        .byte $A0, $3D, $36, $00, $21, $60, $0E, $10, $D8, $08, $5C, $09, $70, $C3, $DF, $0E
        .byte $A2, $25, $82, $F1, $F0, $50, $85, $05, $D1, $08, $70, $25, $76, $35, $76, $25
        .byte $64, $0F, $08, $D2, $0E, $18, $60, $00, $10, $DD, $0E, $DC, $00, $6A, $02, $D1
        .byte $0E, $03, $F1, $B0, $71, $F0, $50, $84, $05, $D1, $00, $60, $01, $26, $60, $0F
        .byte $10, $D2, $00, $96, $99, $72, $9F, $52, $9F, $A6, $0F, $08, $92, $95, $76, $9F
        .byte $52, $9F, $90, $97, $A9, $0F, $0C, $91, $95, $74, $9B, $52, $97, $92, $99, $E3
        .byte $00, $DE, $0E, $19, $60, $0E, $10, $E1, $00, $D0, $08, $60, $01, $A8, $0F, $08
        .byte $67, $02, $D1, $0E, $D6, $08, $60, $01, $6F, $02, $D1, $0E, $29, $60, $0F, $10
        .byte $D2, $0E, $05, $F1, $B0, $71, $F0, $50, $84, $05, $D1, $00, $74, $35, $83, $C2
        .byte $45, $35, $53, $C5, $75, $35, $83, $C2, $45, $35, $53, $C5, $32, $0F, $0B, $73
        .byte $35, $83, $C2, $D9, $0E
; --- Hand asm: bank4 $A1E3 FF padding ($A1E3-$A1F7).
        .res $15, $FF
; --- Hand asm: bank4 $A1F8 tables records ($A1F8-$A2F5).
; Records $A2F4; next $A2F6.
        .byte $FC, $04, $00, $FC, $FC, $00, $02, $08, $07, $00, $00, $0C, $0B, $00, $00, $10
        .byte $0F, $00, $00, $14, $13, $26, $00, $18, $17, $00, $00, $FC, $FC, $00, $00, $20
        .byte $1F, $30, $00, $24, $23, $00, $16, $28, $27, $00, $00, $2C, $2B, $00, $00, $FC
        .byte $FC, $00, $22, $34, $33, $00, $00, $38, $37, $00, $00, $FC, $FC, $4A, $00, $FC
        .byte $FC, $00, $00, $44, $43, $56, $00, $48, $47, $00, $3E, $4C, $4B, $5E, $00, $FC
        .byte $FC, $68, $00, $54, $53, $00, $46, $58, $57, $00, $00, $FC, $FC, $76, $4F, $60
        .byte $5F, $79, $00, $64, $63, $00, $00, $FC, $FC, $00, $50, $6C, $6B, $00, $00, $70
        .byte $6F, $00, $00, $FC, $FC, $86, $5E, $FC, $FC, $89, $00, $7C, $7B, $00, $00, $FC
        .byte $FC, $00, $00, $84, $83, $00, $76, $88, $87, $00, $00, $8C, $8B, $00, $00, $FC
        .byte $FC, $9A, $00, $FC, $FC, $00, $00, $98, $97, $9C, $92, $FC, $FC, $00, $9A, $A0
        .byte $9F, $B5, $00, $A4, $A3, $00, $00, $A8, $A7, $B8, $00, $AC, $AB, $00, $BE, $B0
        .byte $AF, $00, $00, $FC, $FC, $C1, $00, $FC, $FC, $00, $AA, $BC, $BB, $00, $00, $FC
        .byte $FC, $DD, $00, $C4, $C3, $00, $00, $C8, $C7, $00, $00, $CC, $CB, $00, $00, $D0
        .byte $CF, $E2, $00, $D4, $D3, $00, $00, $D8, $D7, $E5, $00, $FC, $FC, $A1, $00, $FC
        .byte $FC, $F2, $D2, $FC, $FC, $F9, $00, $E8, $E7, $00, $00, $FC, $FC, $00, $00, $F0
        .byte $EF, $00, $E2, $F4, $F3, $00, $00, $F8, $F7, $00, $00, $FC, $16, $60
; --- Hand asm: bank4 $A2F6 records records ($A2F6-$A3FA).
; Records $A30A/$A326/$A346/$A35C/$A393/$A3C6; next $A3FB.
        .byte $0F, $10, $E1, $00, $D0, $80, $B2, $FB, $62, $55, $93, $54, $D7, $0B, $DA, $0E
        .byte $81, $05, $D3, $0B, $1C, $60, $00, $10, $F0, $1F, $E1, $00, $F0, $1F, $E2, $00
        .byte $F0, $14, $D5, $0F, $02, $F1, $F0, $50, $D4, $00, $F0, $1F, $E3, $00, $FB, $14
        .byte $20, $60, $0E, $90, $D6, $80, $44, $73, $60, $73, $48, $73, $60, $73, $48, $73
        .byte $60, $73, $48, $73, $60, $73, $48, $73, $60, $73, $48, $73, $60, $73, $D8, $0E
        .byte $16, $60, $0E, $10, $E1, $00, $D0, $08, $60, $01, $6F, $02, $D1, $0E, $D6, $08
        .byte $60, $01, $6F, $02, $D1, $0E, $37, $60, $03, $10, $16, $B6, $D2, $00, $F0, $11
        .byte $D2, $03, $D6, $00, $F0, $12, $D3, $03, $D3, $00, $F0, $11, $D2, $03, $70, $20
        .byte $60, $0F, $08, $DA, $00, $F0, $12, $D3, $03, $D4, $00, $F0, $12, $D3, $03, $D4
        .byte $00, $F0, $11, $D2, $03, $D3, $00, $F0, $12, $D3, $03, $11, $B6, $33, $60, $80
        .byte $10, $88, $B2, $81, $3F, $57, $B5, $51, $3F, $A6, $0F, $0B, $21, $B2, $80, $B2
        .byte $21, $3A, $80, $36, $D7, $83, $51, $30, $D1, $86, $D2, $87, $20, $71, $83, $F1
        .byte $F0, $50, $D2, $80, $60, $28, $A0, $21, $DC, $82, $D1, $85, $12, $09, $30, $C2
        .byte $35, $60, $03, $10, $D6, $00, $82, $2F, $91, $91, $5F, $2A, $80, $22, $61, $71
        .byte $90, $91, $82, $31, $82, $2A, $D5, $09, $31, $91, $50, $91, $60, $91, $90, $91
        .byte $52, $2E, $83, $2F, $35, $91, $60, $91, $90, $91, $D7, $0C, $84, $27, $A3, $0F
        .byte $0B, $D1, $0B, $90, $73
; --- Hand asm: bank4 $A3FB FF padding ($A3FB-$A43F).
        .res $45, $FF
; --- Hand asm: bank4 $A440 stream records ($A440-$A538).
; Records $A440/$A463/$A47B/$A497/$A4AB/$A4CB/$A4F8/$A513/$A51E/$A529; next $A539.
        .byte $23, $60, $83, $10, $D8, $80, $F0, $1F, $62, $2C, $46, $B1, $F8, $1F, $62, $2C
        .byte $46, $B1, $F8, $1F, $62, $2C, $46, $B1, $F8, $11, $D2, $85, $41, $09, $52, $0F
        .byte $08, $D1, $0F, $18, $60, $0F, $10, $E2, $00, $07, $F1, $F0, $50, $D2, $84, $00
        .byte $72, $20, $72, $40, $22, $DD, $86, $D2, $87, $30, $27, $1C, $60, $0F, $10, $87
        .byte $F1, $F0, $50, $D2, $0E, $A0, $2A, $D2, $00, $50, $40, $85, $73, $F4, $1F, $62
        .byte $5A, $5D, $5A, $F1, $1B, $DC, $07, $14, $60, $87, $10, $30, $2E, $3F, $22, $D3
        .byte $80, $40, $55, $B0, $FB, $E2, $00, $18, $09, $30, $C7, $20, $60, $0E, $10, $D2
        .byte $08, $52, $40, $55, $40, $D3, $0A, $90, $71, $D2, $80, $80, $5F, $F0, $1F, $E1
        .byte $00, $8E, $51, $F0, $11, $D2, $80, $90, $71, $D6, $0E, $2D, $60, $0E, $10, $D6
        .byte $0B, $A2, $26, $D7, $08, $D1, $0B, $A0, $26, $D7, $08, $A0, $0F, $0B, $D1, $0B
        .byte $A0, $27, $D8, $08, $D1, $0B, $A0, $26, $D7, $08, $D1, $0B, $A0, $26, $D9, $0E
        .byte $A3, $21, $82, $F1, $F0, $50, $D2, $0F, $1B, $60, $1E, $00, $D6, $80, $34, $07
        .byte $62, $09, $80, $C2, $14, $08, $45, $08, $28, $07, $97, $71, $81, $0F, $08, $D3
        .byte $0F, $B0, $7F, $0B, $60, $80, $12, $E2, $00, $8D, $05, $99, $0F, $02, $0B, $60
        .byte $80, $12, $E2, $00, $8D, $05, $99, $0F, $03, $10, $60, $80, $13, $E1, $00, $82
        .byte $05, $E2, $00, $07, $F1, $B0, $71, $F0, $50
; --- Hand asm: bank4 $A539 FF padding ($A539-$A63F).
        .res $107, $FF
; --- Hand asm: bank4 $A640 stream records ($A640-$A764).
; Records $A640/$A658/$A67D/$A695/$A6BF/$A6DA/$A6FE/$A713/$A729/$A740/$A75A; next $A765.
        .byte $18, $60, $00, $10, $6F, $09, $80, $C2, $6B, $09, $80, $C2, $6B, $09, $80, $C2
        .byte $B3, $A3, $68, $09, $80, $C2, $19, $B9, $25, $60, $0E, $10, $D2, $09, $83, $75
        .byte $90, $75, $D9, $0E, $D6, $09, $83, $75, $90, $75, $D9, $0E, $A2, $29, $05, $F1
        .byte $F0, $50, $D7, $08, $70, $27, $60, $0F, $0B, $78, $37, $D8, $0F, $18, $60, $0F
        .byte $10, $E1, $00, $D2, $80, $B0, $FB, $DC, $07, $10, $2E, $1F, $2F, $D1, $05, $D2
        .byte $03, $D2, $00, $1B, $22, $2A, $60, $0E, $08, $DD, $0C, $A2, $20, $D1, $08, $20
        .byte $8F, $F0, $12, $A3, $22, $F3, $11, $A2, $22, $F3, $12, $A3, $21, $D2, $0E, $84
        .byte $05, $DC, $08, $A3, $49, $92, $45, $41, $03, $D8, $0E, $80, $21, $90, $09, $1B
        .byte $60, $00, $10, $E1, $00, $18, $B9, $1B, $B9, $D1, $80, $DA, $00, $10, $B7, $80
        .byte $70, $90, $70, $DC, $02, $82, $0F, $0C, $D2, $0F, $24, $60, $0E, $10, $D2, $08
        .byte $DA, $0E, $D6, $80, $B2, $F7, $B2, $71, $48, $09, $60, $71, $D2, $0E, $87, $05
        .byte $D3, $0C, $D2, $02, $10, $2F, $20, $71, $D2, $04, $D2, $06, $1C, $23, $15, $60
        .byte $07, $10, $E1, $00, $D6, $00, $B0, $F3, $71, $51, $D3, $07, $E3, $00, $3C, $0F
        .byte $12, $D2, $0F, $16, $60, $05, $10, $10, $29, $DA, $08, $F0, $1F, $1D, $20, $F3
        .byte $1F, $1E, $20, $F2, $1B, $DC, $05, $10, $29, $17, $60, $0F, $10, $D2, $00, $A1
        .byte $0F, $0C, $D9, $80, $72, $C3, $B6, $F9, $92, $53, $7B, $C3, $D5, $00, $D8, $0F
        .byte $1A, $60, $0E, $10, $D2, $00, $60, $5F, $DE, $80, $62, $5F, $DE, $00, $62, $5F
        .byte $E3, $00, $62, $55, $66, $25, $44, $09, $D2, $0F, $0B, $60, $80, $12, $E2, $00
        .byte $8D, $05, $99, $0F, $05
; --- Hand asm: bank4 $A765 FF padding ($A765-$A8FF).
        .res $19B, $FF
; --- Hand asm: bank4 $A900 tables records ($A900-$A9B3).
; Records ; next $A9B4.
        .byte $9E, $AD, $9E, $AD, $A8, $AD, $94, $AD, $A8, $AD, $0D, $AD, $B9, $98, $F8, $98
        .byte $29, $AD, $00, $00, $00, $00, $E0, $AD, $00, $03, $41, $85, $53, $93, $A3, $80
        .byte $C3, $00, $00, $00, $03, $04, $FF, $FA, $10, $00, $00, $08, $02, $02, $02, $FA
        .byte $38, $08, $0C, $0C, $00, $00, $00, $00, $00, $10, $18, $38, $02, $02, $01, $20
        .byte $18, $48, $C0, $10, $20, $AD, $AA, $AD, $AA, $AD, $AA, $AD, $AA, $AD, $AA, $AD
        .byte $AA, $55, $AF, $AD, $AA, $AD, $AA, $AD, $AA, $AD, $AA, $28, $9A, $3C, $B3, $AD
        .byte $AA, $59, $AF, $AD, $AC, $7D, $B4, $AD, $AA, $AD, $AA, $AD, $AA, $73, $9A, $73
        .byte $9A, $FC, $B8, $FC, $B8, $AD, $AA, $AD, $AA, $AD, $AA, $28, $9A, $AD, $AA, $AD
        .byte $AA, $AD, $AA, $AD, $AA, $91, $AF, $FE, $B0, $07, $B1, $AD, $AA, $1E, $D9, $59
        .byte $D9, $91, $D9, $47, $DA, $0C, $DA, $61, $AF, $D1, $99, $09, $B9, $98, $AB, $E9
        .byte $AB, $3F, $B2, $43, $B3, $62, $B3, $BF, $B9, $D1, $99, $DA, $AC, $85, $B4, $42
        .byte $D8, $88, $D8, $C2
; --- Hand asm: bank4 $A9B4 tables records ($A9B4-$AAAC).
; Records ; next $AAAD.
        .byte $D8, $D4, $9A, $8B, $9A, $DD, $9B, $DD, $9B, $8C, $9C, $8C, $9C, $8C, $9C, $61
        .byte $B8, $BB, $B8, $4F, $AE, $AD, $B0, $5A, $96, $BC, $AF, $1F, $B1, $7B, $AE, $5A
        .byte $96, $40, $40, $40, $C3, $C1, $80, $87, $57, $C0, $C0, $CC, $00, $50, $80, $87
        .byte $D5, $83, $C5, $C5, $40, $00, $00, $00, $00, $47, $89, $CA, $93, $93, $89, $C9
        .byte $87, $CC, $4E, $8C, $C8, $30, $30, $30, $41, $41, $20, $00, $83, $31, $31, $30
        .byte $30, $00, $30, $00, $40, $32, $41, $41, $30, $30, $30, $30, $30, $A2, $A3, $23
        .byte $30, $01, $B3, $23, $A2, $33, $35, $33, $A3, $0F, $0F, $04, $02, $01, $01, $01
        .byte $01, $01, $01, $80, $00, $80, $01, $01, $01, $0F, $01, $01, $03, $06, $00, $00
        .byte $00, $80, $80, $80, $00, $01, $80, $80, $80, $08, $0A, $0B, $80, $96, $86, $96
        .byte $46, $46, $46, $06, $06, $90, $86, $C0, $90, $40, $90, $06, $40, $56, $06, $06
        .byte $90, $90, $90, $90, $90, $00, $00, $00, $80, $00, $00, $00, $00, $C0, $C0, $C0
        .byte $00, $DD, $F0, $12, $F1, $3A, $F1, $C2, $EF, $91, $EF, $AD, $AA, $B0, $B7, $F2
        .byte $EF, $D2, $EF, $D2, $EF, $12, $AF, $AD, $AA, $8A, $B3, $EC, $98, $B0, $B7, $A2
        .byte $AC, $8B, $B4, $A8, $F0, $A8, $F0, $47, $EF, $AD, $AA, $AD, $AA, $AD, $AA, $AD
        .byte $AA, $45, $9E, $45, $9E, $45, $9E, $AD, $AA, $04, $B9, $2C, $B4, $26, $AF, $ED
        .byte $BD, $A8, $B3, $90, $B2, $39, $B4, $ED, $BD
; $AAAD: shared rts (word entries in $A900 tables point here):
        rts
; --- Hand asm: bank4 $AAAE tables records ($AAAE-$ABA0).
; Records ; next $ABA1.
        .byte $CE, $CE, $AE, $3F, $53, $EE, $52, $61, $DC, $03, $00, $02, $01, $00, $03, $01
        .byte $03, $01, $00, $00, $10, $AE, $11, $AE, $20, $AE, $20, $AE, $11, $AE, $30, $AE
        .byte $9F, $99, $D0, $99, $11, $AE, $41, $43, $49, $4B, $41, $43, $45, $47, $4D, $43
        .byte $51, $4B, $4D, $43, $4F, $47, $57, $59, $53, $55, $F5, $5B, $39, $3B, $8F, $91
        .byte $D0, $D2, $D4, $D6, $D8, $DA, $D4, $D6, $E0, $E2, $E4, $E6, $E0, $E2, $E8, $EA
        .byte $EC, $F5, $F0, $F2, $F4, $F6, $F0, $F2, $F8, $FA, $F0, $F2, $01, $03, $05, $05
        .byte $07, $07, $FC, $FE, $F4, $F6, $53, $55, $F0, $DE, $F4, $F6, $F0, $DE, $F8, $FA
        .byte $F0, $DE, $01, $03, $05, $05, $07, $07, $FC, $FE, $F4, $F6, $53, $55, $09, $0B
        .byte $0D, $0F, $4D, $43, $11, $13, $F5, $F5, $1F, $21, $19, $1B, $A1, $A3, $A1, $A3
        .byte $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $25, $27, $A1, $A3
        .byte $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $2D, $2F
        .byte $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3, $A1, $A3
        .byte $15, $17, $1D, $23, $29, $2B, $1F, $21, $27, $29, $F5, $19, $23, $25, $2B, $2D
        .byte $2F, $F5, $09, $0B, $0D, $0F, $F5, $19, $11, $13, $15, $17, $1B, $F5, $31, $33
        .byte $45, $47, $31, $33, $49, $4B, $35, $37, $52, $F5, $A5, $C9, $D0, $4C, $A5, $10
        .byte $48, $A5, $12
; --- Hand asm: bank4 $ABA1 init bodies ($ABA1-$ACA1).
; $ABA1 (entry via word at $A043):
        and #$0F
        bne iabe4
        ldx #$05
iaba7:
        lda $B6,x
        beq iabb0
iabab:
        dex
        bpl iaba7
        bmi iabe4
iabb0:
        lda $051B,x
        and #$F0
        cmp #$60
        bcc iabab
        sta $4E,x
        inc $B6,x
        lda #$09
        sta $A1,x
        lda #$FF
        sta $BC,x
        sta $C2,x
        lda #$1F
        sta $2A,x
        lda #$01
        sta $1A,x
        sta $3C,x
        jsr $DAC7
        sta $AF,x
        stx $10
        jsr $EA32
        lda $A8,x
        and #$04
        beq iabe4
        jsr $DD3D
iabe4:
        pla
        sta $10
        tax
        rts
; $ABE9 (entry via word at $949F):
        lda #$00
        sta $040E,x
        lda $AF,x
        beq iac00
        inc $2A,x
        inc $AF,x
        cmp #$10
        bne iabfd
        jmp $DD47
iabfd:
        jmp $EF11
iac00:
        jsr $DEBE
        jsr $EA32
        jsr $E677
        jsr $E4D9
        lda $A8,x
        and #$30
        beq iac1f
        and #$10
        beq iac19
        jsr $E2EF
iac19:
        inc $AF,x
        lda #$04
        sta $ED
iac1f:
        lda $A8,x
        and #$04
        beq iabfd
        lda #$02
        sta $ED
        jsr $DD47
        ldy $044B
        lda $851E
        sta ($DA),y
        lda $2A,x
        and #$F8
        sta $02
        lda $4E,x
        sta $03
        lda #$08
        sta $00
        lda $02
        asl a
        rol $00
        asl a
        rol $00
        and #$E0
        sta $01
        lda $03
        lsr a
        lsr a
        lsr a
        ora $01
        sta $01
        ldx $10
        lda $3C,x
        and #$01
        asl a
        asl a
        ora $00
        ldx $0301
        sta $0302,x
        pha
        lda $01
        sta $0303,x
        adc #$20
        sta $0308,x
        pla
        adc #$00
        sta $0307,x
        lda #$02
        sta $0304,x
        sta $0309,x
        lda #$BA
        sta $0305,x
        lda #$BC
        sta $0306,x
        lda #$BB
        sta $030A,x
        lda #$BD
        sta $030B,x
        lda #$FF
        sta $030C,x
        txa
        adc #$0A
        sta $0301
        ldx $10
        rts
; --- Hand asm: bank4 $ACA2 stub + init/update bodies ($ACA2-$ADD6).
; $ACA2:
        ldx #$C0
        lda $02
        eor #$03
        sta $02
        jmp $F0D7
; $ACAD:
        lda $29
        sbc #$24
        sta $2A,x
        ldy $5F
        lda $072C
        adc $ACD0,y
        sta $4E,x
        lda $072A
        adc #$00
        sta $3C,x
        lda $ACD2,y
        sta $71,x
        jsr $DAC7
        sta $AF,x
        jmp $DC91
; $ACD0-$ACD8 data (adc $ACD0,y / lda $ACD2,y / adc $ACD5,y / cmp $ACD7,y tables overlap):
        .byte $EF, $00, $E8, $18, $02, $FE, $2E, $D2
iacd9:
        rts
; $ACDA:
        lda $C9
        and #$0C
        beq iace8
        lda $05C9
        bne iacd9
        jsr $ACAD
iace8:
        jsr $DA02
        lda $AF,x
        and #$01
        tay
        lda $057E,x
        clc
        adc $ACD5,y
        sta $057E,x
        cmp $ACD7,y
        bne iad01
        inc $AF,x
iad01:
        jsr $DEC8
        jsr $DEB8
        jsr $DE40
        jmp $D6C1
; $AD0E:
        lda $044C,x
        beq iad17
        dec $044C,x
        bpl iad90
iad17:
        txa
        clc
        adc #$06
        tax
        jsr $E8EB
        ldx $10
        lda #$80
        sta $044C,x
        jmp $AD90
; $AD29:
        lda $044C,x
        bne iad90
        lda $045E,x
        tax
        stx $11
        lda $81,x
        beq iad90
        lda $B6,x
        cmp #$01
        bne iad90
        lda $4E,x
        sbc $072C
        sta $CD
        jsr $E942
        ldy #$03
iad4a:
        lda $04,y
        sta $00,y
        dey
        bpl iad4a
        ldx $10
        jsr $E469
        jsr $E9F9
        bcc iad90
        jsr $ADA4
        lda $10
        pha
        ldx $11
        stx $10
        ldy #$01
        sty $0B
        jsr $E726
        pla
        sta $10
        ldx $11
        lda $A1,x
        cmp #$22
        bne iad8c
        lda #$01
        cmp $B6,x
        beq iad8c
        sta $B6,x
        lda #$FF
        sta $6E3F
        sta $0504,x
        lsr a
        sta $040E,x
iad8c:
        ldx $10
        rts
; $AD90:
iad90:
        ldx $10
        bpl iadb4
        jsr $BEF6
        jsr $EA1C
        bcs iada4
        bcc iadbf
        lda $30,x
        cmp #$C5
        bcc iadbf
iada4:
        lda #$F2
        bne iadd4
        ldy #$02
        lda $77,x
        bmi iad96
        dey
iad96:
        tya
        cmp $66,x
        bne iadb9
iadb4:
        lda #$FE
        sta $0584,x
iadb9:
        inc $0584,x
        inc $0584,x
iadbf:
        jsr $DED4
        lda $CA
        and #$FC
        .byte $F0, $0F ; beq $ADD7 (next slice)
        and #$F0
        bne iadd2
        lda $87,x
        cmp #$08
        beq iadd6
iadd2:
        lda #$00
iadd4:
        sta $87,x
iadd6:
        rts
; --- Hand asm: bank4 $ADD7 stub + variants/builder ($ADD7-$AED2).
; $ADD7 (entry via prior slice beq $ADD7):
        jsr $996A
        jsr $E48A
        jmp $E3B9
; $ADE0 (entry via word at $A916):
        dec $77,x
        bne iade7
        jmp $ADD2
iade7:
        ldy $97,x
        lda $30,x
        sta $00
        lda #$02
        sta $02
        lsr a
        sta $03
        lsr a
        sta $C9
        lda $54,x
        sbc $072C
        sta $01
        lda $77,x
        ldx #$00
        cmp #$08
        bcs iae08
        ldx #$02
iae08:
        jsr $F0C6
        lda #$41
        sta $01FE,y
        rts
; $AE11 (entry via words at $AAC4/$AACA/$AAD2):
        lda $12
        and #$03
        ldy $77,x
        bmi iae1b
        ora #$40
iae1b:
        .byte $BC, $97, $00 ; ldy $0097,x
        bne iae43
        lda $12
        asl a
        asl a
        asl a
        sec
        rol a
        asl a
        and #$83
        bne iae43
; $AE2C-$AE2F data (lda $AE2C,y table in $AE11 routine):
        .byte $03, $83, $C3, $43
        lda $12
        lsr a
        lsr a
        and #$03
        ldy $66,x
        dey
        bne iae3d
        eor #$03
iae3d:
        tay
        lda $AE2C,y
        ldy $97,x
iae43:
        sta $0202,y
iae46:
        rts
; $AE47-$AE50 data (jsr $A9E0 bytes + $00; code entry unproven):
        .byte $0D, $FA, $1A, $FD, $00, $FF, $20, $E0, $A9, $00
; $AE51:
        sta $81,x
        jsr $DC91
        dec $AF,x
        lda $AF,x
        cmp #$C0
        bcc iae64
        lsr a
        bcc iae46
        jmp $EF11
iae64:
        cmp #$B0
        bne iae6d
        lda #$00
        jsr $AED3
iae6d:
        lda $AF,x
        cmp #$40
        bcc iaebd
        cmp #$80
        bcs iaeb2
        lsr a
        bcc iaeba
        rts
        jsr $B20D
        jsr $B1E9
        lda #$02
        jsr $9C45
        lda #$00
        sta $81,x
        jsr $DC91
        dec $AF,x
        lda $AF,x
        cmp #$F0
        bcc iae9b
        lsr a
        bcc iae46
        jmp $EF11
iae9b:
        cmp #$E8
        bne iaea4
        lda #$02
        jsr $AED3
iaea4:
        lda $AF,x
        cmp #$D0
        bcc iaebd
        cmp #$E0
        bcs iaeb2
        lsr a
        bcc iaeba
        rts
iaeb2:
        inc $81,x
        jsr $E4D9
        jsr $D6C1
iaeba:
        jmp $EF11
iaebd:
        lda #$00
        sta $040E,x
        sta $AF,x
        lda $051B,x
        cmp #$E0
        bcc iaecc
        lsr a
iaecc:
        sta $4E,x
        lda #$01
        sta $3C,x
        rts
; --- Hand asm: bank4 $AED3 init/update bodies ($AED3-$AF90).
; $AED3 (entry via jsr at $AE6A/$AEA1):
        sta $00
        lda $C9
        bne iaf11
        jsr $DBCE
        lda $00
        bcs iaf11
        adc $66,y
        tax
        sta $044C,y
        lda $AE46,x
        ldx $10
        adc $4E,x
        sta $54,y
        lda $3C,x
        ldx $66,y
        adc $AE4A,x
        sta $42,y
        lda $AE4C,x
        sta $77,y
        lda #$09
        sta $87,y
        lda #$C0
        sta $30,y
        ldx $10
        txa
        sta $045E,y
iaf11:
        rts
; $AF12 (entry via word at $AA79):
        ldy #$80
        sty $91,x
        lda $6E27
        bpl iaf1f
        lda #$00
        sta $71,x
iaf1f:
        jmp $9E45
; $AF22-$AF25 data (before $AF26 entry):
        .byte $F4, $0C, $40, $00
; $AF26 (entry via word at $AAA1):
        lda $A8,x
        ldx #$22
        and #$04
        beq iaf36
        lda $12
        and #$10
        beq iaf36
        ldx #$26
iaf36:
        jsr $B477
        lda $0504,x
        beq iaf11
        lda $C9
        bne iaf11
        lda $2A,x
        sta $00
        lda $60,x
        tax
        lda $CD
        adc $AF21,x
        sta $01
        ldx #$2A
        jmp $F0D7
; $AF53:
        lda #$F0
        bne iaf5b
        lda #$E0
iaf5b:
        sta $71,x
        sta $057E,x
        rts
; $AF5F:
        lda $C9
        bne iaf90
        jsr $E677
        lda $A8,x
        and #$20
        beq iaf90
        lda #$11
        sta $AF,x
        lda #$00
        sta $C2,x
        ldy #$01
        lda $051B,x
        bpl iaf83
        lda #$18
        sta $C2,x
        ldy #$19
iaf83:
        sty $A1,x
        lda #$08
        sta $040E,x
        lda $4E,x
        adc #$03
        sta $4E,x
iaf90:
        rts
; --- Hand asm: bank4 $AF91 init/update bodies ($AF91-$B04C).
; $AF91 (entry via word at $A985):
        ldx #$01
        jsr $C2A6
        ldx $10
        cmp #$00
        bne iaf9f
        sta $B6,x
        rts
iaf9f:
        lda #$AC
        sta $2A,x
        lda $80
        sta $6E27
        sta $0504,x
        lda #$02
        sta $3C,x
        lda #$20
        sta $4E,x
iafb3:
        rts
; $AFB4-$AFB9 data (lda $AFB3,y / adc $AFB8,y / cmp $AFB9,y tables overlap):
        .byte $10, $F0, $04, $FC, $01, $FF
; $AFBA:
        .byte $30, $D0 ; bmi $AF8C (prev slice)
        lda $0728
        beq iafc6
        lda #$09
        jsr $9C45
iafc6:
        lda $050D
        bne iafb3
        jsr $EF11
        lda #$04
        sta $0444,x
        jsr $E617
        lda $12
        and #$03
        bne iafec
        lda $12
        and #$10
        lsr a
        lsr a
        lsr a
        lsr a
        tay
        lda $2A,x
        adc $AFB8,y
        sta $2A,x
iafec:
        jsr $B20D
        jsr $DEB8
        lda $81,x
        beq ib003
        lda #$01
        sta $B6,x
        lda $C9
        cmp #$0F
        bne ib04c
        jmp $DD3D
ib003:
        jsr $B1E3
        jsr $E579
        lda $C2,x
        cmp #$24
        .byte $B0, $3E ; bcs $B04D (next slice)
        inc $81,x
        lda $4E,x
        adc #$18
        sta $51
        lda $3C,x
        adc #$00
        sta $3F
        lda $2A,x
        sta $2D
        lda $1A,x
        sta $1D
        lda #$0A
        sta $A4
        lda #$01
        sta $B9
        sta $0447
        lda #$30
        sta $C5
        lda #$FF
        sta $BF
        lda #$EA
        sta $0581
        ldy $60,x
        lda $AFB3,y
        sta $71,x
        eor #$FF
        asl a
        sta $74
        asl $057D
ib04c:
        rts
; --- Hand asm: bank4 $B04D init/update bodies ($B04D-$B114).
; $B04D (entry via prior slice bcs $B04D):
        lda $AF,x
        beq ib05a
        dec $AF,x
        cmp #$10
        bne ib05a
        jsr $DC91
ib05a:
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $60,x
        iny
        tya
        cmp $60,x
        beq ib07a
        lda $71,x
        clc
        adc #$08
        cmp #$11
        bcs ib07a
        lda $AF,x
        bne ib07a
        lda #$1F
        sta $AF,x
ib07a:
        lda $0504,x
        beq ib08d
        lda $12
        asl a
        asl a
        lda #$00
        rol a
        tay
        lda $AFB6,y
        sta $71,x
        rts
; $B08D:
ib08d:
        lda $12
        and #$01
        bne ib0a9
        lda $71,x
        cmp $AFB9,y
        beq ib0a9
        lda $71,x
        clc
        adc $AFB7,y
        sta $71,x
        bne ib0a9
        lda #$53
        sta $0504,x
ib0a9:
        rts
; $B0AA (entry via lda $B0AA,y table + word at $AA70):
        php
        sed
        php
        lda $12
        bne ib0b6
        lda #$D0
        sta $057E,x
ib0b6:
        lda $AF,x
        and #$7F
        bne ib0c1
        lda #$10
        sta $0504,x
ib0c1:
        lda $0504,x
        cmp #$01
        bne ib0d7
        jsr $DBCE
        bcs ib0d7
        lda #$06
        sta $87,y
        lda #$40
        sta $044C,y
ib0d7:
        lda $AF,x
        asl a
        asl a
        lda #$00
        rol a
        tay
        lda $B0AA,y
        sta $71,x
        jsr $DEBE
        jsr $9E17
        jsr $DE3D
        jsr $D6C1
        lda $A8,x
        and #$04
        beq ib0fb
        jsr $DAC1
        inc $AF,x
ib0fb:
        jmp $DC91
; $B0FE:
        lda #$00
        sta $0499
        lda #$F0
        sta $2A,x
        ldx #$01
        jsr $C2A6
        ldx $10
        cmp #$00
        bne ib114
        sta $B6,x
ib114:
        rts
; --- Hand asm: bank4 $B115 overlap + init/update bodies ($B115-$B1BE).
; $B115-$B11E overlap chunk (bpl $B10F + clc/$6B/clv pad bytes; entry mechanism unproven):
        .byte $10, $F8, $18, $6B, $B8, $18, $6B, $B8, $18, $B8
; $B11F:
        jsr $B20D
        jsr $B1DE
        lda #$18
        jsr $9C45
        jsr $DC91
        lda $050D
        bne ib153
        lda $0499
        jsr $D385
; $B138-$B13F $D385 table (4 words $B140/$B154/$B16A/$B1C8):
        .byte $40, $B1, $54, $B1, $6A, $B1, $C8, $B1
; $B140 ($D385 idx0 fallthrough):
        lda $0504,x
        bne ib153
        lda $051B,x
        and #$07
        tay
        lda $B117,y
        sta $4E,x
        inc $0499
ib153:
        rts
; $B154 ($D385 idx1):
        lda $2A,x
        cmp #$80
        bcc ib161
        dec $2A,x
        dec $2A,x
        dec $2A,x
        rts
ib161:
        lda #$A0
        sta $0504,x
        inc $0499
        rts
; $B16A ($D385 idx2):
        lda $0504,x
        .byte $F0, $50 ; beq $B1BF (next slice)
        and #$01
        bne ib180
        inc $2A,x
        lda $0504,x
        and #$20
        bne ib180
        dec $2A,x
        dec $2A,x
ib180:
        lda $0504,x
        sbc #$30
        cmp #$30
        bcs ib1be
        lda $0504,x
        and #$30
        bne ib1be
        lda $12
        lsr a
        bcc ib1be
        jsr $9BE5
        bcs ib1be
        lda #$04
        sta $87,y
        tya
        tax
        asl $77,x
        asl $77,x
        asl $0584,x
        asl $0584,x
        dec $30,x
        dec $30,x
        dec $30,x
        ldy $66,x
        lda $049A
        clc
        adc $B114,y
        sta $54,x
        ldx $10
ib1be:
        rts
; --- Hand asm: bank4 $B1BF init/update bodies ($B1BF-$B265).
; $B1BF (entry via prior slice beq $B1BF):
        lda #$80
        sta $0504,x
        inc $0499
        rts
; $B1C8 ($D385 idx3 via table at $B138):
        lda $2A,x
        cmp #$F0
        bcs ib1d3
        inc $2A,x
        inc $2A,x
        rts
ib1d3:
        lda #$00
        sta $0499
        lda #$60
        sta $0504,x
        rts
; $B1DE (entry via jsr at $B122):
        lda $12
        asl a
        bne ib1e3
ib1e3:
        jsr $EF11
        jsr $D6C1
        lda $A1,x
        cmp #$22
        beq ib1f6
        lda $C9
        bne ib1f6
        jsr $DE40
ib1f6:
        lda #$01
        cmp $B6,x
        beq ib20c
        sta $B6,x
        lda #$FF
        ldy $A1,x
        sta $6E1D,y
        sta $0504,x
        lsr a
        sta $040E,x
ib20c:
        rts
; $B20D (entry via jsr at $B11F):
        lda $0728
        bne ib225
        lda $072A
        beq ib23c
        lda #$FF
        sta $050D
        lda #$08
        sta $EB
        inc $0728
        bne ib23c
ib225:
        ldy $A1,x
        lda $6E1D,y
        bpl ib23e
        ldy $040E,x
        bne ib239
        lda #$80
        inc $B6,x
        lda #$80
        sta $EB
ib239:
        jsr $EF11
ib23c:
        pla
        pla
ib23e:
        rts
; $B23F (entry via word at $A9A1):
        ldy $A1,x
        lda $6E1D,y
        bmi ib260
        lda $0728
        beq ib250
        lda #$06
        jsr $9C45
ib250:
        jsr $EF11
        jsr $E617
        lda $12
        and #$40
        sta $0401,x
        jsr $9C8C
ib260:
        jsr $B20D
        jmp $B1E9
; --- Hand asm: bank4 $B266 tables + init/update bodies ($B266-$B361).
; $B266-$B290 data (adc $B266,y / lda $B276,y / adc $B285,x / lda $B288,x / ldx $B28C,y tables):
        .byte $00, $10, $20, $30, $40, $50, $60, $70, $00, $10, $20, $30, $40, $50, $60, $70
        .byte $00, $01, $02, $01, $00, $FF, $FE, $FF, $00, $01, $02, $01, $00, $FF, $FE, $FF
        .byte $10, $F0, $9E, $9C, $9A, $9C, $88, $76, $64, $76, $A5
; $B291 data (before $B292 entry):
        .byte $00
; $B292:
        sta $0D
        lda #$E8
        sec
        sbc $00
        bcc ib304
        lsr a
        lsr a
        lsr a
        lsr a
        and #$07
        sta $D9
        lda $0504,x
        sta $06
        ldx #$64
        ldy $0499
        cpy #$02
        bne ib2c3
        sbc #$30
        cmp #$30
        bcs ib2c3
        lda $06
        and #$30
        lsr a
        lsr a
        lsr a
        lsr a
        tay
        ldx $B28C,y
ib2c3:
        ldy #$48
        lda #$00
        sta $0E
ib2c9:
        tya
        pha
        ldy $0E
        lda $0D
        clc
        adc $B266,y
        sta $00
        lda $12
        lsr a
        lsr a
        lsr a
        and #$07
        clc
        adc $0E
        tay
        lda $B276,y
        ldy $0499
        cpy #$02
        bne ib2eb
        asl a
ib2eb:
        clc
        adc $CD
        sta $01
        pla
        tay
        cpy #$48
        bne ib2fb
        lda $01
        sta $049A
ib2fb:
        jsr $F1F4
        inc $0E
        dec $D9
        bpl ib2c9
ib304:
        ldx $10
        lda $0504,x
        sta $07
        lda $0D
        sta $00
        ldx $02
        lda $049A
        clc
        adc $B285,x
        sta $01
        ldx #$9A
        lda $0499
        cmp #$02
        bne ib339
        lda $07
        sec
        sbc #$30
        cmp #$30
        bcs ib339
        lda $07
        and #$30
        lsr a
        lsr a
        lsr a
        lsr a
        tax
        lda $B288,x
        tax
ib339:
        jmp $F0D7
; $B33C (entry via word at $A95D):
        asl $71,x
        rts
; $B33F-$B342 data (before $B343 entry):
        .byte $0C, $F4, $14, $EC
; $B343 (entry via word at $A9A3):
        jsr $B861
        bcs ib361
        ldx $00
        lda #$B0
        sta $2A,x
        lda #$0C
        sta $A1,x
        lda $051B,x
        and #$02
        adc $60,x
        tay
        lda $B33E,y
        sta $71,x
        ldx $10
ib361:
        rts
; --- Hand asm: bank4 $B362 init/update bodies ($B362-$B42B).
; $B362 (entry via word at $A9A5):
        jsr $DE3D
        jsr $D6C1
        lda $A8,x
        and #$04
        beq ib37b
        lda $2A,x
        and #$F8
        sta $2A,x
        lda #$F0
        sta $057E,x
        inc $AF,x
ib37b:
        jsr $DEBE
        lda $A8,x
        and #$03
        beq ib387
        jsr $E8EB
ib387:
        jmp $DEB8
; $B38A:
        inc $00
        lda $AF,x
        ldx #$B8
        lsr a
        bcc ib395
        ldx #$BC
ib395:
        jmp $B477
; $B398-$B3A7 data (adc $B398,y table in $B3A8 routine):
        .byte $00, $FE, $FC, $FA, $F8, $FA, $FC, $FE, $00, $02, $04, $06, $08, $06, $04, $02
; $B3A8 (entry via word at $AAA5):
        lda $AF,x
        lsr a
        lsr a
        sta $D9
        ldy $02
        lda $C9
        pha
        pha
        cpy #$01
        bne ib3c6
        lda $CD
        adc #$0F
        sta $01
        lda $C9
        asl a
        asl a
        and #$0F
        sta $C9
ib3c6:
        dey
        tya
        asl a
        asl a
        asl a
        adc $D9
        tay
        lda $01
        adc $B398,y
        sta $01
        ldy #$50
        ldx #$58
        jsr $B477
        lda $2A,x
        sta $00
        ldy $02
        pla
        sta $C9
        lda $CD
        sta $01
        cpy #$02
        bne ib3f9
        adc #$0F
        sta $01
        lda $C9
        asl a
        asl a
        and #$0F
        sta $C9
ib3f9:
        lda $81,x
        ldx #$5C
        asl a
        beq ib402
        ldx #$60
ib402:
        dey
        tya
        eor #$01
        asl a
        asl a
        asl a
        adc $D9
        tay
        lda $01
        adc $B398,y
        sta $01
        ldy #$60
        jsr $B477
        lda $12
        and #$10
        beq ib424
        inc $0260
        inc $0264
ib424:
        pla
        sta $C9
        lda #$48
        sta $91,x
        rts
; --- Hand asm: bank4 $B42C init/update bodies ($B42C-$B53A).
; $B42C (entry via word at $AA9F):
        lda $AF,x
        ldx #$1E
        cmp #$C0
        bcs ib436
        ldx #$1A
ib436:
        jmp $B477
; $B439 (entry via word at $AAA9):
        lda $01
        clc
        adc #$10
        sta $D9
        lda $02
        cmp #$01
        bne ib44f
        lda $CD
        sta $D9
        clc
        adc #$10
        sta $01
ib44f:
        lda $AF,x
        ldx #$A0
        cmp #$F0
        bcs ib459
        ldx #$AC
ib459:
        jsr $F1F4
        jsr $F1F4
        jsr $F0D7
        lda $D9
        sta $01
        lda $2A,x
        sta $00
        lda $AF,x
        ldx #$A6
        cmp #$F0
        bcs ib474
        ldx #$B2
ib474:
        jsr $F1F4
ib477:
        jsr $F1F4
        jmp $F0D7
; $B47D (entry via word at $A965):
        lda $4E,x
        clc
        adc #$04
        sta $4E,x
        rts
; $B485 (entry via word at $A9AD):
        jsr $D959
        jmp $D6C1
; $B48B (entry via word at $AA85):
        lda $C9
        and #$08
        bne ib4ac
        lda $00
        sta $0200,y
        lda $01
        sta $0203,y
        lda #$52
        sta $0201,y
        lda $12
        and #$04
        asl a
        asl a
        sec
        rol a
        asl a
        sta $0202,y
ib4ac:
        rts
; $B4AD (entry via jmp at $BAC8):
        lda #$06
        sta $0444,x
        jsr $BE8B
        jsr $BC4E
        jsr $E579
        jsr $B53B
        lda #$12
        jsr $9C45
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $00
        lda $12
        and #$1F
        beq ib4d6
        lda $00
        sta $60,x
ib4d6:
        lda $AF,x
        asl a
        sta $71,x
        beq ib4ec
        bcc ib4e0
        iny
ib4e0:
        lda $B0AA,y
        sta $71,x
        lda $12
        lsr a
        bcc ib4ec
        dec $AF,x
ib4ec:
        lda $0F
        bpl ib4f2
        eor #$FF
ib4f2:
        cmp #$60
        bcc ib4ff
ib4f6:
        lda $AF,x
        and #$7F
        ora #$10
        sta $AF,x
        rts
ib4ff:
        cmp #$40
        bcc ib511
        lda $12
        and #$3F
        bne ib510
        lda $051B,x
        and #$03
        bne ib4f6
ib510:
        rts
ib511:
        lda $051B,x
        and #$07
        ora $81,x
        ora $0504,x
        bne ib522
        lda #$2F
        jsr $B557
ib522:
        lda $AF,x
        asl a
        bne ib53a
        lda $051B,x
        and #$07
        bne ib53a
        jsr $B4F6
        lda $051B,x
        and #$80
        ora $AF,x
        sta $AF,x
ib53a:
        rts
; --- Hand asm: bank4 $B53B init/update bodies ($B53B-$B655).
; $B53B (entry via jsr at $B4BB):
        lda $81,x
        beq ib55c
        ldy $0504,x
        bne ib55c
        lda $81,x
        cmp #$02
        bne ib551
        dey
        sty $81,x
        lda #$20
        bne ib557
ib551:
        lda #$0F
        bne ib557
        lda #$0F
ib557:
        sta $0504,x
        inc $81,x
ib55c:
        rts
; --- Hand asm: bank4 $B55D data records ($B55D-$B5AD).
; Records ; next $B5AE.
        .byte $09, $0B, $0D, $0F, $11, $13, $15, $17, $A3, $09, $0B, $0D, $0F, $11, $13, $15
        .byte $17, $19, $09, $0B, $0D, $0F, $11, $13, $9F, $A1, $A3, $09, $0B, $0D, $1B, $1D
        .byte $1F, $21, $23, $A3, $29, $2B, $2D, $4E, $50, $62, $7C, $7E, $80, $18, $F8, $24
        .byte $28, $2C, $30, $34, $38, $2C, $20, $E4, $E0, $DC, $D8, $D4, $D0, $DC, $E8, $E8
        .byte $10, $08, $0C, $14, $1C, $20, $1C, $14, $0C, $04, $FC, $F8, $FC, $04, $0C, $10
        .byte $0C
; $B5AE (entry via words at $AE6C/$AEA3, jmp at $BD7A):
        lda $2A,x
        sta $00
        .byte $AD, $CD, $00 ; lda $00CD
        sta $01
        lda $60,x
        sta $02
        lda #$02
        ldy $040E,x
        beq ib5c5
        tya
        and #$03
ib5c5:
        sta $06
        ldy #$00
        lda $71,x
        ora $81,x
        beq ib600
        lda $0728
        beq ib600
        lda $AF,x
        ldy #$09
        and #$7F
        beq ib5e7
        and #$07
        sec
        sbc #$03
        cmp #$03
        bcs ib5e7
        ldy #$12
ib5e7:
        lda $6E3E
        bmi ib600
        lda $81,x
        beq ib600
        ldy #$24
        cmp #$02
        beq ib600
        ldy #$1B
        lda $12
        and #$08
        bne ib600
        ldy #$00
ib600:
        tya
        tax
        ldy #$60
        jsr $B72D
        jsr $B72D
        jsr $B72D
        ldx $10
        lda $6E3E
        bmi ib653
        lda $81,x
        cmp #$02
        .byte $F0, $3C ; beq $B656 (next slice)
        cmp #$01
        bne ib653
        lda $0504,x
        lsr a
        and #$07
        ldy $02
        cpy #$01
        bne ib62c
        eor #$07
ib62c:
        tay
        lda $C9
        bne ib653
        lda $2A,x
        clc
        adc $B59E,y
        sta $0240
        sta $0244
        lda $CD
        clc
        adc $B5A6,y
        sta $0243
        clc
        adc #$08
        sta $0247
        lda $C9
        bne ib653
        jmp $B709
ib653:
        jmp $B728
; --- Hand asm: bank4 $B656 init/update bodies ($B656-$B7A7).
; $B656 (entry via prior slice beq $B656):
        sty $05
        ldy $60,x
        .byte $AD, $CD, $00 ; lda $00CD
        clc
        adc $B589,y
        dey
        beq ib66c
        pha
        php
        pla
        eor #$01
        pha
        plp
        pla
ib66c:
        bcc ib671
ib66e:
        jmp $B728
ib671:
        ldy $C9
        bne ib66e
        ldy $05
        sta $0203,y
        sta $0207,y
        lda $01FE,y
        sta $0202,y
        sta $0206,y
        lda $2A,x
        sta $0200,y
        clc
        adc #$10
        sta $0204,y
        lda #$27
        sta $0201,y
        lda #$2F
        sta $0205,y
        lda $12
        lsr a
        and #$07
        tay
        lda $60,x
        cmp #$02
        bne ib6ac
        tya
        clc
        adc #$08
        tay
ib6ac:
        .byte $AD, $CD, $00 ; lda $00CD
        clc
        adc $B58C,y
        ldy $60,x
        dey
        beq ib6c0
        pha
        php
        pla
        eor #$01
        pha
        plp
        pla
ib6c0:
        bcc ib6c5
        jmp $B728
ib6c5:
        sta $0243
        clc
        adc #$08
        sta $0247
        ldy $60,x
        lda $12
        and #$01
        asl a
        asl a
        asl a
        adc $0243
        clc
        adc $B59B,y
        sta $0293
        clc
        adc #$10
        sta $0297
        lda #$BE
        sta $0291
        sta $0295
        lda $0242
        sta $0292
        sta $0296
        lda $2A,x
        clc
        adc #$12
        sta $0240
        sta $0244
        sta $0290
        sta $0294
        lda $0262
        ora #$03
        sta $0242
        sta $0246
        cmp #$40
        ldy #$BA
        lda #$BC
        sty $0241
        sta $0245
        bcc ib728
        sta $0241
        sty $0245
ib728:
        lda #$30
        sta $91,x
        rts
; $B72C:
        lda $B55D,x
        sta $0201,y
        lda $B55E,x
        sta $0205,y
        lda $B55F,x
        sta $0209,y
        lda #$00
        sta $05
        lda $02
        cmp #$01
        bne ib759
        lda $B55D,x
        sta $0209,y
        lda $B55F,x
        sta $0201,y
        lda #$40
        sta $05
ib759:
        lda $05
        ora $06
        sta $0202,y
        sta $0206,y
        sta $020A,y
        lda $C9
        and #$08
        bne ib771
        lda $00
        sta $0200,y
ib771:
        lda $C9
        and #$04
        bne ib77c
        lda $00
        sta $0204,y
ib77c:
        lda $C9
        and #$02
        bne ib787
        lda $00
        sta $0208,y
ib787:
        lda $00
        clc
        adc #$10
        sta $00
        lda $01
        sta $0203,y
        clc
        adc #$08
        sta $0207,y
        clc
        adc #$08
        sta $020B,y
        inx
        inx
        inx
        tya
        clc
        adc #$0C
        tay
        rts
; --- Hand asm: bank4 $B7A8 FF padding ($B7A8-$B7AF).
        .res $8, $FF
; --- Hand asm: bank4 $B7B0 dispatch routine + $B7D6/$B815/$B85F tick blocks ($B7B0-$B96C).
; $B7B0 dispatch word at $9571/$9581 ($9400 tables). Overlaps: $B7BE-$B7C4 table
; (jmp $EF03 byte0 doubles as adc $B7BE,x base), $B85F php/sed also lda/adc $B85F,y
; table, $B934-$B939 .byte zone (adc $B937,y / lda $B939,y bases; entry $B93A).
; $B7B0:
        lda #$02
        sta $02
        lda $12
        and #$03
        sta $03
        ldx #$5A
        jmp $EF03 ; $B7BE byte is also adc $B7BE,x table byte 0
        .byte $08, $F8, $00, $FF, $0C, $F4 ; $B7BF-$B7C4 overlap table (adc $B7C0,x / lda $B7C2,x)
; $B7C5:
        jsr $DC91
        dec $AF,x
        lda $AF,x
        cmp #$E0
        bcc iB7d6
        lsr a
        bcc iB814
        jmp $EF11
iB7d6:
        cmp #$D0
        bne iB807
        jsr $B9A4
        bcs iB807
        lda #$C0
        sta $30,y
        lda $60,x
        sta $66,y
        tax
        lda $54,y
        adc $B7BE,x
        sta $54,y
        lda $42,y
        adc $B7C0,x
        sta $42,y
        lda $B7C2,x
        sta $77,y
        sta $045E,y
        ldx $10
iB807:
        lda $AF,x
        cmp #$A0
        bcc iB81e
        cmp #$C0
        bcs iB815
        lsr a
        bcc iB81b
iB814:
        rts
; $B815:
iB815:
        jsr $DE40
        jmp $D6C1
iB81b:
        jmp $EF11
iB81e:
        lda $072C
        adc $051B,x
        sta $4E,x
        lda $072A
        adc #$00
        sta $3C,x
        lda #$00
        sta $040E,x
        rts
        ldx #$82
        lda $02
        eor #$03
        sta $02
        jmp $F0D7
        lda $C9
        bne iB85e
        jsr $E677
        lda $A8,x
        and #$20
        beq iB85e
        lda #$11
        sta $AF,x
        lda #$01
        sta $A1,x
        sta $C2,x
        lsr $040E,x
        lda $4E,x
        adc #$03
        sta $4E,x
iB85e:
        rts
; $B85F:
        php
        sed
        lda $12
        asl a
        ora $05C9
        bne iB872
        ldx #$05
iB86b:
        lda $B6,x
        beq iB876
        dex
        bpl iB86b
iB872:
        ldx $10
        sec
        rts
iB876:
        lda #$02
        sta $C2,x
        lsr a
        sta $B6,x
        sta $1A,x
        lsr a
        sta $040E,x
        lda $29
        sbc #$02
        sta $2A,x
        lda #$1C
        sta $A1,x
        lda $F7
        and #$03
        bne iB896
        lda $051B,x
iB896:
        and #$01
        tay
        lda $072C
        adc $B85F,y
        sta $4E,x
        lda $072A
        adc #$00
        sta $3C,x
        lda $B85F,y
        sta $71,x
        lda #$FF
        sta $BC,x
        sta $AF,x
        iny
        sty $60,x
        stx $00
        ldx $10
        rts
        jsr $DE40
        jsr $D6C1
        inc $AF,x
        lda $AF,x
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        bcs iB8f0
        lda $AF,x
        and #$3F
        bne iB8ed
        lda $60,x
        sta $05
        pha
        jsr $DC91
        iny
        cpy $05
        bne iB8ea
        jsr $DBCE
        bcs iB8ea
        lda #$01
        sta $87,y
iB8ea:
        pla
        sta $60,x
iB8ed:
        jmp $DEB8
iB8f0:
        and #$01
        tay
        lda $B85F,y
        sta $057E,x
        jmp $DEC8
        lda $A1,x
        sec
        sbc #$15
        sta $60,x
        rts
        ldx #$16
        jmp $9EBA
        lda $AF,x
        and #$03
        beq iB929
        ldy #$04
        lda $12
        and #$10
        bne iB919
        ldy #$FC
iB919:
        tya
        sta $057E,x
        jsr $DEC8
        jsr $DEB8
        jsr $DE3D
        jsr $D6C1
iB929:
        lda $AF,x
        and #$03
        jsr $D385
        .byte $3C ; $D385 index
        lda $B96D,y
        .byte $7C, $B9, $91, $B9, $F0, $00 ; $B934-$B939 overlap zone (adc $B937,y / lda $B939,y)
; $B93A:
        cpx #$20
        lda $0504,x
        bne iB96c
        ldy $5F
        lda $072C
        adc $B937,y
        sta $4E,x
        lda $072A
        adc #$00
        sta $3C,x
        lda $B939,y
        sta $71,x
        lda #$7D
        sta $2A,x
        sty $81,x
        sty $60,x
        lda #$10
        ldy $70
        bne iB967
        lda #$50
iB967:
        sta $0504,x
        inc $AF,x
iB96c:
        rts
; --- Hand asm: bank4 $B96D-$BA53 tick blocks ($B96D-$BA53).
; $B979 rts byte is also adc $B979,y table byte 0. Overlap table $BA18-$BA1F
; (jmp $DC91 byte0 at $BA17 doubles as adc $BA17,y base; lda $BA19,y/adc $BA1C,y/
; cmp $BA1E,y read the same bytes). $BA53 rts is bne target at $BA29.
; $B96D:
        lda $0504,x
        bne iB979
        lda #$40
        sta $0504,x
        inc $AF,x
iB979:
        rts ; also adc $B979,y table byte 0
        ora ($FF,x)
        lda $0504,x
        beq iB98e
        dec $2A,x
        ldy $81,x
        lda $71,x
        clc
        adc $B979,y
        sta $71,x
        rts
iB98e:
        inc $AF,x
        rts
; $B991:
        lda $C9
        beq iB99c
        lda #$BF
        sta $0504,x
        inc $AF,x
iB99c:
        lda $12
        and #$2F
        ora $A8,x
        bne iB9be
        jsr $DBCE
        bcs iB9be
        lda #$07
        sta $87,y
        lda #$FF
        sta $044C,y
        lda #$00
        sta $045E,y
        sta $77,y
        sta $0584,y
iB9be:
        rts
; $B9BF:
        jsr $EF11
        inc $AF,x
        lda $AF,x
        and #$3F
        bne iB9f3
        jsr $DBCE
        bcs iB9f3
        lda #$08
        sta $87,y
        lda $4E,x
        adc #$04
        sta $54,y
        lda $30,y
        adc #$12
        sta $30,y
        lda #$00
        sta $77,y
        sta $0584,y
        lda $051B,x
        and #$07
        sta $044C,y
iB9f3:
        rts
; $B9F4:
        lda $29
        sbc #$20
        sta $2A,x
        ldy $5F
        lda $072C
        adc $BA17,y
        sta $4E,x
        lda $072A
        adc #$00
        sta $3C,x
        lda $BA19,y
        sta $71,x
        jsr $DAC7
        sta $AF,x
        jmp $DC91 ; $BA17 byte is also adc $BA17,y table byte 0
        .byte $EF, $00, $F0, $10, $02, $FE, $30, $D0 ; $BA18-$BA1F overlap table (lda $BA19,y / adc $BA1C,y / cmp $BA1E,y)
; $BA20:
        lda $C9
        and #$0C
        beq iBa2e
        lda $05C9
        bne iBa53
        jsr $B9F4
iBa2e:
        jsr $DA02
        lda $AF,x
        and #$01
        tay
        lda $057E,x
        clc
        adc $BA1C,y
        sta $057E,x
        cmp $BA1E,y
        bne iBa47
        inc $AF,x
iBa47:
        jsr $DEC8
        jsr $DEB8
        jsr $DE40
        jmp $D6C1
iBa53:
        rts
; --- Hand asm: bank4 $BA54 tick blocks (queued $B9F4 draft, from $BA54) ($BA54-$BB54).
; $BA54 php/sed also lda $BA54,y table; $BAC0 rts also lda $BAC0,x table base.
; $B9F4-$BA53 span already integrated via the $B96D draft above (overlap
; resolution: single copy taken); this slice resumes at $BA54.
; $BA54:
        php
        sed
        php
        lda $12
        bne iBa60
        lda #$D0
        sta $057E,x
iBa60:
        lda $AF,x
        cmp #$D8
        bcs iBa6d
        and #$1F
        bne iBa6d
        jsr $BC23
iBa6d:
        lda $0504,x
        cmp #$01
        bne iBa90
        sta $81,x
        jsr $DBCE
        bcs iBa90
        lda #$06
        sta $87,y
        lda #$D5
        sta $0584,y
        lda $77,y
        asl a
        lda $77,y
        ror a
        sta $77,y
iBa90:
        lda $AF,x
        asl a
        asl a
        lda #$00
        rol a
        tay
        lda $BA54,y
        sta $71,x
        jsr $DEBE
        inc $AF,x
        jsr $EA32
        lda $A8,x
        and #$04
        beq iBaae
        jsr $DAC1
iBaae:
        jsr $9E17
        jsr $DE3D
        jsr $D6C1
        lda $12
        and #$0F
        bne iBac0
        jmp $DC91
iBac0:
        rts ; also lda $BAC0,x table base
        beq iBad3
        lda $0706
        beq iBacb
        jmp $B4AD
iBacb:
        jsr $BE8B
        jsr $BC4E
        lda #$06
iBad3:
        ldy $0706
        beq iBada
        lda #$12
iBada:
        jsr $BB71
        lda $12
        and #$7F
        bne iBafa
        jsr $DBCE
        bcs iBafa
        lda #$02
        sta $87,y
        lda $30,y
        sbc #$08
        sta $30,y
        lda #$02
        sta $0584,y
iBafa:
        lda $05DE
        .byte $D0, $56 ; bne $BB55 (out of slice)
        lda $A8,x
        and #$20
        beq iBb54
        lda $81,x
        cmp #$02
        beq iBb54
        lda #$10
        sta $05DE
        jsr $B869
        bcs iBb54
        ldy $00
        lda $2A,x
        sbc #$0C
        sta $2A,y
        lda $4E,x
        sta $4E,y
        lda $3C,x
        sta $3C,y
        lda $60,x
        sta $60,y
        lda #$22
        sta $A1,y
        lda #$00
        sta $0444,y
        sta $AF,y
        lda #$D0
        sta $057E,y
        sta $C2,y
        lda $60,x
        tax
        lda $BAC0,x
        sta $71,y
        ldx $10
        lda $81,x
        sta $81,y
        inc $81,x
iBb54:
        rts
; --- Hand asm: bank4 $BB55-$BC10 tick blocks ($BB55-$BC10).
; $BB55 fallthrough after $BB54 rts (bne $BB55 byte-encoded there);
; $BB71 jsr $BADA in prior slice. $BA53 table read at $BBA6 (prior slice).
; $BB55:
        lda $12
        and #$03
        bne iBb5e
        dec $05DE
iBb5e:
        rts
; $BB5F:
        jsr $BE8B
        jsr $BC4E
        jsr $E579
        jsr $BC11
        lda $12
        bne iBb6f
iBb6f:
        lda #$04
; $BB71:
        jsr $9C45
        lda $60,x
        pha
        jsr $DC91
        iny
        sty $01
        pla
        sta $00
        lda $A1,x
        cmp #$20
        bne iBb8a
        lda $81,x
        bne iBb90
iBb8a:
        lda $12
        and #$1F
        beq iBb94
iBb90:
        lda $00
        sta $60,x
iBb94:
        lda #$00
        sta $71,x
        lda $AF,x
        asl a
        beq iBbb2
        bcc iBba0
        iny
iBba0:
        lda $01
        cmp $60,x
        bne iBbc4
        lda $BA53,y
        sta $71,x
        lda $12
        lsr a
        bcc iBbb2
        dec $AF,x
iBbb2:
        lda $0F
        bpl iBbb8
        eor #$FF
iBbb8:
        cmp #$60
        bcc iBbc5
iBbbc:
        lda $AF,x
        and #$7F
        ora #$10
        sta $AF,x
iBbc4:
        rts
iBbc5:
        cmp #$20
        bcc iBbd7
        lda $12
        and #$3F
        bne iBbd6
        lda $051B,x
        and #$03
        bne iBbbc
iBbd6:
        rts
iBbd7:
        lda $A1,x
        cmp #$20
        bne iBbf8
        lda $051B,x
        and #$07
        ora $81,x
        bne iBbf8
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $60,x
        iny
        tya
        cmp $60,x
        bne iBbf8
        jsr $BC23
iBbf8:
        lda $AF,x
        asl a
        bne iBc10
        lda $051B,x
        and #$07
        bne iBc10
        jsr $BBBC
        lda $051B,x
        and #$80
        ora $AF,x
        sta $AF,x
iBc10:
        rts
; --- Hand asm: bank4 $BC11-$BDCD tick blocks ($BC11-$BDCD).
; $BC11 jsr $BB68 (prior slice); $BC23 jsr $9689/$972B/$BA6A/$BBF5. Overlaps:
; $BC76-$BC80 .byte table (lda $BC76,y at $BC89; code $BC81), $BCE4-$BCEB .byte table
; (cmp $BCE4,y/adc $BCE6,y/lda $BCE8,y/lda $BCEC,y; code $BCEC), $BD73-$BD74 .byte.
; $BC11:
        lda $81,x
        beq iBc2a
        ldy $0504,x
        bne iBc2a
        lda $81,x
        cmp #$02
        bne iBc23
        dey
        sty $81,x
iBc23:
        inc $81,x
        lda #$0F
        sta $0504,x
iBc2a:
        rts
        jsr $DC91
        lda $0F
        adc #$25
        cmp #$4A
        bcc iBc3d
        lda #$40
        sta $05DE
        bcs iBc48
iBc3d:
        inc $05DE
        lda $05DE
        and #$40
        bne iBc48
        iny
iBc48:
        lda $BA54,y
        sta $71,x
        rts
        jsr $EF11
        jsr $9E17
        jsr $E617
        jsr $DE3D
        jsr $D6C1
        lda #$01
        cmp $B6,x
        beq iBc75
        sta $B6,x
        lda #$FF
        ldy $A1,x
        sta $6E1D,y
        sta $0504,x
        lsr a
        sta $040E,x
        pla
        pla
iBc75:
        rts
; --- Hand asm: bank4 $BC76 data records ($BC76-$BC80).
; Records ; next $BC81.
        .byte $30, $90, $CB, $CD, $32, $35, $07, $11, $20, $A1, $BC
; $BC81:
        ldy #$00
        lda $0706
        beq iBc89
        iny
iBc89:
        lda $BC76,y
        sta $C2,x
        lda $BC78,y
        sta $6DF6
        lda $BC7A,y
        sta $6E1A
        lda $BC7C,y
        sta $6E3E
        rts
        ldx #$01
        jsr $C2A6
        ldx $10
        cmp #$00
        bne iBcaf
        sta $B6,x
        rts
; $BCAF:
iBcaf:
        lda #$02
        sta $0444,x
        lda #$07
        ldy $A1,x
        sta $6E1D,y
        rts
        jsr $DA02
        jsr $DE3D
        jsr $D6C1
        lda $A8,x
        and #$04
        beq iBcd5
        jsr $DAC1
        lda #$F0
        sta $057E,x
        inc $AF,x
; $BCD5:
iBcd5:
        jsr $DEBE
        lda $A8,x
        and #$03
        beq iBce1
        jsr $E8EB
iBce1:
        jmp $DEB8
; --- Hand asm: bank4 $BCE4 data records ($BCE4-$BCEB).
; Records ; next $BCEC.
        .byte $18, $E8, $01, $FF, $06, $FA, $00, $FF
; $BCEC:
        cpx #$F0
        sed
        jsr $EF11
        jsr $E4D9
        jsr $D6C1
        jsr $DEB8
        lda $2A,x
        ldy $AF,x
        cpy #$03
        bcs iBd24
        cmp #$C4
        bcc iBd21
        lda #$30
        sta $0504,x
        inc $AF,x
        lda $BCEC,y
        sta $057E,x
        lda #$10
        sta $EE
        lda #$C3
        sta $2A,x
        lda $71,x
        asl a
        ror $71,x
iBd21:
        jmp $DEBE
iBd24:
        ldy $0444,x
        bne iBd3e
        cmp #$70
        bcc iBd3e
        lda #$00
        sta $71,x
        sta $057E,x
        ldy $0504,x
        bne iBd3d
        dec $2A,x
        dec $2A,x
iBd3d:
        rts
iBd3e:
        sta $0444,x
        jsr $DEC8
        lda $AF,x
        and #$01
        tay
        lda $057E,x
        clc
        adc $BCE6,y
        sta $057E,x
        cmp $BCE4,y
        bne iBd5a
        inc $AF,x
iBd5a:
        lda $12
        bne iBd66
        jsr $DC91
        lda $BCE8,y
        sta $71,x
iBd66:
        inc $0401,x
        lda $0401,x
        asl a
        bne iBd72
        jsr $9BE5
iBd72:
        rts
        .byte $FC
        .byte $04
; $BD75:
        lda $0706
        beq iBd7d
        jmp $B5AE
iBd7d:
        ldy #$50
        lda $AF,x
        ldx #$6C
        and #$7F
        beq iBd92
        and #$07
        sec
        sbc #$03
        cmp #$03
        bcs iBd92
        ldx #$70
iBd92:
        jsr $F1F4
        jsr $F0D7
        lda $C9
        and #$0C
        bne iBd72
        lda $01F0,y
        sec
        sbc #$0C
        adc $05DE
        sta $00
        ldy #$60
        jsr $BDD6
        lda $6E3E
        bmi iBdcd
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $60,x
        iny
        tya
        cmp $60,x
        beq iBdcd
        lda $0262
        eor #$40
        sta $0262
        sta $0266
iBdcd:
        rts
; --- Hand asm: bank4 $BDCE-$BEF5 tick blocks ($BDCE-$BEF5).
; $BDCE entry (fallthrough after $BDCD rts in prior slice is unreachable; entry
; unproven). Overlaps: $BDDB-$BDDD adc $BD72,x bytes also lda $0185,x entry at $BDDD;
; $BDEB-$BDEE .byte zone (adc $BDEA,y table at $BE73 reads $BDEA byte of jmp $F0D7).
; $BDCE:
        pla
        .byte $80
        ldy $81,x
        lda $BDCE,y
        tay
; $BDD6:
        ldx $02
        lda $01
        clc
        .byte $7D, $72 ; adc $BD72,x overlap (entry $BDDD: lda $0185,x)
; $BDDD:
        lda $0185,x
        ldx $10
        lda $81,x
        asl a
        adc #$74
        tax
        jmp $F0D7 ; $BDEA byte is also adc $BDEA,y table byte 0
        .byte $10, $F0, $98, $48 ; $BDEB-$BDEE overlap zone
        jsr $DC91
        pla
        tay
        lda $04A0,x
        sta $0E
        lda #$00
        sta $0D
        lda $057E,x
        beq iBe18
        ldx #$34
        asl a
        bcs iBe31
        lda $0E
        beq iBe13
        lda $0F
        adc #$30
        cmp #$60
        bcs iBe2f
iBe13:
        ldx #$38
        jmp $BE31
iBe18:
        lda $81,x
        ldx #$3C
        cmp #$02
        bcs iBe31
        lsr a
        bcc iBe27
        lda #$16
        sta $0D
iBe27:
        ldx #$2C
        lda $12
        and #$08
        beq iBe31
iBe2f:
        ldx #$30
iBe31:
        stx $D9
        txa
        clc
        adc $0D
        tax
        jsr $F1F4
        jsr $F0D7
        lda $D9
        cmp #$38
        bne iBe57
        lda $01F2,y
        and #$3F
        sta $01F2,y
        sta $01FA,y
        ora #$40
        sta $01F6,y
        sta $01FE,y
iBe57:
        lda $81,x
        cmp #$02
        bne iBe7a
        lda $C9
        ora $057E,x
        bne iBe7a
        tya
        pha
        ldy $60,x
        lda $01
        adc $BDEA,y
        sta $01
        lda $2A,x
        sta $00
        pla
        tay
        ldx #$40
        jmp $F0D7
iBe7a:
        rts
        lda $AF,x
        ldx #$1A
        cmp #$D3
        bcs iBe85
        ldx #$1E
iBe85:
        jsr $F1F4
        jmp $F0D7
; $BE8B:
        lda $0728
        bne iBe9c
        lda $072A
        beq iBef0
        lda #$08
        sta $EB
        inc $0728
iBe9c:
        ldy $A1,x
        lda $6E1D,y
        bpl iBef5
        ldy $040E,x
        bne iBef0
        inc $B6,x
        lda #$0A
        sta $D9
        lda $10
        pha
        ldx #$05
iBeb3:
        stx $10
        lda #$00
        sta $87,x
        lda $B6,x
        beq iBee5
        cmp #$01
        bne iBee5
        inx
        ldy #$01
        jsr $F27D
        ldx $10
        ldy $D9
        bne iBee2
        lda $C9
        and #$88
        bne iBee5
        ldy $A1,x
        lda $6E41,y
        ldy #$09
        and #$A0
        bmi iBee5
        beq iBee2
        ldy #$01
iBee2:
        jsr $E726
iBee5:
        dex
        bpl iBeb3
        pla
        sta $10
        tax
        lda #$80
        sta $EB
iBef0:
        pla
        pla
        jmp $EF11
iBef5:
        rts
; --- Hand asm: bank4 $BEF6-$BF5F final code + table ($BEF6-$BF5F).
; $BEF6 jsr $974B/$98B9/$AD94. $BEFD-$BEFF .byte $FF lead-in (3B). $BF00 table:
; 24x4-byte groups, byte0 always $0F (reader bank7 $CE4C lda $BF00,y loop).
; $BEF6:
        lda $ED
        ora #$40
        sta $ED
        rts
        .byte $FF, $FF, $FF ; $BEFD-$BEFF lead-in
; --- Hand asm: bank4 $BF00 data records ($BF00-$BF5F).
; Records ; next $BF60.
        .byte $0F, $30, $12, $16, $0F, $00, $10, $30, $0F, $00, $16, $30, $0F, $3C, $1C, $0C
        .byte $0F, $30, $12, $16, $0F, $0C, $1C, $3C, $0F, $0C, $16, $30, $0F, $26, $16, $06
        .byte $0F, $30, $12, $16, $0F, $0F, $06, $26, $0F, $06, $16, $30, $0F, $34, $24, $04
        .byte $0F, $30, $12, $16, $0F, $0F, $03, $23, $0F, $03, $16, $30, $0F, $37, $27, $07
        .byte $0F, $30, $12, $16, $0F, $0F, $0A, $2A, $0F, $0A, $16, $30, $0F, $32, $22, $02
        .byte $0F, $30, $12, $16, $0F, $0F, $05, $25, $0F, $05, $16, $30, $0F, $30, $10, $00
; --- Hand asm: bank4 $BF60 FF padding ($BF60-$BF6F).
        .res $10, $FF
; --- Hand asm: bank4 $BF70 reset tail ($BF70-$BFFF).
; Byte-identical mirror of the bank1 $BF70 tail (shared reset/vector code).
; $BF70 reset entry (RESET vector):
        sei
        cld
        ldx #$00
        stx $2000
        inx
ibf77:
        lda $2002
        bpl ibf77
        dex
        beq ibf77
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
        beq ibfcc
        lda $0769
ibfcc:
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
        .res $1A, $FF
        .word $C07B, $BF70, $FFF0

