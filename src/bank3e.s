; ============================================================================
; PRG bank $3E (ROM $7C000-$7DFFF), mapped at CPU $C000-$DFFF
; ============================================================================

.include "vt369.inc"
.include "ram.inc"
.include "sound.inc"

.segment "BANK3E"


; Bring up the handheld's LCD panel: bit-bangs LCD_InitTable (57 three-byte
; entries) to the panel controller over GPIO ports $4144-$415B, then sets
; the VT369 LCD timing registers $2040-$2049 (LCD_SetupPPURegs).
LCD_Init:
        jsr     LCD_SetupGPIO
        jsr     LCD_SetupPPURegs
        ldy     #$00
        ldx     #$00
@send_table:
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
        bne     @send_table
        nop
        nop
        nop
        nop
@wait_vblank:
        lda     PPUSTATUS
        and     #$80
        beq     @wait_vblank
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
@loop:
        dex
        bne     @loop
        dey
        bne     @loop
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
        beq     @lcd_ready
        jsr     LCD_Init
        lda     #$88
        sta     VT_PRG_MODE
        lda     #$0D
        sta     VT_4165
        lda     #$00
        sta     VT_41B4
@lcd_ready:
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
        bne     @seed_ok
        lda     #$5A
        sta     RandomSeed
@seed_ok:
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
@clear_flags:
        sta     BallFlag,x
        inx
        bne     @clear_flags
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
@wait:
        lda     FrameCounter
        cmp     #$80
        bcc     @wait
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
        beq     @draw
        rts

@draw:
        lda     #<MSpr_GameOver
        sta     MSpr_Ptr
        lda     #>MSpr_GameOver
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


; HUD cells in the nametable (through the VT369 window): the digits are two
; tiles high, tops in row 25 and bottoms in row 26.
HUD_LEVEL_TOP   = VT_NTWIN + 25 * 32 + 6        ; level: 2 digits
HUD_LEVEL_BOT   = VT_NTWIN + 26 * 32 + 6
HUD_SCORE_TOP   = VT_NTWIN + 25 * 32 + 24       ; score: 4 digits, thousands first
HUD_SCORE_BOT   = VT_NTWIN + 26 * 32 + 24

; Write the level number and score digits straight into nametable VRAM
; through the VT369 $3000-$3FFF window (two tile rows per digit).
DrawHUD:
        lda     Level
        clc
        adc     #$01
        sta     Tmp0
        ldx     #$00
@tens_loop:
        lda     Tmp0
        cmp     #$0A
        bcc     @draw
        sec
        sbc     #$0A
        sta     Tmp0
        inx
        jmp     @tens_loop

@draw:
        lda     HUDDigitTop,x
        sta     HUD_LEVEL_TOP
        lda     HUDDigitBottom,x
        sta     HUD_LEVEL_BOT
        ldx     Tmp0
        lda     HUDDigitTop,x
        sta     HUD_LEVEL_TOP+1
        lda     HUDDigitBottom,x
        sta     HUD_LEVEL_BOT+1
        ldx     Score+3
        lda     HUDDigitTop,x
        sta     HUD_SCORE_TOP
        lda     HUDDigitBottom,x
        sta     HUD_SCORE_BOT
        ldx     Score+2
        lda     HUDDigitTop,x
        sta     HUD_SCORE_TOP+1
        lda     HUDDigitBottom,x
        sta     HUD_SCORE_BOT+1
        ldx     Score+1
        lda     HUDDigitTop,x
        sta     HUD_SCORE_TOP+2
        lda     HUDDigitBottom,x
        sta     HUD_SCORE_BOT+2
        ldx     Score
        lda     HUDDigitTop,x
        sta     HUD_SCORE_TOP+3
        lda     HUDDigitBottom,x
        sta     HUD_SCORE_BOT+3
        rts


DrawPathHole:
        lda     #<MSpr_Hole
        sta     MSpr_Ptr
        lda     #>MSpr_Hole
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
        beq     @active
        rts

