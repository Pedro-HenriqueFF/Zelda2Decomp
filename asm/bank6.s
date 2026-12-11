; --- Hand asm: bank6 $8000 routine + $8017 tables + $810F routines ($8000-$8159).
; $8000:
        lda #$FF
        sta $4017
        lda #$0F
        sta $4015
        jsr $821B
        jsr $826A
        lda #$00
        sta $EB
        sta $EA
        rts
; $8017 tables (lda $8017,y at $83EB/$8452; lda $805D,y/$805E,y/$805F,y at
; $84C2/$84C8/$84CE; lda $8074,y at $824D; $8084/$808F/$8090 read below):
        .byte $90, $90, $91, $91, $92, $92, $93, $93, $94, $94, $95, $95, $96, $96, $97, $97
        .byte $98, $98, $99, $99, $9A, $9A, $9B, $9C, $50, $50, $51, $51, $52, $52, $53, $53
        .byte $54, $54, $55, $55, $56, $56, $57, $57, $58, $58, $59, $59, $5A, $5A, $5B, $5C
        .byte $90, $90, $90, $90, $90, $90, $90, $90, $91, $92, $93, $94, $95, $96, $97, $98
        .byte $99, $9A, $9B, $9C, $9D, $9E, $9F, $9F, $1B, $03, $48, $00, $17, $06, $38, $00
        .byte $18, $08, $38, $00, $17, $0A, $38, $00, $15, $07, $98, $00, $10, $D0, $51, $D2
        .byte $53, $D4, $55, $D6, $57, $D8, $59, $DA, $5B, $DC, $5D, $DE, $5F, $08, $18, $10
        .byte $20, $30, $40, $60, $80, $0B, $0A, $50, $00, $00, $00, $00, $06, $AE, $06, $4E
        .byte $05, $F3, $05, $9E, $05, $4D, $05, $02, $04, $B9, $04, $75, $04, $35, $03, $F8
        .byte $03, $BF, $03, $89, $03, $57, $03, $27, $02, $F9, $02, $CF, $02, $A6, $02, $80
        .byte $02, $5C, $02, $3A, $02, $1A, $01, $FC, $01, $DF, $01, $C4, $01, $AB, $01, $93
        .byte $01, $7C, $01, $67, $01, $52, $01, $3F, $01, $2D, $01, $1C, $01, $0C, $00, $FD
        .byte $00, $EE, $00, $E1, $00, $D4, $00, $C8, $00, $BD, $00, $B2, $00, $A8, $00, $9F
        .byte $00, $96, $00, $8D, $00, $85, $00, $7E, $00, $76, $00, $70, $00, $6A, $00, $64
        .byte $00, $5F, $00, $59, $00, $54, $00, $50, $00, $4B, $00, $47, $00, $43, $00, $3F
        .byte $00, $3B, $00, $38, $00, $35, $00, $32
; $810F:
        stx $4000
        sty $4001
        rts
; $8116:
        stx $4004
        sty $4005
        rts
; $811D:
        jsr $810F
        ldx #$00
k8122:
        tay
        lda $8090,y
        beq k8143
        sta $4002,x
        cpx #$00
        bne k8134
        sta $07F4
        bne k813b
k8134:
        cpx #$04
        bne k813b
        sta $07F3
k813b:
        lda $808F,y
        ora #$08
        sta $4003,x
k8143:
        rts
; $8144:
        jsr $8116
; $8147:
        ldx #$04
        bne k8122
; $814B:
        ldx #$08
        bne k8122
; $814F:
        and #$0F
        clc
        adc $07F5
        tay
        lda $8084,y
        rts
; --- Hand asm: bank6 $815A sound routines + $821B dispatcher ($815A-$8269).
; $821B dispatcher (called from $800A) bcs-tails to $8215/$8218/$81C9/$81FE/$81D6/$823C/$8249;
; $8249 jmp $8204. Mid-routine jsr entries $815E/$8167/$816B/$8120/$8147 literal.
; $815A:
        lda $E6
        bne k8160
; $815E:
        lda $ED
k8160:
        ldx #$00
        ldy $07F4
        bne k8172
; $8167:
        lda $E6
        bne k816d
; $816B:
        lda $EC
k816d:
        ldx #$04
        ldy $07F3
k8172:
        sty $07F2
        lsr a
        lsr a
        lsr a
        bcs k8182
        lda #$FE
        clc
        adc $07F2
        bne k8188
k8182:
        lda #$02
        clc
        adc $07F2
k8188:
        sta $4002,x
        rts
; $818C:
        sty $E9
        sta $E6
        lda #$00
        sta $07FB
        sta $07FA
        sta $07F9
        rts
; $819C:
        lda #$0C
        jsr $818C
        ldx #$88
        ldy #$7F
        jsr $810F
        jsr $8116
        lda #$56
        bne k81bf
; $81AF:
        lda $E6
        cmp #$08
        bne k81b9
        lda #$5E
        bne k81bf
k81b9:
        cmp #$04
        bne k81c6
        lda #$64
k81bf:
        jsr $8120
        tya
        jsr $8147
k81c6:
        jmp $81FE
k81c9:
        lda #$06
        jsr $818C
        ldx #$9F
        ldy #$7F
        lda #$71
        bne k81e1
k81d6:
        lda #$06
        jsr $818C
        ldx #$9F
        ldy #$7F
        lda #$A9
k81e1:
        jsr $810F
        jsr $8116
        sta $4002
        sta $07F4
        sec
        sbc #$02
        sta $4006
        sta $07F3
        lda #$08
        sta $4003
        sta $4007
k81fe:
        jsr $815A
        jsr $8167
; $8204:
        dec $E6
        bne k8214
        lda #$00
        sta $E9
        lda #$10
        sta $4000
        sta $4004
k8214:
        rts
k8215:
        jmp $819C
k8218:
        jmp $81AF
; $821B:
        ldy $EB
        lda $E9
        lsr $EB
        bcs k8215
        lsr a
        bcs k8218
        lsr $EB
        bcs k81c9
        lsr a
        bcs k81fe
        lsr $EB
        bcs k81d6
        lsr a
        bcs k81fe
        lsr $EB
        bcs k823c
        lsr a
        bcs k8249
        rts
k823c:
        lda #$1F
        jsr $818C
        lda #$8A
        sta $4001
        sta $4005
k8249:
        lda $E6
        lsr a
        tay
        lda $8074,y
        sta $4000
        sta $4004
        sta $4002
        sec
        sbc #$04
        sta $4006
        lda #$08
        sta $4003
        sta $4007
        jmp $8204
; --- Hand asm: bank6 $826A sound update + $8289 song load ($826A-$8346).
; $826A (jsr $800D); $8293 jsr $82D1; $82EF jmp $8344; $8347 tick entry (jmp $8286,
; byte-encoded bne at $8342). $8344 trampoline targeted by beq $8344 at $8396.
; $826A:
        lda $EA
        and #$01
        bne k8277
        lda $EA
        beq k8282
        jmp $82CF
k8277:
        ldx #$20
        stx $07EA
        stx $07E9
        jmp $82CF
k8282:
        lda $E8
        beq k82ac
        jmp $8347
k8289:
        lda $E8
        and #$1F
        bne k82ad
        ldx #$00
        stx $E8
; $8293:
        ldx #$00
        stx $07FB
        stx $07FA
        stx $07F9
        stx $4008
        ldx #$10
        stx $400C
        stx $4000
        stx $4004
k82ac:
        rts
k82ad:
        cmp #$01
        bne k82b5
        lda #$02
        bne k82cf
k82b5:
        cmp #$02
        bne k82bd
        lda #$04
        bne k82cf
k82bd:
        cmp #$04
        bne k82c5
        lda #$08
        bne k82cf
k82c5:
        cmp #$08
        bne k82cd
        lda #$10
        bne k82cf
k82cd:
        lda #$02
k82cf:
        sta $E8
        jsr $8293
        tax
        and #$01
        beq k82dd
        ldy #$01
        bne k82df
k82dd:
        ldy #$00
k82df:
        sty $07EE
        ldy #$00
        sty $07F7
        txa
k82e8:
        iny
        lsr a
        bcc k82e8
        sty $07F8
; $82EF (song-header table $84D9,y-$84E1,y; $84D9 rts byte overlaps table):
        ldy $07F8
        lda $84D9,y
        clc
        adc $07F7
        inc $07F7
        tay
        lda $84DA,y
        tay
        beq k8289
        lda $84DA,y
        sta $07F5
        lda $84DB,y
        sta $E0
        lda $84DC,y
        sta $E1
        lda $84DD,y
        sta $E4
        lda $84DE,y
        sta $E3
        lda $84DF,y
        sta $E5
        sta $07F6
        lda $84E0,y
        sta $07F1
        lda $84E1,y
        sta $07F0
        lda #$00
        sta $E2
        sta $07FA
        lda #$01
        sta $EC
        sta $ED
        sta $EE
        sta $EF
        .byte $D0, $03 ; bne $8347 (out of slice)
k8344:
        jmp $82EF
; --- Hand asm: bank6 $8347 sound tick channels + $84D9 rts/table overlap ($8347-$84D9).
; $8347 entry (jmp $8286, byte-encoded bne $8342 in prior slice); beq $8344 at $8396
; byte-encoded below (k8344 in prior slice). $84D9 rts byte is also song-header
; table byte 0, read via lda $84D9,y at $82F2 (loader in prior slice) - copy once.
; $8347:
        lda $07EE
        beq k837f
        lda $E9
        bne k837f
        inc $07ED
        lda $07ED
        cmp #$08
        bne k837f
        lda $07EC
        jsr $8120
        beq k837f
        lda $E8
        and #$01
        beq k837a
        lda $07EA
        cmp #$5F
        bcs k837a
        inc $07E9
        inc $07E9
        lda $07E9
        bne k837c
k837a:
        lda #$5F
k837c:
        sta $07FA
k837f:
        dec $EC
        bne k83cf
        lda #$00
        sta $07ED
        beq k8390
k838a:
        jsr $814F
        sta $07FF
k8390:
        ldy $E2
        inc $E2
        lda ($E0),y
        .byte $F0, $AC ; beq $8344 (out of slice)
        bmi k838a
        cmp #$02
        beq k83a1
        clc
        adc #$04
k83a1:
        sta $07EC
        ldy $E9
        bne k83ca
        jsr $8147
        beq k83ca
        lda $E8
        and #$01
        beq k83c5
        lda $07EA
        cmp #$5F
        bcs k83c5
        inc $07EA
        inc $07EA
        lda $07EA
        bne k83c7
k83c5:
        lda #$5F
k83c7:
        sta $07FB
k83ca:
        lda $07FF
        sta $EC
