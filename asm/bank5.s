; --- Hand asm: bank5 $8000 data + $80EE/$812F $D385 routines + tables + $817E routine ($8000-$818E).
; $8107-$812E $D385 table1 (19 words $81AD-$824F; $812F txa overlap byte kept as data),
; $8133-$8152 $D385 table2 (16 words $826A-$82B7); $8177 table bytes overlap $817B entry.
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $0F, $30
        .byte $12, $16, $0F, $07, $27, $37, $0F, $27, $16, $0F, $0F, $30, $10, $00, $0F, $30
        .byte $12, $16, $0F, $07, $27, $37, $0F, $07, $16, $30, $0F, $3C, $1C, $0C, $0F, $30
        .byte $12, $16, $0F, $00, $10, $30, $0F, $36, $16, $07, $0F, $23, $03, $0F, $0F, $30
        .byte $12, $16, $0F, $07, $27, $37, $0F, $07, $16, $30, $0F, $23, $13, $03, $0F, $30
        .byte $12, $16, $0F, $17, $07, $08, $0F, $29, $19, $09, $0F, $30, $1C, $0C, $21, $30
        .byte $12, $16, $21, $37, $18, $0F, $21, $29, $1C, $0C, $21, $30, $1C, $0C, $03, $30
        .byte $12, $16, $03, $19, $09, $0F, $03, $27, $16, $0F, $03, $30, $00, $0F, $21, $30
        .byte $12, $16, $21, $37, $18, $0F, $21, $30, $11, $01, $21, $30, $1C, $0C, $0F, $30
        .byte $12, $16, $0F, $12, $01, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $06, $16, $30, $FF, $02, $21, $30, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $07, $16, $36, $FF, $00, $26, $30, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $04, $14, $30, $FF, $28, $08, $30, $FF, $18
        .byte $36, $2A, $FF, $16, $27, $30, $FF, $0F, $0F, $0F, $FF, $0F, $0F, $0F, $FF, $01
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
        bne j8103
        txa
        clc
        adc #$0F
        tax
j8103:
        txa
        jsr $D385
; $8107-$812E $D385 table1 ($812F txa byte included):
        .byte $AD, $81, $AD, $81, $AD, $81, $AD, $81, $AD, $81, $AD, $81, $AD, $81, $B3, $81
        .byte $B3, $81, $B3, $81, $B3, $81, $B3, $81, $D1, $81, $D1, $81, $D7, $81, $1F, $82
        .byte $1F, $82, $1F, $82, $1F, $82, $4F, $82, $8A
        jsr $D385
; $8133-$8152 $D385 table2:
        .byte $6A, $82, $6E, $82, $72, $82, $72, $82, $72, $82, $56, $82, $8F, $82, $B1, $82
        .byte $B7, $82, $9E, $82, $7E, $82, $B7, $82, $B7, $82, $B7, $82, $B7, $82, $B7, $82
        .byte $42, $42, $4C, $4C, $42, $42, $4C, $4C, $4C, $40, $40, $4C, $88, $40, $40, $4C
        .byte $4C, $88, $40, $40, $48, $C5, $40, $40, $48, $48, $C5, $40, $40, $4C, $4C, $40
        .byte $40, $4C, $4C, $4C
; $8177 table bytes ($817B ldx $010C overlap entry via bank7 $C819 table):
        .byte $53, $5C, $65, $6E, $AE, $0C, $01
; $817E (fallthrough from $817B overlap entry):
        lda $8177,x
        sta $0C
        lda #$81
        sta $0D
        ldy #$08
        lda ($0C),y
        sta $010D
        rts
; --- Hand asm: bank5 $818F tables + $81AD-$82C6 routines ($818F-$82C6).
; $818F/$8190 pair table (lda $818F,x / lda $8190,x at $820E/$8219);
; $81AD/$81AE pair table overlaps code (lda $81AD,x / lda $81AE,x at $8209/$8214).
        .byte $4D, $4D, $4C, $4C, $4E, $4E, $C6, $C6, $48, $48, $85, $85, $50, $50, $45, $4F
        .byte $4C, $4C, $C0, $C1, $49, $49, $4E, $4E, $4E, $4E, $82, $82, $46, $47
; $81AD (also $81AD,x/$81AE,x table base; $81AE is mid-jsr byte):
        jsr $8201
        jmp $81BE
; $81B3:
        jsr $81AD
        lda $00
        sta $0112
        jsr $DF4C
; $81BE (fallthrough from $81B3 / jmp at $81B0):
        lda $0731
        and #$0F
        tax
        jsr $C944
j81c7:
        lda $0112
        jsr $DEE7
        dex
        bpl j81c7
        rts
; $81D1:
        jsr $8201
        jmp $81EE
; $81D7:
        jsr $8201
        jsr $C944
        lda $0112
        jsr $DF56
        sta $0730
        dec $0731
        lda $00
        sta $0112
; $81EE (fallthrough from $81D7 / jmp at $81D4):
        lda $0731
        and #$0F
        tax
        jsr $C944
j81f7:
        lda $0112
        jsr $DF56
        dex
        bpl j81f7
        rts
; $8201:
        txa
        asl a
        tax
        ldy #$01
        lda ($D4),y
        asl a
        lda $81AD,x
        bcs j8211
        lda $818F,x
j8211:
        sta $0112
        lda $81AE,x
        bcs j821c
        lda $8190,x
j821c:
        sta $00
        rts
; $821F:
        lda $0730
        and #$0F
        ora #$A0
        sta $0730
        lda #$83
        sta $0112
j822e:
        lda $0731
        and #$0F
        tax
        jsr $C944
j8237:
        lda $0112
        jsr $DEE7
        dex
        bpl j8237
        lda #$84
        sta $0112
        jsr $DF4C
        and #$F0
        cmp #$D0
        bcc j822e
        rts
; $824F:
        lda $010A
        sta $0757
        rts
; $8256:
        lda $010A
        sta $0758
        rts
; $825D (entry unproven in bank5: no jsr/jmp xref, no bank5 word):
        jsr $C944
        lda #$40
        jsr $DF56
        lda #$40
        sta ($0E),y
        rts
; $826A:
        ldx #$00
        beq j8280
; $826E:
        ldx #$01
        bne j8280
; $8272:
        ldx #$02
        bne j8280
; $8276 table bytes (lda $8276,x / lda $827A,x at $8283/$8289):
        .byte $80, $44, $43, $4A, $81, $42, $42, $4B
; $827E:
        ldx #$03
j8280:
        jsr $C944
        lda $8276,x
        jsr $DF56
        lda $827A,x
        sta ($0E),y
        rts
; $828F:
        jsr $C944
j8292:
        lda #$40
        jsr $DF56
        and #$F0
        cmp #$D0
        bcc j8292
        rts
; $829E:
        jsr $C944
        ldx #$01
        lda #$86
        jmp $82AA
j82a8:
        lda #$87
        sta ($0E),y
        iny
        dex
        bpl j82a8
        rts
; $82B1:
        ldx #$00
        beq j82b9
; $82B5 table bytes (lda $82B5,x at $82C1):
        .byte $C3, $C4
; $82B7:
        ldx #$01
j82b9:
        jsr $C944
        lda #$C2
        sta ($0E),y
        iny
        lda $82B5,x
        sta ($0E),y
        rts
; --- Hand asm: bank5 $82C7 tables records ($82C7-$838F).
; Records $834E/$838E; next $8390.
        .byte $F4, $F4, $F4, $F4, $F0, $F0, $F1, $F1, $68, $69, $69, $68, $38, $39, $3A, $3B
        .byte $34, $35, $36, $37, $68, $7C, $69, $7C, $8E, $8F, $90, $91, $A5, $A5, $A6, $A6
        .byte $9A, $9B, $9A, $9B, $64, $65, $65, $64, $40, $41, $42, $43, $48, $49, $4A, $4B
        .byte $64, $65, $65, $64, $78, $79, $78, $79, $BA, $BB, $BC, $BD, $7D, $69, $7D, $68
        .byte $92, $93, $92, $93, $6A, $6C, $6B, $6D, $6C, $6E, $6D, $6F, $9E, $9F, $9E, $9F
        .byte $98, $99, $98, $99, $FE, $FE, $FE, $FE, $7F, $FE, $7F, $FE, $02, $06, $03, $06
        .byte $04, $06, $05, $06, $63, $63, $63, $63, $84, $84, $86, $86, $84, $85, $86, $87
        .byte $B3, $B4, $B5, $B6, $B5, $B6, $B7, $B8, $B7, $B8, $F4, $F4, $7E, $7E, $7E, $7E
        .byte $5C, $5D, $5E, $5F, $4C, $88, $C5, $40, $60, $0E, $08, $D6, $08, $50, $01, $55
        .byte $02, $D1, $0E, $D2, $08, $50, $01, $55, $02, $D1, $0E, $D2, $08, $50, $01, $55
        .byte $02, $D1, $0E, $D2, $08, $50, $01, $55, $02, $D1, $0E, $A1, $25, $82, $06, $F0
        .byte $50, $81, $06, $D6, $08, $50, $01, $55, $02, $D1, $0E, $80, $D2, $81, $D2, $D1
        .byte $08, $50, $01, $55, $02, $D1, $0E, $1A, $60
; --- Hand asm: bank5 $8390 records records ($8390-$84C1).
; Records $83A8/$83D8/$8406/$8430/$8472/$849A/$84B6; next $84C2.
        .byte $3E, $C8, $DC, $0C, $D2, $0A, $D2, $00, $10, $AF, $A0, $4F, $4D, $14, $51, $F4
        .byte $12, $A2, $A0, $41, $D2, $07, $D1, $0F, $30, $60, $04, $08, $10, $2F, $24, $F4
        .byte $D4, $03, $24, $F5, $D4, $02, $10, $2F, $24, $F6, $D4, $01, $24, $F7, $D4, $08
        .byte $D4, $0E, $03, $06, $F0, $50, $B0, $90, $01, $06, $B0, $90, $D4, $08, $D4, $01
        .byte $10, $2F, $24, $F7, $D4, $02, $24, $F6, $2E, $60, $0E, $08, $84, $23, $D4, $08
        .byte $20, $30, $30, $30, $80, $70, $11, $29, $61, $70, $D1, $07, $D8, $08, $F0, $1F
        .byte $D3, $0E, $D9, $08, $D1, $0E, $F3, $1F, $D7, $08, $D1, $0E, $F8, $14, $D1, $08
        .byte $D4, $07, $10, $27, $D2, $06, $2A, $60, $0E, $08, $D2, $00, $74, $31, $44, $31
        .byte $90, $31, $74, $31, $44, $31, $90, $31, $74, $31, $44, $31, $90, $31, $74, $31
        .byte $44, $31, $90, $31, $74, $31, $44, $31, $90, $31, $D4, $07, $E3, $00, $DE, $0F
        .byte $42, $60, $0D, $08, $D2, $00, $50, $9F, $E1, $00, $52, $B3, $D4, $0D, $D6, $0C
        .byte $D2, $0A, $90, $33, $A0, $33, $72, $3F, $80, $31, $D2, $08, $B0, $06, $B1, $06
        .byte $B1, $06, $B1, $06, $B1, $06, $B1, $06, $B1, $06, $B1, $06, $B1, $06, $B1, $06
        .byte $B1, $06, $B1, $06, $D1, $0A, $80, $31, $90, $33, $A0, $33, $D4, $0C, $D2, $0E
        .byte $D8, $0F, $28, $60, $0E, $08, $E1, $00, $D0, $08, $E2, $00, $D0, $0E, $D2, $0C
        .byte $D2, $0A, $90, $99, $D2, $08, $70, $97, $52, $95, $26, $D8, $21, $D8, $D1, $0E
        .byte $A5, $21, $82, $06, $F0, $50, $81, $06, $D1, $0F, $1C, $60, $0F, $08, $E1, $00
        .byte $D0, $08, $7F, $21, $50, $0A, $E2, $00, $D0, $0E, $DA, $0F, $70, $BC, $90, $BB
        .byte $0D, $06, $F0, $50, $01, $06, $0C, $60, $80, $08, $E1, $00, $82, $F2, $E2, $00
        .byte $7D, $F3
; --- Hand asm: bank5 $84C2 FF padding ($84C2-$84CF).
        .res $E, $FF
; --- Hand asm: bank5 $84D0 record + $8500 pointers/routine + $851A table ($84D0-$85A0).
; $84D0 record chunk; $8500 ptr words ($82C7/$830B/$832F); $850C tail routine (cmp $834B,y at $8516).
        .byte $02, $30, $12, $16, $02, $0F, $28, $38, $02, $27, $17, $0F, $02, $30, $10, $00
; $84E0-$84F0 FF padding:
        .res $11, $FF
        .byte $00, $10, $30
; $84F4-$84FF FF padding:
        .res $C, $FF
        .byte $C7, $82, $C7, $82, $0B, $83, $2F, $83, $FF, $FF, $FF, $FF, $48
; $850D (fallthrough from $850C pha overlap entry):
        and #$C0
        clc
        rol a
        rol a
        rol a
        tay
        dey
        pla
        cmp $834B,y
        rts
; $851A table ($851A-$85A0):
        .byte $00, $00, $00, $00, $4E, $50, $83, $00, $00, $1F, $86, $81, $86, $A8, $83, $A9
        .byte $86, $06, $84, $81, $86, $A8, $83, $A9, $86, $FB, $8A, $0A, $8A, $4E, $83, $30
        .byte $84, $0A, $8A, $72, $84, $81, $86, $DB, $86, $9A, $84, $9A, $84, $9A, $84, $15
        .byte $8B, $FB, $8A, $81, $86, $A8, $83, $FB, $8A, $9A, $84, $0A, $8A, $D8, $89, $0A
        .byte $8A, $D8, $89, $15, $8B, $D8, $89, $15, $8B, $72, $84, $9A, $84, $9A, $84, $0A
        .byte $8A, $B6, $84, $A9, $86, $A9, $86, $D8, $89, $15, $8B, $94, $8A, $17, $88, $0A
        .byte $8A, $D8, $83, $7E, $8A, $A8, $83, $06, $84, $6F, $88, $DF, $8A, $A9, $86, $06
        .byte $84, $6F, $88, $65, $86, $8E, $83, $1F, $86, $1F, $86, $1F, $86, $1F, $86, $1F
        .byte $86, $1F, $86, $5C, $8A, $78, $8A
; --- Hand asm: bank5 $85A1 stream records ($85A1-$8704).
; Records $861F/$8665/$8681/$86A9/$86DB; next $8705.
        .byte $01, $70, $04, $70, $0B, $70, $0E, $70, $13, $70, $18, $70, $00, $70, $00, $70
        .byte $26, $71, $1D, $70, $2A, $70, $33, $70, $38, $70, $3D, $70, $42, $70, $29, $71
        .byte $2C, $71, $2F, $71, $45, $70, $48, $70, $51, $70, $54, $70, $5F, $70, $64, $70
        .byte $6F, $70, $72, $70, $79, $70, $84, $70, $8B, $70, $90, $70, $97, $70, $A0, $70
        .byte $A5, $70, $35, $71, $AA, $70, $AD, $70, $BA, $70, $BF, $70, $C2, $70, $C5, $70
        .byte $CE, $70, $D9, $70, $E0, $70, $ED, $70, $32, $71, $F4, $70, $F9, $70, $FE, $70
        .byte $03, $71, $06, $71, $0F, $71, $14, $71, $1B, $71, $20, $71, $23, $71, $00, $70
        .byte $00, $70, $00, $70, $00, $70, $00, $70, $00, $70, $00, $70, $00, $70, $46, $60
        .byte $90, $40, $32, $07, $A4, $21, $50, $08, $92, $9F, $82, $40, $82, $40, $82, $40
        .byte $D2, $00, $D1, $08, $20, $E6, $21, $E6, $21, $E6, $21, $E6, $21, $E6, $21, $E6
        .byte $22, $F6, $90, $9F, $23, $F6, $23, $F6, $23, $F6, $23, $F6, $23, $F6, $91, $9C
        .byte $22, $F6, $23, $F6, $23, $F6, $D5, $0D, $A0, $2A, $D2, $0E, $80, $06, $F0, $50
        .byte $81, $06, $81, $96, $1C, $60, $0E, $08, $D8, $80, $63, $F4, $62, $F4, $62, $F4
        .byte $62, $F4, $A3, $47, $92, $43, $68, $F4, $62, $F4, $62, $F4, $62, $F4, $D4, $0E
        .byte $28, $60, $0F, $08, $D2, $08, $80, $92, $A0, $28, $65, $9F, $80, $06, $F0, $50
        .byte $81, $06, $81, $91, $6E, $96, $67, $B1, $62, $9F, $80, $F2, $E3, $00, $70, $31
        .byte $80, $33, $90, $35, $A0, $37, $DE, $0E, $32, $60, $0A, $08, $80, $23, $90, $93
        .byte $D4, $00, $70, $8F, $F0, $1F, $16, $2B, $22, $97, $42, $93, $76, $8F, $F0, $1F
        .byte $16, $2B, $22, $97, $42, $93, $86, $27, $90, $97, $16, $2B, $22, $97, $70, $8F
        .byte $F0, $1F, $42, $93, $DE, $0A, $80, $23, $90, $93, $2A, $60, $07, $08, $D4, $00
        .byte $30, $7B, $F0, $1F, $5C, $77, $F4, $1F, $74, $77, $98, $77, $F4, $15, $D6, $03
        .byte $D2, $05, $D2, $07, $D2, $00, $D2, $0E, $05, $06, $B0, $90, $F0, $50, $01, $06
        .byte $B0, $90, $D1, $0F
; --- Hand asm: bank5 $8705 FF padding ($8705-$871A).
        .res $16, $FF
; --- Hand asm: bank5 $871B stream records ($871B-$8890).
; Records $8817/$886F; next $8891.
        .byte $FC, $0A, $00, $FC, $FC, $1A, $00, $08, $07, $00, $03, $0C, $0B, $00, $00, $10
        .byte $0F, $00, $00, $FC, $FC, $24, $00, $18, $17, $00, $04, $1C, $1B, $00, $00, $20
        .byte $1F, $30, $00, $FC, $FC, $00, $14, $28, $27, $3F, $00, $2C, $2B, $00, $92, $FC
        .byte $FC, $00, $23, $34, $33, $43, $00, $FC, $FC, $47, $00, $3C, $3B, $00, $2A, $FC
        .byte $FC, $4B, $37, $FC, $FC, $4C, $38, $FC, $FC, $5A, $43, $FC, $FC, $00, $47, $50
        .byte $4F, $63, $12, $FC, $FC, $64, $00, $58, $57, $00, $4B, $5C, $5B, $6C, $00, $FC
        .byte $FC, $8C, $53, $FC, $FC, $00, $54, $68, $67, $74, $00, $FC, $FC, $00, $5F, $70
        .byte $6F, $7C, $00, $FC, $FC, $00, $6B, $78, $77, $87, $00, $FC, $FC, $00, $73, $80
        .byte $7F, $8B, $00, $FC, $FC, $A0, $7B, $FC, $FC, $AA, $83, $FC, $FC, $00, $63, $90
        .byte $8F, $00, $00, $94, $93, $00, $00, $98, $97, $00, $00, $9C, $9B, $AC, $00, $FC
        .byte $FC, $00, $87, $A4, $A3, $00, $B6, $A8, $A7, $BA, $8B, $FC, $FC, $00, $9F, $B0
        .byte $AF, $00, $00, $B4, $B3, $00, $C2, $B8, $B7, $00, $AA, $BC, $BB, $00, $00, $FC
        .byte $FC, $00, $00, $C4, $C3, $00, $D2, $C8, $C7, $00, $00, $CC, $CB, $00, $00, $FC
        .byte $FC, $00, $00, $D4, $D3, $00, $00, $D8, $D7, $00, $00, $FC, $FC, $00, $00, $FC
        .byte $FC, $00, $00, $FC, $FC, $00, $00, $FC, $FC, $00, $00, $FC, $FC, $00, $00, $FC
        .byte $FC, $00, $00, $FC, $FC, $00, $00, $FC, $FC, $00, $00, $FC, $58, $60, $0A, $08
        .byte $70, $93, $90, $93, $D2, $08, $F2, $11, $72, $91, $90, $91, $F2, $11, $72, $91
        .byte $90, $91, $F2, $11, $72, $91, $90, $91, $F2, $11, $72, $91, $90, $91, $F2, $11
        .byte $82, $21, $90, $91, $F2, $11, $82, $21, $90, $91, $F2, $11, $92, $91, $F2, $11
        .byte $A2, $2B, $D2, $0E, $03, $06, $F0, $50, $01, $06, $D4, $08, $82, $31, $90, $31
        .byte $F0, $1F, $62, $31, $70, $31, $42, $3B, $50, $3B, $68, $33, $70, $31, $80, $31
        .byte $90, $33, $D4, $0F, $22, $60, $0F, $08, $D2, $08, $82, $37, $93, $D1, $91, $D1
        .byte $64, $37, $73, $D3, $71, $D3, $44, $37, $53, $D5, $51, $D5, $D4, $0E, $D6, $88
        .byte $DC, $0E, $D6, $08, $D8, $0E
