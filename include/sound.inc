; =============================================================================
; VT369 sound CPU: extra opcodes, registers, and the RAM shared with the main CPU
;
; The sound CPU is a second 6502 (no opcode encryption) with 8 KiB of RAM at
; $0000-$1FFF.  Its $1800-$1FFF is the main CPU's $4800-$4FFF.  Registers are
; at $2000-$2FFF.  Source: NintendulatorNRS / Furbtendulator sound CPU core
; plus this game's driver.
; =============================================================================

.ifndef SOUND_INC
SOUND_INC = 1

; ---- extra opcodes (ca65 has no VT369 CPU, so they are macros) -------------------
.macro phx
        .byte   $C2
.endmacro
.macro phy
        .byte   $D2
.endmacro
.macro plx
        .byte   $3C
.endmacro
.macro ply
        .byte   $34
.endmacro
.macro tad                      ; data bank = A
        .byte   $5A
.endmacro
.macro tda                      ; A = data bank
        .byte   $7A
.endmacro
.macro adx addr                 ; X = X + (addr) + C
        .byte   $62
        .word   addr
.endmacro
.macro ldaxd zp                 ; A = PRG ROM[data bank << 16 | (zp),y]
        .byte   $A7, zp
.endmacro
.macro ldad addr                ; A = PRG ROM[data bank << 16 | addr,x]
        .byte   $BF
        .word   addr
.endmacro

; ---- sound CPU registers -------------------------------------------------------
SND_TIMER_LO    = $2100         ; sample timer period (counts down from $FFFF)
SND_TIMER_HI    = $2101
SND_TIMER_CTRL  = $2102         ; bit 0: run, bit 1: IRQ enable
SND_TIMER_ACK   = $2103         ; acknowledge timer IRQ
SND_SUM_2204    = $2204         ; adder setup (written at init, never used)
SND_SUM_ADDR_HI = $2205         ; $2205/$2206: address of four 16-bit values; the
SND_SUM_ADDR_LO = $2206         ;   write to $2206 sums them into $2210/$2211
SND_SUM_2207    = $2207
SND_ADPCM_HI    = $2400         ; $2400/$2401: address of an 8-byte ADPCM state; the
SND_ADPCM_LO    = $2401         ;   write to $2401 decodes one nibble
SND_ADPCM_OUTHI = $2402         ; decoded sample * volume, high
SND_ADPCM_OUTLO = $2403         ;   and low
SND_ADPCM_BUSY  = $2404         ; non-zero while decoding
SND_DAC0_HI     = $2800         ; DAC (16-bit signed), high byte
SND_DAC0_LO     = $2801
SND_DAC1_HI     = $2802         ; second DAC; the driver writes the same value
SND_DAC1_LO     = $2803

; ---- shared RAM: offsets ---------------------------------------------------------
; Sound CPU name: Snd_<x> ($18xx).  Main CPU name: SndMB_<x> ($48xx).

Snd_ADPCM      = $1800 ; [32]  ; 4 x 8 bytes ADPCM decoder state: +0 lead (header), +1 data byte,
;   +2 volume, +3 last output, +4 output, +5 nibble position (48 = fetch next frame)
Snd_Out        = $1820 ; [8]  ; 4 x 16-bit decoded output, low byte first
Snd_ChanBit    = $1828 ; [8]  ; bit masks $01,$02,$04,... written by Sound_Init (channel n -> 1 << n)
Snd_CurAddr    = $1830 ; [16]  ; channel n: 24-bit ROM address of the next sample byte at +4n
Snd_Unused37   = $1837         ; cleared every sound IRQ, never read
Snd_PeriodLo   = $183B         ; sample timer period, low  (main CPU sets $C2)
Snd_PeriodHi   = $183F         ; sample timer period, high (main CPU sets $FA)
Snd_Mix        = $1840 ; [3]  ; mixer accumulator (24 bit, big-endian)
Snd_Unused43   = $1843         ; cleared at init, never used
Snd_PrevStart  = $1844         ; Start mask seen at the previous IRQ
Snd_Temp46     = $1846         ; IRQ: channel bits still to process
Snd_Start      = $184C         ; main -> sound: channels to start (bit n = channel n)
Snd_Active     = $184D         ; sound -> main: channels playing
Snd_Stop       = $184E         ; main -> sound: channels to stop
Snd_Unused4F   = $184F         ; cleared by Sound_Play before starting a channel; the driver ignores it
Snd_Status54   = $1854         ; cleared by Sound_Init; read only by unused main-CPU code; the driver ignores it
Snd_StartAddr  = $1860 ; [16]  ; channel n: 24-bit ROM address where the sample starts at +4n
Snd_Tick       = $18F6         ; incremented every sound IRQ (main CPU waits for it to change)
Snd_Mute       = $18F7 ; [4]  ; per-channel mute: never set by the game
Snd_MuteAll    = $18FB         ; mute the DAC: never set by the game
Snd_Loop       = $18FC ; [4]  ; per-channel loop flag (bit 0), from SampleTable byte 4

SndMB_ADPCM    = $4800 ; [32]
SndMB_Out      = $4820 ; [8]
SndMB_ChanBit  = $4828 ; [8]
SndMB_CurAddr  = $4830 ; [16]
SndMB_Unused37 = $4837
SndMB_PeriodLo = $483B
SndMB_PeriodHi = $483F
SndMB_Mix      = $4840 ; [3]
SndMB_Unused43 = $4843
SndMB_PrevStart = $4844
SndMB_Temp46   = $4846
SndMB_Start    = $484C
SndMB_Active   = $484D
SndMB_Stop     = $484E
SndMB_Unused4F = $484F
SndMB_Status54 = $4854
SndMB_StartAddr = $4860 ; [16]
SndMB_Tick     = $48F6
SndMB_Mute     = $48F7 ; [4]
SndMB_MuteAll  = $48FB
SndMB_Loop     = $48FC ; [4]

SndMB_Code      = $4900 ; [1024] ; driver upload area (sound CPU $1900-$1CFF)
SndMB_Boot      = $4F60 ; [160]  ; boot stub upload area (sound CPU $1F60)
SndMB_Vectors   = $4FF4 ; [12]   ; sound CPU vectors $1FF4-$1FFF

Snd_Code        = $1900 ; [1024] ; driver as uploaded by the main CPU

; Sound CPU zero page
Snd_ZeroPage    = $0000 ; [256]  ; cleared at init
SndPtr          = $80           ; [2] ROM pointer (low 16 bits) for ldaxd

; Load addresses of the driver in ROM, for the main CPU's upload code.
.import __SNDBOOT_NOCRYPT_LOAD__, __SNDDRV_NOCRYPT_LOAD__
SndCPU_BootStub = __SNDBOOT_NOCRYPT_LOAD__
SndCPU_Program  = __SNDDRV_NOCRYPT_LOAD__

.endif