k83cf:
        lda $E9
        bne k840a
        lda $E8
        and #$01
        bne k83dc
        jsr $816B
k83dc:
        lda $07FB
        beq k83e6
        lsr a
        lsr a
        dec $07FB
k83e6:
        clc
        adc $07F1
        tay
        lda $8017,y
        tax
        ldy #$7F
        jsr $8116
        lda $07EE
        beq k840a
        lda $E9
        bne k840a
        lda $07FA
        beq k8407
        lsr a
        lsr a
        dec $07FA
k8407:
        jmp $844D
k840a:
        lda $E3
        beq k845b
        dec $ED
        bne k843c
        beq k841a
k8414:
        jsr $814F
        sta $07FE
k841a:
        ldy $E3
        inc $E3
        lda ($E0),y
        bmi k8414
        cmp #$02
        beq k8429
        clc
        adc #$04
k8429:
        ldy $E9
        bne k8437
        jsr $8120
        beq k8437
        lda #$5F
        sta $07F9
k8437:
        lda $07FE
        sta $ED
k843c:
        lda $E9
        bne k845b
        jsr $815E
        lda $07F9
        beq k844d
        lsr a
        lsr a
        dec $07F9
k844d:
        clc
        adc $07F0
        tay
        lda $8017,y
        tax
        ldy #$7F
        jsr $810F
k845b:
        ldy $E4
        beq k8496
        dec $EE
        beq k846b
        bne k8490
k8465:
        jsr $814F
        sta $07FD
k846b:
        ldy $E4
        inc $E4
        lda ($E0),y
        bmi k8465
        cmp #$02
        beq k847a
        clc
        adc #$04
k847a:
        jsr $814B
        bne k8486
        lda #$00
        sta $4008
        beq k848b
k8486:
        lda #$81
        sta $4008
k848b:
        lda $07FD
        sta $EE
k8490:
        lda $EE
        cmp #$04
        bne k849b
k8496:
        lda #$00
        sta $4008
k849b:
        lda $E5
        beq k84d9
        dec $EF
        beq k84ab
        bne k84d9
k84a5:
        jsr $814F
        sta $07FC
k84ab:
        ldy $E5
        inc $E5
        lda ($E0),y
        bmi k84a5
        bne k84bc
        lda $07F6
        sta $E5
        bne k84ab
k84bc:
        ldy $07EB
        bne k84d4
        tay
        lda $805D,y
        sta $400C
        lda $805E,y
        sta $400E
        lda $805F,y
        sta $400F
k84d4:
        lda $07FC
        sta $EF
; $84D9 rts, also song-header table byte 0:
k84d9:
        rts
; --- Hand asm: bank6 $84DA stream records ($84DA-$863C).
; Records $8500/$8502/$8534/$8544/$8546/$854C; next $863D.
        .byte $08, $11, $14, $16, $19, $1E, $1E, $1E, $1F, $1F, $1F, $1F, $1F, $1F, $1F, $1F
        .byte $00, $27, $2F, $00, $37, $00, $3F, $3F, $00, $47, $4F, $47, $57, $00, $00, $00
        .byte $39, $85, $00, $00, $00, $30, $30, $00, $3F, $85, $2B, $15, $00, $00, $00, $00
        .byte $7E, $85, $30, $17, $00, $00, $00, $00, $C2, $85, $31, $19, $56, $00, $00, $00
        .byte $3D, $86, $3A, $1A, $5F, $00, $00, $00, $C4, $86, $31, $10, $42, $00, $00, $00
        .byte $09, $87, $30, $0F, $41, $00, $00, $00, $4D, $87, $2B, $0A, $3C, $00, $00, $82
        .byte $60, $5E, $56, $4C, $00, $85, $4C, $82, $02, $46, $02, $4C, $85, $48, $02, $85
        .byte $44, $82, $02, $3E, $02, $44, $85, $42, $02, $00, $85, $46, $82, $02, $83, $3E
        .byte $82, $46, $85, $42, $02, $85, $3E, $82, $02, $83, $36, $82, $3E, $85, $3C, $02
        .byte $8A, $3E, $83, $34, $82, $3E, $86, $3A, $83, $34, $84, $36, $3E, $83, $44, $84
        .byte $42, $3C, $83, $34, $85, $4C, $82, $02, $56, $02, $52, $85, $52, $02, $85, $4E
        .byte $82, $02, $44, $02, $4E, $84, $4C, $42, $83, $3C, $00, $85, $46, $82, $02, $83
        .byte $46, $82, $46, $85, $42, $02, $85, $3E, $82, $02, $83, $3E, $82, $3E, $84, $3C
        .byte $84, $3C, $83, $34, $8A, $3E, $83, $34, $82, $3E, $86, $3A, $83, $34, $84, $36
        .byte $3E, $83, $44, $84, $42, $3C, $83, $34, $84, $64, $83, $64, $84, $64, $84, $66
        .byte $83, $66, $84, $66, $84, $68, $83, $68, $84, $68, $84, $6A, $85, $6C, $82, $02
        .byte $00, $84, $56, $83, $56, $84, $56, $84, $58, $83, $58, $84, $58, $84, $5A, $83
        .byte $5A, $84, $5A, $84, $5C, $85, $60, $82, $02, $82, $3E, $83, $02, $83, $3E, $3E
        .byte $82, $3E, $82, $3E, $83, $02, $83, $3E, $3E, $82, $3E, $82, $3E, $83, $02, $83
        .byte $3E, $3E, $82, $3E, $82, $3E, $83, $02, $83, $34, $82, $34, $3C, $42, $83, $0A
        .byte $82, $0A, $83, $0A, $0A, $82, $0A, $83, $0A, $82, $0A, $83, $0A, $0A, $82, $0A
        .byte $83, $0A, $82, $0A, $83, $0A, $0A, $82, $0A, $83, $0A, $82, $0A, $83, $0A, $82
        .byte $02, $02, $02
; --- Hand asm: bank6 $863D stream records ($863D-$878B).
; Records $863E; next $878C.
        .byte $83, $02, $48, $82, $46, $83, $3E, $34, $84, $2E, $83, $30, $34, $3A, $38, $34
        .byte $30, $82, $34, $83, $30, $85, $2E, $82, $02, $00, $83, $02, $83, $38, $82, $34
        .byte $83, $2E, $83, $2E, $84, $26, $83, $2A, $83, $2E, $83, $2A, $83, $2A, $83, $2A
        .byte $83, $22, $82, $2E, $83, $2A, $85, $26, $82, $02, $83, $3E, $82, $3E, $83, $3E
        .byte $34, $82, $3E, $83, $3E, $82, $34, $83, $3A, $38, $82, $34, $83, $3A, $82, $3A
        .byte $83, $3A, $42, $82, $48, $83, $3E, $82, $34, $83, $3E, $82, $34, $3E, $34, $83
        .byte $0A, $82, $0A, $83, $0A, $82, $0A, $0A, $0A, $83, $0A, $82, $0A, $83, $0A, $82
        .byte $0A, $0A, $0A, $83, $0A, $82, $0A, $83, $0A, $82, $0A, $0A, $0A, $83, $0A, $82
        .byte $0A, $83, $0A, $82, $0A, $0A, $0A, $83, $02, $82, $36, $3A, $3E, $83, $44, $42
        .byte $3C, $4C, $82, $3C, $83, $42, $00, $80, $2C, $26, $36, $26, $2C, $26, $36, $26
        .byte $2C, $26, $36, $26, $2C, $26, $36, $26, $2A, $24, $34, $24, $2A, $24, $34, $24
        .byte $2A, $24, $34, $24, $2A, $24, $34, $24, $82, $36, $36, $36, $36, $3E, $3E, $44
        .byte $44, $34, $34, $3C, $3C, $42, $42, $3C, $3C, $82, $02, $00, $83, $02, $82, $36
        .byte $3A, $3E, $83, $44, $48, $44, $85, $42, $82, $02, $00, $80, $2C, $26, $36, $26
        .byte $2C, $26, $36, $26, $2C, $26, $36, $26, $2C, $26, $36, $26, $2A, $24, $34, $24
        .byte $2A, $24, $34, $24, $2A, $24, $34, $24, $2A, $24, $34, $24, $82, $36, $36, $36
        .byte $36, $3E, $3E, $44, $44, $34, $34, $3C, $3C, $42, $42, $3C, $3C, $82, $02, $00
        .byte $84, $48, $83, $44, $84, $48, $85, $4C, $02, $00, $80, $2C, $26, $36, $26, $2C
        .byte $26, $36, $26, $2C, $26, $36, $26, $2C, $26, $36, $26, $2A, $24, $34, $24, $2A
        .byte $24, $34, $24, $2A, $24, $34, $24, $2A, $24, $34, $24, $82, $36, $36, $36, $36
        .byte $3E, $3E, $44, $44, $34, $34, $3C, $3C, $42, $42, $3C, $3C, $82, $02, $00
; --- Hand asm: bank6 $878C FF padding ($878C-$8FFF).
        .res $874, $FF
; --- Hand asm: bank6 $9000 sound routines ($9000-$90E8).
; $9000 (jsr $C06A/$C1C6 in bank7); tables read below at $914D/$918F/$9190 ($90E9+).
; $9000:
        lda $EA
        beq k900b
        lda #$00
        sta $4015
        beq k9030
k900b:
        lda #$FF
        sta $4017
        jsr $920B
        jsr $990B
        jsr $92F4
        jsr $9408
        jsr $95A7
        jsr $9B18
        lda #$00
        sta $EF
        sta $EE
        sta $ED
        sta $EC
        sta $EB
        sta $E9
k9030:
        rts
; $9031:
        stx $4000
        sty $4001
        rts
; $9038:
        stx $4004
        sty $4005
        rts
; $903F:
        jsr $9031
; $9042:
        ldx #$00
k9044:
        tay
        lda $9190,y
        beq k9063
        sta $4002,x
        cpx #$00
        bne k9055
        sta $E6
        bne k905b
k9055:
        cpx #$04
        bne k905b
        sta $E7
k905b:
        lda $918F,y
        ora #$08
        sta $4003,x
k9063:
        rts
; $9064:
        jsr $9038
        ldx #$04
        bne k9044
        ldx #$08
        bne k9044
        tax
        ror a
        txa
        rol a
        rol a
        rol a
        and #$07
        clc
        adc $E5
        tay
        lda $914D,y
        rts
; $907F:
        lda $07F3
        bne k908c
        lda $07F9
        bne k908c
        lda $07E6
k908c:
        ldx #$00
        ldy $E6
        bne k909e
        lda $07F7
        bne k909a
        lda $07E7
k909a:
        ldx #$04
        ldy $E7
