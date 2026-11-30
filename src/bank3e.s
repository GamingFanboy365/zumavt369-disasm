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
        sta     LCDTmp0
        and     #$1F
        sta     VT_GPIO_414F
        lda     LCDTmp0
        and     #$E0
        lsr     a
        lsr     a
        lsr     a
        sta     LCDTmp1
        lda     VT_41E6
        and     #$E3
        ora     LCDTmp1
        sta     VT_41E6
        rts


LCD_SetBusHigh:
        sta     LCDTmp0
        and     #$07
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        sta     LCDTmp1
        lda     VT_41E6
        and     #$1F
        ora     LCDTmp1
        sta     VT_41E6
        lda     LCDTmp0
        and     #$78
        lsr     a
        lsr     a
        lsr     a
        sta     VT_41EA
        lda     LCDTmp0
        and     #$80
        lsr     a
        lsr     a
        lsr     a
        sta     LCDTmp1
        lda     VT_GPIO_4146
        and     #$EF
        ora     LCDTmp1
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

LCD_PPURegTable:                        ; values for VT_LCD_2040-VT_LCD_2049
        .byte   $40,$A0,$00,$78,$FF,$69,$0A,$69,$26,$00


LCD_SetupPPURegs:
        lda     LCD_PPURegTable
        sta     VT_LCD_2040
        lda     LCD_PPURegTable+1
        sta     VT_LCD_2041
        lda     LCD_PPURegTable+2
        sta     VT_LCD_2042
        lda     LCD_PPURegTable+3
        sta     VT_LCD_2043
        lda     LCD_PPURegTable+4
        sta     VT_LCD_2044
        lda     LCD_PPURegTable+5
        sta     VT_LCD_2045
        lda     LCD_PPURegTable+6
        sta     VT_LCD_2046
        lda     LCD_PPURegTable+7
        sta     VT_LCD_2047
        lda     LCD_PPURegTable+8
        sta     VT_LCD_2048
        lda     LCD_PPURegTable+9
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
        lda     LCDReadyFlag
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
        jmp     ColdStart

ColdStart:
        lda     #$00
        jsr     SetNMIHandler
        lda     #$00
        jsr     SetIRQHandler
        jsr     ClearRAM
        jsr     ClearRAM3000AndOAM
        lda     RandomSeed
        bne     L_C441
        lda     #$5A
        sta     RandomSeed
L_C441:
        lda     #$00
        sta     Level
        lda     #$00
        sta     Score
        sta     Score+1
        sta     Score+2
        sta     Score+3
StartLevel:
        jsr     ClearRAM
        sei
        lda     #$00
        sta     PPUCTRL
        sta     PPUMASK
        jsr     ClearShadowOAM
        lda     Level
        and     #$03
        sta     StageLayout
        sta     ScreenIndex
        lda     #$00
        sta     NametableSelect
        sta     IRQSplitTotal
        jsr     SetVideoMode
        lda     #$00
        asl     a
        tax
        jsr     DMA_LoadPalette2
        ldx     #$00
        lda     #$FF
L_C480:
        sta     BallFlag,x
        inx
        bne     L_C480
        lda     #$01
        sta     StepDelay
        lda     #$00
        sta     BallPosLo
        sta     BallPosHi
        sta     BallFlag
        jsr     Random
        lda     RandomSeed
        and     #$03
        sta     BallColor
        lda     #$01
        sta     BallCount
        lda     StageLayout
        asl     a
        tax
        lda     PathEndTable,x
        sta     PathEnd
        lda     PathEndTable+1,x
        sta     PathEnd+1
        lda     #$70
        sta     ShooterX
        lda     #$07
        sta     LeftoverA
        lda     #$0A
        sta     LeftoverB
        lda     #$00
        sta     MainRequest
        lda     #GS_INTRO
        sta     GameState
        lda     #$01
        jsr     Sound_PlayCh0
        lda     #$02
        jsr     Sound_PlayCh1
        lda     #$A8
        sta     PPUCTRL
        lda     #$1E
        sta     Shadow_PPUMASK
; Main loop: everything else happens in the NMI.  MainRequest 1 = level
; cleared -> StartLevel; 2 = game over -> jingle, wait 128 frames, ColdStart.
MainLoop:
        lda     MainRequest
        cmp     #$01
        beq     MainLoop_NextLevel
        cmp     #$02
        beq     MainLoop_GameOver
        jmp     MainLoop

MainLoop_NextLevel:
        jmp     StartLevel

MainLoop_GameOver:
        lda     #$00
        jsr     Sound_PlayCh0
        lda     #$07
        jsr     Sound_PlayCh1
        lda     #$00
        sta     FrameCounter
L_C4F7:
        lda     FrameCounter
        cmp     #$80
        bcc     L_C4F7
        jmp     ColdStart


; NMI handler (reached via NMI_Trampoline = JMP NMI).  The whole game runs
; here: every routine below is called every frame and returns at once unless
; GameState (or ShotState) says it is its turn.  The main loop (MainLoop)
; only waits for MainRequest.
;
; Game states (GameState, see GS_* in ram.inc):
;   GS_INTRO     State_Intro           blinking "level N" banner, 128 frames
;   GS_PLAY      State_Play_MoveChain  chain rolls forward, new balls enter
;                State_Play_CheckHit   shot ball vs chain collision
;   GS_INSERT    State_Insert          shot ball slides into the chain
;   GS_FINDMATCH State_FindMatch       find same-coloured run around BallIndex
;   GS_POP1..3   State_Pop             pop animation (needs a run of 3+)
;   GS_REMOVE    State_Remove          remove the run, add score, level clear?
;   GS_CLOSEGAP  State_CloseGap        front part rolls back; may chain-react
;   GS_LOSE      State_Lose            chain reached the hole: everything rolls in
NMI:
        pha
        txa
        pha
        tya
        pha
        cli
        inc     FrameCounter
        jsr     WritePPUShadowRegs
        jsr     UploadOAM
        jsr     WriteScroll
        jsr     DrawHUD
        jsr     State_CloseGap
        jsr     State_Remove
        jsr     State_Pop
        jsr     State_FindMatch
        jsr     State_Insert
        jsr     State_Play_MoveChain
        jsr     State_Lose
        jsr     State_Play_CheckHit
        jsr     UpdateShooter
        jsr     UpdateShotBall
        jsr     State_Intro
        jsr     DrawPathHole
        jsr     DrawGameOver_Dead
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


