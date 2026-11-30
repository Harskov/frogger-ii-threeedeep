; the display list interrupt of the screen with D_00A1 zero (func_60B5 points VDSLST here): band D_00C7 takes its fine scroll and
; two playfield colours from D_0510, D_048C and D_0480; band 0 sets the character base and an eight-line background ramp; bands 2
; to 7 place and colour players 2 and 3; band 11 sets the background and the character base; each call steps the band
func_8D33:
        pha
        txa
        pha
        tya
        pha
        ldx     D_00C7
        ldy     D_0510,x
        lda     D_048C,x
        sta     WSYNC
        sty     HSCROL
        sta     COLPF2
        lda     D_0480,x
        sta     COLPF1
        cpx     #$00
        bne     @L_8D68
        lda     gCharacterBaseAddress
        sta     CHBASE
        lda     #$8E
        ldy     #$07
@L_8D5C:
        sta     WSYNC
        sta     COLBK
        sec
        sbc     #$02
        dey
        bpl     @L_8D5C
@L_8D68:
        cpx     #$02
        bne     @L_8D77
        lda     D_0536
        sta     HPOSP2
        lda     #$96
        sta     COLPM2
@L_8D77:
        cpx     #$03
        bne     @L_8D8E
        ldy     #$0A
        lda     #$08
@L_8D7F:
        sty     WSYNC
        dey
        bpl     @L_8D7F
        sta     COLPM2
        sta     COLPM3
        sta     COLPF3
@L_8D8E:
        cpx     #$04
        bne     @L_8DA6
        lda     gPlayer2HorizontalPosition_0532
        sta     HPOSP2
        lda     #$0E
        sta     COLPM2
        sta     COLPM3
        lda     gPlayer3HorizontalPosition_0521
        sta     HPOSP3
@L_8DA6:
        cpx     #$05
        bne     @L_8DAF
        lda     D_00CA
        sta     HPOSP2
@L_8DAF:
        cpx     #$06
        bne     @L_8DC3
        ldy     #$0F
@L_8DB5:
        sta     WSYNC
        sty     COLPM2
        sty     COLPM3
        dey
        cpy     #$06
        bcs     @L_8DB5
@L_8DC3:
        cpx     #$07
        bne     @L_8DD5
        lda     gPlayer2HorizontalPosition_0532
        sta     WSYNC
        sta     HPOSP2
        lda     #$0E
        sta     COLPM2
@L_8DD5:
        cpx     #$0B
        bne     @L_8DE6
        lda     #$D2
        sta     WSYNC
        sta     COLBK
        lda     #$18
        sta     CHBASE
@L_8DE6:
        inc     D_00C7
        pla
        tay
        pla
        tax
        pla
        rti
; the display list interrupt of the screens with D_00A1 past 1 (func_60B5 points VDSLST here): each band as in func_8D33; bands 0,
; 10 and 11 also change the background; band 3 moves players 2 and 3 to gPlayer2HorizontalPosition_0544 and gPlayer3HorizontalPosition_0545, player 2 coloured D_054C (or $36 when
; it is zero); band 11 moves them to gPlayer2HorizontalPosition_053C, spaced by a table entry D_00FB picks
func_8DEE:
        pha
        txa
        pha
        tya
        pha
        sei
        ldx     D_00C7
        ldy     D_0510,x
        lda     D_048C,x
        sta     WSYNC
        sty     HSCROL
        sta     COLPF2
        lda     D_0480,x
        sta     COLPF1
        cpx     #$00
        bne     @L_8E24
        lda     gCharacterBaseAddress
        sta     CHBASE
        lda     #$90
        ldy     #$08
@L_8E18:
        sta     WSYNC
        sta     COLBK
        clc
        adc     #$01
        dey
        bpl     @L_8E18
@L_8E24:
        cpx     #$0B
        bne     @L_8E5F
        lda     #$D2
        sta     WSYNC
        sta     COLBK
        lda     #$18
        sta     CHBASE
        cli
        ldy     D_00FB
        cpy     #$05
        beq     @L_8E48
        lda     #$0E
        sta     D_000B
        lda     #$34
        sta     D_000A
        ldy     #$02
        bne     @L_8E52
@L_8E48:
        lda     #$34
        sta     D_000B
        lda     #$2A
        sta     D_000A
        ldy     #$00
@L_8E52:
        lda     gPlayer2HorizontalPosition_053C
        sta     HPOSP2
        clc
        adc     D_8F2A+$1064,y
        sta     HPOSP3
@L_8E5F:
        cpx     #$0A
        bne     @L_8E73
        lda     #$92
        ldy     #$07
@L_8E67:
        sta     WSYNC
        dey
        bpl     @L_8E67
        sta     WSYNC
        sta     COLBK
@L_8E73:
        cpx     #$03
        bne     @L_8E92
        lda     gPlayer2HorizontalPosition_0544
        sta     HPOSP2
        lda     gPlayer3HorizontalPosition_0545
        sta     HPOSP3
        lda     D_054C
        bne     @L_8E8A
        lda     #$36
@L_8E8A:
        sta     COLPM2
        lda     #$2F
        sta     COLPM3
@L_8E92:
        inc     D_00C7
        pla
        tay
        pla
        tax
        pla
        rti
; the display list interrupt of the screen with D_00A1 at 1 (func_60B5 points VDSLST here): each band as in func_8D33; bands 0, 10
; and 11 also change the background (and the character base on 0 and 11); below the line gCount_FA sets, player 2 goes dark and
; moves to gPlayer2HorizontalPosition_052C
func_8E9A:
        pha
        txa
        pha
        tya
        pha
        sei
        ldx     D_00C7
        ldy     D_0510,x
        lda     D_048C,x
        sta     WSYNC
        sty     HSCROL
        sta     COLPF2
        lda     D_0480,x
        sta     COLPF1
        cpx     #$00
        bne     @L_8ED2
        lda     #$A8
        sta     COLBK
        lda     gCharacterBaseAddress
        sta     CHBASE
        lda     #$94
        ldy     #$08
@L_8EC9:
        sta     WSYNC
        dey
        bpl     @L_8EC9
        sta     COLBK
@L_8ED2:
        cpx     #$0B
        bne     @L_8EE4
        lda     #$D2
        sta     WSYNC
        sta     COLBK
        lda     #$18
        sta     CHBASE
        cli
@L_8EE4:
        cpx     #$0A
        bne     @L_8EF5
        ldy     #$F8
@L_8EEA:
        sta     WSYNC
        sty     COLBK
        dey
        cpy     #$EF
        bne     @L_8EEA
@L_8EF5:
        lda     VCOUNT
        asl     a
        sta     D_00F2
        lda     #$B1
        sec
        sbc     gCount_FA
        cmp     D_00F2
        bcs     @L_8F0F
        lda     #$00
        sta     COLPM2
        lda     gPlayer2HorizontalPosition_052C
        sta     HPOSP2
@L_8F0F:
        inc     D_00C7
        pla
        tay
        pla
        tax
        pla
        rti
; the keypad interrupt handler: when the flag in D_00FE is 2 or more, it stores the key code's low five bits in D_00FF; the flag is cleared either way
KeyboardImmediateHandler:
        lda     D_00FE
        cmp     #$02
        bcc     @L_8F24
        lda     KBCODE
        and     #$1F
        sta     D_00FF
@L_8F24:
        lda     #$00
        sta     D_00FE
        pla
        rti