k909e:
        sty $E8
        lsr a
        lsr a
        lsr a
        bcs k90ac
        lda #$FE
        clc
        adc $E8
        bne k90b1
k90ac:
        lda #$02
        clc
        adc $E8
k90b1:
        sta $4002,x
        rts
; $90B5:
        lda #$00
        sta $07FF
        sta $07FD
        sta $07E1
        sta $07E0
        sta $07DF
        jsr $9B3B
        rts
; $90CA:
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        sta $07DE
        bne k90d8
        inc $07DE
k90d8:
        lda $07DC
        beq k90e3
        tya
        clc
        adc $07DE
        rts
k90e3:
        tya
        sec
        sbc $07DE
        rts
; --- Hand asm: bank6 $90E9 tables records ($90E9-$920A).
; Records ; next $920B.
        .byte $0B, $09, $0D, $0E, $0F, $0B, $09, $0D, $0E, $0F, $FB, $F9, $9D, $6E, $3F, $95
        .byte $5A, $9C, $5D, $9E, $5F, $38, $48, $08, $06, $08, $06, $51, $92, $53, $94, $55
        .byte $96, $57, $98, $59, $9A, $5B, $9C, $5D, $9E, $5F, $1E, $28, $32, $3C, $1E, $28
        .byte $30, $32, $18, $22, $28, $28, $28, $32, $36, $38, $03, $34, $75, $56, $98, $BA
        .byte $EC, $FD, $BA, $05, $3E, $7A, $5C, $9A, $BD, $EE, $FF, $BB, $90, $91, $91, $91
        .byte $92, $92, $92, $93, $93, $93, $94, $94, $94, $95, $95, $95, $96, $96, $96, $97
        .byte $97, $97, $98, $98, $04, $0C, $08, $10, $18, $20, $05, $06, $04, $0F, $09, $12
        .byte $1B, $24, $06, $06, $05, $0F, $0A, $14, $1E, $28, $07, $06, $06, $12, $0C, $18
        .byte $24, $30, $08, $10, $07, $15, $0E, $1C, $2A, $38, $13, $12, $07, $15, $0E, $1C
        .byte $2A, $38, $09, $0A, $CC, $0C, $CF, $1C, $D6, $18, $DC, $14, $E1, $18, $E7, $0F
        .byte $EA, $0F, $EE, $0F, $F2, $0F, $03, $57, $00, $00, $02, $A6, $02, $3A, $02, $1A
        .byte $01, $FC, $01, $DF, $01, $C4, $01, $AB, $01, $93, $01, $7C, $01, $67, $01, $52
        .byte $01, $3F, $01, $2D, $01, $1C, $01, $0C, $00, $FD, $00, $EE, $00, $E1, $00, $D4
        .byte $00, $C8, $00, $BD, $00, $B2, $00, $A8, $00, $9F, $00, $96, $00, $8D, $00, $7E
        .byte $00, $76, $00, $70, $03, $27, $02, $F9, $02, $CF, $02, $80, $02, $5C, $00, $85
        .byte $00, $6A, $00, $64, $00, $5F, $00, $59, $00, $54, $00, $50, $00, $4B, $00, $47
        .byte $00, $43, $00, $3F, $00, $3B, $00, $38, $00, $35, $00, $32, $00, $2F, $00, $2C
        .byte $00, $2A, $00, $28, $00, $25, $00, $23, $00, $21, $00, $1F, $00, $1D, $00, $1C
        .byte $00, $1A
; --- Hand asm: bank6 $920B/$92F4 dispatchers + $929C/$93AE tick routines ($920B-$93AD).
; $920B (jsr $9010), $92F4 (jsr $9016) entries; $93AE entry at $9331 byte-encoded
; below (next slice). $9398 shared tail: jmp $92F1 here, bne $9398 at $93C1 next slice.
; $920B:
        ldy $E9
        lda $07FA
        lsr $E9
        bcs k9221
        lsr $E9
        bcs k9230
        lsr a
        bcs k9264
        lsr a
        bcs k9264
        jmp $9290
k9221:
        ldx #$C0
        lda #$04
        sty $07FA
        stx $07EE
        sta $07ED
        bne k924b
k9230:
        sty $07FA
        ldx #$C0
        stx $07EE
        ldx #$03
        stx $07DA
        lda #$08
        bne k9243
k9241:
        lda #$05
k9243:
        sta $07ED
        lda #$18
        sta $07EC
k924b:
        tya
        asl a
        tay
        lda $917B,y
        sta $4012
        lda $917C,y
        sta $4013
        lda #$0F
        sta $4010
        lda #$0F
        sta $4015
k9264:
        dec $07EE
        beq k928b
        lda $07FA
        cmp #$01
        beq k927f
        dec $07EC
        bne k927f
        inc $07DA
        ldy $07DA
        cpy #$08
        bcc k9241
k927f:
        lda $07ED
        beq k9290
        dec $07ED
        beq k9290
        bne k9296
k928b:
        lda #$00
        sta $07FA
k9290:
        lda #$0F
        sta $4015
        rts
k9296:
        lda #$1F
        sta $4015
        rts
k929c:
        ldx #$00
        stx $EC
        stx $07FC
        stx $07E1
        stx $07FA
        stx $07E0
        stx $07DF
        ldx #$10
        stx $4000
        stx $400C
        ldx #$0F
        stx $4015
        bne k92fd
k92be:
        lda #$18
        sta $07F9
        sty $07FF
        ldx #$95
        ldy #$E3
        lda #$52
        jsr $903F
k92cf:
        lda $07F9
        cmp #$0C
        bne k92db
        lda #$4E
        jsr $9042
k92db:
        jmp $939E
k92de:
        sty $07FF
        lda #$02
        sta $07F9
k92e6:
        ldx #$9C
        ldy #$82
        jsr $9031
        ldx #$90
        lda #$08
        jmp $9398
; $92F4:
        ldy $EF
        lda $07FF
        lsr $EF
        bcs k929c
k92fd:
        ldx $07DF
        beq k9308
        ldx #$00
        stx $07FF
        rts
k9308:
        lsr a
        lsr a
        bcs k92cf
        lsr $EF
        bcs k92be
        lsr $EF
        bcs k9334
        lsr a
        bcs k934c
        lsr $EF
        bcs k9334
        lsr a
        bcs k934c
        lsr a
        bcs k92e6
        lsr $EF
        bcs k92de
        lsr a
        bcs k9389
        lsr $EF
        bcs k937a
        lsr a
        bcs k939e
        lsr $EF
        .byte $B0, $7B ; bcs $93AE (out of slice)
        rts
k9334:
        sty $07FF
        lda $07FF
        and #$08
        bne k9342
        lda #$14
        bne k9344
k9342:
        lda #$3B
k9344:
        sta $07F9
        lda #$8A
        sta $4001
k934c:
        lda $07F9
        lsr a
        lsr a
        tay
        lda $07FF
        and #$08
        bne k9364
        lda $90F8,y
        sta $4000
        lda $90FE,y
        bne k9374
k9364:
        lda $9104,y
        sta $4000
        tya
        lsr a
        bcc k9372
        lda #$54
        bne k9374
k9372:
        lda #$62
k9374:
        jsr $9042
        jmp $939E
k937a:
        lda #$0C
        sta $07F9
        sty $07FF
        ldx #$1A
        ldy #$7F
        jsr $9031
k9389:
        lda $07F9
        cmp #$06
        bcc k9394
        ldx #$FF
        bne k9396
k9394:
        ldx #$00
k9396:
        lda #$0D
k9398:
        stx $4002
        sta $4003
k939e:
        dec $07F9
        bne k93ad
        lda #$00
        sta $07FF
        lda #$90
        sta $4000
k93ad:
        rts
; --- Hand asm: bank6 $93AE tick block + $9408/$9515 dispatchers ($93AE-$954B).
; $93AE entry (byte-encoded bcs $9331 in prior slice); $9408 jsr $9019; $93C3 jsr
; $942B/$9490. bne k9398 below uses label from prior slice (not redeclared).
; $93AE:
        sty $07FF
        lda #$30
        sta $07F9
        ldx #$96
        ldy #$7F
        jsr $9031
        ldx #$60
        lda #$70
        bne k9398
; $93C3:
        sty $07FE
        lda #$00
        sta $07FF
        sta $07FD
        sta $07E1
        sta $07E0
        sta $07DF
        sta $07FB
        lda #$10
        sta $400C
        lda #$00
        sta $4008
        rts
k93e5:
        sty $07FE
        jsr $90B5
        lda #$79
        sta $07F7
        ldx #$9F
        ldy #$C5
        lda #$58
        jsr $9064
k93f9:
        lda $07F7
        cmp #$01
        bne k9405
        lda #$22
        jsr $9067
k9405:
        jmp $9512
; $9408:
        ldy $EE
        lda $07FE
        lsr $EE
        bcs k93e5
        lsr a
        bcs k93f9
        lsr $EE
        bcs k942b
        lsr a
        bcs k9447
        lsr $EE
        bcs k9425
        lsr a
        bcs k9428
        jmp $9515
k9425:
        jmp $9490
k9428:
        jmp $94AE
k942b:
        jsr $93C3
        lda #$50
        ldx #$8F
        sta $07F7
        stx $07F6
        ldx #$5E
        ldy #$81
        jsr $9031
        jsr $9038
        lda #$00
        sta $07DC
k9447:
        lda $07F7
        cmp #$28
        bne k9453
        lda #$01
        sta $07DC
k9453:
        lda $07F6
        tay
        jsr $90CC
        sta $07F6
        rol a
        rol a
        sta $4002
        sta $4006
        rol a
        and #$03
        ora #$08
        sta $4003
        sta $4007
        lda $07F7
        cmp #$0F
        bcs k948d
        ora #$90
        sta $4000
        sta $4004
        lda $07F7
        cmp #$01
        bne k948d
        jsr $9B43
        lda #$04
        sta $EB
k948d:
        jmp $953C
        jsr $93C3
        lda #$10
        sta $4000
        lda #$24
        ldx #$A0
        sta $07F7
        stx $07F6
        ldx #$9E
        ldy #$82
        jsr $9038
        lda #$00
        sta $07DC
        lda $07F7
        cmp #$10
        bne k94ba
        lda #$00
        sta $07DC
k94ba:
        lda $07F6
        tay
        jsr $90CD
        sta $07F6
        rol a
        rol a
        sta $4006
        rol a
        and #$03
        ora #$08
        sta $4007
        lda $07F7
        cmp #$0F
        bcs k94dd
        ora #$10
        sta $4004
k94dd:
        dec $07F7
        bne k94ec
        lda #$00
        sta $07FE
        lda #$10
        sta $4004