@active:
        lda     #<MSpr_LevelBanner
        sta     MSpr_Ptr
        lda     #>MSpr_LevelBanner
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
@tens_loop:
        lda     Tmp0
        cmp     #$0A
        bcc     @digits
        sec
        sbc     #$0A
        sta     Tmp0
        inx
        jmp     @tens_loop

@digits:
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
        bcc     @done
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
@done:
        rts

; UNUSED data: tile numbers of the HUD progress bar at its fill levels, top
; halves (1-9) and bottom halves (20-28).  Nothing reads it: the bar is never
; updated (see docs/unused.md).
unused_HUDBarTiles:
        .byte   $01,$02,$03,$04,$05,$06,$07,$08,$09
        .byte   $14,$15,$16,$17,$18,$19,$1A,$1B,$1C
HUDDigitTop:
        .byte   $0A,$0B,$0C,$0D,$0E,$0F,$10,$11,$12,$13
HUDDigitBottom:
        .byte   $1D,$1E,$1F,$20,$21,$22,$23,$24,$25,$26
PathHoleX:
        .byte   $E5,$E5,$E5,$E5
PathHoleY:
        .byte   $84,$84,$87,$48

; ---- metasprites (DrawMetasprite) -----------------------------------------------
; 2 bytes per cell: sprite number (16x16, see sprites.png from `make dump`),
; attributes (bits 5-4: palette).  Control pairs: MS_SKIP = empty cell,
; MS_ROW = next row, MS_END = end.
MS_SKIP = $FD
MS_ROW  = $FE
MS_END  = $FF

MSpr_Hole:                              ; the path's end hole (pyramid), 2x2
        .byte   $08,$00, $09,$00, MS_ROW,MS_ROW
        .byte   $0A,$10, $0B,$00, MS_END,MS_END

MSpr_LevelBanner:                       ; "LEVEL" + 2 digit slots (State_Intro
        .byte   $0C,$00, MS_SKIP,MS_SKIP ; overwrites slots 4-5 with the digits)
        .byte   $0D,$00, MS_SKIP,MS_SKIP
        .byte   $0E,$00, MS_SKIP,MS_SKIP
        .byte   $0F,$00, MS_SKIP,MS_SKIP
        .byte   $10,$00, $10,$00, MS_END,MS_END

IntroDigitTiles:                        ; sprite numbers for digits 0-9 ...
        .byte   $10,$00, $11,$00, $12,$00, $13,$00, $14,$00
        .byte   $15,$00, $16,$00, $17,$00, $18,$00, $19,$00
MSpr_GameOver:                          ; ... and, sharing the table, the
        .byte   $1A,$00, $1B,$00, $1C,$00 ; "GAME OVER" banner that only the dead
        .byte   $1D,$00, $1E,$00, $1F,$00 ; DrawGameOver_Dead uses.  No MS_SKIP
        .byte   MS_END,MS_END           ; cells, so the letters would overlap.


; Mark the run of balls with the same colour as BallIndex ($FE in
; BallFlag), set MatchStart/MatchEnd, go to GS_POP1.
State_FindMatch:
        lda     GameState
        cmp     #GS_FINDMATCH
        beq     @active
        rts

@active:
        ldx     BallIndex
        lda     BallColor,x
        sta     Tmp0
@scan_front:
        dex
        lda     BallColor,x
        cmp     Tmp0
        bne     @front_done
        lda     #$FE
        sta     BallFlag,x
        cpx     #$FF
        bne     @scan_front
@front_done:
        inx
        stx     MatchStart
        ldx     BallIndex
@scan_back:
        lda     BallColor,x
        cmp     Tmp0
        bne     @back_done
        lda     #$FE
        sta     BallFlag,x
        inx
        cpx     BallCount
        bne     @scan_back
@back_done:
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
        beq     @active
        cmp     #GS_POP2
        beq     @active
        cmp     #GS_POP3
        beq     @active
        rts

@active:
        lda     BallCount
        bcs     @check_run
        jmp     @too_short

