; Zelda II (USA) — matching skeleton.
; Untouched regions are .incbin'd from the local ROM copy (build/rom.nes,
; gitignored) so the rebuild stays byte-identical while routines are
; progressively replaced with real asm, one bank/routine at a time.
; Offsets: header 16, then 8x16K PRG banks, then 128K CHR.

.segment "HDR"
.incbin "build/rom.nes", 0, 16

.segment "PRG0"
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
; DEBT: $962E-$9677 interleaved code/data kept as data pending entry analysis
        .byte $20, $4A, $01, $D1, $20, $62, $0B, $D1, $F4, $F9, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $FF, $20, $52, $01, $D1, $20, $6E, $10, $F4, $F4, $F4, $F4, $F4, $F4
        .byte $F4, $F4, $D0, $D0, $D0, $D0, $CE, $D0, $D0, $D0, $FF, $00, $01, $03, $07, $0B
        .byte $13, $1F, $23, $00, $01, $02, $04, $08, $0D, $17, $23, $00, $00, $01, $03, $05
        .byte $09, $0F, $23, $C8, $F4, $E8, $D0, $B8, $88, $40
; DEBT: fragment kept as data pending entry analysis
; --- Hand asm: bank0 $9678 fragment data ($9678-$971E).
        .byte $28, $64, $2C, $BC, $B0, $98, $AC, $70, $28, $32, $96, $90, $20, $DC, $C4, $A0
        .byte $28, $70, $6E, $20, $68, $AD, $76, $07, $38, $ED, $71, $07, $AD, $75, $07, $ED
        .byte $70, $07, $90, $05, $A9, $01, $8D, $4C, $07, $AC, $01, $03, $C0, $08, $B0, $74
        .byte $A2, $00, $AD, $50, $07, $2C, $4F, $07, $F0, $6D, $2C, $50, $07, $10, $6C, $0E
        .byte $4F, $07, $4E, $4F, $07, $BD, $2E, $96, $99, $02, $03, $C8, $E8, $E0, $13, $90
        .byte $EE, $98, $48, $AC, $01, $03, $AD, $77, $07, $18, $69, $D0, $99, $09, $03, $AD
        .byte $78, $07, $18, $69, $D0, $99, $05, $03, $AD, $83, $07, $AA, $18, $6D, $01, $03
        .byte $A8, $88, $A9, $97, $99, $0C, $03, $88, $CA, $D0, $F9, $C8, $AD, $73, $07, $8D
        .byte $64, $05, $4A, $4A, $4A, $4A, $4A, $85, $00, $C6, $00, $30, $09, $A9, $C6, $99
        .byte $0C, $03, $C8, $4C, $01, $97, $AD, $50, $07, $49, $C0, $8D, $50, $07, $68, $A8
        .byte $88, $8C, $01, $03, $4C, $BB, $97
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
; DEBT: $9D7B-$9D90 interleaved fragment kept as data pending entry analysis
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
; DEBT: $A830-$A859 interleaved fragment kept as data pending entry analysis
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

.segment "PRG1"
; --- Hand asm: bank1 $8000 data + $80EE routine ($8000-$8106).
        .byte $3C, $8C, $54, $8C, $68, $8C, $7C, $8C, $96, $8C, $A8, $8C, $00, $00, $0F, $30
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
        bne b8103
        txa
        clc
        adc #$0F
        tax
b8103:
        txa
        jsr $D385
; --- Hand asm: bank1 $8107 data + $81A7 routine ($8107-$81F5).
        .byte $00, $00, $F3, $81, $F3, $81, $F3, $81, $01, $82, $01, $82, $01, $82, $01, $82
        .byte $01, $82, $01, $82, $01, $82, $01, $82, $17, $82, $1D, $82, $1D, $82, $1D, $82
        .byte $8A, $82, $65, $82, $D5, $82, $BA, $82, $8A, $20, $85, $D3, $F9, $82, $EE, $82
        .byte $F2, $82, $C8, $82, $13, $83, $C1, $82, $40, $83, $40, $83, $31, $83, $52, $83
        .byte $58, $83, $58, $83, $58, $83, $58, $83, $58, $83, $58, $83, $42, $42, $54, $52
        .byte $42, $42, $55, $53, $53, $40, $40, $8D, $90, $40, $40, $8D, $8C, $90, $40, $40
        .byte $40, $80, $40, $40, $40, $89, $89, $40, $40, $40, $87, $40, $40, $40, $91, $91
        .byte $40, $40, $40, $8A, $40, $40, $40, $8F, $8F, $51, $51, $54, $52, $51, $51, $55
        .byte $53, $53, $40, $40, $40, $C9, $40, $40, $8B, $8B, $C9, $40, $40, $54, $52, $40
        .byte $40, $55, $53, $53, $53, $5C, $65, $6E, $77, $80, $89, $92, $AE, $0C, $01
; $81A7:
        lda $819B,x
        sta $0C
        lda #$81
        sta $0D
        ldy #$08
        lda ($0C),y
        sta $010D
        rts
        .byte $40, $40, $8C, $8D, $8C, $8D, $C0, $C1, $8D, $8E, $61, $61, $40, $40, $81, $81
        .byte $82, $82, $50, $50, $8B, $8B, $51, $51, $61, $61, $4C, $4B, $86, $85, $40, $40
        .byte $52, $53, $53, $55, $4D, $5D, $54, $54, $61, $61, $60, $60, $81, $81, $82, $82
        .byte $40, $40, $8B, $8B, $51, $51, $61, $61, $52, $53, $59, $5A, $20, $01, $82
; --- Hand asm: bank1 $81F6 routines ($81F6-$8263).
        lda $00
        sta $0112
        jsr $DF4C
        jmp $8204
; $81FC:
        jsr $8247
bb8204:
        lda $0731
        and #$0F
        tax
        jsr $C944
b820d:
        lda $0112
        jsr $DEE7
        dex
        bpl b820d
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
b8234:
        lda $0731
        and #$0F
        tax
        jsr $C944
b823d:
        lda $0112
        jsr $DF56
        dex
        bpl b823d
        rts
; $8247:
        txa
        asl a
        tax
        ldy #$01
        lda ($D4),y
        asl a
        lda $81D5,x
        bcs b8257
        lda $81B7,x
b8257:
        sta $0112
        lda $81D6,x
        bcs b8262
        lda $81B8,x
b8262:
        sta $00
        rts
; --- Hand asm: bank1 $8265 routines ($8265-$838E).
        jsr $C947
        lda $0730
        and #$0F
        ora #$90
        sta $0730
        tay
        lda $0731
        and #$0F
        tax
b8279:
        lda #$47
        sta ($0E),y
        tya
        sec
        sbc #$10
        tay
        dex
        bne b8279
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
b8299:
        lda $0731
        and #$0F
        tax
        jsr $C944
b82a2:
        lda $0112
        jsr $DEE7
        dex
        bpl b82a2
        lda #$89
        sta $0112
        jsr $DF4C
        and #$F0
        cmp #$D0
        bcc b8299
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
        beq b82fb
        ldx #$01
        bne b82fb
        .byte $C6, $C7, $C5, $A2, $02
b82fb:
        jsr $C944
        lda $82F6,x
        sta ($0E),y
b8303:
        rts
        .byte $56, $57, $57, $58, $FF, $59, $40, $40, $59, $FF, $5A, $40, $40, $5A, $FF
; $8313:
        ldx #$00
b8315:
        jsr $C944
b8318:
        lda $8304,x
        cmp #$FF
        beq b8326
        jsr $DEE7
        inx
        jmp $8318
b8326:
        cpx #$0E
        beq b8303
        jsr $DF4C
        inx
        jmp $8315
; $8332:
        jsr $C944
b8334:
        lda #$40
        jsr $DF56
        and #$F0
        cmp #$D0
        bcc b8334
        rts
; $8342:
        jsr $C944
        ldx #$01
        lda #$4E
        bne b834b
b8349:
        lda #$4F
b834b:
        sta ($0E),y
        iny
        dex
        bpl b8349
        rts
; $8354:
        ldx #$00
        beq b835c
        .byte $C3, $C4
        ldx #$01
b835c:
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
        bne b838e
        lda $73
        cmp #$64
        bne b8387
        lda $74
        cmp #$2D
        bne b8387
        lda #$0B
        sta $0725
        inc $01
        inc $01
        jmp $DF79
b8387:
        lda $0563
        cmp #$0F
        .byte $F0, $01
b838e:
        rts
; --- Hand asm: bank1 $838F routines + $8395/$8409 tables ($838F-$84FF).
        jsr $83A1
        jmp $DF79
        .byte $0A, $00, $00, $82, $6C, $6C, $00, $00, $82, $6C, $6C, $FF
; $83A1:
        jsr $DF01
        lda #$00
        sta $7D
        ldy #$0B
b83aa:
        lda $8395,y
        sta $0301,y
        dey
        bpl b83aa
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
        bcs b8404
        lda $01
        sec
        sbc #$1E
        sta $04
        cmp #$4B
        bcs b8404
        jsr $93AC
        inc $00
        lda #$00
        sta $03
        ldx #$03
b83eb:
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
        bcs b8408
        iny
        jmp $83EB
b8404:
        lda #$0C
        sta $02
b8408:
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
; --- Hand asm: bank1 $8500 pointers + $850D tail + $8520 table ($8500-$85A0).
        .byte $17, $84, $17, $84, $9F, $84, $7D, $93
        .byte $5C, $90, $4C, $A6, $48
; $850D:
        and #$C0
        clc
        rol a
        rol a
        rol a
        tay
        dey
        pla
        cmp $93A9,y
        rts
        .byte $00, $00, $00, $00, $61, $60
; $8520 table ($8520-$85A0; $8523 record-pointer table):
        .byte $80, $87, $91, $B5, $8C, $99, $8D, $99, $8D, $B5, $8C, $99, $8D, $99, $8D, $28
        .byte $8F, $78, $8E, $78, $8E, $A6, $8E, $A6, $8E, $9D, $8F, $EE, $8E, $CA, $8F, $D8
        .byte $8E, $49, $90, $78, $8E, $DD, $8F, $6F, $8F, $78, $8E, $3F, $90, $62, $8E, $62
        .byte $8E, $62, $8E, $07, $8D, $07, $8D, $B5, $8C, $B5, $8C, $B5, $8C, $EB, $8C, $7F
        .byte $87, $B5, $8C, $B5, $8C, $D0, $8D, $07, $8D, $07, $8D, $B5, $8C, $B5, $8C, $B5
        .byte $8D, $21, $8D, $1D, $90, $3F, $90, $B5, $8C, $F5, $8D, $62, $8E, $F0, $8F, $14
        .byte $8E, $35, $8D, $35, $8D, $B5, $8C, $B5, $8C, $33, $8E, $57, $8D, $57, $8D, $B5
        .byte $8C, $B5, $8C, $5C, $8F, $AB, $8F, $AB, $8F, $07, $8D, $07, $8D, $B5, $8C, $B5
        .byte $8C
; --- Hand asm: bank1 $85A1 extra-record pointer table ($85A1-$861E).
; $85A1: 63 words $7000-$71xx (parallel to $8523 main table).
        .byte $00, $70, $6C, $70, $72, $70, $00, $70, $80, $70, $88, $70, $90, $70, $02, $70
        .byte $02, $70, $06, $70, $12, $70, $1E, $70, $26, $70, $00, $70, $68, $71, $AC, $71
        .byte $34, $70, $00, $70, $3E, $70, $34, $70, $76, $71, $7C, $71, $88, $71, $94, $71
        .byte $06, $70, $06, $70, $00, $70, $00, $70, $00, $70, $A2, $70, $E0, $70, $E0, $70
        .byte $E0, $70, $50, $70, $B6, $70, $F8, $70, $F8, $70, $F8, $70, $68, $70, $CC, $70
        .byte $40, $71, $40, $71, $40, $71, $48, $70, $58, $71, $B3, $71, $C0, $71, $26, $71
        .byte $26, $71, $26, $71, $26, $71, $D5, $71, $08, $71, $08, $71, $08, $71, $08, $71
        .byte $96, $70, $CF, $71, $CF, $71, $26, $71, $26, $71, $26, $71, $26, $71
; --- Hand asm: bank1 $861F data blob + $879B routine ($861F-$87C8).
; $861F-$879A data (pattern/spawn tables; $878F/$8797 sub-tables read by $879B):
        .byte $34, $20, $2A, $3C, $56, $40, $4D, $39, $47, $5C, $29, $2E, $3A, $3E, $3E, $45
        .byte $3E, $60, $66, $52, $57, $61, $61, $40, $43, $57, $4C, $4D, $4E, $4D, $44, $00
        .byte $66, $00, $00, $00, $00, $00, $00, $00, $7F, $CD, $DF, $E0, $D8, $B6, $00, $A4
        .byte $DB, $D9, $CC, $CB, $A0, $C0, $E2, $00, $00, $00, $00, $00, $00, $00, $00, $17
        .byte $1D, $25, $10, $14, $3E, $15, $3D, $08, $30, $30, $77, $01, $43, $26, $09, $36
        .byte $32, $7B, $10, $1A, $1A, $62, $07, $11, $21, $14, $11, $13, $17, $25, $00, $26
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $3D, $0A, $15, $32, $6E, $00, $42, $08
        .byte $48, $15, $7C, $3E, $0B, $39, $00, $00, $00, $00, $00, $00, $00, $00, $80, $E1
        .byte $6B, $2D, $6E, $66, $6C, $46, $73, $78, $07, $C7, $09, $CB, $0C, $0E, $10, $12
        .byte $D3, $01, $02, $04, $C5, $54, $B3, $D4, $55, $56, $57, $57, $F9, $39, $B9, $00
        .byte $00, $00, $00, $00, $00, $00, $28, $29, $2A, $2B, $3C, $C2, $00, $C5, $06, $C8
        .byte $18, $CB, $00, $0E, $00, $00, $00, $00, $00, $00, $00, $00, $00, $20, $00, $00
        .byte $00, $00, $00, $00, $40, $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $00
        .byte $40, $40, $40, $40, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $02, $01, $01, $04, $04, $04, $04, $04, $04, $04
        .byte $04, $0C, $0C, $10, $00, $00, $00, $00, $00, $00, $00, $00, $FC, $FC, $FC, $FC
        .byte $FC, $00, $00, $FC, $FC, $00, $00, $FC, $FC, $00, $00, $FC, $FC, $00, $00, $14
        .byte $13, $00, $00, $FD, $FC, $00, $00, $FC, $FC, $00, $00, $FD, $00, $00, $00, $00
        .byte $FC, $00, $00, $28, $27, $00, $00, $2C, $2B, $00, $00, $FD, $FC, $00, $00, $34
        .byte $33, $00, $00, $FD, $FC, $00, $00, $3C, $3B, $00, $00, $FD, $FC, $00, $00, $44
        .byte $43, $00, $00, $FD, $FC, $00, $00, $4C, $4B, $00, $00, $FD, $FC, $FC, $FC, $FC
        .byte $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC
        .byte $10, $C0, $C3, $11, $D4, $02, $DE, $03, $D4, $04, $D8, $03, $D2, $02, $DC, $03
        .byte $18, $7C, $76, $7D, $EA, $7E, $A6, $7D, $00, $01, $02, $03
; $879B:
        ldx #$02
b879d:
        lda $8797,x
        cmp #$FF
        beq b87c2
        tay
        lda $0785,y
        beq b87c2
        lda $078D,y
        beq b87c2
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
b87c2:
        dex
        bpl b879d
        rts
; --- Hand asm: bank1 $87C6 FF padding + $88A0 enemy table ($87C6-$8C9F).
        .res $DA, $FF
; $88A0 enemy table (1K -> SRAM $7000 boot copy):
        .byte $01, $01, $03, $7A, $5C, $01, $0B, $6F, $11, $72, $51, $75, $51, $7A, $51, $76
        .byte $9A, $01, $0B, $79, $1C, $75, $5C, $7F, $5C, $7B, $9A, $7D, $9C, $01, $07, $09
        .byte $07, $0D, $07, $08, $4A, $01, $0D, $7A, $1F, $70, $5F, $72, $5F, $7A, $59, $7C
        .byte $9F, $70, $DF, $01, $09, $7D, $03, $70, $9C, $78, $9B, $7A, $9C, $01, $09, $76
        .byte $5C, $7B, $5C, $7F, $5C, $71, $9C, $01, $07, $0C, $47, $0E, $47, $02, $87, $01
        .byte $09, $77, $1A, $4D, $51, $62, $91, $02, $C7, $01, $0D, $0F, $1D, $7B, $11, $7E
        .byte $11, $73, $91, $77, $91, $0F, $9D, $01, $03, $74, $99, $01, $05, $7F, $0F, $7F
        .byte $8F, $01, $0D, $0F, $0B, $5C, $1C, $5E, $5C, $5D, $9C, $50, $DC, $0F, $CB, $01
        .byte $07, $20, $55, $24, $96, $36, $9C, $01, $07, $0F, $0B, $2C, $58, $00, $CB, $01
        .byte $05, $7F, $0B, $7F, $CB, $01, $0B, $7C, $04, $7E, $04, $5B, $1B, $70, $C4, $73
        .byte $C4, $01, $05, $7F, $0C, $70, $8C, $0F, $0E, $0C, $76, $04, $38, $20, $3C, $60
        .byte $36, $A0, $78, $84, $70, $8C, $0B, $7C, $04, $7E, $05, $71, $84, $74, $85, $79
        .byte $85, $0B, $0F, $21, $72, $05, $70, $45, $72, $85, $00, $A1, $0B, $0F, $21, $14
        .byte $0D, $13, $4D, $17, $8D, $00, $A1, $09, $7B, $14, $15, $8D, $76, $94, $1C, $8D
        .byte $0F, $7F, $0C, $3A, $20, $3E, $20, $1A, $60, $31, $A0, $38, $A0, $70, $8C, $09
        .byte $67, $1C, $5A, $1B, $56, $9B, $6A, $9C, $09, $7E, $04, $70, $5F, $7E, $44, $71
        .byte $9F, $07, $76, $1F, $60, $59, $6F, $59, $11, $72, $06, $48, $06, $7E, $06, $60
        .byte $46, $2D, $46, $6F, $46, $49, $86, $5E, $86, $0D, $35, $06, $79, $18, $6D, $06
        .byte $5F, $46, $45, $98, $3A, $86, $0B, $74, $12, $77, $11, $7F, $11, $73, $91, $7B
        .byte $91, $0F, $0F, $1D, $78, $11, $71, $51, $73, $91, $77, $92, $7D, $91, $00, $9D
        .byte $0B, $77, $15, $1B, $0E, $1D, $4D, $17, $8E, $79, $95, $0D, $0F, $1D, $75, $16
        .byte $17, $0E, $15, $8E, $79, $96, $00, $9D, $0F, $7B, $1F, $7E, $1F, $60, $5F, $62
        .byte $9F, $7F, $9F, $60, $DF, $62, $DF, $01, $0D, $0F, $0F, $56, $5C, $5E, $5C, $58
        .byte $9C, $5B, $9C, $00, $CF, $01, $05, $48, $40, $48, $C0, $01, $0B, $79, $1F, $7E
        .byte $1F, $7E, $5F, $71, $9F, $78, $9F, $01, $0B, $79, $1F, $7E, $1F, $70, $5F, $71
        .byte $9F, $78, $9F, $01, $0B, $79, $1F, $7E, $1F, $7E, $5F, $71, $9F, $78, $9F, $01
        .byte $0B, $79, $1F, $7E, $1F, $70, $5F, $71, $9F, $78, $9F, $01, $07, $6F, $17, $61
        .byte $98, $65, $D8, $0D, $56, $5C, $5A, $5C, $5E, $5C, $6E, $91, $61, $D1, $64, $D1
        .byte $0F, $68, $1F, $6A, $1F, $6E, $1F, $66, $9F, $6F, $9F, $63, $DF, $6A, $DF, $05
        .byte $76, $01, $76, $C1, $01, $03, $76, $81, $01, $01, $11, $39, $1F, $3B, $1F, $3D
        .byte $1F, $44, $5F, $5C, $5F, $64, $9F, $7C, $9F, $7E, $9F, $0F, $6A, $04, $5C, $04
        .byte $7D, $55, $6F, $44, $76, $95, $6C, $84, $74, $C4, $0F, $6C, $11, $4E, $11, $20
        .byte $51, $70, $9B, $2F, $91, $41, $D1, $63, $D1, $0F, $0D, $07, $03, $47, $0A, $4A
        .byte $7B, $5C, $01, $C7, $74, $DC, $05, $CA, $0B, $7B, $12, $63, $52, $5B, $52, $43
        .byte $92, $3D, $92, $05, $0F, $0F, $00, $CF, $0F, $7A, $5F, $7D, $5F, $7F, $5F, $70
        .byte $9C, $00, $C7, $03, $C7, $75, $D7, $0D, $60, $51, $63, $51, $66, $51, $69, $91
        .byte $6C, $91, $6F, $91, $09, $2D, $16, $4B, $52, $56, $92, $3C, $92, $09, $76, $5C
        .byte $79, $5A, $7C, $5C, $70, $D7, $05, $0F, $0F, $00, $CF, $0D, $09, $07, $6B, $04
        .byte $0E, $07, $61, $44, $04, $47, $75, $D7, $0B, $25, $44, $39, $41, $2D, $44, $71
        .byte $98, $2B, $84, $0D, $60, $51, $63, $51, $66, $51, $69, $91, $6C, $91, $6F, $91
        .byte $0D, $08, $07, $0E, $07, $5C, $17, $02, $47, $06, $87, $7F, $9B, $0F, $3A, $05
        .byte $45, $45, $4E, $57, $64, $85, $7E, $85, $63, $D7, $75, $C5, $0F, $76, $01, $7E
        .byte $04, $53, $57, $66, $44, $42, $84, $29, $97, $25, $C4, $0F, $7F, $11, $73, $51
        .byte $75, $51, $79, $81, $7C, $91, $7E, $91, $71, $D1, $0B, $76, $58, $07, $8A, $79
        .byte $9C, $7D, $9C, $08, $CA, $05, $76, $57, $7F, $98, $0F, $78, $5F, $79, $5F, $7B
        .byte $5F, $73, $97, $7D, $9C, $7F, $9C, $72, $DC, $09, $6D, $03, $50, $58, $76, $43
        .byte $7B, $D8, $03, $50, $83, $09, $32, $51, $3C, $51, $47, $91, $2D, $91, $0B, $6E
        .byte $14, $60, $52, $46, $92, $4E, $92, $21, $D4, $09, $57, $58, $40, $94, $3A, $98
        .byte $24, $D4, $0F, $6E, $14, $51, $54, $58, $54, $41, $94, $38, $94, $3C, $94, $23
        .byte $D4, $0B, $6A, $18, $68, $58, $6C, $58, $66, $98, $63, $D8, $09, $6A, $14, $60
        .byte $98, $64, $98, $62, $D4, $05, $06, $57, $01, $D7, $0B, $3A, $04, $68, $58, $6A
        .byte $58, $48, $94, $60, $D4, $0D, $1D, $11, $2F, $14, $50, $81, $58, $91, $3A, $91
        .byte $4D, $94, $09, $6A, $18, $64, $98, $68, $98, $69, $D4, $03, $78, $9B, $0B, $77
        .byte $15, $1B, $0E, $1D, $4D, $17, $8E, $79, $95, $0D, $0F, $1D, $75, $16, $17, $0E
        .byte $15, $8E, $79, $96, $00, $9D, $0F, $7F, $0C, $3A, $20, $3E, $20, $1A, $60, $31
        .byte $A0, $38, $A0, $70, $8C, $09, $67, $1C, $5A, $1B, $56, $9B, $6A, $9C, $11, $72
        .byte $06, $48, $06, $7E, $06, $60, $46, $2D, $46, $6F, $46, $49, $86, $5E, $86, $0D
        .byte $35, $06, $79, $18, $6D, $06, $5F, $46, $45, $98, $3A, $86, $18, $60, $90, $00
        .byte $14, $09, $32, $0A, $28, $09, $06, $0A, $48, $09, $18, $09, $32, $0A, $28, $09
        .byte $06, $0A, $48, $09, $14, $48, $9A, $60, $06, $EA, $04, $EA, $02, $EA, $08, $EA
        .byte $06, $EA, $0A, $EA, $04, $EA, $02, $EA, $14, $48, $9A, $60, $08, $EA, $06, $EA
        .byte $06, $EA, $02, $EA, $08, $EA, $06, $EA, $0A, $EA, $0A, $EA, $1A, $48, $90, $60
        .byte $14, $09, $32, $0A, $28, $09, $06, $0A, $48, $09, $04, $EA, $14, $09, $32, $0A
        .byte $28, $09, $06, $0A, $48, $09, $12, $E0, $0E, $48, $D8, $09, $E1, $00, $D8, $0F
; --- Hand asm: bank1 $8CA0 record data ($8CA0-$8D20).
; Screen-record staging streams (interpreters ported in staging.rs);
; $8CB5 spawn record inside, ends at screen39 record $8D21 ($8523[39]).
        .byte $E2, $00, $D8, $09, $E3, $00, $D8, $0E, $0D, $E0, $0E, $08, $D8, $08, $AE, $0F
        .byte $0B, $E3, $00, $D8, $0F, $36, $40, $68, $00, $20, $4F, $22, $F8, $23, $F8, $23
        .byte $F8, $23, $F8, $23, $F8, $E1, $00, $20, $4F, $A0, $BF, $21, $F7, $91, $BB, $81
        .byte $B9, $A0, $A9, $21, $F5, $90, $A7, $81, $A5, $72, $06, $24, $F5, $23, $F7, $22
        .byte $4F, $21, $F8, $23, $F8, $23, $F8, $23, $F8, $23, $F8, $1C, $C0, $C2, $11, $84
        .byte $E1, $81, $E1, $F5, $41, $F2, $32, $86, $E1, $81, $E1, $F3, $41, $F8, $32, $F2
        .byte $41, $8A, $E1, $81, $E1, $F3, $32, $1A, $44, $C2, $19, $82, $80, $82, $91, $84
        .byte $80, $84, $91, $84, $80, $84, $80, $82, $95, $8C, $80, $83, $92, $87, $91, $82
        .byte $80
; --- Hand asm: bank1 $8D21 screen records ($8D21-$8D98).
; Records $8D21 (screen39, 20B), $8D35 (34B), $8D57 (66B); next $8D99.
        .byte $14, $48, $1A, $62, $32, $33, $3C, $35, $42, $31, $36, $33, $38, $35, $41, $31
        .byte $36, $31, $38, $33, $22, $40, $B1, $29, $96, $80, $74, $E2, $52, $E4, $92, $80
        .byte $74, $E2, $94, $80, $92, $80, $74, $E2, $54, $E4, $92, $80, $92, $91, $92, $82
        .byte $74, $E2, $72, $E2, $92, $91, $42, $70, $F0, $31, $A4, $00, $A2, $00, $A2, $01
        .byte $A2, $00, $A2, $01, $A1, $01, $D3, $81, $91, $02, $91, $00, $92, $01, $92, $00
        .byte $92, $01, $91, $01, $91, $01, $91, $01, $91, $00, $D4, $82, $82, $00, $82, $00
        .byte $82, $01, $D2, $81, $91, $02, $91, $01, $92, $00, $D4, $80, $A2, $00, $A2, $00
        .byte $A2, $02, $A2, $00, $A2, $01, $A1, $01
; --- Hand asm: bank1 $8D99 screen records ($8D99-$8ED7).
; Records $8D99/$8DB5/$8DD0/$8DF5/$8E14/$8E33/$8E62/$8E78/$8EA6; next $8ED8.
        .byte $1C, $E0, $A0, $39, $60, $E6, $61, $E6, $61, $E6, $61, $E6, $71, $4E, $7F, $4E
        .byte $7F, $4E, $7F, $4A, $6B, $E6, $61, $E6, $61, $E6, $61, $E6, $1B, $E0, $90, $19
        .byte $A0, $97, $9C, $F1, $83, $04, $96, $F1, $83, $04, $84, $04, $A4, $0F, $0F, $92
        .byte $F1, $96, $F1, $96, $F1, $A6, $9B, $25, $E0, $0F, $48, $D2, $00, $D2, $02, $80
        .byte $0F, $14, $D2, $00, $DE, $02, $D4, $04, $D6, $01, $90, $21, $F2, $21, $92, $22
        .byte $F3, $21, $92, $22, $F3, $21, $D2, $02, $D6, $04, $D4, $06, $1F, $68, $90, $64
        .byte $96, $80, $93, $80, $98, $80, $92, $80, $07, $3D, $12, $39, $20, $37, $32, $35
        .byte $98, $0F, $0A, $96, $80, $96, $80, $96, $80, $92, $80, $1F, $68, $90, $64, $96
        .byte $80, $93, $80, $98, $80, $92, $80, $07, $3D, $12, $39, $20, $37, $32, $35, $98
        .byte $0F, $0B, $96, $80, $96, $80, $96, $80, $92, $80, $2F, $00, $F1, $29, $94, $80
        .byte $96, $80, $92, $81, $34, $F6, $91, $82, $32, $F6, $32, $F6, $91, $0F, $12, $1C
        .byte $BD, $21, $BB, $31, $F6, $32, $F6, $32, $F6, $32, $F6, $32, $F6, $32, $F6, $24
        .byte $B3, $30, $F6, $11, $B3, $31, $F6, $96, $80, $16, $68, $90, $61, $98, $03, $98
        .byte $03, $98, $03, $94, $03, $96, $03, $96, $03, $98, $03, $92, $03, $96, $03, $2E
        .byte $E0, $0E, $48, $D2, $0C, $D2, $0A, $D6, $0C, $D4, $0A, $A2, $23, $D2, $0C, $D2
        .byte $0E, $D4, $0C, $D2, $0A, $D2, $0C, $D2, $0E, $D4, $0C, $A0, $21, $D2, $0A, $D6
        .byte $0C, $D4, $0E, $A4, $21, $D4, $0C, $D2, $0A, $D4, $0C, $D2, $0E, $26, $E0, $0E
        .byte $48, $D2, $0A, $D6, $01, $00, $3B, $D4, $02, $D4, $01, $D3, $08, $D1, $0A, $D4
        .byte $01, $00, $33, $D4, $0A, $D4, $0E, $E3, $00, $D8, $0A, $D2, $01, $00, $35, $D6
        .byte $0A, $D6, $0E, $0C, $E0, $0E, $48, $8E, $05, $D4, $09, $E2, $00, $DE, $0E