; --- Hand asm: bank5 $8891 FF padding ($8891-$889F).
        .res $F, $FF
; --- Hand asm: bank5 $88A0 stream records ($88A0-$899F).
; Records ; next $89A0.
        .byte $01, $03, $01, $60, $07, $7A, $44, $7D, $44, $7F, $44, $03, $4D, $1D, $05, $0F
        .byte $0F, $00, $CF, $05, $5B, $5D, $1B, $D5, $05, $0B, $56, $04, $96, $0D, $65, $51
        .byte $77, $51, $79, $51, $70, $D1, $72, $D1, $64, $D1, $09, $20, $54, $28, $54, $3E
        .byte $45, $22, $D4, $05, $21, $5D, $38, $9D, $05, $0B, $56, $04, $96, $05, $78, $59
        .byte $47, $84, $03, $19, $5D, $03, $12, $57, $09, $0B, $56, $71, $83, $74, $83, $04
        .byte $96, $03, $35, $D9, $0B, $77, $51, $38, $51, $73, $91, $52, $D1, $76, $D1, $05
        .byte $4D, $1D, $5A, $DD, $0B, $7E, $11, $7A, $51, $0B, $56, $04, $96, $35, $C5, $03
        .byte $47, $40, $07, $65, $44, $79, $44, $75, $9A, $0B, $5D, $03, $51, $43, $55, $43
        .byte $5A, $84, $5D, $84, $07, $65, $44, $79, $44, $75, $9A, $05, $5E, $11, $79, $95
        .byte $07, $18, $54, $74, $9D, $10, $D4, $09, $7C, $15, $77, $55, $52, $84, $5A, $84
        .byte $05, $14, $97, $7C, $9D, $05, $78, $5A, $18, $97, $03, $3F, $45, $0D, $72, $11
        .byte $7D, $11, $65, $54, $32, $C5, $64, $D4, $19, $D1, $05, $0B, $56, $04, $96, $03
        .byte $07, $5E, $03, $4C, $59, $09, $0B, $56, $52, $84, $04, $96, $5A, $84, $0B, $7A
        .byte $43, $0B, $56, $7E, $43, $72, $83, $04, $96, $07, $28, $19, $3D, $04, $36, $44
        .byte $0D, $47, $04, $4B, $04, $42, $44, $57, $44, $6F, $44, $6C, $C0, $07, $65, $43
        .byte $70, $9A, $64, $C3, $05, $0B, $56, $04, $96, $05, $4A, $1D, $61, $44, $05, $5B
; --- Hand asm: bank5 $89A0 stream records ($89A0-$8A9F).
; Records $89D8/$8A0A/$8A5C/$8A78/$8A7E/$8A94; next $8AA0.
        .byte $5A, $1A, $D5, $03, $17, $DE, $09, $6C, $15, $2C, $43, $21, $83, $63, $D5, $05
        .byte $0F, $0F, $00, $CF, $07, $2F, $57, $43, $97, $0C, $C0, $05, $77, $05, $77, $45
        .byte $03, $21, $A2, $03, $1D, $63, $03, $71, $DD, $03, $70, $D1, $03, $3F, $45, $03
        .byte $3F, $45, $03, $18, $05, $03, $3F, $45, $32, $60, $0B, $08, $80, $27, $90, $97
        .byte $D4, $09, $D4, $08, $80, $7E, $F0, $1F, $8F, $72, $F1, $11, $22, $2B, $80, $2B
        .byte $90, $9B, $34, $23, $F8, $19, $82, $29, $D8, $09, $90, $91, $D2, $0B, $A0, $24
        .byte $D2, $0E, $83, $06, $F0, $50, $81, $06, $D1, $0F, $52, $60, $0F, $08, $D2, $0E
        .byte $05, $06, $B0, $90, $F0, $50, $01, $06, $B0, $90, $D4, $08, $43, $00, $25, $D8
        .byte $31, $30, $60, $30, $90, $30, $21, $D8, $21, $30, $50, $30, $80, $30, $21, $D8
        .byte $41, $30, $70, $30, $A0, $30, $21, $D8, $46, $00, $44, $00, $44, $00, $27, $D8
        .byte $41, $30, $70, $30, $A0, $30, $21, $D8, $21, $30, $50, $30, $80, $30, $21, $D8
        .byte $31, $30, $60, $30, $90, $30, $21, $D8, $45, $00, $D4, $0E, $1C, $00, $28, $50
        .byte $20, $AF, $A0, $5F, $21, $F7, $91, $5B, $81, $59, $A0, $69, $21, $F5, $90, $67
        .byte $81, $65, $72, $09, $24, $F5, $23, $F7, $06, $00, $28, $50, $20, $AF, $16, $60
        .byte $05, $08, $10, $23, $D4, $08, $60, $9E, $6F, $9F, $DD, $80, $A0, $3F, $63, $9C
        .byte $B1, $B1, $DC, $0E, $4B, $60, $0E, $08, $D4, $08, $60, $9B, $42, $00, $44, $00
; --- Hand asm: bank5 $8AA0 stream records ($8AA0-$8B9F).
; Records $8ADF/$8AFB/$8B15; next $8BA0.
        .byte $44, $00, $62, $B3, $42, $00, $62, $C9, $42, $00, $44, $00, $92, $95, $42, $00
        .byte $60, $93, $80, $23, $64, $B3, $40, $00, $B0, $06, $B1, $06, $B1, $06, $B1, $06
        .byte $41, $00, $60, $C7, $B0, $06, $B1, $06, $B1, $06, $B1, $06, $41, $00, $B0, $06
        .byte $B1, $06, $B1, $06, $B1, $06, $D1, $0F, $D4, $08, $92, $0F, $12, $D8, $0E, $1C
        .byte $60, $86, $08, $D6, $80, $50, $7E, $F0, $1F, $5F, $7F, $F1, $1E, $5F, $7F, $90
        .byte $92, $91, $06, $F2, $1F, $5D, $74, $F3, $11, $D2, $86, $1A, $60, $80, $08, $7B
        .byte $F3, $7C, $F3, $E3, $00, $A4, $22, $51, $0A, $70, $20, $D1, $0E, $81, $06, $F0
        .byte $50, $81, $06, $D1, $0F, $1C, $60, $0F, $08, $D2, $0E, $05, $06, $B0, $90, $F0
        .byte $50, $01, $06, $B0, $90, $D8, $00, $10, $AF, $E2, $00, $10, $AF, $E3, $00, $10
        .byte $AF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $A9, $05, $8D, $69, $07, $A9, $05, $8D, $07, $07, $A9, $3E, $AC, $61, $07, $D0
        .byte $02, $A9, $3D, $8D, $61, $05, $4C, $22, $C7, $AC, $61, $07, $D0, $09, $A2, $04
        .byte $86, $EB, $A9, $06, $8D, $07, $07, $AD, $02, $20, $A5, $FF, $29, $FB, $8D, $00
        .byte $20, $A9, $20, $8D, $06, $20, $A9, $00, $8D, $06, $20, $A0, $03, $A9, $9A, $A2
        .byte $20, $8D, $07, $20, $CA, $D0, $FA, $49, $01, $88, $10, $F3, $A9, $23, $8D, $06
; --- Hand asm: bank5 $8BA0 stream records ($8BA0-$8C9F).
; Records ; next $8CA0.
        .byte $20, $A9, $C0, $8D, $06, $20, $A0, $08, $A9, $55, $8D, $07, $20, $88, $D0, $F8
        .byte $4C, $55, $92, $3F, $1C, $04, $0F, $30, $30, $30, $FF, $17, $27, $37, $37, $AE
        .byte $01, $03, $A0, $00, $B9, $B3, $8B, $9D, $02, $03, $E8, $C8, $C0, $08, $D0, $F4
        .byte $A5, $12, $4A, $4A, $29, $03, $A8, $B9, $BB, $8B, $9D, $FF, $02, $CA, $8E, $01
        .byte $03, $AD, $61, $07, $20, $85, $D3, $1D, $8C, $5F, $8C, $BB, $8C, $64, $8D, $BA
        .byte $8D, $0A, $8E, $6F, $8E, $68, $8F, $9E, $8F, $6F, $8E, $B4, $8F, $42, $90, $48
        .byte $92, $6F, $8E, $1C, $92, $A0, $D6, $01, $78, $A0, $D6, $41, $80, $B0, $E0, $00
        .byte $78, $B0, $E0, $40, $80, $C0, $E2, $00, $78, $C0, $E2, $40, $80, $A0, $07, $B9
        .byte $05, $8C, $99, $30, $02, $88, $10, $F7, $A9, $03, $8D, $32, $02, $09, $40, $8D
        .byte $36, $02, $20, $38, $8C, $4C, $44, $8C, $A0, $0F, $B9, $0D, $8C, $99, $10, $02
        .byte $88, $10, $F7, $60, $A5, $37, $D0, $04, $A9, $60, $85, $37, $C6, $37, $D0, $0E
        .byte $EE, $61, $07, $AD, $61, $07, $C9, $0A, $D0, $04, $A9, $08, $85, $EB, $60, $20
        .byte $38, $8C, $A5, $38, $C9, $60, $D0, $06, $20, $8B, $8C, $4C, $44, $8C, $A5, $38
        .byte $D0, $0D, $A2, $02, $A9, $A0, $95, $38, $A9, $78, $95, $3B, $CA, $10, $F5, $A5
        .byte $12, $29, $07, $D0, $06, $C6, $38, $E6, $3C, $C6, $3D, $A2, $02, $8A, $0A, $0A
        .byte $0A, $A8, $B5, $38, $99, $30, $02, $99, $34, $02, $A9, $D6, $99, $31, $02, $99
; --- Hand asm: bank5 $8CA0 sta tail + $8CA2 routines ($8CA0-$8D8C).
; $8CA0-$8CA1 are the operand bytes of sta $0235,y (opcode $99 is last .byte of page 3 at $8C9F):
        .byte $35, $02
; $8CA2 (mid-instruction resume, sta $0235,y tail):
        lda #$03
        sta $0232,y
        ora #$40
        sta $0236,y
        lda $3B,x
        sta $0233,y
        clc
        adc #$08
        sta $0237,y
        dex
        .byte $10, $D3
; $8CBA:
        rts
; $8CBB (entry unproven: no jsr/jmp xref):
        jsr $8C8B
        jsr $8C38
        lda $33
        bne j8cd0
        lda #$04
        sta $EC
        lda #$E0
        sta $074B
        inc $33
j8cd0:
        lda $0751
        sta $69CC
        lda $074B
        asl a
        bne j8ce3
        sta $074B
        jmp $8C44
j8ce2:
        rts
j8ce3:
        ldx $0301
        cpx #$19
        bcs j8ce2
        dec $074B
        lda #$3F
        sta $0302,x
        lda #$10
        sta $0303,x
        lda #$04
        sta $0304,x
        ldy #$03
        lda ($D4),y
        iny
        and #$38
        cmp #$08
        bne j8d10
        lda $0707
        ora $0785
        bne j8d10
        iny
j8d10:
        lda $074B
        and #$7F
        beq j8d1a
        and #$03
        tay
j8d1a:
        lda $69CE,y
        sta $0306,x
        lda $69D4,y
        sta $0307,x
        lda $69DA,y
        sta $0308,x
        lda $074B
        asl a
        bcs j8d34
        ldy #$04
j8d34:
        lda $69C8,y
        sta $0305,x
        lda #$FF
        sta $0309,x
        txa
        clc
        adc #$07
        sta $0301
        lda $074B
        bne j8d8c
        jmp $8C44
; $8D4E table (lda $8D4E,y at $8D69):
        .byte $22, $0F, $02, $00, $0A, $22, $2F, $02, $01, $0B, $22, $4E, $03, $F4, $0C, $0D
        .byte $23, $E3, $02, $AA, $AA, $FF
; $8D64 (entry unproven: no jsr/jmp xref):
        ldy #$00
        ldx $0301
j8d69:
        lda $8D4E,y
        sta $0302,x
        inx
        iny
        cpy #$16
        bne j8d69
        dex
        stx $0301
        jsr $8C8B
        jsr $8C38
        jsr $8C44
        lda $37
        bne j8d8c
        sta $2001
        sta $0736
j8d8c:
        rts
; --- Hand asm: bank5 $8D8D overlap table + copy routines ($8D8D-$8E6E).
; $8D8D-$8DB9 copied tables (lda $8D8D,y x32 at $8DD7; lda $8DAD,y x13 at $8DBF);
; overlap entries in table bytes: $8D8D bcs $8D91, $8D8F rts, $8D90 bvs $8D42,
; $8D91 bcs $8D77 (both outward targets in prior slice, byte-encoded in table):
        .byte $B0, $02, $60, $70, $B0, $E4, $20, $78, $B0, $D8, $22, $80, $B0, $DA, $22, $88
        .byte $C0, $06, $60, $70, $C0, $E6, $20, $78, $C0, $DC, $22, $80, $C0, $DE, $22, $88
        .byte $23, $D8, $48, $0F, $23, $E0, $50, $00, $23, $F0, $48, $F0, $FF
; $8DBA (entry unproven: no jsr/jmp xref):
        ldx $0301
        ldy #$00
j8dbf:
        lda $8DAD,y
        sta $0302,x
        inx
        iny
        cpy #$0D
        bne j8dbf
        dex
        stx $0301
        jsr $8DD5
        jmp $8C44
; $8DD5:
        ldy #$1F
j8dd7:
        lda $8D8D,y
        sta $0210,y
        dey
        bpl j8dd7
        rts
; $8DE1 table (lda $8DE1,x at $8E10/$8E5F):
        .byte $F2, $E8, $EE, $00, $EC, $DA, $EF, $DE, $DD, $00, $E1, $F2, $EB, $EE, $E5, $DE
        .byte $00, $DA, $E7, $DD, $F2, $E8, $EE, $00, $DA, $EB, $DE, $00, $DA, $00, $EB, $DE
        .byte $DA, $E5, $00, $E1, $DE, $EB, $E8, $07, $FF
; $8E0A:
        jsr $8DD5
        ldx $3E
j8e10:
        lda $8DE1,x
        cmp #$FF
        bne j8e1d
        lda #$00
        sta $33
        jmp $8C44
j8e1d:
        cmp #$00
        bne j8e26
        inc $3E
        jmp $8E0A
j8e26:
        lda $12
        and #$0F
        bne j8e6e
        lda #$21
        sta $00
        lda #$CB
        sta $01
        lda $3E
        cmp #$0A
        bmi j8e4d
        sec
        sbc #$0A
        pha
        lda $01
        clc
        adc #$40
        sta $01
        bcc j8e49
        inc $00
j8e49:
        pla
        jmp $8E36
j8e4d:
        inc $3E
        clc
        adc $01
        sta $0303
        lda $00
        sta $0302
        lda #$01
        sta $0304
        lda $8DE1,x
        sta $0305
        lda #$FF
        sta $0306
        lda #$02
        sta $EF
j8e6e:
        rts
; --- Hand asm: bank5 $8E6F routines + $8EA1/$8EFB tables ($8E6F-$8F8E).
; $8E6F:
        lda $0761
        cmp #$0D
        beq j8e83
        cmp #$09
        beq j8e80
        jsr $8DD5
        jmp $8E83
j8e80:
        jsr $8F6B
j8e83:
        lda $33
        jsr $D385
; $8E88 overlap bytes (stx $AE8E / stx $8F1B; $D385 words at $8E89/$8E8B):
        .byte $8E, $8E, $AE, $8E, $1B, $8F
        lda #$21
        sta $27
        lda #$60
        sta $28
        lda #$D8
        sta $2E
        lda #$00
        sta $3F
        inc $33
        rts
; $8EA1 table (lda $8EA1,x at $8EC9; lda $8EA8,x at $8EE3):
        .byte $60, $F4, $23, $00, $48, $00, $FF, $0F, $FF, $0F, $FF, $5F, $FF
; $8EAE:
        lda $12
        and #$07
        bne j8efa
        lda $3F
        bne j8ef8
        lda $28
        clc
        adc #$20
        sta $0303
        lda $27
        adc #$00
        sta $0302
        ldx #$06
j8ec9:
        lda $8EA1,x
        sta $0304,x
        dex
        bpl j8ec9
        lda $32
        and #$0E
        lsr a
        tax
        lda $2E
        sta $0307
        cmp #$F0
        bne j8ee3
        ldx #$01
j8ee3:
        lda $8EA8,x
        sta $0309
        inc $32
        lda $32
        and #$03
        bne j8ef8
        lda $2E
        clc
        adc #$08
        sta $2E
j8ef8:
        inc $33
j8efa:
        rts
; $8EFB table (lda $8EFB,y at $901E):
        .byte $70, $71, $72, $73, $70, $71, $74, $75, $70, $71, $76, $77, $84, $86, $85, $87
        .byte $70, $71, $76, $77, $70, $71, $74, $75, $70, $71, $72, $73, $84, $86, $F4, $F4
; $8F1B:
        lda $37
        bne j8f62
        lda #$00
        sta $00
        jsr $8FF6
        inc $3F
        lda $3F
        cmp #$04
        bne j8f65
        lda #$00
        sta $3F
        lda $28
        clc
        adc #$20
        sta $28
        lda $27
        adc #$00
        sta $27
        lda $0761
        cmp #$0D
        beq j8f52
        lda $27
        cmp #$22
        bne j8f52
        lda $28
        cmp #$E0
        beq j8f62
j8f52:
        lda $27
        cmp #$23
        bne j8f65
        lda $28
        beq j8f65
        lda #$00
        sta $3F
        sta $28
j8f62:
        jmp $8C44
j8f65:
        dec $33
        rts
; $8F68 (fallthrough to $8F6B entry):
        jsr $8C44
; $8F6B:
        jsr $8DD5
        lda #$75
        sta $0213
        sta $0223
        lda #$7D
        sta $0217
        sta $0227
        lda #$7B
        sta $021B
        sta $022B
        lda #$83
        sta $021F
        sta $022F
        rts
