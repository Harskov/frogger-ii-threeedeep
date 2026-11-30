; The start vector: clears zero page and the POKEY, GTIA and ANTIC registers, takes the six BIOS vectors from D_8F2A+$14 (VVBLKD gets func_63A9),
; builds the bit-reversed byte table at D_3000 and through it writes to $3100 a mirrored copy of the bytes at $8A6D, up to their $FF end: the
; right half of each two-player shape. Then sets D_00A1 to 3, calls func_8018 and runs on into func_6086.
CartridgeStart:
        lda     #$00
        tax
@L_6003:
        sta     AUDF1,x
        sta     HPOSP0,x
        sta     DMACTL,x
        sta     D_0000,x
        inx
        bne     @L_6003
        ldx     #$0B
@L_6013:
        lda     D_8F2A+$14,x
        sta     VIMIRQ,x
        dex
        bpl     @L_6013
        lda     #$00
        sta     NMIEN
        sta     D_0003
        sta     AUDCTL
        sta     D_0082
        tax
        lda     #$03
        sta     GRACTL
        lda     #$11
        sta     PRIOR
        lda     #$3E
        sta     D_0007
        lda     #$02
        sta     CHACTL
        sta     SKCTL
        lda     #$28
        sta     PMBASE
        lda     #$40
        sta     D_0000
        sta     IRQEN
@L_604B:
        ldy     #$07
        txa
@L_604E:
        lsr     a
        rol     D_3000,x
        dey
        bpl     @L_604E
        inx
        bne     @L_604B
        lda     #<(D_8858+$215)
        sta     gPointer_90
        lda     #>(D_8858+$215)
        sta     gPointerHi_91
        lda     #<$3100
        sta     gPointer_94
        lda     #>$3100
        sta     gPointerHi_95
        ldy     #$00
@L_606A:
        lda     (gPointer_90),y
        tax
        lda     D_3000,x
        sta     (gPointer_94),y
        cmp     #$FF
        beq     @L_607F
        iny
        bne     @L_606A
        inc     gPointerHi_91
        inc     gPointerHi_95
        bne     @L_606A
@L_607F:
        ldx     #$03
        stx     D_00A1
        jsr     func_8018
; Clears zero page $83-$FF, sets the starting values (D_00F7 to $60, as the handler does at @L_6468) and seeds the
; stick's four edges at D_0550 from the limits at D_6FE9 that func_6F88 holds them to, then falls into func_60B5.
; The vertical-blank handler jumps here after setting D_0080 to 1: probably the start of a game.
func_6086:
        lda     #$00
        ldx     #$7C
@L_608A:
        sta     gPointer_83,x
        dex
        bpl     @L_608A
        jsr     func_824C
        lda     #$10
        sta     gCharacterBaseAddress
        lda     #$01
        sta     D_00A9
        sta     D_008A
        sta     D_00A1
        lda     D_0082
        sta     D_00A0
        lda     #$04
        sta     D_009C
        lda     #$60
        sta     D_00F7
        ldx     #$03
@L_60AC:
        lda     D_6FE9,x
        sta     D_0550,x
        dex
        bpl     @L_60AC
; builds screen D_00A1, entry D_00A0, behind a blank display: 8-byte blocks to the listed addresses (probably character shapes), the rows
; at D_1C00, the pieces drawn into the $2000 map, then each screen's VDSLST and extras; shows the display list at $1E00, gives VVBLKD to
; func_63A9 and loops on D_00E9. Restarts arrive by jmp, func_63A9's inside the interrupt, hence the stack reset here and the cli below.
func_60B5:
        ldx     #$FF
        txs
        lda     #$00
        sta     NMIEN
        ldx     #$07
@L_60BF:
        sta     HPOSP0,x
        dex
        bpl     @L_60BF
        lda     #<(D_8F2A+$106B)      ; one JVB to the RAM func_8844 clears: a blank screen
        sta     D_0005
        lda     #>(D_8F2A+$106B)
        sta     D_0006
        lda     #<func_877A
        sta     VVBLKD
        lda     #>func_877A
        sta     VVBLKD+1
        lda     #$C0
        sta     NMIEN
        jsr     func_8844
        jsr     func_8018
        lda     #$00
        ldy     #$1F
@L_60E6:
        sta     D_0500,y
        sta     D_1C00,y
        dey
        bpl     @L_60E6
        sta     D_00C9
        sta     gFlags_F9
        sta     D_00FF
        sta     D_00A7
        sta     D_00AA
        sta     D_00EB
        sta     D_00EC
        lda     D_00A1
        tax
        lda     D_8F2A+$865,x
        sta     D_00B8
        txa
        asl     a
        tax
        lda     D_8F2A+$859,x
        sta     gPointer_90
        lda     D_8F2A+$85A,x
        sta     gPointerHi_91
        lda     D_8F2A+$85F,x
        sta     gPointer_C0
        lda     D_8F2A+$860,x
        sta     gPointerHi_C1
        ldx     #$00
@L_611E:
        txa
        tay
        lda     (gPointer_C0),y
        sta     gPointer_94
        iny
        lda     (gPointer_C0),y
        sta     gPointerHi_95
        tya
        tax
        ldy     #$07
@L_612D:
        lda     (gPointer_90),y
        sta     (gPointer_94),y
        dey
        bpl     @L_612D
        lda     gPointer_90
        clc
        adc     #$08
        sta     gPointer_90
        lda     gPointerHi_91
        adc     #$00
        sta     gPointerHi_91
        inx
        cpx     D_00B8
        bcc     @L_611E
        lda     D_00A1
        asl     a
        tax
        lda     D_8F2A+$543,x
        sta     gPointer_C0
        lda     D_8F2A+$544,x
        sta     gPointerHi_C1
        lda     D_00A0
        asl     a
        tay
        lda     (gPointer_C0),y
        sta     gPointer_83
        iny
        lda     (gPointer_C0),y
        sta     gPointerHi_84
        ldy     #$0A
@L_6163:
        lda     (gPointer_83),y
        beq     @L_616D
        clc
        adc     D_00FC
        sta     D_1C00,y
@L_616D:
        dey
        bpl     @L_6163
        lda     RANDOM
        and     #$1F
        sta     D_00C5
        clc
        adc     D_1E19
        sta     D_1E19
        lda     D_1E1C
        clc
        adc     D_00C5
        sta     D_1E1C
        lda     D_00A1
        asl     a
        tax
        lda     D_8F2A+$F82,x
        sta     gPointer_C3
        lda     D_8F2A+$F83,x
        sta     gPointerHi_C4
        lda     D_8F2A+$519,x
        sta     gPointer_C0
        lda     D_8F2A+$51A,x
        sta     gPointerHi_C1
        lda     D_00A0
        asl     a
        tay
        lda     (gPointer_C0),y
        sta     gPointer_83
        iny
        lda     (gPointer_C0),y
        sta     gPointerHi_84
