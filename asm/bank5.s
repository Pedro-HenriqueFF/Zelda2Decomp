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
.incbin "build/rom.nes", $145B1, $3A5F