; DEAD CODE: draws a "GAME OVER" banner (metasprite tiles $1A-$1F at
; X=$58, Y=$AC, like the level banner in State_Intro), but it never appears.
; The check reads the constant ROM byte at MainLoop_GameOver (an opcode, $A9)
; instead of MainRequest, so CMP #$02 never matches.  Patching the operand
; makes the banner appear (letters overlap at the 8-pixel spacing used).
; See docs/unused.md.
DrawGameOver_Dead:
        lda     MainLoop_GameOver
        cmp     #$02
        beq     L_C561
        rts

L_C561:
        lda     #$23
        sta     MSpr_Ptr
        lda     #$C7
        sta     MSpr_Ptr+1
        lda     #$58
        sta     MSpr_X
        lda     #$AC
        sta     MSpr_Y
        lda     #$00
        sta     MSpr_X+1
        sta     MSpr_Y+1
        sta     MSpr_EndSlot
        sta     MSpr_TileOfs
        lda     StageLayout
        sta     MSpr_Attr
        lda     #$08
        sta     MSpr_DX
        lda     #$10
        sta     MSpr_DY
        ldx     #$00
        jsr     DrawMetasprite
        rts


; Write the level number and score digits straight into nametable VRAM
; through the VT369 $3000-$3FFF window (two tile rows per digit).
DrawHUD:
        lda     Level
        clc
        adc     #$01
        sta     Tmp0
        ldx     #$00
L_C597:
        lda     Tmp0
        cmp     #$0A
        bcc     L_C5A6
        sec
        sbc     #$0A
        sta     Tmp0
        inx
        jmp     L_C597

L_C5A6:
        lda     HUDDigitTop,x
        sta     $3326
        lda     HUDDigitBottom,x
        sta     $3346
        ldx     Tmp0
        lda     HUDDigitTop,x
        sta     $3327
        lda     HUDDigitBottom,x
        sta     $3347
        ldx     Score+3
        lda     HUDDigitTop,x
        sta     $3338
        lda     HUDDigitBottom,x
        sta     $3358
        ldx     Score+2
        lda     HUDDigitTop,x
        sta     $3339
        lda     HUDDigitBottom,x
        sta     $3359
        ldx     Score+1
        lda     HUDDigitTop,x
        sta     $333A
        lda     HUDDigitBottom,x
        sta     $335A
        ldx     Score
        lda     HUDDigitTop,x
        sta     $333B
        lda     HUDDigitBottom,x
        sta     $335B
        rts


DrawPathHole:
        lda     #$ED
        sta     MSpr_Ptr
        lda     #$C6
        sta     MSpr_Ptr+1
        ldx     StageLayout
        lda     PathHoleX,x
        sta     MSpr_X
        lda     PathHoleY,x
        sta     MSpr_Y
        lda     #$00
        sta     MSpr_X+1
        sta     MSpr_Y+1
        sta     MSpr_EndSlot
        sta     MSpr_TileOfs
        sta     MSpr_Attr
        lda     #$10
        sta     MSpr_DX
        sta     MSpr_DY
        ldx     #$08
        jsr     DrawMetasprite
        rts


; Level intro: blinking banner + level number for 128 frames, then GS_PLAY.
State_Intro:
        lda     GameState
        cmp     #GS_INTRO
        beq     L_C630
        rts

L_C630:
        lda     #$F9
        sta     MSpr_Ptr
        lda     #$C6
        sta     MSpr_Ptr+1
        lda     #$58
        sta     MSpr_X
        lda     #$AC
        sta     MSpr_Y
        lda     #$00
        sta     MSpr_X+1
        lda     FrameCounter
        and     #$10
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     MSpr_Y+1
        sta     MSpr_EndSlot
        sta     MSpr_TileOfs
        lda     StageLayout
        sta     MSpr_Attr
        lda     #$08
        sta     MSpr_DX
        lda     #$10
        sta     MSpr_DY
        ldx     #$00
        jsr     DrawMetasprite
        lda     Level
        clc
        adc     #$01
        sta     Tmp0
        ldx     #$00
L_C66D:
        lda     Tmp0
        cmp     #$0A
        bcc     L_C67C
        sec
        sbc     #$0A
        sta     Tmp0
        inx
        jmp     L_C66D

L_C67C:
        txa
        asl     a
        tax
        lda     IntroDigitTiles,x
        asl     a
        sta     OAM_Tile+4
        lda     Tmp0
        asl     a
        tax
        lda     IntroDigitTiles,x
        asl     a
        sta     OAM_Tile+5
        inc     IntroTimer
        lda     IntroTimer
        cmp     #$80
        bcc     L_C6BE
        lda     #$00
        sta     IntroTimer
        sta     GameState
        lda     #$F0
        sta     OAM_Y
        sta     OAM_Y+1
        sta     OAM_Y+2
        sta     OAM_Y+3
        sta     OAM_Y+4
        sta     OAM_Y+5
        sta     OAM_Y+6
        sta     OAM_Y+7
        lda     #$03
        jsr     Sound_PlayCh2
L_C6BE:
        rts

        .byte   $01,$02,$03,$04,$05,$06,$07,$08,$09,$14,$15,$16,$17,$18,$19,$1A
        .byte   $1B,$1C
HUDDigitTop:
        .byte   $0A,$0B,$0C,$0D,$0E,$0F,$10,$11,$12,$13
HUDDigitBottom:
        .byte   $1D,$1E,$1F,$20,$21,$22,$23,$24,$25,$26
PathHoleX:
        .byte   $E5,$E5,$E5,$E5
PathHoleY:
        .byte   $84,$84,$87,$48,$08,$00,$09,$00,$FE,$FE,$0A,$10,$0B,$00,$FF,$FF
        .byte   $0C,$00,$FD,$FD,$0D,$00,$FD,$FD,$0E,$00,$FD,$FD,$0F,$00,$FD,$FD
        .byte   $10,$00,$10,$00,$FF,$FF
IntroDigitTiles:
        .byte   $10,$00,$11,$00,$12,$00,$13,$00,$14,$00,$15,$00,$16,$00,$17,$00
        .byte   $18,$00,$19,$00,$1A,$00,$1B,$00,$1C,$00,$1D,$00,$1E,$00,$1F,$00
        .byte   $FF,$FF


; Mark the run of balls with the same colour as BallIndex ($FE in
; BallFlag), set MatchStart/MatchEnd, go to GS_POP1.
State_FindMatch:
        lda     GameState
        cmp     #GS_FINDMATCH
        beq     L_C738
        rts

L_C738:
        ldx     BallIndex
        lda     BallColor,x
        sta     Tmp0
L_C73F:
        dex
        lda     BallColor,x
        cmp     Tmp0
        bne     L_C750
        lda     #$FE
        sta     BallFlag,x
        cpx     #$FF
        bne     L_C73F
L_C750:
        inx
        stx     MatchStart
        ldx     BallIndex
