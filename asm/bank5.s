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
.incbin "build/rom.nes", $143A0, $3C70