; --- Hand asm: bank5 $8F8F table + $8F9E routines ($8F8F-$9041).
; $8F8F table (lda $8F8F,y at $8FA4):
        .byte $23, $18, $07, $ED, $E1, $DE, $F4, $DE, $E7, $DD, $23, $F6, $42, $F0, $FF
; $8F9E (entry unproven: no jsr/jmp xref):
        lda $37
        bne j8fb1
        ldy #$0E
j8fa4:
        lda $8F8F,y
        sta $0302,y
        dey
        bpl j8fa4
        lda #$01
        sta $33
j8fb1:
        jmp $8F68
; $8FB4 (entry unproven: no jsr/jmp xref):
        lda $37
        bne j8ff2
        lda $12
        and #$07
        bne j8ff5
        lda #$10
        sta $00
        jsr $8FF6
        inc $3F
        lda $3F
        cmp #$04
        bne j8ff5
        lda #$00
        sta $3F
        lda $28
        sec
        sbc #$20
        sta $28
        lda $27
        sbc #$00
        sta $27
        cmp #$21
        bne j8ff5
        lda $28
        cmp #$40
        bne j8ff5
        lda #$11
        sta $2B
        lda #$00
        sta $2C
        sta $33
j8ff2:
        jmp $8C44
j8ff5:
        rts
; $8FF6:
        ldx #$00
        lda $3F
        asl a
        asl a
        ora $00
        tay
        lda $27
        sta $0302
        lda $28
        sta $0303
        clc
        adc #$20
        sta $0326
        lda $27
        adc #$00
        sta $0325
        lda #$20
        sta $0304
        sta $0327
j901e:
        lda $8EFB,y
        sta $0305,x
        lda $8EFC,y
        sta $0306,x
        lda $8EFD,y
        sta $0328,x
        lda $8EFE,y
        sta $0329,x
        inx
        inx
        cpx #$20
        bne j901e
        lda #$FF
        sta $0348
        rts
; --- Hand asm: bank5 $9042 $D385 routines + $9058/$90AE tables ($9042-$9167).
; $9042:
        lda #$00
        sta $0765
        lda $33
        jsr $D385
; $904C-$9057 $D385 table (words at $904D: $8D90/$FE90/$7390/$A891/$0391; $9056/$9057 also read at $915D):
        .byte $75, $90, $8D, $90, $FE, $90, $73, $91, $A8, $91, $03, $01
; $9058 table (lda $9058,y at $9077):
        .byte $21, $CB, $05, $60, $61, $62, $63, $63, $23, $D8, $48, $55, $23, $E0, $48, $00
        .byte $23, $E8, $48, $AA, $3F, $00, $44, $0F, $3F, $08, $44, $0F, $FF
; $9075 (entry unproven: no jsr/jmp xref):
        ldy #$1C
j9077:
        lda $9058,y
        sta $0302,y
        dey
        bpl j9077
        lda #$11
        sta $29
        lda #$00
        sta $2A
        sta $3F
        inc $33
        rts
; $908D (entry unproven: no jsr/jmp xref):
        lda #$00
        sta $02
        lda $54
        asl a
        tay
        lda $9259,y
        sta $00
        lda $925A,y
        sta $01
        ldy #$00
j90a1:
        lda ($00),y
        sta $0302,y
        iny
        cmp #$FF
        bne j90a1
        inc $33
        rts
; $90AE tables (lda $90AE,y at $9104/$914D; $90B6,x/$90B7,x at $9113/$9118; $90FA,x at $9127; $90FC,y at $9162):
        .byte $08, $08, $08, $08, $C0, $08, $08, $08, $BA, $90, $DA, $90, $0F, $05, $05, $16
        .byte $0F, $15, $05, $16, $0F, $25, $05, $16, $0F, $30, $15, $16, $0F, $25, $05, $16
        .byte $0F, $15, $05, $16, $0F, $05, $05, $16, $0F, $0F, $0F, $0F, $0F, $02, $02, $16
        .byte $0F, $12, $02, $16, $0F, $22, $02, $16, $0F, $30, $12, $16, $0F, $22, $02, $16
        .byte $0F, $12, $02, $16, $0F, $02, $02, $16, $0F, $0F, $0F, $0F, $00, $08, $04, $00
; $90FE (entry unproven: no jsr/jmp xref):
        lda $37
        bne j9109
        ldy $55
        lda $90AE,y
        sta $37
j9109:
        dec $37
        bne j9167
        lda $54
        and #$01
        asl a
        tax
        lda $90B6,x
        sta $00
        lda $90B7,x
        sta $01
        lda #$3F
        sta $0302
        lda $54
        and #$01
        tax
        lda $90FA,x
        sta $0303
        lda #$04
        sta $0304
        lda $55
        asl a
        asl a
        tay
        ldx #$00
j9139:
        lda ($00),y
        sta $0305,x
        iny
        inx
        cpx #$04
        bne j9139
        lda #$FF
        sta $0309
        inc $55
        ldy $55
        lda $90AE,y
        sta $37
        cpy #$04
        bne j9167
        inc $54
        lda $54
        and #$01
        tay
        lda $9056,y
        sta $33
        lda $90FC,y
        sta $55
j9167:
        rts
; --- Hand asm: bank5 $9168 table + $9173 routines ($9168-$9258).
; $9168 table (lda $9168,x at $9183; lda $916B,x at $9188; lda $916E,y at $919C):
        .byte $64, $74, $74, $78, $70, $80, $21, $CB, $45, $F4, $FF
; $9173 (entry unproven: no jsr/jmp xref):
        lda $54
        cmp #$12
        bne j9194
        lda #$00
        sta $3F
        sta $32
        sta $33
        ldx #$02
j9183:
        lda $9168,x
        sta $38,x
        lda $916B,x
        sta $3B,x
        dex
        bpl j9183
        inc $0761
        rts
j9194:
        lda $54
        cmp #$10
        bne j91a5
        ldy #$04
j919c:
        lda $916E,y
        sta $0302,y
        dey
        bpl j919c
j91a5:
        inc $33
        rts
; $91A8 (entry unproven: no jsr/jmp xref):
        lda $37
        bne j91b3
        ldy $55
        lda $90AE,y
        sta $37
j91b3:
        dec $37
        bne j921b
        lda $90B6
        sta $00
        lda $90B7
        sta $01
        lda #$3F
        sta $0302
        lda #$00
        sta $0303
        lda #$04
        sta $0304
        lda $55
        asl a
        asl a
        tay
        ldx #$00
j91d7:
        lda ($00),y
        sta $0305,x
        iny
        inx
        cpx #$04
        bne j91d7
        lda #$3F
        sta $0309
        lda #$08
        sta $030A
        lda #$04
        sta $030B
        ldx #$00
        lda $55
        asl a
        asl a
        ora #$20
        tay
j91fa:
        lda ($00),y
        sta $030C,x
        iny
        inx
        cpx #$04
        bne j91fa
        lda #$FF
        sta $030C,x
        inc $55
        lda $55
        cmp #$08
        bne j921b
        lda #$00
        sta $55
        lda $9057
        sta $33
j921b:
        rts
; $921C (entry unproven: no jsr/jmp xref):
        lda #$01
        sta $07A0
        lda #$00
        sta $0775
        sta $0776
        ldy #$69
j922b:
        sta $0700,y
        dey
        bne j922b
        ldy #$C0
j9233:
        sta $0700,y
        iny
        bne j9233
        ldy #$0F
j923b:
        sta $E0,y
        dey
        bpl j923b
        jsr $D293
        inc $076C
        rts
; $9248 (entry unproven: no jsr/jmp xref):
        jsr $8C8B
        lda $F7
        and #$10
        beq j9254
        inc $0761
j9254:
        rts
; $9255:
        inc $0736
        rts
; --- Hand asm: bank5 $9259 stream records ($9259-$93AD).
; Records ; next $93AE.
        .byte $7D, $92, $93, $92, $A1, $92, $B7, $92, $C5, $92, $D1, $92, $E6, $92, $F2, $92
        .byte $07, $93, $19, $93, $25, $93, $37, $93, $25, $93, $7E, $93, $25, $93, $96, $93
        .byte $4F, $93, $64, $93, $22, $47, $12, $DE, $F1, $DE, $DC, $EE, $ED, $E2, $EF, $DE
        .byte $F4, $E9, $EB, $E8, $DD, $EE, $DC, $DE, $EB, $FF, $22, $8B, $0A, $E1, $CF, $F2
        .byte $DA, $E6, $DA, $EE, $DC, $E1, $E2, $FF, $22, $47, $12, $E9, $EB, $E8, $DD, $EE
        .byte $DC, $DE, $EB, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $FF, $22, $8B
        .byte $0A, $E6, $E2, $F2, $DA, $E1, $E8, $E7, $F4, $F4, $F4, $FF, $22, $47, $08, $DD
        .byte $E2, $EB, $DE, $DC, $ED, $E8, $EB, $FF, $22, $8B, $07, $EC, $EE, $E0, $E2, $F2
        .byte $DA, $E7, $22, $CB, $07, $F2, $DA, $E6, $DA, $E1, $DE, $E7, $FF, $22, $47, $08
        .byte $DD, $DE, $EC, $E2, $E0, $E7, $DE, $EB, $FF, $22, $8B, $07, $E2, $EC, $EC, $E1
        .byte $E2, $E7, $F4, $22, $CB, $07, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $FF, $22, $47
        .byte $0E, $EC, $E8, $EE, $E7, $DD, $F4, $DC, $E8, $E6, $E9, $E8, $EC, $DE, $EB, $FF
        .byte $22, $8B, $08, $ED, $EC, $EE, $E4, $DA, $EC, $DA, $E7, $FF, $22, $47, $0E, $E9
        .byte $EB, $E8, $E0, $EB, $DA, $E6, $DE, $EB, $F4, $F4, $F4, $F4, $F4, $FF, $22, $8B
        .byte $09, $E6, $E8, $EB, $E2, $E4, $DA, $F3, $EE, $F4, $22, $CB, $08, $E6, $DA, $EB
        .byte $EE, $E6, $DA, $EB, $EE, $FF, $22, $47, $11, $ED, $E1, $DA, $E7, $E4, $EC, $F4
        .byte $DA, $F4, $E6, $E2, $E5, $E5, $E2, $E8, $E7, $CF, $FF, $22, $8B, $0A, $E9, $EE
        .byte $EC, $E1, $F4, $EC, $ED, $DA, $EB, $ED, $22, $CB, $09, $ED, $E8, $F4, $EB, $DE
        .byte $E9, $E5, $DA, $F2, $FF, $22, $8B, $09, $EC, $E1, $E2, $E0, $DE, $DC, $E1, $DA
        .byte $E7, $22, $CB, $08, $E7, $E2, $EC, $E1, $E2, $F2, $DA, $E7, $FF, $22, $8B, $09
        .byte $E7, $DA, $E4, $DA, $F3, $E8, $E8, $F4, $F4, $22, $CB, $08, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $FF
; --- Hand asm: bank5 $93AE FF padding ($93AE-$93FF).
        .res $52, $FF
; --- Hand asm: bank5 $9400 tables records ($9400-$95AC).
; Records ; next $95AD.
        .byte $48, $9C, $48, $9C, $3D, $9C, $C8, $9B, $D2, $9B, $00, $00, $E1, $9B, $C8, $9B
        .byte $00, $00, $00, $00, $00, $00, $69, $9C, $00, $03, $81, $86, $53, $82, $A4, $86
        .byte $86, $00, $00, $00, $18, $30, $FF, $06, $04, $00, $00, $02, $02, $02, $04, $06
        .byte $08, $08, $0C, $0C, $00, $FF, $FF, $60, $FF, $00, $30, $60, $00, $02, $90, $38
        .byte $00, $00, $00, $C0, $F8, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD
        .byte $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD
        .byte $95, $AD, $95, $1D, $A3, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $27, $A1, $2B
        .byte $A1, $3B, $96, $27, $A1, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD
        .byte $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $3B, $A3, $96, $97, $1E, $D9, $59
        .byte $D9, $91, $D9, $47, $DA, $0C, $DA, $21, $A5, $CF, $DA, $53, $DB, $98, $AB, $E9
        .byte $AB, $53, $DB, $15, $DC, $4F, $DC, $DF, $D6, $DF, $D6, $8F, $D7, $E1, $D7, $42
        .byte $D8, $88, $D8, $C2, $D8, $75, $A0, $75, $A0, $67, $96, $75, $A0, $2C, $9D, $2C
        .byte $9D, $2C, $9D, $66, $9E, $67, $9E, $6B, $9E, $80, $A1, $00, $00, $34, $A2, $00
        .byte $00, $59, $A3, $C6, $97, $40, $40, $40, $C4, $C4, $84, $D3, $C2, $C0, $D0, $80
        .byte $00, $00, $82, $C3, $05, $95, $85, $85, $40, $C5, $C5, $55, $C0, $48, $88, $C9
        .byte $90, $90, $8B, $C0, $02, $02, $02, $CF, $4A, $30, $30, $30, $43, $43, $63, $41
        .byte $40, $53, $53, $42, $50, $40, $40, $40, $33, $43, $44, $44, $30, $03, $03, $43
        .byte $33, $35, $35, $35, $00, $00, $34, $33, $01, $36, $01, $35, $34, $0F, $0F, $04
        .byte $02, $01, $01, $01, $01, $01, $01, $81, $01, $01, $01, $01, $01, $01, $01, $01
        .byte $03, $01, $01, $01, $80, $80, $80, $80, $00, $01, $80, $90, $00, $0D, $00, $00
        .byte $0E, $96, $86, $96, $46, $46, $46, $06, $40, $90, $86, $00, $90, $90, $06, $06
        .byte $90, $06, $06, $06, $90, $C6, $C6, $C0, $C6, $00, $00, $00, $00, $00, $00, $80
        .byte $06, $96, $06, $26, $86, $DD, $F0, $12, $F1, $3A, $F1, $C2, $EF, $91, $EF, $AD
        .byte $95, $F2, $EF, $7E, $F1, $D2, $EF, $D2, $EF, $7E, $F1, $00, $00, $00, $00, $27
        .byte $F0, $27, $F0, $AD, $95, $B9, $F0, $A0, $96, $A0, $96, $47, $EF, $2C, $96, $2C
        .byte $96, $95, $96, $33, $A1, $D4, $9F, $D4, $9F, $D4, $9F, $00, $00, $AD, $95, $5B
        .byte $A0, $A5, $96, $00, $00, $00, $00, $00, $00, $BF, $9E, $72, $A4
; $95AD shared rts (dispatch-word proven, bank1/3/4 precedent):
        rts
; --- Hand asm: bank5 $95AE tables + $962C routines ($95AE-$9694).
; $95AE-$962B tables ($962A bpl $961C overlap entry byte-encoded in table):
        .byte $CE, $CE, $84, $3F, $53, $52, $3F, $3F, $00, $03, $00, $01, $01, $00, $01, $01
        .byte $01, $00, $00, $00, $18, $9D, $FB, $9C, $06, $9D, $18, $9D, $FB, $9C, $FB, $9C
        .byte $CE, $9C, $18, $9D, $AD, $95, $41, $43, $49, $4B, $41, $43, $45, $47, $4D, $43
        .byte $51, $4B, $4D, $43, $4F, $47, $41, $43, $2D, $2F, $57, $59, $53, $55, $F5, $5B
        .byte $35, $37, $E0, $E2, $E4, $E6, $E0, $E2, $EC, $EE, $E8, $EA, $E4, $E6, $E8, $EA
        .byte $EC, $EE, $11, $13, $17, $19, $1D, $1F, $21, $23, $25, $27, $71, $73, $75, $77
        .byte $3D, $3D, $F2, $F4, $F8, $FA, $07, $07, $09, $09, $05, $05, $0B, $0D, $61, $33
        .byte $35, $37, $E8, $E8, $F8, $F8, $08, $FF, $FF, $FF, $FF, $00, $10, $F0
; $962C (entry unproven: no jsr/jmp xref):
        lda #$02
        sta $02
        lda $12
        and #$03
        sta $03
        ldx #$5A
        jmp $EF03
; $963B:
        lda $29
        sbc #$30
        sta $2A,x
        ldy $5F
        lda $072C
        adc $965E,y
        sta $4E,x
        lda $072A
        adc #$00
        sta $3C,x
        lda $9660,y
        sta $71,x
        jsr $DAC7
        sta $AF,x
        jmp $DC91
; $965F tables (adc $965E,y / lda $9660,y / adc $9663,y; $965E byte is jmp operand):
        .byte $EF, $00, $E8, $18, $02, $FE
; $9665 (cmp $9665,y table bytes are sec/iny here):
        sec
        iny
        lda $C9
        and #$0C
        beq j9670
        jsr $963B
j9670:
        jsr $DA02
        lda $AF,x
        and #$01
        tay
        lda $057E,x
        clc
        adc $9663,y
        sta $057E,x
        cmp $9665,y
        bne j9689
        inc $AF,x
j9689:
        jsr $DEC8
        jsr $DEB8
        jsr $DE40
        jmp $D6C1
; --- Hand asm: bank5 $9695 routines ($9695-$97C3).
; $9695 (entry unproven: no jsr/jmp xref):
        ldx #$4A
        lda $02
        eor #$03
        sta $02
        jmp $F0D7
; $969A (entry unproven: no jsr/jmp xref):
        lda #$46
        jmp $F0CC
; $969F (entry unproven: no jsr/jmp xref):
        ldy #$50
        lda #$02
        sta $02
        ldx #$3C
        jsr $F1F4
        jsr $F0D7
        lda $C9
        pha
        asl a
        asl a
        and #$0F
        sta $C9
        lda $2A,x
        sta $00
        lda $01
        clc
        adc #$10
        sta $01
        dec $02
        ldx #$3C
        jsr $F1F4
        lda $00
        sec
        sbc $D9
        jsr $F0D7
        lda $2A,x
        sta $0270
        sta $0278
        adc #$10
        sta $0274
        sta $027C
        lda $12
        and #$10
        lsr a
        lsr a
        lsr a
        lsr a
        sta $05
        adc $CD
        sec
        sbc #$08
        sta $0273
        sta $0277
        lda $CD
        clc
        adc #$20
        sec
        sbc $05
        sta $027B
        sta $027F
        lda #$F0
        sta $0271
        sta $0279
        lda #$F6
        sta $0275
        sta $027D
        lda $0252
        sta $0272
        sta $0276
        ora #$40
        sta $027A
        sta $027E
        lda $4E,x
        pha
        sec
        sbc #$08
        sta $4E,x
        lda $3C,x
        pha
        sbc #$00
        sta $3C,x
        inx
        ldy #$01
        jsr $F2D3
        ldx $10
        and #$84
        beq j975a
        bpl j974f
        ldy #$F8
        sty $0270
        sty $0274
j974f:
        asl a
        beq j975a
        ldy #$F8
        sty $0278
        sty $027C
j975a:
        pla
        sta $3C,x
        pla
        sta $4E,x
        pla
        sta $C9
        rts
; $9764:
        lda $12
        lsr a
        bcs j9795
        jsr $DBCE
        bcs j9795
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
        lda $3C,x
        sta $42,y
        lda #$10
        sta $77,y
j9795:
        rts
; $9796 (entry unproven: no jsr/jmp xref):
        lda #$23
        sta $A1
        lda #$08
        sta $C2
        lda $4E,x
        sta $4E
        lda $2A,x
        sta $2A
        lda $3C,x
        sta $3C
        lda #$02
        sta $0753
        lsr a
        sta $1A
        sta $B6
        lsr a
        sta $B6,x
        sta $61
        sta $62
        sta $63
        sta $64
        lda $BC,x
        sta $BC
        rts
