; --- Hand asm: bank0 $8000 data + $80E5 routine ($8000-$813F).
        .byte $21, $6B, $0A, $E0, $DA, $E6, $DE, $F4, $F4, $E8, $EF, $DE, $EB, $21, $C8, $0F
        .byte $EB, $DE, $ED, $EE, $EB, $E7, $F4, $E8, $DF, $F4, $E0, $DA, $E7, $E8, $E7, $22
        .byte $4C, $08, $00, $01, $02, $03, $04, $05, $06, $07, $22, $6C, $08, $10, $11, $12
        .byte $13, $14, $15, $16, $17, $22, $8C, $08, $20, $21, $22, $23, $24, $25, $26, $27
        .byte $22, $A9, $0E, $19, $08, $09, $30, $31, $32, $33, $34, $35, $36, $37, $0A, $0B
        .byte $1A, $22, $C8, $83, $18, $28, $0E, $22, $C9, $0E, $29, $FF, $FF, $38, $FF, $FF
        .byte $1E, $1F, $FF, $FF, $39, $FF, $FF, $2A, $22, $D7, $83, $1B, $2B, $0F, $22, $E9
        .byte $4E, $FF, $23, $07, $83, $18, $28, $0E, $23, $09, $4E, $FF, $23, $18, $83, $1B
        .byte $2B, $0F, $23, $28, $50, $FF, $23, $46, $83, $18, $28, $0E, $23, $48, $50, $FF
        .byte $23, $59, $83, $1B, $2B, $0F, $23, $67, $52, $FF, $23, $85, $82, $18, $28, $23
        .byte $87, $52, $FF, $23, $9A, $82, $1B, $2B, $23, $A6, $54, $FF, $23, $69, $83, $0C
        .byte $1C, $2C, $23, $76, $83, $0D, $1D, $2D, $23, $E3, $42, $50, $23, $EA, $44, $55
        .byte $23, $F1, $46, $55, $23, $F9, $46, $05, $FF, $3F, $00, $08, $16, $30, $0F, $0F
        .byte $16, $30, $27, $0F, $FF, $7F, $52, $01, $58, $8F, $7B, $03, $58, $7F, $52, $01
        .byte $A0, $8F, $7B, $03, $A0
; $80E5:
        lda $0707
        ora $0561
        ora $0706
        bne b813f
        ldx #$0F
b80f2:
        lda $80D5,x
        sta $0250,x
        dex
        bpl b80f2
        lda $12
        and #$04
        bne b8109
        lda #$41
        sta $0252
        sta $025A
b8109:
        lda #$58
        sec
        sbc $072C
        sta $0253
        sta $0257
        lda #$01
        sbc $072A
        beq b8124
        lda #$F8
        sta $0250
        sta $0254
b8124:
        lda #$A0
        sec
        sbc $072C
        sta $025B
        sta $025F
        lda #$01
        sbc $072A
        beq b813f
        lda #$F8
        sta $0258
        sta $025C
b813f:
        rts
; --- Hand asm: bank0 $8140 routines ($8140-$8228).
        lda #$05
        sta $0725
        inc $073D
        rts
; $8149:
        lda #$0F
        jsr $BF9D
        lda #$10
        jsr $BFB1
        jsr $E01B
        lda #$FC
        sta $81
        lda #$04
        sta $0562
        lda $74
        sec
        sbc #$08
        sta $76
        lda $73
        sec
        sbc #$0B
        sta $75
        jsr $DF01
        lda $73
        sec
        sbc #$07
        jsr $DF3F
        asl a
        asl a
        asl a
        asl a
        sta $FC
        lda $76
        asl a
        asl a
        asl a
        asl a
        sta $FD
        tya
        asl a
        and #$02
        sta $0747
        lda #$00
        sta $7D
        sta $7E
        sta $074C
        sta $70
        sta $80
        sta $0768
        lda #$17
        sta $71
        lda #$0A
        sta $0725
        inc $0726
        inc $0736
b81ac:
        rts
        .byte $01, $FF, $40, $00
; $81B1:
        jsr $8222
        jsr $81F6
        beq b81e5
        cmp #$F0
        bcs b81e5
b81bd:
        jsr $8728
        lda #$45
        sta $0201
        lda #$47
        sta $0205
        ldy $07A9
        lda $81AE,y
        sta $0202
        sta $0206
        cpy #$01
        bne b81e4
        lda #$47
        sta $0201
        lda #$45
        sta $0205
b81e4:
        rts
b81e5:
        inc $0726
        lda #$06
        sta $0768
        lda #$06
        sta $0736
        sta $07AA
        rts
; $81F6:
        ldy $07A9
        sty $0562
        lda $81
        clc
        adc $81AC,y
        sta $81
b8204:
        rts
        .byte $80
        sei
        inc $80
        jsr $81F6
        jsr $81BD
        jsr $8222
        ldy $07A9
        ldx $8204,y
        cpx $80
        bne b8221
        lda #$05
        sta $0736
b8221:
        rts
; $8222:
        lda $12
        and #$0F
        bne b8221
        rts
; --- Hand asm: bank0 $8229 tables + $8284 tile spawn ($8229-$8331).
        .byte $58, $76, $98, $7A, $38, $74, $B8, $7C, $00, $05, $04, $06, $07, $08, $0A, $00
        .byte $01, $01, $00, $01, $00, $00, $00, $20, $18, $18, $20, $09, $03, $00, $0A, $0A
        .byte $18, $18, $30, $30, $00, $60, $B0, $D0, $00, $60, $D0, $F0, $00, $60, $C0, $E0
        .byte $00, $50, $BB, $F0, $00, $57, $D7, $F8, $00, $57, $D7, $FF, $01, $02, $01, $01
        .byte $01, $01, $01, $02, $02, $01, $02, $01, $01, $03, $01, $03, $4D, $4F, $51, $53
        .byte $49, $4B, $4B, $49, $81, $83, $85, $87, $02, $02, $03
; $8284:
        lda $0706
        bne b828f
        lda $73
        cmp #$3C
        bcc b8293
b828f:
        lda $26
        beq b8298
b8293:
        lda $0516
        bne b82af
b8298:
        lda $73
        sta $01
        lda $74
        sta $00
        jsr $DFEF
        lda $02
        ldy #$06
b82a7:
        cmp $8231,y
        beq b82b0
        dey
        bne b82a7
b82af:
        rts
b82b0:
        lda $26
        beq b82ba
        lda $823F,y
        sta $0516
b82ba:
        lda $051C
        and #$03
        sta $00
        sty $0B
        lda $8238,y
        asl a
        asl a
        ora #$03
        sta $09
        ldx #$07
        stx $80
        lda #$03
        sta $0A
        tya
        asl a
        asl a
        tay
        dey
b82d9:
        lda $051B
        cmp $824D,y
        bcs b82e4
        dey
        bne b82d9
b82e4:
        tya
        and #$03
        asl a
        asl a
        ora #$03
        sta $08
b82ed:
        lda $82,x
        beq b82f7
        dec $80
        dex
        bpl b82ed
        rts
b82f7:
        lda $00
        cmp $0A
        beq b8324
        ldy $09
        lda $8229,y
        and #$F0
        clc
        adc $7F
        sta $2A,x
        lda $8229,y
        asl a
        asl a
        asl a
        asl a
        clc
        adc $FD
        sta $4E,x
        ldy $0B
        lda $8246,y
        sta $050E,x
        ldy $08
        lda $8265,y
        sta $82,x
b8324:
        dec $08
        dec $09
        dec $0A
        bmi b8331
        dex
        stx $80
        bpl b82ed
b8331:
        rts
; --- Hand asm: bank0 $8332 slot updater ($8332-$841A).
        ldx #$07
        stx $80
b8336:
        lda $050E,x
        beq b833f
        lda $82,x
        bne b8342
b833f:
        jmp $840B
b8342:
        txa
        asl a
        asl a
        asl a
        asl a
        tay
        lda $2A,x
        clc
        adc $056D,x
        sta $2A,x
        sec
        sbc $7F
        sta $0280,y
        sta $0284,y
        lda $4E,x
        clc
        adc $0575,x
        sta $4E,x
        sec
        sbc $FD
        sta $0283,y
        clc
        adc #$08
        sta $0287,y
        txa
        pha
        lda $12
        and #$08
        lsr a
        lsr a
        sta $07
        lda $82,x
        tax
        dex
        lda $8281,x
        sta $0282,y
        sta $0286,y
        txa
        asl a
        asl a
        clc
        adc $07
        tax
        lda $8275,x
        sta $0281,y
        lda $8276,x
        sta $0285,y
        pla
        tax
        lda $07
        beq b83ab
        lda $82,x
        cmp #$02
        bne b83ab
        lda #$42
        sta $0282,y
        sta $0286,y
b83ab:
        lda $0280,y
        cmp #$64
        bcc b83fd
        cmp #$76
        bcs b83fd
        lda $0283,y
        cmp #$7A
        bcc b83fd
        cmp #$86
        bcs b83fd
        lda $70
        pha
        jsr $870F
        pla
        sta $70
        ldx $80
        bcs b83fd
        lda $0563
        cmp #$04
        bcc b83fd
        cmp #$0D
        beq b83fd
        ldy #$FF
        sty $0748
        iny
        sty $075A
        lda #$01
        ldy $82,x
        cpy #$03
        beq b83ee
        sty $075A
        lsr a
b83ee:
        sta $0759
        pla
        pla
        lda #$02
        sta $EE
        inc $07AC
        jmp $85D5
b83fd:
        lda $0280,y
        cmp #$F8
        bcs b840b
        lda $0283,y
        cmp #$F8
        bcc b8412
b840b:
        lda #$00
        sta $82,x
        sta $050E,x
b8412:
        dex
        stx $80
        bmi b841a
        jmp $8336
b841a:
        rts
; --- Hand asm: bank0 $841B velocity logic ($841B-$8527).
        lda $12
        and #$0F
        bne b8432
        ldx #$07
b8423:
        lda #$00
        sta $056D,x
        sta $0575,x
        lda $82,x
        bne b8435
b842f:
        dex
        bpl b8423
b8432:
        jmp $8332
b8435:
        lda $82,x
        cmp #$03
        bcs b8488
        lda $12
        cmp #$40
        bcc b8488
        lda #$70
        sbc $2A,x
        clc
        adc $7F
        clc
        adc #$10
        cmp #$20
        bcs b8464
        ldy #$01
        lda $4E,x
        sec
        sbc $FD
        cmp $0203
        bcc b845d
        ldy #$FF
b845d:
        tya
        sta $0575,x
        jmp $842F
b8464:
        lda $0203
        sec
        sbc $4E,x
        clc
        adc $FD
        clc
        adc #$10
        cmp #$20
        bcs b8488
        ldy #$01
        lda $2A,x
        sec
        sbc $7F
        cmp #$70
        bcc b8481
        ldy #$FF
b8481:
        tya
        sta $056D,x
        jmp $842F
b8488:
        ldy #$01
        lda $051B,x
        bpl b8491
        ldy #$FF
b8491:
        and #$04
        bne b84a1
        tya
        sta $056D,x
        clc
        adc $2A,x
        sta $2A,x
        jmp $842F
b84a1:
        tya
        sta $0575,x
        clc
        adc $4E,x
        sta $4E,x
        jmp $842F
        .byte $00, $01, $FF, $00, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $01, $00, $00
        .byte $00, $FF
; $84BF:
        ldy $0562
        lda $73
        clc
        adc $84B6,y
        sta $75
        sta $01
        lda $74
        clc
        adc $84AD,y
        sta $76
        jsr $8A0D
        lda $0568
        beq b84f2
        lda $0567
        bne b84f1
        lda $74
        sta $00
        lda $73
        sta $01
        jsr $DFF8
        lda #$00
        sta $0568
b84f1:
        rts
b84f2:
        lda $F5
        and #$80
        beq b8512
        lda $0563
        cmp #$0E
        beq b8503
        cmp #$06
        bne b8512
b8503:
        lda $078B
        beq b8512
        lda #$04
        sta $ED
        jsr $E024
        jmp $DFD2
b8512:
        lda $F5
        and #$40
        beq b8527
        lda $0789
        beq b8527
        lda #$08
        sta $EC
        sta $0567
        sta $0568
b8527:
        rts
