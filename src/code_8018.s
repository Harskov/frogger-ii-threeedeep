; runs a list of block copies for entry D_00A1: three word tables at D_8000, D_8000+8 and D_8000+$10 give the pointers in gPointer_90,
; gPointer_92 and gPointer_94 to lists of sources, destinations and 16-bit counts; each entry is loaded into gPointer_83, gPointer_87 and gPointer_85
; and copied by func_8068, until an entry whose count is zero ends the list
func_8018:
        ldx     #$FF
        stx     D_0089
        lda     D_00A1
        asl     a
        tax
        lda     D_8000,x
        sta     gPointer_90
        lda     D_8000+1,x
        sta     gPointerHi_91
        lda     D_8000+8,x
        sta     gPointer_92
        lda     D_8000+9,x
        sta     gPointerHi_93
        lda     D_8000+$10,x
        sta     gPointer_94
        lda     D_8000+$11,x
        sta     gPointerHi_95
@L_803E:
        inc     D_0089
        lda     D_0089
        asl     a
        tay
        lda     (gPointer_90),y
        sta     gPointer_83
        lda     (gPointer_92),y
        sta     gPointer_87
        lda     (gPointer_94),y
        sta     gPointer_85
        iny
        lda     (gPointer_90),y
        sta     gPointerHi_84
        lda     (gPointer_92),y
        sta     gPointerHi_88
        lda     (gPointer_94),y
        sta     gPointerHi_86
        ora     gPointer_85
        beq     @L_8067
        jsr     func_8068
        jmp     @L_803E
@L_8067:
        rts
; copies bytes from the pointer in gPointer_83 to the pointer in gPointer_87, stepping both pointers, until the 16-bit count in gPointer_85 runs out
func_8068:
        ldy     #$00
@L_806A:
        lda     (gPointer_83),y
        sta     (gPointer_87),y
        inc     gPointer_83
        bne     @L_8074
        inc     gPointerHi_84
@L_8074:
        inc     gPointer_87
        bne     @L_807A
        inc     gPointerHi_88
@L_807A:
        lda     gPointer_85
        bne     @L_8084
        lda     gPointerHi_86
        beq     @L_8089
        dec     gPointerHi_86
@L_8084:
        dec     gPointer_85
        jmp     @L_806A
@L_8089:
        rts
; clears the block at the pointer in gPointer_87, stepping the pointer, for the 16-bit count in gPointer_85 plus one bytes;
; Y stays 0 throughout, so the tya gives a zero each time
func_808A:
        ldy     #$00
@L_808C:
        tya
        sta     (gPointer_87),y
        inc     gPointer_87
        bne     @L_8095
        inc     gPointerHi_88
@L_8095:
        lda     gPointer_85
        bne     @L_809F
        lda     gPointerHi_86
        beq     @L_80A4
        dec     gPointerHi_86
@L_809F:
        dec     gPointer_85
        jmp     @L_808C
@L_80A4:
        rts
; steps one display list line's scan address up by one: the table at $88A7 gives its low byte for entry X, and the caller keeps
; gPointerHi_91 at $1E, the list's page; at the entry's start ($951B, $9531) plus $2F it reloads the start instead, a 48-byte window
; the bne after the reload is taken: the start's high bytes at $9531 are never zero
func_80A5:
        ldy     #$00
        lda     D_8858+$4F,x
        sta     gPointer_90
        lda     D_8F2A+$5F1,x
        clc
        adc     #$2F
        cmp     (gPointer_90),y
        bne     @L_80C3
        lda     D_8F2A+$5F1,x
        sta     (gPointer_90),y
        iny
        lda     D_8F2A+$607,x
        sta     (gPointer_90),y
        bne     @L_80D1
@L_80C3:
        lda     (gPointer_90),y
        clc
        adc     #$01
        sta     (gPointer_90),y
        iny
        lda     (gPointer_90),y
        adc     #$00
        sta     (gPointer_90),y
@L_80D1:
        rts
; steps the same scan address as func_80A5 down by one; at the entry's start in the table at $951B it adds $2F instead, wrapping
; to the window's end; the branch past the count-down relies on the high byte staying nonzero after the add
func_80D2:
        ldy     #$00
        lda     D_8858+$4F,x
        sta     gPointer_90
        lda     (gPointer_90),y
        cmp     D_8F2A+$5F1,x
        bne     @L_80EE
        clc
        adc     #$2F
        sta     (gPointer_90),y
        iny
        lda     (gPointer_90),y
        adc     #$00
        sta     (gPointer_90),y
        bne     @L_80FA
@L_80EE:
        sec
        sbc     #$01
        sta     (gPointer_90),y
        iny
        lda     (gPointer_90),y
        sbc     #$00
        sta     (gPointer_90),y
@L_80FA:
        rts
; when D_0080 is nonzero: clears the 12 bytes of the table at D_1F38, then stores 3 into the first byte of each of the first D_009C pairs (none when D_009C is zero or negative)
func_80FB:
        lda     D_0080
        beq     @L_8122
        ldy     #$05
        lda     #$00
        tax