@L_61AC:
        ldy     #$00
        lda     (gPointer_83),y
        sta     gPointer_85
        inc     gPointer_83
        lda     (gPointer_83),y
        bne     @L_61BB
        jmp     @L_626C
@L_61BB:
        sta     gPointerHi_86
        inc     gPointer_83
        lda     (gPointer_85),y
        and     #$0F
        sta     D_00B5
        lda     (gPointer_85),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     gCount_B4
        inc     gPointer_85
@L_61CF:
        ldx     D_00B5
        ldy     #$00
        lda     gPointer_85
        sta     gPointer_B6
        lda     gPointerHi_86
        sta     gPointerHi_B7
        lda     (gPointer_83),y
        sta     gPointer_B0
        inc     gPointer_83
        lda     (gPointer_83),y
        bne     @L_61EA
        inc     gPointer_83
        jmp     @L_61AC
@L_61EA:
        sta     gPointerHi_B1
        inc     gPointer_83
        lda     (gPointer_83),y
        sta     D_00B8
        inc     gPointer_83
        lda     (gPointer_83),y
        sta     D_00B9
        inc     gPointer_83
        jmp     @L_6248
@L_61FD:
        dex
        bpl     @L_622C
        dec     D_00B8
        bmi     @L_61CF
        lda     gPointer_B0
        sec
        sbc     #$60
        sta     gPointer_B0
        lda     gPointerHi_B1
        sbc     #$00
        sta     gPointerHi_B1
        lda     gPointer_B0
        clc
        adc     D_00B9
        sta     gPointer_B0
        lda     #$00
        tay
        adc     gPointerHi_B1
        sta     gPointerHi_B1
        lda     gPointer_85
        sta     gPointer_B6
        lda     gPointerHi_86
        sta     gPointerHi_B7
        ldx     D_00B5
        jmp     @L_6248
@L_622C:
        lda     gPointer_B0
        clc
        adc     #$60
        sta     gPointer_B0
        lda     gPointerHi_B1
        adc     #$00
        sta     gPointerHi_B1
        lda     gPointer_B6
        clc
        adc     #$01
        adc     gCount_B4
        sta     gPointer_B6
        lda     gPointerHi_B7
        adc     #$00
        sta     gPointerHi_B7
@L_6248:
        lda     gPointer_B0
        clc
        adc     #$30
        sta     gPointer_B2
        lda     gPointerHi_B1
        adc     #$00
        sta     gPointerHi_B3
        ldy     #$00
@L_6257:
        lda     (gPointer_B6),y
        sta     (gPointer_B0),y
        lda     D_00B5
        beq     @L_6263
        lda     (gPointer_B6),y
        sta     (gPointer_B2),y
@L_6263:
        iny
        cpy     gCount_B4
        bcc     @L_6257
        beq     @L_6257
        bne     @L_61FD
@L_626C:
        jsr     func_87D8
        jsr     func_824C
        ldy     D_00A1
        ldx     #$FF
        stx     D_00C5
        lda     D_0098,y
        sta     D_00C6
@L_627D:
        ldx     D_00C5
        inx
        cpx     #$03
        bcs     @L_6292
        stx     D_00C5
        lda     D_00C6
        lsr     a
        sta     D_00C6
        bcc     @L_627D
        jsr     func_83A8
        beq     @L_627D               ; func_83A8 returns A = 0
@L_6292:
        jsr     func_80FB
        jsr     func_81B1
        lda     D_00A1
        bne     @L_629F
        jmp     @L_6330
@L_629F:
        cmp     #$01
        beq     @L_62C8
        lda     #<func_8DEE
        sta     VDSLST
        lda     #>func_8DEE
        sta     VDSLST+1
        lda     #>$2660
        sta     gPointerHi_E1
        lda     #<$2660
        sta     gPointer_E0
        ldy     #$00
        sty     D_054C
        jsr     func_866E
        ldy     #$01
        jsr     func_866E
        jsr     func_871C
        jmp     @L_636E
@L_62C8:
        lda     #<func_8E9A
        sta     VDSLST
        lda     #>func_8E9A
        sta     VDSLST+1
        ldy     #$15
@L_62D4:
        lda     D_8858+$2FE,y
        sta     D_3001,y
        sta     D_3017,y
        sta     D_302D,y
        lda     D_8858+$314,y
        sta     D_3081,y
        sta     D_3097,y
        sta     D_30AD,y
        dey
        bpl     @L_62D4
        jsr     func_845A
        lda     gPlayer2HorizontalPosition_052C
        sta     gPlayer2HorizontalPosition_052E
        sta     HPOSP2
        lda     #$00
        sta     D_0523
        sta     D_0524
        sta     SIZEM
        sta     gCount_FA
        lda     #$A8
        sta     D_052D
        lda     RANDOM
        and     #$7F
        sta     D_008D
        lda     #$70
        sta     D_00AE
        jsr     func_847F
        lda     D_00A0
        sta     D_00BE
        cmp     #$02
        bcc     @L_6326
        lda     RANDOM
@L_6326:
        sta     D_00F6
        lda     #$EA
        sta     D_000F
        sta     D_000B
        bne     @L_636E               ; always: A is $EA
@L_6330:
        lda     #<func_8D33
        sta     VDSLST
        lda     #>func_8D33
        sta     VDSLST+1
        jsr     func_842B
        lda     RANDOM
        sta     D_00CA
        lda     RANDOM
        sta     D_0536
        ldx     #$00
        stx     D_00C2
        stx     D_053A
        stx     D_0535
        stx     D_0537
        stx     D_00AB
        stx     SIZEM
        dex
        stx     D_0534
        jsr     func_875A
        lda     #$96
        sta     D_0538
        sta     D_000F
        lda     #$0E
        sta     D_000A
        sta     D_000B
@L_636E:
        lda     #$00
        sta     NMIEN
        lda     #<D_1E00
        sta     D_0005
        lda     #>D_1E00
        sta     D_0006
        lda     #<func_63A9
        sta     VVBLKD
        lda     #>func_63A9
        sta     VVBLKD+1
        lda     #$C0
        sta     NMIEN
        lda     D_008C
        beq     @L_6397
        lda     #$10
        jsr     func_84AC
        lda     #$00
        sta     D_008C
@L_6397:
        cli
@L_6398:
        lda     D_00E9
        beq     @L_63A6
        jsr     func_8123
        lda     #$00
        sta     D_00E9
        sta     HITCLR
@L_63A6:
        jmp     @L_6398
; The deferred vertical-blank handler: the game points VVBLKD here, as it does at func_877A, and both
; leave through the BIOS at $FCB2.
func_63A9:
        lda     #$00
        sta     D_00C7
        lda     #$18
        sta     CHBASE
        lda     #$0E
        sta     COLPF0
        sta     COLPF1
        lda     #$D2
        sta     COLPF2
        sta     COLBK
        jsr     func_8791
        lda     D_00E8
        bne     @L_63E0
        lda     D_00E9
        bne     @L_63DD
        lda     D_00F7
        cmp     #$14
        bcs     @L_63DD
        lda     #$36
        sta     COLPF2
        lda     #$08
        jsr     func_84AC