L_C755:
        lda     BallColor,x
        cmp     Tmp0
        bne     L_C766
        lda     #$FE
        sta     BallFlag,x
        inx
        cpx     BallCount
        bne     L_C755
L_C766:
        stx     MatchEnd
        lda     Tmp0
        sta     MatchColor
        lda     #GS_POP1
        sta     GameState
        rts


; Pop animation, states GS_POP1-GS_POP3, 4 frames each.  Odd: "LDA BallCount /
; BCS" tests the carry left by the CMP above (always set here), not the
; ball count, so the branch is always taken.
State_Pop:
        lda     GameState
        cmp     #GS_POP1
        beq     L_C780
        cmp     #GS_POP2
        beq     L_C780
        cmp     #GS_POP3
        beq     L_C780
        rts

L_C780:
        lda     BallCount
        bcs     L_C787
        jmp     L_C7E6

L_C787:
        lda     MatchEnd
        sec
        sbc     MatchStart
        cmp     #$03
        bcs     L_C793
        jmp     L_C7E6

L_C793:
        lda     MatchStart
        sec
        sbc     #$01
        sta     Tmp0
        ldx     MatchEnd
        dex
L_C79D:
        lda     BallFlag,x
        cmp     #$FF
        beq     L_C7D2
        lda     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        sta     PathPos+1
        jsr     GetPathXY
        lda     GameState
        sec
        sbc     #$01
        asl     a
        sta     BallSprTile,x
        lda     BallColor,x
        sta     BallSprAttr,x
        lda     PathX
        sec
        sbc     #$07
        sta     BallSprX,x
        lda     PathY
        sec
        sbc     #$08
        sta     BallSprY,x
L_C7D2:
        dex
        cpx     Tmp0
        bne     L_C79D
        inc     AnimTimer
        lda     AnimTimer
        cmp     #$04
        bne     L_C7E5
        lda     #$00
        sta     AnimTimer
        inc     GameState
L_C7E5:
        rts

L_C7E6:
        lda     #GS_PLAY
        sta     GameState
        lda     #$02
        sta     ShotState
        jsr     PickNextColor
        rts


; Remove the matched run (if 3+ balls): AddScore, shift the chain down.
; If no balls are left, the level is cleared (MainRequest = 1, Level + 1).
State_Remove:
        lda     GameState
        cmp     #GS_REMOVE
        beq     L_C7F9
        rts

L_C7F9:
        lda     MatchEnd
        sec
        sbc     MatchStart
        cmp     #$03
        bcc     L_C84F
        sta     Tmp0
        lda     BallCount
        sta     OldBallCount
        sec
        sbc     Tmp0
        sta     BallCount
        bne     L_C817
        lda     #$01
        sta     MainRequest
        inc     Level
        rts

L_C817:
        jsr     AddScore
        lda     MatchEnd
        cmp     OldBallCount
        beq     L_C842
        ldx     MatchEnd
        ldy     MatchStart
L_C824:
        lda     BallPosLo,x
        sta     BallPosLo,y
        lda     BallPosHi,x
        sta     BallPosHi,y
        lda     BallColor,x
        sta     BallColor,y
        lda     BallFlag,x
        sta     BallFlag,y
        inx
        iny
        cpy     BallCount
        bne     L_C824
L_C842:
        jsr     MatchEffect_Stub
        lda     #GS_CLOSEGAP
        sta     GameState
        lda     #$06
        jsr     Sound_PlayCh2
        rts

L_C84F:
        lda     #GS_PLAY
        sta     GameState
        lda     #$02
        sta     ShotState
        jsr     PickNextColor
        rts


; Add Tmp0 (balls removed) to Score.  Also updates LeftoverA/B, which
; nothing reads (see ram.inc).
AddScore:
        lda     LeftoverA
        clc
        adc     #$03
        sta     LeftoverA
        cmp     #$08
        bcc     L_C87D
        lda     LeftoverA
        sec
        sbc     #$08
        sta     LeftoverA
        inc     LeftoverB
        lda     LeftoverB
        cmp     #$0B
        bcc     L_C87D
        lda     #$07
        sta     LeftoverA
        lda     #$0A
        sta     LeftoverB
L_C87D:
        lda     Score
        clc
        adc     Tmp0
        sta     Score
L_C886:
        lda     Score
        cmp     #$0A
        bcc     L_C8B7
        sec
        sbc     #$0A
        sta     Score
        inc     Score+1
        lda     Score+1
        cmp     #$0A
        bne     L_C886
        lda     #$00
        sta     Score+1
        inc     Score+2
        lda     Score+2
        cmp     #$0A
        bne     L_C886
        lda     #$00
        sta     Score+2
        inc     Score+3
        jmp     L_C886

L_C8B7:
        rts


; Called when a run is removed.  Just RTS: the real effect code right after
; it (unused_MatchEffect) was cut off by putting this RTS in front of it.
MatchEffect_Stub:
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

; The disabled match effect: would start one of two effect objects at
; $06C8/$06DA at the removed run's position, in the run's colour.
unused_MatchEffect:
        lda     FX_Obj0+5
        bne     L_C8C4
        lda     FX_Obj1+5
        bne     L_C8CF
        rts

L_C8C4:
        lda     #$C8
        sta     FX_Ptr
        lda     #$06
        sta     FX_Ptr+1
        jmp     L_C8D7

L_C8CF:
        lda     #$DA
        sta     FX_Ptr
        lda     #$06
        sta     FX_Ptr+1
L_C8D7:
        ldx     MatchStart
        lda     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        sta     PathPos+1
        jsr     GetPathXY
        lda     PathX
        sta     FX_54
        sta     FX_56
        sta     FX_58
        lda     #$00
        sta     FX_55
        sta     FX_57
        lda     PathY
        sec
        sbc     #$20
        sta     FX_4F
        lda     PathY
        sta     FX_X
        lda     #$10
        sta     FX_50
        sta     FX_4C
        lda     #$FF
        sta     FX_4D
        lda     PathX
        bpl     L_C918
        lda     #$FF
        sta     FX_Dir
        jmp     L_C91C

L_C918:
        lda     #$01
        sta     FX_Dir
L_C91C:
        lda     MatchColor
        ldy     #$01
        sta     (FX_Ptr),y
        ldy     #$07
        sta     (FX_Ptr),y
        ldy     #$0D
        sta     (FX_Ptr),y
        lda     #$01
        sta     FX_Active
        rts

; ---- end of unused code ----


; Pull the front part of the chain (index < MatchStart) back by 2 per
; frame until it touches the rest; then re-check for a match (chain
; reaction) or go back to GS_PLAY.
State_CloseGap:
        lda     GameState
        cmp     #GS_CLOSEGAP
        beq     L_C936
        rts