k94ec:
        rts
k94ed:
        sty $07FE
        lda #$0C
        sta $07F7
        ldx #$9F
        ldy #$7F
        lda #$22
        jsr $9064
k94fe:
        lda $07F7
        cmp #$08
        bne k9509
        lda #$28
        bne k950f
k9509:
        cmp #$04
        bne k9512
        lda #$32
k950f:
        jsr $9067
k9512:
        jmp $953C
        lsr $EE
        bcs k94ed
        lsr a
        bcs k94fe
        lsr $EE
        bcs k952b
        lsr a
        bcs k953c
        lsr $EE
        .byte $B0, $25 ; bcs $954C (out of slice)
        lsr a
        bcs k953c
        rts
k952b:
        sty $07FE
        lda #$10
        sta $07F7
        ldx #$82
        ldy #$CF
        lda #$3C
        jsr $9064
k953c:
        dec $07F7
        bne k954b
        lda #$00
        sta $07FE
        lda #$90
        sta $4004
k954b:
        rts
; --- Hand asm: bank6 $954C tick block + $95B2 dispatcher ($954C-$9639).
; $954C entry (byte-encoded bcs $9525 in prior slice); $95A7 jsr $901C; $959D jsr
; $9584 (mid-entry of $9597). bne k953c below uses label from prior slice.
; $954C:
        lda #$03
        sty $07FE
        sta $07F7
        inc $07F6
        lda $07F6
        lsr a
        bcs k9561
        lda #$04
        bne k9563
k9561:
        lda #$10
k9563:
        ldx #$1C
        ldy #$83
        jsr $9064
        bne k953c
k956c:
        lda #$06
        ldx #$18
        sty $07FD
        sta $07F5
        stx $4008
        lda #$0A
        jsr $906B
        ldx #$0C
        lda #$1A
        ldy #$08
        jsr $959D
k9587:
        dec $07F5
        bne k9596
        lda #$00
        sta $07FD
        lda #$10
        sta $400C
k9596:
        rts
k9597:
        lda #$1D
        ldx #$0F
        ldy #$28
; $959D:
        sty $400F
        stx $400E
        sta $400C
        rts
; $95A7:
        lda $07E0
        beq k95b2
        lda #$00
        sta $07FD
        rts
k95b2:
        ldy $ED
        lda $07FD
        lsr $ED
        lsr a
        lsr $ED
        bcs k956c
        lsr a
        bcs k9587
        lsr $ED
        bcs k95e6
        lsr a
        bcs k95ee
        lsr $ED
        lsr a
        lsr $ED
        bcs k95e6
        lsr a
        bcs k95ee
        lsr $ED
        bcs k9604
        lsr a
        bcs k960c
        lsr $ED
        bcs k9597
        lsr a
        lsr a
        bcs k960c
        lsr $ED
        bcs k9604
        rts
k95e6:
        lda #$10
        sta $07F5
        sty $07FD
k95ee:
        lda $07F5
        lsr a
        tay
        lda $07FD
        and #$10
        bne k95ff
        lda $912C,y
        bne k9612
k95ff:
        lda $9123,y
        bne k9612
k9604:
        sty $07FD
        lda #$0F
        sta $07F5
k960c:
        ldy $07F5
        lda $90E8,y
k9612:
        tax
        lda $07FD
        and #$20
        beq k9622
        txa
        and #$0F
        sec
        sbc #$02
        bne k9625
k9622:
        txa
        and #$0F
k9625:
        sta $400E
        txa
        lsr a
        lsr a
        lsr a
        lsr a
        ora #$10
        sta $400C
        lda #$08
        sta $400F
        jmp $9587
; --- Hand asm: bank6 $963A tables records ($963A-$9793).
; Records ; next $9794.
        .byte $40, $50, $60, $70, $7F, $54, $58, $4E, $3C, $3A, $40, $50, $60, $68, $70, $78
        .byte $7F, $30, $38, $30, $2C, $2A, $2C, $30, $40, $48, $58, $68, $70, $7F, $50, $36
        .byte $3A, $30, $36, $28, $40, $50, $58, $68, $70, $80, $88, $98, $9F, $28, $36, $32
        .byte $24, $36, $4A, $3A, $2E, $4A, $50, $51, $52, $53, $54, $55, $56, $57, $58, $59
        .byte $5A, $5B, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C
        .byte $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C, $5C
        .byte $5C, $5C, $5C, $5C, $5C, $5C, $10, $12, $14, $16, $18, $1A, $52, $93, $54, $95
        .byte $56, $97, $58, $99, $5A, $9B, $5C, $9D, $5D, $9E, $5E, $9F, $74, $66, $74, $66
        .byte $74, $66, $74, $66, $74, $66, $74, $66, $74, $66, $74, $66, $74, $66, $74, $66
        .byte $74, $66, $74, $66, $74, $66, $74, $66, $30, $28, $30, $28, $DF, $30, $FF, $50
        .byte $0A, $0B, $0A, $0B, $04, $08, $0C, $10, $14, $18, $1C, $20, $24, $28, $2C, $30
        .byte $34, $38, $3C, $40, $44, $48, $4C, $50, $54, $58, $5C, $60, $64, $68, $6C, $70
        .byte $74, $78, $7C, $80, $84, $88, $8C, $90, $94, $98, $9C, $A0, $A4, $A8, $AC, $B0
        .byte $B4, $B8, $BC, $C0, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0A, $0B, $0B
        .byte $0C, $0C, $0C, $0D, $0D, $0D, $0E, $0E, $0E, $0F, $0F, $0F, $90, $91, $92, $93
        .byte $94, $95, $96, $97, $98, $99, $9A, $9B, $9C, $9D, $9E, $9F, $50, $51, $52, $53
        .byte $54, $55, $56, $57, $58, $59, $5A, $5B, $5C, $5D, $5E, $5F, $E2, $1D, $FE, $40
        .byte $08, $10, $18, $20, $28, $30, $38, $40, $48, $50, $58, $60, $01, $03, $05, $08
        .byte $0A, $0F, $D0, $D1, $D2, $D3, $D4, $D5, $D6, $D7, $D8, $D9, $DA, $DB, $DC, $DD
        .byte $DE, $DF, $50, $51, $52, $53, $54, $55, $56, $57, $58, $59, $5A, $5B, $5C, $5D
        .byte $5E, $5F, $08, $09, $08, $09, $06, $38, $56, $78, $96, $A8, $B7, $C6, $D5, $E4
        .byte $DE, $FC, $DE, $FC, $1B, $2B, $3B, $4B, $5B, $6B
; --- Hand asm: bank6 $9794/$97BA routines + $97E0/$9817/$9834/$9860 tick blocks ($9794-$990A).
; $9794 jsr $981B/$9AD5; $97BA jsr x8; $97E0/$9817/$9834/$9860/$98C8 jmp-trampolines
; in $990B dispatcher; $9881 jsr $81C0 (mid-block entry at tay). Tables $963A+ read.
; $9794:
        sty $07FC
        sty $07E1
        sta $07F3
        stx $07F2
        lda #$C0
        sta $07DD
        lda $07DF
        beq k97af
        lda #$10
        sta $4000
k97af:
        lda #$01
        sta $07E0
        lda #$00
        sta $07DF
        rts
; $97BA:
        sty $07FC
        sty $07E1
        sta $07F3
        stx $07F2
        lda #$C0
        sta $07DD
        lda $07E0
        beq k97d5
        lda #$10
        sta $400C
k97d5:
        lda #$01
        sta $07DF
        lda #$00
        sta $07E0
        rts
; $97E0:
        lda #$7F
        ldx #$04
        jsr $97BA
        lda #$7F
        sta $4001
; $97EC:
        lda $07F3
        ldy $07F2
        cmp $963A,y
        bne k9805
        lda $963F,y
        jsr $9042
        lda $07F2
        beq k9805
        dec $07F2
k9805:
        lda $07F3
        lsr a
        lsr a
        tay
        lda $9670,y
        sta $4000
        jsr $907F
        jmp $98E9
; $9817:
        lda #$06
        ldx #$00
        jsr $9794
        lda #$05
        sta $400E
        lda #$08
        sta $400F
; $9828:
        ldy $07F3
        lda $969F,y
        sta $400C
        jmp $98E9
; $9834:
        lda #$C0
        ldx #$30
        jsr $97BA
        lda #$0F
        sta $07F1
        lda #$00
        sta $07F0
        lda #$04
        sta $07EF
        lda #$00
        sta $07FF
        sta $07FE
        sta $07FD
        sta $07FA
        lda #$0F
        sta $4015
        jsr $9B3B
; $9860:
        ldy $07F1
        lda $07F0
        beq k986d
        lda $9726,y
        bne k9870
k986d:
        lda $9736,y
k9870:
        sta $4000
        lda $07F3
        ldy $07F2
        cmp $96DD,y
        bne k98bd
        iny
        tya
        lsr a
; $9881:
        tay
        lda $970D,y
        sta $07F1
        lda $07F2
        lsr a
        bcs k9894
        lda #$CA
        ldx #$00
        beq k9898
k9894:
        lda #$CA
        ldx #$01
k9898:
        stx $07F0
        sta $4001
        lda $07F2
        beq k98a6
        dec $07F2
k98a6:
        ldy $07EF
        lda $96D5,y
        sta $4002
        lda $96D9,y
        sta $4003
        dey
        bne k98ba
        ldy #$04
k98ba:
        sty $07EF
k98bd:
        lda $07F1
        beq k98c5
        dec $07F1
k98c5:
        jmp $98E9
; $98C8:
        lda #$1F
        ldx #$00
        jsr $97BA
        lda #$8A
        sta $4001
        lda $07F3
        lsr a
        tay
        lda $96A6,y
        sta $4000
        lda $07F3
        tay
        lda $96B6,y
        jsr $9042
; $98E9:
        dec $07F3
        bne k990a
        lda $07DF
        beq k98fa
        lda #$10
        sta $4000
        bne k98ff
k98fa:
        lda #$10
        sta $400C
k98ff:
        lda #$00
        sta $07E1
        sta $07DF
        sta $07E0
k990a:
        rts
; --- Hand asm: bank6 $990B dispatcher + $9966 trampolines + $99A2 tick block ($990B-$9A1F).
; $990B jsr $9013; trampolines $9966-$999F jmp back to $97E0-$98D4 routines and
; forward to $99A2/$9A20/$9A48/$9A70/$9A98/$9AD1/$9ADD blocks. $99B8 also jmp $998A.
; $990B:
        lda $07DD
        bne k9915
        sta $07FC
        beq k9918
k9915:
        dec $07DD