; --- Hand asm: bank0 $8528 tables + $8558 encounter ($8528-$8600).
        .byte $3D, $07, $4D, $34, $34, $20, $40, $62, $36, $24, $59, $5B, $4B, $4C, $17, $3E
        .byte $0B, $39, $2E, $02, $08, $08, $3C, $15, $FF, $3A, $3C, $66, $49, $3C, $21, $63
        .byte $51, $FF, $FF, $3C, $3E, $2D, $04, $17, $03, $22, $3D, $FF, $43, $28, $28, $34
; $8558:
        lda #$00
        sta $07AC
        sta $07AD
        inc $0729
        jsr $8284
        jsr $841B
        jsr $8726
        lda $7D
        beq b8573
        jmp $86AF
b8573:
        jsr $84BF
        lda $70
        bne b857d
        jmp $8601
b857d:
        jsr $8A07
        ldx #$3D
b8582:
        lda $6A00,x
        and #$7F
        cmp $73
        bne b8594
        lda $6A3F,x
        and #$3F
        cmp $74
        beq b8599
b8594:
        dex
        bpl b8582
        .byte $30, $68
b8599:
        cpx #$29
        bne b85a9
        lda $0706
        cmp #$01
        beq b85a9
        lda $0787
        .byte $F0, $58
b85a9:
        stx $0748
        ldx #$01
b85ae:
        lda $74
        cmp $8528,x
        bne b85d2
        lda $73
        cmp $852A,x
        bne b85d2
        inx
        stx $07A9
        lda #$C0
        sta $EC
        asl a
        sta $81
        asl a
        sta $0729
        lda #$17
        sta $0736
        bne b85fb
b85d2:
        dex
        bpl b85ae
        ldy $0706
        beq b85eb
        lda $73
        cmp $8553,y
        bne b85eb
        lda $74
        cmp $8555,y
        bne b85eb
        sta $07AD
b85eb:
        lda #$00
        sta $0729
        inc $0726
        inc $0736
        lda #$06
        sta $0768
b85fb:
        lda #$00
        sta $074C
b8600:
        rts
; --- Hand asm: bank0 $8601 directional probe ($8601-$8725).
        lda $F7
        and #$0F
        beq b8600
        sta $70
        lsr a
        bcc b863a
        lda #$01
        sta $0562
        inc $74
        jsr $870F
        bcc b861b
        dec $74
        rts
b861b:
        lda $74
        adc #$07
        sta $76
        lda $73
        sec
        sbc #$0B
        sta $75
        jsr $DF01
        lda $77
        lsr a
        bcc b8637
        dec $75
        lda $75
        jsr $DF01
b8637:
        jmp $86AF
b863a:
        lsr a
        bcc b866b
        lda #$02
        sta $0562
        dec $74
        jsr $870F
        bcc b864c
        inc $74
        rts
b864c:
        lda $74
        sbc #$07
        sta $76
        lda $73
        sec
        sbc #$0B
        sta $75
        jsr $DF01
        lda $77
        lsr a
        bcc b8668
        dec $75
        lda $75
        jsr $DF01
b8668:
        jmp $86AF
b866b:
        lsr a
        bcc b8690
        lda #$04
        sta $0562
        inc $73
        jsr $870F
        bcc b867d
        dec $73
        rts
b867d:
        lda $74
        sbc #$07
        sta $76
        lda $73
        clc
        adc #$0B
        sta $75
        jsr $DF01
        jmp $86AF
b8690:
        lda #$08
        sta $0562
        dec $73
        jsr $870F
        bcc b869f
        inc $73
b869e:
        rts
b869f:
        lda $74
        sbc #$07
        sta $76
        lda $73
        sec
        sbc #$0B
        sta $75
        jsr $DF01
b86af:
        lda $0563
        cmp #$07
        bne b86bb
        lda $12
        lsr a
        bcc b869e
b86bb:
        dec $7D
        inc $26
        lda $0562
        and #$03
        beq b86d6
        dec $FD
        lsr a
        bcc b86cf
        inc $FD
        inc $FD
b86cf:
        lda $75
        sta $01
        jmp $88C7
b86d6:
        lda $0562
        lsr a
        lsr a
        lsr a
        bcc b86ee
        inc $FC
        inc $7F
        lda $FC
        cmp #$F0
        bne b8704
        lda #$00
        sta $FC
        beq b86fc
b86ee:
        dec $FC
        dec $7F
        lda $FC
        cmp #$FF
        bne b8704
        lda #$EF
        sta $FC
b86fc:
        lda $0747
        eor #$02
        sta $0747
b8704:
        lda $76
        sta $00
        lda $75
        sta $01
        jmp $88B3
b870f:
        jsr $8A07
        cmp #$0D
        bne b871b
        ldy $0788
        bne b871f
b871b:
        cmp #$0B
        bcs b8721
b871f:
        clc
        rts
b8721:
        lda #$00
        sta $70
        rts
; --- Hand asm: bank0 $8726 OAM init ($8726-$87A2).
        lda #$84
        sta $0203
        clc
        adc #$08
        sta $0207
        lda #$6D
        sta $0200
        sta $0204
        lda #$F5
        sta $0205
        lda #$40
        sta $0206
        lda $0562
        cmp #$04
        bcs b8763
        lsr a
        lda #$00
        ror a
        lsr a
        sta $0202
        ldx #$77
        lda $7D
        beq b875e
        and #$08
        bne b875e
        dex
        dex
b875e:
        stx $0201
        bpl b877c
b8763:
        ldx #$7B
        cmp #$04
        beq b876b
        dex
        dex
b876b:
        stx $0201
        ldx #$40
        lda $7D
        beq b8779
        and #$08
        bne b8779
        tax
b8779:
        stx $0202
b877c:
        ldx #$0E
        ldy #$00
        sty $00
b8782:
        lda $00
        sta $0208,y
        clc
        adc #$10
        sta $00
        lda #$FF
        sta $0209,y
        lda #$F8
        sta $020B,y
        lda #$01
        sta $020A,y
        iny
        iny
        iny
        iny
        dex
        bpl b8782
        rts
; --- Hand asm: bank0 $87A3 tables + $87F3 routine ($87A3-$88B2).
        .byte $5C, $5D, $5E, $5F, $F4, $F4, $F4, $F4, $60, $61, $62, $63, $5A, $5A, $5B, $5B
        .byte $6C, $6C, $6C, $6C, $6D, $6D, $6D, $6D, $68, $69, $6A, $6B, $6F, $6F, $6F, $6F
        .byte $70, $71, $FE, $FE, $FE, $FE, $FE, $FE, $6E, $6E, $6E, $6E, $64, $65, $66, $67
        .byte $6E, $6E, $6E, $6E, $6E, $6E, $6E, $6E, $56, $57, $58, $59, $40, $41, $42, $43
        .byte $02, $01, $02, $01, $03, $00, $00, $00, $01, $01, $01, $01, $03, $03, $01, $01
; $87F3:
        lda #$00
        sta $0E
        lda #$7C
        sta $0F
        ldy #$00
        sty $00
        beq b880a
b8801:
        ldx #$00
        stx $03
        ldy #$00
        jsr $8C30
b880a:
        ldx $00
        tya
        clc
        adc $0E
        sta $0E
        sta $6000,x
        lda $0F
        adc #$00
        sta $0F
        sta $6001,x
        inx
        inx
        stx $00
        txa
        lsr a
        cmp #$4B
        bne b8801
        lda #$00
        sta $7E
b882c:
        lda $76
        sta $00
        lda $75
        sta $01
        jsr $88B3
        lda #$02
        sta $00
        lda #$03
        sta $01
        jsr $D2EC
        lda #$00
        sta $0301
        lda #$FF
        sta $0302
        lda $7E
        cmp #$06
        bne b882c
        inc $75
        lda $75
        jsr $DF3F
        sta $00
        tya
        asl a
        asl a
        asl a
        asl a
        ora $00
        sta $77
        jsr $C1B6
        ldx #$00
        stx $7E
        dec $71
        bne b882c
        ldy #$07
b8871:
        stx $82,y
        dey
        bpl b8871
        inx
        stx $26
        lda #$08
        sta $0516
        jsr $8A07
        lda $07AA
        ora $07AD
        bne b889e
        lda $0706
        ora $0748
        beq b8895
        lda #$02
        sta $EB
b8895:
        ldx #$00
        stx $EA
        lda $05E9
        sta $EE
b889e:
        lda #$04
        ldy $07AA
        beq b88af
        ldx #$00
        stx $07AA
        stx $0726
        lda #$18
b88af:
        sta $0736
b88b2:
        rts
; --- Hand asm: bank0 $88B3 dispatch entry + $88C7 routine (debt decoded).
        .byte $AD, $7E, $00
        jsr $D385
        .byte $FE, $8B, $57, $8C, $57, $8C, $1A, $8A, $57, $8A, $79, $8A, $D1, $DF
; $88C7:
        lda $7D
        cmp #$0E
        bcs b88b2
        lda $7E
        jsr $D385
        inx
        dey
        pha
        .byte $89, $48, $89, $48, $89, $48, $89, $48, $89, $48, $89
        .byte $02, $8B, $3A, $8B, $6E, $8B, $D1, $DF
; $88E8:
        lda $0562
        lsr a
        bcs b88f0
        inc $7A
b88f0:
        ldx #$17
        lda #$0C
        ldy $0706
        cpy #$02
        bcs b8903
        ldy $76
        cpy #$0C
        bpl b8903
        lda #$0B
b8903:
        sta $04D0,x
        dex
        bpl b8903
        lda $79
        sta $7B
        lda $7A
        sta $7C
        lda $75
        sec
        sbc #$1E
        sta $0A
        lda $76
        cmp #$40
        bcs b8941
        ldx #$00
b8920:
        lda $0A
        cmp #$4B
        bcs b893a
        jsr $8C48
        lda #$FF
        sta $03
b892d:
        jsr $E001
        iny
        cmp $76
        bcc b892d
        lda $02
        sta $04D0,x
b893a:
        inc $0A
        inx
        cpx #$18
        bne b8920
b8941:
        inc $7E
        lda #$00
        sta $17
        rts
; $894B:
        lda $79
        sta $0302
        sta $0E
        lda $7A
        sta $0303
        sta $0F
        lda #$00
        sta $06
        lda $17
        sta $07
b895e:
        ldx $07
        lda $04D0,x
        asl a
        asl a
        tax
        lda $0562
        lsr a
        beq b8976
        lda $7E
        and #$04
        bne b897e
        inx
        inx
        bne b897e
b8976:
        lda $7E
        and #$04
        beq b897e
        inx
        inx
b897e:
        ldy $06
        lda $87A3,x
        sta $0305,y
        inc $06
        inx
        txa
        and #$01
        bne b897e
        inc $07
        lda $07
        cmp #$18
        bne b89c8
        lda $06
        ora #$80
        sta $0304
        lda #$FF
        sta $0306,y
        lda $7E
        and #$04
        bne b89ae
        sta $17
        lda #$04
        bne b89b0
b89ae:
        lda #$07
b89b0:
        sta $7E
        lda $0562
        lsr a
        beq b89bd
        dec $7C
        jmp $89BF
b89bd:
        inc $7C
b89bf:
        lda $7B
        sta $79
        lda $7C
        sta $7A
        rts
b89c8:
        lda $0F
        clc
        adc #$40
        sta $0F
        lda $0E
        adc #$00
        sta $0E
        and #$03
        cmp #$03
        bne b89e3
        lda $0F
        and #$F0
        cmp #$C0
        bcs b89e6
b89e3:
        jmp $895E
b89e6:
        lda $06
        ora #$80
        sta $0304
        lda #$FF
        sta $0306,y
        lda $7A
        and #$1F
        sta $7A
        lda $79
        eor #$08
        and #$F8
        sta $79
        lda $07
        sta $17
        inc $7E
        rts
; --- Hand asm: bank0 $8A07 routines ($8A07-$8B38).
        lda $73
        sta $01
        lda $74
        sta $00
        jsr $DFEF
        lda $02
        sta $0563
        rts
        .byte $01, $FF
; $8A1A:
        lda $0562
        and #$04
        beq b8a31
        lda $77
        and #$0F
        cmp #$0E
        beq b8a31
        lsr a
        bcs b8a36
b8a2c:
        lda #$06
        sta $7E
        rts
b8a31:
        lda $77
        lsr a
        bcs b8a2c