L_C936:
        ldx     OldBallCount
        dex
L_C939:
        lda     BallFlag,x
        cmp     #$FF
        beq     L_C997
        cpx     BallCount
        bcs     L_C98D
        cpx     MatchStart
        bcc     L_C955
        lda     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        sta     PathPos+1
        jmp     L_C96A

L_C955:
        lda     BallPosLo,x
        sec
        sbc     #$02
        sta     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        sbc     #$00
        sta     BallPosHi,x
        sta     PathPos+1
L_C96A:
        jsr     GetPathXY
        lda     #$02
        sta     BallSprTile,x
        lda     BallColor,x
        sta     BallSprAttr,x
        lda     PathX
        sec
        sbc     #$07
        sta     BallSprX,x
        lda     PathY
        sec
        sbc     #$08
        sta     BallSprY,x
        jmp     L_C997

L_C98D:
        lda     #$00
        sta     BallSprTile,x
        lda     #$F0
        sta     BallSprY,x
L_C997:
        dex
        cpx     #$FF
        bne     L_C939
        lda     #$00
        sta     Tmp4
        lda     MatchStart
        beq     L_CA03
        lda     MatchStart
        cmp     BallCount
        bne     L_C9C5
        lda     Level
        clc
        adc     #$20
        sta     Tmp0
        lda     BallsSpawned
        cmp     Tmp0
        bcs     L_CA03
        lda     #$14
        sta     Tmp2
        sta     Tmp4
        lda     #$00
        sta     Tmp3
        jmp     L_C9D6

L_C9C5:
        ldx     MatchStart
        lda     BallPosLo,x
        clc
        adc     #$14
        sta     Tmp2
        lda     BallPosHi,x
        adc     #$00
        sta     Tmp3
L_C9D6:
        ldx     MatchStart
        dex
        lda     BallPosLo,x
        sta     Tmp0
        lda     BallPosHi,x
        sta     Tmp1
        lda     Tmp3
        cmp     Tmp1
        bne     L_CA02
        lda     Tmp2
        cmp     Tmp0
        bne     L_CA02
        lda     Tmp4
        beq     L_C9F7
        lda     #$0B
        sta     SpawnTimer
L_C9F7:
        lda     #GS_FINDMATCH
        sta     GameState
        lda     MatchStart
        sec
        sbc     #$01
        sta     BallIndex
L_CA02:
        rts

L_CA03:
        lda     #GS_PLAY
        sta     GameState
        lda     #$02
        sta     ShotState
        jsr     PickNextColor
        rts


; Make room in the chain at BallIndex (balls in front move forward by 2
; per frame) while the shot ball slides to the gap; after 11 frames it
; becomes part of the chain, then GS_FINDMATCH.
State_Insert:
        lda     GameState
        cmp     #GS_INSERT
        beq     L_CA16
        rts

L_CA16:
        lda     BallCount
        sec
        sbc     #$01
        tax
L_CA1C:
        lda     BallFlag,x
        cmp     #$FF
        beq     L_CA77
        cpx     BallIndex
        beq     L_CA3E
        bcc     L_CA3E
        lda     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        sta     PathPos+1
        jsr     GetPathXY
L_CA36:
        lda     #$02
        sta     BallSprTile,x
        jmp     L_CA5F

L_CA3E:
        lda     BallPosLo,x
        clc
        adc     #$02
        sta     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        adc     #$00
        sta     BallPosHi,x
        sta     PathPos+1
        jsr     GetPathXY
        cpx     BallIndex
        bcc     L_CA36
        lda     #$00
        sta     BallSprTile,x
L_CA5F:
        lda     BallColor,x
        sta     BallSprAttr,x
        lda     PathX
        sec
        sbc     #$07
        sta     BallSprX,x
        lda     PathY
        sec
        sbc     #$08
        sta     BallSprY,x
L_CA77:
        dex
        cpx     #$FF
        bne     L_CA1C
        jsr     MoveShotToInsertPoint
        inc     AnimTimer
        lda     AnimTimer
        cmp     #$0B
        beq     L_CA8C
        cmp     #$0C
        beq     L_CA9F
        rts

L_CA8C:
        ldx     BallIndex
        lda     OAM_Attr
        sta     BallColor,x
        lda     #$00
        sta     BallFlag,x
        lda     #$F0
        sta     OAM_Y
        rts

L_CA9F:
        lda     #$00
        sta     AnimTimer
        lda     #GS_FINDMATCH
        sta     GameState
        rts


MoveShotToInsertPoint:
        ldx     BallIndex
        lda     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        sta     PathPos+1
        jsr     GetPathXY
        lda     OAM_X
        clc
        adc     #$08
        cmp     PathX
        beq     L_CACD
        bcc     L_CACA
        dec     OAM_X
        jmp     L_CACD

L_CACA:
        inc     OAM_X
L_CACD:
        lda     OAM_Y
        clc
        adc     #$08
        cmp     PathY
        beq     L_CAE1
        bcc     L_CADE
        dec     OAM_Y
        rts

L_CADE:
        inc     OAM_Y
L_CAE1:
        rts


; While a shot is flying, find the first chain ball within distance^2 < 160
; of it (squares done with the VT369 ALU) and insert the shot there.
State_Play_CheckHit:
        lda     GameState
        beq     L_CAE7
        rts

L_CAE7:
        lda     StepTimer
        bne     L_CAEC
        rts

L_CAEC:
        lda     BallCount
        sec
        sbc     #$01
        sta     BallIndex
        tax
L_CAF4:
        lda     BallSprX,x
        sec
        sbc     OAM_X
        jsr     AbsA
        sta     Tmp0
        lda     BallSprY,x
        sec
        sbc     OAM_Y
        jsr     AbsA
        sta     Tmp1
        lda     Tmp0
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     Tmp0
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     VT_ALU_RES0
        sta     Tmp2
        lda     VT_ALU_RES1
        sta     Tmp3
        lda     Tmp1
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     Tmp1
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     VT_ALU_RES0
        clc
        adc     Tmp2
        sta     Tmp2
        lda     VT_ALU_RES1
        adc     Tmp3
        cmp     #$01
        bcs     L_CB5F
        lda     Tmp2
        cmp     #$A0
        bcs     L_CB5F
        jsr     InsertShotBall
        rts

L_CB5F:
        dec     BallIndex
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
        sta     AbsTmp
        lda     #$00
        sec
        sbc     AbsTmp
L_CB79:
        rts