@check_run:
        lda     MatchEnd
        sec
        sbc     MatchStart
        cmp     #$03
        bcs     @animate
        jmp     @too_short

@animate:
        lda     MatchStart
        sec
        sbc     #$01
        sta     Tmp0
        ldx     MatchEnd
        dex
@ball_loop:
        lda     BallFlag,x
        cmp     #$FF
        beq     @next_ball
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
@next_ball:
        dex
        cpx     Tmp0
        bne     @ball_loop
        inc     AnimTimer
        lda     AnimTimer
        cmp     #$04
        bne     @done
        lda     #$00
        sta     AnimTimer
        inc     GameState
@done:
        rts

@too_short:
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
        beq     @active
        rts

@active:
        lda     MatchEnd
        sec
        sbc     MatchStart
        cmp     #$03
        bcc     @too_short
        sta     Tmp0
        lda     BallCount
        sta     OldBallCount
        sec
        sbc     Tmp0
        sta     BallCount
        bne     @balls_left
        lda     #$01
        sta     MainRequest
        inc     Level
        rts

@balls_left:
        jsr     AddScore
        lda     MatchEnd
        cmp     OldBallCount
        beq     @shifted
        ldx     MatchEnd
        ldy     MatchStart
@shift_loop:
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
        bne     @shift_loop
@shifted:
        jsr     MatchEffect_Stub
        lda     #GS_CLOSEGAP
        sta     GameState
        lda     #$06
        jsr     Sound_PlayCh2
        rts

@too_short:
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
        bcc     @add
        lda     LeftoverA
        sec
        sbc     #$08
        sta     LeftoverA
        inc     LeftoverB
        lda     LeftoverB
        cmp     #$0B
        bcc     @add
        lda     #$07
        sta     LeftoverA
        lda     #$0A
        sta     LeftoverB
@add:
        lda     Score
        clc
        adc     Tmp0
        sta     Score
@carry_loop:
        lda     Score
        cmp     #$0A
        bcc     @done
        sec
        sbc     #$0A
        sta     Score
        inc     Score+1
        lda     Score+1
        cmp     #$0A
        bne     @carry_loop
        lda     #$00
        sta     Score+1
        inc     Score+2
        lda     Score+2
        cmp     #$0A
        bne     @carry_loop
        lda     #$00
        sta     Score+2
        inc     Score+3
        jmp     @carry_loop

@done:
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
        bne     @use_obj0
        lda     FX_Obj1+5
        bne     @use_obj1
        rts

@use_obj0:
        lda     #$C8
        sta     FX_Ptr
        lda     #$06
        sta     FX_Ptr+1
        jmp     @start

@use_obj1:
        lda     #$DA
        sta     FX_Ptr
        lda     #$06
        sta     FX_Ptr+1
@start:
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
        bpl     @right
        lda     #$FF
        sta     FX_Dir
        jmp     @set_color

@right:
        lda     #$01
        sta     FX_Dir
@set_color:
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
        beq     @active
        rts

@active:
        ldx     OldBallCount
        dex
@ball_loop:
        lda     BallFlag,x
        cmp     #$FF
        beq     @next_ball
        cpx     BallCount
        bcs     @hide_ball
        cpx     MatchStart
        bcc     @pull_back
        lda     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        sta     PathPos+1
        jmp     @draw_ball

@pull_back:
        lda     BallPosLo,x
        sec
        sbc     #$02
        sta     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        sbc     #$00
        sta     BallPosHi,x
        sta     PathPos+1
@draw_ball:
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
        jmp     @next_ball

@hide_ball:
        lda     #$00
        sta     BallSprTile,x
        lda     #$F0
        sta     BallSprY,x
@next_ball:
        dex
        cpx     #$FF
        bne     @ball_loop
        lda     #$00
        sta     Tmp4
        lda     MatchStart
        beq     @back_to_play
        lda     MatchStart
        cmp     BallCount
        bne     @gap_in_middle
        lda     Level
        clc
        adc     #$20
        sta     Tmp0
        lda     BallsSpawned
        cmp     Tmp0
        bcs     @back_to_play
        lda     #$14
        sta     Tmp2
        sta     Tmp4
        lda     #$00
        sta     Tmp3
        jmp     @check_touch