b8a36:
        jsr $8A4B
        lda $0562
        and #$04
        lsr a
        lsr a
        tay
        lda $75
        adc $8A18,y
        sta $01
        jmp $8BFE
; $8A4B:
        ldy #$5F
b8a4d:
        lda $0470,y
        sta $0410,y
        dey
        bpl b8a4d
        rts
; $8A57:
        lda $76
        and #$0F
        beq b8a76
        tax
        lda $76
        clc
        adc #$10
        and #$F0
        tay
b8a66:
        lda $0420,y
        sta $0410,y
        lda $0480,y
        sta $0470,y
        iny
        dex
        bne b8a66
b8a76:
        inc $7E
        rts
; $8A79:
        lda $77
        and #$10
        lsr a
        ora #$23
        sta $0302
        lda $77
        and #$0E
        asl a
        asl a
        ora #$C0
        sta $0303
        lda #$08
        sta $0304
        lda $76
        adc #$10
        and #$F0
        tay
        ldx #$00
        stx $0E
b8a9e:
        ldx $0E
        lda #$00
        sta $0305,x
        ldx $0410,y
        lda $87E3,x
        jsr $8BF5
        ldx $0411,y
        lda $87E3,x
        jsr $8BF3
        ldx $0470,y
        lda $87E3,x
        jsr $8BF1
        ldx $0471,y
        lda $87E3,x
        jsr $8BEF
        lda $0562
        and #$04
        beq b8af0
        lda $77
        and #$0F
        cmp #$0E
        beq b8af0
        lda #$00
        sta $00
        lda $0305,x
        asl a
        rol $00
        asl a
        rol $00
        asl a
        rol $00
        asl a
        rol $00
        ora $00
        sta $0305,x
b8af0:
        iny
        iny
        inc $0E
        lda $0E
        cmp #$08
        bcc b8a9e
        lda #$FF
        sta $030D
        inc $7E
        rts
; $8B02:
        lda $76
        pha
        and #$01
        eor #$01
        tay
        iny
        cpy $0562
        bne b8b2e
        cpy #$02
        beq b8b18
        dec $76
        dec $76
b8b18:
        inc $76
b8b1a:
        ldx #$17
b8b1c:
        lda $04D0,x
        sta $04E8,x
        dex
        bpl b8b1c
        jsr $88E8
        pla
        sta $76
        rts
        .byte $0F, $F1
b8b2e:
        dey
        lda $76
        clc
        adc $8B2C,y
        sta $76
        jmp $8B1A
; --- Hand asm: bank0 $8B3A build loop ($8B3A-$8C47).
        lda #$0B
        sta $0B
        ldx #$00
        stx $72
b8b42:
        jsr $8B76
        lda $77
        and #$0F
        cmp #$0E
        beq b8b51
        inc $75
        inc $72
b8b51:
        inc $75
        inc $72
        lda $75
        jsr $DF3F
        sta $00
        tya
        asl a
        asl a
        asl a
        asl a
        ora $00
        sta $77
        lda $72
        cmp $0B
        bcc b8b42
        inc $7E
        rts
; $8B6E:
        lda #$18
        sta $0B
        ldx #$00
        beq b8b42
b8b76:
        stx $0E
        lda $77
        and #$10
        lsr a
        ora #$23
        sta $0302,x
        lda $77
        and #$0E
        asl a
        asl a
        ora #$C0
        sta $00
        lda $76
        lsr a
        and #$07
        ora $00
        sta $0303,x
        lda #$01
        sta $0304,x
        jsr $8BA8
        lda #$FF
        sta $0306,x
        inx
        inx
        inx
        inx
        rts
; $8BA8:
        lda #$00
        sta $0305,x
        .byte $AC, $72, $00
        ldx $04D0,y
        lda $87E3,x
        jsr $8BF5
        ldx $04E8,y
        lda $87E3,x
        jsr $8BF3
        iny
        ldx $04D0,y
        lda $87E3,x
        jsr $8BF1
        ldx $04E8,y
        lda $87E3,x
        jsr $8BEF
        lda $76
        lsr a
        bcs b8bee
        lda $0305,x
        pha
        lsr a
        lsr a
        and #$33
        sta $00
        pla
        asl a
        asl a
        and #$CC
        ora $00
        sta $0305,x
b8bee:
        rts
; $8BEF:
        asl a
        asl a
b8bf1:
        asl a
        asl a
b8bf3:
        asl a
        asl a
b8bf5:
        ldx $0E
        ora $0305,x
        sta $0305,x
        rts
; $8BFE:
        ldx #$3E
        lda #$0C
b8c02:
        sta $048B,x
        dex
        bpl b8c02
        ldx #$14
        ldy $0706
        cpy #$02
        bcs b8c13
        lda #$0B
b8c13:
        sta $0477,x
        dex
        bpl b8c13
        ldx #$00
        stx $03
        lda $00
        clc
        adc #$10
        sta $00
        lda $01
        sec
        sbc #$1E
        cmp #$4B
        bcs b8c45
        jsr $8C48
b8c30:
        jsr $E001
        cmp #$41
        bpl b8c45
        lda $02
b8c39:
        sta $0480,x
        inx
        cpx $03
        bne b8c39
        iny
        jmp $8C30
b8c45:
        inc $7E
        rts
; --- Hand asm: bank0 $8C48 routines ($8C48-$8D78).
        asl a
        tay
        lda $6000,y
        sta $0E
        lda $6001,y
        sta $0F
        ldy #$00
        rts
; $8C57:
        lda $79
        sta $0302
        lda $7A
        and #$E0
        sta $0303
        lda #$20
        sta $0304
        lda #$00
        sta $06
        lda $00
        clc
        adc #$10
        and #$F0
        sta $00
        jsr $8A57
b8c78:
        ldy $00
        cpy #$60
        bcc b8c83
        lda #$0C
        jmp $8C86
b8c83:
        lda $0470,y
b8c86:
        asl a
        asl a
        tax
        ldy $06
        lda #$01
        sta $08
        .byte $AD, $7E, $00
        cmp #$02
        beq b8c97
        inx
b8c97:
        lda $87A3,x
        sta $0305,y
        iny
        inx
        inx
        dec $08
        bpl b8c97
        sty $06
        inc $00
        lda $00
        and #$0F
        bne b8c78
        lda #$FF
        sta $0325
        lda $7A
        clc
        adc #$20
        sta $7A
        lda $79
        adc #$00
        sta $79
        and #$03
        cmp #$03
        bne b8cdc
        lda $7A
        and #$F0
        cmp #$C0
        bcc b8cdc
        lda $7A
        and #$1F
        sta $7A
        lda $79
        eor #$08
        and #$F8
        sta $79
b8cdc:
        rts
; $8CDD:
        asl $21C5
        ror a
        ldy #$03
b8ce3:
        lda $8CDD,y
        sta $0200,y
        dey
        bpl b8ce3
        lda #$06
        sta $0768
        ldy #$00
        tya
        sta $076F
b8cf7:
        sta $0300,y
        sta $0400,y
        dey
        bne b8cf7
        sta $0728
        sta $074B
        dey
        sty $0363
        sty $03A4
        sty $0302
        ldy $075C
        tya
        pha
        lda $6989,y
        sta $0732
        lda $6990,y
        sta $0733
        lda $6997,y
        sta $0734
        lda $699E,y
        sta $0735
        lda $69BA,y
        sta $071F
        sta $0720
        lda $69A5,y
        sta $072A
        and #$01
        sta $0746
        lda $69B3,y
        .byte $8D, $FD, $00
        lda $69AC,y
        sta $072C
        and #$10
        sta $0721
        lda #$00
        sta $0740
        jsr $99D4
        pla
        tay
        lda #$A5
        sta $051A
        inc $0727
        lda $075F
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        sta $EB
        lda #$00
        sta $075F
        jmp $C72D
; --- Hand asm: bank0 $8D7B tables + $8DC3 routine ($8D7B-$8E9B).
        .byte $40, $30, $30, $20, $20, $20, $20, $20, $60, $50, $40, $40, $28, $20, $18, $10
        .byte $8C, $8C, $78, $78, $64, $64, $64, $64, $A0, $A0, $78, $78, $50, $50, $50, $50
        .byte $F0, $A0, $78, $3C, $20, $20, $20, $20, $F0, $F0, $A0, $60, $50, $40, $30, $20
        .byte $F0, $E0, $C0, $A0, $60, $40, $30, $20, $F0, $F0, $F0, $F0, $F0, $F0, $C8, $80
        .byte $01, $02, $04, $08, $10, $20, $40, $80
; $8DC3:
        lda $074C
        ora $0524
        ora $DE
        bne b8e1f
        ldy $0749
        iny
        cpy $074A
        beq b8e1f
        lda $F5
        and #$20
        beq b8e1f
        ldy $0749
        lda $077B,y
        beq b8e1f
        tya
        asl a
        asl a
        asl a
        adc $0778
        tay
        lda $0773
        sec
        sbc $8D7A,y
        bcc b8e3b
b8df5:
        sta $0773
        ldy $0749
        lda $8DBB,y
        ora $076F
        sta $076F
        iny
        sty $074A
        lda $074F
        ora #$80
        sta $074F
        lda #$20
        cpy #$06
        bcc b8e18
        ora #$80
b8e18:
        sta $074B
        lda #$04
        sta $EC
b8e1f:
        lda #$00
        sta $D0
        jsr $9235
        ldy #$07
b8e28:
        tya
        pha
        lda $8DBB,y
        bit $076F
        beq b8e35
        jsr $8E44
b8e35:
        pla
        tay
        dey
        bpl b8e28
        rts
b8e3b:
        cmp #$FF
        bne b8e1f
        lda #$00
        jmp $8DF5
; $8E44:
        tya
        jsr $D385
        sta $588E
        stx $8E5D
        ldy $91
        sbc ($97),y
        stx $8E,y
        .byte $73
        stx $91E6
        lda #$01
        sta $D0
        rts
; $8E5D:
        lda $076F
        and #$FB
        sta $076F
        lda $070D
        clc
        adc #$30
        bcc b8e6f
        lda #$FF
b8e6f:
        sta $070D
        rts
; $8E73:
        lda $0707
        beq b8e8a
        cmp #$03
        bcs b8e8a
        lda $0561
        cmp #$14
        bne b8e95
        lda #$01
        sta $DE
        jmp $8ED8
b8e8a:
        jmp $91AF
; $8E8D:
        lda #$16
        sta $69DE
        sta $070F
b8e95:
        rts
; $8E96:
        lda #$01
        sta $0710
        rts
; --- Hand asm: bank0 $8E9C data + $8ED8 routine ($8E9C-$8F57).
        .byte $F4, $F4, $30, $31, $30, $31, $30, $31, $F4, $F4, $F4, $30, $31, $30, $49, $4A
        .byte $31, $30, $31, $F4, $30, $31, $30, $31, $FF, $FF, $30, $31, $30, $31, $23, $F5
        .byte $43, $5F, $23, $ED, $43, $FF, $23, $E5, $43, $FF, $23, $DD, $43, $FF, $23, $D5
        .byte $43, $FF, $23, $CD, $43, $FF, $9C, $8E, $A6, $8E, $B0, $8E
; $8ED8:
        lda $0763
        cmp #$10
        bne b8ee4
        lda #$00
        sta $DE
        rts
b8ee4:
        cmp #$0F
        bne b8eeb
        jsr $8F84
b8eeb:
        lda $049F
        bne b8ef7
        lda #$10
        sta $EC
        sta $049F
b8ef7:
        lda #$54
        sta $60BD
        lda $12
        and #$0F
        bne b8f57
        lda #$23
        sta $00
        lda #$36
        sta $01
        ldx #$00
        lda $0763
b8f0f:
        pha
        cmp #$03
        bpl b8f26
        asl a
        tay
        lda $8ED2,y
        sta $02
        lda $8ED3,y
        sta $03
        jsr $8F58
        inx
        inx
        inx
b8f26:
        lda $01
        sec
        sbc #$20
        sta $01
        bcs b8f31
        dec $00
b8f31:
        pla
        sec
        sbc #$01
        bpl b8f0f
        lda $0764
        bne b8f4f
        ldx #$00
b8f3e:
        lda $8EBA,x
        sta $0363,x
        inx
        cpx #$18
        bne b8f3e
        inc $0764
        dec $0763
b8f4f:
        lda #$FF
        sta $0363,x
        inc $0763
b8f57:
        rts