; Decide on which side of the hit ball the shot goes (same colour
; neighbour first, else the nearer path position), shift the arrays and
; start GS_INSERT; a shot past the last ball is appended directly.
InsertShotBall:
        lda     #$00
        sta     Tmp0
        sta     Tmp1
        ldx     BallIndex
        inx
        cpx     BallCount
        beq     L_CB93
        lda     BallColor,x
        cmp     OAM_Attr
        bne     L_CB93
        lda     #$01
        sta     Tmp0
L_CB93:
        ldx     BallIndex
        cpx     #$00
        beq     L_CBA6
        dex
        lda     BallColor,x
        cmp     OAM_Attr
        bne     L_CBA6
        lda     #$01
        sta     Tmp1
L_CBA6:
        lda     Tmp1
        cmp     Tmp0
        beq     L_CBB6
        bcc     L_CBB1
        jmp     L_CC94

L_CBB1:
        inc     BallIndex
        jmp     L_CC94

L_CBB6:
        ldx     BallIndex
        lda     BallPosLo,x
        clc
        adc     #$14
        sta     PathPos
        lda     BallPosHi,x
        adc     #$00
        sta     PathPos+1
        jsr     GetPathXY
        lda     OAM_X
        clc
        adc     #$08
        sec
        sbc     PathX
        jsr     AbsA
        sta     Tmp0
        lda     OAM_Y
        clc
        adc     #$08
        sec
        sbc     PathY
        jsr     AbsA
        sta     Tmp1
        ldx     BallIndex
        lda     BallPosLo,x
        sec
        sbc     #$14
        sta     PathPos
        lda     BallPosHi,x
        sbc     #$00
        sta     PathPos+1
        jsr     GetPathXY
        lda     OAM_X
        clc
        adc     #$08
        sec
        sbc     PathX
        jsr     AbsA
        sta     Tmp2
        lda     OAM_Y
        clc
        adc     #$08
        sec
        sbc     PathY
        jsr     AbsA
        sta     Tmp3
        lda     Tmp0
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     Tmp0
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     VT_ALU_RES0
        sta     Tmp0
        lda     Tmp1
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     Tmp1
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     VT_ALU_RES0
        clc
        adc     Tmp0
        sta     Tmp0
        lda     Tmp2
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     Tmp2
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     VT_ALU_RES0
        sta     Tmp2
        lda     Tmp3
        sta     VT_ALU_A0
        lda     #$00
        sta     VT_ALU_A1
        lda     Tmp3
        sta     VT_ALU_MUL_LO
        lda     #$00
        sta     VT_ALU_MUL_HI
        jsr     ALU_Wait
        lda     VT_ALU_RES0
        clc
        adc     Tmp2
        cmp     Tmp0
        bcc     L_CC94
        inc     BallIndex
L_CC94:
        lda     BallIndex
        cmp     BallCount
        beq     L_CCD7
        inc     BallCount
        lda     BallCount
        sec
        sbc     #$02
        tax
L_CCA2:
        cpx     #$FF
        beq     L_CCC6
        cpx     BallIndex
        bcc     L_CCC6
        lda     BallPosLo,x
        sta     BallPosLo+1,x
        lda     BallPosHi,x
        sta     BallPosHi+1,x
        lda     BallColor,x
        sta     BallColor+1,x
        lda     BallFlag,x
        sta     BallFlag+1,x
        dex
        jmp     L_CCA2

L_CCC6:
        lda     #GS_INSERT
        sta     GameState
        lda     #$05
        jsr     Sound_PlayCh2
        ldx     BallIndex
        lda     #$00
        sta     BallFlag,x
        rts

L_CCD7:
        inc     BallCount
        lda     BallCount
        sec
        sbc     #$02
        tax
        lda     BallPosLo,x
        sec
        sbc     #$14
        sta     BallPosLo+1,x
        lda     BallPosHi,x
        sbc     #$00
        sta     BallPosHi+1,x
        lda     OAM_Attr
        sta     BallColor+1,x
        lda     #$00
        sta     BallFlag+1,x
        lda     #$F0
        sta     OAM_Y
        lda     #GS_FINDMATCH
        sta     GameState
        rts


; Shot ball (sprite slot 0): ShotState 0 = sitting on the shooter,
; 1 = flying up 3 pixels per frame, 2 = wait for the fire button release.
UpdateShotBall:
        lda     ShotState
        beq     L_CD12
        cmp     #$01
        beq     L_CD2A
        cmp     #$02
        beq     L_CD12
        rts

L_CD12:
        lda     #$02
        sta     OAM_Tile
        lda     NextColor
        sta     OAM_Attr
        lda     ShooterX
        clc
        adc     #$10
        sta     OAM_X
        lda     #$AB
        sta     OAM_Y
        rts

L_CD2A:
        lda     GameState
        bne     L_CD42
        lda     OAM_Y
        sec
        sbc     #$03
        sta     OAM_Y
        cmp     #$F0
        bcc     L_CD42
        lda     #$02
        sta     ShotState
        jsr     PickNextColor
L_CD42:
        rts


; Random colour 0-3 for the next shot; with fewer than 6 balls left only
; colours that are still in the chain.
PickNextColor:
        lda     BallCount
        cmp     #$06
        bcc     L_CD54
        jsr     Random
        lda     RandomSeed
        and     #$03
        sta     NextColor
        rts

L_CD54:
        jsr     Random
        lda     RandomSeed
        and     #$03
        sta     Tmp0
        ldx     #$00
L_CD60:
        cmp     BallColor,x
        beq     L_CD6D
        inx
        cpx     BallCount
        bne     L_CD60
        jmp     L_CD54

L_CD6D:
        lda     Tmp0
        sta     NextColor
        rts


; Move the shooter with Left/Right, fire with A or B, draw it.  Firing is
; not possible while StepDelay is still 1 (the fast roll-in).
UpdateShooter:
        lda     Joy1
        and     #$01
        beq     L_CD91
        lda     ShooterX+1
        bne     L_CD82
        lda     ShooterX
        cmp     #$E0
        bcs     L_CD91
L_CD82:
        lda     ShooterX
        clc
        adc     #$02
        sta     ShooterX
        lda     ShooterX+1
        adc     #$00
        and     #$01
        sta     ShooterX+1
L_CD91:
        lda     Joy1
        and     #$02
        beq     L_CDAC
        lda     ShooterX
        cmp     #$04
        bcc     L_CDAC
        lda     ShooterX
        sec
        sbc     #$02
        sta     ShooterX
        lda     ShooterX+1
        sbc     #$00
        and     #$01
        sta     ShooterX+1
L_CDAC:
        lda     StepDelay
        cmp     #$01
        beq     L_CDD5
        lda     ShotState
        bne     L_CDC5
        lda     Joy1
        and     #$C0
        beq     L_CDC5
        lda     #$01
        sta     ShotState
        lda     #$04
        jsr     Sound_PlayCh2