; --- Hand asm: bank1 $8ED8 screen records ($8ED8-$901C).
; Records $8ED8/$8EEE/$8F28/$8F5C/$8F6F/$8F9D/$8FAB/$8FCA/$8FDD/$8FF0; next $901D.
        .byte $16, $E0, $03, $48, $E1, $00, $D0, $00, $80, $4F, $F0, $2F, $E2, $00, $80, $4F
        .byte $F0, $2F, $E3, $00, $D0, $03, $1E, $E0, $0E, $48, $D2, $09, $95, $E2, $94, $E2
        .byte $94, $E2, $94, $E2, $94, $E2, $E2, $00, $99, $E2, $94, $E2, $94, $E2, $94, $E2
        .byte $94, $E2, $D5, $0E, $1C, $A0, $06, $48, $00, $37, $D4, $04, $20, $D4, $21, $D4
        .byte $D1, $02, $20, $D6, $21, $D6, $D1, $08, $76, $53, $D4, $0E, $D4, $80, $D4, $0F
        .byte $34, $E0, $F6, $39, $D6, $80, $F0, $21, $D2, $85, $D6, $80, $F0, $21, $D2, $86
        .byte $D4, $80, $F0, $21, $D2, $86, $D6, $80, $F0, $21, $D2, $85, $D2, $80, $F0, $21
        .byte $D2, $85, $D6, $80, $F0, $21, $D2, $84, $D6, $80, $F0, $21, $D2, $85, $D6, $80
        .byte $F0, $21, $D2, $86, $13, $60, $F0, $31, $D8, $81, $DA, $82, $8A, $B7, $74, $00
        .byte $84, $0F, $11, $DA, $81, $DA, $80, $2E, $E0, $06, $48, $00, $35, $D4, $04, $D2
        .byte $0A, $90, $E3, $91, $E3, $D1, $0C, $D2, $0D, $DC, $80, $D4, $0D, $DA, $00, $D2
        .byte $07, $30, $E1, $31, $E1, $31, $E1, $31, $E1, $31, $E1, $31, $E1, $31, $E1, $31
        .byte $E1, $31, $E1, $31, $E1, $0E, $E0, $00, $48, $DC, $02, $D4, $00, $E2, $00, $D7
        .byte $02, $D1, $06, $1F, $01, $C2, $11, $94, $90, $94, $91, $96, $90, $94, $91, $94
        .byte $92, $94, $90, $98, $92, $94, $90, $94, $91, $92, $0F, $12, $94, $90, $96, $90
        .byte $94, $90, $13, $E0, $80, $4D, $E1, $00, $A5, $0F, $0C, $D3, $0F, $E2, $00, $D8
        .byte $09, $E3, $00, $D8, $0E, $13, $E0, $80, $4D, $E1, $00, $A5, $0F, $0F, $D3, $0F
        .byte $E2, $00, $D8, $09, $E3, $00, $D8, $0E, $2D, $E0, $03, $48, $0A, $3F, $10, $3F
        .byte $22, $3D, $30, $3D, $48, $35, $06, $3B, $10, $3B, $20, $3B, $30, $37, $40, $37
        .byte $E2, $00, $DE, $02, $D1, $03, $D2, $02, $D1, $03, $D2, $02, $D1, $03, $D5, $05
        .byte $51, $0F, $0E, $D3, $0F
; --- Hand asm: bank1 $901D records + data ($901D-$912C).
; Records $901D (34B), $903F (10B) table-verified; $9049 last table record,
; following bytes are record/data blob (stream extents TBD by $C755 parse).
        .byte $22, $48, $1E, $62, $D2, $0D, $D4, $0C, $D2, $0B, $D2, $0C, $D2, $0D, $D2, $0E
        .byte $D2, $0D, $D4, $0E, $D4, $0D, $D2, $0E, $D2, $0D, $D4, $0C, $D2, $0B, $D6, $0C
        .byte $D4, $0D, $0A, $08, $90, $61, $E1, $00, $94, $03, $98, $03, $13, $E0, $01, $48
        .byte $E3, $00, $96, $21, $F2, $21, $92, $23, $82, $21, $70, $0F, $15, $D2, $0F, $BB
        .byte $DC, $74, $FC, $BC, $14, $CB, $BC, $24, $2B, $44, $FC, $7C, $34, $FB, $6C, $44
        .byte $0B, $01, $0B, $54, $FC, $4C, $34, $02, $04, $FB, $2B, $1C, $F4, $04, $FC, $3C
        .byte $54, $FB, $2B, $74, $A4, $FC, $2C, $64, $59, $CB, $F4, $34, $FC, $0C, $74, $19
        .byte $00, $29, $BB, $F4, $44, $BC, $C4, $89, $7B, $F4, $64, $7C, $E4, $0C, $99, $5B
        .byte $F4, $74, $6C, $F4, $0C, $59, $1B, $D9, $F4, $24, $4C, $F4, $04, $0C, $09, $7B
        .byte $B6, $59, $54, $55, $14, $3C, $F4, $14, $0C, $09, $7B, $F6, $06, $19, $24, $95
        .byte $1C, $4B, $01, $1B, $B4, $0C, $09, $7B, $F6, $16, $19, $04, $65, $06, $25, $CB
        .byte $74, $1C, $09, $7B, $F6, $26, $A9, $15, $FB, $44, $1C, $09, $8B, $56, $B6, $95
        .byte $39, $FB, $0B, $24, $1C, $09, $9B, $E6, $E5, $49, $36, $9B, $14, $1C, $09, $AB
        .byte $B6, $E5, $29, $25, $29, $36, $2B, $01, $3B, $04, $2C, $09, $AB, $35, $66, $E5
        .byte $19, $65, $19, $66, $3B, $04, $2C, $09, $AB, $55, $36, $2C, $B5, $19, $85, $09
        .byte $56, $4B, $04, $2C, $09, $AB, $75, $5C, $95, $19, $35, $36, $15, $09, $56, $4B
        .byte $04, $2C, $19, $8B, $75, $8C, $65, $19, $25, $56, $15, $09, $46, $5B, $04, $2C
; --- Hand asm: bank1 $912D data blob + $93AC routine ($912D-$93FF).
        .byte $0B, $19, $5B, $85, $3C, $29, $3C, $45, $19, $25, $56, $15, $19, $36, $5B, $14
        .byte $2C, $0B, $29, $5B, $75, $3C, $09, $02, $A9, $25, $66, $15, $09, $36, $6B, $14
        .byte $2C, $39, $7B, $55, $3C, $29, $3C, $85, $56, $25, $09, $26, $8B, $09, $2C, $39
        .byte $8B, $45, $AC, $75, $66, $15, $00, $09, $16, $9B, $09, $2C, $39, $8B, $55, $8C
        .byte $75, $76, $25, $09, $BB, $09, $2C, $39, $9B, $55, $3C, $25, $75, $46, $5B, $05
        .byte $09, $BB, $19, $1C, $39, $9B, $85, $15, $3B, $55, $16, $9B, $0E, $CB, $09, $1C
        .byte $0B, $01, $CB, $65, $8B, $25, $CB, $09, $15, $AB, $19, $0C, $FB, $35, $FB, $8B
        .byte $15, $09, $45, $8B, $09, $0C, $FB, $01, $FB, $9B, $35, $09, $55, $7B, $19, $FB
        .byte $FB, $8B, $55, $09, $55, $8B, $09, $2B, $01, $CB, $27, $FB, $1B, $01, $1B, $55
        .byte $09, $45, $0E, $01, $7B, $09, $1B, $35, $3B, $B7, $FB, $85, $09, $55, $6B, $26
        .byte $0B, $55, $06, $1B, $07, $02, $67, $19, $17, $CB, $A5, $09, $55, $6B, $06, $05
        .byte $06, $35, $47, $1B, $37, $09, $97, $7B, $B5, $19, $45, $7B, $26, $15, $67, $4B
        .byte $C7, $29, $D7, $15, $09, $55, $AB, $15, $57, $8B, $67, $5B, $47, $A7, $09, $45
        .byte $BB, $05, $67, $FB, $7B, $37, $19, $77, $09, $35, $CB, $05, $67, $0B, $01, $FB
        .byte $6B, $C7, $09, $15, $EB, $05, $77, $0E, $07, $FB, $4B, $D7, $09, $FB, $0B, $05
        .byte $B7, $FB, $1B, $97, $4B, $09, $CB, $24, $0C, $15, $C7, $DB, $97, $6B, $09, $AB
        .byte $44, $0C, $25, $B7, $15, $AB, $A7, $6B, $09, $8B, $54, $1C, $35, $A7, $45, $6B
        .byte $16, $87, $6B, $19, $6B, $74, $1C, $25, $A7, $35, $A6, $15, $67, $6B, $09, $4B
        .byte $84, $00, $2C, $15, $77, $55, $B6, $35, $57, $5B, $19, $2B, $B4, $2C, $15, $37
        .byte $85, $B6, $55, $47, $2B, $49, $0E, $D9, $03, $1C, $2C, $17, $95, $86, $F9, $19
        .byte $5B, $C4, $2C, $1B, $1C, $B5, $16, $69, $26, $A5, $8B, $D4, $1C, $2B, $1C, $B5
        .byte $19, $E6, $45, $7B, $E4, $1C, $3B, $2C, $85, $19, $55, $D6, $7B, $F4, $04, $0C
        .byte $5B, $9C, $03, $0C, $65, $C6, $7B, $F4, $14, $6B, $05, $75, $09, $3C, $45, $A6
        .byte $7B, $19, $A8, $54, $6B, $35, $59, $25, $3C, $15, $A6, $6B, $19, $B8, $54, $7B
        .byte $15, $19, $A5, $2C, $96, $6B, $19, $C8, $54, $8B, $19, $85, $06, $35, $1C, $36
        .byte $44, $4B, $29, $D8, $34, $1C, $7B, $19, $F5, $03, $54, $06, $04, $4B, $19, $68
        .byte $29, $58, $24, $2C, $7B, $09, $E5, $7C, $24, $3B, $04, $09, $78, $09, $08, $09
        .byte $58, $24, $2C, $7C, $00, $85, $FC, $0C, $2B, $14, $09, $78, $29, $58, $14, $3C
        .byte $6B, $FC, $BC, $44, $09, $F8, $08, $04, $4C, $7B, $00, $39, $3C, $2B, $FC, $34
        .byte $09, $F8, $08, $5C, $7B, $79, $3B, $34, $BC, $34, $09, $F8, $6C, $7B, $79, $2B
        .byte $54, $AC, $34, $09, $E8, $7C, $8B, $59, $4B, $44, $AC, $34, $09, $D8, $8C, $9B
        .byte $01, $AB, $34, $9C, $24, $19, $D8, $2C, $24, $2C, $FB, $4B, $01, $34, $8C, $24
        .byte $19, $04, $C8, $2C, $44, $1C, $FB, $6B, $24, $83, $39, $14, $B8, $2C, $14, $2B
        .byte $14, $0C, $FB, $9B, $8C, $54, $A8, $3C, $04, $02, $2B, $24, $FB, $9B, $8C, $54
        .byte $88, $5C, $04, $4B, $14, $FB, $9B, $9C, $44, $78, $6C, $04, $4B, $14, $FB, $9B
        .byte $9C, $44, $68, $7C, $5B, $14, $FB, $8B, $BC, $34, $48, $AC, $1B, $01, $24, $0C
        .byte $FB, $8B, $CC, $24, $38, $CC, $4B, $0C, $FB, $7B, $EC, $14, $18, $FC, $2B, $1C
        .byte $84, $84, $86, $86, $84, $85, $86, $87, $B3, $B4, $B5, $B6, $B5, $B6, $B7, $B8
        .byte $B7, $B8, $F4, $F4, $AF, $B0, $B1, $B2, $AD, $AE, $F4, $F4, $AB, $AC, $F4, $F4
        .byte $FE, $FE, $FE, $FE, $7E, $7E, $7E, $7E, $BA, $BB, $BC, $BD, $52, $8F, $C9
; $93AC:
        asl a
        tay
        lda $6000,y
        sta $0E
        lda $6001,y
        sta $0F
        ldy #$00
        rts
        .res $45, $FF
; --- Hand asm: bank1 $9400 dispatch/data tables + $95AD rts ($9400-$95AD).
; Word tables ($96xx/$95AD/$984E/$9631/$986C enemy init/update ptrs) + byte tables.
        .byte $39, $96, $47, $96, $5A, $96, $34, $96, $3E, $96, $64, $96, $39, $96, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $41, $81, $49, $42, $93, $00
        .byte $00, $00, $00, $00, $03, $03, $03, $08, $03, $00, $00, $08, $02, $02, $03, $04
        .byte $03, $03, $04, $04, $00, $04, $0C, $12, $12, $18, $0C, $0E, $12, $04, $03, $03
        .byte $04, $08, $00, $02, $00, $AD, $95, $20, $96, $AD, $95, $AD, $95, $AD, $95, $AD
        .byte $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $4E, $98, $4E, $98, $25
        .byte $96, $25, $96, $4E, $98, $AD, $95, $AD, $95, $AD, $95, $AD, $95, $31, $96, $31
        .byte $96, $31, $96, $31, $96, $31, $96, $31, $96, $31, $96, $31, $96, $AD, $95, $4E
        .byte $98, $AD, $95, $AD, $95, $6C, $98, $4E, $98, $AD, $95, $00, $00, $1E, $D9, $59
        .byte $D9, $91, $D9, $47, $DA, $0C, $DA, $2B, $DA, $CF, $DA, $53, $DB, $98, $AB, $E9
        .byte $AB, $53, $DB, $15, $DC, $4F, $DC, $DF, $D6, $DF, $D6, $8F, $D7, $E1, $D7, $42
        .byte $D8, $88, $D8, $C2, $D8, $72, $99, $72, $99, $72, $99, $15, $9A, $15, $9A, $72
        .byte $99, $72, $99, $72, $99, $C3, $98, $31, $9B, $94, $9B, $7E, $98, $B5, $9B, $2F
        .byte $99, $4F, $99, $00, $00, $40, $40, $40, $C2, $C1, $81, $94, $C2, $80, $90, $84
        .byte $10, $10, $81, $C2, $02, $92, $84, $84, $40, $44, $85, $C5, $48, $89, $45, $85
        .byte $C6, $C2, $00, $51, $C3, $83, $00, $50, $02, $30, $30, $30, $41, $40, $40, $42
        .byte $40, $31, $31, $42, $30, $30, $40, $40, $31, $41, $41, $41, $30, $41, $41, $41
        .byte $A2, $A2, $61, $61, $A1, $40, $30, $00, $41, $51, $30, $40, $00, $0F, $0F, $04
        .byte $02, $01, $01, $01, $01, $01, $01, $80, $01, $01, $01, $01, $01, $01, $01, $01
        .byte $03, $80, $80, $80, $80, $80, $80, $80, $80, $01, $01, $01, $01, $85, $00, $80
        .byte $05, $96, $86, $96, $46, $46, $46, $06, $40, $96, $06, $40, $90, $90, $06, $06
        .byte $90, $06, $06, $06, $90, $00, $00, $00, $00, $00, $00, $00, $00, $06, $96, $06
        .byte $06, $00, $00, $00, $00, $DD, $F0, $12, $F1, $3A, $F1, $C2, $EF, $91, $EF, $91
        .byte $EF, $F2, $EF, $7E, $F1, $D2, $EF, $D2, $EF, $7E, $F1, $00, $00, $00, $00, $27
        .byte $F0, $27, $F0, $AD, $95, $B9, $F0, $A8, $F0, $A8, $F0, $47, $EF, $A4, $9C, $A4
        .byte $9C, $A4, $9C, $65, $9D, $69, $9D, $6F, $9C, $6F, $9C, $6F, $9C, $F1, $9D, $AD
        .byte $95, $F6, $9D, $FB, $9D, $0C, $9E, $AD, $95, $43, $9C, $00, $00
; $95AD: type33 init body = rts (ported enemy_init_dispatch)
        rts
; --- Hand asm: bank1 $95AE data + $9620 init bodies ($95AE-$96EA).
        .byte $AE, $AA, $AE, $84, $00, $0D, $F6, $00, $00, $02, $01, $02, $01, $03, $01, $01
        .byte $00, $00, $00, $00, $59, $97, $7B, $97, $6D, $97, $6D, $97, $89, $97, $A9, $97
        .byte $C0, $97, $AD, $95, $AD, $95, $01, $03, $EA, $EC, $05, $07, $F2, $F4, $01, $03
        .byte $EA, $0B, $05, $09, $F2, $F4, $F6, $F8, $F6, $F8, $FA, $F5, $E6, $E8, $EA, $EC
        .byte $EE, $F0, $F2, $F4, $0F, $11, $17, $19, $25, $27, $0F, $11, $13, $15, $25, $27
        .byte $1B, $1D, $1F, $21, $25, $27, $1B, $23, $1F, $21, $25, $27, $1B, $23, $1F, $21
        .byte $F5, $F5, $DE, $E0, $E2, $E0, $D6, $D8, $DA, $DC, $D0, $D2, $D0, $D4, $25, $27
        .byte $FC, $FE
; $9660 table bytes FF 01 FC 04 sit between routines (below, inline).
; $9620:
        lda #$11
        sta $AF,x
        rts
; $9625:
        lda $2A,x
        sta $05DD
        clc
        adc #$60
        sta $05DC
        rts
; $9631:
        dec $AF,x
        rts
; $9634:
        jsr $9EB2
        bne b9639
b9639:
        lda #$FE
        sta $0584,x
        inc $0584,x
        inc $0584,x
        jmp $96FF
; $9647:
        ldy #$04
        inc $044C,x
        lda $044C,x
        and #$10
        beq b9655
        ldy #$FC
b9655:
        sty $77,x
        jmp $96FF
; $965A:
        jsr $96EB
        jmp $9639
; $9660 table:
        .byte $FF, $01, $FC, $04
; $9664:
        jsr $96EB
        lda $12
        lsr a
        bcc b9680
        lda #$80
        sta $ED
        lda $0584,x
        bmi b967d
        beq b9680
        dec $0584,x
        dec $0584,x
b967d:
        inc $0584,x
b9680:
        lda $044C,x
        bmi b96b4
        bne b96b1
        ldy $0458,x
        lda $9662,y
        sta $0584,x
        ldy $0452,x
        lda $77,x
        clc
        adc $965F,y
        sta $77,x
        ldy #$02
        cmp #$00
        bmi b96a2
        dey
b96a2:
        sty $66,x
        and #$3F
        cmp #$20
        bne b96b4
        lda #$FF
        sta $044C,x
        bne b96b4
b96b1:
        dec $044C,x
b96b4:
        jsr $96FF
        ldy $044C,x
        dey
        bpl b96ea
        lda $045E,x
        tax
        lda $B6,x
        cmp #$01
        bne b96ea
        lda $4E,x
        sbc $072C
        ldy #$00
        jsr $E94C
        ldy #$03
b96d3:
        lda $04,y
        sta $00,y
        dey
        bpl b96d3
        ldx $10
        jsr $E469
        jsr $E9F9
        bcc b96ea
        lda #$00
        sta $87,x
b96ea:
        rts
; --- Hand asm: bank1 $96EB/$96FF/$970D/$9718 routines ($96EB-$9754).
; $96EB:
        ldy #$02
        lda $77,x
        bmi b96f2
        dey
b96f2:
        tya
        cmp $66,x
        beq b96ea
        pla
        pla
        inc $0584,x
        inc $0584,x
; $96FF:
        jsr $DED4
        lda $CA
        and #$FC
        beq b970d
        lda #$00
        sta $87,x
        rts
b970d:
        jsr $9718
        jsr $E48A
        jmp $E3B9
        .byte $40, $00
; $9718:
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
        sta $00
        lda $CE
        sta $01
        sta $0203,y
        pla
        tay
        lda $6EAD,y
        pha
        lda $6EB6,y
        sta $03
        ldy $66,x
        sty $02
        .byte $19, $15, $97
        ldy $97,x
        sta $0202,y
        pla
        sta $0201,y
        jmp ($0E)
; --- Hand asm: bank1 $9755 routines ($9755-$984D).
; $9755 table bytes (00 02 00 FE) + overlap head FE A5 12 kept as data:
        .byte $00, $02, $00, $FE, $A5, $12
; $975B:
        and #$30
        lsr a
        lsr a
        lsr a
        lsr a
        tax
        lda $0200,y
        adc $9755,x
        sta $0200,y
        ldx $10
        lda $12
        asl a
        asl a
        asl a
        asl a
        asl a
        and #$80
        .byte $19, $02, $02
        bne b9785
        lda $12
        asl a
        asl a
        asl a
        sec
        rol a
        asl a
        and #$43
b9785:
        sta $0202,y
        rts
; $9789:
        lda $040E,x
        pha
        lda $045E,x
        beq x9794
        sta $03
x9794:
        lda #$00
        sta $C9
        sta $040E,x
        ldx #$48
        jsr $F0D7
        pla
        sta $040E,x
        rts
; $97A4 table bytes:
        .byte $02, $82, $C2, $42
; $97A8:
        lda $12
        lsr a
        lsr a
        and #$03
        ldy $66,x
        dey
        bne x97b6
        eor #$03
x97b6:
        tay
        lda $97A5,y
        ldy $97,x
        sta $0202,y
        rts
; $97C0:
        lda $12
        and #$04
        sta $00
        lda #$F6
        clc
        adc $00
        sta $0201,y
        ldx #$02
        lda $12
        and #$08
        bne b97d8
        ldx #$C2
b97d8:
        stx $00
        ldx $10
        lda $66,x
        cmp #$01
        bne b97e8
        lda $00
        eor #$40
        sta $00
b97e8:
        lda $00
        sta $0202,y
        rts
; $97EE overlap bytes (pla; $97EF table base):
        .byte $28, $D8, $00, $00
; $97F2:
        ldy #$05
b97f4:
        lda $87,y
        beq b97fd
        dey
        bpl b97f4
        rts
b97fd:
        sta $045E,y
        lda #$05
        sta $87,y
        lda $4E,x
        sty $00
        ldy $60,x
        adc $97EF,y
        ldy $00
        sta $54,y
        ldy $60,x
        lda $3C,x
        adc $97EF,y
        ldy $00
        sta $42,y
        lda $2A,x
        adc #$05
        sta $30,y
        lda $1A,x
        adc #$00
        sta $20,y
        sty $00
        lda $60,x
        sta $66,y
        tay
        lda $97ED,y
        ldy $00
        sta $77,y
        lda #$E8
        sta $0584,y
        lda $A1,x
        cmp #$14
        bne b984d
        lda #$01
        sta $045E,y
b984d:
        rts
; --- Hand asm: bank1 $984E dedup + $986D body + $987B routine ($984E-$98C0).
; $984E:
        ldy #$05
b9850:
        cpy $10
        beq b9860
        lda $B6,y
        beq b9860
        lda $A1,y
        cmp $A1,x
        beq b9864
b9860:
        dey
        bpl b9850
        rts
b9864:
        tya
        tax
        jsr $DD3D
        ldx $10
        rts
; $986D:
        lda #$01
        sta $AF,x
        lsr a
        sta $60,x
        lda $2A,x
        adc #$3F
        sta $81,x
        rts
; $9877 overlap head bytes (php/sed/table) kept as data:
        .byte $08, $F8, $FB, $FC
; $987B:
        jsr $DA02
        lda $A8,x
        and #$08
        beq b988c
        jsr $DAC7
        inc $2A,x
b988c:
        lda $A8,x
        and #$03
        beq b9895
        jsr $E8EB
b9895:
        jsr $DEB8
        lda $A8,x
        and #$04
        beq b98b2
        lda $051B,x
        and #$01
        tay
        lda $987C,y
        sta $057E,x
        jsr $DC91
        lda $987A,y
        sta $71,x
b98b2:
        lda #$30
        sta $00
        sta $02
        jsr $DECE
        jsr $DE3D
        jmp $D6C1
; --- Hand asm: bank1 $98C1 routines ($98C1-$994E).
; $98C1:
        php
        sed
        jsr $DA02
        jsr $D6C1
        jsr $DE3D
        lda $71,x
        pha
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $60,x
        iny
        tya
        cmp $60,x
        bne b98e0
        asl $71,x
b98e0:
        jsr $DEB8
        pla
        sta $71,x
        lda $29
        clc
        adc #$10
        cmp $2A,x
        bne b9901
        lda $0504,x
        bne b9901
        lda #$A0
        sta $0504,x
        jsr $DC91
        lda $98C1,y
        sta $71,x
b9901:
        lda $A8,x
        and #$04
        beq b9910
        jsr $DAC1
        lda $A8,x
        and #$03
        beq b992a
b9910:
        lda $81,x
        beq b991f
        lda #$20
        sta $00
        lda #$03
        sta $02
        jmp $DECE
b991f:
        inc $81,x
        jsr $E8EB
        jsr $DEB8
        jmp $DEB8
b992a:
        sta $81,x
        rts
; $992D:
        bpl b991f
        lda $05C9
        bne b994e
        jsr $9B31
        bcs b994e
        ldx $00
        dec $C2,x
        lda #$22
        sta $A1,x
        ldy $60,x
        lda $992C,y
        sta $71,x
        lda #$A0
        sta $2A,x
        ldx $10
b994e:
        rts
; --- Hand asm: bank1 $994F routines + $9A03 table ($994F-$9A12).
; $994F:
        lda #$08
        sta $0504,x
        jsr $DA02
        jsr $DE3D
        jsr $E563
        jsr $D6C1
        jsr $9B22
        jsr $DEBE
        lda $A8,x
        and #$04
        beq b996f
        jmp $DAC1
b996f:
        rts
; $9970 (bpl +0 overlap entry to $9972):
        bpl b9972
b9972:
        lda $81,x
        beq b99eb
        and #$01
        bne b9980
        jsr $EF11
        jsr $E558
b9980:
        lda $0504,x
        bne b99eb
        lda $A1,x
        cmp #$19
        bcc b99c9
        jsr $DBCE
        bcs b99c6
        txa
        sta $045E,y
        lda $66,y
        sta $0452,y
        lda $81,x
        lsr a
        sta $0458,y
        tax
        lda $9970,x
        ldx $10
        adc $2A,x
        sta $30,y
        lda $051B,x
        and #$10
        ldx $0458,y
        beq b99b7
        lda #$F0
b99b7:
        sta $0584,y
        ldx $10
        lda #$20
        sta $044C,y
        lda #$06
        sta $87,y
b99c6:
        jmp $99EE
b99c9:
        inc $81,x
        lda $81,x
        cmp #$03
        beq b99ee
        cmp #$05
        bcs b99ee
        cmp #$04
        bne b99e6
        lda $A1,x
        cmp #$15
        beq b99e6
        jsr $97F2
        lda #$05
        sta $81,x
b99e6:
        lda #$10
        sta $0504,x
b99eb:
        jmp $99F2
b99ee:
        lda #$00
        sta $81,x
b99f2:
        lda #$16
        ldy $A1,x
        cpy #$14
        beq b99fe
        cpy #$19
        bcc b9a00
b99fe:
        lda #$60
b9a00:
        jmp $9A22
; $9A03 table:
        .byte $03, $01, $01, $03, $07, $0F, $07, $03, $3F, $3F, $1F, $3F, $3F, $7F, $3F, $3F
; --- Hand asm: bank1 $9A13 routines ($9A13-$9B09).
; $9A13:
        php
        sed
        jsr $9AD1
        lda #$1E
        ldy $A1,x
        cpy #$18
        bne b9a22
        lda #$37
b9a22:
        sta $05E5
        asl a
        sta $05E6
        jsr $DE3D
        jsr $D6C1
        jsr $DEBE
        lda $A8,x
        and #$04
        beq b9a3b
        jsr $DAC1
b9a3b:
        jsr $9B0A
        jsr $DC91
        lda $0F
        clc
        adc $05E5
        cmp $05E6
        bcc b9a6b
        lda $0F
        adc #$50
        cmp #$A0
        bcs b9a64
        lda $A1,x
        cmp #$18
        bcs b9a61
        lda $81,x
        bne b9a61
        jsr $9A82
b9a61:
        jsr $DC91
b9a64:
        lda $9A13,y
        asl a
        sta $71,x
        rts
; $9A6B:
b9a6b:
        ldy $A1,x
        lda $99F7,y
        inc $AF,x
        and $AF,x
        bne b9aab
        lda $051B,x
        and $99EF,y
        bne b9a82
        lda #$E0
        sta $AF,x
b9a82:
        ldy #$01
        lda $A1,x
        cmp #$14
        beq b9aa2
        cmp #$17
        beq b9aa4
        cmp #$18
        beq b9aa4
        lda $051B,x
        lsr a
        bcs b9a9e
        and #$02
        tay
        iny
        bne b9aa4
b9a9e:
        lda $17
        bne b9aa4
b9aa2:
        iny
        iny
b9aa4:
        sty $81,x
        lda #$18
        sta $0504,x
b9aab:
        lda #$00
        sta $71,x
        lda $A7
        and #$03
        bne b9ace
        lda $0742
b9ab8:
        beq b9abe
        lda $70
        bne b9ac9
b9abe:
        ldy #$04
        lda $12
        and #$40
        bne b9ac8
        ldy #$FC
b9ac8:
        tya
b9ac9:
        sta $71,x
        asl a
        ror $71,x
b9ace:
        rts
; $9ACF table bytes:
        .byte $04, $03
; $9AD1:
        lda $81,x
        beq b9b04
        lda $0504,x
        bne b9b04
        inc $81,x
        ldy $A1,x
        lda $81,x
        cmp $9AB8,y
        beq x9b05
        cmp #$02
        bne b9aff
        jsr $EF11
        jsr $E558
        lda $A1,x
        cmp #$18
        bne b9aff
        jsr $DBCE
        bcs b9aff
        lda #$07
        sta $87,y
b9aff:
        lda #$05
        sta $0504,x
b9b04:
        rts
x9b05:
        lda #$00
        sta $81,x
        rts
; --- Hand asm: bank1 $9B0A routines ($9B0A-$9B93).
; $9B0A:
        lda $043E,x
        beq b9b1e
        dec $043E,x
        bpl b9b1a
        inc $043E,x
        inc $043E,x
b9b1a:
        sta $71,x
        pla
        pla
b9b1e:
        jmp $9B22
b9b21:
        rts
; $9B22:
        lda $A8,x
        and #$03
        bne b9b21
        jmp $DEB8
; $9B2A:
        jsr $30E0
        bne x9b30
x9b30:
        sed
        lda $12
        and #$7F
        bne b9b44
        lda $A1,x
        sta $0D
        ldx #$05
b9b3d:
        lda $B6,x
        beq b9b48
        dex
        bpl b9b3d
b9b44:
        ldx $10
        sec
        rts
; $9B48:
b9b48:
        inc $B6,x
        lda #$FF
        .byte $9D, $BC, $00
        lda #$03
        .byte $9D, $C2, $00
        lda #$1E
        sta $A1,x
        lda $051B,x
        and #$01
        tay
        lda $0D
        cmp #$21
        bne b9b66
        iny
        iny
b9b66:
        lda $072C
        adc $9B2D,y
        sta $4E,x
        lda $072A
        adc #$00
        sta $3C,x
        lda #$20
        sta $2A,x
        sta $057E,x
        jsr $DC91
        lda #$01
        sta $1A,x
        lsr a
        sta $040E,x
        sta $AF,x
        sta $71,x
        sta $0444,x
        stx $00
        ldx $10
        clc
        rts
; --- Hand asm: bank1 $9B94 routines ($9B94-$9C42).
; $9B94:
        jsr $DA02
        lda $2A,x
        cmp $29
        bcc b9ba7
        ldy $60,x
        lda $9B2A,y
        sta $71,x
        jsr $DAC7
b9ba7:
        jsr $DEC8
        jsr $DEB8
        jsr $DE40
        jmp $D6C1
; $9BB3 table bytes:
        .byte $FF, $01
; $9BB5:
        lda $AF,x
        bne b9bee
        ldy $60,x
        bne b9bca
        lda $2A,x
        clc
        adc $9BB3,y
        sta $2A,x
        lda $0504,x
        bne b9c35
b9bca:
        lda $2A,x
        clc
        adc $9BB3,y
        sta $2A,x
        lda #$05
        sta $0504,x
        lda $81,x
        sec
        sbc $2A,x
        bne b9be6
        lda #$80
        sta $0504,x
        jmp $9C2C
b9be6:
        cmp #$40
        bne b9c3d
        lda #$01
        sta $AF,x
b9bee:
        lda $C9
        bne b9c3d
        lda $2A,x
        adc #$08
        sta $05
        lda $81,x
        sec
        sbc $2A,x
        sta $07
        lda $CD
        sta $04
        lda #$08
        sta $06
        jsr $E9A2
        jsr $E9F9
        bcc b9c1e
        lda #$00
        sta $AF,x
        lda #$01
        sta $0504,x
        lda #$10
        sta $ED
        bne b9c2c
b9c1e:
        jsr $E975
        jsr $E9F9
        bcc b9c29
        jsr $E2EF
b9c29:
        jmp $9C3D
b9c2c:
        lda $60,x
        eor #$01
        sta $60,x
        jmp $9C3D
