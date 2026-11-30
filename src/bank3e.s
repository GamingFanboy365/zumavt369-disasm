; ============================================================================
; PRG bank $3E (ROM $7C000-$7DFFF), mapped at CPU $C000-$DFFF
; ============================================================================

.include "vt369.inc"
.include "ram.inc"

.segment "BANK3E"


; Bring up the handheld's LCD panel: bit-bangs LCD_InitTable (57 three-byte
; entries) to the panel controller over GPIO ports $4144-$415B, then sets
; the VT369 LCD timing registers $2040-$2049 (LCD_SetupPPURegs).
LCD_Init:
        jsr     LCD_SetupGPIO
        jsr     LCD_SetupPPURegs
        ldy     #$00
        ldx     #$00
L_C00A:
        lda     #$00
        jsr     LCD_SetBusHigh
        lda     LCD_InitTable,y
        jsr     LCD_SetBusLow
        jsr     LCD_StrobeA
        iny
        lda     LCD_InitTable,y
        jsr     LCD_SetBusHigh
        iny
        lda     LCD_InitTable,y
        jsr     LCD_SetBusLow
        jsr     LCD_StrobeB
        iny
        cpy     #$AB
        bne     L_C00A
        nop
        nop
        nop
        nop
L_C032:
        lda     PPUSTATUS
        and     #$80
        beq     L_C032
        lda     VT_GPIO_414A
        ora     #$02
        sta     VT_GPIO_414A
        lda     VT_GPIO_4146
        and     #$BF
        ora     #$20
        sta     VT_GPIO_4146
        lda     #$30
        sta     VT_GPIO_4155
        lda     #$1F
        sta     VT_GPIO_4157
        lda     #$FC
        sta     VT_GPIO_415A
        lda     #$0F
        sta     VT_GPIO_415B
        rts


LCD_StrobeA:
        lda     VT_GPIO_4146
        and     #$BF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        and     #$BF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        and     #$BF
        sta     VT_GPIO_4146
        lda     VT_GPIO_414A
        and     #$FD
        sta     VT_GPIO_414A
        lda     VT_GPIO_414A
        and     #$FD
        sta     VT_GPIO_414A
        lda     VT_GPIO_414A
        and     #$FD
        sta     VT_GPIO_414A
        lda     VT_GPIO_4146
        and     #$DF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        and     #$DF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        and     #$DF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        and     #$DF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        ora     #$20
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        ora     #$20
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        ora     #$20
        sta     VT_GPIO_4146
        lda     VT_GPIO_414A
        ora     #$02
        sta     VT_GPIO_414A
        rts


LCD_StrobeB:
        lda     VT_GPIO_4146
        and     #$DF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        and     #$DF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        and     #$DF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        and     #$DF
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        ora     #$20
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        ora     #$20
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        ora     #$20
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        ora     #$20
        sta     VT_GPIO_4146
        lda     VT_GPIO_4146
        ora     #$40
        sta     VT_GPIO_4146
        rts


LCD_SetBusLow:
        sta     $02
        and     #$1F
        sta     VT_GPIO_414F
        lda     $02
        and     #$E0
        lsr     a
        lsr     a
        lsr     a
        sta     $03
        lda     VT_41E6
        and     #$E3
        ora     $03
        sta     VT_41E6
        rts


LCD_SetBusHigh:
        sta     $02
        and     #$07
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        sta     $03
        lda     VT_41E6
        and     #$1F
        ora     $03
        sta     VT_41E6
        lda     $02
        and     #$78
        lsr     a
        lsr     a
        lsr     a
        sta     VT_41EA
        lda     $02
        and     #$80
        lsr     a
        lsr     a
        lsr     a
        sta     $03
        lda     VT_GPIO_4146
        and     #$EF
        ora     $03
        sta     VT_GPIO_4146
        rts


LCD_SetupGPIO:
        lda     #$70
        sta     VT_GPIO_4146
        lda     #$00
        sta     VT_GPIO_4155
        lda     #$70
        sta     VT_GPIO_4144
        lda     #$0E
        sta     VT_GPIO_414A
        lda     #$00
        sta     VT_GPIO_4156
        lda     #$0E
        sta     VT_GPIO_4148
        lda     #$00
        sta     VT_GPIO_414E
        lda     #$00
        sta     VT_GPIO_4157
        lda     #$1F
        sta     VT_GPIO_414C
        lda     #$00
        sta     VT_41E6
        lda     #$00
        sta     VT_GPIO_415A
        lda     #$FF
        sta     VT_41E4
        lda     #$00
        sta     VT_41EA
        lda     #$00
        sta     VT_GPIO_415B
        lda     #$3F
        sta     VT_41E8
        lda     VT_GPIO_414A
        and     #$FB
        sta     VT_GPIO_414A
        jsr     DelayLoop
        lda     VT_GPIO_414A
        ora     #$04
        sta     VT_GPIO_414A
        jsr     DelayLoop
        lda     VT_GPIO_414A
        and     #$FB
        sta     VT_GPIO_414A
        jsr     DelayLoop
        lda     VT_GPIO_414A
        ora     #$04
        sta     VT_GPIO_414A
        jsr     DelayLoop
        jsr     DelayLoop
        jsr     DelayLoop
        jsr     DelayLoop
        jsr     DelayLoop
        jsr     DelayLoop
        jsr     DelayLoop
        jsr     DelayLoop
        jsr     DelayLoop
        jsr     DelayLoop
        rts

LCD_PPURegTable:
        .byte   $40,$A0,$00,$78
D_C1FF:
        .byte   $FF,$69,$0A,$69
D_C203:
        .byte   $26,$00


LCD_SetupPPURegs:
        lda     LCD_PPURegTable
        sta     VT_LCD_2040
        lda     LCD_PPURegTable+1
        sta     VT_LCD_2041
        lda     LCD_PPURegTable+2
        sta     VT_LCD_2042
        lda     LCD_PPURegTable+3
        sta     VT_LCD_2043
        lda     D_C1FF
        sta     VT_LCD_2044
        lda     D_C1FF+1
        sta     VT_LCD_2045
        lda     D_C1FF+2
        sta     VT_LCD_2046
        lda     D_C1FF+3
        sta     VT_LCD_2047
        lda     D_C203
        sta     VT_LCD_2048
        lda     D_C203+1
        sta     VT_LCD_2049
        rts


DelayLoop:
        ldx     #$00
        ldy     #$2A
L_C246:
        dex
        bne     L_C246
        dey
        bne     L_C246
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_LCD_Shutdown:
        lda     #$00
        jsr     LCD_SetBusHigh
        lda     #$00
        jsr     LCD_SetBusLow
        jsr     LCD_StrobeA
        lda     VT_GPIO_4144
        and     #$EF
        sta     VT_GPIO_4144
        lda     VT_GPIO_4146
        and     #$EF
        sta     VT_GPIO_4146
        lda     VT_GPIO_414C
        and     #$E0
        sta     VT_GPIO_414C
        lda     VT_GPIO_414E
        and     #$E0
        sta     VT_GPIO_414E
        lda     VT_41E4
        and     #$03
        sta     VT_41E4
        lda     VT_41E6
        and     #$03
        sta     VT_41E6
        lda     VT_41E8
        and     #$F0
        sta     VT_41E8
        lda     VT_41EA
        and     #$F0
        sta     VT_41EA
        lda     VT_GPIO_4147
        and     #$BF
        sta     VT_GPIO_4147
        lda     VT_GPIO_414B
        ora     #$02
        sta     VT_GPIO_414B
        lda     VT_GPIO_414B
        and     #$F7
        sta     VT_GPIO_414B
        and     #$F7
        sta     VT_GPIO_414B
        and     #$F7
        sta     VT_GPIO_414B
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
        nop
        nop
        nop
        nop
        nop
        nop
        lda     VT_GPIO_414B
        ora     #$08
        sta     VT_GPIO_414B
        nop
        nop
        nop
        nop
        nop
        nop
        lda     VT_GPIO_4147
        ora     #$40
        sta     VT_GPIO_4147
        rts