; --- Hand asm: bank5 $97C4 $D385 dispatch + $97DE routines ($97C4-$98E6).
; $97C4-$97C5 head bytes (entry $97C6 unproven; $97C7 cpy parse also lands on jsr $D385):
        .byte $03, $FD
; $97C6:
        jsr $A4C4
        lda $63
        jsr $D385
; $97CE-$97DD $D385 table (words: $97DE/$980D/$983E/$987B/$9B3A/$9B53/$9B91/$9BA8):
        .byte $DE, $97, $0D, $98, $3E, $98, $7B, $98, $3A, $9B, $53, $9B, $91, $9B, $A8, $9B
; $97DE (dispatch idx0; bytes E6 AF also table word 8):
        inc $AF
        jsr $EF11
        lda $072A
        beq j980c
        inc $0728
        lda #$00
        sta $70
        lda $A7
        and #$04
        beq j980c
        lda #$A0
        sta $29
        lda #$03
        sta $80
        lsr a
        sta $9F
        asl a
        sta $A0
        lda #$FF
        inc $DE
j9807:
        sta $0504
        inc $63
j980c:
        rts
; $980D (dispatch idx1):
        lda $0504
        bne j982c
        lda #$C0
        sta $074B
        lda #$04
        sta $EC
        lda #$14
        sta $0751
        lda $4D
        sta $4E
        lda $29
        sta $2A
        lda #$FF
        bne j9807
j982c:
        cmp #$50
        bcc j980c
        cmp #$C0
        bcs j9839
        lsr a
        bcc j980c
        bcs j983b
j9839:
        inc $AF,x
j983b:
        jmp $EF11
; $983E (dispatch idx2):
        lda $074B
        cmp #$81
        bne j9852
        lda #$0D
        sta $0725
        lda #$80
        sta $EB
        lda #$04
        sta $EC
j9852:
        lda $0504
        cmp #$80
        bcc j9864
        bne j980c
        lda #$FC
        sta $057E
        lda #$13
        sta $71
j9864:
        jsr $9A0F
        lda $2A
        cmp #$A0
        bcc j9874
        inc $63
        lda #$70
        sta $0505
j9874:
        lda #$0A
        sta $81
        jmp $9A77
; $987B (dispatch idx3):
        ldy $0505
        beq j988e
        dey
        bne j9887
        lda #$40
        sta $EB
j9887:
        lda #$06
        sta $81
        jmp $9A77
j988e:
        lda $07FB
        bne j9897
        lda #$40
        sta $EB
j9897:
        sty $DE
        lda #$01
        jsr $A4E9
        lda $050D
        beq j98d3
        bpl j98ad
        and #$0F
        bne j98ad
        lda #$01
        sta $E9
j98ad:
        lda #$0A
        sta $81
        jsr $9A0F
        lda $2A
        cmp #$F0
        bcc j98d0
        lda #$B0
        sta $074B
        lda #$04
        sta $EC
        lda #$0F
        sta $0751
        lda #$80
        sta $EB
        lsr a
        jsr $9807
j98d0:
        jmp $9A77
; $98D3:
j98d3:
        jsr $98EB
        jsr $99A4
        jsr $99B8
        jsr $9A50
        jsr $9A77
        jsr $9A8D
        jsr $E4D9
        jmp $D6C1
; --- Hand asm: bank5 $98EB $D385 dispatch + routines ($98EB-$99DB).
; $98EB:
        lda $4E
        sbc $4D
        bpl j98f3
        eor #$FF
j98f3:
        adc #$03
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #$06
        bcs j990c
        jsr $D385
; $9900-$990B $D385 table (words: $9911/$9911/$9989/$9989/$9989/$9989):
        .byte $11, $99, $11, $99, $89, $99, $89, $99, $89, $99, $89, $99
j990c:
        lda #$01
        sta $18
        rts
; $9911 (dispatch idx0/idx1):
        lda $62
        bne j994e
        lda $F5
        and #$40
        beq j994f
        lda $17
        sta $18
        lda $051B
        and #$07
        bne j994f
        sta $03E7
        sta $0401
        ldy #$00
        lda $CD
        adc #$0C
        bpl j9935
        iny
j9935:
        lda $051C
        and #$03
        bne j993e
        iny
        iny
j993e:
        lda $999E,y
        sta $71
        lda #$FC
        sta $057E
        lda #$01
        sta $62
        sta $18
j994e:
        rts
j994f:
        lda $051D
        and #$03
        bne j9964
        jsr $DC91
        tya
        eor #$01
        sta $61
        lda #$10
        sta $0506
        rts
j9964:
        ldy $0401
        dey
        cpy #$02
        bcc j9988
        lda $2A
        cmp $29
        bcc j9988
        lda $17
        eor #$01
        sta $18
        lda #$01
        sta $0401
        lsr a
        sta $71
        lda #$20
        sta $ED
        lsr a
        sta $0504
j9988:
        rts
; $9989 (dispatch idx2-idx5):
        lda $62
        bne j999d
        lda $12
        and #$C0
        beq j999d
        jsr $DC91
        sty $61
        lda #$02
        sta $0506
j999d:
        rts
; $999E table (lda $999E,y at $993E; lda $99A2,y at $99AD):
        .byte $18, $E8, $00, $00, $14, $EC
; $99A4:
        lda $0506
        beq j99b2
        ldy $61
        lda $99A2,y
        sta $71
        rts
j99b2:
        lda $62
        bne j99b7
        sta $71
j99b7:
        rts
; $99B8:
        jsr $9A0F
        lda $2A
        cmp #$A0
        bcc j99cc
        jsr $DAC1
        sta $62
        lda #$A0
        sta $2A
        .byte $D0, $16
j99cc:
        lda $17
        sta $18
        lda #$06
        ldy $057E
        bmi j99d9
        lda #$02
j99d9:
        sta $81
        rts
; --- Hand asm: bank5 $99DC table + $99E2 routines ($99DC-$9A84).
; $99DC table (lda $99DC,y at $99FF):
        .byte $00, $01, $02, $02, $01, $00
; $99E2 (entry via bne $99E2 at $99CA in prior slice):
        lda $71
        beq j9a05
        ldy $64
        lda $12
        and #$03
        bne j99f6
        inc $64
        cpy #$02
        bne j99f6
        sta $64
j99f6:
        lda $60
        cmp $A0
        beq j99ff
        iny
        iny
        iny
j99ff:
        lda $99DC,y
        sta $81
        rts
j9a05:
        lda #$03
        ldy $18
        bne j9a0c
        asl a
j9a0c:
        sta $81
        rts
; $9A0F:
        jsr $DC91
        lda $60
        sta $A0
        ldy #$01
        lda $71
        bpl j9a1d
        iny
j9a1d:
        sty $60
        lda $C9
        and #$09
        beq j9a3c
        ldy $62
        bne j9a33
        pha
        lda #$03
        sta $051C
        jsr $992C
        pla
j9a33:
        lsr a
        lsr a
        lsr a
        tay
        iny
        cpy $60
        beq j9a3f
j9a3c:
        jsr $DEB8
j9a3f:
        lda #$3C
        sta $00
        lda #$04
        sta $02
        jmp $DECE
; $9A4A table (lda $9A49,y at $9A71; $9A49 byte is jmp operand):
        .byte $04, $05, $04, $06, $07, $06
; $9A50:
        ldy $0401
        beq j9a76
        lda $0504
        bne j9a6a
        inc $0401
        cpy #$03
        bne j9a65
        sta $0401
        rts
j9a65:
        lda #$08
        sta $0504
j9a6a:
        lda $18
        bne j9a71
        iny
        iny
        iny
j9a71:
        lda $9A49,y
        sta $81
j9a76:
        rts
; $9A77:
        ldy #$01
        sty $11
        lda #$50
        sta $91
        jsr $EC02
        ldx $10
        rts
; --- Hand asm: bank5 $9A85 overlap table + $9A8D routines ($9A85-$9B39).
; $9A85-$9A8C overlap table (adc $9A84,y at $9AA0; adc $9A87,y at $9AAD;
; lda $9A8B,y at $9AE4; adc $9A89,y at $9B16; $9A84 rts byte is table base-1):
        .byte $10, $FF, $11, $04, $F8, $02, $F6, $0A
; $9A8D:
        lda $62
        ora $0479
        ora $0509
        bne j9af4
        jsr $E9A2
        ldy $A0
        lda $CD
        adc #$08
        adc $9A84,y
        sta $04
        lda #$06
        sta $06
        ldy $18
        lda $2A
        adc $9A87,y
        sta $05
        lda #$09
        sta $07
        jsr $E9F9
        bcs j9af5
        jsr $E942
        ldy $18
        lda $2A
        sta $05
        lda #$1D
        sta $07
        jsr $E9F9
        bcc j9b07
        ldy #$00
        sty $0401
        dey
        dec $C2
        beq j9ade
        lda #$38
        sta $0509
        ldy #$18
j9ade:
        sty $050D
        jsr $DC91
        lda $9A8B,y
        sta $71
        lda #$FD
        sta $057E
        lda #$01
        sta $E9
        sta $62
j9af4:
        rts
; $9AF5:
j9af5:
        lda #$00
        sta $0B
        jsr $E371
        lda $70
        eor #$FF
        sta $71
        lda #$02
        sta $EC
j9b06:
        rts
; $9B07:
j9b07:
        jsr $E9D8
        ldy #$00
        lda $047F
        pha
        cmp $CD
        bcs j9b15
        iny
j9b15:
        pla
        adc $9A89,y
        sta $04
        lda #$0E
        sta $06
        lda $0481
        adc #$03
        sta $05
        lda #$02
        sta $07
        jsr $E9F9
        bcs j9af5
        jsr $E975
        jsr $E9F9
        bcc j9b06
        jmp $E2EF
; --- Hand asm: bank5 $9B3A routines ($9B3A-$9BD1).
; $9B3A (entry unproven: no jsr/jmp xref):
        lda $074B
        cmp #$81
        bne j9b46
        lda #$0E
        sta $0725
j9b46:
        lda $0479
        ora $0504
        bne j9b73
        lda #$80
        jmp $9805
; $9B52 (entry unproven: no jsr/jmp xref):
        lda #$03
        sta $80
        ldy $0504
        bne j9b73
        lsr a
        sta $9F
        sta $3B
        sta $3C
        lda $4D
        adc #$0B
        cmp #$6C
        beq j9b81
        dec $4D
        bcs j9b73
        inc $4D
        inc $4D
j9b73:
        rts
; $9B74:
j9b74:
        lda #$C0
        sta $074B
        lda #$20
        sta $EB
        lda #$15
        bne j9b83
j9b81:
        lda #$0D
j9b83:
        sta $0512
        lda #$7C
        sta $4E
        lda #$B0
        sta $2A
        jmp $980A
; $9B91 (entry unproven: no jsr/jmp xref):
        lda $0512
        cmp #$02
        beq j9b74
        cmp #$09
        bcs j9b73
        cmp #$06
        bcc j9ba5
        lda $12
        lsr a
        bcc j9b73
j9ba5:
        jmp $EF11
; $9BA8 (entry unproven: no jsr/jmp xref):
        lda #$02
        sta $9F
        ldy $0512
        beq j9bba
        lda #$0B
        sta $80
        inc $AF
        jmp $EF11
; $9BBA:
j9bba:
        lda #$03
        sta $076C
        lda #$00
        sta $2001
        inc $0726
        rts
; $9BC8 (entry unproven: no jsr/jmp xref):
        jsr $EA1C
        .byte $90, $78
        lda #$F4
        sta $87,x
        rts
; --- Hand asm: bank5 $9BD2 routines ($9BD2-$9CFA).
; $9BD2 (entry unproven: no jsr/jmp xref):
        ldy #$02
        lda $77,x
        bmi j9bd9
        dey
j9bd9:
        tya
        cmp $66,x
        bne j9c42
        jmp $9C3D
; $9BE1 (entry unproven: no jsr/jmp xref):
        jsr $EA18
        bcc j9c45
        lda $ED
        ora #$40
        sta $ED
        lda $30,x
        and #$F0
        sta $30,x
        lda $045E,x
        bne j9c23
        sta $77,x
        ldy #$30
        lda $051B,x
        and #$03
        bne j9c15
        ldy #$F0
        lda $CE
        cmp $CC
        lda #$02
        bcs j9c0f
        lsr a
        ldy #$10
j9c0f:
        sta $66,x
        sty $77,x
        ldy #$FF
j9c15:
        tya
        sta $044C,x
        inc $045E,x
        lda #$F0
        sta $0584,x
        bne j9c45
j9c23:
        lda $044C,x
        beq j9c5b
        dec $044C,x
        beq j9c5b
        and #$07
        bne j9c3d
        lda $77,x
        beq j9c3d
        bpl j9c3b
        inc $77,x
        inc $77,x
j9c3b:
        dec $77,x
j9c3d:
        lda #$FE
        sta $0584,x
j9c42:
        inc $0584,x
j9c45:
        inc $0584,x
        jsr $DED4
        lda $CA
        and #$FC
        beq j9c60
        and #$F0
        bne j9c5b
        lda $87,x
        cmp #$07
        beq j9c5f
j9c5b:
        lda #$00
        sta $87,x
j9c5f:
        rts
; $9C60:
j9c60:
        jsr $9C99
        jsr $E48A
        jmp $E3B9
; $9C69 (entry unproven: no jsr/jmp xref):
        dec $77,x
        beq j9c5b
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
        bcs j9c8e
        ldx #$02
j9c8e:
        jsr $F0C6
        lda #$41
        sta $01FE,y
        rts
; $9C97-$9C98 data (ora $9C96,y table base is rts byte at $9C96):
        .byte $40, $00
; $9C99:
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
        ora $9C96,y
        ldy $97,x
        sta $0202,y
        pla
        sta $0201,y
        jmp ($0E)
; $9CC9 (entry unproven: no jsr/jmp xref):
        jsr $9D18
        lda $045E,x
        beq j9cfa
        ldy $044C,x
        cpy #$20
        bcs j9ceb
        lda $12
        and #$02
        beq j9ceb
        ldy $97,x
        lda #$F8
        sta $0200,y
        rts
j9ceb:
        ldy $97,x
        lda $0202,y
        and #$43
        sta $0202,y
        lda #$52
        sta $0201,y
j9cfa:
        rts
; --- Hand asm: bank5 $9CFB routines ($9CFB-$9E37).
; $9CFB (entry unproven: no jsr/jmp xref):
        lda $12
        and #$03
        ora $0202,y
        sta $0202,y
        rts
; $9D06 (entry unproven: no jsr/jmp xref):
        lda $66,x
        lsr a
        lda #$00
        ror a
        pha
        lda $12
        lsr a
        lsr a
        lsr a
        pla
        ror a
        ora #$01
        bne j9d22
        lda $12
        asl a
        asl a
        asl a
        sec
        rol a
        asl a
        and #$C3
j9d22:
        sta $0202,y
        rts
; $9D26 table (lda $9D28,x at $9D4B; lda $9D26,y at $9DFA; lda $9D11,y at $9E24):
        .byte $0C, $F4, $0A, $00, $3F, $1F
; $9D2C (entry unproven: no jsr/jmp xref):
        jsr $EF11
        lda $81,x
        beq j9d77
        and #$01
        bne j9d5a
        jsr $DBCE
        tya
        bmi j9d57
        lda #$05
        sta $0087,y
        lda $81,x
        lsr a
        and #$01
        tax
        lda $9D28,x
        ldx $10
        clc
        adc $2A,x
        sta $30,y
        lda #$00
        sta $81,x
j9d57:
        jsr $E563
j9d5a:
        lda $0504,x
        bne j9d70
        inc $81,x
        lda $81,x
        cmp #$03
        beq j9d73
        cmp #$05
        bcs j9d73
        lda #$10
        sta $0504,x
j9d70:
        jmp $9D77
j9d73:
        lda #$00
        sta $81,x
j9d77:
        jsr $E617
        jsr $EA32
        ldy #$01
        inx
        jsr $F27D
        ldx $10
        lda $1A,x
        cmp #$02
        bcc j9d8e
        jmp $DD3D
j9d8e:
        lda $C9
        and #$FC
        beq j9da0
        lda $A8,x
        and #$0F
        sta $A8,x
        jsr $DE6C
        jmp $9DA9
j9da0:
        jsr $E48B
        jsr $E677
        jsr $E4D9
j9da9:
        jsr $D6C1
        jsr $DEBE
        lda $A8,x
        and #$08
        beq j9dba
        lda #$10
        sta $057E,x
j9dba:
        lda $A8,x
        and #$04
        beq j9dc3
        jsr $DAC1
j9dc3:
        jsr $9E42
        .byte $AD, $F5, $00 ; lda $00F5 (absolute, byte-encoded)
        and #$40
        beq j9dd2
        lda $17
        sta $0444,x
j9dd2:
        lda $0479
        beq j9de6
        ldy #$01
        lda $29
        adc #$05
        cmp $2A,x
        bcc j9de2
        dey
j9de2:
        tya
        sta $0444,x
j9de6:
        jsr $DC91
        lda $A8,x
        and #$04
        bne j9df1
        beq j9e1e
j9df1:
        lda $051B,x
        and #$1F
        bne j9e06
        lda #$C8
        sta $057E,x
        dec $2A,x
        lda $9D26,y
        asl a
        sta $71,x
        rts
j9e06:
        lda $70
        bne j9e15
        ldy #$08
        lda $12
        and #$40
        bne j9e14
        ldy #$F8
j9e14:
        tya
j9e15:
        sta $71,x
        asl a
        ror $71,x
        lda $81,x
        bne j9e37
j9e1e:
        ldy $A1,x
        lda $9D11,y
        inc $AF,x
        and $AF,x
        bne j9e37
        lda $051B,x
        and #$02
        tay
        iny
        sty $81,x
        lda #$18
        sta $0504,x
j9e37:
        rts
; --- Hand asm: bank5 $9E38 routines ($9E38-$9FC3).
; $9E38:
        lda $A8,x
        and #$03
        bne j9e41
        jmp $DEB8
j9e41:
        rts
; $9E42:
        ldy $043E,x
        beq j9e63
        lda $A1,x
        cmp #$1D
        beq j9e53
        lda $A8,x
        and #$04
        beq j9e5e
j9e53:
        dec $043E,x
        bpl j9e5e
        inc $043E,x
        inc $043E,x
j9e5e:
        sty $71,x
        jsr $EA32
j9e63:
        jmp $9E38
        rts
; $9E67 table (lda $9E67,y at $9EB2; lda $9E68,x at $9E8E):
        .byte $04, $FC
        php
        sed
; $9E6B:
        jsr $9E42
        jsr $DC91
        inc $AF,x
        lda $AF,x
        and #$3F
        bne j9e98
        jsr $DBCE
        bcs j9e98
        lda #$07
        sta $87,y
        lda #$E0
        sta $0584,y
        ldx $66,y
        lda $9E68,x
        asl a
        sta $77,y
        lda #$00
        sta $045E,y
        ldx $10
j9e98:
        jsr $DEBE
        jsr $DE3D
        jsr $D6C1
        lda $A8,x
        and #$04
        beq j9ebe
        jsr $DAC1
        lda $051B,x
        lsr a
        and #$03
        tay
        lda $9E67,y
        sta $71,x
        lda #$F0
        bcc j9ebb
        asl a
j9ebb:
        sta $057E,x
j9ebe:
        rts