; --- Hand asm: bank0 $8F58 routines ($8F58-$9039).
        lda #$01
        sta $0725
        lda $00
        sta $0363,x
        lda $01
        sta $0364,x
        lda #$0A
        sta $0365,x
        ldy #$00
b8f6e:
        lda ($02),y
        sta $0366,x
        inx
        iny
        cpy #$0A
        bne b8f6e
        rts
        .byte $E1, $DF, $E0, $DF, $DE, $E2, $E2, $D6, $E2, $E2
; $8F84:
        lda #$00
        sta $0E
        lda #$60
        sta $0F
        lda #$3B
        sta $02
        ldx #$04
b8f92:
        ldy $02
        lda $8F7A,x
b8f97:
        jsr $DF56
        cmp #$B0
        bcs b8fa4
        lda $8F7F,x
        jmp $8F97
b8fa4:
        inc $02
        dex
        bpl b8f92
        rts
        .byte $3F, $00, $04, $0F, $2C, $1C, $0C, $FF, $2C, $1C, $0C, $2C, $1C, $E6
; $8FB8:
        and #$E6
        and #$A5
        and #$E9
        php
        sta $2A
        lda #$78
        sta $CC
        lda #$80
        sta $CD
        lda #$0A
        sta $80
        sta $81
        lda $9F
        sta $A0
        lda #$30
        sta $91
        ldx #$00
        stx $C8
        stx $C9
        inx
        stx $11
        stx $0753
        jsr $EC02
        lda #$08
        sta $90
        ldx #$00
        stx $11
        jsr $EC02
        .byte $AD, $12, $00
        and #$01
        bne b9039
        ldx #$07
b8ffa:
        lda $8FAA,x
        sta $0302,x
        dex
        bpl b8ffa
        inc $0484
        ldy $0484
        cpy #$03
        bcc b9012
        ldy #$00
        sty $0484
b9012:
        lda $8FB2,y
        sta $0306
        lda $8FB3,y
        sta $0307
        lda $8FB4,y
        sta $0308
        lda $29
        cmp #$E8
        bcc b9039
        inc $0726
        lda #$08
        ldy $0707
        beq b9036
        lda #$10
b9036:
        sta $0736
b9039:
        rts
; --- Hand asm: bank0 $903A data + $9045 routines ($903A-$918F).
        lda $B5
        jsr $D385
        .byte $47, $90, $BF, $92, $8E, $91
; $9045:
        php
        cld
        lda #$03
        sta $80
        lsr a
        sta $19
        sta $17
        lsr a
        sta $0753
        sta $057D
        ldx #$07
b9059:
        sta $87,x
        dex
        bpl b9059
        ldy $075C
        cpy #$04
        bcs b9079
        ldy $0701
        lda $072C
        adc $9045,y
        sta $4D
        lda $072A
        adc #$00
        ldx #$08
        bne b9081
b9079:
        lda $05D3,y
        sta $4D
        lda $05CC,y
b9081:
        sta $3B
        inx
        stx $0503
        ldy $0701
        iny
        sty $5F
        sty $9F
        lda $0704
        bne b9097
        jsr $E030
b9097:
        jsr $90ED
        ldy $D1
        dey
        bne b90ab
        lda $3B
        and #$02
        tay
        sty $69C2
        iny
        sty $69C5
b90ab:
        lda #$00
        sta $0704
        sta $0705
        sta $C8
        sta $0741
        sta $0742
        sta $0400
        sta $70
        sta $0710
        sta $070F
        ldy $070E
        beq b90d7
        sta $29
        sta $0503
        sta $070E
        lda #$50
        sta $4D
b90d7:
        inc $B5
        lda #$2A
        sta $69DE
        lda $075F
        cmp #$04
        bne b90ea
        lda #$02
        sta $EE
        rts
b90ea:
        sta $EB
        rts
; $90ED:
        lda $0759
        bne b912f
        lda $0757
        beq b90fa
        jsr $9150
b90fa:
        lda $0758
        beq b912e
        lsr a
        lsr a
        lsr a
        lsr a
        sta $0D
        tax
        jsr $C2A6
        beq b912e
        lda $0D
        sta $3D
b9110:
        lda $0758
        asl a
        asl a
        asl a
        asl a
        sta $4F
        lda #$A0
        sta $2B
        lda #$02
b911e:
        sta $A2
        ldx #$FF
        stx $BD
        stx $C3
        inx
        stx $B0
        inx
        stx $1B
        stx $B7
b912e:
        rts
b912f:
        lda #$80
        sta $4F
        lda $29
        sbc #$2A
        sta $2B
        lda #$01
        sta $3D
        lsr a
        sta $82
        sta $B6
        sta $B8
        sta $B9
        sta $BA
        sta $BB
        sta $D1
        bpl b911e
        .byte $10, $C0
; $9150:
        ldy #$00
        sty $3C
        asl a
        asl a
        asl a
        rol $3C
        asl a
        rol $3C
        adc #$04
        sta $4E
        lda #$13
        sta $A1
        iny
        sty $1A
        sty $B6
        lda #$98
        sta $2A
        sta $BC
        ldy $0705
        beq b9188
        lda #$70
        sta $4D
        lda $0743
        lsr a
        lsr a
        lsr a
        tay
        lda $914E,y
        sta $2A
        adc #$08
        sta $29
b9188:
        lda #$00
        sta $0743
        rts
; --- Hand asm: bank0 $918E routines ($918E-$92A8).
        lda #$00
        .byte $8D, $14, $00
        lda $29
        cmp #$D0
        bcc b919c
        inc $0494
b919c:
        inc $29
        jsr $93AC
        jmp $EBF0
; $91A4:
        lda $29
        cmp #$20
        bcc b91ae
        lda #$08
        sta $13
b91ae:
        rts
; $91AF:
        lda $076F
        and #$BF
        sta $076F
        ldx #$05
b91b9:
        stx $10
        lda $B6,x
        beq b91e2
        ldy $A1,x
        lda $6DF9,y
        and #$10
        bne b91e2
        inx
        ldy #$01
        jsr $F27D
        ldx $10
        lda $C9
        bne b91e2
        sta $71,x
        sta $057E,x
        sta $0504,x
        sta $C2,x
        lda #$04
        sta $A1,x
b91e2:
        dex
        bpl b91b9
        rts
; $91E3:
        lda $076F
        and #$7F
        sta $076F
        lda #$00
        beq b91f4
        lda #$0A
b91f4:
        sta $D9
        lda $10
        pha
        ldx #$05
b91fb:
        stx $10
        lda #$00
        sta $87,x
        lda $B6,x
        beq b922d
        cmp #$01
        bne b922d
        inx
        ldy #$01
        jsr $F27D
        ldx $10
        ldy $D9
        bne b922a
        lda $C9
        and #$88
        bne b922d
        ldy $A1,x
        lda $6E41,y
        ldy #$09
        and #$A0
        bmi b922d
        beq b922a
        ldy #$01
b922a:
        jsr $E726
b922d:
        dex
        bpl b91fb
        pla
        sta $10
        tax
        rts
; $9236:
        lda $0751
        sta $69CC
        lda $074B
        asl a
        bne b9245
        sta $074B
b9244:
        rts
b9245:
        ldx $0301
        cpx #$19
        bcs b9244
        dec $074B
        lda #$3F
        sta $0302,x
        lda #$10
        sta $0303,x
        lda #$04
        sta $0304,x
        ldy #$04
        lda $07AF
        and #$38
        cmp #$08
        bne b9272
        lda $0707
        ora $0785
        bne b9272
        iny
b9272:
        lda $074B
        and #$7F
        beq b927c
        and #$03
        tay
b927c:
        lda $69CE,y
        sta $0306,x
        lda $69D4,y
        sta $0307,x
        lda $69DA,y
        sta $0308,x
        lda $074B
        asl a
        bcs b9296
        ldy #$04
b9296:
        lda $69C8,y
        sta $0305,x
        lda #$FF
        sta $0309,x
        txa
        clc
        adc #$07
        sta $0301
        rts
; --- Hand asm: bank0 $92A9 tables + $92BF routine ($92A9-$9340).
        .byte $F0, $10, $18, $E8, $FF, $00, $18, $E8, $FF, $00, $18, $E8, $00, $00, $FF, $18
        .byte $18, $18, $FF, $E8, $E8, $E8
; $92BF:
        ldx #$00
        .byte $8E, $14, $00
        lda $070E
        beq b92e9
        inc $070E
        lda $070E
        cmp #$38
        bcs b92e1
        inc $29
        lda #$20
        sta $0752
        lda #$06
        sta $80
        jmp $EBF0
b92e1:
        inc $075B
        lda #$16
        jmp $E187
b92e9:
        lda $DE
        bne b9340
        lda $0752
        ora $0753
        sta $0753
        .byte $AD, $13, $00
        .byte $F0, $46
        lda #$00
        sta $70
        lda #$02
        sta $EF
        lda $F7
        and #$0C
        sta $0743
        lda $F7
        and #$0F
        beq b9340
        tay
        and $05E7
        bne b9340
        lda $F7
        and #$03
        beq b931e
        sta $5F
b931e:
        lda $92AA,y
        sta $70
        lda $92B4,y
        sta $057D
        jsr $E070
        lda $A7
        ldy $29
        cpy #$18
        bcs b9336
        ora #$08
b9336:
        and $F7
        bne b9340
        jsr $9610
        jmp $D20A
b9340:
        rts
; --- Hand asm: bank0 $9341 routines ($9341-$949D).
        lda $049C
        beq b936b
        dec $049C
        lda $07FB
        beq b936b
        lda $29
        clc
        adc #$08
        and #$F0
        sta $29
        ldy #$0C
        lda $0707
        beq b9364
        iny
        cmp #$03
        bcc b9364
        iny
b9364:
        sty $80
        lda #$02
        sta $9F
        rts
b936b:
        lda $050C
        beq b9379
        jsr $94C5
        jsr $93A3
        jmp $938A
b9379:
        lda $0503
        bne b9381
        jsr $959C
b9381:
        jsr $93BC
        jsr $94C5
        jsr $9483
b938a:
        ldy #$02
        lda $70
        beq b9395
        bmi b9393
        dey
b9393:
        sty $5F
b9395:
        jsr $E070
        lda $A7
        and #$03
        beq b93a2
        lda #$00
        sta $70
b93a2:
        rts
; $93A3:
        lda $A7
        and #$03
        bne b93ac
        jsr $943A
b93ac:
        lda #$0A
        sta $80
b93b0:
        rts
        .byte $01, $FF, $18, $E8, $08, $F8, $08, $07, $05, $04, $03
; $93BC:
        lda $0503
        beq b93cd
        ldy $0701
        lda $93B5,y
        asl a
        sta $70
        jmp $943A
b93cd:
        lda $0502
        bne b93dc
        lda $0400
        beq b93dc
        lda $0479
        beq b93b0
b93dc:
        lda $17
        beq b93e6
        ldy $0742
        dey
        bpl b93fd
b93e6:
        lda $0479
        bne b942b
        ldy $5F
        dey
        lda $70
        beq b93fa
        sec
        sbc $93B1,y
        sta $70
b93f8:
        bne b93fa
b93fa:
        jmp $9419
b93fd:
        lda $70
        cmp $93B3,y
        beq b9419
        clc
        adc $93B1,y
        iny
        cpy $5F
        beq b9417
        dey
        cmp $93B3,y
        beq b9417
        clc
        adc $93B1,y
b9417:
        sta $70
b9419:
        lda $17
        bne b942b
        jsr $942B
        lda $A7
        and #$04
        beq b942a
        lda #$06
        sta $80
b942a:
        rts
; $942B:
b942b:
        lda $A7
        and #$03
        beq b943a
        lda $0742
        beq b9438
        lda #$05
b9438:
        bpl b943f
b943a:
        jsr $9610
        lda $70
b943f:
        ldy $0479
        bne b9468
        cmp #$00
        beq b946c
        bpl b944f
        eor #$FF
        clc
        adc #$01
b944f:
        lsr a
        lsr a
        lsr a
        tay
        ldx $0501
        bne b9468
        lda $93B7,y
        sta $0501
        inc $AE
        lda $AE
        cmp #$03
        bcc b9468
        stx $AE
b9468:
        lda $AE
        bpl b949b
b946c:
        lda #$03
        bne b949b
        .byte $FB, $FB, $FC, $FC, $80, $00, $F0, $80, $06, $06
        .byte $20, $04, $05, $03, $04, $07, $06, $01, $03