; ---- end of unused code ----

LCD_InitTable:
        .byte   $E5,$80,$00,$00,$00,$01,$E7,$00,$12,$EF,$12,$31,$EF,$12,$31,$01
        .byte   $01,$00,$02,$07,$00,$03,$10,$08,$04,$00,$00,$08,$02,$02,$09,$00
        .byte   $00,$0A,$00,$00,$0C,$00,$00,$0D,$00,$00,$0F,$00,$00,$10,$00,$00
        .byte   $11,$00,$07,$12,$00,$00,$13,$00,$00,$10,$17,$B0,$11,$00,$07,$12
        .byte   $01,$1A,$13,$0F,$00,$29,$00,$10,$20,$00,$00,$21,$00,$00,$30,$00
        .byte   $00,$31,$05,$05,$32,$00,$04,$35,$00,$06,$36,$07,$07,$37,$01,$05
        .byte   $38,$00,$02,$39,$07,$07,$3C,$07,$04,$3D,$08,$07,$50,$00,$00,$51
        .byte   $00,$EF,$52,$00,$00,$53,$01,$3F,$60,$A7,$00,$61,$00,$01,$6A,$00
        .byte   $00,$80,$00,$00,$81,$00,$00,$82,$00,$00,$83,$00,$00,$84,$00,$00
        .byte   $85,$00,$00,$90,$00,$10,$92,$00,$00,$93,$00,$03,$95,$01,$10,$97
        .byte   $00,$00,$98,$00,$00,$07,$01,$73,$22,$00,$00
        .byte   "Cube Technology CompanyWrite By Anthony"


; Power-on / reset entry.  Note the stack starts at $01FE: the NMI and IRQ
; vectors point INTO the stack page ($0100/$0103), where SetNMIHandler and
; SetIRQHandler write 3-byte JMP instructions.
Reset:
        sei
        cld
        lda     #$00
        sta     PPUCTRL
        sta     PPUMASK
        ldx     #$FE
        txs
        lda     #$00
        sta     SND_CHN
        lda     #$C0
        sta     JOY2_FRAME
        lda     #$00
        sta     VT_2024
        lda     #$00
        sta     VT_2050
        lda     #$00
        sta     VT_MIRROR
        lda     #$C0
        sta     VT_CPUSPEED
        lda     #$03
        sta     VT_412D
        lda     #$3B
        sta     VT_PRG6000
        lda     #$3C
        sta     VT_PRG8000
        lda     #$3D
        sta     VT_PRGA000
        lda     $0FFF
        cmp     #$55
        beq     L_C421
        jsr     LCD_Init
        lda     #$88
        sta     VT_PRG_MODE
        lda     #$0D
        sta     VT_4165
        lda     #$00
        sta     VT_41B4
L_C421:
        jsr     Sound_Init
        jmp     L_C427

L_C427:
        lda     #$00
        jsr     SetNMIHandler
        lda     #$00
        jsr     SetIRQHandler
        jsr     ClearRAM
        jsr     ClearRAM3000AndOAM
        lda     $0106
        bne     L_C441
        lda     #$5A
        sta     $0106
L_C441:
        lda     #$00
        sta     $0107
        lda     #$00
        sta     $0108
        sta     $0109
        sta     $010A
        sta     $010B
L_C454:
        jsr     ClearRAM
        sei
        lda     #$00
        sta     PPUCTRL
        sta     PPUMASK
        jsr     ClearShadowOAM
        lda     $0107
        and     #$03
        sta     $37
        sta     $15
        lda     #$00
        sta     $16
        sta     $19
        jsr     SetVideoMode
        lda     #$00
        asl     a
        tax
        jsr     DMA_LoadPalette2
        ldx     #$00
        lda     #$FF
L_C480:
        sta     $0B00,x
        inx
        bne     L_C480
        lda     #$01
        sta     $3D
        lda     #$00
        sta     $0800
        sta     $0900
        sta     $0B00
        jsr     Random
        lda     $0106
        and     #$03
        sta     $0A00
        lda     #$01
        sta     $3F
        lda     $37
        asl     a
        tax
        lda     StagePtrTable,x
        sta     $5D
        lda     StagePtrTable+1,x
        sta     $5E
        lda     #$70
        sta     $43
        lda     #$07
        sta     $5F
        lda     #$0A
        sta     $60
        lda     #$00
        sta     $5C
        lda     #$FF
        sta     $47
        lda     #$01
        jsr     Sound_PlayCh0
        lda     #$02
        jsr     Sound_PlayCh1
        lda     #$A8
        sta     PPUCTRL
        lda     #$1E
        sta     $20
L_C4D9:
        lda     $5C
        cmp     #$01
        beq     L_C4E6
        cmp     #$02
        beq     L_C4E9
        jmp     L_C4D9

L_C4E6:
        jmp     L_C454

L_C4E9:
        lda     #$00
        jsr     Sound_PlayCh0
        lda     #$07
        jsr     Sound_PlayCh1
        lda     #$00
        sta     $14
L_C4F7:
        lda     $14
        cmp     #$80
        bcc     L_C4F7
        jmp     L_C427


; NMI handler (reached via NMI_Trampoline = JMP NMI).
NMI:
        pha
        txa
        pha
        tya
        pha
        cli
        inc     $14
        jsr     WritePPUShadowRegs
        jsr     sub_D118
        jsr     WriteScroll
        jsr     sub_C58D
        jsr     sub_C92F
        jsr     sub_C7F2
        jsr     sub_C771
        jsr     sub_C731
        jsr     sub_CA0F
        jsr     sub_CE9B
        jsr     sub_CE0A
        jsr     sub_CAE2
        jsr     sub_CD72
        jsr     sub_CD05
        jsr     sub_C629
        jsr     sub_C5FD
        jsr     DeadCheck_C559
        jsr     ReadJoypad
        jsr     Random
        sei
        pla
        tay
        pla
        tax
        pla
        rti


; IRQ handler (reached via IRQ_Trampoline = JMP IRQ): scanline timer IRQ.
IRQ:
        pha
        txa
        pha
        tya
        pha
        sta     VT_TIMER_IRQOFF
        jsr     IRQ_Split
        pla
        tay
        pla
        tax
        pla
        rti


; DEAD CODE: this reads the constant ROM byte at L_C4E9 (an opcode, $A9)
; instead of a RAM variable, so the CMP #$02 never matches and the routine
; always returns at once.  Everything from L_C561 to the RTS before
; sub_C58D never runs.  It looks like it was meant to draw something
; (it sets up a pointer in $25/$26 like sub_C5FD does).  See docs/unused.md.
DeadCheck_C559:
        lda     L_C4E9
        cmp     #$02
        beq     L_C561
        rts

L_C561:
        lda     #$23
        sta     $25
        lda     #$C7
        sta     $26
        lda     #$58
        sta     $27
        lda     #$AC
        sta     $29
        lda     #$00
        sta     $28
        sta     $2A
        sta     $31
        sta     $30
        lda     $37
        sta     $2D
        lda     #$08
        sta     $2E
        lda     #$10
        sta     $2F
        ldx     #$00
        jsr     sub_CFF9
        rts


sub_C58D:
        lda     $0107
        clc
        adc     #$01
        sta     $04
        ldx     #$00
L_C597:
        lda     $04
        cmp     #$0A
        bcc     L_C5A6
        sec
        sbc     #$0A
        sta     $04
        inx
        jmp     L_C597

L_C5A6:
        lda     D_C6D1,x
        sta     $3326
        lda     D_C6DB,x
        sta     $3346
        ldx     $04
        lda     D_C6D1,x
        sta     $3327
        lda     D_C6DB,x
        sta     $3347
        ldx     $010B
        lda     D_C6D1,x
        sta     $3338
        lda     D_C6DB,x
        sta     $3358
        ldx     $010A
        lda     D_C6D1,x
        sta     $3339
        lda     D_C6DB,x
        sta     $3359
        ldx     $0109
        lda     D_C6D1,x
        sta     $333A
        lda     D_C6DB,x
        sta     $335A
        ldx     $0108
        lda     D_C6D1,x
        sta     $333B
        lda     D_C6DB,x
        sta     $335B
        rts