@L_63DD:
        jmp     @L_6473
@L_63E0:
        dec     D_00E8
        beq     @L_6441
        lda     D_00EB
        bne     @L_63EC
        lda     D_00EC
        beq     @L_6418
@L_63EC:
        inc     D_00E8
        lda     #$01
        ldx     D_00EC
        cpx     #$03
        bcc     @L_63F8
        lda     #$10
@L_63F8:
        sta     D_00C5
        sed
        lda     D_00EB
        sec
        sbc     D_00C5
        sta     D_00EB
        lda     D_00EC
        sbc     #$00
        sta     D_00EC
        cld
        lda     #$0D
        jsr     func_84AC
        lda     D_00C5
        sta     D_00BA
        jsr     func_8226
        jmp     @L_6473
@L_6418:
        lda     D_00F7
        bne     @L_642E
        lda     D_00CC
        cmp     #$0F
        beq     @L_6473
        lda     #$00
        sta     D_00CB
        sta     AUDC1
        sta     AUDC2
        beq     @L_6473
@L_642E:
        inc     D_00E8
        dec     D_00F7
        lda     #$02
        sta     D_00BA
        jsr     func_8226
        lda     #$0E
        jsr     func_84AC
        jmp     @L_6473
@L_6441:
        ldy     D_00A0
        lda     D_8F2A+$105E,y
        cmp     D_009B
        bne     @L_6468
        sta     D_008C
        lda     #$00
        sta     D_0098
        sta     D_0099
        sta     D_009A
        sta     D_009B
        lda     D_00A0
        cmp     #$05
        bne     @L_6466
        lda     D_00FC
        cmp     #$03
        beq     @L_6468
        inc     D_00FC
        bne     @L_6468
@L_6466:
        inc     D_00A0
@L_6468:
        lda     #$01
        sta     D_00A1
        lda     #$60
        sta     D_00F7
        jmp     func_60B5
@L_6473:
        lda     D_00E2
        and     #$03
        cmp     #$03
        bne     @L_648F
        ldx     D_0004
        ldy     #$18
@L_647F:
        lda     (gPointer_C3),y
        cpx     #$80
        bcc     @L_6489
        eor     D_0001
        and     #$F6
@L_6489:
        sta     D_0480,y
        dey
        bpl     @L_647F
@L_648F:
        inc     D_00E2
        inc     D_00A9
        ldx     #$0A
@L_6495:
        lda     D_1C00,x
        beq     @L_64A3
        and     #$7F
        clc
        adc     D_0500,x
        sta     D_0500,x
@L_64A3:
        dex
        bpl     @L_6495
        lda     D_00AA
        beq     @L_64BF
        inc     D_00AA
        cmp     #$FD
        bne     @L_64BF
        lda     #$84
        ldx     D_052D
        jsr     func_85F8
        sta     D_00AA
        lda     #$27
        sta     D_052D
@L_64BF:
        lda     D_00C9
        beq     @L_64F8
        lda     D_00E8
        bne     @L_64F8
        lda     D_00E2
        and     #$03
        bne     @L_64F8
        lda     gPlayer0HorizontalPosition
        clc
        adc     D_00AF
        sta     gPlayer0HorizontalPosition
        cmp     #$27
        bcc     @L_64DC
        cmp     #$CA
        bcc     @L_64E0
@L_64DC:
        sta     D_00E9
        bne     @L_64F8
@L_64E0:
        jsr     func_82F6
        jsr     func_81FE
        lda     D_00E4
        clc
        adc     D_00C9
        sta     D_00E4
        jsr     func_81EB
        inc     D_00C9
        bne     @L_64F8
        lda     #$01
        sta     D_00C9
@L_64F8:
        jsr     func_82E2
        ldx     #$0A
        stx     D_00C5
        lda     #>D_1E00
        sta     gPointerHi_91
@L_6503:
        lda     D_1C00,x
        bne     @L_650B
@L_6508:
        jmp     @L_65BE
@L_650B:
        bmi     @L_6563
        lda     D_0500,x
        cmp     #$10
        bcc     @L_6508
        sbc     #$10
        sta     D_0500,x
        inc     D_0510,x
        lda     D_00EA
        beq     @L_6533
        cpx     D_00A2
        bne     @L_6533
        lda     gPlayer0HorizontalPosition
        cmp     #$C8
        bcc     @L_652E
        sta     D_00E9
        bne     @L_6533
@L_652E:
        inc     gPlayer0HorizontalPosition
        jsr     func_82F6
@L_6533:
        lda     D_0500,x
        cmp     #$10
        bcc     @L_654F
        sbc     #$10
        sta     D_0500,x
        inc     D_0510,x
        lda     D_00EA
        beq     @L_654F
        cpx     D_00A2
        bne     @L_654F
        inc     gPlayer0HorizontalPosition
        jsr     func_82F6
@L_654F:
        lda     D_0510,x
        cmp     #$04
        bcc     @L_65BE
        txa
        asl     a
        tax
        jsr     func_80D2
        inx
        jsr     func_80D2
        jmp     @L_65B4
@L_6563:
        lda     D_0500,x
        cmp     #$10
        bcc     @L_65BE
        sbc     #$10
        sta     D_0500,x
        dec     D_0510,x
        lda     D_00EA
        beq     @L_6589
        cpx     D_00A2
        bne     @L_6589
        lda     gPlayer0HorizontalPosition
        cmp     #$29
        bcs     @L_6584
        sta     D_00E9
        bne     @L_6589
@L_6584:
        dec     gPlayer0HorizontalPosition
        jsr     func_82F6
@L_6589:
        lda     D_0500,x
        cmp     #$10
        bcc     @L_65A5
        sbc     #$10
        sta     D_0500,x
        dec     D_0510,x
        lda     D_00EA
        beq     @L_65A5
        cpx     D_00A2
        bne     @L_65A5
        dec     gPlayer0HorizontalPosition
        jsr     func_82F6
@L_65A5:
        lda     D_0510,x
        bpl     @L_65BE
        txa
        asl     a
        tax
        jsr     func_80A5
        inx
        jsr     func_80A5
@L_65B4:
        ldx     D_00C5
        lda     D_0510,x
        and     #$03
        sta     D_0510,x
@L_65BE:
        dec     D_00C5
        ldx     D_00C5
        bmi     @L_65C7
        jmp     @L_6503
@L_65C7:
        lda     D_0510
        sta     HSCROL
        lda     D_00A9
        cmp     #$20
        bcc     @L_65E1
        lda     #$00
        sta     D_00A9
        lda     #$10
        cmp     gCharacterBaseAddress
        bne     @L_65DF
        lda     #$14