; $9483:
        ldy $0400
        .byte $F0, $3A
        dey
        ldx $0495
        lda $050A
        .byte $F0, $0D
        dex
        bpl b9498
        iny
        iny
        iny
        iny
b9498:
        lda $947B,y
b949b:
        sta $80
        rts
; --- Hand asm: bank0 $949E routines ($949E-$959B).
        tya
        cmp $9481,x
        beq b94b6
        lda $9478,y
        sta $050A
        inc $0400
        iny
        cpy $0495
        bne b94c2
        jmp $960B
b94b6:
        lda #$00
        sta $0400
        lda $0479
        bne b94c2
        sta $70
b94c2:
        rts
        .byte $00, $0E
; $94C5:
        lda $0754
        bne b94c2
        lda $A7
        and #$04
        bne b94da
        lda $0479
        bne b952d
        inc $0479
        bne b952d
b94da:
        lda $0479
        beq b94f8
        ldy $057D
        bmi b952d
        cpy #$05
        bcc b94ed
        lda #$08
        sta $0497
b94ed:
        lda #$00
        sta $0479
        sta $057D
        sta $0400
b94f8:
        lda $29
        and #$F0
        sta $29
        lda $0741
        and #$80
        beq b94c2
        ldy #$00
        sty $0400
        sty $0497
        lda $70
        adc #$13
        cmp #$26
        bcc b9516
        iny
b9516:
        lda $D0
        bne b951c
        iny
        iny
b951c:
        lda $9470,y
        sta $057D
        lda $9474,y
        sta $03E6
        lda #$02
        sta $0479
b952d:
        ldy #$48
        lda $F7
        and #$80
        beq b953c
        lda $057D
        bpl b953c
        ldy #$30
b953c:
        sty $00
        lda #$05
        sta $02
        ldx #$00
        lda $057D
        bpl b9569
        lda $A7
        and #$08
        beq b9569
        ldy $057D
        iny
        bpl b955e
        ldy #$FF
        sty $057D
        iny
        sty $03E6
b955e:
        lda $29
        pha
        jsr $D19B
        pla
        sta $29
        bne b956c
b9569:
        jsr $D19B
b956c:
        ldy $0479
        dey
        beq b958c
        ldy #$06
        lda $0796
        and #$04
        beq b9582
        lda $F7
        and #$08
        beq b9582
        tay
b9582:
        tya
        ldy $057D
        bmi b958a
        lda #$02
b958a:
        sta $80
b958c:
        lda $0796
        and #$10
        beq b959b
        lda $17
        bne b959b
        lda #$09
        sta $80
b959b:
        rts
; --- Hand asm: bank0 $959C routine ($959C-$960F).
        lda $F7
        and #$87
        beq b95b5
        ldy $0400
        cpy #$04
        bne b95b5
        ldy #$00
        sty $0400
        lda $0479
        bne b95b5
        sta $70
b95b5:
        lda $F7
        and #$0C
        sta $0743
        ldy #$00
        and #$04
        bne b95c3
        iny
b95c3:
        .byte $8C, $17, $00
        lda $F7
        and #$03
        sta $0742
        beq b95d1
        sta $9F
b95d1:
        lda $F5
        and #$C0
        sta $0741
        and #$40
        beq b960f
        lda $9F
        sta $044A
        lda $0479
        bne b95ed
        lda $0502
        bne b95ed
        sta $70
b95ed:
        ldy #$01
        lda $0400
        beq b95fc
        cmp #$04
        bne b960f
        jsr $960B
        iny
b95fc:
        sty $0400
        lda #$06
        sta $050A
        lda $17
        sta $0495
        bne b960f
b960b:
        lda #$20
        sta $ED
b960f:
        rts
; --- Hand asm: bank0 $9610 routine + $962E data ($9610-$9677).
        lda $0752
        beq b9626
        lda $12
        lsr a
        bcc b962d
        and #$03
        bne b9626
        ldy $70
        beq b9626
b9622:
        lda #$20
b9624:
        sta $EE
b9626:
        ldx #$00
        jsr $D1CE
        sta $14
b962d:
        rts
; $962E-$9677 data tables only (lda $962E,x/$9641,x + lda/sbc $9658/$9670 readers; no code entry - xref/PC-watch negative)
        .byte $20, $4A, $01, $D1, $20, $62, $0B, $D1, $F4, $F9, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $FF, $20, $52, $01, $D1, $20, $6E, $10, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $D0, $D0, $D0, $D0, $CE, $D0, $D0, $D0, $FF, $00, $01, $03, $07, $0B
        .byte $13, $1F, $23, $00, $01, $02, $04, $08, $0D, $17, $23, $00, $00, $01, $03, $05
        .byte $09, $0F, $23, $C8, $F4, $E8, $D0, $B8, $88, $40
; --- Hand asm: bank0 $9678 fragment ($9678-$971E).
; DEBT: $9678-$968C head kept as data (overlaps proven $968D entry at $AD byte;
; no coherent linear decode from $9678 - see Q5 proposal evidence in STATUS).
        .byte $28, $64, $2C, $BC, $B0, $98, $AC, $70, $28, $32, $96, $90, $20, $DC, $C4, $A0
        .byte $28, $70, $6E, $20, $68
b968d:  lda $0776
        sec
        sbc $0771
        lda $0775
        sbc $0770
        bcc b96a1
        lda #$01
        sta $074C
b96a1:  ldy $0301
        cpy #$08
        bcs b971c
b96a8:  ldx #$00
        lda $0750
        bit $074F
        .byte $F0, $6D              ; beq $971F
        bit $0750
        .byte $10, $6C              ; bpl $9723
b96b7:  asl $074F
        lsr $074F
        lda $962E,x
        sta $0302,y
        iny
        inx
        cpx #$13
        bcc b96b7
        tya
        pha
        ldy $0301
        lda $0777
        clc
        adc #$D0
        sta $0309,y
        lda $0778
        clc
        adc #$D0
        sta $0305,y
        lda $0783
        tax
        clc
        adc $0301
        tay
        dey
        lda #$97
b96ec:  sta $030C,y
        dey
        dex
        bne b96ec
        iny
        lda $0773
        sta $0564
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        sta $00
        dec $00
        bmi b970e
        lda #$C6
        sta $030C,y
        iny
        jmp $9701
b970e:  lda $0750
        eor #$C0
        sta $0750
        pla
        tay
        dey
        sty $0301
b971c:  jmp $97BB
; --- Hand asm: bank0 $971F routines ($971F-$97F0).
        .byte $30, $96, $50, $F9
; $9723:
        lda $074F
        and #$BF
        sta $074F
        ldy $0301
b972e:
        lda $9641,x
        sta $0302,y
        iny
        inx
        cpx #$18
        bcc b972e
        tya
        pha
        ldy $0301
        lda $0779
        clc
        adc #$D0
        sta $0305,y
        lda $0775
        sta $00
        lda $0776
        jsr $A5A4
        pha
        tya
        ldy $0301
        sta $0313,y
        lda $00
        sta $0312,y
        lda $01
        sta $0311,y
        pla
        sta $0314,y
        lda $0770
        sta $00
        lda $0771
        jsr $A5A4
        tya
        ldy $0301
        sta $0318,y
        lda $00
        sta $0317,y
        lda $01
        sta $0316,y
        ldy $0301
        lda $0784
        tax
        clc
        adc $0301
        tay
        dey
        lda #$C8
b9794:
        sta $0309,y
        dey
        dex
        bne b9794
        iny
        lda $0774
        sta $0565
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        sta $00
b97a9:
        dec $00
        bmi b97b6
        lda #$C7
        sta $0309,y
        iny
        jmp $97A9
b97b6:
        jmp $970E
; $97B9:
        sed
        .byte $02
        ldx #$01
        lda $97B9
        sta $00
        lda $97BA
        sta $01
b97c7:
        txa
        pha
        asl a
        asl a
        tay
        txa
        and #$01
        tax
        lda #$0F
        sta ($00),y
        iny
        lda $9689,x
        sta ($00),y
        iny
        lda #$21
        sta ($00),y
        iny
        lda $0564,x
        lsr a
        lsr a
        clc
        adc $968B,x
        sta ($00),y
        pla
        tax
        dex
        bpl b97c7
        rts
; --- Hand asm: bank0 $97F1 routines ($97F1-$9907).
        ldx #$01
        lda $0777
        cmp #$04
        bcs b97fc
b97fa:
        ldx #$00
b97fc:
        ldy $0400
        dey
        cpy $0495
        bne b9813
        lda $050A
        cmp #$05
        bne b9813
b980c:
        lda $8D,x
        beq b981b
        dex
        bpl b980c
b9813:
        clc
        rts
        .byte $0D, $04, $09, $FF, $20, $E0
b981b:
        inc $8D,x
        lda $4D
        adc #$0C
        sta $5A,x
        lda $3B
        adc #$00
        sta $48,x
        lda $29
        .byte $AC, $17, $00
        adc $9815,y
        sta $36,x
        lda #$01
        sta $26,x
        lsr a
        sta $05CA,x
        ldy $9F
        sty $6D,x
        lda $9818,y
        sta $7D,x
        rts
; $9845:
        sec
        rti
; $9847:
        lda $076F
        and #$10
        bne b9878
        lda $0784
        asl a
        asl a
        asl a
        asl a
        asl a
        sec
        sbc #$01
        cmp $0774
        bne b9878
        jsr $97FA
        bcc b9878
        lda $29
        ldy $0495
        adc $9817,y
        sta $36,x
        lda #$D2
        sta $05CA
        lda $EF
        ora #$08
        sta $EF
b9878:
        ldx #$00
        lda $0777
        cmp #$04
        bcc b9882
        inx
b9882:
        jsr $9888
        dex
        bmi b98bf
b9888:
        stx $10
        lda $9845,x
        sta $9D,x
        lda $8D,x
        beq b98bf
        .byte $30, $73
        lda $05CA,x
        beq b98a3
        inc $05CA,x
        cmp #$F2
        beq b98bd
        bne b98a6
b98a3:
        jsr $9901
b98a6:
        txa
        clc
        adc #$0D
        tax
        jsr $D1CE
        ldy #$03
        jsr $F27D
        ldx $10
        lda $CB
        and #$FC
        beq b98c0
        lda #$00
b98bd:
        sta $8D,x
b98bf:
        rts
; $98C0:
b98c0:
        ldy $9D,x
        lda $36,x
        sta $0200,y
        lda $6D,x
        lsr a
        lda #$00
        ror a
        ror a
        sta $00
        lda $12
        asl a
        asl a
        asl a
        asl a
        asl a
        and #$80
        ora $00
        ora #$01
        sta $0202,y
        lda #$84
        sta $0201,y
        lda $05CA,x
        beq b98fb
        lda #$32
        sta $0201,y
        lda $12
        and #$03
        ora $0202,y
        and #$7F
        sta $0202,y
b98fb:
        lda $CF
        sta $0203,y
        rts
; $9901:
        lda $ED
        ora #$40
        sta $ED
        rts
; --- Hand asm: bank0 $9908 routines ($9908-$99E5).
        jsr $98A6
        ldy $9D,x
        lda $8D,x
        jsr $D55E
        lda $36,x
        sta $0200,y
        lda $5A,x
        sbc $072C
        sta $0203,y
        inc $8D,x
        inc $8D,x
        rts
b9924:
        rts
; $9925:
        ldy $D1
        beq b9924
        lda $0728
        bne b9924
        sta $05C9
        .byte $AD, $14, $00
        sta $00
        ldx $5F
        lda $072A
        cmp $69C1,y
        bmi b9949
        bne b9955
        lda $072C
        cmp #$04
        bcs b9955
b9949:
        dex
        bne b9971
        lda $CC
        clc
        adc #$20
        cmp #$90
        bcc b9971
b9955:
        lda $072C
        clc
        adc #$02
        lda $072A
        adc #$00
        cmp $69C4,y
        bne b9977
        dex
        beq b9971
        lda $CC
        sec
        sbc #$20
        cmp #$51
        bcc b9977
b9971:
        inc $05C9
        jmp $99D4
b9977:
        ldy $00
        tya
        beq b99e5
        clc
        adc $0721
        sta $0721
        ldx #$01
        stx $071F
        dex
        tya
        pha
        bpl b9991
        dex
        inc $071F