; $9EBF (entry unproven: no jsr/jmp xref):
        lda $C2,x
        ldx #$29
        ldy #$02
        cmp #$C0
        beq j9ed7
        bcs j9ed3
        ldx #$2B
        lda $12
        and #$18
        beq j9ed5
j9ed3:
        ldx #$19
j9ed5:
        ldy #$03
j9ed7:
        sty $03
        stx $6F03
        ldy #$50
        lda #$02
        sta $02
        ldx #$2C
        jsr $F1F4
        jsr $F1F4
        jsr $F1F4
        jsr $F1F4
        jsr $F0D7
        lda $C9
        pha
        asl a
        asl a
        and #$0F
        sta $C9
        lda $2A,x
        sta $00
        lda $01
        clc
        adc #$10
        sta $01
        dec $02
        ldx #$2C
        jsr $F1F4
        jsr $F1F4
        jsr $F1F4
        jsr $F1F4
        jsr $F0D7
        lda $12
        and #$06
        lsr a
        adc #$0C
        sta $00
        lda $2A,x
        sta $02A0
        sta $02AC
        adc $00
        sta $02A4
        sta $02B0
        adc $00
        sta $02A8
        sta $02B4
        lda $CD
        sec
        sbc #$08
        sta $02A3
        sta $02A7
        sta $02AB
        clc
        adc #$28
        sta $02AF
        sta $02B3
        sta $02B7
        lda #$0F
        sta $02A1
        sta $02AD
        lda #$15
        sta $02A5
        sta $02B1
        lda #$1B
        sta $02A9
        sta $02B5
        lda $0252
        sta $02A2
        sta $02A6
        sta $02AA
        ora #$40
        sta $02AE
        sta $02B2
        sta $02B6
        lda $4E,x
        pha
        sec
        sbc #$08
        sta $4E,x
        lda $3C,x
        pha
        sbc #$00
        sta $3C,x
        inx
        ldy #$01
        jsr $F2D3
        ldx $10
        and #$84
        beq j9fba
        bpl j9fac
        ldy #$F8
        sty $02A0
        sty $02A4
        sty $02A8
j9fac:
        asl a
        beq j9fba
        ldy #$F8
        sty $02AC
        sty $02B0
        sty $02B4
j9fba:
        pla
        sta $3C,x
        pla
        sta $4E,x
        pla
        sta $C9
        rts
; --- Hand asm: bank5 $9FC4 table + routines ($9FC4-$A05A).
; $9FC4 table (lda $9FCF,x at $A021; lda $9FC7,x at $A02B; lda $9FC3,x at $A051):
j9fc4:
        .byte $14, $16, $18, $16, $05, $F8, $04, $F8, $FB, $08, $FC, $08, $E0, $E0, $F0, $F0
; $9FD4 (entry unproven: no jsr/jmp xref):
        lda $0444,x
        ldy #$00
        cmp #$00
        bne j9fdf
        ldy #$08
j9fdf:
        lda $A8,x
        and #$04
        bne j9fee
        lda $057E,x
        bpl ja008
        ldy #$10
        bne ja008
j9fee:
        lda $71,x
        beq ja008
        bpl j9ff9
        eor #$FF
        clc
        adc #$01
j9ff9:
        cmp #$10
        lda #$08
        bcc ja000
        lsr a
ja000:
        and $12
        bne ja008
        iny
        iny
        iny
        iny
ja008:
        tya
        ldy $91,x
        tax
        jsr $F1F4
        jsr $F0D7
        lda $81,x
        beq ja058
        sta $06
        tax
        lda $00
        clc
        adc $9FCF,x
        sta $00
        lda $02
        cmp #$01
        bne ja02b
        inx
        inx
        inx
        inx
ja02b:
        lda $9FC7,x
        ldx $10
        sty $07
        ldy $0504,x
        cpy #$03
        bcc ja03e
        cpy #$0D
        bcs ja03e
        asl a
ja03e:
        clc
        adc $01
        sta $01
        ldy $07
        ldx $06
        cpx #$04
        bne ja051
        lda $03
        ora #$80
        sta $03
ja051:
        lda $9FC3,x
        tax
        jmp $F0D7
; $A058:
ja058:
        ldx $10
        rts
; --- Hand asm: bank5 $A05B routines ($A05B-$A132).
; $A05B:
        lda $AF,x
        pha
        ldx #$1C
        and #$10
        beq ja066
        ldx #$24
ja066:
        pla
        and #$08
        bne ja06f
        inx
        inx
        inx
        inx
ja06f:
        jsr $F1F4
        jmp $F0D7
; $A075:
        jsr $DA02
        jsr $DEB8
        jsr $DEC8
        jsr $DE3D
        lda $A8,x
        and #$10
        beq ja094
        lda $0773
        sec
        sbc #$01
        bcs ja091
        lda #$00
ja091:
        sta $0773
ja094:
        lda $074F
        ora #$80
        sta $074F
        jsr $D6C1
        lda $A1,x
        cmp #$17
        bne ja0fb
        lda $C2,x
        cmp #$C0
        bcs ja0fb
        asl $71,x
        asl $057E,x
        lda #$15
        sta $A1,x
        ldy #$05
ja0b6:
        lda $B6,y
        beq ja0c0
        dey
        bpl ja0b6
        bmi ja0fb
ja0c0:
        lda #$01
        sta $B6,y
        sta $1A,y
        lda $C2,x
        sta $C2,y
        lda #$15
        sta $A1,y
        lda $71,x
        sta $71,y
        lda $057E,x
        eor #$FF
        sta $057E,y
        lda $2A,x
        adc #$10
        sta $2A,y
        lda $4E,x
        adc #$10
        sta $4E,y
        lda $3C,x
        adc #$00
        sta $3C,y
        lda #$FF
        sta $C2,y
        sta $C2,x
ja0fb:
        lda $C9
        and #$0F
        bne ja107
        lda $A8,x
        and #$03
        beq ja10d
ja107:
        jsr $E8EB
        jsr $DEB8
ja10d:
        lda $C9
        and #$F0
        bne ja119
        lda $A8,x
        and #$0C
        beq ja132
ja119:
        lda $057E,x
        eor #$FF
        clc
        adc #$01
        sta $057E,x
        jmp $DEC8
; $A127 (fallthrough from jmp $DEC8 above is unreachable; entry unproven):
        lda #$F0
        bne ja12d
        lda #$E0
ja12d:
        sta $71,x
        sta $057E,x
ja132:
        rts
; --- Hand asm: bank5 $A133 routine + $A17A overlap table + $A180 routine ($A133-$A1C9).
; $A133:
        lda #$02
        sta $02
        lda $12
        lsr a
        and #$03
        sta $03
        ldx #$40
        lda $C9
        pha
        asl $C9
        lda $01
        adc #$08
        sta $01
        jsr $F1F4
        jsr $EF08
        jsr $F1F4
        jsr $EF08
        pla
        and #$09
        bne ja178
        lda $00
        sec
        sbc #$18
        sta $00
        lda $01
        sbc #$08
        sta $01
        jsr $F0D7
        jsr $EF08
        lda $01FF,y
        clc
        adc #$10
        sta $01FF,y
ja178:
        ldx $10
        rts
; $A17B table (adc $A17A,y at $A1B0; $A17A rts byte is table base):
        .byte $04, $08, $00, $08, $04
; $A180 (entry unproven: no jsr/jmp xref):
        lda $C2,x
        cmp #$30
        .byte $B0, $44
        ldy #$05
ja188:
        lda #$04
        sta $A1,y
        lda #$01
        sta $B6,y
        sta $040E,y
        sta $1A,y
        lsr a
        sta $A8,y
        lda $4E,x
        adc $961F,y
        sta $4E,y
        lda $3C,x
        adc $9624,y
        sta $3C,y
        lda $2A,x
        adc $A17A,y
        sta $2A,y
        lda #$D0
        sta $057E,y
        sta $C2,y
        lda $051C,y
        and #$1F
        adc #$F0
        sta $71,y
        dey
        bne ja188
        rts
; --- Hand asm: bank5 $A1CA routines + $A210 table ($A1CA-$A2A6).
; $A1CA (entry unproven: no jsr/jmp xref):
        lda $81,x
        bne ja1df
        lda $C9
        .byte $D0, $F7
        jsr $DC91
        lda $0F
        adc #$30
        cmp #$60
        .byte $B0, $EC
        inc $81,x
ja1df:
        lda $A8,x
        and #$04
        beq ja1eb
        jsr $DAC1
ja1e8:
        sta $057E,x
ja1eb:
        jsr $DEBE
        jsr $DE3D
        lda $A8,x
        and #$04
        beq ja20a
        lda $051B,x
        and #$07
        bne ja20d
        jsr $DC91
        lda $962A,y
        sta $71,x
        lda #$E8
        bne ja1e8
ja20a:
        jsr $DEB8
ja20d:
        jmp $D6C1
; $A210 table (lda $A210,x at $A290):
        .byte $3F, $08, $04, $0F, $17, $16, $22, $FF, $3F, $08, $04, $0F, $17, $0F, $0F, $FF
        .byte $3F, $08, $04, $0F, $17, $22, $16, $FF, $3F, $08, $04, $0F, $17, $0F, $0F, $FF
        .byte $04, $05, $06, $04
; $A234 (entry unproven: no jsr/jmp xref):
        lda $AF,x
        .byte $D0, $6F
        lda $0794
        ora $C9
        bne ja25f
        lda $3B
        bne ja25f
        lda $4D
        cmp #$C0
        bcc ja25f
        rol $DE
        lda #$00
        sta $71,x
        sta $3F
        sta $51
        sta $84
        lda #$40
        sta $EC
        lda #$03
        sta $AF,x
        sta $80
ja25f:
        lda $C9
        ora $0494
        bne ja27c
        sta $0518
        jsr $E4D9
        jsr $D6C1
        lda $A8,x
        and #$10
        beq ja27c
        lda $13
        beq ja27c
        inc $0494
ja27c:
        lda #$00
        ldy $AF,x
        bne ja28d
        lda $12
        and #$03
        bne ja2a6
        lda $12
        and #$0C
        asl a
ja28d:
        tax
        ldy #$00
ja290:
        lda $A210,x
        sta $0363,y
        inx
        iny
        cpy #$08
        bne ja290
        lda #$07
        sta $0362
        lda #$01
        sta $0725
ja2a6:
        rts
; --- Hand asm: bank5 $A2A7 routines ($A2A7-$A34E).
; $A2A7 (entry unproven: no jsr/jmp xref):
        lda $3F
        bne ja2b7
        lda #$81
        sta $84
        lda #$A2
        sta $51
        lda #$26
        sta $3F
ja2b7:
        cmp #$24
        bne ja2c4
        lda $51
        cmp #$E2
        bne ja2c4
        lsr $DE
ja2c3:
        rts
; $A2C4 (entry unproven: no jsr/jmp xref):
ja2c4:
        inc $71,x
        lda $71,x
        and #$03
        bne ja2c3
        lda $71,x
        and #$04
        beq ja2e6
        ldy $84
        ldx #$06
        lda #$40
ja2d8:
        sta $60D0,y
        iny
        dex
        bpl ja2d8
        lda $84
        sec
        sbc #$10
        sta $84
ja2e6:
        lda $3F
        sta $0363
        lda $51
        sta $0364
        ldx #$0C
        stx $0365
        lda #$FF
        sta $0372
        dex
ja2fb:
        lda #$F4
        sta $0366,x
        dex
        bpl ja2fb
        lda $51
        sec
        sbc #$20
        sta $51
        lda $3F
        sbc #$00
        sta $3F
        lda #$0F
        sta $0362
        lda #$01
        sta $0725
        ldx $10
        rts
; $A31D:
        ldy #$05
ja31f:
        cpy $10
        beq ja32f
        lda $B6,y
        beq ja32f
        lda $A1,y
        cmp $A1,x
        beq ja333
ja32f:
        dey
        bpl ja31f
        rts
ja333:
        tya
        tax
        jsr $DD3D
        ldx $10
        rts
; $A33B:
        ldx #$01
        jsr $C2A6
        ldx $10
        cmp #$00
        bne ja349
        sta $B6,x
        rts
ja349:
        lda #$08
        sta $057E,x
        rts
; --- Hand asm: bank5 $A34F overlap table + $A35E routines ($A34F-$A46B).
; $A34F-$A35D overlap table (lda $A351,x at $A426; lda $A34F,y at $A465);
; overlap entries in table bytes: $A34F bpl $A341, $A353 php, $A354 bpl $A354,
; $A357 sed, $A358 beq $A307, $A35C bne $A36B (outward targets byte-encoded in table):
        .byte $10, $F0, $02, $04, $08, $10, $FE, $FC, $F8, $F0, $AD, $28, $07, $D0, $0D
; $A35E (entry unproven: no jsr/jmp xref):
        lda $072A
        beq ja3bd
        inc $0728
        lda #$90
        sta $0504,x
ja36b:
        lda $6E3F
        bpl ja3c2
        ldy $040E,x
        bne ja3bd
        inc $B6,x
        lda #$0A
        sta $D9
        lda $10
        pha
        ldx #$05
ja380:
        stx $10
        lda #$00
        sta $87,x
        lda $B6,x
        beq ja3b2
        cmp #$01
        bne ja3b2
        inx
        ldy #$01
        jsr $F27D
        ldx $10
        ldy $D9
        bne ja3af
        lda $C9
        and #$88
        bne ja3b2
        ldy $A1,x
        lda $6E41,y
        ldy #$09
        and #$A0
        bmi ja3b2
        beq ja3af
        ldy #$01
ja3af:
        jsr $E726
ja3b2:
        dex
        bpl ja380
        pla
        sta $10
        tax
        lda #$80
        sta $EB
ja3bd:
        pla
        pla
        jmp $EF11
; $A3C2 (entry unproven: no jsr/jmp xref):
ja3c2:
        lda $0400
        bne ja3cc
        lda #$F8
        sta $0480
ja3cc:
        lda $C2,x
        cmp #$C0
        bcc ja3d8
        jsr $EF11
        jmp $A3DB
ja3d8:
        jsr $DE40
ja3db:
        lda #$01
        cmp $B6,x
        beq ja3ef
        sta $B6,x
        lda #$FF
        sta $6E3F
        sta $0504,x
        lsr a
        sta $040E,x
ja3ef:
        lda $0504,x
        beq ja3f5
        rts
ja3f5:
        lda #$18
        jsr $A4E9
        lda $12
        bne ja3fe
ja3fe:
        lda #$1F
        ldy $C2,x
        cpy #$60
        bcs ja407
        lsr a
ja407:
        and $12
        bne ja436
        jsr $DBCE
        bcs ja436
        lda #$08
        sta $87,y
        lda $4E,x
        adc #$0C
        sta $54,y
        lda $3C,x
        adc #$00
        sta $42,y
        lda $051C
        and #$07
        tax
        lda $A351,x
        sta $77,y
        lda #$F0
        sta $0584,y
        ldx $10
ja436:
        jsr $DEB8
        jsr $DEC8
        lda $12
        and #$03
        bne ja45d
        lda $057E,x
        cmp #$10
        beq ja44d
        cmp #$F0
        bne ja44f
ja44d:
        inc $AF,x
ja44f:
        lda $AF,x
        lsr a
        inc $057E,x
        bcs ja45d
        dec $057E,x
        dec $057E,x
ja45d:
        lda $12
        and #$1F
        bne ja46b
        jsr $DC91
        lda $A34F,y
        sta $71,x
ja46b:
        rts
; --- Hand asm: bank5 $A46C overlap head + routines ($A46C-$A54E).
; $A46C-$A471 overlap head/table (adc $A46C,x at $A49A; adc $A46F,x at $A491;
; entries: $A46C bpl $A46E, $A46F brk / $A470 beq $A452 outward, byte-encoded in table):
        .byte $10, $00, $EC, $00, $F0, $E0
; $A472:
        lda #$02
        sta $02
        ldx #$36
        lda $AF
        and #$18
        bne ja480
        inx
        inx
ja480:
        jsr $F0D7
        ldx #$00
        lda $63
        cmp #$06
        bcc ja491
        inx
        cmp #$07
        bne ja491
        inx
ja491:
        lda $2A
        clc
        adc $A46F,x
        sta $00
        lda $CD
        clc
        adc $A46C,x
        sta $01
        lda $C9
        asl a
        asl a
        and #$0F
        sta $C9
        lda #$03
        sta $03
        ldx #$3A
        jsr $F0D7
        lda #$43
        sta $01FE,y
        rts
; $A4B8 table (lda $A4B8,y at $A4C9; lda $A4C0,y at $A4DC):
        .byte $3F, $1C, $04, $0F, $30, $30, $30, $FF, $17, $27, $37, $37
; $A4C4 (entry unproven: no jsr/jmp xref):
        ldx $0301
        ldy #$00
ja4c9:
        lda $A4B8,y
        sta $0302,x
        inx
        iny
        cpy #$08
        bcc ja4c9
        lda $12
        lsr a
        lsr a
        and #$03
        tay
        lda $A4C0,y
        sta $02FF,x
        dex
        stx $0301
        ldx $10
        rts
; $A4E9:
        sta $00
        ldy #$00
        lda $C2,x
        clc
ja4f1:
        sbc $00
        iny
        bcs ja4f1
        ldx #$1C
        lda #$70
        sta $00
ja4fb:
        lda #$70
        dey
        bmi ja502
        lda #$6E
ja502:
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
        bpl ja4fb
        ldx $10
        rts
; $A521:
        lda $C9
        bne ja54e
        jsr $E677
        lda $A8,x
        and #$20
        beq ja54e
        lda #$11
        sta $AF,x
        ldy #$01
        sty $C2,x
        lda $051B,x
        bpl ja541
        lda #$30
        sta $C2,x
        ldy #$19
ja541:
        sty $A1,x
        lda #$08
        sta $040E,x
        lda $4E,x
        adc #$03
        sta $4E,x
ja54e:
        rts
; --- Hand asm: bank5 $A54F FF padding ($A54F-$A5FF).
        .res $B1, $FF
; --- Hand asm: bank5 $A600 NMI tail table + $A610 routines ($A600-$A7C0).
; $A600-$A60F pointer table (lda $A600,x/$A601,x by $0725 at $A648; entry into it
; unproven - kept as data); $A610 entry (jmp $A610 from bank7 $C078 NMI tail);
; $A6D9/$A6FF $D385 dispatch routines with inline tables at $A6DF/$A705.
; $A600-$A60F table:
        .byte $02, $03, $3D, $AF, $F5, $BB, $BD, $D0, $61, $AF, $00, $7F, $BF, $BC, $55, $BD
; $A610:
        lda $FF
        and #$7C
        ora $0747
        sta $FF
        sta $2000
        lda $FE
        and #$E0
        sta $2001
        ldy $0726
        bne ja62c
        lda $FE
        ora #$1E
ja62c:  sta $FE
        ldx $2002
        lda #$00
        sta $2005
        sta $2005
        sta $2003
        lda #$02
        sta $4014
        lda $0725
        asl a
        tax
        lda $A600,x
        sta $00
        lda $A601,x
        sta $01
        jsr $D2EC
        lda #$3F
        sta $2006
        ldy #$00
        sty $2006
        sty $2006
        sty $2006
        lda $FF
        sta $2000
        lda $2002
        lda $FC
        sty $2005
        sta $2005
        lda $FE
        sta $2001
        sty $0301
        sty $0725
        dey
        sty $0302
        jsr $C032
        lda $F7
        sta $0744
        jsr $D346
        .byte $EE, $12, $00         ; inc $0012
        jsr $A6D9
        lda $2002
        lda $FF
        ora #$80
        sta $FF
        sta $2000
        rti