b9c35:
        lda $2A,x
        sec
        sbc $9BB3,y
        sta $2A,x
b9c3d:
        jsr $DE40
        jmp $D6C1
; --- Hand asm: bank1 $9C43 routines ($9C43-$9D58).
; $9C43:
        lda $12
        and #$10
        lsr a
        lsr a
        lsr a
        lsr a
        adc #$03
        sta $81,x
        jsr $9CA4
        lda $91,x
        clc
        adc #$08
        tay
        lda $2A,x
        adc #$10
        sta $00
        lda $CD
        sta $01
        ldx #$38
        lda $12
        and #$08
        bne b9c6c
        ldx #$4A
b9c6c:
        jmp $F0D7
; $9C6F:
        ldy #$0C
        lda $81,x
        beq b9c7d
        cmp #$01
        bne b9c8b
        ldy #$08
        bne b9c8b
b9c7d:
        ldy #$00
        lda $71,x
        beq b9c8b
        lda $12
        and #$08
        beq b9c8b
        ldy #$04
b9c8b:
        tya
        ldy $91,x
        tax
        jsr $F1F4
        jmp $F0D7
; $9C95 table:
        .byte $24, $1E, $24, $2A, $30, $36, $04, $F8, $FC, $08, $00, $01, $00, $01, $01
; $9CA4:
        lda $02
        sta $D9
        lda $81,x
        cmp #$02
        bne b9cb8
        lda $0504,x
        cmp #$08
        lda $81,x
        bcs b9cb8
        lsr a
b9cb8:
        sta $05E4
        tax
        lda $9C95,x
        cpx #$00
        bne b9cd4
        ldx $10
        ldy $71,x
        beq b9cd4
        ldy #$24
        lda $12
        and #$08
        beq b9cd3
b9cd1:
        ldy #$1E
b9cd3:
        tya
b9cd4:
        ldx $10
        ldy $91,x
        tax
        jsr $F1F4
        jsr $F1F4
        stx $0D
        ldx $10
        lda $C9
        bne x9d56
        lda $05E4
        beq x9d56
        cmp #$01
        bne b9cf6
        lda $02
        eor #$03
        sta $02
b9cf6:
        lda $00
        sec
        sbc #$18
        sta $00
        lda $05E4
        cmp #$03
        bcc b9d08
        lda $2A,x
        sta $00
b9d08:
        lda $05E4
        tax
        dex
        lda $9C9F,x
        tax
        lda $D9
        cmp #$01
        bne b9d19
        inx
        inx
b9d19:
        tya
        pha
        lda $9C9B,x
        ldx $10
        ldy $0504,x
        cpy #$03
        bcc b9d2c
        cpy #$0D
        bcs b9d2c
        asl a
b9d2c:
        clc
        adc $01
        sta $01
        pla
        tay
        ldx $0D
        jsr $F0D7
        lda $05E4
        clc
        adc #$01
        and #$03
        bne x9d56
        lda #$F3
        ldx $D9
        cpx #$02
        beq b9d50
        lda #$0C
        iny
        iny
        iny
        iny
b9d50:
        adc $01FB,y
        sta $01FB,y
x9d56:
        ldx $10
        rts
; --- Hand asm: bank1 $9D59 routines ($9D59-$9E09).
; $9D59 head/table bytes (read via $9D59,x/$9D5C,x/$9D5F,x below):
        .byte $10, $12, $14, $00, $02, $11, $0D, $F0, $FB, $F3, $10, $05, $A9, $F6, $D0, $02, $A9, $F5, $8D, $E6, $95
; $9D6E:
        lda #$00
        sta $0D
        lda $02
        sta $D9
        lda $A8,x
        and #$04
        beq b9d91
        lda $71,x
        beq b9d91
        clc
        adc #$08
        tay
        lda #$08
        cpy #$11
        bcc b9d8b
        lsr a
b9d8b:
        and $12
        bne b9d91
        inc $0D
b9d91:
        ldy $81,x
        dey
        sty $0E
        ldy $91,x
        ldx #$16
        lda $0D
        bne b9da0
        ldx #$1A
b9da0:
        jsr $F1F4
        jsr $F1F4
        lda $C9
        bne b9dee
        ldx $0E
        bmi b9dee
        bne b9dbc
        lda $02
        eor #$03
        sta $02
        lda $03
        ora #$80
        sta $03
b9dbc:
        lda $9D59,x
        tax
        jsr $F0D7
        lda $2A,x
        ldx $0E
        clc
        adc $9D5C,x
        sta $01F8,y
        sta $01FC,y
        lda $D9
        lsr a
        bcc b9ddb
        txa
        clc
        adc #$03
        tax
b9ddb:
        lda $9D5F,x
        pha
        clc
        adc $01FB,y
        sta $01FB,y
        pla
        clc
        adc $01FF,y
        sta $01FF,y
b9dee:
        ldx $10
        rts
; $9DF1:
        lda #$3C
        jmp $F0CC
; $9DF6:
        lda #$44
        jmp $F0CC
; $9DFB:
        lda $057E,x
        ldx #$40
        cmp #$02
        bmi b9e06
        inx
        inx
b9e06:
        jmp $F0D7
; $9E09 shared rts:
        rts
; --- Hand asm: bank1 $9E0A routines + FF run ($9E0A-A000).
; $9E0A table bytes (adc $9E0A,x below):
        .byte $FF, $01
; $9E0C:
        lda $040E,x
        beq b9e15
        and #$03
        sta $03
b9e15:
        lda $C9
        and #$08
        .byte $D0, $EE
        lda #$00
        sta $00
        lda $81,x
        sec
        sbc $2A,x
        sta $02
b9e26:
        cmp #$05
        bcc b9e32
        inc $00
        sec
        sbc #$05
        jmp $9E26
b9e32:
        sta $01
        ldy $91,x
        tya
        clc
        adc #$14
        sta $0F
        lda $2A,x
        sta $0200,y
        lda #$62
        sta $0201,y
        lda $02
        bne b9e53
        tya
        clc
        adc #$04
        sta $0F
        jmp $9E70
b9e53:
        lda $0200,y
        clc
        adc $00
        sta $0204,y
        lda $01
        beq b9e6b
        dec $01
        lda $0204,y
        clc
        adc #$01
        sta $0204,y
b9e6b:
        lda #$64
        sta $0205,y
b9e70:
        lda $12
        and #$10
        asl a
        asl a
        ora $03
        sta $0202,y
        sta $0206,y
        lda $CD
        sta $0203,y
        sta $0207,y
        iny
        iny
        iny
        iny
        cpy $0F
        bne b9e53
        ldy $91,x
        lda $AF,x
        beq b9eaf
        lda $12
        and #$20
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        tax
        lda $0203,y
        clc
        adc $9E0A,x
        sta $0207,y
        clc
        adc $9E0A,x
        sta $0203,y
b9eaf:
        ldx $10
        rts
; $9EB2:
        lda $ED
        ora #$40
        sta $ED
        rts
        .res $147, $FF
; --- Hand asm: bank1 $A000 pointer tables ($A000-$A0FD).
; $A000: 63-word idx2 main record-pointer table; $A07E: 63-word extra table.
        .byte $6C, $A2, $3E, $A3, $98, $A3, $DC, $A3, $1E, $A3, $B6, $A5, $62, $A3, $B8, $A3
        .byte $B6, $A5, $A4, $A4, $62, $A3, $C0, $A4, $3E, $A3, $1E, $A3, $B8, $A3, $D4, $A4
        .byte $08, $A4, $96, $8C, $96, $8C, $32, $A4, $58, $A4, $EC, $A4, $F6, $A5, $08, $A4
        .byte $08, $A4, $32, $A4, $9B, $A5, $6C, $A2, $6C, $A2, $6E, $A2, $6E, $A2, $6E, $A2
        .byte $6E, $A2, $6E, $A2, $2B, $A5, $2B, $A5, $7E, $A5, $5F, $A5, $15, $A5, $98, $A2
        .byte $98, $A2, $98, $A2, $98, $A2, $98, $A2, $98, $A2, $98, $A2, $98, $A2, $15, $A5
        .byte $3B, $A5, $3B, $A5, $3B, $A5, $15, $A5, $DC, $A2, $DC, $A2, $DC, $A2, $DC, $A2
        .byte $DC, $A2, $05, $A5, $05, $A5, $BA, $A2, $BA, $A2, $BA, $A2, $BA, $A2, $D8, $71
        .byte $DA, $71, $EB, $71, $FA, $71, $18, $72, $23, $72, $37, $72, $44, $72, $56, $72
        .byte $68, $72, $73, $72, $80, $72, $8D, $72, $9C, $72, $E5, $72, $BA, $72, $CA, $72
        .byte $AB, $72, $AB, $72, $D9, $72, $E2, $72, $C5, $72, $23, $72, $28, $72, $4D, $72
        .byte $5B, $72, $D8, $71, $D8, $71, $D8, $71, $66, $73, $66, $73, $D8, $71, $D8, $71
        .byte $D8, $71, $EE, $72, $F9, $72, $D8, $71, $4B, $73, $11, $73, $4E, $73, $4E, $73
        .byte $D8, $71, $D8, $71, $D8, $71, $D8, $71, $D8, $71, $D8, $71, $1C, $73, $25, $73
        .byte $2A, $73, $35, $73, $42, $73, $7E, $73, $7E, $73, $D8, $71, $D8, $71, $D8, $71
        .byte $D8, $71, $D8, $71, $D8, $71, $D8, $71, $D8, $71, $D8, $71, $2A, $29
; --- Hand asm: bank1 $A0FE data ($A0FE-$A26B).
; Byte tables + zero run preceding first idx2 record $A26C.
        .byte $28, $2A, $2B, $27, $2D, $2D, $30, $2F, $2F, $30, $33, $36, $30, $32, $34, $36
        .byte $3B, $39, $3A, $39, $3C, $3C, $41, $3F, $3F, $3C, $40, $36, $36, $2F, $30, $34
        .byte $33, $28, $2C, $3E, $44, $3A, $C3, $7F, $A5, $A5, $80, $80, $80, $80, $80, $80
        .byte $80, $80, $BA, $80, $80, $3C, $40, $3A, $31, $32, $2E, $2A, $00, $00, $44, $09
        .byte $4B, $10, $4E, $03, $47, $03, $45, $0E, $50, $04, $45, $14, $54, $16, $54, $03
        .byte $47, $0F, $52, $0D, $51, $10, $52, $16, $58, $0A, $0B, $4E, $89, $CB, $08, $4A
        .byte $92, $D2, $2D, $30, $29, $28, $00, $07, $17, $00, $40, $00, $40, $00, $40, $00
        .byte $40, $3C, $00, $00, $39, $08, $30, $33, $2E, $30, $32, $00, $01, $C1, $02, $C2
        .byte $03, $C3, $04, $C4, $05, $C5, $06, $C6, $07, $C7, $08, $C8, $09, $C9, $0A, $CA
        .byte $0B, $CB, $0C, $CC, $0D, $CD, $0E, $CE, $0F, $16, $D6, $17, $D7, $18, $D8, $19
        .byte $D9, $62, $63, $64, $28, $29, $2A, $2B, $06, $C8, $06, $C8, $06, $C8, $06, $C8
        .byte $0F, $00, $00, $65, $5A, $6F, $70, $71, $72, $73, $00, $00, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        .byte $40, $40, $80, $42, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $11
        .byte $00, $00, $80, $80, $40, $40, $40, $40, $40, $00, $FC, $FC, $FC, $FC, $FC, $FF
        .byte $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF
        .byte $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF
        .byte $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF
        .byte $FF, $FD, $FC, $FF, $FF, $FD, $FC, $FF, $FF, $40, $3F, $4E, $FF, $44, $43, $FF
        .byte $FF, $FC, $FC, $FF, $FF, $4C, $4B, $FF, $42, $50, $4F, $FF, $FF, $54, $53, $FF
        .byte $FF, $FC, $FC, $FF, $5E, $FD, $FE, $5A, $FF, $FF, $FC, $66, $FF, $FD, $FE, $FF
        .byte $62, $FF, $FC, $FF, $FF, $FC, $FC, $FF, $FF, $FC, $FC, $FF, $FF, $FC
; --- Hand asm: bank1 $A26C idx2 records ($A26C-$A431).
; Records $A26C/$A26E/$A298/$A2BA/$A2DC/$A31E/$A33E/$A362/$A398/$A3B8/$A3DC/$A408; next $A432.
        .byte $02, $00, $10, $C0, $C3, $11, $D4, $02, $DE, $03, $D4, $04, $D8, $03, $D2, $02
        .byte $DC, $03, $1A, $44, $C2, $19, $82, $80, $82, $91, $84, $80, $84, $91, $84, $80
        .byte $84, $80, $82, $95, $8C, $80, $83, $92, $87, $91, $82, $80, $22, $48, $1E, $62
        .byte $D2, $0D, $D4, $0C, $D2, $0B, $D2, $0C, $D2, $0D, $D2, $0E, $D2, $0D, $D4, $0E
        .byte $D4, $0D, $D2, $0E, $D2, $0D, $D4, $0C, $D2, $0B, $D6, $0C, $D4, $0D, $22, $40
        .byte $B1, $21, $96, $80, $74, $E2, $52, $E4, $92, $80, $74, $E2, $94, $80, $92, $80
        .byte $74, $E2, $54, $E4, $92, $80, $92, $91, $92, $82, $74, $E2, $72, $E2, $92, $91
        .byte $42, $70, $F0, $31, $A4, $00, $A2, $00, $A2, $01, $A2, $00, $A2, $01, $A1, $01
        .byte $D3, $81, $91, $02, $91, $00, $92, $01, $92, $00, $92, $01, $91, $01, $91, $01
        .byte $91, $01, $91, $00, $D4, $82, $82, $00, $82, $00, $82, $01, $D2, $81, $91, $02
        .byte $91, $01, $92, $00, $D4, $80, $A2, $00, $A2, $00, $A2, $02, $A2, $00, $A2, $01
        .byte $A1, $01, $20, $E0, $0D, $48, $D6, $0C, $A2, $2F, $D6, $0B, $92, $27, $D6, $0A
        .byte $A2, $2F, $90, $2F, $80, $2F, $D6, $09, $72, $27, $D6, $08, $D2, $05, $00, $39
        .byte $DC, $06, $24, $E0, $06, $48, $D8, $05, $02, $35, $D6, $84, $00, $3F, $12, $3D
        .byte $D6, $83, $22, $35, $D6, $0A, $A0, $21, $90, $21, $D2, $0B, $A0, $27, $90, $25
        .byte $D8, $0C, $A0, $29, $DC, $0D, $36, $E0, $03, $48, $00, $33, $10, $33, $20, $33
        .byte $30, $33, $E1, $00, $D0, $02, $81, $E1, $81, $E1, $82, $E1, $81, $E1, $82, $E1
        .byte $81, $E1, $D2, $03, $DC, $02, $81, $E1, $81, $E1, $82, $E1, $81, $E1, $82, $E1
        .byte $81, $E1, $D2, $03, $0C, $33, $10, $33, $20, $33, $30, $33, $20, $E0, $0E, $48
        .byte $D2, $0B, $D5, $00, $D3, $02, $D2, $03, $D2, $00, $D8, $09, $D4, $0B, $D6, $09
        .byte $D8, $00, $94, $E2, $91, $E2, $D5, $09, $D8, $0B, $D4, $0E, $24, $E0, $05, $48
        .byte $DE, $00, $F0, $21, $D2, $04, $D5, $00, $F0, $22, $D3, $04, $D8, $00, $F0, $22
        .byte $D3, $03, $D7, $05, $D8, $00, $F0, $22, $D3, $05, $D3, $00, $F0, $21, $D2, $06
        .byte $2C, $E0, $0E, $48, $D4, $0B, $D4, $00, $D4, $02, $D2, $04, $D2, $06, $D6, $04
        .byte $D2, $02, $D2, $00, $D2, $0A, $D2, $0C, $D4, $0A, $D2, $00, $D2, $02, $D2, $04
        .byte $D2, $06, $D6, $04, $D2, $02, $D2, $00, $D4, $0B, $D4, $0E, $2A, $E0, $06, $48
        .byte $00, $3D, $DA, $04, $D2, $02, $D2, $08, $D6, $0E, $E2, $00, $A5, $E1, $A1, $E1
        .byte $81, $08, $F0, $50, $81, $08, $A1, $E1, $A1, $E1, $D2, $0C, $D2, $08, $D8, $02
        .byte $00, $39, $D2, $04, $D2, $06
; --- Hand asm: bank1 $A432 idx2 records ($A432-$A59A).
; Records $A432/$A458/$A4A4/$A4C0/$A4D4/$A4EC/$A505/$A515/$A52B/$A53B/$A55F/$A57E; next $A59B.
        .byte $26, $E0, $0E, $48, $D4, $09, $D4, $02, $00, $33, $10, $33, $04, $37, $D8, $08
        .byte $D8, $0C, $D9, $0E, $02, $08, $F0, $50, $B0, $E1, $01, $08, $B0, $E1, $D3, $0C
        .byte $D5, $09, $D8, $0C, $D4, $0E, $4C, $E0, $06, $48, $D8, $00, $F0, $21, $D2, $05
        .byte $D2, $00, $F0, $21, $D2, $05, $D2, $00, $F0, $21, $D2, $04, $D2, $00, $F0, $21
        .byte $D2, $04, $D2, $00, $F0, $21, $D2, $03, $D2, $00, $F0, $21, $D2, $03, $D4, $00
        .byte $F0, $21, $D2, $03, $D2, $00, $F0, $21, $D2, $04, $D2, $00, $F0, $21, $D2, $04
        .byte $D2, $00, $F0, $21, $D2, $05, $D2, $00, $F0, $21, $D2, $05, $D2, $00, $F0, $21
        .byte $D2, $06, $1C, $E0, $06, $48, $DA, $04, $D2, $02, $D2, $00, $66, $51, $64, $51
        .byte $64, $51, $66, $51, $64, $51, $64, $51, $D8, $02, $D2, $04, $D2, $06, $14, $E0
        .byte $0E, $48, $D4, $09, $D8, $02, $DE, $04, $D4, $02, $D4, $09, $DA, $00, $DA, $09
        .byte $D6, $0E, $18, $60, $0E, $48, $D4, $08, $94, $F1, $94, $F1, $94, $F1, $94, $F1
        .byte $94, $F1, $D4, $0E, $D8, $08, $E3, $00, $DC, $0E, $19, $60, $0E, $48, $E2, $00
        .byte $D4, $00, $AC, $B7, $51, $F4, $52, $F4, $52, $F4, $D3, $01, $D2, $02, $80, $0F
        .byte $06, $D4, $0F, $10, $01, $C2, $11, $96, $90, $98, $90, $92, $90, $98, $90, $98
        .byte $90, $92, $90, $16, $E0, $F1, $39, $DC, $83, $D2, $85, $D2, $83, $D2, $81, $E2
        .byte $00, $DC, $83, $D4, $81, $D6, $83, $D2, $81, $10, $E0, $F0, $39, $D8, $81, $D8
        .byte $82, $DC, $83, $D8, $84, $DC, $85, $D8, $86, $24, $E0, $F1, $39, $D8, $83, $D2
        .byte $85, $D2, $87, $D2, $85, $D2, $83, $D2, $81, $DC, $83, $D4, $81, $D6, $83, $D2
        .byte $85, $D2, $83, $D2, $81, $D4, $83, $D2, $85, $D2, $83, $D2, $81, $1F, $E0, $06
        .byte $48, $00, $37, $D4, $84, $D2, $82, $10, $31, $20, $31, $D2, $0C, $D2, $0E, $D8
        .byte $0A, $D4, $80, $D4, $0A, $E3, $00, $AC, $0F, $13, $D2, $0F, $1D, $E0, $06, $48
        .byte $00, $37, $D4, $84, $D2, $82, $10, $31, $20, $31, $D2, $0C, $D2, $0E, $D8, $0A
        .byte $D4, $80, $D4, $0A, $A2, $0F, $0E, $D2, $0F
; --- Hand asm: bank1 $A59B idx2 records ($A59B-$A5F5).
; Records $A59B/$A5B6; next $A5F6.
        .byte $1B, $E0, $06, $48, $00, $37, $D4, $84, $D2, $82, $10, $31, $20, $31, $D2, $0C
        .byte $A0, $2D, $90, $2D, $DE, $80, $A3, $0F, $0E, $D1, $0F, $40, $E0, $03, $48, $D4
        .byte $00, $80, $4B, $F0, $2B, $06, $3F, $10, $3F, $24, $3B, $30, $33, $40, $33, $82
        .byte $4F, $F0, $2F, $26, $33, $30, $33, $40, $33, $04, $31, $10, $31, $86, $4F, $F0
        .byte $2F, $04, $3B, $10, $3B, $22, $37, $30, $37, $40, $37, $8A, $4B, $F0, $2B, $04
        .byte $37, $10, $37, $22, $33, $30, $33, $40, $33, $D6, $03
; --- Hand asm: bank1 $A5F6 last-record data blob ($A5F6-$A7F5).
; Final $A000-table record $A5F6 + following blob (stream extents TBD).
        .byte $56, $E0, $03, $48, $D4, $00, $80, $4B, $F0, $2B, $02, $37, $10, $37, $22, $33
        .byte $32, $31, $40, $31, $86, $4D, $F0, $2D, $02, $39, $10, $39, $20, $39, $32, $33
        .byte $40, $33, $DA, $03, $D4, $01, $D2, $0E, $A0, $27, $03, $08, $F0, $50, $A0, $E2
        .byte $01, $08, $A0, $E2, $D4, $0B, $A0, $E2, $A1, $E2, $81, $E4, $81, $E4, $D1, $00
        .byte $80, $4B, $F0, $2B, $00, $33, $10, $33, $20, $31, $30, $31, $08, $37, $10, $37
        .byte $22, $35, $30, $35, $D2, $83, $FB, $7B, $FC, $FC, $7C, $FB, $6B, $FC, $FC, $8C
        .byte $FB, $6B, $FC, $FC, $8C, $FB, $5B, $FC, $FC, $9C, $FB, $7B, $FC, $5C, $1B, $FC
        .byte $FB, $8B, $FC, $2C, $5B, $DC, $FB, $9B, $FC, $8B, $0C, $0B, $AC, $6B, $01, $EB
        .byte $01, $1B, $EC, $CB, $9C, $5B, $19, $6B, $29, $2B, $29, $1B, $DC, $DB, $9C, $4B
        .byte $39, $4B, $01, $29, $1B, $49, $EC, $EB, $8C, $4B, $39, $01, $5B, $19, $01, $0B
        .byte $19, $0B, $19, $EC, $0B, $C9, $0B, $8C, $3B, $01, $39, $AB, $49, $EC, $0B, $09
        .byte $8B, $09, $3B, $7C, $01, $4B, $2C, $1B, $01, $19, $6B, $39, $DC, $1B, $C9, $2B
        .byte $6C, $19, $9B, $39, $01, $6B, $09, $DC, $1B, $09, $6B, $09, $2B, $09, $3B, $5C
        .byte $29, $8B, $39, $1B, $01, $4B, $09, $DC, $1B, $09, $0B, $49, $0B, $29, $0B, $09
        .byte $3B, $5C, $29, $01, $2B, $01, $9B, $16, $2B, $19, $DC, $1B, $09, $0B, $09, $2B
        .byte $09, $0B, $09, $0B, $09, $0B, $09, $4B, $4C, $5B, $19, $9B, $16, $1B, $19, $EC
        .byte $1B, $09, $0B, $29, $0B, $29, $0B, $09, $0B, $09, $5B, $3C, $4B, $01, $29, $01
        .byte $3B, $01, $1B, $29, $1B, $09, $EC, $2B, $09, $2B, $09, $0B, $09, $2B, $09, $0B
        .byte $09, $5B, $3C, $2B, $01, $1B, $29, $1B, $01, $29, $0B, $01, $29, $01, $0B, $19
        .byte $DC, $2B, $49, $0B, $29, $0B, $09, $0B, $09, $6B, $2C, $1B, $19, $7B, $29, $1B
        .byte $19, $3B, $19, $CC, $AB, $09, $0B, $09, $0B, $09, $7B, $1C, $0B, $29, $6B, $29
        .byte $5B, $01, $2B, $19, $BC, $2B, $89, $0B, $09, $0B, $09, $7B, $1C, $39, $01, $4B
        .byte $01, $29, $5B, $19, $2B, $09, $BC, $2B, $09, $6B, $09, $0B, $09, $0B, $09, $7B
        .byte $1C, $29, $4B, $01, $AB, $19, $01, $1B, $19, $AC, $2B, $69, $0B, $09, $0B, $69
        .byte $2B, $2C, $29, $2B, $39, $5B, $19, $7B, $19, $AC, $5B, $09, $2B, $09, $6B, $09
        .byte $1B, $3C, $0B, $19, $1B, $01, $19, $0B, $19, $01, $1B, $01, $29, $1B, $01, $5B
        .byte $09, $BC, $0B, $29, $0B, $09, $0B, $49, $0B, $29, $0B, $09, $2B, $2C, $5B, $49
        .byte $4B, $06, $1B, $19, $5B, $09, $BC, $0B, $09, $0B, $09, $0B, $09, $4B, $09, $2B
        .byte $09, $0B, $09, $4B, $0C, $6B, $29, $7B, $39, $1B, $39, $AC, $1B, $09, $0B, $09
        .byte $0B, $49, $0B, $49, $0B, $09, $5B, $6B, $01, $3B, $19, $3B, $01, $3B, $39, $BC
        .byte $1B, $09, $0B, $09, $2B, $09, $6B, $09, $0B, $09, $0B, $29, $1B, $19, $9B, $29
        .byte $01, $6B, $39, $AC, $2B, $09, $0B, $A9, $0B, $09, $0B, $29, $02, $09, $1B, $29
; --- Hand asm: bank1 $A7F6 data blob end ($A7F6-$A932).
; Record-stream blob continuation; $FF run starts $A933.
        .byte $01, $6B, $39, $7B, $29, $BC, $2B, $09, $8B, $09, $0D, $03, $4D, $29, $1B, $0B
        .byte $19, $9B, $01, $2B, $01, $5B, $01, $0B, $BC, $2B, $A9, $0D, $09, $0B, $29, $5B
        .byte $FB, $0B, $19, $6B, $CC, $AB, $2D, $09, $0B, $09, $7B, $FB, $29, $5B, $DC, $3B
        .byte $69, $0D, $29, $0B, $29, $5B, $6B, $49, $5B, $01, $2B, $01, $1B, $DC, $3B, $09
        .byte $4B, $09, $0D, $09, $4B, $09, $5B, $6B, $09, $0E, $09, $01, $19, $09, $5B, $24
        .byte $FC, $0C, $2B, $49, $0B, $09, $03, $09, $0B, $29, $0B, $09, $5B, $6B, $49, $0B
        .byte $09, $1B, $01, $2B, $14, $FC, $1C, $6D, $03, $2D, $09, $0B, $09, $0B, $09, $0B
        .byte $09, $4B, $0C, $CB, $74, $FC, $3C, $1B, $09, $0B, $29, $0B, $29, $0B, $09, $0B
        .byte $09, $0B, $09, $4B, $0C, $1B, $38, $6B, $74, $AC, $83, $29, $0B, $09, $2B, $09
        .byte $0B, $09, $0B, $09, $0B, $09, $0B, $09, $3B, $1C, $1B, $38, $3B, $B4, $FC, $2C
        .byte $1B, $09, $0B, $49, $0B, $29, $0B, $09, $0B, $09, $2B, $2C, $1B, $38, $F4, $FC
        .byte $2C, $1B, $09, $2B, $09, $6B, $09, $0B, $09, $1B, $3C, $1B, $38, $94, $2C, $44
        .byte $FC, $0C, $1B, $E9, $2B, $2C, $5B, $56, $14, $4C, $04, $26, $04, $FC, $1C, $FB
        .byte $1B, $3C, $5B, $56, $14, $2C, $24, $1C, $06, $04, $FC, $2C, $CB, $7C, $5B, $56
        .byte $34, $0C, $64, $FC, $2C, $AB, $9C, $5B, $56, $34, $0C, $44, $FC, $5C, $2B, $0C
        .byte $4B, $AC, $BB, $FC, $FC, $FC, $3C, $BB, $FC, $FC, $FC, $3C, $BB, $FC, $FC, $FC
        .byte $3C, $BB, $FC, $FC, $FC, $3C, $BB, $FC, $FC, $FC, $3C, $BB, $FC, $FC, $FC, $3C
        .byte $BB, $FC, $FC, $FC, $3C, $BB, $FC, $FC, $FC, $3C, $BB, $FC, $FC, $FC, $3C, $BB
        .byte $FC, $FC, $FC, $3C, $BB, $FC, $FC, $FC, $3C, $BB, $FC, $FC, $FC, $3C, $BB, $FC
        .byte $FC, $FC, $3C, $BB, $FC, $FC, $FC, $3C, $BB, $FC, $FC, $FC, $3C
; --- Hand asm: bank1 $A933 FF padding ($A933-$AB32).
        .res $200, $FF
; --- Hand asm: bank1 $AB33 FF padding ($AB33-$AD32).
        .res $200, $FF
; --- Hand asm: bank1 $AD33 FF padding ($AD33-$AF32).
        .res $200, $FF
; --- Hand asm: bank1 $AF33 FF padding ($AF33-$B132).
        .res $200, $FF
; --- Hand asm: bank1 $B133 FF padding ($B133-$B332).
        .res $200, $FF
; --- Hand asm: bank1 $B333 FF padding ($B333-$B532).
        .res $200, $FF
; --- Hand asm: bank1 $B533 FF padding ($B533-$B732).
        .res $200, $FF
; --- Hand asm: bank1 $B733 FF padding ($B733-$B932).
        .res $200, $FF
; --- Hand asm: bank1 $B933 FF padding ($B933-$BB32).
        .res $200, $FF
; --- Hand asm: bank1 $BB33 FF padding ($BB33-$BD32).
        .res $200, $FF
; --- Hand asm: bank1 $BD33 FF padding ($BD33-$BF32).
        .res $200, $FF
; --- Hand asm: bank1 $BF33 FF remainder + $BF70 reset tail ($BF33-$BFFF).
        .res $3D, $FF
; $BF70 reset entry (RESET vector):
        sei
        cld
        ldx #$00
        stx $2000
        inx
bbf77:
        lda $2002
        bpl bbf77
        dex
        beq bbf77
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
        beq xbfcc
        lda $0769
xbfcc:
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

.segment "PRG2"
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
.incbin "build/rom.nes", $862F, $39E1

.segment "PRG3"
.incbin "build/rom.nes", $C010, $4000

.segment "PRG4"
.incbin "build/rom.nes", $10010, $4000

.segment "PRG5"
.incbin "build/rom.nes", $14010, $4000

.segment "PRG6"
.incbin "build/rom.nes", $18010, $4000

.segment "PRG7"
.incbin "build/rom.nes", $1C010, $7B
; --- Hand asm: $C07B NMI handler ($C07B-$C1B5).
; The head's two outward branches (to the $C060 save-tail and
; the $C077 plp/jmp tail, both before this block) are encoded
; as raw displacements; all other branches use local labels.
nmi:
        php
        bit $0100
        .byte $10, $DF             ; bpl $C060 (save regs tail)
        .byte $50, $F4             ; bvc $C077 (plp; jmp $A610)
        plp
        pha
        lda $FF
        and #$7C
        ora $0747
        sta $FF
        sta $2000
        lda $0727
        beq nmi_body
nmi_body:
        ldy #$00
        lda $FE
        and #$E0
        ldy $0726
        bne nmi_mask
        lda $FE
        ora #$18
        ora $0768