b9991:
        stx $00
        ldy $071F
        cpy $0720
        beq b99bd
        lda $0721
        bmi b99a4
        cmp #$20
        bcc b99bd
b99a4:
        sty $0720
        lda $0740
        cmp #$06
        bcs b99b8
        cmp #$02
        bcs b99b5
        jsr $9A30
b99b5:
        jsr $9A30
b99b8:
        lda #$00
        sta $0740
b99bd:
        pla
        clc
        adc $072C
        sta $072C
        sta $FD
        lda $072A
        adc $00
        sta $072A
        and #$01
        sta $0746
b99d4:
        lda $072C
        clc
        adc #$FF
        sta $072D
        lda $072A
        adc #$00
        sta $072B
b99e5:
        rts
; --- Hand asm: bank0 $99E6 routines ($99E6-$9A76).
        lda $0740
        bne b9a04
        lda $0721
        bmi b99f9
        cmp #$20
        bcc b99e5
        sbc #$20
        jmp $99FC
b99f9:
        clc
        adc #$20
b99fc:
        sta $0721
        lda #$00
        sta $03A3
b9a04:
        dec $0740
        bpl b9a18
        lda #$08
        sta $0740
        lda #$00
        ldx #$07
b9a12:
        sta $0471,x
        dex
        bne b9a12
b9a18:
        lda $0740
        jsr $D385
        .byte $13, $9B, $30, $9A
        clv
        txs
        clv
        txs
        .byte $77
        txs
        .byte $30, $9A
        clv
        txs
        clv
        txs
        .byte $77
        txs
; $9A30:
        lda $0720
        ldx #$01
        lsr a
        bcc b9a5a
b9a38:
        ldy $0734,x
        iny
        tya
        and #$0F
        sta $0734,x
        bne b9a56
        inc $0732,x
        lda $0732,x
        cmp $071B
        bcc b9a56
        beq b9a56
        lda #$00
        sta $0732,x
b9a56:
        dex
        bpl b9a38
        rts
; $9A5A:
b9a5a:
        ldy $0734,x
        dey
        tya
        and #$0F
        sta $0734,x
        cmp #$0F
        bne b9a73
        dec $0732,x
        bpl b9a73
        lda $071B
        sta $0732,x
b9a73:
        dex
        bpl b9a5a
        rts
; --- Hand asm: bank0 $9A77 routines ($9A77-$9B59).
        lda $0720
        lsr a
        ldx $0734
        lda $0732
        bcc b9a89
        ldx $0735
        lda $0733
b9a89:
        jsr $9AA8
        txa
        tay
        ldx #$00
b9a90:
        lda ($0E),y
        sta $0464,x
        tya
        clc
        adc #$10
        tay
        inx
        cpx #$0D
        bne b9a90
        rts
        .byte $00, $D0, $A0, $70, $60, $60, $61, $62
; $9AA8:
        and #$03
        tay
        lda $9AA0,y
        sta $0E
        lda $9AA4,y
        sta $0F
        rts
; $9AB6:
        jsr $AD24
        jsr $2907
        ora ($A8,x)
        lda $0734,y
        and #$01
        sta $05
        lda $0732,y
        and #$01
        tax
        lda $9AB6,x
        sta $071D
        lda $0740
        and #$01
        eor #$01
        lsr a
        lda $0734,y
        rol a
        adc #$80
        sta $071E
        ldy $03A3
        sty $00
        lda $071E
        sta $03A5,y
        lda $071D
        sta $03A4,y
        lda #$9A
        sta $03A6,y
        lda #$00
        sta $04
        tax
        jsr $FED0
        ldy $00
        iny
        iny
        iny
b9b05:
        lda #$FF
        sta $03A4,y
        sty $03A3
        lda #$02
        sta $0725
        rts
; $9B0E:
        lda #$01
        sta $07AE
        rts
; $9B12:
        lda $072C
        and #$0F
        sta $01
        cmp #$08
        bcs b9b2c
        lda #$98
        sec
        sbc $01
        jmp $9B30
b9b2c:
        lda #$A8
        sbc $01
b9b30:
        sta $01
        ldy #$07
b9b34:
        lda $0785,y
        beq b9b56
        tya
        asl a
        asl a
        pha
        tax
        lda #$B7
        sta $0204,x
        tya
        asl a
        adc #$8C
        sta $0205,x
        lda #$01
        sta $0206,x
        pla
        asl a
        adc $01
        sta $0207,x
b9b56:
        dey
        bpl b9b34
        rts
; --- Hand asm: bank0 $9B5A pattern data slice ($9B5A-$9C59).
        .byte $AA, $9B, $C6, $9B, $C6, $9B, $C6, $9B, $C6, $9B, $C6, $9B, $C6, $9B, $C6, $9B
        .byte $00, $78, $8C, $78, $0E, $78, $1C, $78, $2A, $78, $38, $78, $46, $78, $54, $78
        .byte $62, $78, $70, $78, $7E, $78, $AA, $9B, $B8, $9B, $0C, $9C, $AA, $9B, $C4, $78
        .byte $9A, $78, $F0, $9B, $FC, $78, $AA, $9B, $E0, $78, $B6, $78, $D4, $9B, $B8, $9B
        .byte $E2, $9B, $EE, $78, $AA, $9B, $D2, $78, $A8, $78, $FE, $9B, $0A, $79, $AA, $9B
        .byte $CA, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CA, $CA, $CB
        .byte $CB, $CB, $CB, $CA, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CA, $CC, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC, $CC, $E7, $DE, $F1, $ED, $CC
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC, $CC, $F4, $F4, $F4, $F4, $F4, $F4, $DA
        .byte $ED, $ED, $DA, $DC, $E4, $CC, $CC, $F4, $F4, $F4, $F4, $F4, $F4, $E6, $DA, $E0
        .byte $E2, $DC, $F4, $CC, $CC, $F4, $F4, $F4, $F4, $F4, $F4, $E5, $E2, $DF, $DE, $F4
        .byte $F4, $CC, $CC, $F4, $EE, $E9, $F4, $CC, $F4, $DC, $DA, $E7, $DC, $DE, $E5, $CC
        .byte $CC, $96, $FC, $F4, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CB, $CC, $CC, $F4
        .byte $EC, $E1, $E2, $DE, $E5, $DD, $CF, $CF, $CF, $CF, $CF, $CC, $CC, $F4, $E3, $EE
        .byte $E6, $E9, $CF, $CF, $CF, $CF, $CF, $CF, $CF, $CC, $CC, $F4, $E5, $E2, $DF, $DE
        .byte $CF, $CF, $CF, $CF, $CF, $CF, $CF, $CC, $CC, $F4, $DF, $DA, $E2, $EB, $F2, $CF
; --- Hand asm: bank0 $9C5A pattern data slice 2 ($9C5A-$9D4E).
        .byte $CF, $CF, $CF, $CF, $CF, $CC, $CC, $F4, $DF, $E2, $EB, $DE, $CF, $CF, $CF, $CF
        .byte $CF, $CF, $CF, $CC, $CC, $F4, $EB, $DE, $DF, $E5, $DE, $DC, $ED, $CF, $CF, $D1
        .byte $D0, $CC, $CC, $F4, $EC, $E9, $DE, $E5, $E5, $CF, $CF, $CF, $CF, $CF, $CF, $CC
        .byte $CC, $F4, $ED, $E1, $EE, $E7, $DD, $DE, $EB, $CF, $CF, $CF, $CF, $CC, $CC, $B9
        .byte $FC, $D0, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC, $CC, $CD, $FC, $D0
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC, $CC, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC, $CC, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $CC, $CC, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $CC, $CC, $F4, $F4, $F4, $D0, $F4, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $CC, $CC, $F4, $F4, $F4, $D0, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC
        .byte $CC, $F4, $F4, $F4, $D0, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC, $CC, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC, $CC, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC, $CC, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $F4, $F4, $CC, $CC, $F4, $F4, $F4, $D0, $F4, $F4, $F0
        .byte $E2, $E5, $E5, $F4, $F4, $CC, $CC, $F4, $F4, $F4, $F4, $F4, $F4, $E0, $E8, $F4
        .byte $EE, $E9, $F4, $CC, $9F
; --- Hand asm: bank0 $9D4F routine ($9D4F-$9DCC).
        sei
        lda $BB78
        sei
        ldy #$50
b9d56:
        dey
        bne b9d56
b9d59:
        bit $2002
        bvc b9d59
        lda $FF
        ora $0746
        sta $FF
        ldx $FD
        ldy #$10
b9d69:
        dey
        bne b9d69
        sta $2000
        stx $2005
        sty $2005
        lda $0524
        jsr $D385
; $9D7B-$9D90 $D385 dispatch table (11 words $A199/$A347/$9FCE/$A26B/$A2F8/$9E7A/$A68B/
; $A0F1/$A26B/$A3D7/$A338; jsr $D385 at $9D78 with A=$0524, never returns here):
        .byte $99, $A1, $47, $A3, $CE, $9F, $6B, $A2, $F8, $A2, $7A, $9E, $8B, $A6, $F1, $A0
        .byte $6B, $A2, $D7, $A3, $38, $A3
; $9D91:
        lda $0524
        .byte $D0, $37
        lda $0744
        and #$10
        sta $00
        lda $F7
        and #$10
        beq b9dcc
        cmp $00
        beq b9dcc
        inc $0524
        ldy #$00
b9dac:
        nop
        dey
        bne b9dac
b9db0:
        bit $2002
        bvc b9db0
        lda $FF
        ora $0746
        sta $FF
        ldx $FD
        ldy #$10
b9dc0:
        dey
        bne b9dc0
        sta $2000
        stx $2005
        sty $2005
b9dcc:
        rts
; --- Hand asm: bank0 $9DCD routine + $9E1F data ($9DCD-$9E81).
        jsr $9DB0
        lda $0524
        cmp #$05
        bcc b9dde
        cmp #$07
        bcs b9dde
        jsr $9B19
b9dde:
        lda $0524
        jsr $D385
        .byte $CC, $9D, $47, $A3, $48, $A1, $6B, $A2, $FE, $A2
        .byte $DD, $A1, $6B, $A2, $D7, $A3, $38, $A3
        lda $0744
        and #$0C
        sta $01
        lda #$0C
        sta $00
        lda $F7
        and #$0C
        bit $00
        beq b9e1d
        cmp $01
        bne b9e16
        dec $0487
        bne b9e1d
        ldy #$07
        bne b9e18
b9e16:
        ldy #$10
b9e18:
        sty $0487
        sec
        rts
b9e1d:
        clc
        rts
        .byte $00, $00, $01, $F4, $C9, $FA, $F8, $C4, $78, $D2, $78, $E0, $78, $EE, $78, $FC
        .byte $78, $0A, $79, $D0, $D0, $D0, $D0, $D0, $D0, $D0, $D0, $D0, $D0, $D0, $D0, $D0
        .byte $D0, $D0, $D0, $D5, $D5, $D0, $D0, $D0, $D0, $D0, $D0, $D2, $D5, $D0, $D0, $D0
        .byte $D0, $D0, $D0, $D1, $D3, $D7, $D2, $D2, $D5, $D0, $D0, $F4, $D1, $D4, $D8, $D5
        .byte $D5, $D0, $D0, $F4, $F4, $D1, $D2, $D3, $D5, $D8, $D9, $F4, $F4, $F4, $D1, $D2
        .byte $D3, $D6, $D9, $F4, $F4, $F4, $F4, $D1, $D2, $D4, $D9, $20, $F6, $9D, $B0, $03
        .byte $4C, $3D, $9F
; --- Hand asm: bank0 $9E82 routines ($9E82-$9FBC).
b9e82:
        and #$08
        ldy $074E
        iny
        bit $00
        beq b9e92
        dey
        dey
        bpl b9e92
        ldy #$03
b9e92:
        cpy #$04
        bcc b9e98
        ldy #$00
b9e98:
        sty $074E
        cpy #$03
        beq b9eba
        tya
        asl a
        asl a
        asl a
        adc $0777,y
        tax
        lda $0776
        sec
        sbc $9670,x
        lda $0775
        sbc $9658,x
        lda $F7
        bcc b9e82
        bcs b9eca
b9eba:
        jsr $A0CE
        lda $02
        ora $03
        ora $04
        bne b9eca
        lda $F7
        jmp $9E82
b9eca:
        lda #$10
        sta $EF
        ldy #$00
        ldx #$00