@L_65DF:
        sta     gCharacterBaseAddress
@L_65E1:
        lda     D_00A1
        bne     @L_65E8
        jmp     @L_6830
@L_65E8:
        cmp     #$01
        bne     @L_65EF
        jmp     @L_66E6
@L_65EF:
        ldy     D_00FB
        cpy     #$05
        beq     @L_6606
        lda     #$0E
        sta     D_000F
        lda     D_00F4
        beq     @L_6602
        lda     #$06
        jsr     func_84AC
@L_6602:
        ldy     #$03
        bne     @L_6617
@L_6606:
        lda     #$2A
        sta     D_000F
        lda     D_00A0
        cmp     #$03
        bcc     @L_6615
        lda     #$05
        jsr     func_84AC
@L_6615:
        ldy     #$01
@L_6617:
        lda     gPlayer2HorizontalPosition_053C
        clc
        adc     D_8F2A+$1064,y
        ldx     #$03
@L_6620:
        sta     HPOSM0,x
        cpy     #$02
        bcc     @L_662C
        clc
        adc     #$02
        bne     @L_662E
@L_662C:
        adc     #$04
@L_662E:
        dex
        bpl     @L_6620
        lda     D_00A0
        cmp     #$03
        bcs     @L_663B
        lda     D_00F4
        beq     @L_6646
@L_663B:
        dec     gPlayer2HorizontalPosition_053C
        lda     gPlayer2HorizontalPosition_053C
        bne     @L_6646
        jsr     func_871C
@L_6646:
        ldy     #$00
        sty     D_054A
@L_664B:
        lda     D_0540,y
        bne     @L_665C
@L_6650:
        jsr     func_86EA
        ldy     D_054A
        jsr     func_866E
        jmp     @L_66D6
@L_665C:
        cmp     #$03
        bne     @L_6670
        lda     D_0542,y
        sec
        sbc     #$01
        sta     D_0542,y
        bne     @L_66D6
        sta     D_0540,y
        beq     @L_6650
@L_6670:
        lda     D_00E2
        and     #$07
        bne     @L_66D6
        lda     gPlayer2HorizontalPosition_0544,y
        clc
        adc     D_0548,y
        sta     gPlayer2HorizontalPosition_0544,y
        cmp     #$21
        bcs     @L_668B
        lda     #$00
        sta     D_0540,y
        beq     @L_66D6
@L_668B:
        ldx     D_054A
        lda     D_0540,x
        cmp     #$01
        bne     @L_66A9
        dec     D_0546,x
        lda     D_0546,x
        cmp     #$8C
        bcs     @L_66BE
        jsr     func_86A9
        ldy     D_054A
        lda     #$02
        bne     @L_66BB
@L_66A9:
        inc     D_0546,x
        lda     D_0546,x
        cmp     #$A8
        bcc     @L_66BE
        jsr     func_86A9
        ldy     D_054A
        lda     #$01
@L_66BB:
        sta     D_0540,y
@L_66BE:
        ldx     D_0546,y
        lda     D_00BC,y
        cpy     #$01
        beq     @L_66CD
        jsr     func_85F8
        bne     @L_66D0
@L_66CD:
        jsr     func_860D
@L_66D0:
        ldy     D_054A
        jsr     func_86B7
@L_66D6:
        inc     D_054A
        ldy     D_054A
        cpy     #$01
        bne     @L_66E3
        jmp     @L_664B
@L_66E3:
        jmp     @L_6947
@L_66E6:
        lda     D_00E2
        and     #$01
        beq     @L_66EF
        jmp     @L_6799
@L_66EF:
        inc     D_008D
        lda     D_008D
        cmp     #$D0
        bcc     @L_66FB
        lda     #$21
        sta     D_008D
@L_66FB:
        sta     HPOSP3
        clc
        adc     #$08
        ldx     #$03
@L_6703:
        sta     HPOSM0,x
        clc
        adc     #$02
        dex
        bpl     @L_6703
        lda     D_0524
        clc
        adc     D_00AE
        sta     D_00AE
        lda     D_0524
        bne     @L_6721
        ldx     D_00E2
        bne     @L_6734
        lda     #$01
        bne     @L_6731
@L_6721:
        lda     D_00AE
        cmp     #$70
        bcs     @L_672B
        lda     #$00
        beq     @L_6731
@L_672B:
        cmp     #$C0
        bcc     @L_6734
        lda     #$FF
@L_6731:
        sta     D_0524
@L_6734:
        lda     D_00A4
        beq     @L_673F
        lda     D_00E7
        bne     @L_673F
        jsr     func_820F
@L_673F:
        lda     D_00E2
        and     #$20
        cmp     #$20
        bne     @L_674B
        ldx     #$00
        beq     @L_674D
@L_674B:
        ldx     #$01
@L_674D:
        lda     D_0524
        beq     @L_6758
        bpl     @L_6756
        inx
        inx
@L_6756:
        inx
        inx
@L_6758:
        stx     D_0523
        jsr     func_847F
        lda     D_00AA
        bne     @L_6799
        lda     RANDOM
        bmi     @L_676C
        inc     gPlayer2HorizontalPosition_052E
        bne     @L_676F
@L_676C:
        dec     gPlayer2HorizontalPosition_052E
@L_676F:
        dec     D_052D
        lda     D_052D
        cmp     #$2D
        bcs     @L_6799
        lda     #$83
        ldx     D_052D
        jsr     func_85F8
        lda     #$B2
        sec
        sbc     gCount_FA
        sta     D_052D
        lda     gPlayer2HorizontalPosition_052C
        sta     gPlayer2HorizontalPosition_052E
        lda     RANDOM
        sta     D_00F1
        lda     #$01
        jsr     func_84AC
@L_6799:
        lda     D_00AA
        bne     @L_67A5
        lda     #$03
        ldx     D_052D
        jsr     func_85F8
@L_67A5:
        lda     #$0E
        sta     COLPM2
        lda     gPlayer2HorizontalPosition_052E
        sta     HPOSP2
        lda     D_00E2
        and     #$07
        cmp     #$05
        beq     @L_67BB
        jmp     @L_6947
@L_67BB:
        lda     D_00A0
        bne     @L_67C5
        jsr     func_845A
        jmp     @L_6947
@L_67C5:
        bit     gFlags_052B
        bmi     @L_67DA
        inc     gCount_FA
        lda     gCount_FA
        cmp     D_052A
        bcc     @L_67E3
        ldy     #$FF
        sty     gFlags_052B
        bmi     @L_67E3
@L_67DA:
        dec     gCount_FA
        lda     gCount_FA
        bne     @L_67E3
        jsr     func_845A
@L_67E3:
        ldx     #$00
        lda     #$C2
        sec
        sbc     gCount_FA
        tay
@L_67EB:
        lda     D_3000,x
        sta     D_2E00,y
        iny
        inx
        cpx     gCount_FA
        bcc     @L_67EB
        ldx     #$40