@L_8104:
        sta     D_1F38,x
        inx
        sta     D_1F38,x
        inx
        dey
        bpl     @L_8104
        ldy     D_009C
        beq     @L_8122
        bmi     @L_8122
        ldx     #$00
        dey
        lda     #$03
@L_811A:
        sta     D_1F38,x
        inx
        inx
        dey
        bpl     @L_811A
@L_8122:
        rts
; called from the idle loop when D_00E9 is set, probably the frog's death: clears the round's flags, and while D_0080 is set plays the three
; frames in the tables at D_8858+$2E4 and +$2EA, then takes one from D_009C (the count func_80FB shows); below zero it clears D_0080, puts
; "GAME OVER" (the header's name field) at D_1F38 and starts the tune; otherwise it restarts screen 1 through func_60B5
func_8123:
        lda     #$00
        sta     D_00E7
        sta     D_00E6
        sta     D_00E5
        sta     D_00C9
        sta     D_00A4
        sta     D_00A5
        sta     D_00F4
        sta     gFlags_F9
        lda     D_0080
        bne     @L_813A
        rts
@L_813A:
        lda     #$0C
        jsr     func_84AC
@L_813F:
        lda     D_00A8
        tay
        asl     a
        tax
        lda     D_8858+$2E4,x
        sta     gPointer_96
        lda     D_8858+$2E5,x
        sta     gPointerHi_97
        lda     D_8858+$2EA,x
        sta     gPointer_8E
        lda     D_8858+$2EB,x
        sta     gPointerHi_8F
        lda     D_8F2A+$20,y
        sta     D_0008
        sta     D_0009
        jsr     func_81EB
        ldx     D_00A8
        ldy     D_8858+$2E1,x
        jsr     func_81A8
        inc     D_00A8
        lda     D_00A8
        cmp     #$03
        bcc     @L_813F
        ldy     #$F0
        jsr     func_81A8
        dec     D_009C
        lda     D_009C
        bpl     @L_8192
        lda     #$00
        sta     D_0080
        ldx     #$08
@L_8183:
        lda     D_8F2A+$10C7,x
        sta     D_1F38,x
        dex
        bpl     @L_8183
        stx     D_008A
        jsr     func_81FE
        rts
@L_8192:
        jsr     func_80FB
        jsr     func_824C
        sta     D_00E9
        sta     HITCLR
        lda     #$01
        sta     D_00A1
        lda     #$60
        sta     D_00F7
        jmp     func_60B5
; a busy-wait delay: the Y register counts the outer rounds of 256 inner steps
func_81A8:
        ldx     #$00
@L_81AA:
        dex
        bne     @L_81AA
        dey
        bne     @L_81AA
        rts
; clears the two player rows and D_00EA, D_00C2, D_00A8; returns at once when D_0080 is zero, else takes entry D_00A1's row index into
; D_00E4 (and that plus one, the carry assumed clear, into D_00A6), D_0008/D_0009 and the x position gPlayer0HorizontalPosition from the tables in D_8F2A,
; places the players, sets the two pointers, and runs on into func_81EB, which copies the 22 rows behind them
func_81B1:
        jsr     func_81FE
        lda     #$00
        sta     D_00EA
        sta     D_00C2
        sta     D_00A8
        lda     D_0080
        bne     @L_81C1
        rts
@L_81C1:
        ldx     D_00A1
        lda     D_8F2A+$3CC,x
        sta     D_00E4
        adc     #$01
        sta     D_00A6
        lda     D_8F2A+$1068,x
        sta     D_0008
        sta     D_0009
        lda     D_8F2A+$3CF,x
        sta     gPlayer0HorizontalPosition
        jsr     func_82F6
        lda     #<(D_8858+$267)
        sta     gPointer_96
        lda     #>(D_8858+$267)
        sta     gPointerHi_97
        lda     #<$3152
        sta     gPointer_8E
        lda     #>$3152
        sta     gPointerHi_8F
; copies the 22 bytes behind the pointers in gPointer_96 and gPointer_8E, last byte first, to the player 0 and player 1 pages, upward from
; the index in D_00E4
func_81EB:
        ldx     D_00E4
        ldy     #$15
@L_81EF:
        lda     (gPointer_96),y
        sta     D_2C00,x
        lda     (gPointer_8E),y
        sta     D_2D00,x
        inx
        dey
        bpl     @L_81EF
        rts
; clears 22 bytes of the player 0 and player 1 pages, upward from the index in D_00E4
func_81FE:
        lda     #$00
        ldx     D_00E4
        ldy     #$15
@L_8204:
        sta     D_2C00,x
        sta     D_2D00,x
        inx
        dey
        bpl     @L_8204
        rts
; moves the player 0 and 1 pair: clears its 22 rows, sets gPlayer0HorizontalPosition to D_008D less 4 and places the players there, sets D_00E4 to
; D_00AE less $14, and draws the rows again through func_81EB
func_820F:
        jsr     func_81FE
        lda     D_008D
        sec
        sbc     #$04
        sta     gPlayer0HorizontalPosition
        jsr     func_82F6
        lda     D_00AE
        sec
        sbc     #$14
        sta     D_00E4
        jmp     func_81EB
; adds the decimal amount in D_00BA (low) and D_00BB (high) to the three packed-decimal bytes at D_009D-D_009F, D_009D the top pair;
; when the top pair changed, keeps it in D_00F4 and starts sound entry $11; either way it runs on into func_824C, which unpacks the digits
; probably the score add
func_8226:
        lda     D_009D
        sta     D_00F3
        sed
        lda     D_009F
        clc
        adc     D_00BA
        sta     D_009F
        lda     D_009E
        adc     D_00BB
        sta     D_009E
        lda     D_009D
        adc     #$00
        sta     D_009D
        cld
        lda     D_009D
        cmp     D_00F3
        beq     func_824C
        sta     D_00F4
        lda     #$11
        jsr     func_84AC
; unpacks the three packed-decimal bytes at D_009D into six digit bytes at D_1F2E (each nibble plus $0A), clears D_00BB and D_00BA,
; then blanks the leading zero digits (code $0A) with zero, always keeping the last digit; probably a score readout
func_824C:
        ldy     #$00
        ldx     #$00
@L_8250:
        lda     D_009D,x
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$0A
        sta     D_1F2E,y
        iny
        lda     D_009D,x
        and     #$0F
        clc
        adc     #$0A
        sta     D_1F2E,y
        iny
        inx
        cpx     #$03
        bcc     @L_8250
        tya
        sec
        sbc     #$06
        tay
        lda     #$00
        sta     D_00BB
        sta     D_00BA
@L_8278:
        ldx     D_1F2E,y
        cpx     #$0A
        bne     @L_8287
        sta     D_1F2E,y
        iny
        cpy     #$05
        bcc     @L_8278
@L_8287:
        rts
; unpacks the two BCD bytes D_00EC then D_00EB into four digit codes at D_1F4A (each nibble plus $0A),
; then blanks the leading zero digits (code $0A) to 0, scanning at most four places
func_8288:
        ldx     #$01
        ldy     #$00
@L_828C:
        lda     D_00EB,x
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$0A
        sta     D_1F4A,y
        iny
        lda     D_00EB,x
        and     #$0F
        clc
        adc     #$0A
        sta     D_1F4A,y
        iny
        dex
        bpl     @L_828C
        lda     #$00
        tay
@L_82AA:
        ldx     D_1F4A,y
        cpx     #$0A
        bne     @L_82B9
        sta     D_1F4A,y
        iny
        cpy     #$04
        bcc     @L_82AA
@L_82B9:
        rts
; returns the character at the column for x position gPlayer0HorizontalPosition on the line func_82C0 picks
func_82BA:
        jsr     func_82C0
        lda     (gPointer_92),y
        rts
; takes the row from func_82E2 and stores its line's scan address (the word at D_1E00, the display list, for entry 2*row+1 of the
; table at $88A7) less 8 as the pointer in gPointer_92; Y returns gPlayer0HorizontalPosition plus 8, divided by 4, the column for that x position
func_82C0:
        jsr     func_82E2
        asl     a
        tax
        inx
        lda     gPlayer0HorizontalPosition
        clc
        adc     #$08
        lsr     a
        lsr     a
        tay
        lda     D_8858+$4F,x
        tax
        lda     D_1E00,x
        sec
        sbc     #$08
        sta     gPointer_92
        lda     D_1E01,x
        sbc     #$00
        sta     gPointerHi_93
        rts