k9918:
        ldy $EC
        lda $07E1
        cpy #$C0
        beq k997e
        cpy #$60
        beq k9981
        lsr $EC
        bcs k9966
        lsr $EC
        bcs k9969
        lsr $EC
        bcs k996c
        lsr $EC
        bcs k996f
        lsr $EC
        bcs k9972
        lsr $EC
        bcs k9975
        lsr $EC
        bcs k9978
        lsr $EC
        bcs k997b
        cmp #$C0
        beq k999c
        cmp #$60
        beq k999f
        lsr a
        bcs k9984
        lsr a
        bcs k9987
        lsr a
        bcs k998a
        lsr a
        bcs k998d
        lsr a
        bcs k9990
        lsr a
        bcs k9993
        lsr a
        bcs k9996
        lsr a
        bcs k9999
        rts
k9966:
        jmp $9834
k9969:
        jmp $98C8
k996c:
        jmp $99A2
k996f:
        jmp $9A20
k9972:
        jmp $9A48
k9975:
        jmp $9A70
k9978:
        jmp $9A98
k997b:
        jmp $9AD1
k997e:
        jmp $97E0
k9981:
        jmp $9817
k9984:
        jmp $9860
k9987:
        jmp $98D4
k998a:
        jmp $99B8
k998d:
        jmp $9A2C
k9990:
        jmp $9A54
k9993:
        jmp $9A7C
k9996:
        jmp $9AAB
k9999:
        jmp $9ADD
k999c:
        jmp $97EC
k999f:
        jmp $9828
; $99A2:
        lda #$60
        ldx #$0C
        jsr $97BA
        lda #$0F
        sta $07F1
        lda #$00
        sta $07F0
        lda #$04
        sta $07EF
; $99B8:
        ldy $07F1
        lda $07F0
        beq k99c5
        lda $976C,y
        bne k99c8
k99c5:
        lda $975C,y
k99c8:
        sta $4000
        lda $07F3
        ldy $07F2
        cmp $9749,y
        bne k9a15
        iny
        tya
        lsr a
        tay
        lda $9755,y
        sta $07F1
        lda $07F2
        lsr a
        bcs k99ec
        lda #$CA
        ldx #$00
        beq k99f0
k99ec:
        lda #$BB
        ldx #$01
k99f0:
        stx $07F0
        sta $4001
        lda $07F2
        beq k99fe
        dec $07F2
k99fe:
        ldy $07EF
        lda $9745,y
        sta $4002
        lda $977B,y
        sta $4003
        dey
        bne k9a12
        ldy #$04
k9a12:
        sty $07EF
k9a15:
        lda $07F1
        beq k9a1d
        dec $07F1
k9a1d:
        jmp $98E9
; --- Hand asm: bank6 $9A20-$9B17 parallel tick blocks ($9A20-$9B17).
; Entries via $9966 trampolines in prior slice: $9A20/$9A2C/$9A48/$9A54/$9A70/$9A7C/
; $9A98/$9AD1 (jmp literals). Blocks end jmp $9805 (first three) / jmp $98E9 (last two).
; $9A20:
        lda #$7F
        ldx #$06
        jsr $97BA
        lda #$7F
        sta $4001
; $9A2C:
        lda $07F3
        ldy $07F2
        cmp $9644,y
        bne k9a45
        lda $964B,y
        jsr $9042
        lda $07F2
        beq k9a45
        dec $07F2
k9a45:
        jmp $9805
; $9A48:
        lda #$7F
        ldx #$05
        jsr $97BA
        lda #$7F
        sta $4001
; $9A54:
        lda $07F3
        ldy $07F2
        cmp $9652,y
        bne k9a6d
        lda $9658,y
        jsr $9042
        lda $07F2
        beq k9a6d
        dec $07F2
k9a6d:
        jmp $9805
; $9A70:
        lda #$9F
        ldx #$08
        jsr $97BA
        lda #$7F
        sta $4001
; $9A7C:
        lda $07F3
        ldy $07F2
        cmp $965E,y
        bne k9a95
        lda $9667,y
        jsr $9042
        lda $07F2
        beq k9a95
        dec $07F2
k9a95:
        jmp $9805
; $9A98:
        lda #$60
        ldx #$8F
        jsr $97BA
        lda #$00
        sta $07DC
        ldx #$5D
        ldy #$81
        jsr $9031
        lda $07F2
        tay
        jsr $90CB
        sta $07F2
        rol a
        rol a
        sta $4002
        rol a
        and #$03
        ora #$08
        sta $4003
        lda $07F3
        cmp #$0D
        bcs k9ace
        ora #$90
        sta $4000
k9ace:
        jmp $98E9
; $9AD1:
        lda #$6B
        ldx #$1B
        jsr $9794
        lda #$05
        sta $07F1
        lda $07F3
        ldy $07F1
        cmp $978E,y
        bne k9af5
        lda $07F1
        beq k9af0
        dec $07F1
k9af0:
        lda #$1B
        sta $07F2
k9af5:
        lda $07F2
        lsr a
        tay
        lda $9780,y
        tax
        and #$0F
        sta $400E
        txa
        lsr a
        lsr a
        lsr a
        lsr a
        ora #$10
        sta $400C
        lda #$08
        sta $400F
        dec $07F2
        jmp $98E9
; --- Hand asm: bank6 $9B18 loader/reset + $9B80 song loaders ($9B18-$9C86).
; $9B18 jsr $901F; $9B3B jsr $90C6/$985D (prior slices) + beq targets; $9B80 jmp $9C3D;
; $9C74 jmp x3 from loaders. Song tables read at $9FFF/$A3C9/$A62E/$A935 (later slices).
; $9B18:
        lda $EB
        bne k9b61
        lda $07FB
        beq k9b4e
        jmp $9C87
k9b24:
        lda $0707
        cmp #$05
        bne k9b34
        lda $07FB
        and #$5F
        bne k9b4f
        beq k9b3b
k9b34:
        lda $07FB
        and #$1F
        bne k9b4f
k9b3b:
        lda #$00
        sta $07FB
        sta $4008
        lda #$10
        sta $4000
        sta $4004
        sta $400C
k9b4e:
        rts
k9b4f:
        and #$01
        beq k9b57
        lda #$02
        bne k9b61
k9b57:
        lda $07FB
        and #$4E
        bne k9b61
        lda $07DB
k9b61:
        tax
        and #$10
        beq k9b70
        lda $07FB
        and #$0F
        beq k9b70
        sta $07DB
k9b70:
        txa
        beq k9b3b
        sta $07FB
        ldy #$00
        sty $E3
k9b7a:
        iny
        lsr a
        bcc k9b7a
        sty $E2
; $9B80:
        lda $0707
        bne k9bbc
        ldy $E2
        lda $9FFF,y
        clc
        adc $E3
        inc $E3
        tay
        lda $A000,y
        tay
        beq k9b24
        lda $A000,y
        sta $E5
        lda $A001,y
        sta $E0
        lda $A002,y
        sta $E1
        lda $A003,y
        sta $07E9
        lda $A004,y
        sta $07EA
        lda $A005,y
        sta $07E8
        sta $E4
        jmp $9C74
k9bbc:
        cmp #$01
        beq k9bc4
        cmp #$02
        bne k9bfb
k9bc4:
        ldy $E2
        lda $A3C9,y
        clc
        adc $E3
        inc $E3
        tay
        lda $A3CA,y
        tay
        beq k9c3a
        lda $A3CA,y
        sta $E5
        lda $A3CB,y
        sta $E0
        lda $A3CC,y
        sta $E1
        lda $A3CD,y
        sta $07E9
        lda $A3CE,y
        sta $07EA
        lda $A3CF,y
        sta $07E8
        sta $E4
        jmp $9C74
k9bfb:
        cmp #$03
        beq k9c03
        cmp #$04
        bne k9c40
k9c03:
        ldy $E2
        lda $A62E,y
        clc
        adc $E3
        inc $E3
        tay
        lda $A62F,y
        tay
        beq k9c3a
        lda $A62F,y
        sta $E5
        lda $A630,y
        sta $E0
        lda $A631,y
        sta $E1
        lda $A632,y
        sta $07E9
        lda $A633,y
        sta $07EA
        lda $A634,y
        sta $07E8
        sta $E4
        jmp $9C74
k9c3a:
        jmp $9B24
k9c3d:
        jmp $9B80
k9c40:
        ldy $E2
        lda $A935,y
        clc
        adc $E3
        inc $E3
        tay
        lda $A936,y
        tay
        beq k9c3a
        lda $A936,y
        sta $E5
        lda $A937,y
        sta $E0
        lda $A938,y
        sta $E1
        lda $A939,y
        sta $07E9
        lda $A93A,y
        sta $07EA
        lda $A93B,y
        sta $07E8
        sta $E4
; $9C74:
        lda #$00
        sta $07EB
        lda #$01
        sta $07E7
        sta $07E6
        sta $07E5
        sta $07E4
; --- Hand asm: bank6 $9C87 tick complex ($9C87-$9DA7).
; $9C87 entry (jmp $9B21 + fallthrough from $9C74 in prior slice). beq k9c3d below
; uses trampoline label from prior slice. $FF pad $9DA8-$9FFF follows (separate .res).
; $9C87:
        lda $07FE
        beq k9c91
        lda #$00
        sta $07E3
k9c91:
        dec $07E7
        bne k9cc3
        ldy $07EB
        inc $07EB
        lda ($E0),y
        beq k9c3d
        jsr $906F
        sta $07E7
        lda $07FE
        bne k9cde
        txa
        and #$3E
        jsr $9067
        beq k9cc3
        lda $07FB
        and #$04
        beq k9cbe
        lda #$18
        bne k9cc0
k9cbe:
        lda #$2F
k9cc0:
        sta $07E3
k9cc3:
        lda $07FE
        bne k9cde
        jsr $9097
        lda $07E3
        beq k9cd4
        lsr a
        dec $07E3
k9cd4:
        tay
        lda $9135,y
        tax
        ldy #$7F
        jsr $9038
k9cde:
        lda $07FF
        ora $07DF
        beq k9ceb
        lda #$00
        sta $07E2
k9ceb:
        dec $07E6
        bne k9d1e
        ldy $07EA
        inc $07EA
        lda ($E0),y
        jsr $906F
        sta $07E6
        lda $07FF
        ora $07DF
        bne k9d3c
        txa
        and #$3E
        jsr $9042
        beq k9d1e
        lda $07FB
        and #$04
        beq k9d19
        lda #$18
        bne k9d1b
k9d19:
        lda #$2F
k9d1b:
        sta $07E2
k9d1e:
        lda $07FF
        ora $07DF
        bne k9d3c
        jsr $9089
        lda $07E2
        beq k9d32
        lsr a
        dec $07E2