@gap_in_middle:
        ldx     MatchStart
        lda     BallPosLo,x
        clc
        adc     #$14
        sta     Tmp2
        lda     BallPosHi,x
        adc     #$00
        sta     Tmp3
@check_touch:
        ldx     MatchStart
        dex
        lda     BallPosLo,x
        sta     Tmp0
        lda     BallPosHi,x
        sta     Tmp1
        lda     Tmp3
        cmp     Tmp1
        bne     @done
        lda     Tmp2
        cmp     Tmp0
        bne     @done
        lda     Tmp4
        beq     @recheck
        lda     #$0B
        sta     SpawnTimer
@recheck:
        lda     #GS_FINDMATCH
        sta     GameState
        lda     MatchStart
        sec
        sbc     #$01
        sta     BallIndex
@done:
        rts

@back_to_play:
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
        beq     @active
        rts

@active:
        lda     BallCount
        sec
        sbc     #$01
        tax
@ball_loop:
        lda     BallFlag,x
        cmp     #$FF
        beq     @next_ball
        cpx     BallIndex
        beq     @make_room
        bcc     @make_room
        lda     BallPosLo,x
        sta     PathPos
        lda     BallPosHi,x
        sta     PathPos+1
        jsr     GetPathXY
@visible:
        lda     #$02
        sta     BallSprTile,x
        jmp     @set_sprite

@make_room:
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
        bcc     @visible
        lda     #$00
        sta     BallSprTile,x
@set_sprite:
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
@next_ball:
        dex
        cpx     #$FF
        bne     @ball_loop
        jsr     MoveShotToInsertPoint
        inc     AnimTimer
        lda     AnimTimer
        cmp     #$0B
        beq     @land
        cmp     #$0C
        beq     @finished
        rts

@land:
        ldx     BallIndex
        lda     OAM_Attr
        sta     BallColor,x
        lda     #$00
        sta     BallFlag,x
        lda     #$F0
        sta     OAM_Y
        rts

@finished:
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
        beq     @vertical
        bcc     @move_right
        dec     OAM_X
        jmp     @vertical

@move_right:
        inc     OAM_X
@vertical:
        lda     OAM_Y
        clc
        adc     #$08
        cmp     PathY
        beq     @done
        bcc     @move_down
        dec     OAM_Y
        rts

@move_down:
        inc     OAM_Y
@done:
        rts


; In GS_PLAY, except on frames where the chain just stepped (StepTimer = 0):
; find the first chain ball (from the back) within distance^2 < 160 of
; sprite 0, the shot ball, wherever it is, and insert the shot there.  The
; squares are done with the VT369 ALU.
State_Play_CheckHit:
        lda     GameState
        beq     @active
        rts

@active:
        lda     StepTimer
        bne     @check
        rts

@check:
        lda     BallCount
        sec
        sbc     #$01
        sta     BallIndex
        tax
@ball_loop:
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
        bcs     @miss
        lda     Tmp2
        cmp     #$A0
        bcs     @miss
        jsr     InsertShotBall
        rts

@miss:
        dec     BallIndex
        dex
        cpx     #$FF
        beq     @done
        jmp     @ball_loop

@done:
        rts


ALU_Wait:
        lda     VT_ALU_DIV_LO
        bne     ALU_Wait
        rts


AbsA:
        bpl     @done
        sta     AbsTmp
        lda     #$00
        sec
        sbc     AbsTmp
@done:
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
        beq     @check_front
        lda     BallColor,x
        cmp     OAM_Attr
        bne     @check_front
        lda     #$01
        sta     Tmp0
@check_front:
        ldx     BallIndex
        cpx     #$00
        beq     @choose_side
        dex
        lda     BallColor,x
        cmp     OAM_Attr
        bne     @choose_side
        lda     #$01
        sta     Tmp1
@choose_side:
        lda     Tmp1
        cmp     Tmp0
        beq     @by_distance
        bcc     @behind
        jmp     @insert