; sets D_00A2 to zero when D_00E7 is nonzero, else to D_00E4 less $1A divided by 16
func_82E2:
        lda     D_00E7
        beq     @L_82EA
        lda     #$00
        beq     @L_82F3
@L_82EA:
        lda     D_00E4
        sec
        sbc     #$1A
        lsr     a
        lsr     a
        lsr     a
        lsr     a
@L_82F3:
        sta     D_00A2
        rts
; sets player 0 at the x position in gPlayer0HorizontalPosition and player 1 eight color clocks to its right
func_82F6:
        lda     gPlayer0HorizontalPosition
        sta     HPOSP0
        clc
        adc     #$08
        sta     HPOSP1
        rts
; the test on row 0: a code $09-$1D under the player inside one of screen D_00A1's three position ranges fills that slot: its bit in D_0098, one more in
; D_009B, 1000 on the score, and on into func_83A8, which draws the block and returns 0; anywhere else screen 0 returns 1, screen 1 returns 0 on a
; blank code or else restarts at screen 0 through func_60B5, and any other screen returns 3; the position wraps in the 48-byte window
func_8302:
        jsr     func_82BA
        cmp     #$1E
        bcc     @L_8326
@L_8309:
        lda     D_00A1
        bne     @L_8310
        lda     #$01
        rts