sub_C5FD:
        lda     #$ED
        sta     $25
        lda     #$C6
        sta     $26
        ldx     $37
        lda     D_C6E5,x
        sta     $27
        lda     D_C6E9,x
        sta     $29
        lda     #$00
        sta     $28
        sta     $2A
        sta     $31
        sta     $30
        sta     $2D
        lda     #$10
        sta     $2E
        sta     $2F
        ldx     #$08
        jsr     sub_CFF9
        rts


sub_C629:
        lda     $47
        cmp     #$FF
        beq     L_C630
        rts

L_C630:
        lda     #$F9
        sta     $25
        lda     #$C6
        sta     $26
        lda     #$58
        sta     $27
        lda     #$AC
        sta     $29
        lda     #$00
        sta     $28
        lda     $14
        and     #$10
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $2A
        sta     $31
        sta     $30
        lda     $37
        sta     $2D
        lda     #$08
        sta     $2E
        lda     #$10
        sta     $2F
        ldx     #$00
        jsr     sub_CFF9
        lda     $0107
        clc
        adc     #$01
        sta     $04
        ldx     #$00
L_C66D:
        lda     $04
        cmp     #$0A
        bcc     L_C67C
        sec
        sbc     #$0A
        sta     $04
        inx
        jmp     L_C66D

L_C67C:
        txa
        asl     a
        tax
        lda     D_C70F,x
        asl     a
        sta     $0284
        lda     $04
        asl     a
        tax
        lda     D_C70F,x
        asl     a
        sta     $0285
        inc     $61
        lda     $61
        cmp     #$80
        bcc     L_C6BE
        lda     #$00
        sta     $61
        sta     $47
        lda     #$F0
        sta     $0200
        sta     $0201
        sta     $0202
        sta     $0203
        sta     $0204
        sta     $0205
        sta     $0206
        sta     $0207
        lda     #$03
        jsr     Sound_PlayCh2
L_C6BE:
        rts

        .byte   $01,$02,$03,$04,$05,$06,$07,$08,$09,$14,$15,$16,$17,$18,$19,$1A
        .byte   $1B,$1C
D_C6D1:
        .byte   $0A,$0B,$0C,$0D,$0E,$0F,$10,$11,$12,$13
D_C6DB:
        .byte   $1D,$1E,$1F,$20,$21,$22,$23,$24,$25,$26
D_C6E5:
        .byte   $E5,$E5,$E5,$E5
D_C6E9:
        .byte   $84,$84,$87,$48,$08,$00,$09,$00,$FE,$FE,$0A,$10,$0B,$00,$FF,$FF
        .byte   $0C,$00,$FD,$FD,$0D,$00,$FD,$FD,$0E,$00,$FD,$FD,$0F,$00,$FD,$FD
        .byte   $10,$00,$10,$00,$FF,$FF
D_C70F:
        .byte   $10,$00,$11,$00,$12,$00,$13,$00,$14,$00,$15,$00,$16,$00,$17,$00
        .byte   $18,$00,$19,$00,$1A,$00,$1B,$00,$1C,$00,$1D,$00,$1E,$00,$1F,$00
        .byte   $FF,$FF


sub_C731:
        lda     $47
        cmp     #$02
        beq     L_C738
        rts

L_C738:
        ldx     $48
        lda     $0A00,x
        sta     $04
L_C73F:
        dex
        lda     $0A00,x
        cmp     $04
        bne     L_C750
        lda     #$FE
        sta     $0B00,x
        cpx     #$FF
        bne     L_C73F
L_C750:
        inx
        stx     $49
        ldx     $48
L_C755:
        lda     $0A00,x
        cmp     $04
        bne     L_C766
        lda     #$FE
        sta     $0B00,x
        inx
        cpx     $3F
        bne     L_C755
L_C766:
        stx     $4A
        lda     $04
        sta     $53
        lda     #$03
        sta     $47
        rts


sub_C771:
        lda     $47
        cmp     #$03
        beq     L_C780
        cmp     #$04
        beq     L_C780
        cmp     #$05
        beq     L_C780
        rts

L_C780:
        lda     $3F
        bcs     L_C787
        jmp     L_C7E6

L_C787:
        lda     $4A
        sec
        sbc     $49
        cmp     #$03
        bcs     L_C793
        jmp     L_C7E6

L_C793:
        lda     $49
        sec
        sbc     #$01
        sta     $04
        ldx     $4A
        dex
L_C79D:
        lda     $0B00,x
        cmp     #$FF
        beq     L_C7D2
        lda     $0800,x
        sta     $38
        lda     $0900,x
        sta     $39
        jsr     MapStageBanks
        lda     $47
        sec
        sbc     #$01
        asl     a
        sta     $0290,x
        lda     $0A00,x
        sta     $0310,x
        lda     $010D
        sec
        sbc     #$07
        sta     $0390,x
        lda     $010C
        sec
        sbc     #$08
        sta     $0210,x
L_C7D2:
        dex
        cpx     $04
        bne     L_C79D
        inc     $3B
        lda     $3B
        cmp     #$04
        bne     L_C7E5
        lda     #$00
        sta     $3B
        inc     $47
L_C7E5:
        rts

L_C7E6:
        lda     #$00
        sta     $47
        lda     #$02
        sta     $45
        jsr     sub_CD43
        rts


sub_C7F2:
        lda     $47
        cmp     #$06
        beq     L_C7F9
        rts

L_C7F9:
        lda     $4A
        sec
        sbc     $49
        cmp     #$03
        bcc     L_C84F
        sta     $04
        lda     $3F
        sta     $40
        sec
        sbc     $04
        sta     $3F
        bne     L_C817
        lda     #$01
        sta     $5C
        inc     $0107
        rts

L_C817:
        jsr     sub_C85B
        lda     $4A
        cmp     $40
        beq     L_C842
        ldx     $4A
        ldy     $49
L_C824:
        lda     $0800,x
        sta     $0800,y
        lda     $0900,x
        sta     $0900,y
        lda     $0A00,x
        sta     $0A00,y
        lda     $0B00,x
        sta     $0B00,y
        inx
        iny
        cpy     $3F
        bne     L_C824
L_C842:
        jsr     sub_C8B8
        lda     #$07
        sta     $47
        lda     #$06
        jsr     Sound_PlayCh2
        rts

L_C84F:
        lda     #$00
        sta     $47
        lda     #$02
        sta     $45
        jsr     sub_CD43
        rts


sub_C85B:
        lda     $5F
        clc
        adc     #$03
        sta     $5F
        cmp     #$08
        bcc     L_C87D
        lda     $5F
        sec
        sbc     #$08
        sta     $5F
        inc     $60
        lda     $60
        cmp     #$0B
        bcc     L_C87D
        lda     #$07
        sta     $5F
        lda     #$0A
        sta     $60
L_C87D:
        lda     $0108
        clc
        adc     $04
        sta     $0108
L_C886:
        lda     $0108
        cmp     #$0A
        bcc     L_C8B7
        sec
        sbc     #$0A
        sta     $0108
        inc     $0109
        lda     $0109
        cmp     #$0A
        bne     L_C886
        lda     #$00
        sta     $0109
        inc     $010A
        lda     $010A
        cmp     #$0A
        bne     L_C886
        lda     #$00
        sta     $010A
        inc     $010B
        jmp     L_C886

L_C8B7:
        rts


sub_C8B8:
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_C8B9:
        lda     $06CD
        bne     L_C8C4
        lda     $06DF
        bne     L_C8CF
        rts

L_C8C4:
        lda     #$C8
        sta     $51
        lda     #$06
        sta     $52
        jmp     L_C8D7

L_C8CF:
        lda     #$DA
        sta     $51
        lda     #$06
        sta     $52