; $A6A0:
        jsr $B960
        jsr $D281
        ldy #$1F
ja6a8:  sta $E0,y
        dey
        bpl ja6a8
        sta $4011
        lda #$0F
        sta $4015
        sta $076B
        lda #$00
        sta $2001
        jsr $D24C
        jsr $D266
        inc $0726
        lda #$06
        sta $0768
        lda #$80
        sta $0100
        lda #$B0
        sta $FF
        sta $2000
        rts
; $A6D9:
        jsr $D174
        jsr $D385
; $A6DF-$A6E6 $D385 table:
        .byte $F0, $A6, $2D, $B2, $E5, $A6, $A9, $C0
        sta $0100
        lda #$00
        sta $076C
        rts
; $A6F0:
        lda $0736
        cmp #$03
        bcc ja6ff
        jsr $A8CF
        jsr $A918
        lda #$00
ja6ff:  jsr $D168
        jsr $D385
; $A705-$A70E $D385 table:
        .byte $0F, $A7, $1F, $AF, $2E, $A7, $37, $A7, $6D, $AB
        jsr $D29C
        lda #$0F
        jsr $BF9D
        lda $0568
        bne ja723
        lda #$01
        sta $EA
        inc $0568
ja723:  jsr $ADE0
        lda #$00
        jsr $BFB1
        jmp $C722
; $A72E:
        jsr $A8C1
        inc $0727
        jmp $C72D
; $A737:
        ldy #$00
ja739:  nop
        dey
        bne ja739
ja73d:  bit $2002
        bvc ja73d
        ldy #$00
ja744:  dey
        bne ja744
        ldy #$4A
ja749:  dey
        bne ja749
        lda $FF
        and #$FC
        ora $36
        sta $FF
        sta $2000
        lda $27
        ldy $28
        sta $2006
        sty $2006
        lda $2007
        lda $2007
        lda $2002
        lda $FC
        cmp #$60
        bne ja787
        lda #$80
        sta $0504
        jsr $A795
        lda $E8
        cmp #$08
        beq ja781
        jmp $ABF7
ja781:  inc $0736
        jmp $A795
ja787:  lda $E8
        cmp #$02
        bne ja795
        lda $12
        and #$03
        bne ja795
        inc $FC
ja795:  lda $F7
        cmp $0744
        beq ja7c0
        and #$10
        beq ja7c0
        lda #$00
        sta $0727
        sta $0761
        jsr $D250
        lda #$80
        sta $EA
        lda #$00
        sta $0747
        sta $0568
        sta $073E
        inc $0726
        inc $076C
ja7c0:  rts
; --- Hand asm: bank5 $A7C1 data table records ($A7C1-$A8C0).
; Records ; next $A8C1.
        .byte $7F, $F0, $01, $F8, $3F, $EE, $01, $F8, $4F, $F6, $01, $F0, $4F, $F4, $01, $F8
        .byte $5F, $EE, $01, $E8, $5F, $F0, $01, $F0, $5F, $F0, $01, $F8, $6F, $F8, $02, $78
        .byte $6F, $FA, $02, $80, $6F, $EE, $01, $D0, $6F, $F0, $01, $D8, $6F, $F4, $01, $E0
        .byte $6F, $F2, $01, $E8, $6F, $F6, $01, $F0, $6F, $F0, $01, $F8, $7F, $FC, $02, $78
        .byte $7F, $FE, $02, $80, $7F, $F0, $01, $D0, $7F, $F2, $01, $D8, $7F, $F4, $01, $E0
        .byte $7F, $F0, $01, $E8, $7F, $F2, $01, $F0, $8F, $EA, $02, $78, $8F, $EC, $02, $80
        .byte $9F, $EA, $02, $78, $9F, $EC, $02, $80, $FF, $E8, $21, $70, $07, $E8, $22, $28
        .byte $07, $E8, $23, $50, $07, $E8, $20, $A0, $0F, $E8, $21, $20, $0F, $E8, $22, $78
        .byte $5F, $E8, $23, $40, $17, $E8, $20, $E0, $1F, $E8, $21, $10, $1F, $E8, $22, $28
        .byte $5F, $E8, $23, $60, $1F, $E8, $20, $A0, $4F, $E8, $21, $80, $1F, $E8, $22, $E0
        .byte $1F, $E8, $23, $E8, $27, $E8, $20, $78, $27, $E8, $21, $C8, $27, $E8, $22, $E8
        .byte $2F, $E8, $23, $28, $2F, $E8, $20, $D8, $37, $E8, $21, $10, $37, $E8, $22, $C8
        .byte $3F, $E8, $23, $A8, $3F, $E8, $20, $18, $47, $E8, $21, $08, $47, $E8, $22, $48
        .byte $4F, $E8, $23, $E0, $AF, $E8, $01, $40, $B4, $E8, $02, $20, $9F, $E8, $03, $58
        .byte $AD, $E8, $00, $48, $92, $E8, $01, $70, $95, $E8, $02, $88, $8F, $E8, $03, $90
        .byte $95, $E8, $00, $B0, $98, $E8, $01, $8A, $78, $E8, $02, $95, $93, $E8, $03, $8E
; --- Hand asm: bank5 $A8C1 routines + $A932 data ($A8C1-$A9A5).
; $A8C1 entry (jsr $A8C1 from $A72E in queued S1 draft + $AE41); $A8CF/$A918 jsr
; targets from $A6F7/$A6FA in queued S1 draft; $A932-$A9A5 data (FD-terminated
; records, $1D stride; read via lda $A7C1,y backwards-copy at $A8C3 for $A7C1 table,
; $A932 span consumed by following code - no literal reader found in bank5/bank7).
; $A8C1:
        ldy #$FF
ja8c3:  lda $A7C1,y
        sta $0200,y
        dey
        cpy #$FF
        bne ja8c3
        rts
; $A8CF:
        ldx #$6B
        lda $12
        and #$0F
        bne ja8e8
ja8d7:  inc $0267,x
        lda $0267,x
        and #$23
        sta $0267,x
        dex
        dex
        dex
        dex
        bpl ja8d7
ja8e8:  lda $12
        bne ja8ee
        inc $26
ja8ee:  lda $026C
        cmp #$37
        bcc ja8fe
        lda #$00
        sta $26
        lda #$F8
        sta $026C
ja8fe:  lda $26
        beq ja917
        lda $12
        and #$03
        bne ja917
        inc $026C
        inc $026C
        inc $026F
        inc $026F
        inc $026F
ja917:  rts
; $A918:
        ldx #$2B
ja91a:  lda $12
        and #$07
        bne ja931
ja920:  inc $02D3,x
        lda $02D3,x
        and #$03
        sta $02D3,x
        dex
        dex
        dex
        dex
        bpl ja920
ja931:  rts
; $A932-$A9A5 data:
        .byte $DA, $DF, $ED, $DE, $EB, $F4, $E0, $DA, $E7, $E8, $E7, $F4, $F0, $DA, $EC, $F4
        .byte $DD, $DE, $EC, $ED, $EB, $E8, $F2, $DE, $DD, $9C, $F4, $F4, $FD, $E2, $E6, $E9
        .byte $DA, $F4, $ED, $E8, $E5, $DD, $F4, $E5, $E2, $E7, $E4, $F4, $DA, $F4, $EC, $E5
        .byte $DE, $DE, $E9, $E2, $E7, $E0, $F4, $F4, $F4, $FD, $EC, $E9, $DE, $E5, $E5, $F4
        .byte $F0, $DA, $EC, $F4, $DC, $DA, $EC, $ED, $F4, $E8, $E7, $F4, $E9, $EB, $E2, $E7
        .byte $DC, $DE, $EC, $EC, $F4, $F4, $FD, $F3, $DE, $E5, $DD, $DA, $CF, $F4, $EC, $E1
        .byte $DE, $F4, $F0, $E2, $E5, $E5, $F4, $F0, $DA, $E4, $DE, $F4, $E8, $E7, $E5, $F2
        .byte $F4, $F4, $F4, $FD
; --- Hand asm: bank5 $A9A6 data records ($A9A6-$AAE4).
; Records $AA91; next $AAE5.
        .byte $F0, $E2, $ED, $E1, $F4, $ED, $E1, $DE, $F4, $E9, $E8, $F0, $DE, $EB, $F4, $E8
        .byte $DF, $F4, $E7, $E8, $CF, $D3, $F4, $F4, $F4, $F4, $F4, $F4, $FD, $ED, $EB, $E2
        .byte $DF, $E8, $EB, $DC, $DE, $F4, $EC, $DE, $DA, $E5, $DE, $DD, $F4, $E2, $E7, $F4
        .byte $DA, $F4, $E9, $DA, $E5, $DA, $DC, $DE, $F4, $FD, $E2, $E7, $F4, $E1, $F2, $EB
        .byte $EE, $E5, $DE, $CF, $F4, $ED, $E8, $F4, $DB, $EB, $DE, $DA, $E4, $F4, $ED, $E1
        .byte $DE, $F4, $F4, $F4, $F4, $F4, $FD, $EC, $DE, $DA, $E5, $9C, $DC, $EB, $F2, $EC
        .byte $ED, $DA, $E5, $EC, $F4, $E6, $EE, $EC, $ED, $F4, $DB, $DE, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $FD, $E9, $E5, $DA, $DC, $DE, $DD, $F4, $E2, $E7, $F4, $EC, $ED
        .byte $DA, $ED, $EE, $DE, $EC, $F4, $E2, $E7, $F4, $D6, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $FD, $F0, $DE, $E5, $E5, $F4, $E0, $EE, $DA, $EB, $DD, $DE, $DD, $F4, $E9, $DA
        .byte $E5, $DA, $DC, $DE, $EC, $CF, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $FD, $E5, $E2
        .byte $E7, $E4, $F4, $EC, $DE, $ED, $F4, $E8, $EE, $ED, $F4, $E8, $E7, $F4, $E1, $E2
        .byte $EC, $F4, $E6, $E8, $EC, $ED, $F4, $F4, $F4, $F4, $FD, $DA, $DD, $EF, $DE, $E7
        .byte $ED, $EE, $EB, $DE, $EC, $E8, $E6, $DE, $F4, $EA, $EE, $DE, $EC, $ED, $F4, $F2
        .byte $DE, $ED, $CF, $CF, $CF, $F4, $F4, $FD, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $0E
        .byte $D1, $D9, $D8, $D7, $F4, $E7, $E2, $E7, $ED, $DE, $E7, $DD, $E8, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $FD, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $FD, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $FD
; --- Hand asm: bank5 $AAE5 data records ($AAE5-$AB6C).
; Records ; next $AB6D.
        .byte $32, $4F, $6C, $89, $A6, $C3, $E0, $FD, $1A, $37, $54, $71, $8E, $AB, $C8, $A9
        .byte $A9, $A9, $A9, $A9, $A9, $A9, $A9, $AA, $AA, $AA, $AA, $AA, $AA, $AA, $00, $00
        .byte $00, $00, $00, $00, $00, $CC, $05, $05, $05, $05, $05, $05, $05, $CC, $03, $03
        .byte $03, $03, $03, $03, $0B, $03, $AB, $AB, $AB, $AB, $AB, $AB, $AB, $AB, $4D, $70
        .byte $93, $B6, $D9, $FC, $1F, $42, $65, $88, $AB, $CE, $F1, $F1, $F1, $F1, $4D, $70
        .byte $93, $B6, $D9, $FC, $1F, $42, $65, $88, $AB, $CE, $F1, $F1, $B0, $B0, $B0, $B0
        .byte $B0, $B0, $B1, $B1, $B1, $B1, $B1, $B1, $B1, $B1, $B1, $B1, $B0, $B0, $B0, $B0
        .byte $B0, $B0, $B1, $B1, $B1, $B1, $B1, $B1, $B1, $B1, $69, $AF, $84, $AF, $AA, $AF
        .byte $C6, $AF, $DB, $AF, $EF, $AF, $14, $B0
; $AB6D delay/PPU-wait routine (fallthrough entry, unproven by xref);
; $ABE5 $D385 dispatch routine with inline table at $ABEB, ends rts $AC06.
; $AB6D:
        ldy #$00
jab6f:  nop
        dey
        bne jab6f
jab73:  bit $2002
        bvc jab73
        ldy #$00
jab7a:  dey
        bne jab7a
        ldy #$4A
jab7f:  dey
        bne jab7f
        lda $FF
        and #$FC
        ora $36
        sta $FF
        sta $2000
        lda $27
        ldy $28
        sta $2006
        sty $2006
        lda $2007
        lda $2007
        lda $2002
        jsr $A795
        lda $0726
        bne jac06
        lda $0504
        bne jabf7
        lda $3F
        bne jabe5
        lda $12
        and #$03
        bne jac06
        inc $FC
        lda $FC
        cmp #$F0
        bne jabcb
        lda #$00
        sta $FC
        lda $0747
        eor #$02
        sta $0747
jabcb:  lda $0761
        bne jabe5
        lda $31
        bne jabdf
        lda $FC
        cmp #$60
        bne jabdf
        lda #$05
        sta $0761
jabdf:  lda $FC
        and #$07
        bne jac06
jabe5:  lda $0761
        jsr $D385
; $ABEB-$ABF6 $D385 table:
        .byte $31, $AC, $73, $AC, $A8, $AC, $FA, $AC, $7C, $AD, $15, $AE
jabf7:  jsr $AC07
        lda $33
        beq jabe5
        lda $0761
        beq jac06
        jmp $ABE5
jac06:  rts
; --- Hand asm: bank5 $AC07 routines + $AC11 data ($AC07-$AD5D).
; $AC07 entry (jsr $AC07 from $ABF7 + $AE1F beyond);
; $AC11-$AC30 data (32B, read by lda $AC11,y copy loop at $AC5E);
; $AC31 entry unproven (fallthrough after data, no xref - decoded as reached);
; $ACFA entry (jsr $ACFA from $AF02 beyond). Ends rts $AD5D, next $AD5E.
; $AC07:
        lda $12
        and #$03
        bne jac10
        dec $0504
jac10:  rts
; --- Hand asm: bank5 $AC11 data records ($AC11-$AC30).
; Records ; next $AC31.
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $FD
; $AC31:
        lda $FC
        and #$0F
        beq jac3d
        lda #$03
        sta $0761
        rts
jac3d:  lda $2B
        sta $0302
        lda $2C
        sta $0303
        jsr $AEC1
        lda $2B
        sta $0325
        lda $2C
        sta $0326
        lda #$20
        sta $0304
        sta $0327
        ldy #$1F
jac5e:  lda $AC11,y
        sta $0305,y
        sta $0328,y
        dey
        bpl jac5e
        lda #$FF
        sta $0348
        inc $0761
        rts
        ldx $33
        lda $AAE5,x
        sta $00
        lda $AAF4,x
        sta $01
        ldy #$1D
        lda $2B
        sta $0302
        lda $2C
        clc
        adc #$03
        sta $0303
        sty $0304
        lda #$FF
        sta $0305,y
        dey
jac97:  lda ($00),y
        sta $0305,y
        dey
        bpl jac97
        jsr $AEC1
        inc $33
        inc $0761
        rts
        lda $33
        and #$01
        beq jacf6
        lda $33
        cmp #$0F
        bne jacb8
        lda #$00
        sta $33
jacb8:  ldx $32
        lda $AB13,x
        sta $02
        lda $AB1B,x
        sta $03
        ldy #$08
        lda $2D
        sta $0302
        lda $2E
        sta $0303
        sty $0304
        lda #$FF
        sta $0305,y
        dey
jacd9:  lda ($02),y
        sta $0305,y
        dey
        bpl jacd9
        lda $2E
        clc
        adc #$08
        sta $2E
        bne jacee
        lda #$C0
        sta $2E
jacee:  inc $32
        lda $32
        and #$07
        sta $32
jacf6:  inc $0761
        rts
; $ACFA:
        ldx $31
        lda $AB23,x
        sta $00
        lda $AB41,x
        sta $01
        ldy #$20
        lda $29
        sta $0302
        lda $2A
        sta $0303
        sty $0304
        lda #$FF
        sta $0305,y
        dey
jad1b:  lda ($00),y
        sta $0305,y
        dey
        bpl jad1b
        lda $2A
        clc
        adc #$20
        sta $2A
        lda $29
        adc #$00
        sta $29
        inc $31
        lda $31
        cmp #$10
        beq jad40
        cmp #$1E
        .byte $D0, $22              ; bne $AD5E
        lda #$00
        sta $31
jad40:  lda $2A
        cmp #$C0
        bne jad5a
        lda $29
        and #$23
        cmp #$23
        bne jad5a
        lda #$00
        sta $2A
        lda $29
        and #$28
        eor #$08
        sta $29
jad5a:  inc $0761
        rts
; --- Hand asm: bank5 $AD5E routines + $AD64 data ($AD5E-$AE14).
; $AD5E entry (jmp $AD5E from $ADDD in-slice + bne $AD5E in prior slice);
; $AD64-$AD7B data (read by lda $AD64,y copy loop at $ADA4);
; $AD7C entry (jsr $AD7C from $AF19 beyond); $ADE0 entry (jsr $ADE0 from $A723).
; Ends rts $AE14, next $AE15.
; $AD5E:
        lda #$00
        sta $0761
        rts
; --- Hand asm: bank5 $AD64 data records ($AD64-$AD7B).
; Records ; next $AD7C.
        .byte $00, $00, $00, $00, $00, $00, $00, $CC, $00, $00, $00, $00, $00, $00, $00, $CC
        .byte $00, $00, $00, $00, $00, $00, $00, $CC
; $AD7C:
        lda #$14
        sta $02
        lda #$B2
        sta $03
        ldy #$18
        lda $2F
        sta $0302
        sta $031D
        lda $30
        sta $0303
        eor #$20
        sta $031E
        sty $0304
        sty $031F
        lda #$FF
        sta $0320,y
        dey
jada4:  lda ($02),y
        sta $0305,y
        lda $AD64,y
        sta $0320,y
        dey
        bpl jada4
        lda $30
        clc
        adc #$20
        sta $30
        bne jadc5
        lda $2F
        eor #$08
        sta $2F
        lda #$C0
        sta $30
jadc5:  inc $27
        inc $27
        lda $27
        and #$04
        beq jaddd
        lda $36
        eor #$02
        sta $36
        lda $27
        and #$28
        eor #$08
        sta $27
jaddd:  jmp $AD5E
; $ADE0:
        lda #$2A
        sta $27
        lda #$20
        sta $29
        lda #$28
        sta $2B
        lda #$2B
        sta $2D
        lda #$23
        sta $2F
        lda #$00
        sta $28
        sta $2A
        sta $2C
        sta $31
        sta $32
        sta $33
        sta $0761
        sta $0747
        sta $FC
        lda #$C0
        sta $2E
        sta $30
        lda #$02
        sta $36
        rts
; --- Hand asm: bank5 $AE15 routines + $AE4F $D385 table ($AE15-$AF18).
; $AE15 head (fallthrough after prior slice rts $AE14; no xref hit -
; decoded as reached; bne at $AE59 targets $AE14 rts, byte-encoded below);
; $AE4A $D385 dispatch (lda $35 + jsr $D385 at $AE4C, table $AE4F-$AE54);
; $AEC1/$AEEE jsr-proven helpers. Ends rts $AF18, next $AF19.
; $AE15:
        lda $0747
        bne jae4a
        lda $0504
        beq jae30
        jsr $AC07
        lda #$01
        sta $3F
        lda $E8
        cmp #$02
        bne jae49
        lda #$00
        sta $3F