@L_8310:
        cmp     #$01
        bne     @L_8323
        jsr     func_82BA
        cmp     #$00
        bne     @L_831C
        rts
@L_831C:
        lda     #$00
        sta     D_00A1
        jmp     func_60B5
@L_8323:
        lda     #$03
        rts
@L_8326:
        cmp     #$09
        bcc     @L_8309
        ldx     #$FF
        tya
        clc
        adc     gPointer_92
        cmp     #$90
        bcc     @L_8337
        sec
        sbc     #$30
@L_8337:
        ldy     D_00A1
        beq     @L_8355
        cmp     #$6A
        bcc     @L_8309
        cmp     #$6E
        bcc     @L_836F
        cmp     #$76
        bcc     @L_8309
        cmp     #$7A
        bcc     @L_836E
        cmp     #$82
        bcc     @L_8309
        cmp     #$86
        bcs     @L_8309
        bcc     @L_836D
@L_8355:
        cmp     #$69
        bcc     @L_8309
        cmp     #$6C
        bcc     @L_836F
        cmp     #$6F
        bcc     @L_8309
        cmp     #$72
        bcc     @L_836E
        cmp     #$75
        bcc     @L_8309
        cmp     #$78
        bcs     @L_8309
@L_836D:
        inx
@L_836E:
        inx
@L_836F:
        inx
        stx     D_00C5
        ldy     D_00A1
        lda     #$01
@L_8376:
        cpx     #$00
        beq     @L_837F
        asl     a
        dex
        jmp     @L_8376
@L_837F:
        stx     D_00F4
        ora     D_0098,y
        sta     D_0098,y
        inc     D_009B
        jsr     func_865F
        lda     #$40
        sta     D_00E8
        jsr     func_81FE
        lda     #$0F
        jsr     func_84AC
        lda     #$10
        sta     D_00BB
        jsr     func_8226
        lda     D_00A5
        beq     @L_83A6
        jsr     func_858D
@L_83A6:
        ldx     D_00C5
; draws the block of a filled place behind the pointer for entry X: the pointer is the word for that entry in the table at D_8F2A+$61D
; when D_00A1 is set, else the word at D_8F2A+$623 plus 3; that display line gets $1E-$20 and the next, $60 on, $21-$23, each also
; $30 on, the second copy a scrolling line keeps of its 48 bytes; returns A = 0
func_83A8:
        txa
        asl     a
        tax
        ldy     D_00A1
        beq     @L_83BC
        lda     D_8F2A+$61D,x
        sta     gPointer_90
        lda     D_8F2A+$61E,x
        sta     gPointerHi_91
        jmp     @L_83CB
@L_83BC:
        lda     D_8F2A+$623,x
        clc
        adc     #$03
        sta     gPointer_90
        lda     D_8F2A+$624,x
        adc     #$00
        sta     gPointerHi_91
@L_83CB:
        lda     gPointer_90
        clc
        adc     #$30
        sta     gPointer_94
        lda     #$00
        tay
        adc     gPointerHi_91
        sta     gPointerHi_95
        lda     #$1E
@L_83DB:
        ldx     #$02
@L_83DD:
        sta     (gPointer_90),y
        sta     (gPointer_94),y
        clc
        adc     #$01
        iny
        dex
        bpl     @L_83DD
        cpy     #$06
        bcs     @L_83F5
        tya
        clc
        adc     #$5D
        tay
        lda     #$21
        bne     @L_83DB
@L_83F5:
        lda     #$00
        rts
; steps D_00CA by one in the direction bit 7 of gFlags_0522 gives: up, wrapping to $09 once it reaches $D0, or down, wrapping to $E8 once it falls below $21;
; stores it back and gPlayer3HorizontalPosition_0521 as the same value plus 8; then, when D_00C2 is set, calls func_84AC with 2 on each tick of D_00E2 whose bits 1-4 are clear
; the bcs after the wrap to $09 is always taken: the cmp left the carry set
func_83F8:
        bit     gFlags_0522
        bpl     @L_8409
        inc     D_00CA
        lda     D_00CA
        cmp     #$D0
        bcc     @L_8413
        lda     #$09
        bcs     @L_8413
@L_8409:
        dec     D_00CA
        lda     D_00CA
        cmp     #$21
        bcs     @L_8413
        lda     #$E8
@L_8413:
        sta     D_00CA
        clc
        adc     #$08
        sta     gPlayer3HorizontalPosition_0521
        lda     D_00C2
        beq     @L_842A
        lda     D_00E2
        and     #$1E
        bne     @L_842A
        lda     #$02
        jsr     func_84AC
@L_842A:
        rts
; draws the object at slot $90: shape $0B on the player 3 page and $0C on player 2 while bit 7 of gFlags_0522 is set, else $0D and $0E;
; while D_00F5 is set the player 3 shape goes by D_00E2's bit 2 instead: $0F with sound entry $0B when it is set, else $0D
; the bne after the load of $0F is always taken: the value is nonzero
func_842B:
        lda     D_00F5
        beq     @L_843E
        lda     D_00E2
        and     #$04
        beq     @L_8445
        lda     #$0B
        jsr     func_84AC
        lda     #$0F
        bne     @L_8447