L_CDC5:
        lda     ShotState
        cmp     #$02
        bne     L_CDD5
        lda     Joy1
        and     #$C0
        bne     L_CDD5
        lda     #$00
        sta     ShotState
L_CDD5:
        lda     #$9A
        sta     MSpr_Ptr
        lda     #$CF
        sta     MSpr_Ptr+1
        lda     #$00
        sta     MSpr_Unused
        lda     #$10
        sta     MSpr_DX
        lda     #$10
        sta     MSpr_DY
        lda     #$B0
        sta     MSpr_Y
        lda     #$00
        sta     MSpr_Y+1
        lda     ShooterX
        sta     MSpr_X
        lda     ShooterX+1
        sta     MSpr_X+1
        ldx     #$01
        jsr     DrawMetasprite
        lda     NextColor
        sta     OAM_Attr+1
        sta     OAM_Attr+2
        sta     OAM_Attr+3
        rts


; The chain rushes into the hole (4 per frame); when all balls are gone
; MainRequest = 2 (game over).
State_Lose:
        lda     GameState
        cmp     #GS_LOSE
        beq     L_CE11
        rts

L_CE11:
        lda     $484D
        and     #$04
        bne     L_CE1D
        lda     #$08
        jsr     Sound_PlayCh2
L_CE1D:
        lda     BallCount
        sec
        sbc     #$01
        tax
L_CE23:
        lda     BallPosLo,x
        clc
        adc     #$04
        sta     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        adc     #$00
        sta     BallPosHi,x
        sta     PathPos+1
        lda     PathEnd+1
        cmp     PathPos+1
        beq     L_CE43
        bcs     L_CE72
        jmp     L_CE49

L_CE43:
        lda     PathEnd
        cmp     PathPos
        bcs     L_CE72
L_CE49:
        lda     BallPosLo,x
        sec
        sbc     #$04
        sta     BallPosLo,x
        lda     BallPosHi,x
        sbc     #$00
        sta     BallPosHi,x
        lda     #$00
        sta     BallSprTile,x
        lda     #$80
        sta     BallSprAttr,x
        inx
        cpx     BallCount
        bne     L_CE6E
        lda     #$02
        sta     MainRequest
        rts

L_CE6E:
        dex
        jmp     L_CE92

L_CE72:
        jsr     GetPathXY
        lda     #$02
        sta     BallSprTile,x
        lda     BallColor,x
        sta     BallSprAttr,x
        lda     PathX
        sec
        sbc     #$07
        sta     BallSprX,x
        lda     PathY
        sec
        sbc     #$08
        sta     BallSprY,x
L_CE92:
        dex
        cpx     #$FF
        beq     L_CE9A
        jmp     L_CE23

L_CE9A:
        rts


; Every StepDelay frames move the chain forward by 2; every 11 steps a new
; ball enters (until Level + 32 balls); the chain speeds up (StepDelay)
; from 1 to 8.  If a ball passes PathEnd: GS_LOSE.
State_Play_MoveChain:
        lda     GameState
        cmp     #GS_PLAY
        beq     L_CEA2
        rts

L_CEA2:
        inc     StepTimer
        lda     StepTimer
        cmp     StepDelay
        beq     L_CEAB
        rts

L_CEAB:
        lda     #$00
        sta     StepTimer
        inc     SpawnTimer
        lda     BallCount
        sec
        sbc     #$01
        tax
L_CEB7:
        lda     BallFlag,x
        cmp     #$FF
        beq     L_CF09
        lda     BallPosLo,x
        clc
        adc     #$02
        sta     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        adc     #$00
        sta     BallPosHi,x
        sta     PathPos+1
        lda     PathEnd+1
        cmp     PathPos+1
        beq     L_CEDE
        bcs     L_CEE9
        jmp     L_CEE4

L_CEDE:
        lda     PathEnd
        cmp     PathPos
        bcs     L_CEE9
L_CEE4:
        lda     #GS_LOSE
        sta     GameState
        rts

L_CEE9:
        jsr     GetPathXY
        lda     #$02
        sta     BallSprTile,x
        lda     BallColor,x
        sta     BallSprAttr,x
        lda     PathX
        sec
        sbc     #$07
        sta     BallSprX,x
        lda     PathY
        sec
        sbc     #$08
        sta     BallSprY,x
L_CF09:
        dex
        cpx     #$FF
        bne     L_CEB7
        lda     SpawnTimer
        cmp     #$0B
        bcc     L_CF54
        lda     Level
        clc
        adc     #$20
        sta     Tmp0
        lda     BallsSpawned
        cmp     Tmp0
        bcs     L_CF54
        inc     BallsSpawned
        inc     BallCount
        lda     BallCount
        sec
        sbc     #$01
        tax
        lda     #$00
        sta     BallPosLo,x
        sta     BallPosHi,x
        sta     SpawnTimer
        jsr     Random
        lda     RandomSeed
        and     #$03
        sta     BallColor,x
        lda     #$00
        sta     BallFlag,x
        lda     BallCount
        cmp     #$10
        bcc     L_CF54
        lda     StepDelay
        cmp     #$08
        bcs     L_CF54
        inc     StepDelay
L_CF54:
        rts


; Path position PathPos -> screen position PathY/PathX.  Maps the path
; data banks for StageLayout at $8000-$BFFF and reads the 2-byte (Y, X)
; entry at PathBaseTable[StageLayout] + PathPos.
GetPathXY:
        lda     StageLayout
        asl     a
        tay
        lda     PathBankTable,y
        sta     VT_PRG8000
        clc
        adc     #$01
        sta     VT_PRGA000
        lda     PathBaseTable,y
        clc
        adc     PathPos
        sta     PathPtr
        lda     PathBaseTable+1,y
        adc     PathPos+1
        sta     PathPtr+1
        ldy     #$00
        lda     (PathPtr),y
        sta     PathY,y
        iny
        lda     (PathPtr),y
        sta     PathY,y
        rts

PathBaseTable:
        .byte   $F8,$93,$38,$9A,$2A,$82,$76,$89
PathBankTable:
        .byte   $1F,$00,$1F,$00,$20,$00,$20,$00