jae30:  lda $31
        bne jae4a
        lda $35
        bne jae4a
        lda #$00
        sta $0761
        sta $35
        sta $34
        jsr $A8C1
        lda #$03
        sta $0736
jae49:  rts
jae4a:  lda $35
        jsr $D385
; $AE4F-$AE54 $D385 table:
        .byte $55, $AE, $02, $AF, $19, $AF
        lda $FC
        and #$07
        .byte $D0, $B9              ; bne $AE14
        lda $FC
        cmp #$F0
        bne jae72
        lda #$00
        sta $FC
        lda $0747
        eor #$02
        sta $0747
        lda #$90
        sta $0504
jae72:  lda $34
        asl a
        tax
        lda $AB5F,x
        sta $00
        lda $AB60,x
        sta $01
        lda $2B
        sta $0302
        lda $2C
        sta $0303
        lda #$20
        sta $0304
        lda #$FF
        ldy #$1F
        sta $0306,y
jae96:  lda $AC11,y
        sta $0305,y
        dey
        bpl jae96
        lda $34
        cmp #$07
        beq jaebb
        ldy #$00
        lda ($00),y
        cmp $2B
        bne jaebb
        iny
        lda ($00),y
        and #$F0
        cmp $2C
        bne jaebb
        jsr $AEEE
        inc $34
jaebb:  jsr $AEC1
        inc $35
        rts
; $AEC1:
        lda $2C
        clc
        adc #$20
        sta $2C
        lda $2B
        adc #$00
        sta $2B
        and #$03
        cmp #$03
        bne jaee6
        lda $2C
        cmp #$C0
        bne jaee6
        lda #$00
        sta $2C
        lda $2B
        and #$28
        eor #$08
        sta $2B
jaee6:  rts
; $AEE7-$AEED table:
        .byte $1B, $26, $1C, $15, $14, $25, $1A
; $AEEE:
        ldx $34
        ldy $AEE7,x
        lda #$FF
        sta $0325,y
        dey
jaef9:  lda ($00),y
        sta $0325,y
        dey
        bpl jaef9
        rts
; $AF02:
        jsr $ACFA
        lda $0761
        beq jaf0f
        inc $35
        jmp $AF13
jaf0f:  lda #$00
        sta $35
        lda #$05
        sta $0761
        rts
; --- Hand asm: bank5 $AF19 dispatch + $AF3D records ($AF19-$AFEC).
; $AF19:
        jsr $AD7C
        jmp $AF0F
; $AF1F (entry unproven: no jsr/jmp xref):
        lda $073D
        jsr $D385
; $AF25-$AF2A $D385 table (words: $D266/$AF2B/$AF34):
        .byte $66, $D2, $2B, $AF, $34, $AF
; $AF2B:
        lda #$01
        sta $0725
        inc $073D
        rts
; $AF34:
        lda #$04
        sta $0725
        inc $0736
        rts
; --- Hand asm: bank5 $AF3D records records ($AF3D-$AFEC).
; Records ; next $AFED.
        .byte $3F, $00, $20, $0F, $30, $1C, $15, $0F, $2B, $0F, $00, $0F, $01, $12, $21, $0F
        .byte $0F, $0A, $12, $0F, $30, $12, $02, $0F, $2B, $0F, $00, $0F, $16, $26, $30, $0F
        .byte $0F, $19, $21, $FF, $20, $1F, $DE, $FD, $28, $1F, $DE, $FD, $22, $6B, $09, $0F
        .byte $10, $11, $12, $13, $14, $15, $16, $17, $22, $7F, $01, $FD, $23, $E0, $08, $00
        .byte $00, $00, $00, $00, $00, $00, $CC, $22, $88, $18, $1C, $1E, $20, $22, $24, $26
        .byte $28, $2A, $2C, $2E, $30, $32, $34, $36, $38, $3A, $3C, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $FD, $23, $E8, $08, $00, $00, $00, $00, $00, $00, $00, $CC, $22, $A7, $19
        .byte $1B, $1D, $1F, $21, $23, $25, $27, $29, $2B, $2D, $2F, $31, $33, $35, $37, $39
        .byte $3B, $3D, $F4, $F4, $F4, $F4, $F4, $F4, $FD, $22, $CA, $0E, $3E, $40, $42, $F4
        .byte $4B, $4D, $51, $53, $58, $5A, $5F, $61, $08, $18, $22, $DF, $01, $FD, $22, $EA
        .byte $0D, $3F, $41, $43, $F4, $4C, $4E, $52, $54, $59, $5B, $60, $62, $09, $22, $FF
; --- Hand asm: bank5 $AFED data records ($AFED-$B08F).
; Records $B00D; next $B090.
        .byte $01, $FD, $23, $09, $17, $44, $46, $48, $4A, $1A, $FD, $4F, $55, $56, $FD, $5C
        .byte $63, $65, $0A, $0C, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $FD, $23, $F0, $08, $00
        .byte $00, $00, $00, $00, $00, $00, $CC, $23, $29, $17, $45, $47, $49, $49, $67, $47
        .byte $50, $47, $57, $5D, $5E, $64, $66, $0B, $0D, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $FD, $23, $C7, $01, $CC, $23, $CF, $01, $CC, $23, $D7, $01, $CC, $23, $DF, $01
        .byte $CC, $23, $E7, $01, $CC, $23, $EF, $01, $CC, $23, $FF, $01, $CC, $2A, $00, $20
        .byte $68, $68, $68, $68, $68, $68, $68, $68, $68, $68, $68, $68, $69, $69, $69, $69
        .byte $69, $69, $69, $69, $68, $68, $68, $68, $68, $68, $71, $7A, $78, $75, $7A, $F4
        .byte $2A, $20, $20, $68, $68, $6A, $6A, $68, $68, $68, $68, $68, $68, $68, $6A, $6A
        .byte $6A, $6A, $6A, $6A, $6A, $6A, $68, $68, $68, $68, $68, $68, $6A, $77, $76, $79
        .byte $78, $F4, $F4
; --- Hand asm: bank5 $B090 data records ($B090-$B226).
; Records ; next $B227.
        .byte $2A, $40, $20, $73, $73, $76, $7B, $6A, $68, $68, $68, $68, $68, $6A, $6A, $70
        .byte $6F, $6D, $6D, $6D, $6D, $6D, $6D, $6D, $6E, $70, $6F, $6D, $6D, $78, $79, $7A
        .byte $F4, $F4, $F4, $2A, $60, $20, $73, $7A, $75, $76, $68, $68, $68, $68, $6A, $6A
        .byte $6A, $6A, $6D, $6B, $6B, $6B, $6B, $6B, $6B, $6B, $6B, $6B, $6D, $6B, $6C, $6C
        .byte $79, $7A, $F4, $F4, $F4, $F4, $2A, $80, $20, $73, $7A, $77, $78, $68, $6A, $6A
        .byte $6A, $6A, $6A, $70, $6D, $6D, $6B, $71, $73, $73, $73, $75, $73, $75, $73, $73
        .byte $73, $76, $71, $72, $72, $73, $73, $73, $75, $2A, $A0, $20, $73, $77, $76, $77
        .byte $6A, $6A, $6A, $6A, $6A, $6A, $6F, $6D, $6C, $6B, $71, $74, $77, $74, $73, $71
        .byte $75, $74, $75, $76, $72, $75, $71, $75, $75, $72, $72, $75, $2A, $C0, $20, $71
        .byte $78, $7A, $78, $70, $70, $6F, $6D, $6D, $6D, $6B, $6B, $6B, $6B, $78, $7A, $79
        .byte $79, $F4, $79, $74, $79, $79, $79, $78, $77, $72, $73, $F4, $79, $73, $75, $2A
        .byte $E0, $20, $73, $77, $7A, $77, $6D, $6D, $6C, $6B, $6B, $6B, $6B, $6B, $6B, $6B
        .byte $79, $76, $73, $75, $77, $75, $77, $75, $76, $79, $7A, $78, $77, $75, $78, $78
        .byte $75, $78, $2B, $00, $20, $73, $78, $77, $78, $6C, $6B, $6B, $6C, $6B, $6B, $6B
        .byte $6B, $6B, $6B, $6B, $6C, $74, $77, $72, $77, $76, $F4, $7A, $78, $F4, $79, $7A
        .byte $7A, $72, $75, $78, $73, $2B, $20, $20, $71, $78, $7A, $77, $6C, $6C, $6C, $6C
        .byte $6C, $6C, $6B, $6B, $6B, $6B, $6B, $6B, $79, $79, $73, $79, $79, $79, $F4, $77
        .byte $76, $F4, $77, $78, $74, $78, $72, $75, $2B, $40, $20, $73, $77, $7A, $79, $7A
        .byte $77, $6C, $6C, $6C, $6C, $6C, $6C, $6C, $6B, $6B, $6B, $6B, $6C, $79, $78, $72
        .byte $76, $F4, $79, $F4, $77, $F4, $7A, $F4, $7A, $72, $75, $2B, $60, $20, $71, $78
        .byte $7A, $74, $73, $76, $6C, $6C, $6C, $6C, $6C, $6C, $6C, $6C, $6C, $6B, $6B, $6C
        .byte $7A, $78, $79, $77, $F4, $79, $7A, $7A, $F4, $79, $F4, $73, $73, $75, $2B, $80
        .byte $20, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $2B, $E0, $18, $5A, $AA, $AA, $FA, $FA, $FA, $76, $15, $55, $FA, $FE, $77
        .byte $55, $55, $55, $55, $55, $DF, $FF
; --- Hand asm: bank5 $B227 routines ($B227-$B302).
; $B227-$B22C record tail bytes:
        .byte $FF, $75, $55, $55, $55, $FF
; $B22D (entry unproven: no jsr/jmp xref):
        jsr $D24C
        jsr $D168
        jsr $D385
; $B236-$B23B $D385 table (words: $B242/$B3CF/$B3FA):
        .byte $42, $B2, $CF, $B3, $FA, $B3
        bit $5E60
        rts
; $B240 (entry unproven: no jsr/jmp xref):
        bcc jb2a2
        lda $073B
        jsr $D385
; $B248-$B24D $D385 table (words: $B40A/$B24E/$B261):
        .byte $0A, $B4, $4E, $B2, $61, $B2
; $B24E:
        ldy #$00
jb250:
        lda $BC19,y
        sta $7F00,y
        iny
        cpy #$A6
        bcc jb250
        jsr $D266
        jmp $B41D
; $B262 (entry unproven: no jsr/jmp xref):
        jsr $B5D8
        jsr $B603
        jsr $B63C
        jsr $B5B5
        ldy $073E
        bne jb27b
        lda #$02
        sta $0725
        inc $073E
        rts
jb27b:
        dey
        bne jb28b
        inc $073E
        lda #$05
        sta $0725
        lda #$00
        sta $19
        rts
jb28b:
        lda #$00
        sta $0726
        lda $F5
        and #$10
        .byte $F0, $6D
        lda #$00
        sta $073E
        sta $073B
        lda $19
        cmp #$03
jb2a2:
        bne jb2aa
        lda #$01
        sta $0736
        rts
jb2aa:
        cmp #$04
        bne jb2b4
        lda #$02
        sta $0736
        rts
jb2b4:
        lda $19
        sta $0772
        jsr $B911
        lda $07A0
        cmp #$01
        bne jb2ee
        lda $0796
        and #$14
        sta $00
        ldy #$29
jb2cc:
        lda $BAE3,y
        sta $0777,y
        dey
        cpy #$0C
        bcs jb2cc
        ldy #$DF
jb2d9:
        lda $BB15,y
        sta $0600,y
        dey
        cpy #$FF
        bne jb2d9
        lda $00
        sta $0796
        lda #$02
        sta $07A0
jb2ee:
        ldx #$0F
        lda #$00
jb2f2:
        sta $E0,x
        dex
        bpl jb2f2
        ldy #$DA
jb2f9:
        sta $0700,y
        iny
        bne jb2f9
        inc $076C
        rts
; --- Hand asm: bank5 $B303 routines ($B303-$B420).
; $B303 (entry via beq $B303 at $B294 in prior slice):
        lda $F5
        and #$20
        beq jb319
        lda #$04
        sta $EB
        inc $19
        lda $19
        cmp #$05
        bne jb319
        lda #$00
        sta $19
jb319:
        lda $19
        bne jb32f
        lda $1A
        and #$01
        beq jb328
        inc $19
        jmp $B32F
jb328:
        lda #$40
        sta $1B
        jmp $B384
jb32f:
        lda $19
        cmp #$01
        bne jb347
        lda $1A
        and #$02
        beq jb340
        inc $19
        jmp $B347
jb340:
        lda #$58
        sta $1B
        jmp $B384
jb347:
        lda $19
        cmp #$02
        bne jb35f
        lda $1A
        and #$04
        beq jb358
        inc $19
        jmp $B35F
jb358:
        lda #$70
        sta $1B
        jmp $B384
jb35f:
        lda $19
        cmp #$03
        bne jb375
        lda $1A
        bne jb36e
        inc $19
        jmp $B375
jb36e:
        lda #$90
        sta $1B
        jmp $B384
jb375:
        lda $1A
        cmp #$07
        bne jb380
        dec $19
        jmp $B35F
jb380:
        lda #$A8
        sta $1B
jb384:
        lda #$1C
        .byte $8D, $4D, $00
        ldy $1B
        jsr $B574
        lda #$40
        ldy #$28
        jsr $B596
        jsr $B5B5
        ldx #$08
        lda #$43
        sta $00
jb39e:
        lsr $02
        bcc jb3b6
        lda $00
        sta $0218,x
        lda #$D2
        sta $0219,x
        lda #$01
        sta $021A,x
        lda #$30
        sta $021B,x
jb3b6:
        lda $00
        clc
        adc #$18
        sta $00
        dex
        dex
        dex
        dex
        bpl jb39e
        lda #$21
        sta $00
        lda #$07
        sta $01
        jsr $B529
        rts
; $B3CF (entry unproven: no jsr/jmp xref):
        lda $073B
        jsr $D385
; $B3D8-$B3E1 $D385 table (words: $B412/$B24E/$B678/$B3DF/$B3F4):
        .byte $12, $B4, $4E, $B2, $78, $B6, $DF, $B3, $F4, $B3
; $B3E2:
        ldx #$02
jb3e1:
        txa
        pha
        jsr $BA18
        pla
        tax
        dex
        bpl jb3e1
        lda #$00
        sta $4015
        inc $073B
        rts
; $B3F4 (fallthrough after rts):
        lda #$00
        sta $0736
        rts
; $B3FA (entry unproven: no jsr/jmp xref):
        lda $073B
        jsr $D385
; $B400-$B409 $D385 table (words: $B412/$B24E/$B425/$B3DF/$B3F4):
        .byte $12, $B4, $4E, $B2, $25, $B4, $DF, $B3, $F4, $B3
; $B40A:
        ldx #$02
jb40c:
        jsr $BA40
        dex
        bpl jb40c
        inc $0726
        jmp $B41D
; $B418 (fallthrough block after jmp $B41D):
        lda #$00
        sta $0726
; $B41D:
        inc $073B
        rts
; --- Hand asm: bank5 $B421 routines ($B421-$B4FC).
; $B421 (entry unproven: no jsr/jmp xref):
        bmi jb46b
        rts
; $B424 (dispatch idx2 target $B425 skips sei):
        sei
        ldy $073E
        bne jb433
        lda #$06
        sta $0725
        inc $073E
        rts
jb433:
        dey
        bne jb443
        lda #$07
        sta $0725
        inc $073E
        lda #$00
        sta $19
        rts
jb443:
        lda #$00
        sta $0726
        lda $F5
        and #$10
        beq jb4a6
        lda $19
        cmp #$03
        bne jb462
        lda #$00
        sta $073E
        sta $073B
        lda #$01
        sta $0736
        rts
jb462:
        lda $19
        asl a
        tax
        lda $BAD1,x
        sta $00
jb46b:
        lda $BAD2,x
        sta $01
        ldy #$31
jb472:
        lda $BAE3,y
        sta ($00),y
        dey
        bpl jb472
        lda #$08
        sta $EB
        iny
        lda $B95E
        sta $00
        lda $B95F
        sta $01
        lda $BAD7,x
        sta $02
        lda $BAD8,x
        sta $03
jb493:
        lda ($00),y
        sta ($02),y
        jsr $BAB8
        lda $00
        cmp #$F5
        bne jb493
        lda $01
        cmp #$BB
        bne jb493
jb4a6:
        lda $F5
        and #$20
        beq jb4bc
        lda #$04
        sta $EB
        inc $19
        lda $19
        cmp #$04
        bne jb4bc
        lda #$00
        sta $19
jb4bc:
        jsr $B502
        lda $19
        cmp #$03
        beq jb4d5
        asl a
        bne jb4cb
        clc
        adc #$01
jb4cb:
        and $1A
        beq jb4d5
        inc $19
        asl a
        jmp $B4CB
jb4d5:
        ldx $19
        lda $B421,x
        sta $1B
        lda #$4C
        .byte $8D, $4D, $00
        ldy $1B
        dey
        dey
        dey
        dey
        jsr $B574
        lda #$2C
        ldy #$58
        jsr $B596
        lda #$20
        sta $00
        lda #$CD
        sta $01
        jsr $B529
        rts
; --- Hand asm: bank5 $B4FD table + $B502 routines ($B4FD-$B5B4).
; $B4FD table (lda $B4FD,x at $B51E):
        .byte $01, $01, $02, $02, $04
; $B502:
        lda #$00
        sta $1A
        ldx #$04
jb508:
        lda $B23C,x
        sta $00
        lda $B23D,x
        sta $01
        ldy #$07
jb514:
        lda ($00),y
        cmp #$F4
        bne jb524
        dey
        bpl jb514
        lda $B4FD,x
        ora $1A
        sta $1A
jb524:
        dex
        dex
        bpl jb508
        rts
; $B529:
        lda #$00
        ldx #$00
jb52d:
        pha
        asl a
        tay
        lda $B23C,y
        sta $02
        lda $B23D,y
        sta $03
        lda $00
        sta $0302,x
        lda $01
        sta $0303,x
        lda #$08
        sta $0304,x
        ldy #$00
jb54b:
        lda ($02),y
        sta $0305,x
        inx
        iny
        cpy #$08
        bne jb54b
        lda $01
        clc
        adc #$60
        sta $01
        lda $00
        adc #$00
        sta $00
        pla
        clc
        adc #$01
        inx
        inx
        inx
        cpx #$21
        bne jb52d
        lda #$FF
        sta $0302,x
        rts
; $B574:
        inc $1D
        ldx #$68
        lda $1D
        and #$04
        beq jb580
        inx
        inx
jb580:
        stx $1C
        sty $0200
        lda #$01
        sta $0202
        .byte $AD, $4D, $00
        sta $0203
        lda $1C
        sta $0201
        rts
; $B596:
        ldx #$08
jb598:
        pha
        sta $020C,x
        tya
        sta $020F,x
        lda #$D0
        sta $020D,x
        lda #$00
        sta $020E,x
        pla
        clc
        adc #$18
        dex
        dex
        dex
        dex
        bpl jb598
        rts
; --- Hand asm: bank5 $B5B5 routines ($B5B5-$B677).
; $B5B5:
        lda #$00
        sta $02
        ldy #$29
        ldx #$04
jb5bd:
        lda $BAC5,x
        sta $00
        lda $BAC6,x
        sta $01
        asl $02
        lda ($00),y
        beq jb5d3
        lda $02
        ora #$01
        sta $02
jb5d3:
        dex
        dex
        bpl jb5bd
        rts