@L_843E:
        lda     #$0B
        bit     gFlags_0522
        bmi     @L_8447
@L_8445:
        lda     #$0D
@L_8447:
        ldx     #$90
        jsr     func_860D
        lda     #$0C
        bit     gFlags_0522
        bmi     @L_8455
        lda     #$0E
@L_8455:
        ldx     #$90
        jmp     func_85F8
; sets gFlags_052B to 1, keeps the low six bits of a RANDOM read in D_052A, and sets gPlayer2HorizontalPosition_052C to $68, $80 or $98 as that read falls in the lower, middle or upper third
func_845A:
        lda     #$01
        sta     gFlags_052B
        ldx     #$00
        lda     RANDOM
        cmp     #$55
        bcc     @L_846E
        inx
        cmp     #$AA
        bcc     @L_846E
        inx
@L_846E:
        and     #$3F
        sta     D_052A
        lda     #$50
@L_8475:
        clc
        adc     #$18
        dex
        bpl     @L_8475
        sta     gPlayer2HorizontalPosition_052C
        rts
; picks entry D_0523 of the two word tables at $8B82 and $8B8E as the pointers in gPointer_D0 and gPointer_D2, then copies the 15 bytes
; behind each to the player 3 and missile pages, X downward from D_00AE
func_847F:
        lda     D_0523
        asl     a
        tax
        lda     D_8858+$32A,x
        sta     gPointer_D0
        lda     D_8858+$336,x
        sta     gPointer_D2
        inx
        lda     D_8858+$32A,x
        sta     gPointerHi_D1
        lda     D_8858+$336,x
        sta     gPointerHi_D3
        ldy     #$0E
        ldx     D_00AE
@L_849D:
        lda     (gPointer_D0),y
        sta     D_2F00,x
        lda     (gPointer_D2),y
        sta     D_2B00,x
        dex
        dey
        bpl     @L_849D
        rts
; starts entry A of the sound table at D_8858+$78 unless D_00CB is set and A is no higher than the entry in D_00CC; reads the entry's
; header into D_00CD-D_00CF, D_00ED and the bytes at D_00EF, and the second pointer gPointer_D6 from D_8F2A+$106E by D_00ED; silences channels 3 and 4
; when D_0080 is clear a nonzero A is only stored in D_00F1; X and Y are kept; probably the sound effect trigger
func_84AC:
        sta     D_00F3
        txa
        pha
        tya
        pha
        lda     D_0080
        bne     @L_84BA
        lda     D_00F3
        bne     @L_8536
@L_84BA:
        ldx     D_00F3
        lda     D_00CB
        beq     @L_84CE
        cpx     D_00CC
        beq     @L_852A
        bcc     @L_852A
        lda     #$00
        sta     AUDC1
        sta     AUDC2
@L_84CE:
        stx     D_00CC
        ldy     D_00F1
        bne     @L_84D9
        lda     D_8858+$65,x
        sta     D_00F1
@L_84D9:
        lda     D_00CC
        asl     a
        tax
        lda     D_8858+$78,x
        sta     gPointer_D4
        lda     D_8858+$79,x
        sta     gPointerHi_D5
        sta     D_00CB
        ldy     #$00
        ldx     #$00
        lda     (gPointer_D4),y
        sta     D_00CD
        sta     D_00CF
        dec     D_00CF
        iny
        lda     (gPointer_D4),y
        sta     gCount_CE
        iny
        lda     (gPointer_D4),y
        sta     D_00ED
@L_84FF:
        iny
        lda     (gPointer_D4),y
        sta     D_00EF,x
        inx
        cpx     gCount_CE
        bne     @L_84FF
        iny
        tya
        clc
        adc     gPointer_D4
        sta     gPointer_D4
        lda     gPointerHi_D5
        adc     #$00
        sta     gPointerHi_D5
        lda     D_00ED
        asl     a
        tax
        lda     D_8F2A+$106E,x
        sta     gPointer_D6
        lda     D_8F2A+$106F,x
        sta     gPointerHi_D7
        lda     D_00F1
        sta     D_00DE
        sta     D_00DF
@L_852A:
        lda     #$00
        sta     D_008A
        sta     D_008B
        sta     AUDC3
        sta     AUDC4
@L_8536:
        sta     D_00F1
        pla
        tay
        pla
        tax
        rts
; finds, among the 48 bytes of row D_00A2's line (the word from the tables at D_8F2A+$5F1/$607, kept in gPointer_D0), the code $27 whose column x (index*4+$1C)
; lies nearest gPlayer0HorizontalPosition, stopping once the distance grows; snaps gPlayer0HorizontalPosition to that column, keeps the pointer's low byte plus the index in gPointer_D8 and D_00A5,
; and moves the players there through func_82F6; with no $27 in the line the column comes from the pointer's own low byte
func_853D:
        lda     D_00A2
        asl     a
        tax
        lda     D_8F2A+$5F1,x
        sta     gPointer_D8
        sta     gPointer_D0
        lda     D_8F2A+$607,x
        sta     gPointerHi_D9
        sta     gPointerHi_D1
        ldy     #$00
        lda     #$FF
        sta     D_00DD