L_C8D7:
        ldx     $49
        lda     $0800,x
        sta     $38
        lda     $0900,x
        sta     $39
        jsr     MapStageBanks
        lda     $010D
        sta     $54
        sta     $56
        sta     $58
        lda     #$00
        sta     $55
        sta     $57
        lda     $010C
        sec
        sbc     #$20
        sta     $4F
        lda     $010C
        sta     $4E
        lda     #$10
        sta     $50
        sta     $4C
        lda     #$FF
        sta     $4D
        lda     $010D
        bpl     L_C918
        lda     #$FF
        sta     $5B
        jmp     L_C91C

L_C918:
        lda     #$01
        sta     $5B
L_C91C:
        lda     $53
        ldy     #$01
        sta     ($51),y
        ldy     #$07
        sta     ($51),y
        ldy     #$0D
        sta     ($51),y
        lda     #$01
        sta     $4B
        rts

; ---- end of unused code ----


sub_C92F:
        lda     $47
        cmp     #$07
        beq     L_C936
        rts

L_C936:
        ldx     $40
        dex
L_C939:
        lda     $0B00,x
        cmp     #$FF
        beq     L_C997
        cpx     $3F
        bcs     L_C98D
        cpx     $49
        bcc     L_C955
        lda     $0800,x
        sta     $38
        lda     $0900,x
        sta     $39
        jmp     L_C96A

L_C955:
        lda     $0800,x
        sec
        sbc     #$02
        sta     $0800,x
        sta     $38
        lda     $0900,x
        sbc     #$00
        sta     $0900,x
        sta     $39
L_C96A:
        jsr     MapStageBanks
        lda     #$02
        sta     $0290,x
        lda     $0A00,x
        sta     $0310,x
        lda     $010D
        sec
        sbc     #$07
        sta     $0390,x
        lda     $010C
        sec
        sbc     #$08
        sta     $0210,x
        jmp     L_C997

L_C98D:
        lda     #$00
        sta     $0290,x
        lda     #$F0
        sta     $0210,x
L_C997:
        dex
        cpx     #$FF
        bne     L_C939
        lda     #$00
        sta     $08
        lda     $49
        beq     L_CA03
        lda     $49
        cmp     $3F
        bne     L_C9C5
        lda     $0107
        clc
        adc     #$20
        sta     $04
        lda     $3E
        cmp     $04
        bcs     L_CA03
        lda     #$14
        sta     $06
        sta     $08
        lda     #$00
        sta     $07
        jmp     L_C9D6

L_C9C5:
        ldx     $49
        lda     $0800,x
        clc
        adc     #$14
        sta     $06
        lda     $0900,x
        adc     #$00
        sta     $07
L_C9D6:
        ldx     $49
        dex
        lda     $0800,x
        sta     $04
        lda     $0900,x
        sta     $05
        lda     $07
        cmp     $05
        bne     L_CA02
        lda     $06
        cmp     $04
        bne     L_CA02
        lda     $08
        beq     L_C9F7
        lda     #$0B
        sta     $3C
L_C9F7:
        lda     #$02
        sta     $47
        lda     $49
        sec
        sbc     #$01
        sta     $48
L_CA02:
        rts

L_CA03:
        lda     #$00
        sta     $47
        lda     #$02
        sta     $45
        jsr     sub_CD43
        rts


sub_CA0F:
        lda     $47
        cmp     #$01
        beq     L_CA16
        rts

L_CA16:
        lda     $3F
        sec
        sbc     #$01
        tax
L_CA1C:
        lda     $0B00,x
        cmp     #$FF
        beq     L_CA77
        cpx     $48
        beq     L_CA3E
        bcc     L_CA3E
        lda     $0800,x
        sta     $38
        lda     $0900,x
        sta     $39
        jsr     MapStageBanks
L_CA36:
        lda     #$02
        sta     $0290,x
        jmp     L_CA5F

L_CA3E:
        lda     $0800,x
        clc
        adc     #$02
        sta     $0800,x
        sta     $38
        lda     $0900,x
        adc     #$00
        sta     $0900,x
        sta     $39
        jsr     MapStageBanks
        cpx     $48
        bcc     L_CA36
        lda     #$00
        sta     $0290,x
L_CA5F:
        lda     $0A00,x
        sta     $0310,x
        lda     $010D
        sec
        sbc     #$07
        sta     $0390,x
        lda     $010C
        sec
        sbc     #$08
        sta     $0210,x
L_CA77:
        dex
        cpx     #$FF
        bne     L_CA1C
        jsr     sub_CAA8
        inc     $3B
        lda     $3B
        cmp     #$0B
        beq     L_CA8C
        cmp     #$0C
        beq     L_CA9F
        rts

L_CA8C:
        ldx     $48
        lda     $0300
        sta     $0A00,x
        lda     #$00
        sta     $0B00,x
        lda     #$F0
        sta     $0200
        rts

L_CA9F:
        lda     #$00
        sta     $3B
        lda     #$02
        sta     $47
        rts


sub_CAA8:
        ldx     $48
        lda     $0800,x
        sta     $38
        lda     $0900,x
        sta     $39
        jsr     MapStageBanks
        lda     $0380
        clc
        adc     #$08
        cmp     $010D
        beq     L_CACD
        bcc     L_CACA
        dec     $0380
        jmp     L_CACD

L_CACA:
        inc     $0380
L_CACD:
        lda     $0200
        clc
        adc     #$08
        cmp     $010C
        beq     L_CAE1
        bcc     L_CADE
        dec     $0200
        rts

L_CADE:
        inc     $0200
L_CAE1:
        rts


sub_CAE2:
        lda     $47
        beq     L_CAE7
        rts

L_CAE7:
        lda     $3A
        bne     L_CAEC
        rts

L_CAEC:
        lda     $3F
        sec
        sbc     #$01
        sta     $48
        tax
L_CAF4:
        lda     $0390,x
        sec
        sbc     $0380
        jsr     AbsA
        sta     $04
        lda     $0210,x
        sec
        sbc     $0200
        jsr     AbsA
        sta     $05
        lda     $04
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     $04
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     $4138
        sta     $06
        lda     $4139
        sta     $07
        lda     $05
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     $05
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     $4138
        clc
        adc     $06
        sta     $06
        lda     $4139
        adc     $07
        cmp     #$01
        bcs     L_CB5F
        lda     $06
        cmp     #$A0
        bcs     L_CB5F
        jsr     sub_CB7A
        rts

L_CB5F:
        dec     $48
        dex
        cpx     #$FF
        beq     L_CB69
        jmp     L_CAF4

L_CB69:
        rts


ALU_Wait:
        lda     VT_ALU_DIV_LO
        bne     ALU_Wait
        rts


AbsA:
        bpl     L_CB79
        sta     $36
        lda     #$00
        sec
        sbc     $36
L_CB79:
        rts


sub_CB7A:
        lda     #$00
        sta     $04
        sta     $05
        ldx     $48
        inx
        cpx     $3F
        beq     L_CB93
        lda     $0A00,x
        cmp     $0300
        bne     L_CB93
        lda     #$01
        sta     $04
L_CB93:
        ldx     $48
        cpx     #$00
        beq     L_CBA6
        dex
        lda     $0A00,x
        cmp     $0300
        bne     L_CBA6
        lda     #$01
        sta     $05
L_CBA6:
        lda     $05
        cmp     $04
        beq     L_CBB6
        bcc     L_CBB1
        jmp     L_CC94

L_CBB1:
        inc     $48
        jmp     L_CC94

L_CBB6:
        ldx     $48
        lda     $0800,x
        clc
        adc     #$14
        sta     $38
        lda     $0900,x
        adc     #$00
        sta     $39
        jsr     MapStageBanks
        lda     $0380
        clc
        adc     #$08
        sec
        sbc     $010D
        jsr     AbsA
        sta     $04
        lda     $0200
        clc
        adc     #$08
        sec
        sbc     $010C
        jsr     AbsA
        sta     $05
        ldx     $48
        lda     $0800,x
        sec
        sbc     #$14
        sta     $38
        lda     $0900,x
        sbc     #$00
        sta     $39
        jsr     MapStageBanks
        lda     $0380
        clc
        adc     #$08
        sec
        sbc     $010D
        jsr     AbsA
        sta     $06
        lda     $0200
        clc
        adc     #$08
        sec
        sbc     $010C
        jsr     AbsA
        sta     $07
        lda     $04
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     $04
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     $4138
        sta     $04
        lda     $05
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     $05
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     $4138
        clc
        adc     $04
        sta     $04
        lda     $06
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     $06
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     $4138
        sta     $06
        lda     $07
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     $07
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     $4138
        clc
        adc     $06
        cmp     $04
        bcc     L_CC94
        inc     $48