@L_67F9:
        ldy     D_3080,x
        lda     D_3000,x
        cmp     #$03
        bne     @L_680E
        cpy     #$01
        beq     @L_681D
        lda     #$01
        sta     D_3080,x
        bne     @L_682A
@L_680E:
        cmp     #$C0
        bne     @L_681D
        cpy     #$FF
        beq     @L_681D
        lda     #$FF
        sta     D_3080,x
        bne     @L_682A
@L_681D:
        ldy     D_3080,x
        bmi     @L_6826
        asl     a
        jmp     @L_6827
@L_6826:
        lsr     a
@L_6827:
        sta     D_3000,x
@L_682A:
        dex
        bpl     @L_67F9
        jmp     @L_6947
@L_6830:
        lda     D_00A0
        cmp     #$03
        bcc     @L_6849
        dec     gPlayer2HorizontalPosition_0532
        lda     gPlayer2HorizontalPosition_0532
        bne     @L_6846
        lda     #$09
        jsr     func_84AC
        jsr     func_8637
@L_6846:
        sta     HPOSP2
@L_6849:
        lda     D_00A0
        cmp     #$02
        bcc     @L_68AC
        ldx     #$05
        dec     D_0534
        bne     @L_6884
        lda     D_0535
        beq     @L_6874
        cmp     #$02
        beq     @L_6863
        lda     #$02
        bne     @L_687C
@L_6863:
        lda     #$00
        sta     D_0535
        lda     D_00A0
        clc
        adc     #$03
        sta     D_1C00,x
        lda     #$FF
        bmi     @L_6881
@L_6874:
        sta     D_1C00,x
        sta     D_0500,x
        lda     #$01
@L_687C:
        sta     D_0535
        lda     #$40
@L_6881:
        sta     D_0534
@L_6884:
        lda     D_0535
        cmp     #$02
        bne     @L_68AC
        lda     D_00E2
        and     #$02
        beq     @L_689F
        lda     D_0510,x
        clc
        adc     #$01
        cmp     #$08
        bcc     @L_68A9
        lda     #$07
        bne     @L_68A9
@L_689F:
        lda     D_0510,x
        sec
        sbc     #$01
        bpl     @L_68A9
        lda     #$00
@L_68A9:
        sta     D_0510,x
@L_68AC:
        lda     D_00E2
        and     #$01
        beq     @L_68BC
        lda     D_00F5
        bne     @L_68B9
        jsr     func_83F8
@L_68B9:
        jsr     func_842B
@L_68BC:
        lda     D_0536
        clc
        adc     #$08
        sta     HPOSP3
        lda     #$96
        sta     COLPM3
        inc     D_0538
        lda     D_00E2
        and     #$01
        bne     @L_6947
        dec     D_0536
        lda     D_0536
        clc
        adc     #$08
        sta     HPOSP3
        clc
        adc     #$08
        ldx     #$03
@L_68E4:
        sta     HPOSM0,x
        clc
        adc     #$02
        dex
        bpl     @L_68E4
        lda     D_00A0
        cmp     #$04
        bcc     @L_6947
        lda     D_00AB
        beq     @L_693E
        cmp     #$02
        beq     @L_6933
        lda     D_00E2
        and     #$07
        bne     @L_6947
        lda     D_00AB
        cmp     #$01
        beq     @L_691B
        dec     D_0537
        jsr     func_875A
        lda     D_0537
        bne     @L_6947
        lda     #$00
        sta     D_0538
        sta     D_00AB
        beq     @L_6947
@L_691B:
        inc     D_0537
        jsr     func_875A
        lda     D_0537
        cmp     #$0F
        bne     @L_6947
        lda     #$02
        sta     D_0538
        lda     #$40
        sta     D_00AB
        beq     @L_6947
@L_6933:
        lda     D_0538
        bpl     @L_6947
        lda     #$03
        sta     D_00AB
        bne     @L_6947
@L_693E:
        lda     D_0538
        bpl     @L_6947
        lda     #$01
        sta     D_00AB
@L_6947:
        lda     D_0080
        bne     @L_694E
        jmp     @L_6EC6
@L_694E:
        jsr     func_8288
        lda     D_00E9
        bne     @L_69AC
        sta     D_0004
        ldy     gCount_A3
        beq     @L_69AC
        lda     D_00E2
        and     #$01
        bne     @L_69AC
        lda     D_00F5
        bne     @L_6993
        inc     D_00E4
        ldx     D_00E4
        ldy     #$00
        lda     #<(D_8858+$245)       ; the pointer the word at D_8858+$48F holds
        sta     gPointer_96
        lda     #>(D_8858+$245)
        sta     gPointerHi_97
        lda     #<$3130               ; and the one at D_8858+$49F
        sta     gPointer_8E
        lda     #>$3130
        sta     gPointerHi_8F
@L_697B:
        lda     (gPointer_96),y
        sta     D_2C00,x
        lda     (gPointer_8E),y
        sta     D_2D00,x
        inx
        iny
        cpy     gCount_A3
        bne     @L_697B
        lda     #$00
        sta     D_2C00,y
        sta     D_2D00,y
@L_6993:
        dec     gCount_A3
        bne     @L_69AC
        lda     D_00F5
        beq     @L_69A5
        lda     #$00
        sta     D_00F5
        sta     D_00C2
        lda     #$02
        bne     @L_69A7
@L_69A5:
        lda     #$01
@L_69A7:
        sta     D_00A1
        jmp     func_60B5
@L_69AC:
        lda     D_00A1
        cmp     #$01
        bne     @L_6A11
        lda     D_00A4
        ora     D_00E9
        ora     D_00E8
        bne     @L_6A11
        lda     D_00A2
        cmp     #$0A
        beq     @L_6A11
        lda     gPlayer0HorizontalPosition
        cmp     #$C8
        bcs     @L_69CA
        cmp     #$29
        bcs     @L_69CE
@L_69CA:
        sta     D_00E9
        bne     @L_6A11
@L_69CE:
        lda     D_00BF
        clc
        adc     D_00BE
        sta     D_00BF
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        ldx     D_00F6
        bmi     @L_69E2
        eor     #$FF
        clc
        adc     #$01
@L_69E2:
        clc
        adc     gPlayer0HorizontalPosition
        sta     gPlayer0HorizontalPosition
        jsr     func_82F6
        lda     D_00BF
@L_69EC:
        cmp     #$10
        bcc     @L_69F6
        sec
        sbc     #$10
        jmp     @L_69EC
@L_69F6:
        sta     D_00BF
        ldx     D_00A0
        ldy     #$08
@L_69FC:
        dey
        dex
        bpl     @L_69FC
        tya
        and     D_00E2
        bne     @L_6A11
        inc     D_00BE
        lda     D_00BE
        cmp     #$40
        bcc     @L_6A11
        lda     #$40
        sta     D_00BE