@L_8555:
        lda     (gPointer_D0),y
        cmp     #$27
        bne     @L_8573
        tya
        asl     a
        asl     a
        clc
        adc     #$1C
        sec
        sbc     gPlayer0HorizontalPosition
        bpl     @L_856B
        eor     #$FF
        clc
        adc     #$01
@L_856B:
        cmp     D_00DD
        bcs     @L_8578
        sta     D_00DD
        sty     gPointer_D8
@L_8573:
        iny
        cpy     #$30
        bne     @L_8555
@L_8578:
        lda     gPointer_D8
        asl     a
        asl     a
        clc
        adc     #$1C
        sta     gPlayer0HorizontalPosition
        lda     gPointer_D8
        clc
        adc     gPointer_D0
        sta     gPointer_D8
        sta     D_00A5
        jmp     func_82F6
; clears two bytes at the pointer in gPointer_D8 in rows 0 and $60, clears D_00A5, steps D_053A and adds decimal $25 to the BCD pair D_00EB/D_00EC;
; when D_053A reaches the entry for D_00A0 in the table at D_8F2A+$1D0, adds decimal $15 to D_00EC, starts sound entry $12 and copies 5 bytes from D_8F2A+$2D0 to D_1F3F
; then sets D_00F1 to D_053A times 8 and leaves through func_84AC with sound entry 7
func_858D:
        lda     #$00
        tay
        sta     (gPointer_D8),y
        iny
        sta     (gPointer_D8),y
        ldy     #$60
        sta     (gPointer_D8),y
        iny
        sta     (gPointer_D8),y
        sta     D_00A5
        inc     D_053A
        sed
        lda     D_00EB
        clc
        adc     #$25
        sta     D_00EB
        lda     D_00EC
        adc     #$00
        sta     D_00EC
        cld
        ldx     D_00A0
        lda     D_053A
        cmp     D_8F2A+$1D0,x
        bne     @L_85D3
        sed
        lda     #$15
        clc
        adc     D_00EC
        sta     D_00EC
        cld
        lda     #$12
        jsr     func_84AC
        ldx     #$04
@L_85CA:
        lda     D_8F2A+$2D0,x
        sta     D_1F3F,x
        dex
        bpl     @L_85CA
@L_85D3:
        lda     D_053A
        asl     a
        asl     a
        asl     a
        sta     D_00F1
        lda     #$07
        jmp     func_84AC
; takes shape A: keeps it in D_00DC, loads the pointer in gPointer_DA from the word table at $8D03 (the doubling drops the top bit), and
; returns in Y the byte at $8D23 for the low seven bits, the shape's last index
func_85E0:
        sta     D_00DC
        asl     a
        tay
        lda     D_8858+$4AB,y
        sta     gPointer_DA
        lda     D_8858+$4AC,y
        sta     gPointerHi_DB
        lda     D_00DC
        and     #$7F
        tay
        lda     D_8858+$4CB,y
        tay
        rts
; copies shape A (func_85E0) to the player 2 page, its last byte at slot X and counting down; a set top bit in A writes zeros, erasing it
func_85F8:
        jsr     func_85E0
@L_85FB:
        bit     D_00DC
        bpl     @L_8603
        lda     #$00
        beq     @L_8605
@L_8603:
        lda     (gPointer_DA),y
@L_8605:
        sta     D_2E00,x
        dex
        dey
        bpl     @L_85FB
        rts
; copies shape A (func_85E0) to the player 3 page, its last byte at slot X and counting down; a set top bit in A writes zeros, erasing it
func_860D:
        jsr     func_85E0
@L_8610:
        bit     D_00DC
        bpl     @L_8618
        lda     #$00
        beq     @L_861A
@L_8618:
        lda     (gPointer_DA),y
@L_861A:
        sta     D_2F00,x
        dex
        dey
        bpl     @L_8610
        rts
; copies shape A (func_85E0) to the missile page, its last byte at slot X and counting down; a set top bit in A writes zeros, erasing it
func_8622:
        jsr     func_85E0
@L_8625:
        bit     D_00DC
        bpl     @L_862D
        lda     #$00
        beq     @L_862F
@L_862D:
        lda     (gPointer_DA),y
@L_862F:
        sta     D_2B00,x
        dex
        dey
        bpl     @L_8625
        rts
; erases the shape at the slot in D_0533 (argument $82: the set top bit makes func_85F8 write zeros), picks a new slot at random
; from the eight at @L_8657, draws shape 2 there with func_85F8, and sets gPlayer2HorizontalPosition_0532 to $FF
func_8637:
        lda     #$82
        ldx     D_0533
        jsr     func_85F8
        lda     RANDOM
        and     #$07
        tax
        lda     @L_8657,x
        tax
        stx     D_0533
        lda     #$02
        jsr     func_85F8
        lda     #$FF
        sta     gPlayer2HorizontalPosition_0532
        rts