L_CC94:
        lda     $48
        cmp     $3F
        beq     L_CCD7
        inc     $3F
        lda     $3F
        sec
        sbc     #$02
        tax
L_CCA2:
        cpx     #$FF
        beq     L_CCC6
        cpx     $48
        bcc     L_CCC6
        lda     $0800,x
        sta     $0801,x
        lda     $0900,x
        sta     $0901,x
        lda     $0A00,x
        sta     $0A01,x
        lda     $0B00,x
        sta     $0B01,x
        dex
        jmp     L_CCA2

L_CCC6:
        lda     #$01
        sta     $47
        lda     #$05
        jsr     Sound_PlayCh2
        ldx     $48
        lda     #$00
        sta     $0B00,x
        rts

L_CCD7:
        inc     $3F
        lda     $3F
        sec
        sbc     #$02
        tax
        lda     $0800,x
        sec
        sbc     #$14
        sta     $0801,x
        lda     $0900,x
        sbc     #$00
        sta     $0901,x
        lda     $0300
        sta     $0A01,x
        lda     #$00
        sta     $0B01,x
        lda     #$F0
        sta     $0200
        lda     #$02
        sta     $47
        rts


sub_CD05:
        lda     $45
        beq     L_CD12
        cmp     #$01
        beq     L_CD2A
        cmp     #$02
        beq     L_CD12
        rts

L_CD12:
        lda     #$02
        sta     $0280
        lda     $46
        sta     $0300
        lda     $43
        clc
        adc     #$10
        sta     $0380
        lda     #$AB
        sta     $0200
        rts

L_CD2A:
        lda     $47
        bne     L_CD42
        lda     $0200
        sec
        sbc     #$03
        sta     $0200
        cmp     #$F0
        bcc     L_CD42
        lda     #$02
        sta     $45
        jsr     sub_CD43
L_CD42:
        rts


sub_CD43:
        lda     $3F
        cmp     #$06
        bcc     L_CD54
        jsr     Random
        lda     $0106
        and     #$03
        sta     $46
        rts

L_CD54:
        jsr     Random
        lda     $0106
        and     #$03
        sta     $04
        ldx     #$00
L_CD60:
        cmp     $0A00,x
        beq     L_CD6D
        inx
        cpx     $3F
        bne     L_CD60
        jmp     L_CD54

L_CD6D:
        lda     $04
        sta     $46
        rts


sub_CD72:
        lda     $32
        and     #$01
        beq     L_CD91
        lda     $44
        bne     L_CD82
        lda     $43
        cmp     #$E0
        bcs     L_CD91
L_CD82:
        lda     $43
        clc
        adc     #$02
        sta     $43
        lda     $44
        adc     #$00
        and     #$01
        sta     $44
L_CD91:
        lda     $32
        and     #$02
        beq     L_CDAC
        lda     $43
        cmp     #$04
        bcc     L_CDAC
        lda     $43
        sec
        sbc     #$02
        sta     $43
        lda     $44
        sbc     #$00
        and     #$01
        sta     $44
L_CDAC:
        lda     $3D
        cmp     #$01
        beq     L_CDD5
        lda     $45
        bne     L_CDC5
        lda     $32
        and     #$C0
        beq     L_CDC5
        lda     #$01
        sta     $45
        lda     #$04
        jsr     Sound_PlayCh2
L_CDC5:
        lda     $45
        cmp     #$02
        bne     L_CDD5
        lda     $32
        and     #$C0
        bne     L_CDD5
        lda     #$00
        sta     $45
L_CDD5:
        lda     #$9A
        sta     $25
        lda     #$CF
        sta     $26
        lda     #$00
        sta     $24
        lda     #$10
        sta     $2E
        lda     #$10
        sta     $2F
        lda     #$B0
        sta     $29
        lda     #$00
        sta     $2A
        lda     $43
        sta     $27
        lda     $44
        sta     $28
        ldx     #$01
        jsr     sub_CFF9
        lda     $46
        sta     $0301
        sta     $0302
        sta     $0303
        rts


sub_CE0A:
        lda     $47
        cmp     #$0F
        beq     L_CE11
        rts

L_CE11:
        lda     $484D
        and     #$04
        bne     L_CE1D
        lda     #$08
        jsr     Sound_PlayCh2
L_CE1D:
        lda     $3F
        sec
        sbc     #$01
        tax
L_CE23:
        lda     $0800,x
        clc
        adc     #$04
        sta     $0800,x
        sta     $38
        lda     $0900,x
        adc     #$00
        sta     $0900,x
        sta     $39
        lda     $5E
        cmp     $39
        beq     L_CE43
        bcs     L_CE72
        jmp     L_CE49

L_CE43:
        lda     $5D
        cmp     $38
        bcs     L_CE72
L_CE49:
        lda     $0800,x
        sec
        sbc     #$04
        sta     $0800,x
        lda     $0900,x
        sbc     #$00
        sta     $0900,x
        lda     #$00
        sta     $0290,x
        lda     #$80
        sta     $0310,x
        inx
        cpx     $3F
        bne     L_CE6E
        lda     #$02
        sta     $5C
        rts

L_CE6E:
        dex
        jmp     L_CE92

L_CE72:
        jsr     MapStageBanks
        lda     #$02
        sta     $0290,x
        lda     $0A00,x
        sta     $0310,x
        lda     $010D
        sec
        sbc     #$07
        sta     $0390,x
        lda     $010C
        sec
        sbc     #$08
        sta     $0210,x
L_CE92:
        dex
        cpx     #$FF
        beq     L_CE9A
        jmp     L_CE23

L_CE9A:
        rts


sub_CE9B:
        lda     $47
        cmp     #$00
        beq     L_CEA2
        rts

L_CEA2:
        inc     $3A
        lda     $3A
        cmp     $3D
        beq     L_CEAB
        rts

L_CEAB:
        lda     #$00
        sta     $3A
        inc     $3C
        lda     $3F
        sec
        sbc     #$01
        tax
L_CEB7:
        lda     $0B00,x
        cmp     #$FF
        beq     L_CF09
        lda     $0800,x
        clc
        adc     #$02
        sta     $0800,x
        sta     $38
        lda     $0900,x
        adc     #$00
        sta     $0900,x
        sta     $39
        lda     $5E
        cmp     $39
        beq     L_CEDE
        bcs     L_CEE9
        jmp     L_CEE4

L_CEDE:
        lda     $5D
        cmp     $38
        bcs     L_CEE9
L_CEE4:
        lda     #$0F
        sta     $47
        rts

L_CEE9:
        jsr     MapStageBanks
        lda     #$02
        sta     $0290,x
        lda     $0A00,x
        sta     $0310,x
        lda     $010D
        sec
        sbc     #$07
        sta     $0390,x
        lda     $010C
        sec
        sbc     #$08
        sta     $0210,x
L_CF09:
        dex
        cpx     #$FF
        bne     L_CEB7
        lda     $3C
        cmp     #$0B
        bcc     L_CF54
        lda     $0107
        clc
        adc     #$20
        sta     $04
        lda     $3E
        cmp     $04
        bcs     L_CF54
        inc     $3E
        inc     $3F
        lda     $3F
        sec
        sbc     #$01
        tax
        lda     #$00
        sta     $0800,x
        sta     $0900,x
        sta     $3C
        jsr     Random
        lda     $0106
        and     #$03
        sta     $0A00,x
        lda     #$00
        sta     $0B00,x
        lda     $3F
        cmp     #$10
        bcc     L_CF54
        lda     $3D
        cmp     #$08
        bcs     L_CF54
        inc     $3D
L_CF54:
        rts


