# VT369 notes

What we know about the hardware this game runs on, and where it comes from.
Register names used in the source are in `include/vt369.inc`.

## Opcode encryption (mapper 256, submapper 13)

The CPU swaps bits D1 and D4 of every **opcode** byte it fetches; operand
bytes are not touched. The swap is its own inverse. Encryption is on at power-up and is
turned off by writing 1 to $4169 bit 0. This game never does that, so all
main-CPU code, including the `JMP` trampolines it writes to RAM, is
encrypted.

Examples: `SEI CLD` ($78 $D8) is stored as $6A $CA; `BEQ` ($F0) as $E2;
`LDA abs,X` ($BD) as $AF. Opcodes with D1 = D4 (`LDA #`, `STA abs`, `JSR`,
`JMP`, `RTS`, ...) look normal, which is why a plain disassembler gives
half-sensible output.

The sound CPU does **not** decrypt, so the sound driver in bank $3E is plain
6502.

The ROM header calls submapper 13 "Cube Tech" (the NESdev wiki lists it as
"Taikee"). The ROM contains the string "Cube Technology Company / Write By
Anthony".

## Build-side handling

ca65 assembles normal 6502. After linking, `tools/vtcrypt.py` reads the
ld65 debug file. For every source line that is an instruction, it swaps bits
1 and 4 of the first byte of that line's output span. Segments named
`*_NOCRYPT` are skipped (for sound CPU code). Code can therefore be edited and
moved freely.

## What Zuma shows about the VT369

Things confirmed by reading this game's code and running it in Furbtendulator.
None of them are on the NESdev wiki.

### CPU memory map additions

| Range | What | Evidence |
|---|---|---|
| $0800-$0FFF | 2 KiB extra RAM | ball chain arrays live here |
| $3000-$3FFF | **CPU window onto nametable VRAM** ($2000-$2FFF) | `DrawHUD` writes HUD digit tiles to $3326, $3338 ... and they appear at nametable row 25; `ClearRAM3000AndOAM` clears the whole window at boot. No $2006/$2007 dance is needed. |
| $4800-$4FFF | RAM shared with the sound CPU (its $1800-$1FFF) | sound driver upload and mailbox |
| $6000-$7FFF | ROM bank selected by $4112 while $411C bit 6 is set | sound interface code runs here |

### Video setup used by the game

All four screens use the same mode (`VideoModeTable`):

| Register | Value | Meaning (as far as known) |
|---|---|---|
| $201C | $12 | bit 2 clear: no hi-res mode |
| $201E | $0F | enhanced VT369 mode: palette RAM at PPU $3C00+, new sprite DMA |
| $201D | $0B | bit 0: 512-byte OAM |
| $2010 | $80 | COLCOMP: extended colour palette |
| $201E bit 2 | set | planar OAM (see below) |
| $2040-$2049 | $40 $A0 $00 $78 $FF $69 $0A $69 $26 $00 | LCD timing (`LCD_PPURegTable`) |

The palette is DMA'd to PPU $3C00 and a second block to PPU $3E00
(`DMA_LoadPalette`, `DMA_LoadPalette2`), and the nametable to PPU
$2000+ (`DMA_LoadNametable`). All three use VT DMA from data banks mapped at
$8000: $4034 = 1 (target $2007, 256-byte blocks), $4024 = source address
bits 7-0, then each write to $4014 (source bits 15-8) copies 256 bytes. The
nametable takes four writes (1 KiB).

### Planar sprite OAM

With $201D bit 0 set, OAM is 512 bytes, uploaded from pages 2 and 3 with two
writes to $4014 (`UploadOAM`). The game uses it as **four 128-byte planes**:

| Plane | RAM | Content |
|---|---|---|
| 0 | $0200-$027F | Y |
| 1 | $0280-$02FF | tile number (doubled: `DrawMetasprite` writes tile * 2) |
| 2 | $0300-$037F | attributes: bit 7 = Y bit 8, bit 6 = X bit 8, bits 1-0 = palette (the ball colour for chain balls), bits 4-2 from the metasprite data (meaning not confirmed) |
| 3 | $0380-$03FF | X |

128 sprites. Slots: 0 = shot ball, 1-3 = shooter, 4-5 = level digits,
$10+ = one per chain ball.

### ALU (multiplier / divider)

Used to compute squared distances for collision. The sequence is: write
operand A to $4130/$4131 and operand B to $4134/$4135 (the write to $4135
starts the multiply), poll $4136 until it reads 0, then read the result from
$4138/$4139. The emulator source documents the divider at $4136/$4137 with the
quotient in $4138+ and the remainder in $4134/$4135. Zuma only multiplies.

### LCD

At boot the game bit-bangs a 57-entry command table (`LCD_InitTable`,
3 bytes each) to an LCD controller over GPIO ports $4144-$415B
(`LCD_SetBus*`, `LCD_Strobe*`). It skips this if RAM $0FFF holds $55, which
the game never writes itself, so something that runs before it (a
multi-game menu?) must set it. That suggests this ROM was taken from a
handheld or a multicart.

### Sound CPU

The second 6502 is started by writing $0D to $4162 after its program has
been put into shared RAM:

| Sound CPU | Main CPU | What |
|---|---|---|
| $1900-$1CFF | $4900-$4CFF | 1 KiB driver (`SndCPU_Program`), copied to sound CPU $0200 by the boot stub |
| $1F60-$1FFF | $4F60-$4FFF | boot stub (`SndCPU_BootStub`) |
| $1FF4-$1FFF | $4FF4-$4FFF | vectors: reset $1F60, IRQ $02A0 |
| $1800-$18FF | $4800-$48FF | mailbox: per-channel sample address at $4830+4n / $4860+4n, volume at $4802+8n, start flags $484C, busy $484D, stop $484E, ack $48F6 |

The sound CPU does not decrypt opcodes, so this code is plain 6502. The
emulator's high-level sound emulation recognises this driver by its IRQ
address ($02A0) and plays the 9 ADPCM samples in banks $21-$31.

## Sources

- NESdev wiki: NES 2.0 Mapper 256, VTxx, VT02+ Registers, VT02+ PRG-ROM
  Bankswitching, VT02+ Video Modes, VT03+ Enhanced Palette (no VT369 page
  exists).
- NintendulatorNRS / Furbtendulator source (`OneBus_VT369.cpp`,
  `h_OneBus.cpp`, `mapper256.cpp`): ALU registers $4130-$4137, GPIO
  $4140-$415F, $4112 ($6000 bank), $4162 (sound CPU start), $4169
  (encryption), $2008/$201C-$201E/$2040-$2049 PPU extensions, sound CPU
  memory map and vectors.

## Testing in an emulator

Furbtendulator's headless `furb_cli` runs this ROM without the VT369 internal
ROM (its sound CPU is emulated at a high level). It writes CPU traces
(`--trace`), frame dumps and RAM dumps, which we used to confirm code coverage:
everything the game executed in a 400-frame run was already found by the
static trace, plus the `$0100` trampoline.