k9d32:
        tay
        lda $9135,y
        tax
        ldy #$7F
        jsr $9031
k9d3c:
        dec $07E5
        bne k9d6c
        ldy $07E9
        inc $07E9
        lda ($E0),y
        jsr $906F
        sta $07E5
        lda $07FD
        and #$0A
        bne k9d6c
        lda $07FB
        and #$10
        bne k9d61
        ldy #$1F
        bne k9d63
k9d61:
        ldy #$60
k9d63:
        sty $4008
        txa
        and #$3E
        jsr $906B
k9d6c:
        lda $07E8
        beq k9da7
        dec $07E4
        bne k9da7
k9d76:
        ldy $07E8
        inc $07E8
        lda ($E0),y
        bne k9d87
        lda $E4
        sta $07E8
        bne k9d76
k9d87:
        jsr $906F
        sta $07E4
        lda $07FD
        ora $07E0
        bne k9da7
        txa
        and #$3E
        bne k9d9e
        lda #$10
        bne k9da4
k9d9e:
        ldx #$0A
        ldy #$38
        lda #$17
k9da4:
        jsr $959D
k9da7:
        rts
; --- Hand asm: bank6 $9DA8 FF padding ($9DA8-$9FFF).
        .res $258, $FF
; --- Hand asm: bank6 $A000 stream records ($A000-$A1A1).
; Records $A073/$A0EB/$A148/$A173; next $A1A2.
        .byte $08, $0A, $17, $17, $1C, $1E, $1E, $1E, $1F, $00, $25, $25, $2B, $31, $2B, $37
        .byte $3D, $3D, $43, $49, $43, $4F, $00, $55, $5B, $61, $67, $00, $6D, $00, $00, $18
        .byte $73, $A0, $4B, $27, $68, $18, $EB, $A0, $3C, $1D, $56, $18, $48, $A1, $16, $0A
        .byte $24, $18, $73, $A1, $1D, $0D, $28, $18, $A2, $A1, $25, $13, $31, $18, $DA, $A1
        .byte $0F, $08, $1B, $18, $FC, $A1, $19, $0D, $1D, $18, $1D, $A2, $1D, $0D, $21, $18
        .byte $42, $A2, $0D, $09, $15, $08, $5F, $A2, $17, $0C, $2F, $08, $95, $A2, $1A, $0D
        .byte $32, $08, $CE, $A2, $31, $19, $51, $08, $26, $A3, $3F, $20, $60, $18, $B1, $A3
        .byte $11, $09, $00, $5B, $83, $83, $9B, $9B, $9B, $9B, $9B, $83, $97, $DA, $83, $83
        .byte $9B, $9B, $9B, $9B, $9B, $83, $97, $DA, $83, $83, $9B, $9B, $9B, $9B, $9A, $10
        .byte $10, $90, $10, $10, $90, $10, $10, $90, $90, $00, $4B, $83, $83, $8B, $8B, $8B
        .byte $8B, $87, $83, $87, $C6, $C2, $87, $87, $87, $89, $83, $89, $C8, $83, $83, $89
        .byte $89, $89, $89, $88, $04, $04, $84, $04, $04, $84, $04, $04, $84, $84, $DA, $9B
        .byte $9B, $9B, $DA, $9B, $9B, $9B, $D6, $97, $97, $97, $D6, $97, $97, $97, $D2, $93
        .byte $93, $93, $D2, $93, $93, $93, $D0, $D0, $D0, $94, $98, $C8, $C8, $C8, $C8, $C8
        .byte $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $63, $42, $22, $A3, $A5
        .byte $A9, $6E, $1A, $6C, $1A, $68, $1A, $64, $1A, $62, $1E, $63, $B3, $B3, $B3, $E8
        .byte $B3, $B3, $B3, $E8, $B3, $B3, $B3, $00, $D0, $95, $91, $8F, $50, $10, $91, $95
        .byte $A3, $5A, $14, $5A, $14, $5A, $14, $5A, $14, $50, $10, $51, $A9, $A9, $A9, $E2
        .byte $A9, $A9, $A9, $E2, $A9, $A9, $A9, $DA, $9B, $9B, $9B, $E2, $DA, $E4, $E4, $E4
        .byte $E4, $DA, $9B, $9B, $9B, $DA, $B9, $B9, $B9, $F2, $B9, $B9, $B9, $F2, $B9, $B9
        .byte $B9, $C8, $89, $89, $89, $C8, $C8, $00, $5F, $42, $22, $64, $2C, $FA, $F8, $F6
        .byte $F2, $00, $CC, $91, $8D, $8B, $4C, $10, $54, $24, $EC, $E8, $EC, $E2, $DE, $9F
        .byte $9F, $9F, $DE, $DE, $9F, $9D, $9F, $E2, $A5, $A3, $A5, $EC, $C8, $89, $89, $89
        .byte $C8, $C8, $00, $6E, $2E, $EC, $42, $24, $A5, $A9, $AD, $6C, $2C, $69, $C2, $00
        .byte $5E, $1E, $DA, $42, $1A, $95, $9B, $A5, $62, $22, $22, $20, $22, $24, $E2, $DA
        .byte $E4, $A5, $9B, $A5, $EC, $E4, $5A, $1A, $E2, $E8, $DA, $C8, $89, $89, $89, $C8
        .byte $C8, $00
; --- Hand asm: bank6 $A1A2 stream records ($A1A2-$A325).
; Records $A1A2/$A1DA/$A1FC/$A21D/$A242/$A25F/$A295/$A2CE; next $A326.
        .byte $B1, $AD, $B1, $E8, $42, $1E, $9F, $9F, $9F, $99, $95, $99, $D0, $42, $10, $91
        .byte $91, $91, $00, $9F, $9F, $9F, $DE, $42, $18, $99, $99, $99, $87, $87, $87, $C6
        .byte $42, $06, $87, $87, $87, $D0, $99, $97, $99, $DE, $E4, $E8, $A5, $A3, $A5, $D8
        .byte $D0, $C8, $89, $89, $89, $C8, $C8, $00, $5B, $C2, $E4, $64, $24, $63, $C2, $00
        .byte $4B, $C2, $D4, $54, $14, $51, $C2, $DA, $9B, $9B, $9B, $DA, $DA, $DA, $9B, $9B
        .byte $9B, $DA, $DA, $C8, $89, $89, $89, $C8, $C8, $00, $9F, $A5, $AD, $B3, $AD, $A5
        .byte $9F, $A5, $AD, $B3, $AD, $A5, $00, $95, $9F, $A5, $AD, $A5, $9F, $95, $9F, $A5
        .byte $AD, $A5, $9F, $5F, $C2, $24, $6C, $49, $C0, $08, $48, $B7, $B9, $B7, $B3, $B7
        .byte $B3, $B1, $B3, $B1, $AD, $B1, $AD, $00, $24, $2C, $24, $2C, $24, $2C, $24, $2C
        .byte $1E, $24, $1E, $24, $1E, $24, $1E, $24, $5F, $C2, $24, $6C, $49, $C0, $08, $48
        .byte $70, $32, $6C, $30, $68, $2C, $64, $28, $00, $E8, $E4, $DE, $D8, $50, $18, $58
        .byte $1E, $5E, $18, $64, $10, $48, $08, $48, $08, $48, $08, $48, $08, $1F, $2D, $29
        .byte $25, $E2, $DA, $1F, $33, $31, $29, $6D, $00, $15, $1F, $1F, $1F, $D4, $D4, $15
        .byte $1F, $1F, $1F, $5F, $DE, $AC, $DE, $AC, $9E, $AC, $DE, $AC, $DE, $AC, $9E, $AC
        .byte $DE, $AC, $DE, $AC, $9E, $AC, $DE, $AC, $DE, $AC, $9E, $AC, $C8, $88, $C8, $88
        .byte $88, $88, $00, $1B, $29, $25, $63, $82, $DE, $1B, $2F, $EC, $29, $25, $E2, $00
        .byte $11, $1B, $1B, $5B, $82, $82, $D0, $11, $23, $E2, $23, $1B, $9A, $DA, $A8, $DA
        .byte $A8, $9A, $A8, $DA, $A8, $DA, $A8, $9A, $A8, $DA, $A8, $DA, $A8, $9A, $A8, $DA
        .byte $A8, $DA, $A8, $9A, $A8, $C8, $88, $C8, $88, $88, $88, $00, $57, $C2, $DA, $1F
        .byte $23, $E4, $61, $C2, $E4, $29, $2D, $EE, $2D, $63, $82, $C2, $29, $2F, $2D, $63
        .byte $82, $C2, $33, $33, $00, $4D, $C2, $D6, $17, $17, $DE, $57, $C2, $D6, $21, $21
        .byte $E8, $23, $5D, $82, $C2, $23, $29, $23, $5D, $82, $C2, $31, $31, $D6, $9E, $25
        .byte $EE, $D6, $9E, $25, $EE, $E0, $90, $17, $E0, $E0, $90, $17, $E0, $D4, $9C, $23
        .byte $E8, $D4, $9C, $23, $E8, $D4, $9C, $23, $E8, $D4, $9C, $23, $E8, $C8, $88, $C8
        .byte $88, $88, $88, $00
; --- Hand asm: bank6 $A326 stream records ($A326-$A41F).
; Records $A326/$A3B1; next $A420.
        .byte $57, $C2, $DA, $1F, $23, $E4, $63, $C2, $E4, $29, $2D, $EE, $EC, $A8, $EC, $A8
        .byte $AC, $A8, $EC, $A8, $EC, $A8, $AC, $A8, $B2, $F2, $F2, $F2, $B2, $6D, $43, $00
        .byte $4D, $C2, $D6, $17, $17, $DE, $5B, $C2, $DE, $23, $25, $E8, $DC, $9C, $DC, $9C
        .byte $9C, $9C, $DC, $9C, $DC, $9C, $9C, $9C, $A8, $E8, $E8, $E8, $A8, $5D, $43, $D6
        .byte $9E, $25, $EE, $D6, $9E, $25, $EE, $DA, $A2, $29, $F2, $DA, $A2, $29, $F2, $D4
        .byte $9C, $23, $E8, $D4, $9C, $23, $E8, $94, $D4, $D4, $D4, $94, $D4, $D4, $9C, $23
        .byte $C8, $88, $C8, $88, $88, $88, $C8, $88, $C8, $88, $88, $88, $C8, $88, $C8, $88
        .byte $88, $88, $C8, $88, $C8, $88, $88, $88, $C8, $88, $C8, $88, $88, $88, $C8, $88
        .byte $C8, $88, $88, $88, $88, $C8, $C8, $C8, $88, $49, $41, $AC, $A4, $9A, $AE, $A4
        .byte $9E, $33, $43, $00, $A4, $9A, $94, $A4, $9E, $96, $2D, $43, $B2, $AC, $A4, $B6
        .byte $AE, $A4, $3B, $43, $08, $0A, $15, $15, $17, $19, $19, $19, $1A, $00, $20, $26
        .byte $20, $2C, $32, $32, $38, $3E, $3E, $44, $00, $4A, $00, $50, $00, $00, $20, $20
        .byte $A4, $11, $09, $00, $20, $3D, $A4, $22, $11, $3A, $20, $7B, $A4, $25, $13, $3D
        .byte $20, $BC, $A4, $1D, $0F, $35, $20, $F5, $A4, $2C, $0F, $40, $20, $3B, $A5, $29
        .byte $15, $3D, $20, $7C, $A5, $1D, $0D, $00, $20, $9F, $A5, $11, $09, $1F, $20, $CE
        .byte $A5, $33, $13, $00, $18, $0D, $A6, $17, $0C, $00