MapStageBanks:
        lda     $37
        asl     a
        tay
        lda     StageBankTable,y
        sta     VT_PRG8000
        clc
        adc     #$01
        sta     VT_PRGA000
        lda     D_CF82,y
        clc
        adc     $38
        sta     $0C
        lda     D_CF82+1,y
        adc     $39
        sta     $0D
        ldy     #$00
        lda     ($0C),y
        sta     $010C,y
        iny
        lda     ($0C),y
        sta     $010C,y
        rts

D_CF82:
        .byte   $F8,$93,$38,$9A,$2A,$82,$76,$89
StageBankTable:
        .byte   $1F,$00,$1F,$00,$20,$00,$20,$00
StagePtrTable:
        .byte   $20,$06,$CC,$07,$2C,$07,$20,$08,$05,$00,$06,$00,$07,$00,$FF,$FF


ReadJoypad:
        ldx     #$00
        inx
        stx     JOY1
        dex
        stx     JOY1
        ldx     #$08
L_CFAE:
        lda     JOY1
        lsr     a
        rol     $32
        lsr     a
        rol     $0A
        lda     JOY2_FRAME
        lsr     a
        rol     $34
        lsr     a
        rol     $0B
        dex
        bne     L_CFAE
        lda     $0A
        ora     $32
        sta     $32
        lda     $0B
        ora     $34
        sta     $34
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_JoypadEdges:
        lda     $32
        pha
        lda     $32
        and     $33
        sta     $33
        lda     $32
        eor     $33
        sta     $32
        pla
        and     #$FF
        sta     $33
        lda     $34
        pha
        lda     $34
        and     $35
        sta     $35
        lda     $34
        eor     $35
        sta     $34
        pla
        and     #$FF
        sta     $35
        rts

; ---- end of unused code ----


sub_CFF9:
        lda     $1D
        and     #$04
        bne     L_D06E
        lda     $27
        sta     $2B
L_D003:
        ldy     #$00
        lda     ($25),y
        cmp     #$FD
        beq     L_D02C
        cmp     #$FE
        beq     L_D043
        cmp     #$FF
        beq     L_D05E
        clc
        adc     $30
        sta     $0201,x
        lda     $2D
        sta     $0202,x
        lda     $29
        sta     $0200,x
        lda     $27
        sta     $0203,x
        inx
        inx
        inx
        inx
L_D02C:
        lda     $25
        clc
        adc     #$01
        sta     $25
        lda     $26
        adc     #$00
        sta     $26
        lda     $27
        clc
        adc     $2E
        sta     $27
        jmp     L_D003

L_D043:
        lda     $25
        clc
        adc     #$01
        sta     $25
        lda     $26
        adc     #$00
        sta     $26
        lda     $29
        clc
        adc     $2F
        sta     $29
        lda     $2B
        sta     $27
        jmp     L_D003

L_D05E:
        cpx     $31
        bcs     L_D06D
        lda     #$F0
        sta     $0200,x
        inx
        inx
        inx
        inx
        bne     L_D05E
L_D06D:
        rts

L_D06E:
        lda     $27
        sta     $2B
        lda     $28
        sta     $2C
L_D076:
        cpx     #$80
        bcc     L_D07B
        rts

L_D07B:
        ldy     #$01
        lda     ($25),y
        cmp     #$FD
        beq     L_D0C4
        cmp     #$FE
        beq     L_D0E3
        cmp     #$FF
        beq     L_D10A
        ldy     #$00
        lda     ($25),y
        asl     a
        sta     $0280,x
        iny
        lda     ($25),y
        and     #$03
        rol     a
        asl     a
        asl     a
        sta     $04
        lda     ($25),y
        and     #$30
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $2D
        lda     $2A
        asl     a
        ora     $28
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $04
        ora     $2D
        sta     $0300,x
        lda     $29
        sta     $0200,x
        lda     $27
        sta     $0380,x
        inx
L_D0C4:
        lda     $25
        clc
        adc     #$02
        sta     $25
        lda     $26
        adc     #$00
        sta     $26
        lda     $27
        clc
        adc     $2E
        sta     $27
        lda     $28
        adc     #$00
        and     #$01
        sta     $28
        jmp     L_D076

L_D0E3:
        lda     $25
        clc
        adc     #$02
        sta     $25
        lda     $26
        adc     #$00
        sta     $26
        lda     $29
        clc
        adc     $2F
        sta     $29
        lda     $2A
        adc     #$00
        and     #$01
        sta     $2A
        lda     $2B
        sta     $27
        lda     $2C
        sta     $28
        jmp     L_D076

L_D10A:
        cpx     $31
        bcs     L_D117
        lda     #$F0
        sta     $0200,x
        inx
        jmp     L_D10A

L_D117:
        rts


sub_D118:
        lda     $17
        asl     a
        tax
        lda     D_D42A,x
        sta     VT_2022
        lda     D_D42A+1,x
        sta     VT_2023
        lda     #$00
        sta     VT_DMA_CTRL
        sta     OAMADDR_HI
        sta     OAMADDR
        lda     #$00
        sta     VT_DMA_MID
        ldx     #$02
        stx     OAMDMA
        lda     $1E
        and     #$01
        beq     L_D147
        inx
        stx     OAMDMA
L_D147:
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_SetupSplitIRQ:
        sta     VT_TIMER_IRQOFF
        lda     $19
        beq     L_D182
        lda     #$00
        sta     $18
        lda     $15
        asl     a
        tax
        lda     D_D3FE,x
        sta     VT_2020
        lda     D_D3FE+1,x
        sta     VT_2021
        lda     D_D3A7,x
        sta     $1A
        lda     D_D3A7+1,x
        sta     $1B
        ldy     #$00
        lda     ($1A),y
        sta     VT_TIMER_LO
        sta     VT_TIMER_LOAD
        sta     VT_TIMER_IRQON
        lda     #$00
        sta     PPUADDR
        sta     PPUADDR
L_D182:
        rts

; ---- end of unused code ----


WriteScroll:
        lda     $21
        sta     PPUSCROLL
        lda     $22
        sta     PPUSCROLL
        rts


IRQ_Split:
        lda     $18
        cmp     $19
        beq     L_D1BF
        inc     $18
        lda     $15
        asl     a
        tax
        lda     $18
        asl     a
        asl     a
        asl     a
        clc
        adc     D_D3FE,x
        sta     VT_2020
        lda     D_D3FE+1,x
        sta     VT_2021
        lda     $18
        cmp     $19
        beq     L_D1BF
        ldy     $18
        lda     ($1A),y
        sta     VT_TIMER_LO
        sta     VT_TIMER_LOAD
        sta     VT_TIMER_IRQON
L_D1BF:
        rts


SetVideoMode:
        lda     $15
        asl     a
        asl     a
        tax
        lda     VideoModeTable,x
        sta     $1C
        sta     VT369_HIRES
        lda     VideoModeTable+1,x
        sta     $1D
        sta     VT369_ENHANCED
        lda     VideoModeTable+2,x
        sta     $1E
        sta     VT369_SPRMODE
        lda     VideoModeTable+3,x
        sta     $1F
        sta     VT_PPU_MODE
        lda     $15
        asl     a
        tax
        lda     D_D3FE,x
        sta     VT_2020
        lda     D_D3FE+1,x
        sta     VT_2021
        jsr     DMA_LoadPalette
        jsr     DMA_LoadNametable
        rts


DMA_LoadNametable:
        lda     #$01
        sta     VT_DMA_CTRL
        lda     $16
        asl     a
        asl     a
        ora     #$20
        sta     PPUADDR
        lda     #$00
        sta     PPUADDR
        lda     $15
        asl     a
        tax
        lda     D_D416,x
        sta     VT_PRG8000
        clc
        adc     #$01
        sta     VT_PRGA000
        lda     D_D41E,x
        sta     VT_DMA_MID
        lda     D_D41E+1,x
        tax
        stx     OAMDMA
        inx
        stx     OAMDMA
        inx
        stx     OAMDMA
        inx
        stx     OAMDMA
        rts