nmi_mask:
        sta $FE
        and #$E1
        sta $2001
        ldx $2002
        lda #$00
        sta $2005
        sta $2005
        sta $2003
        lda #$02
        sta $4014
        lda $07AE
        beq nmi_upload
        jsr $FD82
nmi_upload:
        lda $0725
        asl a
        tax
        lda $C03D,x
        sta $00
        lda $C03E,x
        sta $01
        jsr $D2EC
        lda #$3F
        sta $2006
        ldy #$00
        sty $2006
        sty $2006
        sty $2006
        lda $0768
        bne nmi_tail
        lda $FF
        sta $2000
        ldx $2002
        lda $FD
        sta $2005
        lda $FC
        sta $2005
nmi_tail:
        lda $FE
        sta $2001
        ldx $0725
        beq nmi_stream
        iny
        cpx #$01
        beq nmi_dec
        iny
        lda #$00
        cpx #$02
        bne nmi_store
nmi_dec:
        dec $0725
nmi_stream:
        ldx $C05D,y
        lda #$00
        sta $0301,x
        lda #$FF
        sta $0302,x
        lda $0725
nmi_store:
        sta $0725
        jsr $C1C1
        lda $F7
        sta $0744
        jsr $D346
        lda $DE
        beq nmi_c146
        lda $0763
        ora $0764
        bne nmi_after
nmi_c146:
        lda $0729
        beq nmi_after
        jsr $C1CD
nmi_after:
        lda $074C
        beq nmi_c164
        cmp #$02
        bcc nmi_exit
        lda $0524
        cmp #$03
        bcc nmi_c169
        cmp #$07
        bcs nmi_c169
        bcc nmi_exit
nmi_c164:
        lda $0524
        bne nmi_exit
nmi_c169:
        ldx #$0C
        dec $0500
        bpl nmi_loop1
        lda #$14
        sta $0500
        ldx #$18
nmi_loop1:
        lda $0501,x
        beq nmi_next
        dec $0501,x
nmi_next:
        dex
        bpl nmi_loop1
        .byte $EE, $12, $00       ; inc $0012 (absolute in ROM)
        ldx #$00
        ldy #$09
        lda $051A
        and #$02
        sta $00
        lda $051B
        and #$02
        eor $00
        clc
        beq nmi_ror_clear
        sec
nmi_ror_clear:
        ror $051A,x
        inx
        dey
        bne nmi_ror_clear
        jsr $D250
        jsr $C2CA
nmi_exit:
        lda $2002
        lda $FF
        ora #$80
        sta $FF
        sta $2000
        pla
        rti
; --- Hand asm: $C1B6 CHR-bank cycler + $C1CD walk check.
chr_cycle:
        lda $07AB
        clc
        adc #$D8
        sta $07AB
        bcc chr_cycle_done
        lda #$06
        jsr $FFCC
        jsr $9000
        jmp $FFC5
chr_cycle_done:
        rts
walk_check:
        jsr $FFC5
        lda $0736
        cmp #$0B
        bne walk_check_c220
        jsr $C1DD
        jmp $FFC9
walk_gate:
        jsr $CF30
        cmp #$01
        bne walk_gate_c206
        lda $056B
        cmp #$02
        bne walk_gate_c206
        lda $0561
        cmp #$06
        bne walk_gate_c206
        lda $3B
        cmp #$02
        bcc walk_gate_c206
        lda $0796
        lsr a
        bcc walk_gate_c206
        lda #$01
        sta $0524
        jmp $A7AB
walk_gate_c206:
        lda $0524
        beq walk_gate_c218
        lda $074C
        cmp #$02
        bcs walk_gate_c218
        jsr $D250
        jsr $968D
walk_gate_c218:
        lda $074C
        bne walk_gate_c233
        jmp $9D91
walk_check_c220:
        lda $0524
        ldy $0567
        bne walk_check_c23a
        jsr $D385
        .byte $56, $A2, $0F, $A3, $9C, $A1, $34, $A3 ; $D385 table
walk_gate_c233:
        cmp #$02
        .byte $B0, $0E              ; bcs $C245 (next routine)
        jmp $9D54
walk_check_c23a:
        jsr $D385
        .byte $99, $A1, $15, $A3, $29, $A3, $38, $A3 ; $D385 table
; --- Hand asm: $C245 router + $C258 copy helper + $C265 tables.
        cmp #$05
        .byte $B0, $D7              ; bcs $C220
        jsr $FFC9
        jmp $B082
; $C250:
        jsr $FFC9
        jsr $C258
        jmp $FFC5
; $C258: copy two ($0E),y bytes to $053E,x/$054C,x.
        lda ($0E),y
        sta $053E,x
        iny
        lda ($0E),y
        sta $054C,x
        inx
        rts
; $C265: $0600-page pointer table (16 words, $CF30 index).
        .byte $00, $06, $60, $06, $60, $06, $80, $06
        .byte $A0, $06, $20, $06, $60, $06, $60, $06
        .byte $80, $06, $A0, $06, $40, $06, $60, $06
        .byte $60, $06, $80, $06, $A0, $06, $C0, $06
; $C285/$C289/$C28D/$C291 mask tables.
        .byte $F7, $FB, $FD, $FE
        .byte $7F, $BF, $DF, $EF
        .byte $08, $04, $02, $01
        .byte $80, $40, $20, $10
; $C295: flag word at ($00),y from $C2B3, AND-mask by carry.
        jsr $C2B3
        bcc c295_alt
        and $C285,x
        sta ($00),y
        rts
c295_alt:
        and $C289,x
        sta ($00),y
        rts
; $C2A5: same fetch, AND only (no store).
        jsr $C2B3
        bcc c2a5_alt
        and $C28D,x
        rts
c2a5_alt:
        and $C291,x
        rts
; $C2B3: $CF30 index -> $C265 word -> $00/$01 ptr; bit select
; by $0561>>1 into ($00),y; returns byte in A.
        jsr $CF30
        asl a
        tay
        lda $C265,y
        sta $00
        lda $C266,y
        sta $01
        lda $0561
        lsr a
        tay
        lda ($00),y
        rts
; --- Hand asm: $C2CA stage-dispatch stub ($D385 table).
        ldy #$00
        sty $0727
        sty $0729
        jsr $D174
        jsr $D385
        .byte $4F, $C3, $E6, $C2, $1E, $C3, $27, $CB
        .byte $64, $C3, $8D, $C3, $10, $C4
; --- Hand asm: $C2E6 stage dispatch by $0736 ($D168 index).
        jsr $D168
        jsr $D385
        .byte $40, $CD, $B3, $CC, $49, $81, $F3, $87
        .byte $2D, $C7, $58, $85, $35, $CB, $A4, $C4
        .byte $EE, $C6, $3C, $CF, $2F, $C6, $CC, $D3
        .byte $8A, $C6, $2A, $A8, $EF, $C6, $B7, $8F
        .byte $4C, $CF, $97, $C3, $3E, $C6, $44, $C6
        .byte $EE, $C6, $0C, $C7, $FC, $CF, $B1, $81
        .byte $07, $82
; --- Hand asm: $C31E stage dispatch stub + $C33C target.
        jsr $D168
        jsr $D385
        .byte $22, $C7, $42, $D0, $1A, $C7, $EE, $C9
        .byte $1B, $CA, $22, $C7, $4D, $D0, $2D, $C7
        .byte $05, $CF, $85, $CA, $76, $FE, $3C, $C3
; $C33C:
        lda #$05
        jsr $FFCC
        jsr $FFB1
        lda #$80
        sta $0100
        lda #$00
        sta $076C
        rts
; --- Hand asm: $C34F routine + $C364 dispatch stub + tails.
        jsr $FFC5
        jsr $D293
        jsr $AA08
        lda #$03
        sta $0700
        inc $0760
        inc $076C
        rts
; $C364: stage dispatch stub ($D385 by $0736 via $D168).
        jsr $D168
        jsr $D385
        .byte $76, $C3, $CB, $C4, $3C, $CF, $7C, $C3
        .byte $2F, $C6, $82, $C3
; $C378/$C37C/$C382: bank-5 dispatch tails via $C388.
        jsr $C388
        jmp $8B50
        jsr $C388
        jmp $8B69
        jsr $C388
        jmp $8BBF
; $C388:
        lda #$05
        jmp $FFCC
; --- Hand asm: $C38D/$C397 dispatch stubs + $C3A5 body.
        jsr $D168
        jsr $D385
        .byte $19, $CD, $3C, $C3
        jsr $D15C
        jsr $D385
        .byte $A5, $C3, $B5, $C3, $E6, $C3, $ED, $C3
; $C3A5:
        lda #$0C
        sta $0725
        lda #$00
        sta $0760
        inc $0726
        jmp $C3E2
; --- Hand asm: $C3B5 copy routine + $C3E6/$C410 stubs.
        lda $076E
        jsr $FFB1
        jsr $D266
        ldy #$13
copy_loop1:
        lda $6958,y
        sta $0302,y
        dey
        bpl copy_loop1
        ldy #$07
copy_loop2:
        lda $07A1,y
        sta $0305,y
        dey
        bpl copy_loop2
        lda $0700
        clc
        adc #$D0
        sta $0314
        lda #$70
        sta $0501
inc_rts:
        inc $0738
        rts
; $C3E6:
        lda #$00
        sta $0726
        beq inc_rts
        lda $0501
        bne place_link
        inc $0736
place_link:
        lda #$50
        sta $29
        lda #$78
        sta $CC
        lda #$03
        sta $80
        lsr a
        sta $9F
        lsr a
        sta $C8
        sta $13
        sta $11
        sta $90
        jmp $EC02
; $C410: dispatch stub by $0738-series via $D15C.
        jsr $D15C
        jsr $D385
        .byte $A5, $C3, $B5, $C3, $E6, $C3, $1E, $C4
; $C41E:
        lda $0501
        bne c446_tail
        lda #$02
        ldy $0707
        beq c435_asl
        cpy #$03
        bcs c436_store
        ldy $056B
        cpy #$07
        bne c436_store
c435_asl:
        asl a
c436_store:
        sta $075F
        lda #$01
        sta $076C
        sta $076D
        lda #$07
        sta $0736
c446_tail:
        jmp $C3F5
; --- Hand asm: $C449 fixed streams + $C4A4 stub + tables.
; $C449 stream 1 ($3F00/$3F10 x4), $C458 stream 2 ($3F00 x32),
; $C47C stream 3 ($3F00 x16), $C490 stream 4 ($3F00 x16).
        .byte $3F, $00, $04, $0F, $30, $12, $16, $3F
        .byte $10, $04, $0F, $18, $36, $2A, $FF, $3F
        .byte $00, $20, $0F, $30, $29, $19, $0F, $30
        .byte $28, $17, $0F, $30, $28, $00, $0F, $30
        .byte $36, $21, $0F, $18, $36, $2A, $0F, $0F
        .byte $0F, $0F, $0F, $30, $16, $0F, $0F, $16
        .byte $27, $30, $FF, $3F, $00, $10, $14, $30
        .byte $12, $16, $14, $0F, $0F, $0F, $14, $0F
        .byte $0F, $0F, $14, $0F, $0F, $0F, $FF, $3F
        .byte $00, $10, $0F, $30, $12, $16, $0F, $07
        .byte $27, $37, $0F, $07, $16, $30, $0F, $3C
        .byte $1C, $0C, $FF
; $C4A4: tail stub.
        jmp $C722
; $C4A7/$C4AF overlay tables (rec[1]&$1C indexed, $C5DA tail).
        .byte $40, $83, $84, $4C, $40, $40, $40, $40
        .byte $00, $90, $A0, $20, $00, $00, $00, $00
        .byte $01, $03, $03, $04, $04, $05, $00, $00
        .byte $00, $00, $02, $00, $23, $85, $00, $A0
        .byte $A1, $85, $7E, $A0
; --- Hand asm: $C4CB screen-setup dispatcher ($C4CB-$C62E).
        lda #$30
        sta $2000
        lda #$0E
        jsr $FF9D
        jsr $FFC9
        lda $FF
        sta $2000
        jsr $D29C
        .byte $8D, $FD, $00         ; sta $FD (absolute in ROM)
        sta $0747
        sta $072A
        sta $072B
        sta $0732
        sta $0734
        sta $0733
        sta $0735
        sta $0763
        sta $0764
        ldy $0707
        bne c4cb_idx
        lda $0706
        cmp #$01
        bne c4cb_idx
        ldy #$04
c4cb_idx:
        lda $C4BD,y
        tay
        lda $C4C3,y
        sta $00
        lda $C4C4,y
        sta $01
        lda $C4C7,y
        sta $02
        lda $C4C8,y
        sta $03
        lda $0561
        asl a
        tay
        lda ($00),y
        sta $D4
        lda ($02),y
        sta $D6
        iny
        lda ($00),y
        sta $D5
        lda ($02),y
        sta $D7
        lda $075A
        pha
        cmp #$02
        bcc c4cb_551
        ldy #$00
        lda $D6
        clc
        adc ($D6),y
        sta $D6
        lda $D7
        adc #$00
        sta $D7
c4cb_551:
        pla
        beq c4cb_568
        ldy #$01
c4cb_556:
        tya
        ldy #$00
        cmp ($D6),y
        bcs c4cb_568
        tay
        lda ($D6),y
        and #$7F
        sta ($D6),y
        iny
        iny
        bne c4cb_556
c4cb_568:
        ldx #$40
        ldy #$02
        lda ($D4),y
        and #$70
        bne c4cb_574
        ldx #$42
c4cb_574:
        ldy #$D0
        sty $00
        txa
c4cb_579:
        ldy $00
        sta $5FFF,y
        sta $60CF,y
        sta $619F,y
        sta $626F,y
        dec $00
        bne c4cb_579
        ldy #$03
        lda ($D4),y
        sta $07AF
        lda #$00
        sta $072F
        sta $010A
        ldy #$03
        lda ($D4),y
        and #$07
        beq c4cb_5c2
        asl a
        tax
        dex
        dex
        lda $D4
        pha
        lda $D5
        pha
        lda $8000,x
        sta $D4
        lda $8001,x
        sta $D5
        jsr $C755
        jsr $C89D
        pla
        sta $D5
        pla
        sta $D4
c4cb_5c2:
        jsr $C755
        ldy #$01
        lda ($D4),y
        and #$1C
        lsr a
        lsr a
        tax
        dey
        sty $0717
        lda $C4AF,x
        sta $010A
        beq c4cb_5f9
c4cb_5da:
        jsr $C947
        ldy $010A
c4cb_5e0:
        lda $00
        lda $C4A7,x
        sta ($0E),y
        lda $00
        iny
        tya
        and #$0F
        bne c4cb_5e0
        inc $0717
        lda $0717
        cmp #$04
        bne c4cb_5da
c4cb_5f9:
        jsr $C89D
        lda #$03
        sta $071B
        lsr a
        sta $071F
        sta $0720
        lsr a
        sta $071C
        sta $0721
        sta $0740
        ldy $075C
        lda #$0F
        sta $0722
        lda $697B,y
        sta $0732
        sta $0733
        lda $6982,y
        sta $0734
        sta $0735
        jmp $C722
; --- Hand asm: $C62F tails + $C643 spawn-link + $C690 params.
        lda $076E
        jsr $FFB1
        jsr $FFC5
        jmp $8CE1
        jmp $FFC9
        inc $0736
        jmp $C68A
; $C643:
        jsr $FFC9
        lda $0561
        asl a
        asl a
        adc #$01
        ldy $0743
        cpy #$08
        bne c643_tay
        adc #$00
c643_tay:
        tay
        lda $6AFC,y
        lsr a
        lsr a
        sta $0561
        lda $6AFC,y
        and #$03
        sta $3B
        sta $072A
        clc
        adc #$01
        sta $0733
        sec
        sbc #$02
        cmp #$FF
        bne c643_679
        lda #$03
c643_679:
        sta $0732
c643_67c:
        ldx #$04
        stx $075C
        jsr $C690
        inc $0705
        jmp $C722
; $C68A:
        jsr $FFC5
        jmp $C67C
; $C690: scroll-parameter computation (x = index).
        lda $FD
        and #$F0
        sta $69B3,x
        lda $071F
        sta $69BA,x
        lda $072C
        and #$F0
        sta $69AC,x
        pha
        sec
        sbc #$60
        php
        ora #$10
        lsr a
        lsr a
        lsr a
        lsr a
        sta $6997,x
        and #$0E
        sta $6982,x
        lda $072A
        sta $69A5,x
        plp
        sbc #$00
        and #$03
        sta $6989,x
        sta $697B,x
        pla
        clc
        adc #$60
        php
        and #$E0
        lsr a
        lsr a
        lsr a
        lsr a
        sta $699E,x
        lda $072A
        plp
        adc #$01
        and #$03
        sta $6990,x
        lda $3B
        sta $05CC,x
        lda $4D
        and #$F0
        sta $05D3,x
        rts
; $C6EF:
        inc $0704
        lda #$01
        sta $19
        lda #$10
        sta $29
        lda #$02
        ldy $0707
        bne c6ef_store
        asl a
c6ef_store:
        sta $075F
        lda #$01
        sta $EE
        jmp $C72D
; $C70B:
        lda $071F
        sta $0720
        lda #$09
        sta $0736
        jmp $E030
; $C718:
        lda #$07
        sta $050E
        jmp $C72D
; --- Hand asm: $C722 tails + $C735 pattern table.
        lda #$00
        sta $073D
        inc $0726
        jmp $CF05
; $C72D:
        lda #$00
        sta $0726
        jmp $CF05
; $C735: tile-pattern table (32 bytes).
        .byte $C1, $83, $C1, $87, $C1, $8F, $C1, $9F
        .byte $C1, $BF, $C1, $7F, $C3, $FF, $C7, $FF
        .byte $E0, $03, $F0, $03, $F8, $03, $FC, $03
        .byte $FE, $83, $FF, $C3, $FF, $E3, $FF, $FF
; --- Hand asm: $C755 screen-record interpreter ($C755-$C818).
        lda #$00
        sta $010A
        sta $010B
        sta $0717
        ldy #$02
        lda ($D4),y
        and #$0F
        sta $0731
        lda ($D4),y
        and #$80
        sta $0486
        lda ($D4),y
        and #$70
        lsr a
        lsr a
        lsr a
        lsr a
        sta $010C
        lda #$04
        sta $072F
        jsr $C819
        ldy #$00
        lda ($D4),y
        sta $072E
c755_78a:
        ldy $072F
c755_78d:
        lda ($D4),y
        sta $0730
        jsr $C95C
c755_795:
        lda $010B
        lsr a
        lsr a
        lsr a
        lsr a
        sta $0717
        jsr $C947
        lda $010A
        cmp $010B
        beq c755_7c6
        bpl c755_7f0
        iny
        lda ($D4),y
        cmp #$0F
        bne c755_7b4
        iny
c755_7b4:
        iny
        cpy $072E
        bcc c755_78d
        dey
        lda ($D4),y
        cmp #$0F
        bne c755_7c2
        dey
c755_7c2:
        dey
        jmp $C7F0
c755_7c6:
        lda $0730
        and #$F0
        cmp #$D0
        bne c755_7e2
        iny
        lda ($D4),y
        pha
        and #$0F
        sta $0731
        pla
        and #$80
        sta $0486
        iny
        jmp $C7F0
c755_7e2:
        cpy $072E
        bcs c755_7f0
        iny
        lda ($D4),y
        cmp #$0F
        bne c755_7ef
        iny
c755_7ef:
        iny
c755_7f0:
        sty $072F
        lda $010B
        and #$0F
        sta $0A
        jsr $C82B
        inc $010B
        lda $010B
        cmp #$40
        beq c755_818
        lda $010A
        cmp $010B
        bpl c755_812
        jmp $C78A
c755_812:
        ldy $072F
        jmp $C795
c755_818:
        rts
; --- Hand asm: $C819 buffer-select helper + $C82B placement.
        lda $0707
        jsr $D385
        .byte $A3, $81, $47, $86, $47, $86, $67, $81
        .byte $67, $81, $7B, $81
; $C82B:
        lda $0731
        asl a
        tay
        ldx #$05
        lda $0486
        beq c82b_844
        lda $0A
        ora #$20
        sta $0A
        lda #$38
        ldx #$03
        jmp $C846
c82b_844:
        lda #$E0
c82b_846:
        sta $010E
        stx $010F
c82b_84c:
        sty $08
        ldx $010F
        lda $C735,y
        and $010E
        cpx #$00
        beq c82b_85f
c82b_85b:
        lsr a
        dex
        bne c82b_85b
c82b_85f:
        tay
        lda ($0C),y
        sta $0B
        ldy $0A
        cmp #$40
        beq c82b_878
        cmp #$42
        bne c82b_874
        lda ($0E),y
        cmp #$40
        bne c82b_878
c82b_874:
        lda $0B
        sta ($0E),y
c82b_878:
        tya
        clc
        adc #$10
        sta $0A
        ldy $08
        lsr $010E
        dec $010F
        bpl c82b_84c
        ldx #$05
        iny
        tya
        and #$01
        bne c82b_844
        ldy $0A
        lda $010D
        sta ($0E),y
        tya
        and #$0F
        sta $0A
        rts
; --- Hand asm: $C89D pairs interpreter + $C912/$C927 dispatch.
        lda #$00
        sta $0717
        sta $010A
        sta $0757
        sta $0758
        tay
        lda ($D4),y
        sta $072E
        iny
        lda ($D4),y
        and #$60
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        sta $D1
        lda #$04
        sta $072F
        ldy $072F
c89d_loop:
        lda ($D4),y
        sta $0730
        jsr $C988
        iny
        lda ($D4),y
        sta $0731
        iny
        sty $072F
        jsr $C95F
        lda $0730
        and #$F0
        cmp #$D0
        bne c89d_8e9
        cpy $072E
        bne c89d_loop
        rts
c89d_8e9:
        lda $0731
        and #$F0
        beq c89d_8f6
        jsr $C912
        jmp $C909
c89d_8f6:
        lda $0731
        cmp #$0F
        bne c89d_906
        jsr $C9A5
        inc $072F
        jmp $C909
c89d_906:
        jsr $C927
c89d_909:
        ldy $072F
        cpy $072E
        bne c89d_loop
        rts
; $C912: $D385 by $0707 (4-word table).
        ldx $0731
        lda $0707
        jsr $D385
        .byte $EE, $80, $86, $9B, $86, $9B, $EE, $80, $EE, $80, $EE, $80
; $C927: $D385 by $0707 (6-word table).
        ldx $0731
        lda $0707
        jsr $D385
        .byte $2F, $81, $CB, $9B, $CB, $9B, $2F, $81
        .byte $2F, $81, $2F, $81, $00, $D0
; $C93E:
        ldy #$70
        rts
; --- Hand asm: $C941 buffer-select cluster + $C989 helper.
        .byte $60, $61, $62
; $C944:
        ldy $0730
        tya
        pha
        lda $0717
        and #$03
        tay
        lda $C93C,y
        sta $0E
        lda $C940,y
        sta $0F
        pla
        tay
        rts
; $C95D:
        jsr $C988
        lda $0730
        and #$0F
        clc
        adc $010A
        sta $010A
        and #$0F
        pha
        lda $0730
        and #$F0
        sta $0730
        pla
        ora $0730
        sta $0730
        lda $010A
        lsr a
        lsr a
        lsr a
        lsr a
        sta $0717
        rts
; $C989:
        lda $0730
        and #$F0
        cmp #$E0
        bne c989_rts
        lda $0730
        and #$03
        asl a
        asl a
        asl a
        asl a
        sta $010A
        iny
        iny
        lda ($D4),y
        sta $0730
c989_rts:
        rts
; --- Hand asm: $C9A5 spawn routine + $C9ED tail.
        ldx #$05
spawn_scan:
        lda $B6,x
        beq spawn_found
        dex
        bpl spawn_scan
        inx
spawn_found:
        stx $10
        lda $0717
        sta $3C,x
        tax
        jsr $C2A6
        ldx $10
        cmp #$00
        beq spawn_done
        ror $BC,x
        lda $0730
        pha
        asl a
        asl a
        asl a
        asl a
        clc
        adc #$03
        sta $4E,x
        pla
        and #$F0
        clc
        adc #$20
        sta $2A,x
        lda #$01
        sta $1A,x
        sta $B6,x
        sta $A1,x
        sta $057E,x
        ldy $072F
        lda ($D4),y
        sta $AF,x
spawn_done:
        rts
        .byte $12, $16, $2A
; $C9ED:
        asl $20,x
        cmp $FF
        lda #$0A
        sta $80
        jsr $EBF0
        lda $12
        and #$03
        tax
        lda $C9EA,x
        sta $696F
        lda $050E
        bne c9ed_15
        lda #$0F
        sta $696F
        lda #$10
        jsr $FFB1
        inc $0736
c9ed_15:
        lda #$04
        sta $0725
        rts
; --- Hand asm: $CA1B stub + $CA24 reset routine + tails.
        jsr $D382
        rti
        .byte $81, $24, $CA, $72, $CA
; $CA24:
        ldx #$01
ca24_loop:
        jsr $CB18
        dex
        bpl ca24_loop
        lda #$00
        sta $074C
        sta $0524
        sta $0525
        sta $DE
        sta $048D
        ldy #$05
ca24_loop2:
        sta $05C3,y
        dey
        bpl ca24_loop2
        dec $0700
        bne ca6c
        lda #$02
        sta $E9
        lda #$F0
        sta $0501
        inc $0726
        inc $073D
        lda #$09
        jsr $CA17
        lda #$00
        sta $0775
        sta $0776
        sta $0756
        sta $0755
        rts
ca6c:
        lda #$06
        sta $076C
ca71:
        rts
; $CA72:
        lda #$00
        sta $0726
        lda $F7
        and #$10
        bne ca82
        lda $0501
        bne ca71
ca82:
        jmp $CF05
; --- Hand asm: $CA85 input-edge cluster + $CB18 helper.
        lda $F7
        and #$30
        asl a
        asl a
        sta $00
        lda $0744
        and #$30
        asl a
        asl a
        cmp $00
        beq ca85_f6
        bit $00
        bvc ca85_f7
        lda $079F
        cmp #$FF
        beq ca85_a6
        inc $079F
ca85_a6:
        ldx #$0F
        lda #$00
ca85_aa:
        sta $E0,x
        dex
        bpl ca85_aa
        ldy #$C0
ca85_b1:
        sta $0700,y
        iny
        bne ca85_b1
        lda $0488
        beq ca85_c4
        lda #$40
        sta $07B0
        jmp $CF05
ca85_c4:
        sta $0775
        sta $0776
        sta $0756
        sta $0755
        jsr $CF30
        cmp #$0F
        beq ca85_de
        lda #$00
        ldy #$01
        jmp $CAF0
ca85_de:
        jsr $C358
        lda #$00
        sta $0561
        sta $0701
        sta $075C
        lda #$01
        ldy #$02
ca85_f0:
        sta $076C
        sty $075F
ca85_f6:
        rts
ca85_f7:
        bpl ca85_f6
        lda #$10
        sta $EF
        ldy #$06
ca85_ff:
        lda $6974,y
        sta $0302,y
        dey
        bpl ca85_ff
        lda $0488
        eor #$01
        sta $0488
        asl a
        tay
        lda #$FA
        sta $0305,y
        rts
; $CB18:
        lda $0783,x
        asl a
        asl a
        asl a
        asl a
        asl a
        sec
        sbc #$01
        sta $0773,x
        rts
; $CB27:
        lda #$0E
        sta $076E
        jsr $C388
        jmp $C360
; --- Hand asm: $CB32 screen-link cluster ($CB32-$CC0E).
        .byte $3C, $4B
        jmp $C920
        .byte $FF
; $CB38:
        ldy $0748
        cpy #$FF
        bne cb38_42
        jmp $CC0F
cb38_42:
        lda $0706
        bne cb38_4b
        cpy #$00
        beq cb38_59
cb38_4b:
        lda $07AC
        ora $07AA
        ora $07AD
        bne cb38_59
        jsr $D03D
cb38_59:
        lda $6A3F,y
        and #$C0
        asl a
        rol a
        rol a
        sta $00
        tya
        sec
        sbc $00
        sta $0748
        lda $6A00,y
        asl a
        bcc cb38_b8
        lda #$00
        sta $07DB
        jsr $CC97
        lda $0748
        sec
        sbc #$2C
        lsr a
        sta $056B
        lda $0748
        sec
        sbc #$34
        sta $056C
        lda $0706
        sta $070A
        lda $6ABD,y
        pha
        and #$03
        sta $0706
        beq cb38_a5
        lda $056B
        clc
        adc #$04
        sta $056B
cb38_a5:
        pla
        lsr a
        lsr a
        and #$07
        sta $0707
        bne cb38_b2
        inc $0709
cb38_b2:
        lda #$00
        sta $0736
        rts
cb38_b8:
        lda $0706
        ora $0707
        ora $0748
        beq cb38_cd
        lda $07AC
        bne cb38_cd
        lda #$04
        sta $075F
cb38_cd:
        jsr $CC97
        lda $6ABD,y
        and #$60
        beq cb38_f2
        and #$20
        bne cb38_f8
        lda $0562
        cmp #$04
        bcc cb38_e4
        lsr a
        lsr a
cb38_e4:
        and #$01
        eor #$01
        sta $0701
        beq cb38_ef
        lda #$03
cb38_ef:
        sta $075C
cb38_f2:
        inc $0736
        jmp $CC40
cb38_f8:
        lda #$01
        sta $0701
        lda $075F
        cmp #$01
        bne cb38_f2
        sta $075C
        jsr $CC50
        lda #$11
        jmp $CC85
; --- Hand asm: $CC0F link routine + $CC97 helper.
        ldy $0706
        lda $73
        cmp $CB32,y
        lda #$00
        rol a
        sta $00
        lda $0563
        sec
        sbc #$04
        asl a
        adc $00
        tay
        lda $8409,y
        ldy #$3E
        sta $6A7E,y
        lda $73
        sta $6A00,y
        lda $74
        sta $6A3F,y
        jsr $CB59
        lda #$00
        sta $075F
        lda $6ABD,y
        and #$20
        bne cc0f_89
        lda $075C
        beq cc0f_89
        cmp #$03
        beq cc0f_89
cc0f_50:
        and #$01
        sta $0701
        lda #$70
        sta $4D
        ldx #$0B
        stx $0734
        ldx #$06
        stx $0735
        ldx #$00
        stx $FD
        stx $072C
        ldx $075C
        stx $3B
        stx $072A
        dex
        stx $0732
        inx
        inx
        stx $0733
        lda $6ABD,y
        asl a
        lda #$12
        bcc cc0f_85
        lda #$0C
cc0f_85:
        sta $0736
cc0f_88:
        rts
cc0f_89:
        lda $6ABD,y
        asl a
        bcc cc0f_88
        lda #$01
        sta $075C
        jmp $CC50
; $CC97:
        lda $6A7E,y
        pha
        and #$3F
        sta $0561
        pla
        asl a
        rol a
        rol a
        and #$03
        sta $075C
        and #$01
        sta $0701
        rts
; --- Hand asm: $CCAF link cluster + $CD1F stub.
ccaf_af:
        lda #$66
        bne ccaf_cc
        lda #$00
        sta $0709
        sta $075B
        ldy $0748
        lda $6A00,y
        bne ccaf_cc
        lda #$3D
        cmp $6A3F,y
        bne ccaf_af
        lda #$51
ccaf_cc:
        and #$7F
        sta $73
        lda $6A3F,y
        and #$3F
        sta $74
        lda $6ABD,y
        and #$40
        beq ccaf_f9
        ldx $0562
        cpx #$04
        bcs ccaf_ff
        inc $74
        ldx $5F
        lda $6A00,y
        asl a
        bcc ccaf_f2
        ldx $0562
ccaf_f2:
        dex
        beq ccaf_f9
        dec $74
        dec $74
ccaf_f9:
        jsr $FFC5
        jmp $CF05