@L_6A11:
        lda     D_00E9
        ora     D_00E8
        ora     gCount_A3
        bne     @L_6A21
        lda     D_00E2
        and     #$01
        cmp     #$01
        beq     @L_6A24
@L_6A21:
        jmp     @L_6B7D
@L_6A24:
        lda     D_00E7
        beq     @L_6A2B
        jmp     @L_6AD1
@L_6A2B:
        jsr     func_6F88
        lda     D_00C9
        bne     @L_6A62
        lda     D_0081
        beq     @L_6A40
        lda     gFlags_F9
        bne     @L_6A67
        lda     D_00A7
        sta     gFlags_F9
        bne     @L_6A62
@L_6A40:
        lda     TRIG0
        beq     @L_6A51
        lda     #$00
        sta     D_00AD
        lda     D_00AC
        bmi     @L_6A62
        inc     D_00AC
        bne     @L_6A62
@L_6A51:
        lda     TRIG0
        cmp     D_00AD
        bne     @L_6A5E
        lda     D_00AC
        cmp     #$01
        bcs     @L_6A65
@L_6A5E:
        lda     #$00
        sta     D_00AC
@L_6A62:
        jmp     @L_6AD1
@L_6A65:
        sta     D_00AD
@L_6A67:
        lda     gFlags_F9
        sta     D_00A7
        bne     @L_6A70
        jmp     @L_6B7D
@L_6A70:
        ldx     #$04
        stx     D_00E7
        lda     #$00
        jsr     func_84AC
        lda     D_00A4
        beq     @L_6A92
        lda     gPlayer0HorizontalPosition
        cmp     #$C0
        bcs     @L_6ACA
        jsr     func_81FE
        ldx     D_00A2
        lda     #$0E
@L_6A8A:
        clc
        adc     #$10
        dex
        bpl     @L_6A8A
        sta     D_00E4
@L_6A92:
        ldx     #$00
        stx     D_00EA
        ldx     D_00A0
        stx     D_00BE
        ldx     #$02
        lda     D_00A7
        cmp     #$01
        bne     @L_6ABB
        lda     D_00E4
        cmp     D_00A6
        bcs     @L_6AB6
        lda     D_00A6
        sec
        sbc     #$10
        sta     D_00A6
        lda     #$15
        sta     D_00BA
        jsr     func_8226
@L_6AB6:
        ldx     #$02
        jmp     @L_6B19
@L_6ABB:
        cmp     #$02
        bne     @L_6AC2
        jmp     @L_6B21
@L_6AC2:
        cmp     #$04
        beq     @L_6AF9
        cmp     #$08
        beq     @L_6AE9
@L_6ACA:
        lda     #$01
        sta     D_00E7
        jmp     @L_6B5A
@L_6AD1:
        ldx     #$00
        lda     D_00E7
        beq     @L_6AD9
        ldx     #$02
@L_6AD9:
        lda     gFlags_F9
        cmp     #$02
        beq     @L_6B21
        cmp     #$04
        beq     @L_6AF9
        cmp     #$08
        beq     @L_6AE9
        bne     @L_6B19
@L_6AE9:
        lda     gPlayer0HorizontalPosition
        cmp     #$C0
        bcc     @L_6AF2
        clc
        bcc     @L_6B1D
@L_6AF2:
        txa
        clc
        adc     #$0C
        tax
        bne     @L_6B04
@L_6AF9:
        lda     gPlayer0HorizontalPosition
        cmp     #$31
        bcc     @L_6B1D
        txa
        clc
        adc     #$08
        tax
@L_6B04:
        lda     D_00E7
        beq     @L_6B46
        lda     D_8F2A+$39,x
        sta     D_00E6
        sta     D_00AF
        clc
        adc     gPlayer0HorizontalPosition
        sta     gPlayer0HorizontalPosition
        jsr     func_82F6
        bne     @L_6B46
@L_6B19:
        lda     D_00E4
        cmp     #$1D
@L_6B1D:
        bcc     @L_6B67
        bcs     @L_6B38
@L_6B21:
        lda     D_00E4
        cmp     #$BE
        bcs     @L_6B67
        lda     D_00A1
        cmp     #$02
        bne     @L_6B33
        lda     D_00A2
        cmp     #$08
        bcs     @L_6B67
@L_6B33:
        txa
        clc
        adc     #$04
        tax
@L_6B38:
        lda     D_00E7
        beq     @L_6B46
        lda     D_8F2A+$39,x
        sta     D_00E5
        clc
        adc     D_00E4
        sta     D_00E4
@L_6B46:
        lda     D_8858+$48B,x
        sta     gPointer_96
        lda     D_8858+$48C,x
        sta     gPointerHi_97
        lda     D_8858+$49B,x
        sta     gPointer_8E
        lda     D_8858+$49C,x
        sta     gPointerHi_8F
@L_6B5A:
        jsr     func_81EB
        lda     D_00E7
        beq     @L_6B7D
        dec     D_00E7
        bmi     @L_6B67
        bne     @L_6B7D
@L_6B67:
        lda     #$00
        sta     D_00E7
        sta     D_00E5
        sta     D_00E6
        sta     D_00FF
        ldx     gPlayer0HorizontalPosition
        cpx     #$C0
        bcs     @L_6B7D
        cpx     #$31
        bcc     @L_6B7D
        sta     D_00A4
@L_6B7D:
        lda     D_00E7
        ora     D_00E9
        ora     D_00E8
        ora     gCount_A3
        ora     D_00F5
        bne     @L_6B91
        lda     D_00E2
        and     #$03
        cmp     #$02
        beq     @L_6B94
@L_6B91:
        jmp     @L_6E7C
@L_6B94:
        lda     D_00A2
        bne     @L_6BA9
        jsr     func_8302
        cmp     #$00
        bne     @L_6BA2
        jmp     @L_6E7C
@L_6BA2:
        cmp     #$01
        bne     @L_6BB7
        jmp     @L_6D87
@L_6BA9:
        lda     D_00A1
        bne     @L_6BB0
        jmp     @L_6D26
@L_6BB0:
        cmp     #$01
        bne     @L_6BB7
        jmp     @L_6DFF
@L_6BB7:
        lda     P0PL
        ora     P1PL
        and     #$04
        bne     @L_6BD3
        lda     P0PL
        ora     P1PL
        and     #$08
        beq     @L_6C49
        lda     D_00A2
        beq     @L_6BE0
        ldy     #$01
        bne     @L_6C06
@L_6BD3:
        lda     D_00A2
        beq     @L_6BE0
        lda     D_054C
        bne     @L_6BE6
        ldy     #$00
        beq     @L_6C06
@L_6BE0:
        lda     D_00FB
        cmp     #$05
        bne     @L_6BE9
@L_6BE6:
        jmp     @L_6E19
@L_6BE9:
        lda     D_009C
        cmp     #$06
        bcc     @L_6BF2
        jmp     @L_6C72