PathEndTable:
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
        rol     Joy1
        lsr     a
        rol     JoyTmp1
        lda     JOY2_FRAME
        lsr     a
        rol     Joy2
        lsr     a
        rol     JoyTmp2
        dex
        bne     L_CFAE
        lda     JoyTmp1
        ora     Joy1
        sta     Joy1
        lda     JoyTmp2
        ora     Joy2
        sta     Joy2
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_JoypadEdges:
        lda     Joy1
        pha
        lda     Joy1
        and     Joy1Old
        sta     Joy1Old
        lda     Joy1
        eor     Joy1Old
        sta     Joy1
        pla
        and     #$FF
        sta     Joy1Old
        lda     Joy2
        pha
        lda     Joy2
        and     Joy2Old
        sta     Joy2Old
        lda     Joy2
        eor     Joy2Old
        sta     Joy2
        pla
        and     #$FF
        sta     Joy2Old
        rts

; ---- end of unused code ----


; Draw a metasprite into shadow OAM starting at slot X.  Data: 2 bytes per
; cell (tile, attributes); $FD = skip a cell, $FE = next row, $FF = end.
; Unused slots up to MSpr_EndSlot are hidden.  Has a second path for the
; old 4-byte OAM format (Shadow_ENHANCED bit 2 clear) that Zuma never uses.
DrawMetasprite:
        lda     Shadow_ENHANCED
        and     #$04
        bne     L_D06E
        lda     MSpr_X
        sta     MSpr_RowX
L_D003:
        ldy     #$00
        lda     (MSpr_Ptr),y
        cmp     #$FD
        beq     L_D02C
        cmp     #$FE
        beq     L_D043
        cmp     #$FF
        beq     L_D05E
        clc
        adc     MSpr_TileOfs
        sta     OAM_Y+1,x
        lda     MSpr_Attr
        sta     OAM_Y+2,x
        lda     MSpr_Y
        sta     OAM_Y,x
        lda     MSpr_X
        sta     OAM_Y+3,x
        inx
        inx
        inx
        inx
L_D02C:
        lda     MSpr_Ptr
        clc
        adc     #$01
        sta     MSpr_Ptr
        lda     MSpr_Ptr+1
        adc     #$00
        sta     MSpr_Ptr+1
        lda     MSpr_X
        clc
        adc     MSpr_DX
        sta     MSpr_X
        jmp     L_D003

L_D043:
        lda     MSpr_Ptr
        clc
        adc     #$01
        sta     MSpr_Ptr
        lda     MSpr_Ptr+1
        adc     #$00
        sta     MSpr_Ptr+1
        lda     MSpr_Y
        clc
        adc     MSpr_DY
        sta     MSpr_Y
        lda     MSpr_RowX
        sta     MSpr_X
        jmp     L_D003

L_D05E:
        cpx     MSpr_EndSlot
        bcs     L_D06D
        lda     #$F0
        sta     OAM_Y,x
        inx
        inx
        inx
        inx
        bne     L_D05E
L_D06D:
        rts

L_D06E:
        lda     MSpr_X
        sta     MSpr_RowX
        lda     MSpr_X+1
        sta     MSpr_RowX+1
L_D076:
        cpx     #$80
        bcc     L_D07B
        rts

L_D07B:
        ldy     #$01
        lda     (MSpr_Ptr),y
        cmp     #$FD
        beq     L_D0C4
        cmp     #$FE
        beq     L_D0E3
        cmp     #$FF
        beq     L_D10A
        ldy     #$00
        lda     (MSpr_Ptr),y
        asl     a
        sta     OAM_Tile,x
        iny
        lda     (MSpr_Ptr),y
        and     #$03
        rol     a
        asl     a
        asl     a
        sta     Tmp0
        lda     (MSpr_Ptr),y
        and     #$30
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     MSpr_Attr
        lda     MSpr_Y+1
        asl     a
        ora     MSpr_X+1
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        ora     Tmp0
        ora     MSpr_Attr
        sta     OAM_Attr,x
        lda     MSpr_Y
        sta     OAM_Y,x
        lda     MSpr_X
        sta     OAM_X,x
        inx
L_D0C4:
        lda     MSpr_Ptr
        clc
        adc     #$02
        sta     MSpr_Ptr
        lda     MSpr_Ptr+1
        adc     #$00
        sta     MSpr_Ptr+1
        lda     MSpr_X
        clc
        adc     MSpr_DX
        sta     MSpr_X
        lda     MSpr_X+1
        adc     #$00
        and     #$01
        sta     MSpr_X+1
        jmp     L_D076

L_D0E3:
        lda     MSpr_Ptr
        clc
        adc     #$02
        sta     MSpr_Ptr
        lda     MSpr_Ptr+1
        adc     #$00
        sta     MSpr_Ptr+1
        lda     MSpr_Y
        clc
        adc     MSpr_DY
        sta     MSpr_Y
        lda     MSpr_Y+1
        adc     #$00
        and     #$01
        sta     MSpr_Y+1
        lda     MSpr_RowX
        sta     MSpr_X
        lda     MSpr_RowX+1
        sta     MSpr_X+1
        jmp     L_D076

L_D10A:
        cpx     MSpr_EndSlot
        bcs     L_D117
        lda     #$F0
        sta     OAM_Y,x
        inx
        jmp     L_D10A

L_D117:
        rts


; OAM DMA: page 2, and page 3 too in 512-byte OAM mode.
UploadOAM:
        lda     OAMDMASelect
        asl     a
        tax
        lda     UploadOAMTable,x
        sta     VT_2022
        lda     UploadOAMTable+1,x
        sta     VT_2023
        lda     #$00
        sta     VT_DMA_CTRL
        sta     OAMADDR_HI
        sta     OAMADDR
        lda     #$00
        sta     VT_DMA_MID
        ldx     #$02
        stx     OAMDMA
        lda     Shadow_SPRMODE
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
        lda     IRQSplitTotal
        beq     L_D182
        lda     #$00
        sta     IRQSplitCount
        lda     ScreenIndex
        asl     a
        tax
        lda     VT2020Table,x
        sta     VT_2020
        lda     VT2020Table+1,x
        sta     VT_2021
        lda     IRQSplitPtrTable,x
        sta     IRQSplitPtr
        lda     IRQSplitPtrTable+1,x
        sta     IRQSplitPtr+1
        ldy     #$00
        lda     (IRQSplitPtr),y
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
        lda     ScrollX
        sta     PPUSCROLL
        lda     ScrollY
        sta     PPUSCROLL
        rts


IRQ_Split:
        lda     IRQSplitCount
        cmp     IRQSplitTotal
        beq     L_D1BF
        inc     IRQSplitCount
        lda     ScreenIndex
        asl     a
        tax
        lda     IRQSplitCount
        asl     a
        asl     a
        asl     a
        clc
        adc     VT2020Table,x
        sta     VT_2020
        lda     VT2020Table+1,x
        sta     VT_2021
        lda     IRQSplitCount
        cmp     IRQSplitTotal
        beq     L_D1BF
        ldy     IRQSplitCount
        lda     (IRQSplitPtr),y
        sta     VT_TIMER_LO
        sta     VT_TIMER_LOAD
        sta     VT_TIMER_IRQON