@behind:
        inc     BallIndex
        jmp     @insert

@by_distance:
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
        bcc     @insert
        inc     BallIndex
@insert:
        lda     BallIndex
        cmp     BallCount
        beq     @append
        inc     BallCount
        lda     BallCount
        sec
        sbc     #$02
        tax
@shift_loop:
        cpx     #$FF
        beq     @start_insert
        cpx     BallIndex
        bcc     @start_insert
        lda     BallPosLo,x
        sta     BallPosLo+1,x
        lda     BallPosHi,x
        sta     BallPosHi+1,x
        lda     BallColor,x
        sta     BallColor+1,x
        lda     BallFlag,x
        sta     BallFlag+1,x
        dex
        jmp     @shift_loop

@start_insert:
        lda     #GS_INSERT
        sta     GameState
        lda     #$05
        jsr     Sound_PlayCh2
        ldx     BallIndex
        lda     #$00
        sta     BallFlag,x
        rts

@append:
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
        beq     @on_shooter
        cmp     #$01
        beq     @flying
        cmp     #$02
        beq     @on_shooter
        rts

@on_shooter:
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

@flying:
        lda     GameState
        bne     @done
        lda     OAM_Y
        sec
        sbc     #$03
        sta     OAM_Y
        cmp     #$F0
        bcc     @done
        lda     #$02
        sta     ShotState
        jsr     PickNextColor
@done:
        rts


; Random colour 0-3 for the next shot; with fewer than 6 balls left only
; colours that are still in the chain.
PickNextColor:
        lda     BallCount
        cmp     #$06
        bcc     @pick
        jsr     Random
        lda     RandomSeed
        and     #$03
        sta     NextColor
        rts

@pick:
        jsr     Random
        lda     RandomSeed
        and     #$03
        sta     Tmp0
        ldx     #$00
@search:
        cmp     BallColor,x
        beq     @found
        inx
        cpx     BallCount
        bne     @search
        jmp     @pick

@found:
        lda     Tmp0
        sta     NextColor
        rts


; Move the shooter with Left/Right, fire with A or B, draw it.  Firing is
; not possible while StepDelay is still 1 (the fast roll-in).
UpdateShooter:
        lda     Joy1
        and     #$01
        beq     @check_left
        lda     ShooterX+1
        bne     @move_right
        lda     ShooterX
        cmp     #$E0
        bcs     @check_left
@move_right:
        lda     ShooterX
        clc
        adc     #$02
        sta     ShooterX
        lda     ShooterX+1
        adc     #$00
        and     #$01
        sta     ShooterX+1
@check_left:
        lda     Joy1
        and     #$02
        beq     @check_fire
        lda     ShooterX
        cmp     #$04
        bcc     @check_fire
        lda     ShooterX
        sec
        sbc     #$02
        sta     ShooterX
        lda     ShooterX+1
        sbc     #$00
        and     #$01
        sta     ShooterX+1
@check_fire:
        lda     StepDelay
        cmp     #$01
        beq     @draw
        lda     ShotState
        bne     @check_release
        lda     Joy1
        and     #$C0
        beq     @check_release
        lda     #$01
        sta     ShotState
        lda     #$04
        jsr     Sound_PlayCh2
@check_release:
        lda     ShotState
        cmp     #$02
        bne     @draw
        lda     Joy1
        and     #$C0
        bne     @draw
        lda     #$00
        sta     ShotState
@draw:
        lda     #<MSpr_Shooter
        sta     MSpr_Ptr
        lda     #>MSpr_Shooter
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
        beq     @active
        rts

@active:
        lda     SndMB_Active
        and     #$04
        bne     @move
        lda     #$08
        jsr     Sound_PlayCh2
@move:
        lda     BallCount
        sec
        sbc     #$01
        tax
@ball_loop:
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
        beq     @compare_low
        bcs     @on_path
        jmp     @past_end

@compare_low:
        lda     PathEnd
        cmp     PathPos
        bcs     @on_path