; --- Hand asm: bank6 $A420 stream records ($A420-$A57B).
; Records ; next $A57C.
        .byte $59, $AC, $29, $9A, $9E, $A2, $5F, $82, $00, $51, $9E, $1F, $94, $94, $94, $5B
        .byte $82, $90, $94, $96, $98, $AC, $29, $94, $9A, $A2, $DE, $A6, $EC, $C2, $B2, $B0
        .byte $AC, $E8, $DE, $E2, $E6, $29, $71, $82, $B2, $B0, $63, $43, $82, $00, $C2, $A2
        .byte $9E, $9A, $D8, $D8, $D8, $D8, $19, $5B, $82, $A2, $A2, $5B, $43, $82, $00, $D0
        .byte $9E, $D8, $A8, $9E, $98, $D0, $9E, $D8, $A8, $9E, $98, $D4, $A2, $DA, $AC, $A2
        .byte $9A, $D4, $A2, $DA, $AC, $A2, $9A, $09, $01, $C8, $00, $C2, $E8, $AC, $31, $F6
        .byte $F2, $F0, $EC, $71, $82, $B2, $B0, $EC, $B2, $B8, $FC, $B8, $F6, $00, $C2, $E2
        .byte $A2, $23, $E6, $E6, $E6, $E6, $1F, $EA, $A2, $A2, $E2, $AC, $B2, $F6, $B2, $EC
        .byte $DA, $A8, $E2, $B2, $A8, $A2, $DE, $AC, $E6, $B6, $AC, $A6, $D8, $A6, $E2, $AA
        .byte $B0, $A2, $D4, $A2, $DE, $A6, $AC, $A6, $09, $01, $C8, $00, $C2, $E8, $A0, $29
        .byte $E6, $F6, $EC, $F2, $F0, $9E, $69, $82, $43, $43, $00, $C2, $E0, $9A, $21, $DE
        .byte $D4, $E6, $EC, $DE, $98, $5F, $82, $43, $43, $DA, $A8, $E0, $A8, $B2, $A8, $DE
        .byte $AC, $E6, $AC, $B2, $AC, $D0, $9E, $D8, $9E, $A8, $9E, $D0, $9E, $D8, $A4, $98
        .byte $A4, $09, $01, $C8, $00, $C2, $E8, $A6, $29, $67, $A2, $E6, $A2, $5F, $82, $D8
        .byte $9E, $63, $43, $00, $82, $94, $9A, $F8, $94, $9A, $B8, $82, $94, $9A, $FC, $94
        .byte $9A, $BC, $82, $8E, $98, $F6, $8E, $98, $B6, $82, $B6, $B4, $B2, $B0, $AE, $AC
        .byte $A8, $55, $82, $A2, $A2, $A2, $5F, $82, $AC, $AC, $AC, $59, $82, $A6, $A6, $A6
        .byte $63, $82, $B0, $B0, $B0, $49, $80, $88, $88, $88, $00, $B2, $B0, $AC, $73, $82
        .byte $9E, $9A, $98, $5F, $82, $B8, $B6, $B2, $79, $82, $A0, $9E, $9A, $69, $82, $00
        .byte $94, $9A, $A2, $55, $82, $98, $8E, $86, $59, $82, $94, $9A, $A2, $55, $82, $9A
        .byte $90, $88, $69, $82, $94, $94, $94, $55, $82, $98, $98, $98, $59, $82, $94, $94
        .byte $94, $55, $82, $9A, $9A, $9A, $5B, $82, $09, $49, $80, $00
; --- Hand asm: bank6 $A57C stream records ($A57C-$A6BD).
; Records ; next $A6BE.
        .byte $A4, $E8, $AE, $EC, $A8, $AC, $A0, $E4, $AC, $E8, $A4, $A8, $00, $8C, $94, $9A
        .byte $8C, $94, $9A, $8C, $94, $88, $90, $94, $88, $90, $94, $88, $90, $25, $2D, $F2
        .byte $21, $29, $EC, $E4, $A0, $E4, $21, $9F, $A7, $ED, $77, $00, $D4, $94, $D4, $15
        .byte $95, $9F, $E7, $6D, $DA, $9A, $DA, $1B, $1E, $AC, $1E, $94, $1E, $AC, $1E, $94
        .byte $9E, $AC, $C8, $88, $C8, $88, $88, $88, $08, $88, $08, $88, $08, $88, $08, $88
        .byte $88, $88, $67, $82, $E8, $AC, $73, $B1, $B3, $F1, $6D, $82, $E6, $9E, $A3, $A7
        .byte $E9, $B1, $AD, $E9, $00, $86, $8E, $94, $86, $8E, $94, $86, $8E, $8A, $90, $9A
        .byte $8A, $90, $9A, $8A, $90, $86, $8E, $94, $86, $8E, $94, $86, $8E, $8A, $90, $9A
        .byte $8A, $90, $9A, $8A, $90, $1F, $15, $DE, $1B, $11, $DA, $1F, $15, $DE, $1B, $11
        .byte $DA, $A2, $A4, $A6, $29, $02, $02, $02, $02, $02, $02, $02, $00, $90, $92, $94
        .byte $17, $02, $02, $02, $02, $02, $02, $02, $9A, $9C, $9E, $21, $02, $02, $02, $02
        .byte $02, $02, $02, $08, $0A, $0A, $23, $28, $2E, $2A, $2E, $2F, $00, $35, $35, $3B
        .byte $41, $3B, $47, $35, $35, $4D, $53, $4D, $59, $5F, $65, $6B, $65, $5F, $65, $6B
        .byte $65, $3B, $41, $3B, $47, $00, $71, $71, $77, $77, $00, $7D, $00, $83, $83, $89
        .byte $00, $00, $18, $BE, $A6, $0F, $08, $00, $18, $D9, $A6, $30, $10, $48, $18, $28
        .byte $A7, $0F, $08, $17, $18, $47, $A7, $0F, $08, $17, $18, $65, $A7, $11, $09, $19
        .byte $18, $86, $A7, $1D, $0D, $29, $18, $B6, $A7, $1D, $0D, $29, $18, $E6, $A7, $13
        .byte $0A, $1E, $18, $08, $A8, $2B, $0B, $3B, $18, $45, $A8, $2B, $0B, $3B, $18, $82
        .byte $A8, $2B, $0B, $3B, $10, $04, $A9, $0D, $07, $00, $10, $1D, $A9, $0D, $07, $00
        .byte $18, $BF, $A8, $11, $09, $00, $18, $D8, $A8, $0D, $07, $00, $18, $EE, $A8, $0F
        .byte $08, $00
; --- Hand asm: bank6 $A6BE stream records ($A6BE-$A844).
; Records ; next $A845.
        .byte $9E, $DE, $DE, $1F, $25, $23, $E0, $00, $94, $D4, $D4, $15, $1B, $19, $D6, $9E
        .byte $DE, $DE, $1F, $A4, $A4, $A4, $A2, $A2, $A2, $A0, $A0, $5F, $82, $A2, $A4, $AC
        .byte $2F, $25, $EE, $31, $25, $F0, $EE, $B6, $F2, $2F, $00, $94, $8C, $86, $94, $8C
        .byte $86, $94, $8C, $96, $8C, $86, $96, $8C, $86, $96, $8C, $98, $8C, $86, $98, $8C
        .byte $86, $98, $8C, $96, $8C, $86, $96, $8C, $86, $96, $8C, $DE, $94, $DE, $94, $A4
        .byte $94, $DE, $96, $DE, $96, $A4, $96, $DE, $98, $DE, $98, $A4, $98, $DE, $96, $DE
        .byte $96, $A4, $96, $C8, $88, $C8, $88, $88, $88, $00, $AC, $EC, $EC, $AC, $E8, $43
        .byte $43, $00, $9C, $DC, $DC, $9C, $DC, $43, $43, $94, $D4, $D4, $94, $55, $D4, $DC
        .byte $E2, $88, $C8, $C8, $88, $C8, $41, $41, $00, $AC, $EC, $EC, $AC, $EE, $43, $43
        .byte $00, $9C, $DC, $DC, $9C, $DC, $43, $43, $94, $D4, $D4, $94, $55, $D4, $DC, $E2
        .byte $88, $C8, $C8, $88, $C8, $41, $41, $AC, $EC, $EC, $AC, $73, $82, $2F, $EC, $00
        .byte $9C, $DC, $DC, $9C, $5D, $82, $1D, $DC, $94, $D4, $D4, $94, $55, $82, $1D, $E2
        .byte $88, $C8, $C8, $88, $49, $80, $09, $C8, $A8, $A2, $A4, $E8, $A4, $E2, $A2, $9C
        .byte $9E, $E2, $9E, $DC, $00, $9C, $90, $8A, $9C, $90, $8A, $9C, $90, $9C, $90, $8A
        .byte $9C, $90, $8A, $9C, $90, $94, $A2, $9C, $D4, $A8, $E2, $94, $A2, $9C, $D4, $A8
        .byte $E2, $88, $88, $88, $C8, $88, $C8, $00, $B2, $A8, $AC, $EE, $AC, $E8, $A8, $A0
        .byte $A4, $E8, $AC, $EE, $00, $88, $90, $9A, $88, $90, $9A, $88, $90, $88, $90, $9A
        .byte $88, $90, $9A, $88, $90, $9A, $A8, $A0, $DA, $A8, $E0, $9A, $A8, $A0, $DA, $A8
        .byte $E0, $88, $88, $88, $C8, $88, $C8, $00, $94, $D4, $57, $82, $94, $D4, $DC, $E2
        .byte $A8, $00, $8A, $CA, $4B, $82, $8A, $CA, $CA, $D4, $9C, $9C, $DC, $DC, $9C, $9C
        .byte $9C, $9C, $DC, $D4, $DC, $94, $49, $41, $49, $41, $6D, $82, $E8, $A4, $E3, $E5
        .byte $E9, $ED, $EF, $F3, $00, $06, $0C, $14, $1E, $24, $1E, $14, $0C, $06, $0C, $14
        .byte $1E, $24, $1E, $14, $0C, $06, $0C, $14, $1E, $24, $1E, $14, $0C, $06, $0C, $14
        .byte $1E, $24, $1E, $14, $0C, $9E, $94, $9E, $A4, $9E, $94, $9E, $A4, $9E, $94, $9E
        .byte $A4, $9E, $94, $9E, $A4, $88, $00