@L_8657:
        .byte   $3E,$AE,$BE,$3E,$AE,$BE,$3E,$BE
; stores in D_1F02 the digit code (value plus $0A, as in func_824C) of entry D_00A0 of the byte table at $9F88 less D_009B
func_865F:
        ldx     D_00A0
        lda     D_8F2A+$105E,x
        sec
        sbc     D_009B
        clc
        adc     #$0A
        sta     D_1F02
        rts
; starts entry Y (0 or 1): for entry 0, D_054C becomes 1 when D_00A0 is 5 or more, else 0; puts the entry at x $D0 (HPOSP2 plus Y),
; picks a random $8C-$9B into D_0546 and X, sets D_0542, D_0540 and D_00BC to 1, and draws shape 1 there through
; func_860D for entry 1, else func_85F8
func_866E:
        cpy     #$00
        bne     @L_8680
        sty     D_054C
        lda     D_00A0
        cmp     #$05
        bcc     @L_8680
        lda     #$01
        sta     D_054C
@L_8680:
        lda     #$D0
        sta     gPlayer2HorizontalPosition_0544,y
        sta     HPOSP2,y
        lda     RANDOM
        and     #$0F
        clc
        adc     #$8C
        sta     D_0546,y
        tax
        lda     #$01
        sta     D_0542,y
        sta     D_0540,y
        sta     D_00BC,y
        cpy     #$01
        beq     @L_86A6
        jmp     func_85F8
@L_86A6:
        jmp     func_860D
; stores in D_0548 for entry Y a random step of 0 to -3 (a two-bit random value negated), returning through func_86B6
func_86A9:
        lda     RANDOM
        and     #$03
        eor     #$FF
        clc
        adc     #$01
        sta     D_0548,y
; func_86B7's early return, a branch target; func_86A9 runs on into it
func_86B6:
        rts
; counts down the timer D_0542 for entry Y and returns while it stays at zero or above; when it runs out, reloads it with 0 when
; D_0540 for the entry is 1, else 4, toggles D_00BC for the entry between 0 and 1, and draws that shape at the slot in D_0546
; through func_860D for entry 1, else func_85F8; each beq after lda #$00 is always taken
func_86B7:
        tya
        tax
        dec     D_0542,x
        bpl     func_86B6
        lda     D_0540,y
        cmp     #$01
        bne     @L_86C9
        lda     #$00
        beq     @L_86CB
@L_86C9:
        lda     #$04
@L_86CB:
        sta     D_0542,y
        lda     D_0546,y
        tax
        lda     D_00BC,y
        beq     @L_86DB
        lda     #$00
        beq     @L_86DD
@L_86DB:
        lda     #$01
@L_86DD:
        sta     D_00BC,y
        cpy     #$01
        beq     @L_86E7
        jmp     func_85F8
@L_86E7:
        jmp     func_860D
; clears the collision latches and erases shape 0 at entry Y's slot in D_0546 (A = $80 sets the erase bit), on the player 3 page
; for entry 1, else on the player 2 page
func_86EA:
        sta     HITCLR
        ldx     D_0546,y
        lda     #$80
        cpy     #$01
        beq     @L_86F9
        jmp     func_85F8
@L_86F9:
        jmp     func_860D
; clears two bytes at the pointer in gPointer_E0 on two display lines $60 apart and in each line's second copy $30 on, then steps
; the pointer's low byte
func_86FC:
        ldy     #$00
        tya
        sta     (gPointer_E0),y
        iny
        sta     (gPointer_E0),y
        ldy     #$30
        sta     (gPointer_E0),y
        iny
        sta     (gPointer_E0),y
        ldy     #$60
        sta     (gPointer_E0),y
        iny
        sta     (gPointer_E0),y
        ldy     #$90
        sta     (gPointer_E0),y
        iny
        sta     (gPointer_E0),y
        inc     gPointer_E0
        rts
; draws the object at slot $32 on the player 2, player 3 and missile pages: shapes 5, 6 and 7 with double-width missiles when D_00A0 is
; 3 or more and, while D_00F4 is set, RANDOM's top bit is clear; else shapes 8, 9 and $0A at normal width
; keeps 5 or 8 in D_00FB and clears gPlayer2HorizontalPosition_053C; func_85E0 leaves each shape in D_00DC, so the inc gives the next; the bne is always taken
func_871C:
        lda     D_00A0
        cmp     #$03
        bcc     @L_8734
        lda     D_00F4
        beq     @L_872B
        lda     RANDOM
        bmi     @L_8734
@L_872B:
        lda     #$55
        sta     SIZEM
        lda     #$05
        bne     @L_873B
@L_8734:
        lda     #$00
        sta     SIZEM
        lda     #$08
