; ============================================================================
; Sound CPU driver (runs on the VT369's second 6502, NOT encrypted)
;
; Stored in PRG bank $3E right after the main program:
;   SNDBOOT_NOCRYPT  ROM $7D438 (CPU $D438), 32 bytes, runs at sound CPU $1F60
;   SNDDRV_NOCRYPT   ROM $7D458 (CPU $D458), 1 KiB,   runs at sound CPU $0200
; Sound_UploadDriver (bank3b.s) copies the boot stub (plus the 128 bytes
; after it, which are not needed) to shared RAM $4F60, the driver to $4900
; and SndCPU_Vectors to $4FF4.  Writing $0D to $4162 then starts the sound CPU
; at Snd_Boot, which moves the driver to $0200.
;
; The driver plays up to 4 ADPCM samples straight from PRG ROM.  The main
; CPU controls it through the shared RAM described in include/sound.inc:
; it sets a channel's start address (Snd_StartAddr), position, volume and
; loop flag, then sets the channel's bit in Snd_Start.
;
; Register meanings and the ADPCM format come from the NintendulatorNRS /
; Furbtendulator sound CPU core; the emulator's high-level sound emulation
; recognises this driver by its IRQ vector ($02A0).
; ============================================================================

.include "sound.inc"

.segment "SNDBOOT_NOCRYPT"

; Boot stub (sound CPU reset vector).  The main CPU has put the driver at
; $1900-$1CFF; copy it to $0200-$05FF and start it.

Snd_Boot:
        ldx     #$00

Snd_Boot_Copy:
        lda     Snd_Code,x
        sta     Snd_FetchCh0,x
        lda     Snd_Code+$100,x
        sta     Snd_DriverStart+$100,x
        lda     Snd_Code+$200,x
        sta     Snd_DriverStart+$200,x
        lda     Snd_Code+$300,x
        sta     Snd_DriverStart+$300,x
        inx
        bne     Snd_Boot_Copy
        jmp     Snd_Reset


.segment "SNDDRV_NOCRYPT"

; Fetch sample bytes for channel n (one routine per channel, identical apart
; from the addresses).  X = number of bytes to fetch (1 or 2).  Advances
; Snd_CurAddr+4n by X and returns the first byte in X and the second in A,
; read straight from PRG ROM through the data bank (ldaxd).

Snd_DriverStart:
Snd_FetchCh0:
        lda     Snd_CurAddr
        sta     SndPtr
        clc
        adx     Snd_CurAddr
        stx     Snd_CurAddr
        lda     Snd_CurAddr+1
        sta     SndPtr+1
        adc     #$00
        sta     Snd_CurAddr+1
        lda     Snd_CurAddr+2
        tad
        adc     #$00
        sta     Snd_CurAddr+2
        ldy     #$00
        ldaxd   SndPtr
        tax
        iny
        ldaxd   SndPtr
        rts


Snd_FetchCh1:
        lda     Snd_CurAddr+4
        sta     SndPtr
        clc
        adx     Snd_CurAddr+4
        stx     Snd_CurAddr+4
        lda     Snd_CurAddr+5
        sta     SndPtr+1
        adc     #$00
        sta     Snd_CurAddr+5
        lda     Snd_CurAddr+6
        tad
        adc     #$00
        sta     Snd_CurAddr+6
        ldy     #$00
        ldaxd   SndPtr
        tax
        iny
        ldaxd   SndPtr
        rts


Snd_FetchCh2:
        lda     Snd_CurAddr+8
        sta     SndPtr
        clc
        adx     Snd_CurAddr+8
        stx     Snd_CurAddr+8
        lda     Snd_CurAddr+9
        sta     SndPtr+1
        adc     #$00
        sta     Snd_CurAddr+9
        lda     Snd_CurAddr+10
        tad
        adc     #$00
        sta     Snd_CurAddr+10
        ldy     #$00
        ldaxd   SndPtr
        tax
        iny
        ldaxd   SndPtr
        rts


Snd_FetchCh3:
        lda     Snd_CurAddr+12
        sta     SndPtr
        clc
        adx     Snd_CurAddr+12
        stx     Snd_CurAddr+12
        lda     Snd_CurAddr+13
        sta     SndPtr+1
        adc     #$00
        sta     Snd_CurAddr+13
        lda     Snd_CurAddr+14
        tad
        adc     #$00
        sta     Snd_CurAddr+14
        ldy     #$00
        ldaxd   SndPtr
        tax
        iny
        ldaxd   SndPtr
        rts


; Sample-rate timer IRQ: one output sample.
; 1. Channels whose Snd_Start bit just went from 0 to 1 become active.
; 2. For each active channel: honour Snd_Stop; at a frame boundary (position
;    48) fetch the 2-byte frame header, where $FF = end of sample; in the
;    middle of a frame fetch one more data byte every 2 nibbles; then let the
;    hardware decoder ($2400) produce the next value into Snd_Out+2n.
; 3. Mix the four outputs and write the DAC.

Snd_IRQ:
        pha
        phx
        phy
        tda
        pha
        lda     Snd_Start
        sta     Snd_Temp46
        eor     Snd_PrevStart
        and     Snd_Temp46
        ora     Snd_Active
        sta     Snd_Active
        ldy     Snd_Temp46
        sty     Snd_PrevStart
        sta     Snd_Temp46
        lda     #$98
        sta     SND_ADPCM_HI

Snd_IRQ_Ch0:
        lsr     Snd_Temp46
        bcc     Snd_IRQ_Ch1
        lda     Snd_Stop
        and     #$01
        bne     snd_ch0_end
        lda     Snd_ADPCM+5
        cmp     #$30
        bne     snd_ch0_midframe
        ldx     #$02
        jsr     Snd_FetchCh0
        cpx     #$FF
        bne     snd_ch0_newframe
snd_ch0_end:
        lda     #$0E
        and     Snd_Active
        sta     Snd_Active
        jmp     Snd_IRQ_Ch1

snd_ch0_newframe:
        stx     Snd_ADPCM
        sta     Snd_ADPCM+1
        jmp     snd_ch0_decode

snd_ch0_midframe:
        and     #$01
        bne     snd_ch0_decode
        ldx     #$01
        jsr     Snd_FetchCh0
        stx     Snd_ADPCM+1
snd_ch0_decode:
        lda     #$00
        sta     SND_ADPCM_LO
snd_ch0_wait:
        lda     SND_ADPCM_BUSY
        bne     snd_ch0_wait
        lda     Snd_Mute
        bne     snd_ch0_mute
        lda     SND_ADPCM_OUTHI
        sta     Snd_Out+1
        lda     SND_ADPCM_OUTLO
        sta     Snd_Out
        jmp     Snd_IRQ_Ch1

snd_ch0_mute:
        lda     #$00
        sta     Snd_Out+1
        sta     Snd_Out

Snd_IRQ_Ch1:
        lsr     Snd_Temp46
        bcc     Snd_IRQ_Ch2
        lda     Snd_Stop
        and     #$02
        bne     snd_ch1_end
        lda     Snd_ADPCM+13
        cmp     #$30
        bne     snd_ch1_midframe
        ldx     #$02
        jsr     Snd_FetchCh1
        cpx     #$FF
        bne     snd_ch1_newframe
snd_ch1_end:
        lda     #$0D
        and     Snd_Active
        sta     Snd_Active
        jmp     Snd_IRQ_Ch2

snd_ch1_newframe:
        stx     Snd_ADPCM+8
        sta     Snd_ADPCM+9
        jmp     snd_ch1_decode

snd_ch1_midframe:
        and     #$01
        bne     snd_ch1_decode
        ldx     #$01
        jsr     Snd_FetchCh1
        stx     Snd_ADPCM+9
snd_ch1_decode:
        lda     #$08
        sta     SND_ADPCM_LO
snd_ch1_wait:
        lda     SND_ADPCM_BUSY
        bne     snd_ch1_wait
        lda     Snd_Mute+1
        bne     snd_ch1_mute
        lda     SND_ADPCM_OUTHI
        sta     Snd_Out+3
        lda     SND_ADPCM_OUTLO
        sta     Snd_Out+2
        jmp     Snd_IRQ_Ch2

snd_ch1_mute:
        lda     #$00
        sta     Snd_Out+3
        sta     Snd_Out+2

Snd_IRQ_Ch2:
        lsr     Snd_Temp46
        bcc     Snd_IRQ_Ch3
        lda     Snd_Stop
        and     #$04
        bne     snd_ch2_end
        lda     Snd_ADPCM+$15
        cmp     #$30
        bne     snd_ch2_midframe
        ldx     #$02
        jsr     Snd_FetchCh2
        cpx     #$FF
        bne     snd_ch2_newframe
snd_ch2_end:
        lda     #$0B
        and     Snd_Active
        sta     Snd_Active
        jmp     Snd_IRQ_Ch3

snd_ch2_newframe:
        stx     Snd_ADPCM+$10
        sta     Snd_ADPCM+$11
        jmp     snd_ch2_decode

snd_ch2_midframe:
        and     #$01
        bne     snd_ch2_decode
        ldx     #$01
        jsr     Snd_FetchCh2
        stx     Snd_ADPCM+$11
snd_ch2_decode:
        lda     #$10
        sta     SND_ADPCM_LO
snd_ch2_wait:
        lda     SND_ADPCM_BUSY
        bne     snd_ch2_wait
        lda     Snd_Mute+2
        bne     snd_ch2_mute
        lda     SND_ADPCM_OUTHI
        sta     Snd_Out+5
        lda     SND_ADPCM_OUTLO
        sta     Snd_Out+4
        jmp     Snd_IRQ_Ch3

snd_ch2_mute:
        lda     #$00
        sta     Snd_Out+5
        sta     Snd_Out+4

Snd_IRQ_Ch3:
        lsr     Snd_Temp46
        bcc     Snd_MixOutput
        lda     Snd_Stop
        and     #$08
        bne     snd_ch3_end
        lda     Snd_ADPCM+$1D
        cmp     #$30
        bne     snd_ch3_midframe
        ldx     #$02
        jsr     Snd_FetchCh3
        cpx     #$FF
        bne     snd_ch3_newframe
snd_ch3_end:
        lda     #$07
        and     Snd_Active
        sta     Snd_Active
        jmp     Snd_MixOutput

snd_ch3_newframe:
        stx     Snd_ADPCM+$18
        sta     Snd_ADPCM+$19
        jmp     snd_ch3_decode

snd_ch3_midframe:
        and     #$01
        bne     snd_ch3_decode
        ldx     #$01
        jsr     Snd_FetchCh3
        stx     Snd_ADPCM+$19
snd_ch3_decode:
        lda     #$18
        sta     SND_ADPCM_LO
snd_ch3_wait:
        lda     SND_ADPCM_BUSY
        bne     snd_ch3_wait
        lda     Snd_Mute+3
        bne     snd_ch3_mute
        lda     SND_ADPCM_OUTHI
        sta     Snd_Out+7
        lda     SND_ADPCM_OUTLO
        sta     Snd_Out+6
        jmp     Snd_MixOutput

snd_ch3_mute:
        lda     #$00
        sta     Snd_Out+7
        sta     Snd_Out+6

; Mix: add the high bytes of the 4 channel outputs (as unsigned offset
; values), divide by 4, then multiply by 4 again with clipping to
; $8000/$7FFF.  The result is the clipped sum at 8-bit precision.

Snd_MixOutput:
        lda     #$00
        sta     Snd_Unused37
        lda     #$20
        sta     SndPtr
        lda     #$18
        sta     SndPtr+1
        ldy     #$00
snd_sum_loop:
        iny
        lda     (SndPtr),y
        eor     #$80
        clc
        adc     Snd_Mix+1
        sta     Snd_Mix+1
        iny
        bcc     snd_sum_next
        inc     Snd_Mix
snd_sum_next:
        cpy     #$08
        bne     snd_sum_loop
        lsr     Snd_Mix
        ror     Snd_Mix+1
        ror     Snd_Mix+2
        lsr     Snd_Mix
        ror     Snd_Mix+1
        ror     Snd_Mix+2
        lda     Snd_Mix+1
        eor     #$80
        sta     Snd_Mix+1
        lda     Snd_MuteAll
        bne     snd_muted
        lda     Snd_Mix+1
        bpl     snd_positive
        asl     Snd_Mix+2
        rol     Snd_Mix+1
snd_neg2:
        bpl     snd_clip_low
        asl     Snd_Mix+2
        rol     Snd_Mix+1
        bmi     snd_no_clip
snd_clip_low:
        lda     #$80
        ldx     #$00
        jmp     snd_out

snd_positive:
        asl     Snd_Mix+2
        rol     Snd_Mix+1
snd_pos1:
        bmi     snd_clip_high
        asl     Snd_Mix+2
        rol     Snd_Mix+1
snd_pos2:
        bpl     snd_no_clip
snd_clip_high:
        lda     #$7F
        ldx     #$FF
        jmp     snd_out

snd_no_clip:
        lda     Snd_Mix+1
        ldx     Snd_Mix+2
snd_out:
        jmp     Snd_WriteDAC

snd_muted:
        lda     #$00
        ldx     #$00

Snd_WriteDAC:
        sta     SND_DAC0_HI
        stx     SND_DAC0_LO
        sta     SND_DAC1_HI
        stx     SND_DAC1_LO
        lda     #$00
        sta     Snd_Mix
        sta     Snd_Mix+1
        sta     Snd_Mix+2
        sta     SND_TIMER_ACK
        inc     Snd_Tick
        pla
        tad
        plx
        ply
        pla
        rti


; NMI / BRK: unused, just returns.

Snd_NMI:
        nop
        rti


; Reset (entered from Snd_Boot): clear RAM, set up the sample timer from
; Snd_PeriodLo/Hi (set by the main CPU before the start), enable its IRQ.

Snd_Reset:
        lda     #$00
        ldx     #$00
snd_clear:
        sta     $00,x
        sta     Snd_Code,x
        sta     Snd_Code+$100,x
        sta     Snd_Code+$200,x
        sta     Snd_Code+$300,x
        inx
        bne     snd_clear
        lda     #$00
        sta     Snd_Loop
        sta     Snd_Loop+1
        sta     Snd_Loop+2
        sta     Snd_Loop+3
        sta     Snd_Mute
        sta     Snd_Mute+1
        sta     Snd_Mute+2
        sta     Snd_Mute+3
        sta     Snd_MuteAll
        sta     SND_SUM_2204
        sta     SND_SUM_2207
        sta     Snd_Out
        sta     Snd_Out+1
        sta     Snd_Out+2
        sta     Snd_Out+3
        sta     Snd_Out+4
        sta     Snd_Out+5
        sta     Snd_Unused43
        sta     Snd_Out+6
        sta     Snd_PrevStart
        sta     Snd_Out+7
        lda     #$18
        sta     SND_SUM_ADDR_HI
        lda     #$00
        sta     SND_DAC0_HI
        sta     SND_DAC0_LO
        sta     SND_DAC1_HI
        sta     SND_DAC1_LO
        lda     Snd_PeriodLo
        sta     SND_TIMER_LO
        lda     Snd_PeriodHi
        sta     SND_TIMER_HI
        sta     SND_TIMER_ACK
        lda     #$03
        sta     SND_TIMER_CTRL
        cli

; Main loop: once per sample tick, restart every channel that has its
; loop flag set and has stopped playing.

Snd_MainLoop:
        ldx     #$00
Snd_WaitTick:
        lda     Snd_Tick
snd_wait_tick:
        nop
        cmp     Snd_Tick
        beq     snd_wait_tick
        ldx     #$00

Snd_CheckLoop:
        lda     Snd_Loop,x
        and     #$01
        bne     snd_chan_loops

Snd_CheckLoop_Next:
        inx
        cpx     #$04
        bcc     Snd_CheckLoop
        jmp     Snd_MainLoop_Again

snd_chan_loops:
        lda     Snd_Active
        and     Snd_ChanBit,x
        bne     Snd_CheckLoop_Next
        txa
        asl     a
        asl     a
        tay
        lda     Snd_StartAddr,y
        sta     Snd_CurAddr,y
        lda     Snd_StartAddr+1,y
        sta     Snd_CurAddr+1,y
        lda     Snd_StartAddr+2,y
        sta     Snd_CurAddr+2,y
        tya
        asl     a
        tay
        lda     #$30                    ; BUG: meant Snd_ADPCM+5,y (position = 48), but $4805
        sta     $4805,y                 ; is the main CPU's address for it; on the sound CPU
                                        ; it is ROM, so the write does nothing.  Harmless:
                                        ; a finished sample already ends at position 48.
        lda     Snd_Active
        ora     Snd_ChanBit,x
        sta     Snd_Active
        jmp     Snd_CheckLoop_Next


Snd_MainLoop_Again:
        jmp     Snd_WaitTick

Snd_DriverEnd:
; $05C5-$05FF of the 1 KiB upload block: zero (unused)
        .res    $400 - (Snd_DriverEnd - Snd_DriverStart), $00


.segment "BANK3E_TAIL"
; $D858-$DFFF: zero fill (unused space at the end of bank $3E)
        .res    $07A8, $00