ccaf_ff:
        inc $73
        ldx $5F
        lda $6A00,y
        asl a
        bcc cd0f
        lda $0562
        lsr a
        lsr a
        tax
cd0f:
        dex
        beq ccaf_f9
        dec $73
        dec $73
        jmp $CCF9
; $CD1F:
        jsr $D15C
        jsr $D385
        .byte $21, $CF, $05, $CF, $1F, $86
        .byte $FC, $A0, $00, $02, $00, $04, $05, $09
        .byte $09, $0A, $0A, $0A, $0A, $0B, $0C, $06
        .byte $00, $10, $20, $20, $30, $30, $30, $30
        .byte $40, $50, $60
; --- Hand asm: $CD40 boot-copy head + palette variant.
        ldy $0707
        lda $C4B7,y
        cmp #$01
        bne cd40_59
        ldy $0706
        beq cd40_59
        dey
        bne cd40_57
        ldy $070A
        beq cd40_59
cd40_57:
        lda #$02
cd40_59:
        sta $0769
        jsr $FFCC
        lda $0769
        ldy $0707
        cpy #$03
        bcc cd40_78
        lda $0706
        asl a
        asl a
        adc $056C
        tay
        lda $CD2A,y
        sta $070B
cd40_78:
        asl a
        sta $076E
        ldy $0707
        bne cd40_8a
        lda $0706
        cmp #$01
        bne cd40_8a
        ldy #$04
cd40_8a:
        lda $C4BD,y
        tay
        lda $CD23,y
        sta $00
        lda $CD24,y
        sta $01
        ldy #$00
cd40_9a:
        lda $88A0,y
        sta $7000,y
        iny
        bne cd40_9a
cd40_a3:
        lda $89A0,y
        sta $7100,y
        iny
        bne cd40_a3
cd40_ac:
        lda $8AA0,y
        sta $7200,y
        iny
        bne cd40_ac
cd40_b5:
        lda $8BA0,y
        sta $7300,y
        iny
        bne cd40_b5
        ldx $0706
        lda $CD27,x
        tax
        lda $8508,x
        sta $02
        lda $8509,x
        sta $03
cd40_cf:
        lda ($02),y
        sta $7C00,y
        iny
        bne cd40_cf
        inc $03
cd40_d9:
        lda ($02),y
        sta $7D00,y
        iny
        bne cd40_d9
        inc $03
cd40_e3:
        lda ($02),y
        sta $7E00,y
        iny
        bne cd40_e3
        inc $03
cd40_ed:
        lda ($02),y
        sta $7F00,y
        iny
        bpl cd40_ed
        ldy #$00
cd40_f7:
        lda ($00),y
        sta $6A00,y
        iny
        bne cd40_f7
        inc $01
cd40_e01:
        lda ($00),y
        sta $6B00,y
        iny
        bne cd40_e01
        inc $01
cd40_e0b:
        lda ($00),y
        sta $6C00,y
        iny
        cpy #$58
        bne cd40_e0b
        ldy #$00
cd40_e17:
        lda $800E,y
        sta $7919,y
        iny
        cpy #$E0
        bcc cd40_e17
        lda $0707
        cmp #$03
        bcc cd40_end
        lda $0706
        asl a
        asl a
        adc $056C
        tay
        lda $CD35,y
        tay
        cmp #$60
        beq cd40_e63
        pha
        pha
        ldx #$00
cd40_e3e:
        lda $8470,y
        sta $7919,x
        iny
        inx
        cpx #$10
        bcc cd40_e3e
        pla
        tay
cd40_e4c:
        lda $BF00,y
        sta $7919,x
        iny
        inx
        tya
        and #$0F
        bne cd40_e4c
        tya
        sec
        sbc #$10
        tay
        cpx #$80
        bcc cd40_e4c
        pla
cd40_e63:
        lsr a
        lsr a
        tay
        ldx #$00
cd40_e68:
        lda $84D8,y
        sta $79C5,x
        sta $79D5,x
        iny
        inx
        cpx #$04
        bcc cd40_e68
cd40_end:
; --- Hand asm: $CE77 generic copy tail + stage tails.
        lda #$00
        sta $00
        lda #$94
        sta $01
        lda $0707
        cmp #$04
        bne ce77_8e
        lda #$00
        sta $00
        lda #$A9
        sta $01
ce77_8e:
        lda #$00
        sta $02
        lda #$6D
        sta $03
        lda #$A1
        sta $04
        lda #$02
        sta $05
        ldy #$00
ce77_a0:
        lda ($00),y
        sta ($02),y
        lda $00
        clc
        adc #$01
        sta $00
        lda $01
        adc #$00
        sta $01
        lda $02
        clc
        adc #$01
        sta $02
        lda $03
        adc #$00
        sta $03
        lda $04
        sec
        sbc #$01
        sta $04
        lda $05
        sbc #$00
        sta $05
        ora $04
        bne ce77_a0
        ldy $0707
        dey
        cpy #$02
        bcs ce77_f6
        ldy $056B
        dey
        cpy #$06
        bcs ce77_f6
        tya
        asl a
        tay
        lda $9624,y
        sta $00
        lda $9625,y
        sta $01
        ldy #$13
ce77_ee:
        lda ($00),y
        sta $6DE2,y
        dey
        bpl ce77_ee
ce77_f6:
        ldy $0707
        bne ce77_f9
        lda $0709
        bne ce77_f5
        lda #$06
        jmp $CF0B
ce77_f5:
        inc $0736
        rts
ce77_f9:
        lda #$07
ce77_fb:
        sta $0736
        lda #$01
        cpy #$02
        bne ce77_1d
        ldy $056B
        cpy #$07
        bne ce77_1d
        lda #$08
ce77_1d:
        sta $075F
        rts
; --- Hand asm: $CF21 stubs + $CF52 screen-link routine.
        lda #$05
        jsr $FFCC
        jsr $B9CA
        jsr $FFC9
        inc $0738
        rts
; $CF2F:
        lda $0706
        asl a
        asl a
        adc $0706
        adc $0707
        rts
; $CF3B:
        jsr $FFC9
        jsr $D382
        .byte $5E, $D2, $69, $D2, $5B, $D0, $FC, $D0
        .byte $20, $D1
; $CF4B:
        jsr $D24C
        jsr $FFC9
; $CF52:
        lda $0561
        ldy $0707
        bne cf52_60
        cmp #$1D
        bcc cf52_60
        lda #$00
cf52_60:
        asl a
        asl a
        adc $3B
        tay
        lda $6AFC,y
        pha
        and #$FC
        cmp #$FC
        bne cf52_b2
        pla
        and #$03
        clc
        adc $0748
        sta $0748
        ldy #$00
        sty $07FF
        sty $05E9
        ldy #$90
        sty $4000
        lda #$01
        ldy $0707
        beq cf52_9d
        jsr $D03D
        ldy #$00
        sty $0707
        inc $0709
        lda #$00
cf52_f8:
        jmp $CFF8
cf52_9d:
        ldy #$04
        sty $05E9
        ldy $0706
        bne cf52_f8
        ldy $0561
        bne cf52_f8
        sty $05E9
        jmp $CFF8
cf52_b2:
        lsr a
        lsr a
        sta $0561
        pla
        ldx $0704
        bne cf52_c2
        and #$03
        sta $075C
cf52_c2:
        and #$01
        sta $0701
        lda $0561
        cmp #$24
        bcs cf52_ec
        lda $075B
        beq cf52_ec
        clc
        adc #$04
        sta $075C
        dec $075B
        bne cf52_ec
        lda $056B
        cmp #$07
        beq cf52_ec
        jsr $D03D
        lda #$02
        bne cf52_f3
cf52_ec:
        ldx $0704
        bne cf52_f6
        lda #$00
cf52_f3:
        sta $075F
cf52_f6:
        lda #$07
cf52_f8b:
        sta $0736
        rts
; --- Hand asm: $CFFC link + $D04D palette builder.
        jsr $FFC9
        lda $0561
        asl a
        asl a
        adc $3B
        tay
        lda $8817,y
        and #$FC
        lsr a
        lsr a
        sta $0561
        lda $8817,y
        and #$03
        sta $075C
        and #$01
        sta $0701
        lda $075B
        clc
        adc #$04
        tax
        jsr $C690
        jsr $CFEC
        ldx $075B
        dex
        bne cffc_41
        lda $056B
        cmp #$07
        beq cffc_41
        lda #$08
        sta $075F
        lda #$80
        sta $EB
cffc_41:
        rts
; $D042:
        lda #$02
        jsr $FFB1
        jsr $D266
        jmp $CF05
; $D04D:
        lda #$06
        jsr $FFB1
        jsr $D382
        .byte $66, $D2, $B8, $D0, $50, $D1
; $D05B:
        ldy #$03
        lda ($D4),y
        lsr a
        lsr a
        and #$30
        sta $00
        lda ($D4),y
        asl a
        and #$70
        cmp #$10
        bne cd05_7d
        ldx $0707
        bne cd05_7d
        ldx $0785
        bne cd05_7d
        lda #$40
        sta $00
        asl a
cd05_7d:
        tax
        ldy #$00
        lda #$3F
        sta $0302
        sty $0303
cd05_88:
        lda $7919,x
        sta $0305,y
        inx
        iny
        cpy #$10
        bcc cd05_88
        ldx $00
cd05_96:
        lda $79A9,x
        cmp #$FF
        bne cd05_a3
        lda $0305
        sta $0751
cd05_a3:
        sta $0305,y
        inx
        iny
        cpy #$20
        bcc cd05_96
        sty $0304
        lda #$FF
        sta $0305,y
        inc $073D
        rts
; --- Hand asm: $D0B8 stub + stream + $D0FB/$D120 + helpers.
        lda #$03
        jmp $D11A
; $D0BD: fixed $0302 stream data + trailing bytes.
        .byte $3F, $00, $10, $0F, $30, $12, $16, $0F
        .byte $30, $30, $30, $0F, $30, $30, $30, $0F
        .byte $26, $0F, $0F, $FF, $20, $44, $06, $E6
        .byte $DA, $E0, $E2, $DC, $F6, $20, $4D, $05
        .byte $E5, $E2, $DF, $DE, $F6, $20, $5A, $04
        .byte $E7, $DE, $F1, $ED, $20, $61, $01, $C9
        .byte $20, $6D, $01, $F7, $20, $7A, $05, $CE
        .byte $D0, $D0, $D0, $D0, $4C, $02, $03
; $D0FB:
        jsr $FFC5
        lda #$80
        sta $074F
        sta $0750
        ldy $0301
        jsr $96A8
        lda #$40
        sta $074F
        ldy $0301
        jsr $96A8
        lda #$07
d0fb_11a:
        inc $073D
        jmp $D158
; $D120: stage-9 loop (spawn-check slots, $0740 exit test).
d120_top:
        jsr $FFC5
        jsr $9A04
        jsr $FFC9
        ldx #$05
d120_2b:
        stx $10
        lda $B6,x
        bne d120_35
        tax
        jsr $D625
d120_35:
        dex
        bpl d120_2b
        lda $0740
        beq d120_43
        cmp #$05
        beq d120_4b
        bne d120_top
d120_43:
        dec $0722
        bpl d120_4b
        inc $0736
d120_4b:
        lda #$02
        jmp $D158
; $D152:
        inc $0736
        lda #$08
        jmp $D158
; $D158:
        sta $0725
        rts
; $D15C:
        lda $0738
        cmp $0739
        sta $0739
        bne d15c_95
        rts
; $D168:
        lda $0736
        cmp $0737
        sta $0737
        bne d15c_8d
        rts
; $D174:
        lda $076C
        cmp $076D
        sta $076D
        beq d15c_9a
        jsr $D24C
        lda $076C
        ldy #$00
        sty $073C
        sty $0736
d15c_8d:
        ldy #$00
        sty $073B
        sty $0738
d15c_95:
        ldy #$00
        sty $073D
d15c_9a:
        rts
; --- Hand asm: $D19B integrators + $D24C/$D266/$D280/$D2BE.
        ldy #$00
        lda $057D,x
        bpl d19b_a3
        dey
d19b_a3:
        sty $07
        clc
        adc $29,x
        sta $29,x
        lda $19,x
        adc $07
        sta $19,x
        lda $03E6,x
        clc
        adc $00
        sta $03E6,x
        lda $057D,x
        adc #$00
        sta $057D,x
        cmp $02
        bne d19b_cd
        sta $057D,x
        lda #$00
        sta $03E6,x
d19b_cd:
        rts
; $D1CE: X integrator.
        lda $70,x
        asl a
        asl a
        asl a
        asl a
        sta $01
        lda $70,x
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #$08
        bcc d1ce_e2
        ora #$F0
d1ce_e2:
        sta $00
        ldy #$00
        cmp #$00
        bpl d1ce_eb
        dey
d1ce_eb:
        sty $02
        lda $03D6,x
        clc
        adc $01
        sta $03D6,x
        lda #$00
        rol a
        pha
        ror a
        lda $4D,x
        adc $00
        sta $4D,x
        lda $3B,x
        adc $02
        sta $3B,x
        jmp $D247
; $D205: Y integrator.
        lda $057D,x
        asl a
        asl a
        asl a
        asl a
        sta $01
        lda $057D,x
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #$08
        bcc d205_20
        ora #$F0
d205_20:
        sta $00
        ldy #$00
        cmp #$00
        bpl d205_29
        dey
d205_29:
        sty $02
        lda $03E6,x
        clc
        adc $01
        sta $03E6,x
        lda #$00
        rol a
        pha
        ror a
        .byte $BD, $29, $00         ; lda $0029,x (absolute)
        adc $00
        .byte $9D, $29, $00         ; sta $0029,x (absolute)
        lda $19,x
        adc $02
        sta $19,x
d247:
        pla
        clc
        adc $00
        rts
; $D24C:
        ldy #$00
        beq d24c_52
        ldy #$04
d24c_52:
        lda #$F8
d24c_54:
        sta $0200,y
        iny
        iny
        iny
        iny
        bne d24c_54
        rts
; $D25E:
        jsr $D27D
; $D261:
        lda #$24
; $D263:
        jmp $D2BE
; $D266:
        jsr $D261
        lda #$20
        jsr $D263
        lda #$00
        sta $FC
        sta $FD
        sta $0746
        sta $2005
        sta $2005
; $D27D:
        inc $073D
        rts
; $D280:
        ldx #$00
        txa
d280_84:
        sta $0700,x
        dex
        bne d280_84
        ldx #$00
        txa
d280_8d:
        sta $0600,x
        dex
        bne d280_8d
        ldx #$00
        txa
d280_96:
        sta $0500,x
        dex
        bne d280_96
        ldx #$00
        txa
d280_9f:
        sta $0400,x
        dex
        bne d280_9f
        ldx #$00
        txa
d280_a8:
        sta $0300,x
        dex
        bne d280_a8
        ldx #$DF
d280_b0:
        sta $00,x
        dex
        cpx #$FF
        bne d280_b0
        stx $0302
        stx $0363
        rts
; $D2BE:
        ldy $2002
        ldy #$30
        sty $2000
        ldy #$00
        sta $2006
        sty $2006
        ldx #$03
        lda #$F4
d2be_d2:
        sta $2007
        iny
        bne d2be_d2
        dex
        bne d2be_d2
d2be_db:
        sta $2007
        iny
        cpy #$C0
        bne d2be_db
        lda #$00
d2be_e5:
        sta $2007
        iny
        bne d2be_e5
        rts
; --- Hand asm: $D2EC stream upload engine ($D2EC-$D345).
d2ec_top:
        ldy #$00
        lda ($00),y
        cmp #$FF
        .byte $F0, $F7                ; beq $D2EB (shared rts tail)
        cmp #$4C
        bne d2ec_307
        iny
        lda ($00),y
        tax
        iny
        lda ($00),y
        sta $01
        stx $00
        ldy #$00
        lda ($00),y
d2ec_307:
        ldx $2002
        sta $2006
        iny
        lda ($00),y
        sta $2006
        iny
        lda ($00),y
        asl a
        pha
        lda $FF
        ora #$04
        bcs d2ec_320
        and #$FB
d2ec_320:
        sta $2000
        pla
        asl a
        bcc d2ec_32a
        ora #$02
        iny
d2ec_32a:
        lsr a
        lsr a
        tax
d2ec_32d:
        bcs d2ec_330
        iny
d2ec_330:
        lda ($00),y
        sta $2007
        dex
        bne d2ec_32d
        iny
        tya
        clc
        adc $00
        sta $00
        bcc d2ec_top
        inc $01
        jmp $D2EC
; --- Hand asm: $D346 joypad debounce + $D382/$D385 dispatch.
d346_top:
        jsr $D367
        lda $F5
        sta $00
        jsr $D367
        lda $F5
        cmp $00
        bne d346_top
        ldx #$01
d346_58:
        lda $F5,x
        tay
        eor $F7,x
        and $F5,x
        sta $F5,x
        sty $F7,x
        dex
        bpl d346_58
        rts
; $D367:
        ldx #$01
        stx $4016
        dex
        stx $4016
        ldx #$08
d367_72:
        lda $4016
        lsr a
        rol $F5
        lda $4017
        lsr a
        rol $F6
        dex
        bne d367_72
        rts
; $D382 (entry) / $D385 (index in A):
        lda $073D
        asl a
        tay
        pla
        sta $0C
        pla
        sta $0D
        iny
        lda ($0C),y
        sta $0E
        iny
        lda ($0C),y
        sta $0F
        jmp ($000E)
; --- Hand asm: $D39A padding + $D3CC death-check cluster.
        .res $30, $FF
        .byte $80
        rti
; $D3CC:
        lda $0494
        beq d3cc_e9
        ldx $050C
        bne d3cc_e9
        stx $0494
        inx
        stx $EC
        lda #$02
        sta $076C
        lda #$00
        sta $2001
        jmp $E18A
d3cc_e9:
        jsr $FFC5
        jsr $8DC3
        lda $12
        and #$01
        tax
        lda $070C,x
        beq d3cc_33
        dec $070C,x
        lda $0783,x
        asl a
        asl a
        asl a
        asl a
        asl a
        sec
        sbc #$01
        sta $00
        lda $0773,x
        clc
        adc #$02
        bcs d3cc_15
        cmp $00
        bcc d3cc_1c
d3cc_15:
        lda #$00
        sta $070C,x
        lda $00
d3cc_1c:
        sta $0773,x
        lda $074F
        ora $D3CA,x
        sta $074F
        lda $07FB
        cmp #$10
        beq d3cc_33
        lda #$10
        sta $EF
d3cc_33:
        lda $0756
        ora $0755
        .byte $F0, $3C              ; beq $D477
        ldy #$0A
        lda $0756
        ldx $0755
        bne d3cc_4b
        cmp #$0A
        bcs d3cc_4b
        ldy #$01
d3cc_4b:
        sty $00
        sec
        sbc $00
        sta $0756
        bcs d3cc_58
        dec $0755
d3cc_58:
        lda $0776
        clc
        adc $00
        sta $0776
        lda $0775
        adc #$00
        sta $0775
        lda $07FB
        cmp #$10
        beq d3cc_74
        lda #$10
        sta $EF
d3cc_74:
        jmp $D4A3
; --- Hand asm: $D477 death/anim cluster + $D548 sprite writer.
        lda $05E8
        beq d477_ab
        dec $05E8
        lda $0776
        ora $0775
        beq d477_ab
        lda $0776
        sec
        sbc #$01
        sta $0776
        lda $0775
        sbc #$00
        sta $0775
        lda $07FB
        cmp #$10
        beq d477_a3
        lda #$10
        sta $EF
d477_a3:
        lda $074F
        ora #$40
        sta $074F
d477_ab:
        lda $074C
        cmp #$02
        bcs d477_ce
d477_b2:
        bit $2002
        bvc d477_b2
        lda $FF
        ora $0746
        sta $FF
        ldx $FD
        ldy #$10
d477_c2:
        dey
        bne d477_c2
        sta $2000
        stx $2005
        sty $2005
d477_ce:
        jsr $968D
        lda $0565
        cmp #$20
        bcs d477_f3
        lda $07FB
        cmp #$10
        bcs d477_f3
        lda $07FC
        cmp #$40
        beq d477_f3
        lda $07FE
        cmp #$02
        beq d477_f3
        lda $EF
        ora #$40
        sta $EF
d477_f3:
        jsr $903A
        lda #$00
        sta $0754
        sta $05E7
        jsr $9925
        jsr $FFC9
        jsr $D5A7
        jsr $FFC5
        jsr $80E5
        jsr $9847
        jsr $A6D2
        lda $0497
        beq d477_1f
        dec $0497
        lda #$06
        sta $80
d477_1f:
        lda $0518
        beq d477_2d
        cmp #$03
        bcs d477_2d
        lda $12
        lsr a
        bcs d477_38
d477_2d:
        jsr $EBF0
        lda $0503
        bne d477_38
        jsr $E1DD
d477_38:
        lda $0736
        cmp #$0B
        bne d477_45
        inc $0727
        inc $0729
d477_45:
        jmp $99E6
; $D548:
        ldy $97,x
        lda $CA
        and #$08
        bne d548_5a
        lda $30,x
        sta $0200,y
        lda $CE
        sta $0203,y
d548_5a:
        inc $87,x
        lda $87,x
        and #$08
        lsr a
        lsr a
        adc #$78
        sta $0201,y
        lda #$01
        sta $0202,y
        rts
; $D56D:
        txa
        clc
        adc #$07
        tax
        ldy #$02
        jsr $F27D
        ldx $10
        lda $87,x
        .byte $F0, $EF              ; beq $D56C (shared rts)
        .byte $30, $C9              ; bmi $D548
        sec
        sbc #$01
        asl a
        tay
        lda $6D00,y
        sta $0E
        lda $6D01,y
        jmp $D6D6
; --- Hand asm: $D58F pattern tables + $D5A7 frame loop + $D603.
        .byte $50, $68, $80, $98, $B0, $C8, $50, $68
        .byte $80, $98, $B0, $C8, $20, $28, $30, $E0
        .byte $E8, $F0, $20, $28, $30, $E0, $E8, $F0
; $D5A7:
        lda $B5
        beq d5a7_da
        inc $0485
        ldx #$05
d5a7_b0:
        stx $10
        lda $0485
        cmp #$06
        bcc d5a7_be
        lda #$00
        sta $0485
d5a7_be:
        clc
        adc $10
        tay
d5a7_c2:
        lda $D58F,y
        sta $91,x
        lda $D59B,y
        sta $97,x
        jsr $D5DA
        ldx $10
        jsr $D56D
        ldx $10
        dex
        bpl d5a7_b0
d5a7_da:
        rts
; $D5DA:
        ldy #$01
        inx
        jsr $F27D
        ldx $10
        lda $B6,x
        asl a
        tay
        lda $D5F1,y
        sta $0E
        lda $D5F2,y
        jmp $D6D6
; $D5F1 table:
        .byte $03, $D6, $CA, $D6, $AE, $DC, $6C, $DD
; $D5F9:
        php
        sed
        .byte $30, $50              ; bmi $D64D
        rts
        .byte $70, $80, $90
        ldy #$B0
; $D603:
        lda $0759
        bne d603_rts2
        lda $071F
        lsr a
        eor #$01
        tax
        lda $0732
        cmp $0733
        .byte $90, $0E              ; bcc $D625
        cmp #$02
        beq d603_20
        cpx #$01
        .byte $F0, $06              ; beq $D625
        rts
d603_20:
        cpx #$00
        .byte $F0, $01              ; beq $D625
d603_rts2:
        rts
; --- Hand asm: $D625 spawn check + $D6C1/$D6CA dispatch.
        lda $0732,x
        sta $00
        lda $0734,x
        sta $01
        ldx $10
        ldy #$01
d625_33:
        tya
        ldy #$00
        cmp ($D6),y
        .byte $B0, $EA              ; bcs $D624 (shared rts)
        tay
        iny
        lda ($D6),y
        asl a
        rol a
        rol a
        and #$03
        cmp $00
        beq d625_4b
d625_47:
        iny
        jmp $D633
d625_4b:
        dey
        lda ($D6),y
        and #$0F
        cmp $01
        beq d625_58
        iny
        jmp $D647
d625_58:
        lda ($D6),y
        asl a
        bcs d625_c0
        inc $B6,x
        pha
        sec
        ror a
        sta ($D6),y
        sty $02
        pla
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        and #$07
        tay
        lda $D5FB,y
        sta $2A,x
        ldy $02
        sty $BC,x
        lda $00
        sta $3C,x
        lda $01
        asl a
        asl a
        asl a
        asl a
        sta $4E,x
        iny
        lda ($D6),y
        and #$3F
        sta $A1,x
        jsr $DC91
        lda $D5F9,y
        sta $71,x
        lda #$01
        sta $1A,x
        lsr a
        sta $040E,x
        sta $AF,x
        sta $81,x
        sta $043E,x
        sta $057E,x
        sta $0444,x
        sta $04A0,x
        ldy $A1,x
        lda $6D21,y
        sta $C2,x
        tya
        asl a
        tay
        lda $6D45,y
        sta $0E
        lda $6D46,y
        jmp $D6D6
d625_c0:
        rts
; $D6C1:
        lda $A8,x
        and #$10
        beq d625_c0
        jmp $E2EF
; $D6CA:
        lda $A1,x
        asl a
        tay
        lda $6D8D,y
        sta $0E
        lda $6D8E,y
d6d6:
        sta $0F
        jmp ($000E)
; --- Hand asm: $D6DB type-13 update body ($D6DB-$D78A).
        jsr $08F0
; $D6DD:
        sed
        jsr $DA02
        jsr $D6C1
        lda $AF,x
        bpl d6db_ec
        jmp $D750
d6db_ec:
        jsr $DC91
        lda $AF,x
        bne d6db_11
        lda $0F
        adc #$40
        cmp #$80
        bcc d6db_06
d6db_fb:
        lda $D6DD,y
        sta $71,x
        jsr $DEB8
        jmp $D74D
d6db_06:
        lda $051B,x
        and #$1F
        ora $C9
        bne d6db_fb
d6db_0f:
        inc $AF,x
d6db_11:
        lda $AF,x
        lsr a
        tay
        lda $2A,x
        cmp $05DC,y
        bne d6db_28
        lda $AF,x
        cmp #$02
        bne d6db_0f
        lda #$00
        sta $AF,x
        beq d6db_4d
d6db_28:
        lda $A1,x
        cmp #$0E
        bne d6db_44
        lda $2A,x
        cmp #$8E
        bcc d6db_44
        ror $AF,x
        lda #$00
        sta $71,x
        lda #$20
        sta $057E,x
        sta $0504,x
        bne d6db_73
d6db_44:
        lda $D6DB,y
        sta $057E,x
        jsr $DEC8
d6db_4d:
        jmp $DE40
; $D750:
        lda $0504,x
        bne d6db_73
        lda $051B,x
        and #$3F
        ora #$40
        sta $0504,x
        jsr $DC91
        lda $D6DD,y
        asl a
        asl a
        sta $71,x
        lda $051B,x
        and #$07
        ora #$E8
        sta $057E,x
d6db_73:
        jsr $DEB8
        jsr $DEC8
        inc $057E,x
        jsr $DE3D
        lda $A8,x
        and #$04
        beq d6db_8a
        jsr $DAC1
        sta $71,x
d6db_8a:
        rts
; --- Hand asm: $D78B type-15/16 cluster + $D8C0 tail.
        .byte $10, $F0              ; bpl $D77D (prev tail)
; $D78D:
        jsr $A5E0
        .byte $12
        and #$7F
        bne d78b_9e
        ldx #$05
d78b_97:
        lda $B6,x
        beq d78b_a1
        dex
        bpl d78b_97
d78b_9e:
        ldx $10
        rts
d78b_a1:
        lda #$01
        sta $B6,x
        lda #$10
        sta $A1,x
        lda $051B,x
        and #$01
        tay
        lda $072C
        adc $D78B,y
        sta $4E,x
        lda $072A
        adc #$00
        sta $3C,x
        lda $D78D,y
        sta $71,x
        lda #$D0
        sta $2A,x
        sta $BC,x
        lda #$C0
        sta $057E,x
        lda #$03
        sta $C2,x
        lsr a
        sta $1A,x
        lsr a
        sta $040E,x
        iny
        sty $60,x
        ldx $10
        rts
; $D7DF: (byte-encoded bpl)
        .byte $10, $F0
; $D7E1:
        jsr $DA02
        lda $C9
        and #$0C
        cmp #$0C
        bne d7e1_f1
        lda #$00
        sta $B6,x
        rts
d7e1_f1:
        jsr $D6C1
        lda $AF,x
        bne d838
        lda $A8,x
        and #$04
        beq d812
        lda $057E,x
        bmi d812
        inc $AF,x
        jsr $DAC1
        jsr $DC91
        lda $D7DF,y
        sta $71,x
        bne d838
d812:
        inc $057E,x
        jsr $DEC8
d818:
        lda $0504,x
        bne d832
        lda $2A,x
        sbc $29
        cmp #$11
        bcs d832
        lda #$70
        sta $0504,x
        lda $051B,x
        bmi d832
        jsr $D86C
d832:
        jsr $DEB8
        jmp $DE3D
d838:
        lda $A8,x
        and #$04
        bne d840
        sta $AF,x
d840:
        bpl d818
        jsr $DA02
        jsr $DC91
d848:
        inc $AF,x
        lda $AF,x
        and #$7F
        bne d855
        lda #$E0
        sta $057E,x
d855:
        jsr $DEBE
        jsr $DE3D
        jsr $D6C1
        lda $A8,x
        and #$04
        beq d867
        jmp $DAC1
d867:
        lda $057E,x
        bne d885
d86c:
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $60,x
        iny
        tya
        cmp $60,x
        bne d885
        jsr $DBCE
        bcs d885
        lda #$03
        sta $87,y
d885:
        rts
; $D886:
        php
        sed
        jsr $DA02
        jsr $D848
        lda $A8,x
        and #$03
        beq d897
        jsr $E8EB
d897:
        jsr $DEB8
        lda $AF,x
        asl a
        cmp #$80
        bne d8a9
        jsr $DC91
        lda $D886,y
        sta $71,x
d8a9:
        lda $0504,x
        bne d8be
        lda $051B,x
        and #$7F
        ora #$80
        sta $0504,x
        lda $A8,x
        and #$04
        bne d86c
d8be:
        rts
        .byte $00
; $D8C0:
        clc
        inx
        lda $A8,x
        and #$10
        beq d91b
        sta $0754
        lda #$00
        sta $0479
        sta $057D
        lda $0743
        lsr a
        lsr a
        tay
        lda $D8BF,y
        sta $057E,x
        lda $0743
        beq d8f4
        lda $A7
        and #$0C
        eor $0743
        beq d8fb
        lda #$20
        sta $EF
        jsr $DEC8
d8f4:
        lda $2A,x
        clc
        adc #$08
        sta $29
d8fb:
        lda $2A,x
        cmp #$D8
        bcc d91b
        lda #$70
        sta $4D
        lda #$06
        sta $0735
        lda #$0B
        sta $0734
        lda #$00
        sta $FD
        sta $072C
        lda #$13
        jmp $E187
d91b:
        jmp $DE40
; --- Hand asm: $D91E type-0 body + $DA02 cluster.
        lda $C9
        and #$08
        bne d91e_31
        lda $81,x
        ora $07FE
        bne d91e_31
        lda #$C0
        sta $EC
        inc $81,x
d91e_31:
        jsr $DE40
        ldy $AF,x
        bne d91e_47
        lda $A8,x
        and #$10
        beq d91e_46
        inc $AF,x
        inc $DE
        dey
        sty $070D
d91e_46:
        rts
d91e_47:
        lda $074B
        ora #$10
        sta $074B
        lda $070D
        bne d91e_46
        sta $DE
        jmp $DD47