@L_6BF2:
        inc     D_009C
        jsr     func_80FB
        jsr     func_871C
        lda     #$00
        sta     D_00F4
        lda     #$11
        jsr     func_84AC
        jmp     @L_6C72
@L_6C06:
        lda     D_0540,y
        cmp     #$03
        beq     @L_6C49
        lda     #$03
        sta     D_0540,y
        lda     #$80
        sta     D_0542,y
        lda     D_0546,y
        sta     D_054A
        sty     D_054B
        jsr     func_86EA
        sed
        lda     #$01
        clc
        adc     D_00EC
        sta     D_00EC
        cld
        lda     #$04
        ldx     D_054A
        ldy     D_054B
        cpy     #$01
        beq     @L_6C3E
        jsr     func_85F8
        jmp     @L_6C41
@L_6C3E:
        jsr     func_860D
@L_6C41:
        lda     #$03
        jsr     func_84AC
        jsr     func_86FC
@L_6C49:
        lda     D_00A2
        beq     @L_6C72
        cmp     #$0A
        bne     @L_6C64
        lda     P0PF
        ora     P1PF
        beq     @L_6C5D
        lda     #$00
        beq     @L_6C5F
@L_6C5D:
        lda     #$01
@L_6C5F:
        sta     D_00A1
        jmp     func_60B5
@L_6C64:
        cmp     #$09
        beq     @L_6C72
        lda     P0PF
        ora     P1PF
        bne     @L_6C7D
        sta     D_00EA
@L_6C72:
        lda     D_00C9
        bne     @L_6C7A
        lda     #$01
        sta     D_00C9
@L_6C7A:
        jmp     @L_6D23
@L_6C7D:
        lda     D_00A2
        cmp     #$06
        beq     @L_6C87
        cmp     #$07
        bne     @L_6C90
@L_6C87:
        lda     D_00E4
        cmp     #$7D
        bcc     @L_6C90
        jmp     @L_6E19
@L_6C90:
        cmp     #$08
        bcc     @L_6CFC
        lda     #$00
        sta     D_00AF
        lda     gFlags_F9
        and     #$04
        bne     @L_6CA8
        lda     gFlags_F9
        and     #$08
        beq     @L_6CBA
        lda     #$02
        bne     @L_6CAA
@L_6CA8:
        lda     #$FE
@L_6CAA:
        sta     D_00AF
        lda     D_00C9
        beq     @L_6D23
        eor     #$FF
        clc
        adc     #$02
        sta     D_00C9
        jmp     @L_6CE4
@L_6CBA:
        lda     gFlags_F9
        and     #$01
        beq     @L_6CD5
        lda     D_00C9
        bne     @L_6CC6
        lda     #$02
@L_6CC6:
        bmi     @L_6CCA
        eor     #$FF
@L_6CCA:
        cmp     #$F2
        bcs     @L_6CD0
        lda     #$F2
@L_6CD0:
        sta     D_00C9
        jmp     @L_6CE4
@L_6CD5:
        lda     D_00C9
        beq     @L_6D23
        eor     #$FF
        clc
        adc     #$04
        bmi     @L_6CE2
        lda     #$00
@L_6CE2:
        sta     D_00C9
@L_6CE4:
        tay
        lda     #$F5
@L_6CE7:
        cpy     #$FF
        beq     @L_6CF2
        sec
        sbc     #$0A
        iny
        jmp     @L_6CE7
@L_6CF2:
        sta     D_00F1
        lda     #$01
        jsr     func_84AC
        jmp     @L_6D23
@L_6CFC:
        bit     D_00C9
        bmi     @L_6D23
        sta     D_00EA
        jsr     func_81FE
        lda     D_00E4
        clc
        adc     #$06
        sta     D_00E4
        jsr     func_82E2
        tax
        lda     #$0E
@L_6D12:
        clc
        adc     #$10
        dex
        bpl     @L_6D12
        sta     D_00E4
        jsr     func_81EB
        lda     #$00
        sta     D_00C9
        sta     D_00AF
@L_6D23:
        jmp     @L_6E7C
@L_6D26:
        dec     D_0542
        bpl     @L_6D44
        lda     P3PF
        beq     @L_6D44
        lda     D_00C2
        bne     @L_6D44
        lda     gFlags_0522
        eor     #$FF
        sta     gFlags_0522
        lda     #$0C
        sta     D_0542
        jsr     func_842B
@L_6D44:
        lda     P0PL
        ora     P1PL
        and     #$0C
        beq     @L_6D72
        lda     D_00A2
        cmp     #$03
        bne     @L_6D59
        sta     D_00EA
        jmp     @L_6E7C
@L_6D59:
        cmp     #$06
        beq     @L_6D60
@L_6D5D:
        jmp     @L_6E19
@L_6D60:
        lda     D_00C2
        bne     @L_6D5D
        sta     D_00EA
        lda     #$40
        sta     gCount_A3
        sta     D_00F5
        sta     gFlags_0522
        jsr     func_81FE
@L_6D72:
        lda     P1PF
        ora     P0PF
        ora     M0PL
        ora     M1PL
        bne     @L_6D9F
        lda     D_00A5
        beq     @L_6D87
        jsr     func_858D
@L_6D87:
        lda     D_00E4
        sbc     #$04
        sta     D_00E4
        lda     #$15
        sta     gCount_A3
        lda     #$00
        sta     D_00A5
        sta     D_00EA
        lda     #$0A
        jsr     func_84AC
        jmp     @L_6E7C
@L_6D9F:
        lda     D_00A2
        sta     D_00EA
        cmp     #$06
        beq     @L_6DA9
        lda     #$00
@L_6DA9:
        sta     D_00C2
        lda     D_00A2
        cmp     #$01
        beq     @L_6DB9
        cmp     #$08
        beq     @L_6DB9
        cmp     #$09
        bne     @L_6DE8
@L_6DB9:
        lda     D_00A5
        beq     @L_6DE2
        lda     gPointer_D8
        sta     D_0530
        lda     gPointerHi_D9
        sta     D_0531
        jsr     func_853D
        lda     D_00A5
        beq     @L_6DD5
        lda     gPointer_D8
        cmp     D_0530
        beq     @L_6DE5
@L_6DD5:
        lda     D_0530
        sta     gPointer_D8
        lda     D_0531
        sta     gPointerHi_D9
        jsr     func_858D
@L_6DE2:
        jsr     func_853D
@L_6DE5:
        jmp     @L_6E7C
@L_6DE8:
        lda     D_00A5
        beq     @L_6DEF
        jsr     func_858D
@L_6DEF:
        lda     D_00A2
        cmp     #$05
        bne     @L_6DFC
        lda     D_0535
        cmp     #$02
        beq     @L_6D87
@L_6DFC:
        jmp     @L_6E7C