@past_end:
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
        bne     @not_last
        lda     #$02
        sta     MainRequest
        rts

@not_last:
        dex
        jmp     @next_ball

@on_path:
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
@next_ball:
        dex
        cpx     #$FF
        beq     @done
        jmp     @ball_loop

@done:
        rts


; Every StepDelay frames move the chain forward by 2; every 11 steps a new
; ball enters (until Level + 32 balls); the chain speeds up (StepDelay)
; from 1 to 8.  If a ball passes PathEnd: GS_LOSE.
State_Play_MoveChain:
        lda     GameState
        cmp     #GS_PLAY
        beq     @active
        rts

@active:
        inc     StepTimer
        lda     StepTimer
        cmp     StepDelay
        beq     @step
        rts

@step:
        lda     #$00
        sta     StepTimer
        inc     SpawnTimer
        lda     BallCount
        sec
        sbc     #$01
        tax
@ball_loop:
        lda     BallFlag,x
        cmp     #$FF
        beq     @next_ball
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
        beq     @compare_low
        bcs     @on_path
        jmp     @reached_end

@compare_low:
        lda     PathEnd
        cmp     PathPos
        bcs     @on_path
@reached_end:
        lda     #GS_LOSE
        sta     GameState
        rts

@on_path:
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
@next_ball:
        dex
        cpx     #$FF
        bne     @ball_loop
        lda     SpawnTimer
        cmp     #$0B
        bcc     @done
        lda     Level
        clc
        adc     #$20
        sta     Tmp0
        lda     BallsSpawned
        cmp     Tmp0
        bcs     @done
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
        bcc     @done
        lda     StepDelay
        cmp     #$08
        bcs     @done
        inc     StepDelay
@done:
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

PathBaseTable:                          ; path table address at $8000 (2 bytes per step)
        .word   $8000 + (Path0 & $1FFF), $8000 + (Path1 & $1FFF)
        .word   $8000 + (Path2 & $1FFF), $8000 + (Path3 & $1FFF)
PathBankTable:                          ; 8 KiB bank mapped at $8000 (+1 at $A000)
        .word   Path0 >> 13, Path1 >> 13, Path2 >> 13, Path3 >> 13
PathEndTable:                           ; path length per stage (in PathPos units)
        .word   $0620, $07CC, $072C, $0820

MSpr_Shooter:                           ; the shooter, 3 sprites wide
        .byte   $05,$00, $06,$00, $07,$00, MS_END,MS_END


ReadJoypad:
        ldx     #$00
        inx
        stx     JOY1
        dex
        stx     JOY1
        ldx     #$08
@bit_loop:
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
        bne     @bit_loop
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
        bne     @planar
        lda     MSpr_X
        sta     MSpr_RowX
@cell_4byte:
        ldy     #$00
        lda     (MSpr_Ptr),y
        cmp     #$FD
        beq     @skip_4byte
        cmp     #$FE
        beq     @row_4byte
        cmp     #$FF
        beq     @hide_4byte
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
@skip_4byte:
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
        jmp     @cell_4byte

@row_4byte:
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
        jmp     @cell_4byte

@hide_4byte:
        cpx     MSpr_EndSlot
        bcs     @done_4byte
        lda     #$F0
        sta     OAM_Y,x
        inx
        inx
        inx
        inx
        bne     @hide_4byte
@done_4byte:
        rts

@planar:
        lda     MSpr_X
        sta     MSpr_RowX
        lda     MSpr_X+1
        sta     MSpr_RowX+1
@cell:
        cpx     #$80
        bcc     @read_cell
        rts

@read_cell:
        ldy     #$01
        lda     (MSpr_Ptr),y
        cmp     #$FD
        beq     @next_column
        cmp     #$FE
        beq     @next_row
        cmp     #$FF
        beq     @hide_rest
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
@next_column:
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
        jmp     @cell

@next_row:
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
        jmp     @cell

@hide_rest:
        cpx     MSpr_EndSlot
        bcs     @done
        lda     #$F0
        sta     OAM_Y,x
        inx
        jmp     @hide_rest

