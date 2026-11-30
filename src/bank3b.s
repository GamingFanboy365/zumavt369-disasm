; ============================================================================
; PRG bank $3B (ROM $76000-$77FFF), mapped at CPU $6000-$7FFF
; ============================================================================

.include "vt369.inc"
.include "ram.inc"
.include "sound.inc"

.segment "BANK3B"


Sound_PlayCh0:
        ldx     #$00
        jsr     Sound_Play
        ldx     #$00
        lda     #$7F
        jsr     Sound_SetVolume
        rts


Sound_PlayCh1:
        ldx     #$01
        jsr     Sound_Play
        ldx     #$01
        lda     #$7F
        jsr     Sound_SetVolume
        rts


Sound_PlayCh2:
        ldx     #$02
        jsr     Sound_Play
        ldx     #$02
        lda     #$7F
        jsr     Sound_SetVolume
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_Sound_PlayCh3:
        ldx     #$03
        jsr     Sound_Play
        ldx     #$03
        lda     #$7F
        jsr     Sound_SetVolume
        rts


unused_Sound_StopCh0:
        ldx     #$00
        jsr     unused_Sound_Stop
        rts


unused_Sound_StopCh1:
        ldx     #$01
        jsr     unused_Sound_Stop
        rts


unused_Sound_StopCh2:
        ldx     #$02
        jsr     unused_Sound_Stop
        rts


unused_Sound_StopCh3:
        ldx     #$03
        jsr     unused_Sound_Stop
        rts

; ---- end of unused code ----


; Play sample A on channel X:
; 1. wait for the next sound tick, so the driver is not in the middle of an IRQ
; 2. set the channel's current and start address from SampleTable, reset its
;    ADPCM state (outputs 0, position 48 = read a frame header first)
; 3. set the loop flag from byte 4 of the entry
; 4. raise the channel's Start bit, wait until the driver reports it Active,
;    then drop the Start bit again (the driver starts channels on a 0->1 edge)
Sound_Play:
        pha
        lda     SndMB_Tick
Sound_Play_WaitTick:
        nop
        cmp     SndMB_Tick
        beq     Sound_Play_WaitTick
        lda     #$00
        sta     SndMB_Unused4F
        pla
        clc
        asl     a
        asl     a
        asl     a
        tay
        txa
        pha
        asl     a
        asl     a
        tax
        lda     SampleTable,y
        sta     SndMB_CurAddr,x
        sta     SndMB_StartAddr,x
        iny
        lda     SampleTable,y
        sta     SndMB_CurAddr+1,x
        sta     SndMB_StartAddr+1,x
        iny
        lda     SampleTable,y
        sta     SndMB_CurAddr+2,x
        sta     SndMB_StartAddr+2,x
        txa
        asl     a
        tax
        lda     #$00
        sta     SndMB_ADPCM+3,x
        sta     SndMB_ADPCM+4,x
        lda     #$30
        sta     SndMB_ADPCM+5,x
        pla
        tax
        lda     SampleTable+2,y         ; Y = entry + 2 here, so this is byte 4
        sta     SndMB_Loop,x
        lda     SndMB_ChanBit,x
        pha
        ora     SndMB_Start
        sta     SndMB_Start
Sound_Play_WaitStarted:
        lda     SndMB_Start
        and     SndMB_Active
        and     SndMB_ChanBit,x
        beq     Sound_Play_WaitStarted
        pla
        eor     #$0F
        and     SndMB_Start
        sta     SndMB_Start
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_Sound_Stop:
        lda     #$00
        sta     SndMB_Loop,x
        lda     SndMB_ChanBit,x
        pha
        ora     SndMB_Stop
        sta     SndMB_Stop
@wait_stopped:
        lda     SndMB_Active
        and     SndMB_ChanBit,x
        bne     @wait_stopped
        pla
        eor     #$0F
        and     SndMB_Stop
        sta     SndMB_Stop
        rts


unused_Sound_IsPlaying:
        lda     SndMB_ChanBit,x
        and     SndMB_Active
        rts

; ---- end of unused code ----


