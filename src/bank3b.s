; ============================================================================
; PRG bank $3B (ROM $76000-$77FFF), mapped at CPU $6000-$7FFF
; ============================================================================

.include "vt369.inc"
.include "ram.inc"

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


; Play sample A on channel X (waits for the sound CPU to acknowledge).
; Only the 24-bit sample address (bytes 0-2 of the SampleTable entry) is used.
Sound_Play:
        pha
        lda     $48F6
L_6050:
        nop
        cmp     $48F6
        beq     L_6050
        lda     #$00
        sta     $484F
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
        sta     $4830,x
        sta     $4860,x
        iny
        lda     SampleTable,y
        sta     $4831,x
        sta     $4861,x
        iny
        lda     SampleTable,y
        sta     $4832,x
        sta     $4862,x
        txa
        asl     a
        tax
        lda     #$00
        sta     $4803,x
        sta     $4804,x
        lda     #$30
        sta     $4805,x
        pla
        tax
        lda     SampleTable+2,y
        sta     $48FC,x
        lda     $4828,x
        pha
        ora     $484C
        sta     $484C
L_60A5:
        lda     $484C
        and     $484D
        and     $4828,x
        beq     L_60A5
        pla
        eor     #$0F
        and     $484C
        sta     $484C
        rts


; ----------------------------------------------------------------------------
; UNUSED: nothing in the game refers to this code.
; ----------------------------------------------------------------------------

unused_Sound_Stop:
        lda     #$00
        sta     $48FC,x
        lda     $4828,x
        pha
        ora     $484E
        sta     $484E
L_60C9:
        lda     $484D
        and     $4828,x
        bne     L_60C9
        pla
        eor     #$0F
        and     $484E
        sta     $484E
        rts


unused_Sound_IsPlaying:
        lda     $4828,x
        and     $484D
        rts

; ---- end of unused code ----


; Initialise the sound CPU: clear the mailbox in shared RAM ($48xx), upload
; the driver (Sound_UploadDriver) and start the sound CPU ($4162 = $0D).
Sound_Init:
        lda     #$FA
        sta     $483F
        lda     #$C2
        sta     $483B
        lda     #$04
        sta     $2102
        lda     #$00
        sta     $484C
        sta     $484D
        sta     $4837
        sta     $4820
        sta     $4821
        sta     $4822
        sta     $4823
        sta     $4824
        sta     $4825
        sta     $4826
        sta     $4827
        sta     $484E
        sta     $4854
        ldx     #$00
        sec
        lda     #$00
L_611F:
        rol     a
        sta     $4828,x
        inx
        cpx     #$08
        bne     L_611F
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
        sta     $4802,x
        rts

        .byte   $06,$38,$B4,$06,$2C,$B4


Sound_UploadDriver:
        ldx     #$00
        ldy     #$00
L_6146:
        lda     SndCPU_Program,y
        sta     $4900,x
        lda     SndCPU_Program+$100,y
        sta     $4A00,x
        lda     SndCPU_Program+$200,y
        sta     $4B00,x
        lda     SndCPU_Program+$300,y
        sta     $4C00,x
        inx
        iny
        bne     L_6146
        ldx     #$00
        ldy     #$00
L_6166:
        lda     SndCPU_BootStub,y
        sta     $4F60,x
        inx
        iny
        cpx     #$A0
        bne     L_6166
        ldx     #$00
        ldy     #$00
L_6176:
        lda     SndCPU_Vectors,y
        sta     $4FF4,x
        inx
        iny
        cpx     #$0C
        bne     L_6176
        rts

        .byte   $AD,$54,$48,$60
; 9 ADPCM samples, 8 bytes per entry, but only bytes 0-2 (24-bit ROM address
; of the sample, in banks $21-$31) are read; bytes 3-7 are always 0 and the
; last entry is cut to its 3 used bytes.  All 9 samples are played.
SampleTable:
        .byte   $00,$20,$04,$00,$01,$00,$00,$00,$D1,$EF,$04,$00,$01,$00,$00,$00
        .byte   $3B,$CC,$05,$00,$00,$00,$00,$00,$4C,$DA,$05,$00,$00,$00,$00,$00
        .byte   $F8,$FC,$05,$00,$00,$00,$00,$00,$6B,$03,$06,$00,$00,$00,$00,$00
        .byte   $F7,$09,$06,$00,$00,$00,$00,$00,$C3,$16,$06,$00,$00,$00,$00,$00
        .byte   $28,$30,$06

; $61CA-$7FFF: zero fill (unused space)
        .res    $1E36, $00