; $D95C:
        jsr $DE3D
        lda $A8,x
        and #$04
        beq d91e_8b
        lda $2A,x
        and #$F0
        sta $2A,x
        lda $AF,x
        and #$7F
        tay
        lda #$FF
        cpy #$0A
        bcc d91e_77
        cpy #$0E
        bcc d91e_88
d91e_77:
        ldy $057E,x
        cpy #$0E
        bcc d91e_88
        dec $2A,x
        lda #$F7
        cpy #$30
        bcc d91e_88
        lda #$F0
d91e_88:
        sta $057E,x
d91e_8b:
        inc $057E,x
        jmp $DEC8
; $D98E:
        jsr $DE40
        ldy $AF,x
        beq d91e_ba
        inc $AF,x
        cpy #$11
        bne d91e_fd
        lda #$F0
        sta $87
        lda $4E,x
        sta $54
        lda $3C,x
        sta $42
        lda #$AC
        sta $30
        lda #$01
        sta $20
        sta $EF
        lsr a
        sta $DE
        jmp $DD47
d91e_ba:
        lda $A8,x
        and #$10
        sta $05E7
        beq d91e_fd
        lda $13
        bne d91e_d0
        lda #$00
        sta $05
        sta $0B
        jsr $E371
d91e_d0:
        jsr $DC91
        iny
        tya
        eor #$03
        sta $05E7
        lda $078C
        bne d91e_e8
        lda $0793
        beq d91e_fd
        dec $0793
d91e_e8:
        lda $3C,x
        tax
        jsr $C295
        ldx $10
        lda #$80
        sta $EC
        sta $DE
        asl a
        sta $70
        sta $057D
        inc $AF,x
d91e_fd:
        rts