L_D1BF:
        rts


SetVideoMode:
        lda     ScreenIndex
        asl     a
        asl     a
        tax
        lda     VideoModeTable,x
        sta     Shadow_HIRES
        sta     VT369_HIRES
        lda     VideoModeTable+1,x
        sta     Shadow_ENHANCED
        sta     VT369_ENHANCED
        lda     VideoModeTable+2,x
        sta     Shadow_SPRMODE
        sta     VT369_SPRMODE
        lda     VideoModeTable+3,x
        sta     Shadow_PPUMODE
        sta     VT_PPU_MODE
        lda     ScreenIndex
        asl     a
        tax
        lda     VT2020Table,x
        sta     VT_2020
        lda     VT2020Table+1,x
        sta     VT_2021
        jsr     DMA_LoadPalette
        jsr     DMA_LoadNametable
        rts


DMA_LoadNametable:
        lda     #$01
        sta     VT_DMA_CTRL
        lda     NametableSelect
        asl     a
        asl     a
        ora     #$20
        sta     PPUADDR
        lda     #$00
        sta     PPUADDR
        lda     ScreenIndex
        asl     a
        tax
        lda     NametableBankTable,x
        sta     VT_PRG8000
        clc
        adc     #$01
        sta     VT_PRGA000
        lda     NametableSrcTable,x
        sta     VT_DMA_MID
        lda     NametableSrcTable+1,x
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
        lda     ScreenIndex
        asl     a
        tax
        lda     PaletteBankTable,x
        sta     VT_PRG8000
        clc
        adc     #$01
        sta     VT_PRGA000
        lda     PaletteSrcTable,x
        sta     VT_DMA_MID
        lda     PaletteSrcTable+1,x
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
        lda     Palette2Table,x
        sta     VT_PRG8000
        clc
        adc     #$01
        sta     VT_PRGA000
        lda     Palette2Table+2,x
        sta     VT_DMA_MID
        lda     Palette2Table+3,x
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
        sta     BallPosLo,x
        sta     BallPosHi,x
        sta     BallColor,x
        sta     BallFlag,x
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
        sta     OAM_Y,x
        sta     OAM_Tile,x
        sta     OAM_Attr,x
        sta     OAM_X,x
        inx
        cpx     #$80
        bcc     L_D315
        rts


WritePPUShadowRegs:
        lda     Shadow_PPUMASK
        sta     PPUMASK
        lda     Shadow_HIRES
        sta     VT369_HIRES
        lda     Shadow_ENHANCED
        sta     VT369_ENHANCED
        lda     Shadow_SPRMODE
        sta     VT369_SPRMODE
        lda     Shadow_PPUMODE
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
        lda     FrameCounter
L_D350:
        cmp     FrameCounter
        beq     L_D350
        rts

; ---- end of unused code ----


; 8-bit LFSR-style random number generator; state in $0106
; (stack page, kept across soft resets; seeded with $5A if zero).
Random:
        lda     RandomSeed
        asl     a
        asl     a
        eor     RandomSeed
        asl     a
        eor     RandomSeed
        asl     a
        eor     RandomSeed
        asl     a
        asl     a
        asl     a
        asl     a
        eor     RandomSeed
        asl     a
        rol     RandomSeed
        rts


SetNMIHandler:
        sta     NMI_Trampoline
        asl     a
        clc
        adc     NMI_Trampoline
        tax
        ldy     #$00
L_D37C:
        lda     InterruptJumpTable,x
        sta     NMI_Trampoline,y
        inx
        iny
        cpy     #$03
        bcc     L_D37C
        rts


SetIRQHandler:
        sta     IRQ_Trampoline
        asl     a
        clc
        adc     IRQ_Trampoline
        tax
        ldy     #$00
L_D394:
        lda     InterruptJumpTable+3,x
        sta     IRQ_Trampoline,y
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
IRQSplitPtrTable:
        .byte   $C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3
        .byte   $C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$C1,$D3,$8F
VideoModeTable:                         ; per ScreenIndex: HIRES, ENHANCED, SPRMODE, PPU_MODE
        .byte   $12,$0F,$0B,$80         ; 0
        .byte   $12,$0F,$0B,$80         ; 1
        .byte   $12,$0F,$0B,$80         ; 2
        .byte   $12,$0F,$0B,$80         ; 3
        .byte   $12,$0F,$0B,$80         ; 4 (UNUSED: ScreenIndex is only 0-3)
        .byte   $12,$0F,$0B,$80         ; 5
        .byte   $12,$0F,$0B,$80         ; 6
        .byte   $12,$0F,$0B,$80         ; 7
        .byte   $12,$0F,$0B,$80         ; 8
        .byte   $12,$0F,$0B,$80         ; 9
        .byte   $12,$0F,$0B,$80         ; 10
        .byte   $12,$0F,$0B,$80         ; 11
        .byte   $12,$0F,$0B,$80         ; 12
        .byte   $12,$0F,$0B,$80         ; 13
        .byte   $12,$0F,$0B,$80         ; 14
VT2020Table:
        .byte   $01,$00,$08,$00,$10,$00,$17,$00
PaletteBankTable:
        .byte   $1F,$00,$1F,$00,$1F,$00,$1F,$00
PaletteSrcTable:
        .byte   $80,$80,$60,$85,$3C,$8A,$18,$8F
NametableBankTable:
        .byte   $1F,$00,$1F,$00,$1F,$00,$1F,$00
NametableSrcTable:
        .byte   $60,$81,$3C,$86,$18,$8B,$F8,$8F
Palette2Table:
        .byte   $1F,$00,$00,$80
UploadOAMTable:
        .byte   $00,$00
SndCPU_Vectors:                         ; -> sound CPU $1FF4-$1FFF
        .addr   $04F4, $04F4            ; $1FF4, $1FF6: unused by the 6502
        .addr   $02A0                   ; $1FF8: IRQ (timer)
        .addr   $04F4                   ; $1FFA: NMI
        .addr   $1F60                   ; $1FFC: reset (SndCPU_BootStub copy)
        .addr   $04F4                   ; $1FFE: BRK
; Sound CPU program, PLAIN 6502 (the sound CPU does not decrypt opcodes).
; Sound_UploadDriver copies:
;   SndCPU_BootStub ($A0 bytes from here) -> shared RAM $4F60 = sound CPU $1F60
;   SndCPU_Program  ($400 bytes)          -> $4900-$4CFF   = sound CPU $1900
;   SndCPU_Vectors (12 bytes)                   -> $4FF4-$4FFF   = sound CPU vectors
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