@done:
        rts


; OAM DMA: page 2, and page 3 too in 512-byte OAM mode.
UploadOAM:
        lda     OAMDMASelect
        asl     a
        tax
        lda     SprTileBankTable,x
        sta     VT_SPRBASE_LO
        lda     SprTileBankTable+1,x
        sta     VT_SPRBASE_HI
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
        beq     @done
        inx
        stx     OAMDMA
@done:
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_SetupSplitIRQ:
        sta     VT_TIMER_IRQOFF
        lda     IRQSplitTotal
        beq     @done
        lda     #$00
        sta     IRQSplitCount
        lda     ScreenIndex
        asl     a
        tax
        lda     BGTileBankTable,x
        sta     VT_BGBASE_LO
        lda     BGTileBankTable+1,x
        sta     VT_BGBASE_HI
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
@done:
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
        beq     @done
        inc     IRQSplitCount
        lda     ScreenIndex
        asl     a
        tax
        lda     IRQSplitCount
        asl     a
        asl     a
        asl     a
        clc
        adc     BGTileBankTable,x
        sta     VT_BGBASE_LO
        lda     BGTileBankTable+1,x
        sta     VT_BGBASE_HI
        lda     IRQSplitCount
        cmp     IRQSplitTotal
        beq     @done
        ldy     IRQSplitCount
        lda     (IRQSplitPtr),y
        sta     VT_TIMER_LO
        sta     VT_TIMER_LOAD
        sta     VT_TIMER_IRQON
@done:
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
        lda     BGTileBankTable,x
        sta     VT_BGBASE_LO
        lda     BGTileBankTable+1,x
        sta     VT_BGBASE_HI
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
@loop:
        sta     ZeroPage,x
        sta     FreeRAM_0400,x
        sta     FreeRAM_0400+$100,x
        sta     FreeRAM_0400+$200,x
        sta     FreeRAM_0400+$300,x
        sta     BallPosLo,x
        sta     BallPosHi,x
        sta     BallColor,x
        sta     BallFlag,x
        sta     FreeRAM_0C00,x
        sta     FreeRAM_0C00+$100,x
        sta     FreeRAM_0C00+$200,x
        inx
        bne     @loop
        rts


ClearRAM3000AndOAM:
        ldx     #$00
        txa
@clear_window:
        sta     VT_NTWIN,x
        sta     VT_NTWIN+$100,x
        sta     VT_NTWIN+$200,x
        sta     VT_NTWIN+$300,x
        sta     VT_NTWIN+$400,x
        sta     VT_NTWIN+$500,x
        sta     VT_NTWIN+$600,x
        sta     VT_NTWIN+$700,x
        sta     VT_NTWIN+$800,x
        sta     VT_NTWIN+$900,x
        sta     VT_NTWIN+$A00,x
        sta     VT_NTWIN+$B00,x
        sta     VT_NTWIN+$C00,x
        sta     VT_NTWIN+$D00,x
        sta     VT_NTWIN+$E00,x
        sta     VT_NTWIN+$F00,x
        inx
        bne     @clear_window
        lda     #$00
        sta     OAMADDR_HI
        sta     OAMADDR
        lda     #$F0
@clear_oam:
        sta     OAMDATA
        sta     OAMDATA
        sta     OAMDATA
        sta     OAMDATA
        inx
        cpx     #$80
        bcc     @clear_oam
        rts


ClearShadowOAM:
        ldx     #$00
@loop:
        lda     #$F0
        sta     OAM_Y,x
        sta     OAM_Tile,x
        sta     OAM_Attr,x
        sta     OAM_X,x
        inx
        cpx     #$80
        bcc     @loop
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
@wait_set:
        lda     PPUCTRL
        bpl     @wait_set
        rts


; UNUSED: waits until the NMI frame counter $14 changes.
unused_WaitFrame:
        lda     FrameCounter