b9ed2:
        lda $9E1F,x
        sta $0302,y
        inx
        txa
        and #$03
        tax
        iny
        cpy #$10
        bcc b9ed2
        lda $072C
        clc
        adc #$A8
        and #$F0
        sta $01
        lda $072A
        adc #$00
        and #$01
        asl a
        asl a
        adc #$21
        sta $0302
        sta $0306
        sta $030A
        sta $030E
        lda $01
        lsr a
        lsr a
        lsr a
        adc #$00
        sta $0303
        clc
        adc #$60
        sta $0307
        clc
        adc #$A0
        sta $030B
        inc $030A
        clc
        adc #$A0
        sta $030F
        inc $030E
        lda #$FF
        sta $0312
        ldy $074E
        iny
        cpy #$04
        bne b9f34
        ldy #$00
b9f34:
        tya
        asl a
        asl a
        tay
        lda #$FB
        sta $0305,y
        lda $F7
        and #$10
        bit $0744
        bne b9fbc
        and #$10
        beq b9fbc
        ldx $074E
        cpx #$03
        .byte $F0, $6C
        lda #$10
        sta $EB
        dex
        bmi b9f5b
        jsr $CB18
b9f5b:
        inx
        txa
        asl a
        asl a
        asl a
        adc $0777,x
        tay
        lda $0776
        sec
        sbc $9670,y
        sta $0776
        lda $0775
        sbc $9658,y
        sta $0775
        ldx $074E
        lda $0777,x
        cmp #$08
        .byte $B0, $42
        ldx $074E
        inc $0777,x
b9f87:
        lda #$01
        sta $02
        sta $03
        sta $04
        jsr $A08B
        ldx #$02
b9f94:
        txa
        asl a
        tay
        lda $9D4E,y
        sta $00
        lda $9D4F,y
        sta $01
        lda $0777,x
        sta $02
        ldy #$07
b9fa8:
        lda #$F4
        cpy $02
        bcs b9fb1
        lda $9E23,x
b9fb1:
        sta ($00),y
        dey
        bpl b9fa8
        dex
        bpl b9f94
b9fb9:
        inc $0524
b9fbc:
        rts
; --- Hand asm: bank0 $9FBD routines ($9FBD-$A0F0).
        jsr $A088
        jmp $9FB9
; $9FC3:
        inc $0700
        bpl b9f87
        dec $0700
        jmp $9F87
; $9FC9:
        ldx #$02
b9fd0:
        txa
        asl a
        tay
        lda $9E26,y
        sta $00
        lda $9E27,y
        sta $01
        lda $9E2C,y
        sta $02
        lda $9E2D,y
        sta $03
        txa
        pha
        asl a
        asl a
        asl a
        adc $0777,x
        pha
        tay
        lda $0776
        sec
        sbc $9670,y
        lda $0775
        sbc $9658,y
        bcc ba012
        stx $074E
        ldy #$0D
ba005:
        lda $9D32,y
        sta ($00),y
        lda $9D40,y
        sta ($02),y
        dey
        bpl ba005
ba012:
        pla
        tax
        ldy #$01
        lda $9E61,x
        sta ($00),y
        iny
        lda $9E49,x
        sta ($00),y
        iny
        lda $9E31,x
        sta ($00),y
        pla
        tax
        dex
        bpl b9fd0
        ldx #$02
ba02e:
        txa
        asl a
        tay
        lda $9D4E,y
        sta $00
        lda $9D4F,y
        sta $01
        lda $0777,x
        sta $02
        ldy #$07
ba042:
        lda #$F4
        cpy $02
        bcs ba04b
        lda $9E23,x
ba04b:
        sta ($00),y
        dey
        bpl ba042
        dex
        bpl ba02e
        inc $0524
        rts
; $A056:
        lda #$FF
        sta $0770
        sta $0771
        ldx #$02
ba061:
        txa
        asl a
        asl a
        asl a
        adc $0777,x
        tay
        lda $9670,y
        sec
        sbc $0771
        lda $9658,y
        sbc $0770
        bcs ba084
        lda $9658,y
        sta $0770
        lda $9670,y
        sta $0771
ba084:
        dex
        bpl ba061
        rts
; $A088:
        jsr $A0CE
        lda $02
        ora $03
        ora $04
        bne ba099
        inc $02
        inc $03
        inc $04
ba099:
        lda #$FF
        sta $0770
        sta $0771
        ldx #$02
ba0a3:
        lda $02,x
        beq ba0ca
        txa
        asl a
        asl a
        asl a
        adc $0777,x
        tay
        lda $9670,y
        sec
        sbc $0771
        lda $9658,y
        sbc $0770
        bcs ba0ca
        lda $9658,y
        sta $0770
        lda $9670,y
        sta $0771
ba0ca:
        dex
        bpl ba0a3
        rts
; $A0CE:
        ldx #$02
ba0d0:
        lda #$00
        sta $02,x
        txa
        asl a
        asl a
        asl a
        adc $0777,x
        tay
        lda $0771
        sec
        sbc $9670,y
        lda $0770
        sbc $9658,y
        bcs ba0ed
        inc $02,x
ba0ed:
        dex
        bpl ba0d0
ba0f0:
        rts
; --- Hand asm: bank0 $A0F1 routines ($A0F1-$A26A).
        dec $0487
        lda $07FB
        cmp #$10
        beq ba0fe
        jmp $A325
ba0fe:
        lda $0301
        bne ba0f0
        lda $0525
        cmp #$03
        beq ba140
        pha
        ldy $074E
        lda $A688,y
        sta $0525
        jsr $A647
        lda $0487
        and #$0F
        cmp #$08
        bcc ba130
        ldy #$07
        lda $074E
        lsr a
        lda #$F4
        bcs ba138
ba12a:
        sta $0543,y
        dey
        bpl ba12a
ba130:
        jsr $A35F
        pla
        sta $0525
ba137:
        rts
ba138:
        sta $0551,y
        dey
        bpl ba138
        bmi ba130
ba140:
        lda $0487
        bne ba137
        jmp $A325
; $A144:
        lda #$00
        sta $074A
        sta $0362
        lda $0793
        clc
        adc #$D0
        sta $7881
        lda $0794
        clc
        adc #$D0
        sta $788F
        lda $0700
        clc
        adc #$CF
        sta $7803
        lda $0778
        clc
        adc #$37
        tay
        ldx #$62
ba174:
        tya
        pha
        lda #$00
        sta $00
        lda $8D7B,y
        lsr a
        jsr $A5A4
        sta $781A,x
        tya
        sta $7819,x
        lda $00
        sta $7818,x
        pla
        sec
        sbc #$08
        tay
        txa
        sec
        sbc #$0E
        tax
        bpl ba174
        jmp $A267
; $A19B:
        jsr $A256
        lda $F8
        cmp #$88
        bne ba1dc
ba1a5:
        jsr $D24C
        jsr $D03D
        lda #$02
        sta $076C
        sta $076D
        lda #$05
        sta $0736
        lda #$00
        sta $074C
        sta $0524
        sta $0525
        sta $0488
        sta $0759
        sta $0775
        sta $0776
        lda #$06
        sta $0768
        ldx #$01
ba1d6:
        jsr $CB18
        dex
        bpl ba1d6
ba1dc:
        rts
; $A1DD:
        lda $F8
        cmp #$88
        beq ba1a5
        ldy #$07
        lda #$00
ba1e7:
        ora $077B,y
        dey
        bpl ba1e7
        cmp #$00
        beq ba256
        jsr $9DF6
        bcc ba256
        and #$08
        ldy $0749
ba1fb:
        iny
        bit $00
        beq ba206
        dey
        dey
        bpl ba206
        ldy #$07
ba206:
        cpy #$08
        bcc ba20c
        ldy #$00
ba20c:
        ldx $077B,y
        beq ba1fb
        sty $0749
        lda #$10
        sta $EF
        lda $072C
        clc
        adc #$78
        and #$F0
        sta $01
        lda $072A
        adc #$00
        and #$01
        asl a
        asl a
        adc #$20
        sta $0302
        lda $01
        lsr a
        lsr a
        lsr a
        adc #$E1
        sta $0303
        lda #$8F
        sta $0304
        ldy #$0E
        lda #$F4
ba243:
        sta $0305,y
        dey
        bpl ba243
        sty $0314
        lda $0749
        asl a
        tay
        lda #$FA
        sta $0305,y
ba256:
        lda $0744
        and #$10
        sta $00
        lda $F7
        and #$10
        beq ba26a
        cmp $00
        beq ba26a
ba267:
        inc $0524
ba26a:
        rts
; --- Hand asm: bank0 $A26B routines ($A26B-$A328).
        lda $072C
        clc
        adc #$78
        tax
        lda $072A
        adc #$00
        jsr $9AA8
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
ba288:
        lda #$00
        sta $01
ba28c:
        lda #$0C
        sta $02
ba290:
        jsr $A2D4
        tya
        clc
        adc #$10
        tay
        asl a
        asl a
        asl a
        asl a
        bcs ba2a2
        inx
        inx
        inx
        inx
ba2a2:
        dec $02
        bne ba290
        tya
        sec
        sbc #$BF
        tay
        and #$0F
        bne ba2bf
        lda $0E
        clc
        adc #$D0
        sta $0E
        bcc ba2ba
        inc $0F
ba2ba:
        tya
        sec
        sbc #$10
        tay
ba2bf:
        txa
        sec
        sbc #$18
        tax
        lda $01
        eor #$80
        sta $01
        bne ba28c
        inx
        dec $00
        bne ba288
        jmp $A267
; $A2D4:
        tya
        asl a
        asl a
        asl a
        asl a
        lda ($0E),y
        and #$C0
        bcs ba2eb
        asl a
        rol a
        rol a
        bit $01
        bpl ba2f4
        asl a
        asl a
        jmp $A2F1
ba2eb:
        bit $01
        bmi ba2f1
        lsr a
        lsr a
ba2f1:
        ora $0526,x
ba2f4:
        sta $0526,x
        rts
; $A2F5:
        jsr $A647
        jmp $A301
; $A2FB:
        jsr $A5E3
ba301:
        jsr $A35F
        inc $0525
        lda $0525
        cmp #$0A
        bcs ba325
        rts
; $A31B:
        lda #$01
        sta $EA
        bne ba325
        lda #$88
        sta $0566
        bne ba325
ba31c:
        lda #$C0
        sta $074F
        lda #$08
        sta $EE
ba325:
        inc $0524
        rts
; --- Hand asm: bank0 $A329 routines ($A329-$A3DA).
        dec $0566
        lda $0566
        cmp #$FF
        beq ba325
        rts
; $A336:
        lda #$00
        sta $EA
        lda #$00
        sta $074C
        sta $0525
        sta $0524
        sta $0567
        rts
; $A345:
        ldy #$00
ba349:
        lda $9C1A,y
        sta $7800,y
        iny
        bne ba349
ba352:
        lda $9D1A,y
        sta $7900,y
        iny
        cpy #$18
        beq ba31c
        bne ba352
; $A35F:
        jsr $A546
ba362:
        jsr $A3B3
        and #$FE
        asl a
        asl a
        adc #$C8
        jsr $A558
        lda #$0F
        sta $05
        jsr $A56B
        beq ba383
        lda $04
        bne ba391
        lda #$3F
        sta $05
        lda #$F3
        bne ba38f
ba383:
        lda $04
        cmp #$03
        bne ba391
        lda #$CF
        sta $05
        lda #$FC
ba38f:
        sta $06
ba391:
        lda $02
        lsr a
        lda $05
        bcs ba39a
        lda $06
ba39a:
        and $0526,x
        sta $0526,x
        jsr $A589
        bcc ba362
ba3a5:
        lda #$FF
        sta $0363,y
        sty $0362
        lda #$01
        sta $0725
        rts
; $A3B3:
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
; $A3D7:
        dec $0525
        bpl ba3df
        jmp $A267
ba3df:
; --- Hand asm: bank0 $A3DF routines ($A3DF-$A545).
        lda $072C
        clc
        adc #$78
        tax
        lda $072A
        adc #$00
        jsr $9AA8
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
        jsr $A57E
        ldx #$00
ba402:
        lda ($0E),y
        sta $055A,x
        iny
        tya
        and #$0F
        bne ba418
        lda #$D0
        clc
        jsr $A57E
        tya
        sec
        sbc #$10
        tay