; $D9FE:
        .byte $10, $F0              ; bpl $D9F0 (lda #$80 loop)
        cpy #$40
; $DA02:
        lda $040E,x
        beq d91e_fd
        pla
        pla
        jmp $DE40
; $DA0C:
        jsr $DA02
        lda $A8,x
        and #$04
        beq da0c_28
        lda $051B,x
        asl a
        bne da0c_28
        lda #$E5
        sta $057E,x
        jsr $DC91
        lda $D9FE,y
        sta $71,x
da0c_28:
        jmp $DA47
; $DA2B:
        jsr $DA02
        txa
        asl a
        asl a
        asl a
        asl a
        asl a
        ora $12
        cmp #$C0
        bcc da47
        lda #$40
        sta $05DA
        lda #$C0
        sta $05DB
        jmp $DA54
da47:
        jsr $DA02
        lda #$20
        sta $05DA
        lda #$E0
        sta $05DB
; --- Hand asm: $DA54 type-16/17 tails + $DBCE helper.
        jsr $DEBE
        jsr $DE3D
        jsr $D6C1
        lda $2A,x
        cmp #$60
        bcc da54_69
        lda $A8,x
        and #$04
        bne da54_72
da54_69:
        lda $A8,x
        and #$03
        bne dac0
        jmp $DEB8
da54_72:
        jsr $DAC1
        lda $AF,x
        beq da54_7d
        sta $81,x
        bne da54_a4
da54_7d:
        lda $0444,x
        pha
        and #$0C
        sta $81,x
        inc $0444,x
        pla
        and #$0F
        cmp #$0F
        beq da54_93
        cmp #$03
        bne da54_a4
da54_93:
        ldy $0401,x
        lda $05DA,y
        sta $71,x
        lda $A8,x
        and #$03
        bne da54_a4
        jsr $DEB8
da54_a4:
        lda $0504,x
        bne dac0
        lda $AF,x
        eor #$01
        sta $AF,x
        tay
        lda $051B,x
        and #$3F
        ora $DA00,y
        sta $0504,x
        and #$01
        sta $0401,x
dac0:
        rts
; $DAC1:
        lda $2A,x
        and #$F0
        sta $2A,x
        lda #$00
        sta $057E,x
        rts
; $DACD:
        php
        sed
        jsr $DA02
        jsr $DE54
        lda $0706
        cmp #$02
        bne dacd_e1
        lda $078A
        beq dacd_e4
dacd_e1:
        jsr $EF11
dacd_e4:
        jsr $D6C1
        jsr $DC91
        lda $71,x
        pha
        adc $70
        adc $DACD,y
        sta $71,x
        jsr $DEB8
        pla
        sta $71,x
        ldy #$02
        asl a
        bcs db00
        dey
db00:
        sty $60,x
        lda $AF,x
        bne db2d
        lda $0504,x
        bne db2c
        inc $AF,x
        lda $051B,x
        and #$01
        tay
        lda $2A,x
        cmp #$40
        bcs db1b
        ldy #$00
db1b:
        cmp #$C0
        bcc db21
        ldy #$01
db21:
        lda $DACD,y
        sta $057E,x
        lda $60,x
        sta $0401,x
db2c:
        rts
db2d:
        jsr $DEC8
        ldy $0401,x
        dey
        beq db3f
        inc $71,x
        lda $71,x
        cmp #$20
        beq db47
        rts
db3f:
        dec $71,x
        lda $71,x
        cmp #$E0
        bne db4e
db47:
        dec $AF,x
        lda #$20
        sta $0504,x
db4e:
        rts
; $DB4F:
        sed
        php
        jsr $20E0
        .byte $02, $DA, $B5, $A1, $C9, $0A, $D0, $1D
        lda $AF,x
        beq db79
        dec $AF,x
        cmp #$18
        bne db73
        jsr $DBCE
        bcs db73
        lda $30,y
        adc #$02
        sta $30,y
db73:
        jsr $DC91
        jmp $DBC8
db79:
        lda $81,x
        bne dba8
        ldy $3C,x
        dey
        cpy #$02
        bcc db8b
        tya
        and #$01
        tay
        jmp $DB9C
db8b:
        jsr $DC91
        lda $0F
        adc #$20
        cmp #$40
        bcs dbc8
        lda $051B,x
        and #$01
        tay
db9c:
        lda $DB4F,y
        sta $71,x
        inc $81,x
        lda #$40
        sta $057E,x
dba8:
        jsr $DEB8
        dec $057E,x
        bne dbb4
        lda #$30
        sta $AF,x
dbb4:
        jsr $DEC8
        lda $2A,x
        cmp #$30
        bcs dbc8
        lda #$30
        sta $2A,x
        lda #$00
        sta $057E,x
        sta $81,x
dbc8:
        jsr $DE40
        jmp $D6C1
; $DBCE:
        ldy #$05
        jsr $DBFD
        bcs dbf8
        lda #$04
        sta $0087,y
        lda $4E,x
        sta $0054,y
        lda $3C,x
        sta $0042,y
        lda $2A,x
        sta $0030,y
        lda $60,x
        sta $0066,y
        tax
        lda $DB50,x
        sta $0077,y
        ldx $10
        clc
dbf8:
        rts
; $DBF9:
        .byte $10, $F0              ; bpl $DBEB
        ldy #$03
dbfd:
        lda $0087,y
        beq dbfd_08
        dey
        bpl dbfd
        sec
        rts
dbfd_08:
        lda #$01
        sta $0020,y
        sta $0066,y
        lsr a
        sta $0584,y
        clc
        rts
; $DC15:
        inc $AF,x
        lda $AF,x
        and #$1F
        bne dc44
        jsr $DBFB
        bcs dc44
        lda #$02
        sta $0087,y
        lda $072C
        adc $051B,x
        and #$F0
        sta $0054,y
        lda $072A
        adc #$00
        sta $0042,y
        lda #$E0
        sta $0030,y
        lda #$E4
        sta $0584,y
dc44:
        rts
; --- Hand asm: $DC45 tables + $DC4F writer + $DC91 facing.
        .byte $0C, $F4, $03, $13, $F3, $E3, $D3, $C3
        .byte $03, $13
; $DC4F:
        lda $12
        and #$1F
        bne dc4f_90
        jsr $DBFB
        bcs dc4f_90
        lda $051B,x
        and #$07
        tax
        lda $29
        adc $DC47,x
        sta $30,y
        txa
        and #$01
        sta $044C,y
        tax
        lda $072C
        adc $DC45,x
        sta $54,y
        lda $072A
        adc #$00
        sta $42,y
        lda $DBF9,x
        sta $77,y
        inx
        stx $66,y
        ldx $10
        lda #$01
        sta $87,y
dc4f_90:
        rts
; $DC91:
        ldy #$01
        lda $4D
        adc #$08
        pha
        lda $3B
        adc #$00
        sta $0E
        pla
        sbc $4E,x
        sta $0F
        lda $0E
        sbc $3C,x
        bpl dc91_aa
        iny
dc91_aa:
        sty $60,x
        dey
        rts
; $DCAE:
        lda $0504,x
        bne dc91_c2
        lda #$20
        ldy $0414,x
        bpl dc91_bc
        lda #$00
dc91_bc:
        sta $0504,x
        inc $B6,x
        rts
dc91_c2:
; --- Hand asm: $DCC2 death-advance + $DD34/$DD6C writers.
        ldy $A1,x
        lda $6E1D,y
        ldy $0504,x
        cmp #$FF
        beq dcc2_db
        jmp $EEB2
; $DCD1:
        php
        sed
        .byte $3F, $18, $04, $0F, $0F, $0F, $0F, $FF
dcc2_db:
        cpy #$68
        bne dcc2_ed
        lda #$E8
        sta $074B
        lda #$0F
        sta $0725
        lda #$80
        sta $EC
dcc2_ed:
        bcc dcc2_f5
        jsr $EF11
        jmp $DD27
dcc2_f5:
        lda $29
        sta $2A
        jsr $DC91
        lda $CC
        adc $DCD1,y
        sta $CD
        lda $80
        sta $81
        lda $9F
        sta $A0
        lda #$50
        sta $91
        lda #$00
        sta $C9
        ldx #$01
        stx $11
        inx
        stx $0753
        jsr $EC02
        ldx $10
        lda $4E,x
        sbc $072C
        sta $CD
dd27:
        jsr $CF30
        cmp #$0F
        bne dd27_31
        jmp $9764
dd27_31:
        jmp $9A46
; $DD34:
        ldy $A1,x
        lda $6E41,y
        and #$40
        beq dd47
        ldy $BC,x
        bmi dd47
        lda ($D6),y
        and #$7F
        sta ($D6),y
dd47:
        lda #$00
        sta $B6,x
        rts
; $DD4C/$DD5C tables:
        .byte $F5, $F5, $F5, $F5, $F5, $A4, $60, $A2
        .byte $A6, $A0, $6C, $A4, $60, $A2, $A6, $A0
        .byte $F5, $A4, $60, $A2, $A0, $9C, $9C, $9C
        .byte $9C, $9C, $9C, $9E, $9E, $9E, $9E, $9E
; $DD6B:
        lda $0504,x
        .byte $F0, $7B              ; beq $DDEC
        ldy $91,x
        lda $0414,x
        and #$0F
        tax
        lda $DD4C,x
        sta $0201,y
        lda $DD5C,x
        ldx $10
        sta $0205,y
        lda #$01
        sta $0202,y
        sta $0206,y
        lda $12
        lsr a
        bcc dd6b_96
        dec $2A,x
dd6b_96:
        lda $2A,x
        sta $0200,y
        sta $0204,y
        lda $CD
        sta $0203,y
        clc
        adc #$08
        sta $0207,y
        lda $C9
        pha
        and #$08
        beq dd6b_b5
        lda #$F8
        sta $0200,y
dd6b_b5:
        pla
        and #$04
        beq dd6b_bf
        lda #$F8
        sta $0204,y
dd6b_bf:
        rts
; --- Hand asm: $DDC0 tables + $DDEC/$DE20/$DE3D cluster.
        .byte $00, $02, $03, $05, $0A, $14, $1E, $32
        .byte $46, $64, $96, $C8, $2D, $F4, $BC, $E8
        .byte $00, $01, $02, $05, $0A, $14, $32, $64
        .byte $C8, $F4, $E8, $D0, $00, $00, $00, $00
        .byte $00, $00, $00, $00, $00, $00, $00, $00
        .byte $01, $01, $02, $03
; $DDEC:
        lda $0414,x
        bmi de20
        tay
        lda $DDC0,y
        clc
        adc $0756
        sta $0756
        lda $DDDC,y
        adc $0755
        sta $0755
        ldy $A1,x
        lda $6E1D,y
        cmp #$FF
        bne de1d
        lda #$80
        sta $4E,x
        lsr a
        sta $2A,x
        jsr $DE20
        lda #$08
        sta $AF,x
        rts
de1d:
        jmp $DD34
de20:
        jsr $DD34
        lda #$02
        sta $EF
        lda $048E,x
        sta $AF,x
        lda #$FF
        sta $BC,x
        lda #$01
        sta $B6,x
        sta $A1,x
        lsr a
        sta $057E,x
        sta $C2,x
        rts
; $DE3D:
        jsr $EA32
        ldy #$01
        inx
        jsr $F27D
        ldx $10
        lda $1A,x
        cmp #$02
        bcc de51
        jmp $DD3D
de51:
        jsr $EF11
        lda $C9
        and #$FC
        beq de63
        lda $A8,x
        and #$0F
        sta $A8,x
        jmp $DE6C
de63:
        jsr $E48B
        jsr $E677
        jmp $E4D9
de6c:
        lda $A1,x
        cmp #$13
        beq deb7
        cmp #$03
        bcc deb7
        ldy #$01
        sty $0F
        lda $072C
        sec
        sbc #$60
        sta $01
        lda $072A
        sbc $0F
        sta $00
        inc $00
        lda $072D
        clc
        adc #$60
        sta $03
        lda $072B
        adc $0F
        sta $02
        inc $02
        lda $4E,x
        cmp $01
        ldy $3C,x
        iny
        tya
        sbc $00
        bmi deb4
        lda $4E,x
        cmp $03
        ldy $3C,x
        iny
        tya
        sbc $02
        bmi deb7
deb4:
        jsr $DD3D
deb7:
        rts
; $DEB8:
        inx
        jsr $D1CE
        dex
        rts
; --- Hand asm: $DEBE integrator wrappers + $DF01 unpack.
        jsr $DEC8
        inc $057E,x
        inc $057E,x
        rts
; $DEC8:
        inx
        jsr $D20A
        dex
        rts
; $DECE:
        inx
        jsr $D19B
        dex
        rts
; $DED4:
        txa
        clc
        adc #$07
        tax
        jsr $D1CE
        jsr $D20A
        ldy #$02
        jsr $F27D
        ldx $10
        rts
; $DEE7:
        sta ($0E),y
        iny
        tya
        and #$0F
        bne dee7_00
        lda $0E
        clc
        adc #$D0
        sta $0E
        bcc dee7_fa
        inc $0F
dee7_fa:
        lda $0730
        and #$F0
        tay
dee7_00:
        rts
; $DF01:
        lda $75
        jsr $DF3F
        sta $00
        tya
        asl a
        asl a
        asl a
        asl a
        ora $00
        sta $0A
        sta $77
        lda #$08
        sta $00
        asl a
        sta $7D
        lda $0A
        asl a
        asl a
        asl a
        asl a
        asl a
        rol $00
        asl a
        rol $00
        sta $01
        lda $76
        and #$0F
        asl a
        adc $01
        sta $7A
        lda $0A
        and #$10
        lsr a
        ora $00
        sta $79
        lda #$00
        sta $7E
        rts
; $DF3F:
        ldy #$FF
df3f_41:
        iny
        sec
        sbc #$0F
        bcs df3f_41
        adc #$0F
        rts
; $DF4A:
        sta ($0E),y
        lda $0730
        clc
        adc #$10
        sta $0730
        rts
; $DF56:
        sta ($0E),y
        tya
        clc
        adc #$10
        tay
        rts
; --- Hand asm: $DF5E tables + $DF79 search + dispatch stubs.
        .byte $0E, $0F, $04, $06, $04, $04, $02, $00
        .byte $35, $31, $E6, $D1, $23, $1A, $02, $60
        .byte $62, $23, $3A, $02, $61, $63, $23, $F6
        .byte $01, $FB, $FF
; $DF79:
        jsr $83CF
df79_7c:
        lda ($0E),y
        cmp $DF5E,x
        beq df79_8b
        dex
        bpl df79_7c
        inx
        stx $0725
        rts
df79_8b:
        txa
        beq df79_bd
        lda $0706
        cmp #$02
        bne df79_d1
        cpx #$03
        bne df79_b9
        lda $04
        cmp #$33
        bne df79_d1
        lda $00
        cmp #$3E
        bne df79_d1
        lda #$5C
        sta $0305
        lda #$5D
        sta $0306
        lda #$5E
        sta $030A
        lda #$5F
        sta $030B
df79_b9:
        lda #$10
        sta $EB
df79_bd:
        lda $DF62,x
        sta ($0E),y
        cpx #$02
        bcc df79_d1
        dex
        dex
        ldy $DF66,x
        lda $DF68,x
        sta $6A00,y
df79_d1:
        rts
; $DFD2:
        jsr $FFC9
        jsr $DF79
        jmp $FFC5
; $DFD8:
        jsr $FFC9
        jsr $DFE4
        jmp $FFC5
; $DFE4:
        lda $8500,y
        sta $0E
        lda $8501,y
        sta $0F
        rts
; $DFEF:
        jsr $FFC9
        jsr $83CF
        jmp $FFC5
; $DFF8:
        jsr $FFC9
        jsr $8368
        jmp $FFC5
; $E001:
        jsr $FFC9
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
        pha
        jsr $FFC5
        pla
        rts
; $E01B:
        jsr $FFC9
        jsr $879B
        jmp $FFC5
; $E024:
        jsr $FFC9
        jsr $83A1
        jmp $FFC5
; --- Hand asm: $E030 anim-timer cluster ($E030-$E19D).
        .byte $FF, $FF, $FF
        lda #$AF
e030_32:
        sta $29
        ldy #$00
        ldx #$00
        jsr $F27D
        jsr $E070
        lda $A7
        beq e030_4b
        lda $29
        sec
        sbc #$10
        cmp #$10
        bcs e030_32
e030_4b:
        inc $29
        rts
; $E04E table:
        .byte $01, $02, $01, $02, $04, $04, $08, $08
        .byte $01, $02, $01, $02, $04, $04, $08, $08
        .byte $01, $02, $01, $02, $04, $08, $01, $02
        .byte $01, $02, $04, $08, $01, $02, $01, $02, $04, $08
; $E070:
        jsr $FFC9
        jsr $E079
        jmp $FFC5
e079:
        ldx #$00
        stx $A7
        lda #$07
        clc
        adc $13
        tay
        jsr $E1B8
        lda $03
        sta $0D
        lda #$05
        clc
        adc $13
        tay
        jsr $E1B8
        ldy #$1D
        jsr $EAE8
        lda #$00
        sta $0752
        lda $03
        cmp $8520
        bne e079_b0
        lda #$01
        sta $E9
        lda #$10
        sta $050C
        inc $B5
        rts
e079_b0:
        cmp $8521
        beq e079_ba
        cmp $8522
        bne e079_c5
e079_ba:
        ldy $29
        cpy #$A5
        bcc e079_c5
        ldy #$20
        sty $0752
e079_c5:
        cmp $851F
        beq e079_fc
        cmp $851A
        beq e079_e6
        cmp $851C
        beq e079_e6
        cmp $851B
        beq e079_e6
        cmp $851D
        bne e079_f9
        lda $17
        bne e079_f9
        inc $070E
e079_e5:
        rts
e079_e6:
        lda $F7
        and #$08
        beq e079_f9
        lda $0479
        bne e079_e5
        inc $075B
        lda #$16
        jmp $E187
e079_f9:
        jmp $E12B
e079_fc:
        lda #$8F
        ldy $02
        sta ($0E),y
        jsr $E292
        lda #$81
        sta $041A,x
        lda #$02
        sta $ED
        lda $29
        clc
        adc #$20
        and #$F0
        sta $0429,x
        lda $4D
        clc
        adc #$0F
        and #$F0
        sta $0424,x
        lda $3B
        adc #$00
        sta $041F,x
        ldx #$00
        lda $5F
        lsr a
        clc
        adc $13
        sta $00
        pha
        lda #$00
        sta $01
        jsr $E1BE
        pla
        clc
        adc #$02
        adc $13
        sta $00
        lda #$00
        sta $01
        jsr $E1BE
        lda $B5
        cmp #$01
        bne e19d
        lda $0503
        bne e19e
        lda $C8
        ldy $0728
        beq e16f
        and #$09
        beq e16e
        lsr a
        lsr a
        lsr a
        tay
        iny
        cpy $5F
        bne e16e
        tya
        ora $A7
        sta $A7
e16e:
        rts
e16f:
        and #$06
        beq e19e
        and #$04
        beq e179
        inc $3B
e179:
        lda #$00
        sta $13
        sta $0759
        sta $075A
        sta $70
        lda #$10
        sta $0736
        inc $0726
        ldx #$05
e18f:
        lda $B6,x
        beq e198
        jsr $DD3D
        inc $B6,x
e198:
        dex
        bpl e18f
        ldx $10
e19d:
        rts
e19e:
; --- Hand asm: $E19E timer check + $E1B8 probe + $E1E6 clamp.
        lda $13
        beq e19e_a8
        lda $29
        cmp #$E4
        bcs e19e_ae
e19e_a8:
        lda $19
        cmp #$02
        bcc e19d
e19e_ae:
        lda #$00
        sta $13
        inc $0736
        jmp $E18A
; $E1B8:
        sty $00
        lda #$01
        sta $01
e1be:
        ldy $00
        jsr $EAE8
        jsr $850C
        bcc e1be_d2
        ldy $00
        lda $A7,x
        ora $E04E,y
        sta $A7,x
        rts
e1be_d2:
        dec $00
        dec $01
        bpl e1be
        rts
; $E1D9/$E1DB tables:
        .byte $0C, $F4, $04, $FC
; $E1DD:
        jsr $FFC9
        jsr $E1E6
        jmp $FFC5
; $E1E6:
        lda $0480
        cmp #$F8
        bcs e1e6_34
        ldy $80
        cpy #$08
        beq e1e6_f7
        cpy #$09
        beq e1e6_f7
e1e6_f7:
        clc
        adc #$03
        sta $39
        lda $047E
        cpy #$08
        bne e1e6_14
        dec $39
        dec $39
        dec $39
        lda $CC
        clc
        adc #$0A
        ldy $5F
        dey
        adc $E1DB,y
e1e6_14:
        clc
        adc #$04
        adc $072C
        sta $5D
        lda $072A
        adc #$00
        sta $4B
        ldx #$10
        ldy #$1C
        jsr $EAE8
        cmp $851E
        beq e1e6_35
        jsr $850C
        bcs e1e6_6a
e1e6_34:
        rts
e1e6_35:
        lda $0786
        beq e1e6_6a
        lda #$42
        ldy $02
        sta ($0E),y
        jsr $E292
        lda #$01
        sta $041A,x
        lda #$04
        sta $ED
        lda $39
        and #$F0
        sta $0429,x
        lda $5D
        and #$F0
        sta $0424,x
        lda $4B
        sta $041F,x
        lda $80
        sec
        sbc #$08
        cmp #$02
        bcc e1e6_8c
        bcs e1e6_77
e1e6_6a:
        lda $80
        sec
        sbc #$08
        cmp #$02
        bcc e1e6_8b
        lda #$02
        sta $EC
e1e6_77:
        lda #$18
        sta $0502
        ldy #$00
        lda $047E
        cmp $CC
        bcc e1e6_86
        iny
e1e6_86:
        lda $E1D9,y
        sta $70
e1e6_8b:
        rts
e1e6_8c:
        lda #$00
        sta $057D
        rts
; --- Hand asm: $E292 slot allocator + $E2F4 damage routine.
        ldx #$04
e292_94:
        lda $041A,x
        beq e292_9e
        dex
        bpl e292_94
        ldx #$00
e292_9e:
        ldy $02
        tya
        sta $042E,x
        lda $0E
        sta $0433,x
        lda $0F
        sta $0438,x
e292_ae:
        rts
; $E2AF damage/pattern tables (dmg table overlaps $E2AE rts):
        .byte $10, $0C, $0C, $0C, $08, $04, $04, $04
        .byte $20, $1C, $14, $10, $0C, $0C, $08, $08
        .byte $30, $28, $24, $20, $18, $14, $10, $0C
        .byte $60, $48, $38, $30, $28, $20, $1C, $18
        .byte $90, $78, $60, $48, $38, $30, $28, $20
        .byte $E0, $A0, $80, $70, $60, $50, $40, $30
        .byte $E0, $C0, $A0, $90, $80, $70, $60, $50
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
; $E2F4:
        ldy $A1,x
        lda $0518
        bne e2f4_08
        lda $6DD5,y
        and #$10
        beq e2f4_05
        lda #$0A
        cpy #$06
        bne e2f4_05
        lda #$14
e2f4_05:
        sta $05E8
e2f4_08:
        lda $6DF9,y
        and #$0F
        sta $0C
        lda $0518
        bne e2f4_68
        lda #$01
        sta $E9
        sta $00
        jsr $E399
        lda $0C
        asl a
        asl a
        asl a
        adc $0779
        tay
        lda $E2AE,y
        ldy $070F
        beq e2f4_2f
        lsr a
e2f4_2f:
        sta $0C
        lda $0774
        sec
        sbc $0C
        sta $0774
        lda $074F
        ora #$40
        sta $074F
        bcs e2f4_4c
        lda #$00
        sta $0774
        inc $0494
e2f4_4c:
        lda #$20
        sta $050C
        lda #$04
        sta $0518
        lda #$00
        sta $0400
        lda $A7
        and #$FB
        sta $A7
        lda #$FE
        sta $057D
        sec
        rts
e2f4_68:
        clc
e2f4_69:
        rts
; --- Hand asm: $E36A knockback tables + $E371/$E3B9/$E442.
        .byte $0C, $F4, $0C, $04, $FC, $0D, $F3
; $E371:
        lda #$00
        sta $00
        lda $0B
        bne e371_81
        lda #$18
        sta $0502
        jsr $E399
e371_81:
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $60,x
        iny
        iny
        lda $E369,y
        ldy $040E,x
        beq e371_95
        asl a
e371_95:
        sta $043E,x
        rts
; $E399:
        lda $A7
        and #$03
        sta $0D
        lda $60,x
        pha
        jsr $DC91
        pla
        sta $60,x
        iny
        cpy $0D
        beq e399_b8
        lda $00
        beq e399_b3
        iny
        iny
e399_b3:
        lda $E36C,y
        sta $70
e399_b8:
        rts
; $E3B9:
        lda $12
        lsr a
        txa
        and #$01
        bne e3b9_c7
        php
        pla
        eor #$01
        pha
        plp
e3b9_c7:
        bcs e399_b8
        jsr $E469
        ldy $87,x
        lda $6D17,y
        and #$C0
        cmp #$80
        bne e3b9_dd
        ldy $0710
        beq e442
        asl a
e3b9_dd:
        sta $D9
        ldy #$02
        lda $77,x
        beq e3b9_ed
        bmi e3b9_e8
        dey
e3b9_e8:
        tya
        cmp $66,x
        bne e441
e3b9_ed:
        lda $13
        bne e442
        jsr $E9D8
        jsr $E9F9
        bcc e442
        lda $D9
        beq e413
        cmp #$40
        beq e431
        lda $0710
        beq e413
        lda #$00
        sta $044C,x
        jsr $E431
        asl $77,x
        asl $77,x
        rts
e413:
        ldy $87,x
        lda $6D17,y
        ldy #$10
        and #$10
        beq e413_24
        lda #$02
        sta $EC
        ldy #$00
e413_24:
        sty $EE
        dec $30,x
        dec $30,x
        lda #$F2
        sta $87,x
e42e:
        rts
        .byte $F8, $08
e431:
        lda #$10
        sta $EE
        ldy $66,x
        lda $E42E,y
        sta $77,x
        lda #$F8
        sta $0584,x
e441:
        rts
e442:
        jsr $E975
        jsr $E9F9
        bcc e441
        ldy $87,x
        lda $6D17,y
        and #$20
        bne e457
        lda #$00
        sta $87,x
e457:
        lda $0518
        bne e441
        lda $6D17,y
        and #$07
        jsr $E30D
        ldy $66,x
        jmp $E3B1
; --- Hand asm: $E469 box setup + $E490 scan + $E4D9 dispatch.
        ldy $87,x
        lda $6D17,y
        ldy #$03
        and #$08
        beq e476
        ldy #$0A
e476:
        sty $06
        lda $30,x
        clc
        adc #$07
        sta $05
        lda #$02
        sta $07
        lda $CE
        clc
        adc #$03
        sta $04
        rts
; $E48A:
        lda $B6,x
        cmp #$01
        bne e4bb
        lda $040E,x
        bne e4bb
        ldy #$01
e498:
        sty $11
        lda $8D,y
        beq e4b8
        bmi e4b8
        jsr $E4BC
        lda #$01
        sta $0B
        jsr $E694
        ldy $11
        bcc e4b8
        lda $6D,y
        tay
        jmp $E38C
        ldy $11
e4b8:
        dey
        bpl e498
e4bb:
        rts
e4bc:
        lda $5A,y
        sec
        sbc $072C
        clc
        adc #$02
        sta $00
        lda #$04
        sta $02
        lda $36,y
        clc
        adc #$04
        sta $01
        lda #$06
        sta $03
        rts
; $E4D9:
        lda $A1,x
        cmp #$13
        beq e4f7
        ldy $0707
        dey
        cpy #$02
        bcc e4f7
        lda $12
        lsr a
        txa
        and #$01
        bne e4f5
        php
        pla
        eor #$01
        pha
        plp
e4f5:
        bcs e54f
e4f7:
        lda $B6,x
        cmp #$01
        bne e54f
        lda $040E,x
        bne e54f
        lda $C8
        and #$06
        asl a
        ora $C9
        and #$FC
        bne e54f
        jsr $E942
        jsr $E975
        jsr $E9F9
        bcc e54f
        lda $A8,x
        ora #$10
        sta $A8,x
        lda $A1,x
        cmp #$01
        bne e555
        lda $AF,x
        and #$7F
        cmp #$08
        bcc e538
        cmp #$0E
        bcc e555
        cmp #$10
        beq e555
        cmp #$11
        beq e555
e538:
        jsr $E771
        lda #$70
        sta $049C
        lda #$00
        sta $057D
        sta $70
        lda $AF,x
        and #$7F
        sta $049D
        rts
e54f:
        lda $A8,x
        and #$EF
        sta $A8,x
e555:
        rts
; --- Hand asm: $E556 dispatch + $E5BA box builder + $E617 scan.
        clc
        inx
        lda $0710
        bne e563
        lda $A1,x
        cmp #$17
        bcs e579
e563:
        jsr $E5F3
        jsr $E9D8
        jsr $E9F9
        bcc e579
        lda #$02
        sta $EC
        lda #$00
        sta $0B
        jmp $E371
e579:
        jsr $E5F3
        jsr $E975
        jsr $E9F9
        bcc e5f2
        jsr $E2EF
        bcc e59b
        lda $0444,x
        cmp #$02
        bcc e59b
        asl $057D
        jsr $DC91
        lda $E556,y
        sta $70
e59b:
        rts
; $E59C tables:
        .byte $12, $00, $05, $10, $05, $02, $02, $08
        .byte $0D, $20, $10, $20, $0D, $10, $00, $00
        .byte $00, $FC, $00, $FF, $02, $02, $02, $10
        .byte $18, $0F, $12, $14, $F0, $00
; $E5BA:
        lda $2A,x
        ldy $0444,x
        clc
        adc $E59C,y
        sta $05
        lda $E5A3,y
        sta $07
        lda $CD
        adc $E5AA,y
        sta $04
        lda $E5B1,y
        sta $06
        cpy #$02
        bcs e5e5
        lda $60,x
        lsr a
        bcc e5e5
        lda $04
        adc #$0D
        sta $04
e5e5:
        cpy #$04
        bne e5f2
        ldy $60,x
        lda $04
        adc $E5B7,y
        sta $04
e5f2:
        rts
; $E5F3:
        ldy $91,x
        lda $0210,y
        clc
        adc #$09
        sta $05
        lda #$01
        sta $07
        lda $0213,y
        sta $04
        lda #$0E
        sta $06
        lda $04
        adc $06
        bcc e616
        lda $04
        eor #$FF
        sta $06
e616:
        rts
; $E617:
        lda $C8
        asl a
        and #$0C
        ora $C9
        and #$FC
        bne e616
        lda $2A,x
        adc #$10
        cmp #$30
        bcc e616
        jsr $E5BA
        ldy #$01
e62f:
        sty $11
        lda $8D,y
        beq e649
        bmi e649
        jsr $E4BC
        jsr $E9F9
        ldy $11
        bcc e649
        lda #$02
        sta $EC
        jsr $E6E8
e649:
        dey
        bpl e62f
        jsr $E9A2
        jsr $E9F9
        bcc e616
        lda #$02
        sta $EC
        lda #$00
        sta $0B
        pla
        pla
        lda $80
        cmp #$09
        bne e66a
        lda #$FE
        sta $057D
        rts
e66a:
        jmp $E371
; --- Hand asm: $E66D table + $E677 dispatcher ($E66D-$E770).
        .byte $02, $03, $04, $06, $09, $0C, $12, $18
        .byte $32, $E0
; $E677:
        lda $0480
        cmp #$F8
        beq e6a6
        ldy $A1,x
        lda $6E41,y
        and #$10
        bne e6a6
        lda $B6,x
        cmp #$01
        bne e6a6
        jsr $E9A2
        lda #$00
        sta $0B
        ldy $A1,x
        cpy #$13
        beq e6ac
        cpy #$02
        beq e6ac
        jsr $E942
        jsr $E9F9
        bcs e6ae
e6a6:
        lda $A8,x
        and #$DF
        sta $A8,x
e6ac:
        clc
e6ad:
        rts
e6ae:
        ldy $A1,x
        lda $0B
        bne e6be
        lda $6DD5,y
        and #$20
        beq e6be
        jmp $E654
e6be:
        lda $0B
        bne e6cb
        cpy #$01
        bne e6cb
        lda $040E,x
        bne e6ac
e6cb:
        lda $0B
        beq e6f3
        lda $6DD5,y
        and #$20
        beq e6dd
        ldy $11
        lda $05CA,y
        bne e6e6
e6dd:
        ldy $A1,x
        lda $6DF9,y
        and #$20
        beq e6f3
e6e6:
        ldy $11
        lda #$00
        sta $7D,y
        lda #$F2
        sta $8D,y
        rts
e6f3:
        lda $80
        cmp #$08
        bne e708
        lda $0B
        bne e708
        lda $29
        cmp $2A,x
        bcc e6a6
        lda #$00
        sta $057D
e708:
        lda $A8,x
        and #$20
        bne e6ad
        lda $A8,x
        ora #$20
        sta $A8,x
        lda $80
        cmp #$09
        bne e723
        lda $0B
        bne e723
        lda #$FE
        sta $057D
e723:
        ldy $0777
        lda #$30
        sta $040E,x
        lda #$10
        sta $ED
        lda $C2,x
        sec
        sbc $E66C,y
        sta $C2,x
        beq e74c
        bcc e74c
        lda $A1,x
        cmp #$01
        beq e755
        lda $80
        cmp #$09
        beq e74a
        jsr $E371
e74a:
        sec
        rts
e74c:
        ldy $A1,x
        cpy #$01
        beq e755
        jmp $E880
e755:
        lda $AF,x
        and #$7F
        cmp #$08
        bcc e769
        cmp #$0E
        .byte $90, $10
        cmp #$10
        .byte $F0, $0C
        cmp #$11
        .byte $F0, $08
e769:
        lda #$00
        sta $040E,x
        sta $ED
        rts
; --- Hand asm: $E771 pickup subroutine ($E771-$E86F).
        lda $AF,x
        bmi e77d
        lda $3C,x
        tax
        jsr $C295
        ldx $10
e77d:
        lda $AF,x
        and #$7F
        tay
        cpy #$08
        bcs e79a
        lda #$A0
        sta $074B
        lda #$10
        sta $EB
        lda $0785,y
        ora #$01
        sta $0785,y
e797:
        jmp $DD47
e79a:
        lda #$08
        sta $EF
        cpy #$08
        bne e7bb
        lda $0728
        beq e7b5
        lda #$00
        sta $0728
        lda $07FB
        bne e7b5
        lda #$02
        sta $EB
e7b5:
        inc $0793
        jmp $E797
e7bb:
        cpy #$0E
        bcc e7f4
        cpy #$10
        bcs e80c
        lda #$10
        sta $EB
        lda #$00
        sta $EF
        tya
        tax
        inc $0775,x
        cpx #$0E
        bne e7e3
        ldy $0775,x
        cpy #$07
        bcc e7e3
        lda $079D
        ora #$08
        sta $079D
e7e3:
        tya
        asl a
        asl a
        asl a
        asl a
        sta $06FE,x
        ldx $10
        jmp $DD47
        .byte $07, $09, $0B, $0D
e7f4:
        jsr $E880
        lda $AF,x
        and #$7F
        tay
        lda $E7E6,y
        sta $0414,x
        lda #$08
        sta $EF
        lda #$00
        sta $0504,x
        rts
e80c:
        lda #$10
        sta $EB
        lda #$00
        sta $EF
        cpy #$12
        bne e81d
        inc $0700
        bne e86d
e81d:
        cpy #$13
        bne e82b
        lda $079C
        ora #$20
        sta $079C
        bne e86d
e82b:
        cpy #$14
        bne e839
        lda $0798
        ora #$10
        sta $0798
        bne e86d
e839:
        cpy #$15
        bne e847
        lda $079A
        ora #$40
        sta $079A
        bne e86d
e847:
        lda #$08
        sta $EF
        lda #$00
        sta $EB
        lda #$10
        sta $05E2
        lda $0783
        asl a
        asl a
        asl a
        asl a
        sta $05E3
        tya
        sec
        sbc #$10
        tay
        lda $070C
        clc
        adc $05E2,y
        sta $070C
e86d:
        jmp $DD47
; --- Hand asm: $E870 table + $E880/$E8D5/$E8EC routines.
        .byte $90, $90, $8A, $90, $90, $90, $90, $90
        .byte $91, $8C, $91, $8C, $8C, $91, $8C, $91
; $E880:
        ldy $A1,x
        lda $6DD5,y
        and #$0F
        sta $0414,x
        lda $6DF9,y
        and #$C0
        beq e8bf
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        tax
        tay
        inc $05DE,x
        lda $05DE,x
        cmp #$06
        bne e8bf
        lda #$00
        sta $05DE,x
        ldx $10
        ror $0414,x
        lda $051B,x
        and #$07
        cpy #$02
        bne e8b8
        adc #$07
e8b8:
        tay
        lda $E870,y
        sta $048E,x
e8bf:
        ldx $10
        lda #$25
        sta $0504,x
        lda #$00
        sta $043E,x
        lda #$02
        sta $B6,x
        lda #$04
        sta $EF
        sec
        rts
; $E8D5:
        lda $2A,x
        sta $05
        lda #$08
        sta $07
        lda $CD
        sta $04
        lda #$08
        sta $06
        jsr $E9A2
        jmp $E6A1
; $E8E7:
        lda $60,x
        eor #$03
        sta $60,x
        lda $71,x
        eor #$FF
        tay
        iny
        sty $71,x
        rts
; --- Hand asm: $E8FA tables + $E942 box builder ($E8FA-$E970).
        .byte $02, $0C, $03, $17, $02, $0C, $03, $0A
        .byte $04, $08, $0B, $03, $00, $18, $22, $08
        .byte $FE, $0C, $00, $30, $00, $08, $00, $08
        .byte $03, $02, $03, $70, $00, $08, $F6, $20
        .byte $0E, $04, $00, $10, $FC, $18, $10, $10
        .byte $00, $10, $00, $18, $08, $10, $00, $30
        .byte $F4, $28, $00, $20, $00, $60, $00, $80
        .byte $0E, $04, $10, $0E, $01, $06, $08, $03
        .byte $00, $20, $08, $18, $04, $10, $18, $18
; $E942:
        ldy $A1,x
        lda $6E1D,y
        asl a
        asl a
        tay
        lda $CD
        clc
        adc $E8FA,y
        sta $04
        lda $E8FB,y
        sta $06
        lda $2A,x
        clc
        adc $E8FC,y
        sta $05
        lda $E8FD,y
        sta $07
        lda $04
        adc $06
        bcc e970
        lda $04
        eor #$FF
        sta $06
e970:
        rts
; --- Hand asm: $E971 table + $E975/$E9A2/$E9D8 box builders.
        .byte $04, $00, $19, $1D
; $E975:
        lda $CC
        clc
        adc #$09
        sta $00
        lda #$0D
        sta $02
        ldy $17
        lda $29
        clc
        adc $E971,y
        sta $01
        lda $E973,y
        sta $03
        lda $00
        adc $02
        bcc e99b
        lda $00
        eor #$FF
        sta $02
e99b:
        rts
        .byte $F8, $02, $07, $00, $03, $03
; $E9A2:
        ldy #$00
        lda $047E
        pha
        cmp $CC
        bcs e9ad
        iny
e9ad:
        pla
        clc
        adc $E99C,y
        sta $00
        lda #$0E
        sta $02
        ldy #$00
        lda $80
        cmp #$08
        beq e9c4
        cmp #$09
        bne e9c5
e9c4:
        iny
e9c5:
        lda $0480
        clc
        adc $E99E,y
        sta $01
        lda $E9A0,y
        sta $03
        rts
        .byte $0E, $FF, $11, $02
; $E9D8:
        ldy $9F
        dey
        lda $CC
        clc
        adc #$08
        clc
        adc $E9D4,y
        sta $00
        lda #$05
        sta $02
        ldy $17
        lda $29
        clc
        adc $E9D6,y
        sta $01
        lda #$0C
        sta $03
        rts
; $E9F9:
        ldx #$01
e9fb:
        lda $04,x
        sec
        sbc $00,x
        clc
        adc $06,x
        sta $0F
        lda $02,x
        clc
        adc $06,x
        cmp $0F
        bcc ea11
        dex
        bpl e9fb
ea11:
        ldx $10
        rts
; $EA14:
        ldy #$1E
        bne ea1e
        ldy #$1E
        bne ea24
        ldy #$1F
ea1e:
        lda $30,x
        cmp #$90
        bcc ea31
ea24:
        txa
        clc
        adc #$07
        tax
        jsr $EAE8
        jsr $850C
        ldx $10
ea31:
        rts
; --- Hand asm: $EA32 routine + $EAA0 tables + $EAE8 ($EA32-$EB24).
        ldy $A1,x
        lda $6E41,y
        and #$0F
        sta $09
        inx
        lda $A7,x
        and #$F0
        sta $A7,x
        lda #$15
        clc
        adc $09
        sta $00
        lda #$00
        sta $01
        jsr $E1BE
        lda #$14
        clc
        adc $09
        sta $00
        lda #$00
        sta $01
        jsr $E1BE
        lda $02
        sec
        sbc #$10
        sta $044B
        lda $0E
        sta $DA
        lda $0F
        sta $DB
        lda #$01
        ldy $70,x
        bmi ea75
        lsr a
ea75:
        clc
        adc #$10
        clc
        adc $09
        sta $00
        pha
        lda #$00
        sta $01
        jsr $E1BE
        pla
        clc
        adc #$02
        sta $00
        lda #$00
        sta $01
        jsr $E1BE
        dex
        lda $0E
        sta $DC
        lda $0F
        sta $DD
        lda $03
        sta $D9
        rts
; $EAA0 tables:
        .byte $17, $09, $17, $09, $14, $0C, $14, $0C
        .byte $15, $0B, $15, $0B, $12, $0E, $12, $0E
        .byte $0E, $02, $0E, $02, $08, $08, $0E, $02
        .byte $0E, $02, $08, $08, $00, $0F, $04, $04
        .byte $E6, $E6, $FA, $FA, $00, $00, $E0, $E0
        .byte $EC, $EC, $F0, $F0, $FA, $FA, $E8, $E8
        .byte $E7, $E7, $F8, $F8, $00, $EA, $E5, $E5
        .byte $EB, $EB, $F0, $E1, $E0, $00, $F0, $E8
        .byte $00, $D0, $A0, $70, $60, $60, $61, $62
; $EAE8:
        sty $0C
        lda $4D,x
        clc
        adc $EAA0,y
        sta $0E
        lda $3B,x
        adc #$00
        cmp #$04
        bcs eb1d
        tay
        lda $0E
        lsr a
        lsr a
        lsr a
        lsr a
        clc
        adc $EAE0,y
        sta $0E
        lda $EAE4,y
        sta $0F
        ldy $0C
        lda $29,x
        clc
        adc $EAC0,y
        and #$F0
        sta $02
        tay
        cpy #$D0
        bcc eb20
eb1d:
        lda #$40
        .byte $2C
eb20:
        lda ($0E),y
        sta $03
        rts
; --- Hand asm: $EB25 tables + $EBB8 OAM writer ($EB25-$EBEF).
        .byte $F5, $00, $02, $F5, $04, $06, $F5, $08
        .byte $0A, $F5, $0C, $0E, $F5, $00, $02, $F5
        .byte $10, $12, $F5, $46, $48, $F5, $4A, $4C
        .byte $F5, $00, $02, $F5, $26, $06, $28, $2A
        .byte $30, $2C, $2E, $F5, $34, $36, $38, $F5
        .byte $3A, $3C, $F5, $46, $48, $4E, $50, $52
        .byte $56, $58, $F5, $5A, $5C, $5E, $F5, $1C
        .byte $1E, $F5, $20, $22, $F5, $08, $0A, $F5
        .byte $0C, $24, $28, $2A, $2C, $F5, $2E, $60
        .byte $34, $36, $38, $F5, $3A, $62, $F5, $14
        .byte $16, $F5, $18, $1A, $F5, $3E, $40, $F5
        .byte $42, $44, $F5, $01, $01, $F5, $03, $03
        .byte $F5, $71, $73, $F5, $75, $77, $F5, $21
        .byte $23, $F5, $25, $27, $F5, $81, $83, $F5
        .byte $AD, $AF, $00, $06, $0C, $18, $1E, $24
        .byte $12, $30, $36, $54, $4E, $5A, $60, $66
        .byte $6C, $10, $0C, $00, $04, $04, $00, $14
        .byte $EC, $0C, $08, $01, $02, $03, $04, $03
        .byte $02, $01, $00
; $EBB8:
ebb8:
        lda $C8
        and #$06
        bne ebef
        lda $12
        and #$38
        lsr a
        lsr a
        lsr a
        tay
        lda $29
        adc #$08
        adc $EBB0,y
        sta $0208
        lda $CC
        adc #$0C
        sta $020B
        lda $12
        and #$04
        lsr a
        adc #$68
        sta $0209
        ldy #$01
        lda $050C
        beq ebec
        lsr a
        and #$03
        tay
ebec:
        sty $020A
ebef:
        rts
; --- Hand asm: $EBF0 OAM/sprite updater ($EBF0-$ED76).
        lda $048D
        bne ebef
        ldx #$00
        stx $11
        lda #$08
        sta $90
        ldy #$00
        jsr $F27D
        ldx $11
        lda $29,x
        cpx #$00
        bne ec17
        ldy $0479
        beq ec17
        ldy $80,x
        cpy #$06
        bne ec17
        sbc #$04
ec17:
        sta $00
        lda #$F8
        sta $0480,x
        lda $13
        bne ebb8
        lda $0752
        beq ec40
        lda $29
        bpl ec40
        lda $70
        beq ec40
        lda $12
        lsr a
        lsr a
        lsr a
        lsr a
        and #$07
        tay
        lda $00
        sec
        sbc $EBB0,y
        sta $00
ec40:
        ldy $90,x
        lda $80,x
        tax
        lda $EB97,x
        tax
        lda $C8
        and #$C0
        bne ec62
        lda $0752
        pha
        lda $070E
        bne ec5b
        sta $0752
ec5b:
        jsr $ED7A
        pla
        sta $0752
ec62:
        lda $C8
        and #$30
        bne ec6b
        jsr $ED7A
ec6b:
        ldy #$14
ec6d:
        lda $0209,y
        cmp #$F5
        bne ec79
        lda #$F8
        sta $0208,y
ec79:
        dey
        dey
        dey
        dey
        bpl ec6d
        ldx $11
        ldy $90,x
        lda $0203,y
        sta $15,x
        lda $80,x
        cmp #$0B
        bne ec96
        lda #$40
        sta $020A,y
        sta $0216,y
ec96:
        pha
        lda $9F,x
        tax
        dex
        pla
        cmp #$05
        bne ecd0
        lda #$32
        sta $0219,y
        ldx $11
        lda $29,x
        sta $0218,y
ecac:
        lda $CC,x
        pha
        lda $9F,x
        tax
        pla
        clc
        adc #$0C
        clc
        adc $EBAB,x
        sta $021B,y
        php
        dex
        beq ecc5
        pla
        eor #$01
        pha
ecc5:
        plp
        bcc eccd
        lda #$F8
        sta $0218,y
eccd:
        jmp $ED67
ecd0:
        cmp #$07
        bne ece6
        lda #$54
        sta $0219,y
        ldx $11
        lda $29,x
        clc
        adc #$10
        sta $0218,y
        jmp $ECAC
ece6:
        cmp #$08
        bne ed02
; $ECEA:
        ldx $11
        lda $15,x
        ldy $9F,x
        clc
        adc $EBAD,y
        sta $047E,x
        ldy $90,x
        lda $29,x
        sec
        sbc #$04
        sta $0480,x
        rts
ed02:
        ldx $11
        lda $80,x
        cmp #$09
        bne ed1b
        jsr $ECEA
        clc
        adc #$25
        sta $0480,x
        lda $CC,x
        clc
        adc #$10
        sta $047E,x
ed1b:
        lda $80
        cmp #$0C
        bcc ed66
        lda $049D
        asl a
        tay
        lda $EE7F,y
        sta $0221
        lda $EE80,y
        sta $0225
        lda $29
        sec
        sbc #$10
        sta $0220
        sta $0224
        lda $CC
        clc
        adc #$08
        sta $0223
        adc #$08
        sta $0227
        lda #$01
        sta $0222
        lda #$41
        sta $0226
        ldy $049D
        cpy #$10
        bcc ed66
        lda $F0FC,y
        sta $0222
        ora #$40
        sta $0226
ed66:
        rts
ed67:
        ldx $11
        lda $0218,y
        sta $0480,x
        lda $021B,y
        sta $047E,x
        jmp $ED02
; --- Hand asm: $ED78 table tail + $ED7A OAM builder ($ED78-$EE50).
        .byte $F8, $08
; $ED7A:
        sty $08
        stx $09
        lda $EB25,x
        sta $0201,y
        lda $EB26,x
        sta $0205,y
        lda $EB27,x
        sta $0209,y
        lda #$00
        sta $01
        ldx $11
        lda $C8,x
        sta $0B
        lda $CC,x
        pha
        lda $9F,x
        ldy $80,x
        tax
        pla
        cpy #$04
        bne edc1
        clc
        adc $ED77,x
        pha
        stx $D9
        ldx #$00
        ldy #$00
        jsr $F2D3
        lsr a
        lsr a
        lsr a
        dec $D9
        bne edbe
        lsr a
        lsr a
edbe:
        sta $0B
        pla
edc1:
        sta $02
        ldx $11
        lda $9F,x
        ldx $09
        ldy $08
        lsr a
        bne ede7
        asl $0B
        lda $EB25,x
        sta $0209,y
        lda $EB27,x
        sta $0201,y
        lda $02
        clc
        adc #$08
        sta $02
        lda #$40
        sta $01
ede7:
        ldx $11
        lda $050C,x
        beq edf1
        lsr a
        and #$03
edf1:
        ora $01
        ora $0752,x
        ldx $B5
        dex
        beq edfd
        ora #$20
edfd:
        sta $0202,y
        sta $0206,y
        sta $020A,y
        sta $020E,y
        lda $00
        sta $0200,y
        sta $0204,y
        sta $0208,y
        clc
        adc #$10
        sta $00
        lda #$08
        sta $0A
        ldx #$03
ee1f:
        lda $0A
        and $0B
        beq ee2a
        lda #$F8
        sta $0200,y
ee2a:
        iny
        iny
        iny
        iny
        lsr $0A
        dex
        bne ee1f
        ldy $08
        ldx $09
        lda $02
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
; --- Hand asm: $EE51 tables + $EEB2 sprite head ($EE51-$EF10).
        .byte $86, $86, $88, $88, $DC, $DE, $AC, $AC
        .byte $E4, $E6, $E8, $EA, $C0, $C2, $C0, $C4
        .byte $BA, $BC, $C6, $C8, $CA, $CC, $50, $50
        .byte $4E, $4E, $7C, $7E, $80, $82, $B6, $B8
        .byte $BB, $BD, $BF, $C1, $C3, $C3, $B2, $B2
        .byte $B4, $B4, $24, $24, $B0, $B0, $8C, $F5
        .byte $8E, $F5, $90, $F5, $92, $F5, $94, $F5
        .byte $96, $F5, $98, $F5, $9A, $F5, $66, $F5
        .byte $00, $F5, $72, $F5, $72, $F5, $72, $F5
        .byte $72, $F5, $83, $83, $81, $81, $8A, $F5
        .byte $8A, $F5, $A8, $F5, $31, $31, $2F, $2F
        .byte $31, $31, $67, $67, $00, $02, $02, $00
        .byte $00
; $EEB2:
        cpy #$18
        bcc eec7
        tya
        sta $040E,x
        lda $91,x
        pha
        adc #$0F
        sta $91,x
        jsr $EF11
        pla
        sta $91,x
eec7:
        lda #$00
        sta $040E,x
        ldy $A1,x
        lda $6E1D,y
        pha
        lda $2A,x
        sta $00
        lda $CD
        sta $01
        lda #$02
        sta $02
        lda $12
        asl a
        asl a
        asl a
        asl a
        asl a
        and #$80
        ora #$01
        sta $03
        ldy $91,x
        lda $0504,x
        lsr a
        lsr a
        lsr a
        tax
        lda $EEAD,x
        tax
        jsr $F216
        jsr $EF08
        pla
        bpl ef06
        dex
        dex
        jsr $F216
ef06:
        ldx $10
ef08:
        lda $01FE,y
        ora #$40
        sta $01FE,y
        rts
; --- Hand asm: $EF11 builder dispatch + tails ($EF11-$F026).
        lda $040E,x
        beq ef19
        dec $040E,x
ef19:
        lda $2A,x
        sta $00
        lda $CD
        sta $01
        lda $60,x
        sta $02
        lda #$00
        sta $03
        lda $A1,x
        tay
        lda $6DD5,y
        asl a
        rol $03
        asl a
        rol $03
        tya
        asl a
        tay
        lda $6E65,y
        sta $0E
        lda $6E66,y
        sta $0F
        ldy $91,x
        jmp ($000E)
; $EF4C:
        ldx #$06
        jsr $F216
        dex
        dex
        iny
        iny
        iny
        iny
        lda $00
        clc
        adc #$18
        sta $00
        jsr $F216
        lda $00
        sec
        sbc #$10
        sta $0200,y
        sec
        sbc #$28
        sta $01F4,y
        lda $01
        clc
        adc #$10
        sta $01F7,y
        sta $0203,y
        ldx #$AC
        lda $C9
        and #$02
        beq ef7f
        ldx #$F5
ef7f:
        txa
        sta $01F5,y
        sta $0201,y
        lda #$01
        sta $01F6,y
        sta $0202,y
        ldx $10
        rts
; $EF90:
        lda #$02
        sta $02
        lda $81,x
        ldx #$26
        cmp #$00
        beq ef9f
        inx
        inx
ef9f:
        jsr $F216
        tya
        tax
        ldy $10
        lda $AF,y
        beq efb7
        lda $12
        and #$04
        bne efb7
        inc $01FB,x
        dec $01FF,x
efb7:
        lda $01FA,x
        ora #$40
        sta $01FE,x
        ldx $10
        rts
; $EFC4:
        lda #$02
        sta $02
        lda $81,x
        ldx #$2A
        asl a
        beq efcf
        inx
        inx
efcf:
        jmp $EF03
; $EFD2:
        lda #$02
        sta $02
        lda $AF,x
        ldx #$20
        cmp #$00
        beq efe6
        ldx #$22
        cmp #$08
        bcc efe6
        ldx #$24
efe6:
        jmp $F0C6
        .byte $03, $03, $02, $02, $01, $01, $00, $00, $00
; $EFF2:
        lda #$01
        sta $02
        lda $71,x
        bpl effc
        inc $02
effc:
        ldx #$1E
        lda $12
        and #$10
        bne f00a
        lda $03
        ora #$80
        sta $03
f00a:
        jsr $F216
        ldx $10
        ldy $91,x
        lda $71,x
        bpl f017
        eor #$FF
f017:
        lsr a
        lsr a
        tax
        lda $0207,y
        sec
        sbc $EFE9,x
        sta $0207,y
        ldx $10
        rts
; --- Hand asm: $F027 builder tails ($F027-$F10B).
        lda $03
        ldy $AF,x
        bne f02f
        ora #$80
f02f:
        cpy #$00
        bpl f037
        inc $00
        inc $00
f037:
        sta $03
        ldy $91,x
        lda $12
        lsr a
        lsr a
        lsr a
        and #$01
        tax
        inx
        stx $02
        ldx #$10
        jsr $F0C6
        lda $C9
        and #$0C
        bne f0a7
        lda $AF,x
        bmi f0a7
        ldy $91,x
        lda $2A,x
        sec
        sbc $05DD
        beq f0a7
        ldy #$FF
f061:
        iny
        sec
        sbc #$03
        bpl f061
        sty $00
        ldy $91,x
        lda $12
        lsr a
        lda $00
        bcc f074
        lda #$00
f074:
        lsr a
        clc
        adc $05DD
        sta $0208,y
        adc $00
        sta $020C,y
        adc $00
        sta $0210,y
        lda $CD
        sta $020B,y
        sta $020F,y
        sta $0213,y
        lda #$01
        sta $020A,y
        sta $020E,y
        sta $0212,y
        lda #$BE
        sta $0209,y
        sta $020D,y
        sta $0211,y
f0a7:
        rts
; $F0A8:
        lda $00
        cmp #$B5
        bcc f0b5
        lda $03
        ora $0753
        sta $03
f0b5:
        lda #$12
        bne f0bb
        lda #$0C
f0bb:
        sta $05
        lda $12
        and #$08
        lsr a
        lsr a
        adc $05
        tax
f0c6:
        jsr $F216
        ldx $10
        rts
; $F0CC:
        sta $05
        lda $12
        and #$08
        lsr a
        lsr a
        adc $05
        tax
        jsr $F1F4
        ldx $10
        rts
; $F0E0:
        lda $C9
        and #$08
        bne f10b
        lda $12
        and #$38
        lsr a
        lsr a
        lsr a
        tax
        lda $00
        adc #$08
        adc $EBB0,x
        sta $0200,y
        ldx $10
        lda $01
        sta $0203,y
f0fc:
        lda #$01
        sta $0202,y
        lda $12
        and #$04
        lsr a
        adc #$68
        sta $0201,y
f10b:
        rts
; --- Hand asm: $F10C table + $F113/$F13C/$F17E tails ($F10C-$F1B4).
        .byte $03, $02, $00, $01, $01, $01
; $F113:
        lda #$02
        sta $02
        lda $AF,x
        and #$7F
        tax
        pha
        cpx #$10
        bcc f125
        lda $F0FC,x
        sta $03
f125:
        pla
        asl a
        adc #$2E
        tax
        jsr $F0C6
        lda $01FD,y
        cmp #$F5
        bne f137
        sta $01FC,y
f137:
        jmp $EF08
; $F13C:
        lda $C9
        and #$08
        bne f17d
        dec $00
        lda $00
        clc
        adc #$10
        sta $0200,y
        adc #$10
        sec
        sbc $AF,x
        sta $0204,y
        lda $00
        clc
        adc $AF,x
        sta $0208,y
        lda $01
        sta $0203,y
        sta $0207,y
        sta $020B,y
        lda #$76
        sta $0201,y
        lda #$74
        sta $0205,y
        sta $0209,y
        lda #$01
        sta $0202,y
        sta $0206,y
        sta $020A,y
f17d:
        rts
; $F17E:
        lda $A1,x
        cmp #$0A
        bne f188
        lda $AF,x
        bne f1ad
f188:
        lda $03
        ora #$80
        sta $03
        lda #$02
        sta $02
        lda $81,x
        ldx #$16
        asl a
        beq f1a7
        lda $03
        and #$0F
        sta $03
        lda #$16
        jsr $F0BB
        jmp $EF08
f1a7:
        jsr $F0C6
        jmp $EF08
f1ad:
        ldx #$1A
        jsr $F216
        jmp $F0C6
; --- Hand asm: $F1B5 attr helper + $F1D7 cull + $F1F4 builder ($F1B5-$F26B).
        ora $03
        sty $09
        stx $08
        ldx $10
        ldy $040E,x
        beq f1cc
        and #$FC
        sta $04
        tya
        lsr a
        and #$03
        ora $04
f1cc:
        ldy $09
        sta $0202,y
        sta $0206,y
        ldx $08
        rts
; $F1D7:
        lda #$08
        sta $0A
f1db:
        lda $0A
        and $C9
        beq f1e6
        lda #$F8
        sta $0200,y
f1e6:
        iny
        iny
        iny
        iny
        lsr $0A
        dex
        bne f1db
        ldx $08
        ldy $09
        rts
; $F1F4:
        lda $02
        lsr a
        lda $6ED4,x
        bcc f209
        sta $0205,y
        lda $6ED5,x
        sta $0201,y
        lda #$40
        bne f214
f209:
        sta $0201,y
        lda $6ED5,x
        sta $0205,y
        lda #$00
f214:
        bpl f236
        lda $02
        lsr a
        lda $EE51,x
        bcc f22b
        sta $0205,y
        lda $EE52,x
        sta $0201,y
        lda #$40
        bne f236
f22b:
        sta $0201,y
        lda $EE52,x
        sta $0205,y
        lda #$00
f236:
        pha
        lda #$01
        sta $0F
        pla
        jsr $F1B5
        lda $C9
        and #$F0
        bne f25d
        lda $00
        sta $0200,y
        sta $0204,y
        ldx #$02
        jsr $F1D7
        lda $01
        sta $0203,y
        clc
        adc #$08
        sta $0207,y
f25d:
        lda $00
        clc
        adc #$10
        sta $00
        tya
        clc
        adc #$08
        tay
        inx
        inx
        rts
; --- Hand asm: $F26C tables + $F27D/$F2D3 routines ($F26C-$F2FF).
        .byte $80, $40, $20, $10, $08, $04, $02, $01
        .byte $00, $08, $10, $18, $20, $28, $30, $38, $40
; $F27D:
        sty $00
        lda #$00
        sta $C8,y
        ldy #$03
f286:
        lda $4D,x
        clc
        adc $F274,y
        sta $0E
        lda $3B,x
f290:
        adc #$00
        sta $0F
        lda $0E
        cmp $072C
        lda $0F
        sbc $072A
        beq f2af
        sty $01
        lda $F270,y
        ldy $00
        ora $C8,y
        sta $C8,y
        ldy $01
f2af:
        dey
        bpl f286
        ldy $00
        lda $29,x
        clc
        adc #$10
        lda $19,x
        adc #$00
        cmp #$01
        beq f2c9
        lda #$F0
        ora $C8,y
        sta $C8,y
f2c9:
        lda $4D,x
        sec
        sbc $072C
        sta $CC,y
        rts
; $F2D3:
        lda #$00
        sta $02
        ldy #$07
f2d9:
        lda $4D,x
        clc
        adc $F274,y
        sta $0E
        lda $3B,x
        adc #$00
        sta $0F
        lda $0E
        cmp $072C
        lda $0F
        sbc $072A
        beq f2fa
        lda $02
        ora $F26C,y
        sta $02
f2fa:
        dey
        bpl f2d9
        lda $02
        rts
; --- Hand asm: $F300 sprite data ($F300-$F3FF).
        .byte $55, $AB, $D5, $AA, $5A, $4B, $95, $4A, $55, $A9, $54, $D5, $D6, $AA, $A4, $35
        .byte $4B, $89, $52, $55, $D9, $5B, $5F, $57, $75, $2A, $49, $42, $92, $22, $4D, $D5
        .byte $76, $DB, $D7, $2A, $A5, $24, $92, $28, $52, $A9, $7F, $DF, $DB, $6D, $4F, $89
        .byte $20, $24, $82, $88, $D2, $7B, $77, $AD, $AA, $54, $8A, $41, $48, $FF, $7F, $57
        .byte $7B, $5F, $12, $02, $92, $22, $02, $6A, $7B, $57, $AA, $6A, $A5, $48, $10, $FF
        .byte $FF, $77, $73, $7F, $45, $20, $40, $89, $08, $2A, $B5, $53, $95, $AA, $AA, $24
        .byte $6A, $FF, $FF, $BF, $D6, $57, $82, $00, $28, $49, $88, $A8, $D6, $AC, $A4, $D2
        .byte $8C, $DA, $FF, $FF, $BF, $D6, $B5, $08, $08, $20, $29, $82, $90, $D6, $56, $25
        .byte $A9, $A6, $DD, $FF, $FF, $AF, $DA, $35, $22, $80, $A0, $A2, $80, $A0, $5A, $A7
        .byte $94, $4A, $5B, $FD, $FF, $FF, $CD, $7A, $8B, $02, $01, $8A, $04, $22, $88, $76
        .byte $55, $52, $4A, $DB, $FF, $FF, $D7, $76, $3F, $2A, $20, $48, $49, $20, $08, $75
        .byte $97, $8A, $AC, $56, $FA, $CA, $8A, $A8, $A5, $4A, $01, $02, $95, $22, $08, $A0
        .byte $4A, $52, $55, $B5, $55, $33, $95, $4A, $55, $AB, $55, $A9, $2A, $55, $55, $DD
        .byte $37, $2A, $09, $4A, $AB, $6D, $57, $4A, $29, $AA, $B5, $D5, $9A, $4A, $A5, $54
        .byte $AB, $5A, $A5, $52, $55, $AA, $FD, $17, $A5, $00, $69, $6B, $7B, $93, $A2, $92
        .byte $74, $5B, $6D, $8D, $A2, $92, $5A, $5B, $AA, $2A, $4A, $DD, $FF, $98, $04, $20
; --- Hand asm: $F400 sprite data slice 2 ($F400-$F4FF).
        .byte $B7, $76, $AF, $48, $89, $64, $77, $75, $AD, $88, $94, $B2, $B6, $4A, $8B, $A2
        .byte $FF, $8F, $29, $00, $74, $CB, $FF, $08, $2A, $22, $FD, $AD, $5D, $09, $64, $49
        .byte $DD, $2A, $25, $EA, $FF, $D3, $08, $00, $7E, $F6, $3D, $02, $25, $52, $FF, $D3
        .byte $2D, $00, $35, $5A, $9F, $88, $D6, $FF, $B3, $00, $80, $7D, $FE, $0F, $80, $0A
        .byte $ED, $DF, $BA, $02, $90, $A6, $ED, $0A, $F2, $FF, $D3, $20, $00, $FD, $FC, $2F
        .byte $00, $0C, $DE, $7F, $D3, $02, $C0, $9A, $BE, $08, $FD, $BF, $0E, $01, $F0, $4F
        .byte $FF, $02, $40, $D2, $FF, $1D, $0D, $00, $EE, $D1, $23, $F8, $FF, $1C, $08, $E0
        .byte $3F, $FF, $03, $00, $C3, $FF, $37, $20, $00, $FD, $C3, $42, $FF, $3F, $03, $00
        .byte $FC, $DF, $F3, $00, $C0, $F5, $FF, $09, $00, $E0, $7F, $20, $F4, $FF, $37, $00
        .byte $C0, $FF, $3F, $03, $00, $D7, $FF, $13, $00, $50, $7F, $03, $F8, $FF, $3B, $00
        .byte $C0, $FF, $3F, $01, $C0, $E7, $FF, $03, $00, $B0, $BF, $00, $FD, $FF, $0E, $00
        .byte $F8, $FF, $8B, $00, $F0, $F7, $3F, $00, $00, $F7, $07, $E0, $FF, $F3, $00, $C0
        .byte $FF, $3F, $08, $C0, $EF, $FF, $02, $00, $F0, $3F, $00, $FF, $CF, $03, $80, $FF
        .byte $F7, $00, $00, $FF, $FF, $03, $00, $D0, $BF, $00, $FF, $3F, $0F, $00, $FD, $EF
        .byte $03, $00, $FC, $FD, $0F, $00, $C0, $FF, $00, $FC, $3F, $0F, $00, $FE, $DF, $03
        .byte $00, $FC, $FF, $0F, $00, $40, $FF, $02, $FC, $3F, $0F, $00, $FC, $FF, $03, $00
; --- Hand asm: $F500 sprite data slice 3 ($F500-$F5FF).
        .byte $FC, $FF, $0F, $00, $40, $FF, $01, $FC, $3F, $0F, $00, $FC, $FF, $03, $00, $FC
        .byte $FF, $2F, $00, $00, $FF, $03, $F8, $BF, $2E, $00, $FC, $DF, $0F, $00, $F0, $F7
        .byte $3F, $00, $00, $FF, $03, $F0, $FF, $BC, $00, $F0, $FF, $3E, $00, $C0, $DF, $FF
        .byte $00, $00, $FC, $3F, $00, $FF, $CF, $03, $00, $FF, $FF, $02, $00, $7E, $FF, $07
        .byte $00, $C0, $FF, $02, $F0, $FF, $BB, $00, $C0, $FF, $3F, $00, $80, $FF, $FF, $00
        .byte $00, $FD, $0F, $08, $C1, $FF, $BF, $00, $C0, $FF, $3F, $00, $C0, $FF, $5F, $00
        .byte $D0, $DD, $9D, $08, $A2, $FF, $FF, $00, $00, $FC, $FF, $08, $00, $FF, $77, $09
        .byte $A0, $D6, $B7, $89, $A4, $62, $FF, $3F, $00, $A0, $FD, $55, $0A, $62, $DD, $55
        .byte $75, $FF, $07, $00, $C0, $FF, $0F, $40, $D0, $FF, $0F, $02, $E8, $DF, $A8, $20
        .byte $C8, $FF, $FF, $04, $00, $FC, $FF, $03, $00, $FC, $FF, $0F, $00, $D0, $FF, $03
        .byte $00, $D0, $FF, $FF, $00, $00, $FF, $FF, $00, $00, $FF, $FF, $03, $00, $FC, $BF
        .byte $00, $F0, $FF, $3F, $00, $C0, $FF, $BF, $00, $00, $FD, $FF, $00, $00, $F0, $0F
        .byte $FC, $FF, $3C, $00, $F0, $FF, $3F, $00, $F0, $FF, $3F, $00, $00, $C0, $F2, $FF
        .byte $DF, $00, $00, $FF, $FF, $00, $00, $FF, $FF, $01, $00, $00, $FC, $FF, $FF, $00
        .byte $C0, $FF, $7F, $00, $80, $FF, $FF, $00, $00, $00, $FF, $FF, $0F, $30, $FC, $FF
        .byte $0F, $00, $F0, $FF, $0F, $00, $00, $F0, $FF, $3F, $F0, $C3, $FF, $3F, $F0, $80
; --- Hand asm: $F600 sprite data slice 4 ($F600-$F6FF).
        .byte $FF, $0F, $00, $00, $F0, $FF, $0F, $F0, $C3, $FF, $2F, $FC, $03, $FC, $03, $F0
        .byte $0F, $FC, $FF, $00, $FF, $C0, $FF, $00, $3F, $00, $2C, $00, $FF, $C0, $FF, $0F
        .byte $FC, $03, $FC, $2F, $00, $00, $F0, $03, $FC, $C0, $FF, $2F, $FC, $00, $F0, $3F
        .byte $00, $00, $C0, $0B, $3C, $FC, $FF, $0F, $3F, $00, $FC, $0F, $00, $00, $FE, $03
        .byte $0F, $FF, $FF, $03, $3F, $70, $FF, $0F, $00, $00, $F8, $C0, $0F, $FF, $FF, $C3
        .byte $0F, $10, $FF, $03, $00, $00, $FF, $C0, $C3, $FF, $FF, $C2, $0F, $C0, $FF, $03
        .byte $00, $00, $3F, $C0, $C3, $FF, $FF, $C0, $03, $CC, $FF, $03, $00, $00, $BF, $C0
        .byte $C3, $FF, $FF, $C3, $03, $CC, $FF, $03, $00, $00, $FD, $00, $03, $FF, $FF, $07
        .byte $0F, $F0, $FF, $0F, $00, $00, $FC, $03, $00, $FC, $FF, $3F, $3C, $C0, $FF, $3F
        .byte $00, $00, $F0, $2F, $00, $00, $FF, $FF, $0F, $3F, $F0, $FF, $0F, $00, $00, $FE
        .byte $0F, $00, $00, $FF, $FF, $0F, $00, $F0, $FF, $2F, $00, $00, $FF, $0F, $00, $00
        .byte $FE, $FF, $FF, $03, $00, $FF, $0F, $00, $00, $FD, $FF, $03, $40, $B6, $FF, $F7
        .byte $FF, $47, $09, $00, $01, $F0, $2D, $94, $22, $77, $6B, $57, $A0, $FD, $DB, $FF
        .byte $21, $29, $CA, $26, $80, $02, $ED, $A9, $56, $52, $B7, $DA, $2A, $D6, $AD, $FD
        .byte $09, $D9, $52, $B7, $08, $88, $A9, $4A, $73, $29, $AA, $B6, $55, $A9, $AA, $55
        .byte $5B, $CB, $54, $6D, $55, $AD, $4A, $35, $55, $93, $2A, $55, $55, $95, $4A, $55
; --- Hand asm: $F700 sprite data slice 5 ($F700-$F7FF).
        .byte $36, $89, $52, $D5, $AD, $8A, $4A, $D5, $75, $95, $48, $5A, $5B, $55, $4A, $55
        .byte $6A, $F7, $1F, $00, $88, $FD, $3F, $24, $80, $F7, $AF, $09, $82, $FD, $AD, $88
        .byte $50, $AB, $5A, $23, $FB, $FF, $00, $00, $FC, $FF, $14, $00, $FC, $3F, $8F, $00
        .byte $FD, $CA, $2A, $80, $2D, $D9, $FF, $BF, $00, $00, $FC, $FF, $0A, $00, $FC, $FF
        .byte $03, $40, $BD, $3E, $0A, $40, $D1, $FF, $FF, $00, $00, $FC, $FF, $0F, $00, $F8
        .byte $FF, $07, $00, $3D, $BD, $02, $80, $F6, $FF, $5F, $00, $C0, $FF, $7F, $00, $00
        .byte $FF, $FF, $03, $00, $F8, $9F, $00, $F0, $FF, $FF, $00, $00, $FF, $FF, $00, $00
        .byte $FF, $FF, $03, $00, $E0, $3F, $00, $FE, $FF, $1D, $00, $F0, $FF, $0F, $00, $F0
        .byte $FF, $3F, $00, $00, $FC, $0F, $C0, $FF, $7F, $03, $00, $FD, $FF, $00, $00, $FE
        .byte $FF, $0F, $00, $80, $FF, $00, $F8, $FF, $3F, $00, $C0, $FF, $3F, $00, $C0, $FF
        .byte $FF, $00, $00, $F0, $3F, $00, $FD, $FF, $0F, $00, $F8, $FF, $03, $00, $F8, $FF
        .byte $3F, $00, $00, $FC, $07, $C0, $FF, $FF, $03, $00, $FC, $FF, $01, $00, $FC, $FF
        .byte $0F, $00, $C0, $FF, $02, $80, $FF, $FF, $03, $00, $FE, $FF, $02, $00, $FC, $FF
        .byte $0F, $00, $C0, $FF, $21, $00, $FC, $FF, $2F, $00, $F0, $FF, $0F, $00, $F0, $FF
        .byte $3F, $00, $80, $FF, $0F, $00, $60, $FF, $FF, $00, $00, $FE, $FF, $03, $00, $FC
        .byte $FF, $07, $00, $FE, $DD, $22, $40, $AD, $FD, $FF, $0B, $00, $D8, $DD, $22, $24
; --- Hand asm: $F800 sprite data slice 6 ($F800-$F8FF).
        .byte $D5, $6D, $55, $4A, $55, $6B, $A5, $B2, $54, $D5, $B5, $6C, $AB, $A9, $24, $55
        .byte $95, $54, $4B, $AD, $4A, $55, $55, $AB, $56, $A9, $B2, $6A, $AD, $4A, $AD, $AA
        .byte $56, $49, $A9, $6A, $2B, $4A, $55, $B5, $A6, $A5, $52, $75, $AD, $4A, $CA, $5A
        .byte $AB, $2A, $69, $55, $B5, $2A, $A9, $AA, $56, $55, $2A, $55, $AD, $55, $A5, $AA
        .byte $59, $95, $65, $95, $A9, $9A, $AA, $AA, $AA, $69, $AA, $A6, $AA, $6A, $D5, $2D
        .byte $89, $52, $55, $B7, $2A, $A9, $94, $75, $6D, $A5, $48, $6A, $AD, $55, $A5, $54
        .byte $A5, $DA, $FD, $17, $00, $88, $FE, $BF, $50, $20, $F0, $7F, $AB, $09, $82, $F5
        .byte $B7, $8A, $40, $D5, $AA, $56, $49, $FB, $FF, $02, $00, $E0, $FF, $0F, $0B, $00
        .byte $F7, $5F, $2F, $02, $D8, $2F, $B5, $0A, $60, $4B, $DA, $FF, $FF, $00, $00, $D0
        .byte $FF, $AF, $02, $00, $FD, $FF, $07, $00, $D6, $E7, $95, $00, $52, $E1, $FF, $FF
        .byte $03, $00, $C0, $FF, $FF, $01, $00, $FC, $FF, $0F, $00, $F0, $E3, $AB, $00, $A0
        .byte $F6, $FF, $3F, $01, $00, $FC, $FF, $3F, $00, $00, $FF, $FF, $07, $00, $A0, $7F
        .byte $07, $00, $FC, $FF, $FF, $00, $00, $FC, $FF, $0F, $00, $C0, $FF, $FF, $03, $00
        .byte $00, $FF, $07, $C0, $FF, $FF, $0E, $00, $C0, $FF, $FF, $00, $00, $FC, $FF, $3F
        .byte $00, $00, $F8, $3F, $00, $FC, $FF, $F7, $00, $00, $FF, $FF, $03, $00, $E0, $FF
        .byte $FF, $02, $00, $C0, $FF, $02, $C0, $FF, $FF, $03, $00, $F0, $FF, $3F, $00, $00
; --- Hand asm: $F900 sprite data slice 7 ($F900-$F9FF).
        .byte $FF, $FF, $0F, $00, $00, $FD, $0F, $00, $FF, $FF, $3D, $00, $C0, $FF, $FF, $00
        .byte $00, $FC, $FF, $3F, $00, $00, $F0, $BF, $00, $F0, $FF, $FF, $01, $00, $F8, $FF
        .byte $0F, $00, $C0, $FF, $FF, $07, $00, $00, $FF, $07, $02, $F0, $FF, $FF, $00, $00
        .byte $FF, $FF, $03, $00, $E0, $FF, $FF, $03, $00, $C0, $FF, $83, $00, $E0, $FF, $FF
        .byte $03, $00, $F0, $FF, $3F, $00, $00, $FF, $FF, $2F, $00, $80, $FF, $8F, $00, $00
        .byte $F7, $FF, $3F, $00, $00, $FE, $FF, $0B, $00, $E0, $FF, $FF, $00, $00, $7F, $77
        .byte $0B, $40, $55, $DB, $FF, $BF, $02, $00, $74, $77, $8D, $82, $52, $6D, $5B, $95
        .byte $52, $55, $AD, $55, $2A, $53, $55, $6D, $2D, $6D, $AB, $A9, $A2, $A8, $55, $4A
        .byte $55, $55, $D5, $52, $55, $55, $AD, $6A, $96, $2A, $AB, $56, $AB, $4A, $B5, $AA
        .byte $56, $25, $95, $AA, $D6, $8A, $52, $55, $B5, $A6, $AA, $8A, $6A, $5B, $AB, $A2
        .byte $D2, $5A, $AD, $2A, $A5, $66, $55, $AB, $52, $AA, $AA, $56, $55, $A9, $54, $B5
        .byte $5A, $55, $A9, $B4, $6A, $55, $65, $AA, $55, $55, $55, $55, $AA, $56, $55, $55
        .byte $D7, $56, $A5, $48, $6A, $AD, $55, $55, $4A, $55, $A5, $DA, $FF, $95, $80, $80
        .byte $E8, $FF, $2D, $92, $20, $F0, $FD, $AD, $16, $22, $68, $F7, $AD, $8A, $08, $55
        .byte $AB, $6A, $55, $D2, $FE, $FF, $00, $00, $40, $FF, $FF, $70, $80, $80, $FF, $37
        .byte $BD, $08, $C0, $FD, $4A, $AD, $02, $62, $4B, $A9, $FF, $FF, $2F, $00, $00, $F0
; --- Hand asm: $FA00 sprite data slice 8 ($FA00-$FAFF).
        .byte $FF, $2F, $0A, $00, $F0, $FF, $DF, $01, $00, $DB, $A7, $37, $0A, $A0, $34, $F4
        .byte $FF, $FF, $03, $00, $00, $FE, $FF, $3F, $00, $00, $FC, $FF, $3F, $00, $40, $5F
        .byte $F9, $2A, $00, $A1, $DA, $FF, $FF, $12, $00, $00, $FF, $FF, $3F, $00, $00, $FC
        .byte $FF, $7F, $02, $00, $A8, $FD, $1D, $00, $D0, $FF, $FF, $3F, $00, $00, $FC, $FF
        .byte $3F, $00, $00, $F8, $FF, $FF, $01, $00, $00, $FD, $3F, $20, $F0, $FF, $FF, $2C
        .byte $00, $00, $FF, $FF, $0F, $00, $00, $FD, $FF, $DF, $00, $00, $40, $FF, $1D, $00
        .byte $FD, $FF, $3F, $03, $00, $E0, $FF, $FF, $03, $00, $C0, $FF, $FF, $3B, $00, $00
        .byte $C0, $FF, $0B, $00, $FF, $FF, $CF, $02, $00, $F0, $FF, $FF, $00, $00, $E0, $FF
        .byte $FF, $2F, $00, $00, $E0, $FF, $02, $40, $FF, $FF, $F3, $00, $00, $FC, $FF, $3F
        .byte $00, $00, $F4, $FF, $FF, $03, $00, $00, $F6, $BF, $00, $D0, $FF, $FF, $37, $00
        .byte $00, $FC, $FF, $1F, $00, $00, $FC, $FF, $FF, $03, $00, $00, $FD, $3F, $00, $40
        .byte $D7, $56, $A5, $48, $6A, $AD, $55, $55, $4A, $55, $A5, $DA, $FF, $95, $80, $80
        .byte $E8, $FF, $2D, $92, $20, $F0, $FD, $AD, $16, $22, $68, $F7, $AD, $8A, $08, $55
        .byte $AB, $6A, $55, $D2, $FE, $FF, $00, $00, $40, $FF, $FF, $70, $80, $80, $FF, $37
        .byte $BD, $08, $C0, $FD, $4A, $AD, $02, $62, $4B, $A9, $FF, $FF, $2F, $00, $00, $F0
        .byte $FF, $2F, $0A, $00, $F0, $FF, $DF, $01, $00, $DB, $A7, $37, $0A, $A0, $34, $F4
; --- Hand asm: $FB00 sprite data slice 9 ($FB00-$FBFF).
        .byte $FF, $FF, $03, $00, $00, $FE, $FF, $3F, $00, $00, $FC, $FF, $3F, $00, $40, $5F
        .byte $F9, $2A, $00, $A1, $DA, $FF, $FF, $12, $00, $00, $FF, $FF, $3F, $00, $00, $FC
        .byte $FF, $7F, $02, $00, $A8, $FD, $1D, $00, $D0, $FF, $FF, $3F, $00, $00, $FC, $FF
        .byte $3F, $00, $00, $F8, $FF, $FF, $01, $00, $00, $FD, $3F, $20, $F0, $FF, $FF, $2C
        .byte $00, $00, $FF, $FF, $0F, $00, $00, $FD, $FF, $DF, $00, $00, $40, $FF, $1D, $00
        .byte $FD, $FF, $3F, $03, $00, $E0, $FF, $FF, $03, $00, $C0, $FF, $FF, $3B, $00, $00
        .byte $C0, $FF, $0B, $00, $FF, $FF, $CF, $02, $00, $F0, $FF, $FF, $00, $00, $E0, $FF
        .byte $FF, $2F, $00, $00, $E0, $FF, $02, $40, $FF, $FF, $F3, $00, $00, $FC, $FF, $3F
        .byte $00, $00, $F4, $FF, $FF, $03, $00, $00, $F6, $BF, $00, $D0, $FF, $FF, $37, $00
        .byte $00, $FC, $FF, $1F, $00, $00, $FC, $FF, $FF, $03, $00, $00, $FD, $3F, $00, $40
        .byte $D7, $56, $A5, $48, $6A, $AD, $55, $55, $4A, $55, $A5, $DA, $FF, $95, $80, $80
        .byte $E8, $FF, $2D, $92, $20, $F0, $FD, $AD, $16, $22, $68, $F7, $AD, $8A, $08, $55
        .byte $AB, $6A, $55, $D2, $FE, $FF, $00, $00, $40, $FF, $FF, $70, $80, $80, $FF, $37
        .byte $BD, $08, $C0, $FD, $4A, $AD, $02, $62, $4B, $A9, $FF, $FF, $2F, $00, $00, $F0
        .byte $FF, $2F, $0A, $00, $F0, $FF, $DF, $01, $00, $DB, $A7, $37, $0A, $A0, $34, $F4
        .byte $FF, $FF, $03, $00, $00, $FE, $FF, $3F, $00, $00, $FC, $FF, $3F, $00, $40, $5F
; --- Hand asm: $FC00 sprite data slice 10 ($FC00-$FCFF).
        .byte $F9, $2A, $00, $A1, $DA, $FF, $FF, $12, $00, $00, $FF, $FF, $3F, $00, $00, $FC
        .byte $FF, $7F, $02, $00, $A8, $FD, $1D, $00, $D0, $FF, $FF, $3F, $00, $00, $FC, $FF
        .byte $3F, $00, $00, $F8, $FF, $FF, $01, $00, $00, $FD, $3F, $20, $F0, $FF, $FF, $2C
        .byte $00, $00, $FF, $FF, $0F, $00, $00, $FD, $FF, $DF, $00, $00, $40, $FF, $1D, $00
        .byte $FD, $FF, $3F, $03, $00, $E0, $FF, $FF, $03, $00, $C0, $FF, $FF, $3B, $00, $00
        .byte $C0, $FF, $0B, $00, $FF, $FF, $CF, $02, $00, $F0, $FF, $FF, $00, $00, $E0, $FF
        .byte $FF, $2F, $00, $00, $E0, $FF, $02, $40, $FF, $FF, $F3, $00, $00, $FC, $FF, $3F
        .byte $00, $00, $F4, $FF, $FF, $03, $00, $00, $F6, $BF, $00, $D0, $FF, $FF, $37, $00
        .byte $00, $FC, $FF, $1F, $00, $00, $FC, $FF, $FF, $03, $00, $00, $FD, $3F, $00, $40
        .byte $D7, $56, $A5, $48, $6A, $AD, $55, $55, $4A, $55, $A5, $DA, $FF, $95, $80, $80
        .byte $E8, $FF, $2D, $92, $20, $F0, $FD, $AD, $16, $22, $68, $F7, $AD, $8A, $08, $55
        .byte $AB, $6A, $55, $D2, $FE, $FF, $00, $00, $40, $FF, $FF, $70, $80, $80, $FF, $37
        .byte $BD, $08, $C0, $FD, $4A, $AD, $02, $62, $4B, $A9, $FF, $FF, $2F, $00, $00, $F0
        .byte $FF, $2F, $0A, $00, $F0, $FF, $DF, $01, $00, $DB, $A7, $37, $0A, $A0, $34, $F4
        .byte $FF, $FF, $03, $00, $00, $FE, $FF, $3F, $00, $00, $FC, $FF, $3F, $00, $40, $5F
        .byte $F9, $2A, $00, $A1, $DA, $FF, $FF, $12, $00, $00, $FF, $FF, $3F, $00, $00, $FC
; --- Hand asm: $FD00 sprite data slice 11 ($FD00-$FDFF).
        .byte $FF, $7F, $02, $00, $A8, $FD, $1D, $00, $D0, $FF, $FF, $3F, $00, $00, $FC, $FF
        .byte $3F, $00, $00, $F8, $FF, $FF, $01, $00, $00, $FD, $3F, $20, $F0, $FF, $FF, $2C
        .byte $00, $00, $FF, $FF, $0F, $00, $00, $FD, $FF, $DF, $00, $00, $40, $FF, $1D, $00
        .byte $FD, $FF, $3F, $03, $00, $E0, $FF, $FF, $03, $00, $C0, $FF, $FF, $3B, $00, $00
        .byte $C0, $FF, $0B, $00, $FF, $FF, $CF, $02, $00, $F0, $FF, $FF, $00, $00, $E0, $FF
        .byte $FF, $2F, $00, $00, $E0, $FF, $02, $40, $FF, $FF, $F3, $00, $00, $FC, $FF, $3F
        .byte $00, $00, $F4, $FF, $FF, $03, $00, $00, $F6, $BF, $00, $D0, $FF, $FF, $37, $00
        .byte $00, $FC, $FF, $1F, $00, $00, $FC, $FF, $FF, $03, $00, $00, $FD, $3F, $00, $40
        .byte $03, $01, $AD, $20, $07, $4A, $AA, $AD, $1E, $07, $29, $1F, $38, $FD, $80, $FD
        .byte $4A, $4A, $18, $69, $C0, $85, $01, $AD, $1D, $07, $09, $03, $85, $00, $A2, $00
        .byte $8E, $AE, $07, $AD, $02, $20, $A5, $00, $8D, $06, $20, $A5, $01, $18, $69, $08
        .byte $8D, $06, $20, $85, $01, $BD, $71, $04, $8D, $07, $20, $A9, $00, $9D, $71, $04
        .byte $E8, $E0, $07, $90, $DE, $A9, $FF, $8C, $A3, $03, $60, $23, $D8, $7F, $FF, $23
        .byte $F7, $01, $FF, $20, $CA, $0A, $FA, $F4, $DC, $E8, $E7, $ED, $E2, $E7, $EE, $DE
        .byte $21, $0C, $04, $EC, $DA, $EF, $DE, $21, $83, $5A, $CB, $23, $03, $5A, $CB, $21
        .byte $A3, $CB, $CC, $21, $BC, $CB, $CC, $21, $83, $01, $CA, $21, $9C, $01, $CA, $23
; --- Hand asm: $FE00 final bank7 tail ($FE00-$FF6F).
        .byte $03, $01, $CA, $23, $1C, $01, $CA, $21, $CC, $07, $DC, $DA, $EE, $ED, $E2, $E8
        .byte $E7, $22, $05, $16, $ED, $E8, $F4, $DA, $EF, $E8, $E2, $DD, $F4, $DD, $DA, $E6
        .byte $DA, $E0, $E2, $E7, $E0, $F4, $E0, $DA, $E6, $DE, $22, $45, $16, $E2, $E7, $DF
        .byte $E8, $F4, $F4, $EC, $DA, $EF, $DE, $DD, $9C, $F4, $F4, $E1, $E8, $E5, $DD, $F4
        .byte $F4, $E2, $E7, $22, $85, $16, $EB, $DE, $EC, $DE, $ED, $F4, $F4, $DB, $EE, $ED
        .byte $ED, $E8, $E7, $F4, $F4, $DA, $EC, $F4, $F4, $F2, $E8, $EE, $22, $C5, $16, $ED
        .byte $EE, $EB, $E7, $F4, $E9, $E8, $F0, $DE, $EB, $F4, $E8, $DF, $DF, $CF, $F4, $F4
        .byte $F4, $F4, $F4, $F4, $F4, $FF, $20, $5C, $D1, $20, $85, $D3, $87, $FE, $21, $CF
        .byte $05, $CF, $23, $D3, $01, $00, $FF
; $FE87:
        lda $07B0
        beq fea6
        dec $07B0
        pha
        ldx #$04
fe92:
        lda $FE82,x
        sta $0302,x
        dex
        bpl fe92
        pla
        and #$04
        beq fea5
        lda #$FF
        sta $0305
fea5:
        rts
fea6:
        inc $0738
        rts
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF
; $FED0:
        jsr $FFC9
fed3:
        stx $01
        lda $0464,x
        and #$C0
        sta $03
        asl a
        rol a
        rol a
        asl a
        tay
        lda $8500,y
        sta $0E
        lda $8501,y
        sta $0F
        lda $0464,x
        and #$3F
        asl a
        asl a
        sta $02
        lda $0740
        and #$01
        eor #$01
        asl a
        adc $02
        tay
        ldx $00
        lda ($0E),y
        sta $03A7,x
        iny
        lda ($0E),y
        sta $03A8,x
        ldy $04
        lda $05
        bne ff20
        lda $01
        lsr a
        bcs ff30
        rol $03
        rol $03
        rol $03
        jmp $FF36
ff20:
        lda $01
        lsr a
        bcs ff34
        lsr $03
        lsr $03
        lsr $03
        lsr $03
        jmp $FF36
ff30:
        lsr $03
        lsr $03
ff34:
        inc $04
ff36:
        lda $0471,y
        ora $03
        sta $0471,y
        inc $00
        inc $00
        ldx $01
        inx
        cpx #$0D
        bcc fed3
        jmp $FFC5
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte $FF, $FF, $FF, $FF
; --- Hand asm: $FF70 RESET + MMC1 serial helpers ($FF70-$FFDF).
; Absolute jsr/jmp operands are literals (segments are file-offset
; based in the cfg); labels are used only for relative branches.
reset:
        sei
        cld
        ldx #$00
        stx $2000
        inx
reset_wait:
        lda $2002
        bpl reset_wait
        dex
        beq reset_wait
        txs
        stx $8000
        stx $A000
        stx $C000
        stx $E000
        lda #$0F
        jsr $FF9D
        jsr $FFB1
        lda #$07
        jsr $FFCC
        jmp $C000
; $FF9D: MMC1 serial write (5 bits, LSB first) to $8000.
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
; $FFB1: MMC1 serial write to $A000.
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
; $FFC5: serial-write 0 to $E000 (entry used for bank-0 select).
        lda #$00
        beq serial_e000
; $FFC9: serial-write $0769 (current bank latch) to $E000.
        lda $0769
serial_e000:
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
.incbin "build/rom.nes", $1C010 + $3FE0, $20

.segment "CHR"
.incbin "build/rom.nes", $20010, $20000