@L_873B:
        sta     D_00FB
        ldx     #$32
        jsr     func_85F8
        ldx     #$32
        inc     D_00DC
        lda     D_00DC
        jsr     func_860D
        ldx     #$32
        inc     D_00DC
        lda     D_00DC
        jsr     func_8622
        lda     #$00
        sta     gPlayer2HorizontalPosition_053C
        rts
; copies entries $0F less D_0537 down to 0 of the three tables at $8C99, $8CB5 and $8CD3 to the player 2, player 3 and missile
; pages, from slot $62 downward: 16 less D_0537 bytes of each
func_875A:
        ldx     #$62
        lda     #$0F
        sec
        sbc     D_0537
        tay
@L_8763:
        lda     D_8858+$441,y
        sta     D_2E00,x
        lda     D_8858+$45D,y
        sta     D_2F00,x
        lda     D_8858+$47B,y
        sta     D_2B00,x
        dex
        dey
        bpl     @L_8763
        rts
; the deferred vertical-blank handler while a screen is built (func_60B5 points VVBLKD here with the display list at $9F95, then at
; func_63A9): steps the tick D_00E2, plays the tune, sets CHBASE to $40, stops channels 1 and 2 and leaves through the BIOS
func_877A:
        inc     D_00E2
        jsr     func_8791
        lda     #$40
        sta     CHBASE
        lda     #$00
        sta     D_00CB
        sta     AUDC1
        sta     AUDC2
        jmp     $FCB2
; while D_008A is set, every eighth tick of D_00E2 steps through the byte list at D_8F2A+$49: the low nibble picks the channel 3 pitch, the high nibble the channel 4 pitch (a negative byte silences channel 4)
; a zero byte ends the list: clears D_008A and silences both channels; probably a two-voice tune
func_8791:
        lda     D_008A
        beq     @L_87CE
        lda     D_00E2
        and     #$07
        bne     @L_87CE
        lda     #$A8
        sta     AUDC3
        lda     #$A6
        sta     AUDC4
        ldx     D_008B
        lda     D_8F2A+$49,x
        beq     @L_87CF
        bpl     @L_87B5
        lda     #$00
        sta     AUDC4
        beq     @L_87C0
@L_87B5:
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tay
        lda     D_8F2A+$10C1,y
        sta     AUDF4
@L_87C0:
        lda     D_8F2A+$49,x
        and     #$0F
        tay
        lda     D_8F2A+$10B6,y
        sta     AUDF3
        inc     D_008B
@L_87CE:
        rts
@L_87CF:
        sta     D_008A
        sta     AUDC3
        sta     AUDC4
        rts
; fills the rows at $1F00 from the tables in D_8F2A: when D_0080 is set, 6 bytes at D_1F44, 24 at D_1F03, D_1F13 from D_00A0 plus D_00FC plus 11, then func_865F;
; otherwise 11 bytes at D_1F09 from one of two tables chosen by D_0081, 7 at D_1F02, 18 at D_1F15, and D_1F23 from D_0082 plus $8B
func_87D8:
        lda     D_0080
        beq     @L_8802
        ldx     #$05
@L_87DE:
        lda     D_8F2A+$4E3,x
        sta     D_1F44,x
        dex
        bpl     @L_87DE
        ldx     #$17
@L_87E9:
        lda     D_8F2A+$4E9,x
        sta     D_1F03,x
        dex
        bpl     @L_87E9
        lda     D_00A0
        clc
        adc     D_00FC
        adc     #$0B
        sta     D_1F13
        jsr     func_865F
        jmp     @L_8834
@L_8802:
        ldx     #$0A
@L_8804:
        lda     D_0081
        bne     @L_880D
        lda     D_8F2A+$23,x
        bne     @L_8810
@L_880D:
        lda     D_8F2A+$2E,x
@L_8810:
        sta     D_1F09,x
        dex
        bpl     @L_8804
        ldx     #$06
@L_8818:
        lda     D_8F2A+$501,x
        sta     D_1F02,x
        dex
        bpl     @L_8818
        ldx     #$11
@L_8823:
        lda     D_8F2A+$507,x
        sta     D_1F15,x
        dex
        bpl     @L_8823
        lda     D_0082
        clc
        adc     #$8B
        sta     D_1F23
@L_8834:
        rts
; clears D_00F8 and wraps D_00A1 back to zero when it has reached 3 or more, then continues in func_60B5
func_8835:
        lda     #$00
        sta     D_00F8
        ldx     D_00A1
        cpx     #$03
        bcc     @L_8841
        sta     D_00A1
@L_8841:
        jmp     func_60B5
; clears $1F00-$2FFF through func_808A, whose count of $10FF gives $1100 bytes; the range ends with the player and missile pages
func_8844:
        lda     #<D_1F00
        sta     gPointer_87
        lda     #>D_1F00
        sta     gPointerHi_88
        lda     #$FF
        sta     gPointer_85
        lda     #$10
        sta     gPointerHi_86
        jsr     func_808A
        rts