@L_6DFF:
        lda     P0PF
        ora     P1PF
        beq     @L_6E2A
        lda     D_00A4
        bne     @L_6E2A
        lda     D_00A2
        cmp     #$08
        bcs     @L_6E2A
        cmp     #$07
        beq     @L_6E1F
        cmp     #$01
        beq     @L_6E1F
@L_6E19:
        lda     #$FF
        sta     D_00E9
        bne     @L_6E7C
@L_6E1F:
        dec     gPlayer0HorizontalPosition
        jsr     func_82F6
        lda     #$00
        sta     D_00BE
        sta     D_00BF
@L_6E2A:
        lda     P2PL
        and     #$03
        beq     @L_6E61
        lda     #$B4
        sec
        sbc     gCount_FA
        cmp     D_00E4
        bcc     @L_6E5D
        lda     D_00AA
        beq     @L_6E41
        jmp     @L_6E61
@L_6E41:
        sed
        lda     #$01
        clc
        adc     D_00EC
        sta     D_00EC
        cld
        lda     #$04
        ldx     D_052D
        jsr     func_85F8
        lda     #$04
        jsr     func_84AC
        lda     #$A0
        sta     D_00AA
        bne     @L_6E61
@L_6E5D:
        lda     D_00A4
        beq     @L_6E19
@L_6E61:
        lda     P3PL
        and     #$03
        bne     @L_6E78
        lda     M0PL
        ora     M1PL
        ora     M2PL
        ora     M3PL
        and     #$03
        beq     @L_6E7A
@L_6E78:
        lda     #$01
@L_6E7A:
        sta     D_00A4
@L_6E7C:
        lda     D_00E8
        bne     @L_6E94
        lda     D_00E2
        and     #$1F
        bne     @L_6EC6
        lda     D_00F5
        bne     @L_6EC6
        dec     D_00F7
        bpl     @L_6E94
        lda     #$FF
        sta     D_00E9
        bne     @L_6EC6
@L_6E94:
        ldy     #$1B
        lda     D_00F7
@L_6E98:
        sta     D_00C6
        cmp     #$08
        bcc     @L_6EAC
        lda     #$01
        sta     D_1F00,y
        iny
        lda     D_00C6
        sec
        sbc     #$08
        jmp     @L_6E98
@L_6EAC:
        lda     #$02
        sta     D_1F00,y
        lda     #$00
        sta     D_1F01,y
        ldx     D_00C6
        lda     D_8F2A+$1056,x
        ldy     #$10
        ldx     #$07
@L_6EBF:
        sta     D_1800,y
        iny
        dex
        bpl     @L_6EBF
@L_6EC6:
        lda     D_0080
        bne     @L_6EDB
        inc     D_00F8
        bne     @L_6EDB
        lda     D_008A
        bne     @L_6EDB
        inc     D_00A1
        lda     #$05
        sta     D_00A0
        jmp     func_8835
@L_6EDB:
        inc     D_00FE
        lda     #$04
        sta     CONSOL
        lda     D_00FF
        cmp     #$09
        beq     @L_6F21
        cmp     #$19
        beq     @L_6F21
        cmp     #$03
        beq     @L_6F01
        cmp     #$07
        bne     @L_6F28
        ldx     #$00
        lda     D_0081
        bne     @L_6EFC
        ldx     #$01
@L_6EFC:
        stx     D_0081
        jmp     @L_6F0D
@L_6F01:
        lda     D_0082
        beq     @L_6F09
        lda     #$00
        beq     @L_6F0B
@L_6F09:
        lda     #$02
@L_6F0B:
        sta     D_0082
@L_6F0D:
        jsr     func_81FE
        lda     #$00
        sta     D_00FF
        sta     D_0080
        sta     D_0004
        jsr     func_84AC
        jsr     func_87D8
        jmp     @L_6F28
@L_6F21:
        lda     #$01
        sta     D_0080
        jmp     func_6086
@L_6F28:
        lda     D_00CB
        beq     @L_6F82
        inc     D_00CF
        lda     D_00CF
        cmp     D_00CD
        bne     @L_6F82
        lda     #$00
        sta     D_00CF
        tax
        tay
        lda     (gPointer_D6),y
        sta     D_00ED
@L_6F3E:
        lda     (gPointer_D4),y
        cmp     #$80
        beq     @L_6F78
        clc
        adc     D_00DE,y
        sta     D_00DE,y
        sta     AUDF1,x
        lda     D_00ED
        ora     D_00EF,y
        sta     AUDC1,x
        iny
        inx
        inx
        cpy     gCount_CE
        bne     @L_6F3E
        lda     gPointer_D6
        clc
        adc     #$01
        sta     gPointer_D6
        lda     gPointerHi_D7
        adc     #$00
        sta     gPointerHi_D7
        tya
        clc
        adc     gPointer_D4
        sta     gPointer_D4
        lda     #$00
        adc     gPointerHi_D5
        sta     gPointerHi_D5
        bne     @L_6F82
@L_6F78:
        lda     #$00
        sta     D_00CB
        sta     AUDC1
        sta     AUDC2
@L_6F82:
        sta     HITCLR
        jmp     $FCB2
; Sets gFlags_F9 to a direction bit for the frame. With D_0081 set, from the code in D_00FF (four codes, four bits, else 0).
; Otherwise from the stick's pot shadows at $12 and $11 (PADDL1, PADDL0): each has a low and a high edge in D_0550; a reading past
; one gives that edge's bit (D_6FE9+4) and drags it to 8 inside the reading, up to its limit in D_6FE9; none passed keeps D_00A7.
func_6F88:
        lda     D_0081
        beq     @L_6FAB
        lda     D_00FF
        ldx     #$01
        cmp     #$1D
        beq     @L_6FA8
        ldx     #$02
        cmp     #$0D
        beq     @L_6FA8
        ldx     #$04
        cmp     #$17
        beq     @L_6FA8
        ldx     #$08
        cmp     #$13
        beq     @L_6FA8
        ldx     #$00
@L_6FA8:
        stx     gFlags_F9
        rts
@L_6FAB:
        lda     D_0012
        ldx     #$00
@L_6FAF:
        cmp     D_0550,x
        bcs     @L_6FC4
        adc     #$08
        cmp     D_6FE9,x
        bcc     @L_6FBE
        lda     D_6FE9,x
@L_6FBE:
        sta     D_0550,x
        jmp     @L_6FE3
@L_6FC4:
        inx
        cmp     D_0550,x
        bcc     @L_6FD7
        sbc     #$08
        cmp     D_6FE9,x
        bcs     @L_6FD4
        lda     D_6FE9,x
@L_6FD4:
        jmp     @L_6FBE
@L_6FD7:
        inx
        lda     D_0011
        cpx     #$03
        bcc     @L_6FAF
        lda     D_00A7
        jmp     @L_6FE6
@L_6FE3:
        lda     D_6FE9+4,x
@L_6FE6:
        sta     gFlags_F9
        rts