ba418:
        inx
        cpx #$07
        bcc ba402
        lda #$00
        sta $00
        sta $01
ba423:
        ldx $00
        lda $055A,x
        and #$C0
        asl a
        rol a
        rol a
        asl a
        tay
        jsr $DFDB
        lda $055A,x
        asl a
        asl a
        tay
        ldx $01
        jsr $C24F
        iny
        jsr $C24F
        stx $01
        inc $00
        cpx #$0E
        bcc ba423
        jsr $A546
ba44c:
        jsr $A3B3
        lsr a
        clc
        adc #$01
        asl a
        asl a
        asl a
        adc #$C0
        jsr $A558
        jsr $A56B
        lda #$F0
        sta $06
        lda $072C
        clc
        adc #$78
        and #$F0
        sta $07
        and #$E0
        cmp $07
        beq ba47a
        lda $04
        bne ba484
        lda #$F3
        bne ba482
ba47a:
        lda $04
        cmp #$03
        bne ba484
        lda #$FC
ba482:
        sta $06
ba484:
        cpx #$04
        bcc ba48f
        lda $02
        lsr a
        lda $06
        bcs ba491
ba48f:
        lda #$FF
ba491:
        and $0526,x
        jsr $A589
        bcs ba49c
        jmp $A44C
ba49c:
        jmp $A3A5
; $A49F:
        ldy $0362
        lda #$C0
        sta $07
        lda #$02
        sta $08
        ldx #$00
ba4ac:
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
        beq ba4ce
        cmp #$07
        bcc ba4d0
ba4ce:
        lda #$07
ba4d0:
        sta $06
        lda #$07
        sta $03
ba4d6:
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
ba510:
        lda $053E,x
        sta $0363,y
        inx
        lda $053E,x
        sta $0364,y
        inx
        lda $01
        clc
        adc #$10
        sta $01
        bcc ba529
        inc $00
ba529:
        iny
        iny
        dec $03
        beq ba53a
        dec $06
        bne ba510
        lda $03
        sta $06
        jmp $A4D6
ba53a:
        lda #$E0
        sta $07
        dec $08
        beq ba545
        jmp $A4AC
ba545:
        rts
; --- Hand asm: bank0 $A546 routines ($A546-$A642).
        jsr $A49F
        lda $072A
        sta $00
        lda $072C
        sta $01
        lda #$00
        sta $04
        rts
; $A558:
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
; $A56B:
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
; $A57E:
        adc $0E
        sta $0E
        lda $0F
        adc #$00
        sta $0F
        rts
; $A589:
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
; $A5A4:
        ldy #$D0
ba5a6:
        iny
        sec
        sbc #$E8
        bcs ba5ae
        dec $00
ba5ae:
        dec $00
        dec $00
        dec $00
        bpl ba5a6
        clc
        adc #$E8
        bcc ba5bd
        inc $00
ba5bd:
        inc $00
        inc $00
        inc $00
        dey
        sty $01
        ldy #$D0
ba5c8:
        iny
        sec
        sbc #$64
        bcs ba5c8
        dec $00
        bpl ba5c8
        adc #$64
        dey
        sty $00
        ldy #$D0
ba5d9:
        iny
        sec
        sbc #$0A
        bcs ba5d9
        adc #$DA
        dey
        rts
; $A5E3:
        lda $0525
        asl a
        tay
        lda $9B5A,y
        sta $02
        lda $9B5B,y
        sta $03
        lda $9B6E,y
        sta $04
        lda $9B6F,y
        sta $05
        ldy #$0D
ba5fe:
        lda ($02),y
        sta $053E,y
        lda ($04),y
        ldx $0525
        cpx #$08
        bcs ba619
        pha
        lda $077B,x
        tax
        pla
        cpx #$00
        bne ba619
        lda $9BC6,y
ba619:
        sta $054C,y
        dey
        bpl ba5fe
        ldx $0749
        bne ba633
ba624:
        stx $0749
        lda $077B,x
        bne ba633
        inx
        cpx #$08
        bcc ba624
        bcs ba642
ba633:
        cpx $0525
        bne ba642
        lda $077B,x
        beq ba642
        lda #$FA
        sta $054D
ba642:
        rts
; --- Hand asm: bank0 $A643 routines ($A643-$A6B8).
        .byte $02, $05, $07, $01
; $A647:
        lda $0525
        asl a
        tay
        lda $9B82,y
        sta $02
        lda $9B83,y
        sta $03
        lda $9B96,y
        sta $04
        lda $9B97,y
        sta $05
        ldy #$0D
ba662:
        lda ($02),y
        sta $053E,y
        lda ($04),y
        sta $054C,y
        dey
        bpl ba662
        ldx $074E
        lda $A643,x
        cmp $0525
        bne ba683
        txa
        ldx #$FB
        lsr a
        bcs ba684
        stx $0552
ba683:
        rts
ba684:
        stx $0544
        rts
        .byte $04, $06, $09
; $A68B:
        ldy $074E
        cpy #$03
        beq ba6b6
        lda $0525
        pha
        lda $A688,y
        sta $0525
        jsr $A647
        jsr $A35F
        pla
        sta $0525
        lda #$60
ba6a8:
        sta $0487
        lda $074F
        ora #$C0
        sta $074F
        jmp $A325
ba6b6:
        lda #$20
        bne ba6a8
; --- Hand asm: bank0 $A6BA tables + $A6D4 routines ($A6BA-$A7A0).
        .byte $94, $95, $94, $95, $C2, $C3, $C2, $C3, $68, $69, $69, $68, $BE, $BF, $C0, $C1
        .byte $C2, $C3, $C2, $C3, $68, $69, $69, $68
; $A6D2:
        ldx #$04
ba6d4:
        stx $10
        jsr $A6DD
        dex
        bpl ba6d4
ba6dc:
        rts
; $A6DD:
        lda $041A,x
        beq ba6dc
        inc $041A,x
        tay
        bmi ba711
        cmp #$12
        bcc ba703
ba6ec:
        lda #$00
        sta $041A,x
ba6f1:
        lda $0433,x
        sta $00
        lda $0438,x
        sta $01
        ldy $042E,x
        lda #$42
        sta ($00),y
        rts
ba703:
        and #$07
        cmp #$01
        bne ba6dc
        tya
        and #$18
        lsr a
        adc #$0C
        bne ba726
ba711:
        and #$7F
        cmp #$20
        beq ba6f1
        cmp #$30
        bcs ba6ec
        and #$0F
        cmp #$07
        bne ba6dc
        tya
        lsr a
        lsr a
        and #$0C
ba726:
        tay
        ldx $0362
        lda $A6BA,y
        sta $0366,x
        lda $A6BB,y
        sta $0367,x
        lda $A6BC,y
        sta $036B,x
        lda $A6BD,y
        sta $036C,x
        ldx $10
        lda $041F,x
        and #$01
        asl a
        asl a
        pha
        lda $0429,x
        sta $02
        lda $0424,x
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
        ldx $0362
        pla
        ora $00
        sta $0363,x
        sta $0368,x
        txa
        clc
        adc #$0A
        sta $0362
        lda $01
        sta $0364,x
        adc #$01
        sta $0369,x
        lda #$82
        sta $0365,x
        sta $036A,x
        lda #$FF
        sta $036D,x
        lda #$01
        sta $0725
        ldx $10
        rts
; --- Hand asm: bank0 $A7A1 routine ($A7A1-$A829).
        .byte $27, $2F, $82, $7C, $7D, $27, $F0, $44, $55, $FF
; $A7AB:
        ldy #$F0
ba7ad:
        nop
        dey
        bne ba7ad
ba7b1:
        bit $2002
        bvc ba7b1
        lda $FF
        ora $0746
        sta $FF
        ldx $FD
        ldy #$10
ba7c1:
        dey
        bne ba7c1
        sta $2000
        stx $2005
        sty $2005
        .byte $EE, $12, $00
        .byte $AD, $12, $00
        and #$07
        bne ba829
        ldy #$09
ba7d9:
        lda $A7A1,y
        sta $0302,y
        dey
        bpl ba7d9
        lda $0303
        sec
        sbc $0762
        sta $0303
        lda #$02
        sta $ED
        inc $0762
        lda $0762
        and #$0F
        bne ba829
        sta $0762
        lda #$10
        sta $00
        lda #$63
        sta $01
        ldx #$51
ba807:
        ldy #$07
ba809:
        txa
        sta ($00),y
        dey
        bpl ba809
        ldx #$56
        lda $00
        clc
        adc #$10
        sta $00
        cmp #$30
        bne ba807
        lda #$00
        sta $0524
        lda $0796
        and #$FE
        sta $0796
ba829:
        rts
; --- Hand asm: bank0 $A82A routines ($A82A-$A89D).
        lda $073D
        jsr $D385
; $A830-$A835 $D385 dispatch table (3 words $D266/$A85A/$A869 by $073D; lda $073D +
; jsr $D385 at $A82A, never returns here), $A836-$A859 data:
        .byte $66, $D2, $5A, $A8, $69, $A8, $3F, $00, $20, $0F, $2C, $1C, $0C, $0F, $2C, $1C
        .byte $0C, $0F, $2C, $1C, $0C, $0F, $2C, $1C, $0C, $0F, $18, $36, $2A, $0F, $0F, $0F
        .byte $0F, $0F, $0F, $0F, $0F, $0F, $30, $0F, $0F, $FF
; $A85A:
        jsr $D24C
        lda #$06
        sta $0725
        inc $073D
        rts
        .byte $FF
; $A867:
        inc $A9FD,x
        .byte $02
        jsr $BFB1
        lda $FF
        and #$FB
        sta $2000
        lda $2002
        lda #$20
        ldy #$00
        sta $2006
        sty $2006
        lda #$09
        sta $00
ba886:
        ldx #$02
ba888:
        ldy #$1F
        lda $A866,x
ba88d:
        sta $2007
        dey
        bpl ba88d
        dex
        bpl ba888
        dec $00
        bpl ba886
        inc $0736
        rts
; --- Hand asm: bank0 $A89E padding + $A980 data ($A89E-$AA07).
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $21, $85, $10, $E2, $DC, $E1, $E2, $E5, $E2, $E7, $E4, $CF, $CF, $CF
        .byte $F4, $F4, $F4, $FC, $F4, $FF, $3F, $10, $04, $12, $0F, $0F, $0F, $FF, $20, $CA
        .byte $83, $F4, $F4, $F4, $FF, $03, $00, $01, $02, $FF, $FF, $FF, $0A, $0A, $0A, $0A
        .byte $FF, $FF, $FF, $03, $00, $01, $02, $FF, $FF, $FF, $01, $02, $03, $00, $FF, $FF
        .byte $FF, $0B, $0B, $0B, $0B, $FF, $FF, $FF, $06, $06, $06, $06, $FF, $FF, $FF, $00
        .byte $01, $02, $03, $FF, $FF, $FF, $00, $00, $00, $00, $FF, $FF, $FF, $00, $00, $00
        .byte $00, $FF, $FF, $FF, $01, $02, $01, $02, $FF, $FF, $FF, $FF, $00, $00, $00, $01
        .byte $02, $03, $12, $16, $2A, $16, $0F, $0F, $30, $01, $31, $01, $18, $01, $12, $21
        .byte $30, $21, $36, $21, $30, $01, $31, $01, $2A, $11
; --- Hand asm: bank0 $AA08 routine + $AA40 FF slice ($AA08-$AB3F).
        sta $0738
        sta $0706
        sta $0707
        sta $0561
        sta $0748
        sta $073F
        sta $075C
        sta $0701
        ldx #$01
        stx $075D
        stx $075F
baa28:
        jsr $CB18
        dex
        bpl baa28
        stx $0708
        jsr $A057
        ldy #$88
baa36:
        lda $A97F,y
        sta $6957,y
        dey
        bne baa36
        rts
        .res $1530, $FF
; --- Hand asm: bank0 $BE40 FF padding final slice ($BE40-$BF6F).
; --- Hand asm: bank0 $BF70 reset tail ($BF70-$BFFF) — bank0 complete.
        sei
        cld
        ldx #$00
        stx $2000
        inx
bbf78:
        lda $2002
        bpl bbf78
        dex
        beq bbf78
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
; $BFBD:
        lda #$00
        beq bbfcc
        lda $0769
bbfcc:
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
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $7B, $C0, $70, $BF, $F0, $FF