; $B5D8:
        ldx #$00
        ldy #$00
        jsr $B5EA
        ldx #$32
        ldy #$0E
        jsr $B5EA
        ldx #$64
        ldy #$1C
; $B5EA:
        lda $6002,x
        ora #$D0
        sta $7F3A,y
        lda $6003,x
        ora #$D0
        sta $7F3E,y
        lda $6004,x
        ora #$D0
        sta $7F42,y
        rts
; $B603:
        ldx #$28
        lda #$00
        sta $02
        jsr $B623
        lda #$28
        clc
        adc #$32
        tax
        lda #$06
        sta $02
        jsr $B623
        lda #$28
        clc
        adc #$64
        tax
        lda #$0C
        sta $02
; $B623:
        lda #$00
        sta $00
        lda $6002,x
        jsr $B8D2
        ldx $02
        sta $7F79,x
        tya
        sta $7F78,x
        lda $00
        sta $7F77,x
        rts
; $B63C:
        jsr $B502
        lda $1A
        and #$01
        beq jb64c
        ldx #$00
        ldy #$00
        jsr $B663
jb64c:
        lda $1A
        and #$02
        beq jb659
        ldx #$0E
        ldy #$06
        jsr $B663
jb659:
        lda $1A
        and #$04
        beq jb677
        ldx #$1C
        ldy #$0C
; $B663:
        lda #$F4
        sta $7F3A,x
        sta $7F3E,x
        sta $7F42,x
        sta $7F77,y
        sta $7F78,y
        sta $7F79,y
jb677:
        rts
; --- Hand asm: bank5 $B678 routines ($B678-$B830).
; $B678 (entry unproven: no jsr/jmp xref):
        ldy $073E
        bne jb692
        lda #$06
        sta $0725
        inc $073E
        lda #$00
        sta $19
        sta $1E
        sta $1F
        sta $20
        jmp $B502
jb692:
        lda #$00
        sta $0726
        lda $F5
        and #$10
        beq jb6ac
        lda $19
        cmp #$03
        bne jb6ac
        lda #$00
        sta $073E
        inc $073B
        rts
jb6ac:
        lda $F5
        and #$20
        beq jb6c6
        lda #$04
        sta $EB
        inc $19
        lda $19
        cmp #$04
        bne jb6c2
        lda #$00
        sta $19
jb6c2:
        lda #$00
        sta $1E
jb6c6:
        lda $1A
        ora #$08
        sta $1A
        lda $19
        cmp #$03
        beq jb6e4
        asl a
        bne jb6d8
        clc
        adc #$01
jb6d8:
        tay
        and $1A
        bne jb6e4
        inc $19
        tya
        asl a
        jmp $B6D8
jb6e4:
        ldx $19
        lda $B421,x
        sta $1B
        lda #$4C
        .byte $8D, $4D, $00
        ldy $1B
        dey
        dey
        dey
        dey
        jsr $B574
        lda #$2C
        ldy #$58
        jsr $B596
        lda $1B
        cmp #$78
        bne jb711
        lda #$F8
        sta $0204
        sta $0208
        jmp $B8C4
jb711:
        lda $F5
        and #$C0
        beq jb727
        lda #$01
        sta $EB
        inc $1E
        lda $1E
        cmp #$08
        bne jb727
        lda #$00
        sta $1E
jb727:
        lda #$68
        ldx $1E
jb72b:
        beq jb734
        clc
        adc #$08
        dex
        jmp $B72B
jb734:
        sta $03D6
        lda $1B
        cmp #$78
        bne jb73f
        lda #$F8
jb73f:
        sta $24
        lda $1D
        and #$08
        beq jb74b
        lda #$F8
        sta $24
jb74b:
        lda $24
        sta $0204
        dec $0204
        lda $03D6
        sta $0207
        lda #$FF
        sta $0205
        lda #$03
        sta $0206
        lda $F7
        and #$0F
        bne jb772
        lda #$00
        sta $21
        sta $22
        jmp $B831
jb772:
        lda $21
        beq jb78e
        inc $22
        lda $22
        cmp #$1F
        bmi jb78b
        and #$07
        bne jb78b
        lda #$20
        sta $22
        jmp $B78E
        beq jb78e
jb78b:
        jmp $B831
jb78e:
        lda #$01
        sta $21
        lda #$02
        sta $EB
        lda $F7
        and #$03
        beq jb7f2
        cmp #$01
        bne jb7cf
        inc $1F
        lda $1F
        cmp #$0B
        bne jb7ae
        inc $20
        lda #$00
        sta $1F
jb7ae:
        lda $20
        cmp #$04
        bne jb7ba
        lda #$00
        sta $1F
        sta $20
jb7ba:
        lda $20
        cmp #$02
        bne jb7cc
        lda $1F
        cmp #$06
        bne jb7cc
        lda #$00
        sta $1F
        inc $20
jb7cc:
        jmp $B831
jb7cf:
        dec $1F
        bpl jb7e3
        dec $20
        lda #$0A
        sta $1F
        lda $20
        cmp #$02
        bne jb7e3
        lda #$05
        sta $1F
jb7e3:
        lda $20
        bpl jb7ef
        lda #$03
        sta $20
        lda #$0A
        sta $1F
jb7ef:
        jmp $B831
jb7f2:
        lda $F7
        and #$08
        beq jb814
        dec $20
        bpl jb803
        lda #$03
        sta $20
        jmp $B811
jb803:
        lda $1F
        cmp #$06
        bmi jb811
        lda $20
        cmp #$02
        bne jb811
        dec $20
jb811:
        jmp $B831
jb814:
        inc $20
        lda $20
        cmp #$04
        bne jb823
        lda #$00
        sta $20
        jmp $B831
jb823:
        lda $1F
        cmp #$06
        .byte $30, $08
        lda $20
        cmp #$02
        .byte $D0, $02
        inc $20
; --- Hand asm: bank5 $B831 routines ($B831-$B910).
; $B831:
        lda #$30
        ldx $1F
jb835:
        beq jb83e
        clc
        adc #$10
        dex
        jmp $B835
jb83e:
        sta $23
        lda #$90
        ldx $20
jb844:
        beq jb84d
        clc
        adc #$10
        dex
        jmp $B844
jb84d:
        sta $25
        lda $22
        cmp #$1F
        bpl jb85f
        lda $1D
        and #$08
        beq jb85f
        lda #$F8
        sta $25
jb85f:
        lda $25
        sta $0244
        dec $0244
        lda $23
        sta $0247
        lda #$FF
        sta $0245
        lda #$03
        sta $0246
        ldx #$1C
jb878:
        lda #$C7
        sta $0224,x
        lda #$F5
        sta $0225,x
        lda #$00
        sta $0226,x
        lda #$10
        sta $0227,x
        dex
        dex
        dex
        dex
        bpl jb878
        lda $F5
        and #$80
        beq jb8c4
        ldx $20
        lda $1F
jb89c:
        cpx #$00
        beq jb8a7
        clc
        adc #$0B
        dex
        jmp $B89C
jb8a7:
        pha
        ldy $1E
        bne jb8ae
        ldy #$08
jb8ae:
        dey
        lda $19
        asl a
        tax
        lda $B23C,x
        sta $00
        lda $B23D,x
        sta $01
        pla
        tax
        lda $BD75,x
        sta ($00),y
jb8c4:
        lda #$20
        sta $00
        lda #$CD
        sta $01
        jmp $B529
; $B8CE (fallthrough after jmp $B529; entry unproven):
        jmp $CF05
; $B8D1 (entry unproven: no jsr/jmp xref):
        ldy #$D0
jb8d3:
        iny
        sec
        sbc #$E8
        bcs jb8db
        dec $00
jb8db:
        dec $00
        dec $00
        dec $00
        bpl jb8d3
        clc
        adc #$E8
        bcc jb8ea
        inc $00
jb8ea:
        inc $00
        inc $00
        inc $00
        dey
        sty $01
        ldy #$D0
jb8f5:
        iny
        sec
        sbc #$64
        bcs jb8f5
        dec $00
        bpl jb8f5
        adc #$64
        dey
        sty $00
        ldy #$D0
jb906:
        iny
        sec
        sbc #$0A
        bcs jb906
        adc #$DA
        dey
        rts
; --- Hand asm: bank5 $B911 routines + $B958 data ($B911-$BA17).
; $B911:
        jsr $BA6C
jb914:
        lda ($00),y
        sta $0777,y
        dey
        bpl jb914
        iny
jb91d:
        lda ($02),y
        sta ($04),y
        jsr $BAB8
        lda $06
        cmp #$F5
        bne jb91d
        lda $07
        cmp #$BB
        bne jb91d
        rts
; $B931 (entry unproven: no jsr/jmp xref):
        jsr $BA6C
        ldy #$00
        lda #$5A
        sta ($0C),y
        ldy #$31
jb93c:
        lda ($00),y
        sta ($08),y
        dey
        bpl jb93c
        iny
jb944:
        lda ($02),y
        sta ($0A),y
        jsr $BAB8
        lda $06
        cmp #$F5
        bne jb944
        lda $07
        cmp #$BB
        bne jb944
        rts
; $B958 data:
        .byte $9A, $74, $7A, $75, $5A, $76, $15, $BB
; $B960:
        ldx #$02
jb962:
        txa
        jsr $BA6F
        ldy #$00
        lda ($0C),y
        cmp #$A5
        beq jb9a3
        cmp #$5A
        beq jb99d
        cmp #$69
        beq jb9a7
        ldy #$31
jb978:
        lda $BAE3,y
        sta ($00),y
        dey
        bpl jb978
        iny
jb981:
        lda ($06),y
        sta ($02),y
        inc $06
        bne jb98b
        inc $07
jb98b:
        inc $02
        bne jb991
        inc $03
jb991:
        lda $06
        cmp #$F5
        bne jb981
        lda $07
        cmp #$BB
        bne jb981
jb99d:
        ldy #$00
        lda #$A5
        sta ($0C),y
jb9a3:
        dex
        bpl jb962
        rts
; $B9A7:
jb9a7:
        ldy #$31
jb9a9:
        lda ($08),y
        sta ($00),y
        dey
        bpl jb9a9
        iny
jb9b1:
        lda ($0A),y
        sta ($02),y
        txa
        pha
        jsr $BAB8
        pla
        tax
        lda $06
        cmp #$F5
        bne jb9b1
        lda $07
        cmp #$BB
        beq jb99d
        bne jb9b1
        jsr $BA6C
        ldy #$00
        lda #$5A
        sta ($0C),y
        ldy #$31
jb9d5:
        lda $0777,y
        sta ($08),y
        dey
        bpl jb9d5
        iny
jb9de:
        lda ($04),y
        sta ($0A),y
        jsr $BAB8
        lda $06
        cmp #$F5
        bne jb9de
        lda $07
        cmp #$BB
        bne jb9de
        lda #$69
        sta ($0C),y
        jsr $BA6C
jb9f8:
        lda ($08),y
        sta ($00),y
        dey
        bpl jb9f8
        iny
jba00:
        lda ($0A),y
        sta ($02),y
        jsr $BAB8
        lda $06
        cmp #$F5
        bne jba00
        lda $07
        cmp #$BB
        bne jba00
jba13:
        lda #$A5
        sta ($0C),y
        rts
; --- Hand asm: bank5 $BA18 routines + $BAC5 tables/data ($BA18-$BB14).
; $BA18:
        jsr $BA6F
        ldy #$00
        lda #$69
        sta ($0C),y
        ldy #$31
jba23:
        lda ($08),y
        sta ($00),y
        dey
        bpl jba23
        iny
jba2b:
        lda ($0A),y
        sta ($02),y
        jsr $BAB8
        lda $06
        cmp #$F5
        bne jba2b
        lda $07
        cmp #$BB
        .byte $F0, $D5
        bne jba2b
        txa
        jsr $BA6F
        ldy #$00
        lda #$5A
        sta ($0C),y
        ldy #$31
jba4c:
        lda ($00),y
        sta ($08),y
        dey
        bpl jba4c
        iny
jba54:
        lda ($02),y
        sta ($0A),y
        txa
        pha
        jsr $BAB8
        pla
        tax
        lda $06
        cmp #$F5
        bne jba54
        lda $07
        cmp #$BB
        bne jba54
        rts
; $BA6C:
        lda $0772
        asl a
        tay
        lda $BAC5,y
        sta $00
        lda $BAC6,y
        sta $01
        lda $BACB,y
        sta $02
        lda $BACC,y
        sta $03
        lda #$00
        sta $04
        lda #$06
        sta $05
        lda $B95E
        sta $06
        lda $B95F
        sta $07
        lda $BAD1,y
        sta $08
        lda $BAD2,y
        sta $09
        lda $BAD7,y
        sta $0A
        lda $BAD8,y
        sta $0B
        lda $BADD,y
        sta $0C
        lda $BADE,y
        sta $0D
        ldy #$31
        rts
; $BAB8:
        ldx #$0A
jbaba:
        inc $00,x
        bne jbac0
        inc $01,x
jbac0:
        dex
        dex
        bpl jbaba
        rts
; --- Hand asm: bank5 $BAC5 tables/data records ($BAC5-$BB14).
; Records ; next $BB15.
        .byte $02, $74, $34, $74, $66, $74, $9A, $74, $7A, $75, $5A, $76, $02, $60, $34, $60
        .byte $66, $60, $98, $60, $78, $61, $58, $62, $00, $74, $98, $74, $3A, $77, $01, $01
        .byte $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $04, $04, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $06, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4
; --- Hand asm: bank5 $BB15 FF padding ($BB15-$BB94).
        .res $80, $FF
; --- Hand asm: bank5 $BB95 sparse table records ($BB95-$BBD4).
; Records ; next $BBD5.
        .byte $FB, $FF, $FF, $9B, $FD, $9F, $FF, $FA, $FF, $FB, $FD, $FF, $BF, $F9, $FF, $FF
        .byte $FF, $FF, $FF, $BF, $EF, $AB, $FE, $EF, $FF, $FD, $FD, $FF, $F9, $97, $9F, $BF
        .byte $F5, $9F, $FB, $F5, $EF, $FF, $FB, $FF, $7F, $FF, $FF, $FF, $FF, $FF, $FF, $DF
        .byte $DF, $DF, $FB, $FD, $FB, $FF, $FF, $DF, $F9, $FF, $EF, $FD, $FF, $F3, $FF, $DF
; --- Hand asm: bank5 $BBD5 FF padding ($BBD5-$BBF4).
        .res $20, $FF
; --- Hand asm: bank5 $BBF5 records records ($BBF5-$BCBE).
; Records ; next $BCBF.
        .byte $3F, $00, $20, $0F, $30, $12, $16, $0F, $30, $30, $30, $0F, $30, $30, $30, $0F
        .byte $30, $30, $30, $0F, $18, $36, $2A, $0F, $16, $27, $30, $0F, $30, $30, $30, $0F
        .byte $27, $27, $0F, $FF, $20, $6A, $0B, $EC, $F4, $DE, $F4, $E5, $F4, $DE, $F4, $DC
        .byte $F4, $ED, $20, $82, $01, $CA, $20, $83, $5A, $CB, $20, $9D, $01, $CA, $20, $A2
        .byte $D2, $CC, $20, $BD, $D2, $CC, $20, $C7, $06, $F6, $E7, $DA, $E6, $DE, $F6, $20
        .byte $D2, $07, $F6, $E5, $DE, $EF, $DE, $E5, $F6, $21, $10, $0B, $C9, $F6, $D0, $F4
        .byte $FA, $F6, $D0, $F4, $F8, $F6, $D0, $21, $70, $0B, $C9, $F6, $D0, $F4, $FA, $F6
        .byte $D0, $F4, $F8, $F6, $D0, $21, $D0, $0B, $C9, $F6, $D0, $F4, $FA, $F6, $D0, $F4
        .byte $F8, $F6, $D0, $22, $46, $12, $EB, $DE, $E0, $E2, $EC, $ED, $DE, $EB, $F4, $F2
        .byte $E8, $EE, $EB, $F4, $E7, $DA, $E6, $DE, $21, $29, $03, $00, $00, $00, $21, $89
        .byte $03, $00, $00, $00, $21, $E9, $03, $00, $00, $00, $22, $A6, $10, $DE, $E5, $E2
        .byte $E6, $E2, $E7, $DA, $ED, $E2, $E8, $E7, $F4, $E6, $E8, $DD, $DE, $22, $E2, $01
        .byte $CA, $22, $E3, $5A, $CB, $22, $FD, $01, $CA, $FF
; --- Hand asm: bank5 $BCBF records records ($BCBF-$BDA0).
; Records $BD03; next $BDA1.
        .byte $20, $64, $58, $CB, $20, $66, $14, $F4, $EB, $DE, $E0, $E2, $EC, $ED, $DE, $EB
        .byte $F4, $F2, $E8, $EE, $EB, $F4, $E7, $DA, $E6, $DE, $F4, $21, $ED, $03, $DE, $E7
        .byte $DD, $22, $24, $01, $CA, $22, $25, $57, $CB, $22, $3C, $01, $CA, $22, $44, $C7
        .byte $CC, $22, $5C, $C7, $CC, $23, $24, $01, $CA, $23, $25, $57, $CB, $23, $3C, $01
        .byte $CA, $22, $46, $15, $DA, $F4, $DB, $F4, $DC, $F4, $DD, $F4, $DE, $F4, $DF, $F4
        .byte $E0, $F4, $E1, $F4, $E2, $F4, $E3, $F4, $E4, $22, $86, $15, $E5, $F4, $E6, $F4
        .byte $E7, $F4, $E8, $F4, $E9, $F4, $EA, $F4, $EB, $F4, $EC, $F4, $ED, $F4, $EE, $F4
        .byte $EF, $22, $C6, $0B, $F0, $F4, $F1, $F4, $F2, $F4, $F3, $F4, $F6, $F4, $CF, $23
        .byte $06, $13, $D0, $F4, $D1, $F4, $D2, $F4, $D3, $F4, $D4, $F4, $D5, $F4, $D6, $F4
        .byte $D7, $F4, $D8, $F4, $D9, $FF, $20, $64, $58, $CB, $20, $67, $12, $F4, $DE, $E5
        .byte $E2, $E6, $E2, $E7, $DA, $ED, $E2, $E8, $E7, $F4, $E6, $E8, $DD, $DE, $F4, $21
        .byte $ED, $03, $DE, $E7, $DD, $FF, $DA, $DB, $DC, $DD, $DE, $DF, $E0, $E1, $E2, $E3
        .byte $E4, $E5, $E6, $E7, $E8, $E9, $EA, $EB, $EC, $ED, $EE, $EF, $F0, $F1, $F2, $F3
        .byte $F6, $CF, $00, $00, $00, $00, $00, $D0, $D1, $D2, $D3, $D4, $D5, $D6, $D7, $D8
        .byte $D9, $F4
; --- Hand asm: bank5 $BDA1 FF padding ($BDA1-$BF5F).
        .res $1BF, $FF
; --- Hand asm: bank5 $BF60 data records ($BF60-$BF6F).
; Records ; next $BF70.
        .byte $0F, $30, $12, $16, $0F, $08, $28, $38, $0F, $08, $16, $30, $0F, $3C, $1C, $0C
; --- Hand asm: bank5 $BF70 reset tail ($BF70-$BFFF).
; Byte-identical mirror of the bank1 $BF70 tail (shared reset/vector code).
; $BF70 reset entry (RESET vector):
        sei
        cld
        ldx #$00
        stx $2000
        inx
jbf77:
        lda $2002
        bpl jbf77
        dex
        beq jbf77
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
        beq jbfcc
        lda $0769
jbfcc:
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

