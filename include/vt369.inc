; =============================================================================
; VT369 hardware registers (main CPU view)
;
; Sources: NESdev wiki (VT02+ Registers, VTxx, NES 2.0 Mapper 256) and the
; NintendulatorNRS/Furbtendulator emulator source (OneBus*.cpp, h_OneBus.cpp).
; Names marked (?) are guesses; registers with only a VT_xxxx name are written
; by the game but are not documented or emulated anywhere we have looked.
; =============================================================================

.ifndef VT369_INC
VT369_INC = 1

; ---- 2C02-compatible PPU -----------------------------------------------------
PPUCTRL         = $2000
PPUMASK         = $2001
PPUSTATUS       = $2002
OAMADDR         = $2003
OAMDATA         = $2004
PPUSCROLL       = $2005
PPUADDR         = $2006
PPUDATA         = $2007
OAMADDR_HI      = $2008         ; bit 0: OAM address bit 8 (512-byte OAM in enhanced mode)

; ---- OneBus / VT PPU extensions ----------------------------------------------
VT_PPU_MODE     = $2010         ; 7 COLCOMP, 3 SPEXTEN, 2 SP16EN (4bpp spr), 1 BK16EN (4bpp bg)...
VT_PPU_2011     = $2011         ; 3 internal VRAM disable, 5-4 LCD lines
VT_CHRBANK0     = $2012         ; $2012-$2017 video bank 0 registers RV0..RV5
VT_CHRBANK1     = $2013
VT_CHRBANK2     = $2014
VT_CHRBANK3     = $2015
VT_CHRBANK4     = $2016
VT_CHRBANK5     = $2017
VT_CHRBANK_HI   = $2018         ; 6-4 video bank 1, 3 BKPAGE
VT_CHRBANK_SEL  = $201A         ; 7-3 RV6, 2-0 VB0S
VT369_HIRES     = $201C         ; bit 2: hi-res (half-pixel) mode
VT369_SPRMODE   = $201D         ; bit 0: 512-byte OAM / new sprite mode
VT369_ENHANCED  = $201E         ; non-zero: VT369 enhanced (palette RAM $3C00+) mode
VT_BGBASE_LO    = $2020         ; $2020/$2021: background tile data base, 8 KiB units
VT_BGBASE_HI    = $2021
VT_SPRBASE_LO   = $2022         ; $2022/$2023: sprite tile data base, 8 KiB units
VT_SPRBASE_HI   = $2023
VT_2024         = $2024
VT_2102         = $2102         ; (?) Sound_Init writes $04 here; not documented or emulated

; $3000-$3FFF: CPU window onto nametable VRAM $2000-$2FFF (row r, column c of
; the first nametable is VT_NTWIN + r * 32 + c).  ClearRAM3000AndOAM clears
; it, DrawHUD writes the HUD digits through it.
VT_NTWIN        = $3000

VT_LCD_2040     = $2040         ; $2040-$2049: LCD controller setup;
VT_LCD_2041     = $2041         ;   the write to $2049 latches the mode
VT_LCD_2042     = $2042         ;   ($2041/$2047 select vertical / small LCD)
VT_LCD_2043     = $2043
VT_LCD_2044     = $2044
VT_LCD_2045     = $2045
VT_LCD_2046     = $2046
VT_LCD_2047     = $2047
VT_LCD_2048     = $2048
VT_LCD_2049     = $2049
VT_2050         = $2050

; ---- 2A03-compatible APU / IO ------------------------------------------------
SQ1_VOL         = $4000
SND_CHN         = $4015
JOY1            = $4016
JOY2_FRAME      = $4017
OAMDMA          = $4014         ; in 5.37 MHz mode: fast DMA, page = value

; ---- VT DMA ------------------------------------------------------------------
VT_DMA_MID      = $4024         ; DMA source middle address byte
VT_DMA_CTRL     = $4034         ; bit 0: target ($2004 / $2007), 3-1: length (1 << n, 0 = 256)

; ---- OneBus system registers $41xx -------------------------------------------
VT_PRG_OUTER    = $4100         ; 7-4 PA24-21, 3-0 VA24-21
VT_TIMER_LO     = $4101         ; scanline timer reload
VT_TIMER_LOAD   = $4102         ; reload timer
VT_TIMER_IRQOFF = $4103         ; disable/ack timer IRQ
VT_TIMER_IRQON  = $4104         ; enable timer IRQ
VT_COMR         = $4105
VT_MIRROR       = $4106         ; bit 0: H/V mirroring
VT_PRG8000      = $4107         ; PQ0: 8K bank at $8000
VT_PRGA000      = $4108         ; PQ1: 8K bank at $A000
VT_PRGC000      = $4109         ; PQ2: 8K bank at $C000 (if $410B bit 6)
VT_PRG_MID      = $410A         ; PQ3
VT_PRG_MODE     = $410B         ; 7 timer clock (1 = HSYNC), 6 PQ2EN, 2-0 inner bank size
VT_PRG6000      = $4112         ; VT369: 8K ROM bank at $6000 (if $411C bit 6)
VT_CPUSPEED     = $411C         ; 7: 5.37 MHz mode + fast DMA, 6: ROM at $6000
VT_412D         = $412D         ; DMA middle address related (0 clears it)

VT_ALU_A0       = $4130         ; $4130-$4133 operand A (32 bit)
VT_ALU_A1       = $4131
VT_ALU_A2       = $4132
VT_ALU_A3       = $4133
VT_ALU_MUL_LO   = $4134         ; $4134/$4135 multiplier; write to $4135 starts A.lo16 * B
VT_ALU_MUL_HI   = $4135
VT_ALU_DIV_LO   = $4136         ; $4136/$4137 divisor; write to $4137 starts A / B, rem -> $4134.
                                ; Zuma polls $4136 until it reads 0, as a busy flag (ALU_Wait)
VT_ALU_DIV_HI   = $4137
VT_ALU_RES0     = $4138         ; $4138-$413B: result (product / quotient), read
VT_ALU_RES1     = $4139
VT_ALU_RES2     = $413A
VT_ALU_RES3     = $413B

VT_GPIO0        = $4140         ; $4140-$415F: GPIO ports 0-3, 8 registers each
VT_GPIO_4144    = $4144
VT_GPIO_4146    = $4146
VT_GPIO_4147    = $4147
VT_GPIO_4148    = $4148
VT_GPIO_414A    = $414A
VT_GPIO_414B    = $414B
VT_GPIO_414C    = $414C
VT_GPIO_414E    = $414E
VT_GPIO_414F    = $414F
VT_GPIO_4155    = $4155
VT_GPIO_4156    = $4156
VT_GPIO_4157    = $4157
VT_GPIO_415A    = $415A
VT_GPIO_415B    = $415B
VT_REL_BANK_LO  = $4160         ; relative 8K bank added to all PRG/CHR fetches
VT_REL_BANK_HI  = $4161
VT_SNDCPU_CTRL  = $4162         ; writing $0D resets/starts the sound CPU
VT_4165         = $4165         ; (?) written $0D at reset
VT_CRYPT        = $4169         ; bit 0: 1 = disable opcode encryption (never written by Zuma)
VT_41B4         = $41B4
VT_41E4         = $41E4
VT_41E6         = $41E6
VT_41E8         = $41E8
VT_41EA         = $41EA

; ---- Sound CPU shared RAM ----------------------------------------------------
; Main CPU $4800-$4FFF = sound CPU $1800-$1FFF.
SNDRAM          = $4800

.endif