DMA_LoadPalette:
        lda     #$01
        sta     VT_DMA_CTRL
        lda     #$3C
        sta     PPUADDR
        lda     #$00
        sta     PPUADDR
        lda     $15
        asl     a
        tax
        lda     D_D406,x
        sta     VT_PRG8000
        clc
        adc     #$01
        sta     VT_PRGA000
        lda     D_D40E,x
        sta     VT_DMA_MID
        lda     D_D40E+1,x
        tax
        stx     OAMDMA
        inx
        stx     OAMDMA
        rts


DMA_LoadPalette2:
        lda     #$01
        sta     VT_DMA_CTRL
        lda     #$3E
        sta     PPUADDR
        lda     #$00
        sta     PPUADDR
        lda     D_D426,x
        sta     VT_PRG8000
        clc
        adc     #$01
        sta     VT_PRGA000
        lda     D_D426+2,x
        sta     VT_DMA_MID
        lda     D_D426+3,x
        tax
        stx     OAMDMA
        inx
        stx     OAMDMA
        rts


ClearRAM:
        ldx     #$00
        txa
L_D29A:
        sta     $00,x
        sta     $0400,x
        sta     $0500,x
        sta     $0600,x
        sta     $0700,x
        sta     $0800,x
        sta     $0900,x
        sta     $0A00,x
        sta     $0B00,x
        sta     $0C00,x
        sta     $0D00,x
        sta     $0E00,x
        inx
        bne     L_D29A
        rts


ClearRAM3000AndOAM:
        ldx     #$00
        txa
L_D2C4:
        sta     $3000,x
        sta     $3100,x
        sta     $3200,x
        sta     $3300,x
        sta     $3400,x
        sta     $3500,x
        sta     $3600,x
        sta     $3700,x
        sta     $3800,x
        sta     $3900,x
        sta     $3A00,x
        sta     $3B00,x
        sta     $3C00,x
        sta     $3D00,x
        sta     $3E00,x
        sta     $3F00,x
        inx
        bne     L_D2C4
        lda     #$00
        sta     OAMADDR_HI
        sta     OAMADDR
        lda     #$F0
L_D301:
        sta     OAMDATA
        sta     OAMDATA
        sta     OAMDATA
        sta     OAMDATA
        inx
        cpx     #$80
        bcc     L_D301
        rts


ClearShadowOAM:
        ldx     #$00
L_D315:
        lda     #$F0
        sta     $0200,x
        sta     $0280,x
        sta     $0300,x
        sta     $0380,x
        inx
        cpx     #$80
        bcc     L_D315
        rts


WritePPUShadowRegs:
        lda     $20
        sta     PPUMASK
        lda     $1C
        sta     VT369_HIRES
        lda     $1D
        sta     VT369_ENHANCED
        lda     $1E
        sta     VT369_SPRMODE
        lda     $1F
        sta     VT_PPU_MODE
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

; UNUSED, and would not work: polls PPUCTRL ($2000) instead of PPUSTATUS.
unused_WaitVBlankBroken:
        lda     PPUCTRL
        bmi     unused_WaitVBlankBroken
L_D348:
        lda     PPUCTRL
        bpl     L_D348
        rts


; UNUSED: waits until the NMI frame counter $14 changes.
unused_WaitFrame:
        lda     $14
L_D350:
        cmp     $14
        beq     L_D350
        rts

; ---- end of unused code ----


; 8-bit LFSR-style random number generator; state in $0106
; (stack page, kept across soft resets; seeded with $5A if zero).
Random:
        lda     $0106
        asl     a
        asl     a
        eor     $0106
        asl     a
        eor     $0106
        asl     a
        eor     $0106
        asl     a
        asl     a
        asl     a
        asl     a
        eor     $0106
        asl     a
        rol     $0106
        rts


SetNMIHandler:
        sta     $0100
        asl     a
        clc
        adc     $0100
        tax
        ldy     #$00
L_D37C:
        lda     InterruptJumpTable,x
        sta     $0100,y
        inx
        iny
        cpy     #$03
        bcc     L_D37C
        rts


SetIRQHandler:
        sta     $0103
        asl     a
        clc
        adc     $0103
        tax
        ldy     #$00
L_D394:
        lda     InterruptJumpTable+3,x
        sta     $0103,y
        inx
        iny
        cpy     #$03
        bcc     L_D394
        rts

; JMP stubs copied to RAM by SetNMIHandler / SetIRQHandler.  Index n uses
; InterruptJumpTable+3n (NMI) and InterruptJumpTable+3+3n (IRQ); the game
; only ever uses index 0.
InterruptJumpTable:
        .byte   $4C,$00,$C5,$4C,$48,$C5
D_D3A7:
        .byte   $C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3
        .byte   $C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$8F
VideoModeTable:
        .byte   $12,$0F,$0B,$80,$12,$0F,$0B,$80,$12,$0F,$0B,$80,$12,$0F,$0B,$80
        .byte   $12,$0F,$0B,$80,$12,$0F,$0B,$80,$12,$0F,$0B,$80,$12,$0F,$0B,$80
        .byte   $12,$0F,$0B,$80,$12,$0F,$0B,$80,$12,$0F,$0B,$80,$12,$0F,$0B,$80
        .byte   $12,$0F,$0B,$80,$12,$0F,$0B,$80,$12,$0F,$0B,$80
D_D3FE:
        .byte   $01,$00,$08,$00,$10,$00,$17,$00
D_D406:
        .byte   $1F,$00,$1F,$00,$1F,$00,$1F,$00
D_D40E:
        .byte   $80,$80,$60,$85,$3C,$8A,$18,$8F
D_D416:
        .byte   $1F,$00,$1F,$00,$1F,$00,$1F,$00
D_D41E:
        .byte   $60,$81,$3C,$86,$18,$8B,$F8,$8F
D_D426:
        .byte   $1F,$00,$00,$80
D_D42A:
        .byte   $00,$00,$F4,$04,$F4,$04,$A0,$02,$F4,$04,$60,$1F,$F4,$04
; Sound CPU program, PLAIN 6502 (the sound CPU does not decrypt opcodes).
; Sound_UploadDriver copies:
;   SndCPU_BootStub ($A0 bytes from here) -> shared RAM $4F60 = sound CPU $1F60
;   SndCPU_Program  ($400 bytes)          -> $4900-$4CFF   = sound CPU $1900
;   D_D42A+2 (12 bytes)                   -> $4FF4-$4FFF   = sound CPU vectors
; (reset = $1F60, IRQ = $02A0).  The boot stub copies $1900-$1CFF to $0200
; and jumps to $04F6.  Still to be disassembled (in a _NOCRYPT segment).
SndCPU_BootStub:
        .byte   $A2,$00,$BD,$00,$19,$9D,$00,$02,$BD,$00,$1A,$9D,$00,$03,$BD,$00
        .byte   $1B,$9D,$00,$04,$BD,$00,$1C,$9D,$00,$05,$E8,$D0,$E5,$4C,$F6,$04