@wait:
        cmp     FrameCounter
        beq     @wait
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
@copy:
        lda     InterruptJumpTable,x
        sta     NMI_Trampoline,y
        inx
        iny
        cpy     #$03
        bcc     @copy
        rts


SetIRQHandler:
        sta     IRQ_Trampoline
        asl     a
        clc
        adc     IRQ_Trampoline
        tax
        ldy     #$00
@copy:
        lda     InterruptJumpTable+3,x
        sta     IRQ_Trampoline,y
        inx
        iny
        cpy     #$03
        bcc     @copy
        rts

; JMP stubs copied to RAM by SetNMIHandler / SetIRQHandler.  Index n uses
; InterruptJumpTable+3n (NMI) and InterruptJumpTable+3+3n (IRQ); the game
; only ever uses index 0.
InterruptJumpTable:
        .byte   $4C                     ; JMP NMI   (index 0, NMI)
        .addr   NMI
        .byte   $4C                     ; JMP IRQ   (index 0, IRQ)
        .addr   IRQ
IRQSplitPtrTable:                       ; per ScreenIndex: scanline list (all the same)
        .addr   IRQSplitList, IRQSplitList, IRQSplitList, IRQSplitList
        .addr   IRQSplitList, IRQSplitList, IRQSplitList, IRQSplitList
        .addr   IRQSplitList, IRQSplitList, IRQSplitList, IRQSplitList
        .addr   IRQSplitList
IRQSplitList:                           ; scanline of the (never used) raster split
        .byte   $8F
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
; Per-stage data locations (see docs/data_formats.md), computed from the
; data labels in prg_data.s: the bank to map at $8000 is label >> 13, the
; CPU address there is $8000 + (label & $1FFF).  Each DMA copies 256-byte blocks.
BGTileBankTable:                        ; background tile base ($2020/$2021), 8 KiB banks
        .word   Gfx_Stage0Tiles >> 13, Gfx_Stage1Tiles >> 13
        .word   Gfx_Stage2Tiles >> 13, Gfx_Stage3Tiles >> 13
PaletteBankTable:
        .word   Pal_Stage0 >> 13, Pal_Stage1 >> 13, Pal_Stage2 >> 13, Pal_Stage3 >> 13
PaletteSrcTable:                        ; background palette -> PPU $3C00 (512 bytes copied)
        .word   $8000 + (Pal_Stage0 & $1FFF), $8000 + (Pal_Stage1 & $1FFF)
        .word   $8000 + (Pal_Stage2 & $1FFF), $8000 + (Pal_Stage3 & $1FFF)
NametableBankTable:
        .word   NT_Stage0 >> 13, NT_Stage1 >> 13, NT_Stage2 >> 13, NT_Stage3 >> 13
NametableSrcTable:                      ; nametable + attributes -> PPU $2000 (1 KiB)
        .word   $8000 + (NT_Stage0 & $1FFF), $8000 + (NT_Stage1 & $1FFF)
        .word   $8000 + (NT_Stage2 & $1FFF), $8000 + (NT_Stage3 & $1FFF)
Palette2Table:                          ; sprite palette -> PPU $3E00 (512 bytes copied)
        .word   Pal_Sprites >> 13
        .word   $8000 + (Pal_Sprites & $1FFF)
SprTileBankTable:                       ; sprite tile base ($2022/$2023), 8 KiB banks;
        .word   Gfx_Sprites >> 13       ; one entry, OAMDMASelect is always 0
SndCPU_Vectors:                         ; -> sound CPU $1FF4-$1FFF
        .addr   Snd_NMI, Snd_NMI        ; $1FF4, $1FF6: not used by a 6502
        .addr   Snd_IRQ                 ; $1FF8: IRQ (sample timer)
        .addr   Snd_NMI                 ; $1FFA: NMI
        .addr   Snd_Boot                ; $1FFC: reset
        .addr   Snd_NMI                 ; $1FFE: IRQ/BRK

; The sound CPU boot stub and driver follow here in ROM ($D438-$D857);
; they are in src/sndcpu.s (segments SNDBOOT_NOCRYPT and SNDDRV_NOCRYPT).