; Initialise the sound CPU: clear the mailbox in shared RAM ($48xx), upload
; the driver (Sound_UploadDriver) and start the sound CPU ($4162 = $0D).
Sound_Init:
        lda     #$FA
        sta     SndMB_PeriodHi
        lda     #$C2
        sta     SndMB_PeriodLo
        lda     #$04
        sta     VT_2102
        lda     #$00
        sta     SndMB_Start
        sta     SndMB_Active
        sta     SndMB_Unused37
        sta     SndMB_Out
        sta     SndMB_Out+1
        sta     SndMB_Out+2
        sta     SndMB_Out+3
        sta     SndMB_Out+4
        sta     SndMB_Out+5
        sta     SndMB_Out+6
        sta     SndMB_Out+7
        sta     SndMB_Stop
        sta     SndMB_Status54
        ldx     #$00
        sec
        lda     #$00
@bit_loop:
        rol     a
        sta     SndMB_ChanBit,x
        inx
        cpx     #$08
        bne     @bit_loop
        jsr     Sound_UploadDriver
        lda     #$0D
        sta     VT_SNDCPU_CTRL
        rts


Sound_SetVolume:
        tay
        txa
        asl     a
        asl     a
        asl     a
        tax
        tya
        sta     SndMB_ADPCM+2,x
        rts

; Unused data: 6 bytes nothing refers to (two ADPCM-frame-like triplets?)
        .byte   $06,$38,$B4,$06,$2C,$B4


Sound_UploadDriver:
        ldx     #$00
        ldy     #$00
@copy_driver:
        lda     SndCPU_Program,y
        sta     SndMB_Code,x
        lda     SndCPU_Program+$100,y
        sta     SndMB_Code+$100,x
        lda     SndCPU_Program+$200,y
        sta     SndMB_Code+$200,x
        lda     SndCPU_Program+$300,y
        sta     SndMB_Code+$300,x
        inx
        iny
        bne     @copy_driver
        ldx     #$00
        ldy     #$00
@copy_boot:
        lda     SndCPU_BootStub,y
        sta     SndMB_Boot,x
        inx
        iny
        cpx     #$A0
        bne     @copy_boot
        ldx     #$00
        ldy     #$00
@copy_vectors:
        lda     SndCPU_Vectors,y
        sta     SndMB_Vectors,x
        inx
        iny
        cpx     #$0C
        bne     @copy_vectors
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_Sound_GetStatus54:
        lda     SndMB_Status54          ; the driver never writes this
        rts

; ---- end of unused code ----

; 9 ADPCM samples, 8 bytes per entry:
;   bytes 0-2  24-bit ROM address of the sample (banks $21-$31)
;   byte  4    loop flag (-> SndMB_Loop): samples 0 and 1, the music, loop
;   bytes 3, 5-7  always 0, never read
; The last entry is cut short after its address; its loop byte is read from
; whatever follows (zero fill).  All 9 samples are played.
SampleTable:
        .faraddr Sample0
        .byte   $00, $01, $00, $00, $00   ; -, loop flag, -, -, -
        .faraddr Sample1
        .byte   $00, $01, $00, $00, $00   ; -, loop flag, -, -, -
        .faraddr Sample2
        .byte   $00, $00, $00, $00, $00   ; -, loop flag, -, -, -
        .faraddr Sample3
        .byte   $00, $00, $00, $00, $00   ; -, loop flag, -, -, -
        .faraddr Sample4
        .byte   $00, $00, $00, $00, $00   ; -, loop flag, -, -, -
        .faraddr Sample5
        .byte   $00, $00, $00, $00, $00   ; -, loop flag, -, -, -
        .faraddr Sample6
        .byte   $00, $00, $00, $00, $00   ; -, loop flag, -, -, -
        .faraddr Sample7
        .byte   $00, $00, $00, $00, $00   ; -, loop flag, -, -, -
        .faraddr Sample8                 ; last entry: its loop flag is read from
                                        ; the zero fill that follows

; The rest of the bank ($61CA-$7FFF in the original) is unused; ld65 fills
; it with zeros (fill = yes in zuma.cfg).