; --- Hand asm: bank6 $A845 stream records ($A845-$A95F).
; Records ; next $A960.
        .byte $73, $82, $EE, $AC, $EF, $ED, $E9, $ED, $EF, $F3, $00, $08, $10, $1A, $20, $28
        .byte $20, $1A, $10, $08, $10, $1A, $20, $28, $20, $1A, $10, $08, $10, $1A, $20, $28
        .byte $20, $1A, $10, $08, $10, $1A, $20, $28, $20, $1A, $10, $9A, $90, $9A, $A0, $9A
        .byte $90, $9A, $A0, $9A, $90, $9A, $A0, $9A, $90, $9A, $A0, $88, $00, $77, $82, $DE
        .byte $A2, $E7, $E9, $ED, $F1, $F3, $F7, $00, $06, $0E, $18, $1E, $26, $1E, $18, $0E
        .byte $06, $0E, $18, $1E, $26, $1E, $18, $0E, $06, $0E, $18, $1E, $26, $1E, $18, $0E
        .byte $06, $0E, $18, $1E, $26, $1E, $18, $0E, $98, $A6, $98, $9E, $98, $A6, $98, $9E
        .byte $98, $A6, $98, $9E, $98, $A6, $98, $9E, $88, $00, $AC, $A4, $9A, $AE, $A4, $9E
        .byte $33, $43, $00, $A4, $9A, $94, $A4, $9E, $96, $2D, $43, $B2, $AC, $A4, $B6, $AE
        .byte $A4, $3B, $43, $29, $24, $28, $E4, $6C, $2C, $00, $19, $14, $18, $D4, $5A, $1A
        .byte $90, $9E, $98, $1A, $1E, $9A, $94, $64, $24, $E8, $10, $10, $10, $10, $51, $C2
        .byte $00, $DE, $06, $06, $06, $06, $47, $C2, $E8, $10, $10, $10, $10, $51, $C2, $1B
        .byte $21, $DE, $25, $21, $DE, $00, $11, $17, $D4, $1B, $17, $D4, $DA, $A8, $DA, $A8
        .byte $9A, $A8, $DA, $A8, $DA, $A8, $9A, $A8, $17, $1D, $DA, $21, $1D, $DA, $00, $0D
        .byte $13, $D0, $17, $13, $D0, $D6, $A4, $D6, $A4, $96, $A4, $D6, $A4, $D6, $A4, $96
        .byte $A4, $08, $0A, $13, $15, $1E, $20, $24, $29, $2A, $00, $30, $30, $36, $36, $3C
        .byte $42, $3C, $48, $00, $4E, $00, $54, $54, $5A, $5A, $60, $66, $60, $66, $00, $6C
        .byte $00, $72, $72, $78, $00, $7E, $7E, $84, $84, $00, $00
; --- Hand asm: bank6 $A960 stream records ($A960-$AB05).
; Records ; next $AB06.
        .byte $18, $C0, $A9, $17, $0C, $00, $18, $E2, $A9, $30, $10, $44, $18, $2A, $AA, $34
        .byte $14, $48, $18, $76, $AA, $0D, $05, $17, $18, $91, $AA, $0D, $05, $17, $18, $AC
        .byte $AA, $09, $05, $00, $10, $4A, $AB, $1D, $0D, $00, $28, $71, $AB, $11, $09, $1D
        .byte $28, $95, $AB, $0F, $08, $1B, $28, $B7, $AB, $11, $09, $21, $28, $DB, $AB, $1B
        .byte $0E, $2B, $18, $ED, $AA, $11, $09, $00, $18, $B9, $AA, $15, $0B, $00, $18, $DA
        .byte $AA, $0D, $07, $00, $10, $06, $AB, $15, $0B, $00, $10, $33, $AB, $0B, $06, $00
        .byte $E2, $9E, $E2, $D8, $9E, $9A, $9E, $A2, $E6, $A2, $DE, $00, $D8, $94, $D8, $CE
        .byte $94, $90, $90, $90, $D4, $94, $D4, $E2, $9E, $E2, $D8, $9E, $9A, $9A, $9A, $DE
        .byte $9E, $DE, $C2, $E2, $A6, $A8, $AC, $B0, $3D, $39, $F0, $37, $35, $EC, $33, $31
        .byte $E8, $00, $8A, $90, $98, $A2, $8A, $90, $98, $A0, $8A, $90, $98, $9E, $8A, $90
        .byte $98, $9C, $8A, $90, $98, $A2, $8A, $90, $98, $A0, $8A, $90, $98, $9E, $8A, $90
        .byte $98, $9C, $E2, $98, $E2, $E8, $98, $E2, $98, $E2, $E8, $98, $E2, $98, $E2, $E8
        .byte $98, $E2, $98, $E2, $E8, $98, $09, $09, $C8, $00, $C2, $E0, $A8, $EC, $73, $EE
        .byte $33, $B6, $B2, $AE, $F2, $AE, $EC, $AE, $AC, $A8, $EC, $A8, $E4, $00, $88, $90
        .byte $94, $9A, $88, $90, $94, $9A, $88, $90, $94, $9A, $88, $90, $94, $9A, $88, $90
        .byte $94, $9A, $88, $90, $94, $9A, $88, $90, $94, $9A, $88, $90, $94, $9A, $DA, $90
        .byte $DA, $E0, $90, $DA, $90, $DA, $E0, $90, $DA, $90, $DA, $E0, $90, $DA, $90, $DA
        .byte $E0, $90, $09, $09, $C8, $00, $A8, $E2, $71, $82, $00, $8A, $90, $98, $A2, $8A
        .byte $90, $98, $A0, $E2, $98, $E2, $E8, $98, $E2, $98, $E2, $E8, $98, $09, $09, $C8
        .byte $00, $A8, $E2, $F6, $35, $00, $8A, $90, $98, $9E, $8A, $90, $98, $9C, $E2, $98
        .byte $E2, $E8, $98, $E2, $98, $E2, $E8, $98, $09, $09, $C8, $00, $98, $DA, $E0, $27
        .byte $00, $8E, $D0, $D4, $19, $98, $DA, $E0, $27, $E8, $82, $28, $28, $AF, $AD, $A9
        .byte $AD, $A9, $A5, $00, $D8, $82, $18, $18, $A9, $A5, $A1, $A5, $9B, $9B, $99, $9F
        .byte $91, $9F, $A9, $99, $A1, $AF, $A9, $9B, $AD, $A5, $E8, $10, $10, $10, $10, $D0
        .byte $00, $DE, $06, $06, $06, $06, $C6, $E8, $10, $10, $10, $10, $D0, $AC, $A4, $9A
        .byte $AE, $A4, $9E, $33, $43, $00, $A4, $9A, $94, $A4, $9E, $96, $2D, $43, $B2, $AC
        .byte $A4, $B6, $AE, $A4, $3B, $43
; --- Hand asm: bank6 $AB06 stream records ($AB06-$AC08).
; Records ; next $AC09.
        .byte $1B, $21, $1F, $1D, $5B, $21, $27, $25, $23, $61, $00, $11, $17, $15, $13, $51
        .byte $17, $1D, $1B, $19, $57, $DA, $A8, $DA, $A8, $9A, $A8, $DA, $A8, $DA, $A8, $9A
        .byte $A8, $E0, $AE, $E0, $AE, $A0, $AE, $E0, $AE, $E0, $AE, $A0, $AE, $1F, $2B, $2B
        .byte $2B, $6B, $00, $15, $1F, $1F, $1F, $5F, $DE, $AA, $DE, $AA, $9E, $AA, $DE, $AA
        .byte $DE, $AA, $9E, $AA, $EC, $F0, $F6, $F2, $71, $43, $EC, $F0, $F6, $F2, $71, $43
        .byte $00, $DA, $E2, $E8, $DA, $E2, $E8, $DA, $E2, $D8, $DE, $E6, $D8, $DE, $E6, $D8
        .byte $DE, $5B, $C2, $5B, $C2, $5B, $59, $C2, $59, $C2, $59, $63, $C2, $E2, $64, $24
        .byte $65, $A8, $A4, $00, $51, $C2, $D0, $52, $12, $53, $92, $92, $DA, $9B, $9B, $DB
        .byte $DA, $DA, $DA, $9B, $9B, $DB, $DA, $DA, $C8, $89, $89, $C9, $C8, $C8, $00, $5F
        .byte $E0, $E4, $E0, $DE, $DA, $D6, $00, $4D, $CC, $CC, $CE, $CE, $CE, $CE, $D6, $97
        .byte $97, $D7, $D6, $D6, $D6, $97, $97, $D7, $D6, $D6, $C8, $89, $89, $C9, $C8, $C8
        .byte $00, $5B, $D8, $DA, $58, $1E, $69, $A4, $A8, $00, $49, $C8, $C8, $46, $18, $5F
        .byte $9A, $9E, $92, $A0, $92, $A0, $92, $A0, $92, $A0, $90, $9E, $90, $9E, $90, $9E
        .byte $90, $9E, $80, $88, $00, $EA, $E8, $E4, $E0, $9E, $10, $10, $90, $90, $90, $90
        .byte $90, $90, $00, $DA, $DA, $DA, $DA, $90, $06, $06, $86, $86, $86, $86, $86, $86
        .byte $92, $A0, $92, $A0, $92, $A0, $92, $A0, $90, $9E, $90, $9E, $90, $9E, $90, $9E
        .byte $80, $88, $00
; --- Hand asm: bank6 $AC09 FF padding ($AC09-$BF32).
        .res $132A, $FF
; --- Hand asm: bank6 $BF33 FF remainder + $BF70 reset tail ($BF33-$BFFF) [mirror of bank1 tail].
        .res $3D, $FF
; $BF70 reset entry (RESET vector):
        sei
        cld
        ldx #$00
        stx $2000
        inx
kbf77:
        lda $2002
        bpl kbf77
        dex
        beq kbf77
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
        beq kbfcc
        lda $0769
kbfcc:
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