SndCPU_Program:
        .byte   $AD,$30,$18,$85,$80,$18,$62,$30,$18,$8E,$30,$18,$AD,$31,$18,$85
        .byte   $81,$69,$00,$8D,$31,$18,$AD,$32,$18,$5A,$69,$00,$8D,$32,$18,$A0
        .byte   $00,$A7,$80,$AA,$C8,$A7,$80,$60,$AD,$34,$18,$85,$80,$18,$62,$34
        .byte   $18,$8E,$34,$18,$AD,$35,$18,$85,$81,$69,$00,$8D,$35,$18,$AD,$36
        .byte   $18,$5A,$69,$00,$8D,$36,$18,$A0,$00,$A7,$80,$AA,$C8,$A7,$80,$60
        .byte   $AD,$38,$18,$85,$80,$18,$62,$38,$18,$8E,$38,$18,$AD,$39,$18,$85
        .byte   $81,$69,$00,$8D,$39,$18,$AD,$3A,$18,$5A,$69,$00,$8D,$3A,$18,$A0
        .byte   $00,$A7,$80,$AA,$C8,$A7,$80,$60,$AD,$3C,$18,$85,$80,$18,$62,$3C
        .byte   $18,$8E,$3C,$18,$AD,$3D,$18,$85,$81,$69,$00,$8D,$3D,$18,$AD,$3E
        .byte   $18,$5A,$69,$00,$8D,$3E,$18,$A0,$00,$A7,$80,$AA,$C8,$A7,$80,$60
        .byte   $48,$C2,$D2,$7A,$48,$AD,$4C,$18,$8D,$46,$18,$4D,$44,$18,$2D,$46
        .byte   $18,$0D,$4D,$18,$8D,$4D,$18,$AC,$46,$18,$8C,$44,$18,$8D,$46,$18
        .byte   $A9,$98,$8D,$00,$24,$4E,$46,$18,$90,$5D,$AD,$4E,$18,$29,$01,$D0
        .byte   $10,$AD,$05,$18,$C9,$30,$D0,$1D,$A2,$02,$20,$00,$02,$E0,$FF,$D0
        .byte   $0B,$A9,$0E,$2D,$4D,$18,$8D,$4D,$18,$4C,$27,$03,$8E,$00,$18,$8D
        .byte   $01,$18,$4C,$01,$03,$29,$01,$D0,$08,$A2,$01,$20,$00,$02,$8E,$01
D_D558:
        .byte   $18,$A9,$00,$8D,$01,$24,$AD,$04,$24,$D0,$FB,$AD,$F7,$18,$D0,$0F
        .byte   $AD,$02,$24,$8D,$21,$18,$AD,$03,$24,$8D,$20,$18,$4C,$27,$03,$A9
        .byte   $00,$8D,$21,$18,$8D,$20,$18,$4E,$46,$18,$90,$5D,$AD,$4E,$18,$29
        .byte   $02,$D0,$10,$AD,$0D,$18,$C9,$30,$D0,$1D,$A2,$02,$20,$28,$02,$E0
        .byte   $FF,$D0,$0B,$A9,$0D,$2D,$4D,$18,$8D,$4D,$18,$4C,$89,$03,$8E,$08
        .byte   $18,$8D,$09,$18,$4C,$63,$03,$29,$01,$D0,$08,$A2,$01,$20,$28,$02
        .byte   $8E,$09,$18,$A9,$08,$8D,$01,$24,$AD,$04,$24,$D0,$FB,$AD,$F8,$18
        .byte   $D0,$0F,$AD,$02,$24,$8D,$23,$18,$AD,$03,$24,$8D,$22,$18,$4C,$89
        .byte   $03,$A9,$00,$8D,$23,$18,$8D,$22,$18,$4E,$46,$18,$90,$5D,$AD,$4E
        .byte   $18,$29,$04,$D0,$10,$AD,$15,$18,$C9,$30,$D0,$1D,$A2,$02,$20,$50
        .byte   $02,$E0,$FF,$D0,$0B,$A9,$0B,$2D,$4D,$18,$8D,$4D,$18,$4C,$EB,$03
        .byte   $8E,$10,$18,$8D,$11,$18,$4C,$C5,$03,$29,$01,$D0,$08,$A2,$01,$20
        .byte   $50,$02,$8E,$11,$18,$A9,$10,$8D,$01,$24,$AD,$04,$24,$D0,$FB,$AD
        .byte   $F9,$18,$D0,$0F,$AD,$02,$24,$8D,$25,$18,$AD,$03,$24,$8D,$24,$18
        .byte   $4C,$EB,$03,$A9,$00,$8D,$25,$18,$8D,$24,$18,$4E,$46,$18,$90,$5D
        .byte   $AD,$4E,$18,$29,$08,$D0,$10,$AD,$1D,$18,$C9,$30,$D0,$1D,$A2,$02
D_D658:
        .byte   $20,$78,$02,$E0,$FF,$D0,$0B,$A9,$07,$2D,$4D,$18,$8D,$4D,$18,$4C
        .byte   $4D,$04,$8E,$18,$18,$8D,$19,$18,$4C,$27,$04,$29,$01,$D0,$08,$A2
        .byte   $01,$20,$78,$02,$8E,$19,$18,$A9,$18,$8D,$01,$24,$AD,$04,$24,$D0
        .byte   $FB,$AD,$FA,$18,$D0,$0F,$AD,$02,$24,$8D,$27,$18,$AD,$03,$24,$8D
        .byte   $26,$18,$4C,$4D,$04,$A9,$00,$8D,$27,$18,$8D,$26,$18,$A9,$00,$8D
        .byte   $37,$18,$A9,$20,$85,$80,$A9,$18,$85,$81,$A0,$00,$C8,$B1,$80,$49
        .byte   $80,$18,$6D,$41,$18,$8D,$41,$18,$C8,$90,$03,$EE,$40,$18,$C0,$08
        .byte   $D0,$EA,$4E,$40,$18,$6E,$41,$18,$6E,$42,$18,$4E,$40,$18,$6E,$41
        .byte   $18,$6E,$42,$18,$AD,$41,$18,$49,$80,$8D,$41,$18,$AD,$FB,$18,$D0
        .byte   $3C,$AD,$41,$18,$10,$17,$0E,$42,$18,$2E,$41,$18,$10,$08,$0E,$42
        .byte   $18,$2E,$41,$18,$30,$1E,$A9,$80,$A2,$00,$4C,$CA,$04,$0E,$42,$18
        .byte   $2E,$41,$18,$30,$08,$0E,$42,$18,$2E,$41,$18,$10,$07,$A9,$7F,$A2
        .byte   $FF,$4C,$CA,$04,$AD,$41,$18,$AE,$42,$18,$4C,$D1,$04,$A9,$00,$A2
        .byte   $00,$8D,$00,$28,$8E,$01,$28,$8D,$02,$28,$8E,$03,$28,$A9,$00,$8D
        .byte   $40,$18,$8D,$41,$18,$8D,$42,$18,$8D,$03,$21,$EE,$F6,$18,$68,$5A
        .byte   $3C,$34,$68,$40,$EA,$40,$A9,$00,$A2,$00,$95,$00,$9D,$00,$19,$9D
D_D758:
        .byte   $00,$1A,$9D,$00,$1B,$9D,$00,$1C,$E8,$D0,$EF,$A9,$00,$8D,$FC,$18
        .byte   $8D,$FD,$18,$8D,$FE,$18,$8D,$FF,$18,$8D,$F7,$18,$8D,$F8,$18,$8D
        .byte   $F9,$18,$8D,$FA,$18,$8D,$FB,$18,$8D,$04,$22,$8D,$07,$22,$8D,$20
        .byte   $18,$8D,$21,$18,$8D,$22,$18,$8D,$23,$18,$8D,$24,$18,$8D,$25,$18
        .byte   $8D,$43,$18,$8D,$26,$18,$8D,$44,$18,$8D,$27,$18,$A9,$18,$8D,$05
        .byte   $22,$A9,$00,$8D,$00,$28,$8D,$01,$28,$8D,$02,$28,$8D,$03,$28,$AD
        .byte   $3B,$18,$8D,$00,$21,$AD,$3F,$18,$8D,$01,$21,$8D,$03,$21,$A9,$03
        .byte   $8D,$02,$21,$58,$A2,$00,$AD,$F6,$18,$EA,$CD,$F6,$18,$F0,$FA,$A2
        .byte   $00,$BD,$FC,$18,$29,$01,$D0,$08,$E8,$E0,$04,$90,$F4,$4C,$C2,$05
        .byte   $AD,$4D,$18,$3D,$28,$18,$D0,$F0,$8A,$0A,$0A,$A8,$B9,$60,$18,$99
        .byte   $30,$18,$B9,$61,$18,$99,$31,$18,$B9,$62,$18,$99,$32,$18,$98,$0A
        .byte   $A8,$A9,$30,$99,$05,$48,$AD,$4D,$18,$1D,$28,$18,$8D,$4D,$18,$4C
        .byte   $88,$05,$4C,$76,$05

; $D81D-$DFFF: zero fill (unused space)
        .res    $07E3, $00
