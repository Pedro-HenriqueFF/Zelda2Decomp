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
.incbin "build/rom.nes", $1052E, $3AE2

