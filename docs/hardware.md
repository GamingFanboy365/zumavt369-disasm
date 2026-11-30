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

### Graphics formats used

- Background: `$201C` bits 1-0 = 2 selects **8bpp tiles** (64 bytes per
  8x8 tile); the attribute table supplies tile-number bits 8-9 rather than a
  palette; the tile base is set by $2020/$2021 in 8 KiB units.
- Sprites: 16x16 (`$201D` bit 1 and PPUCTRL bit 5), 4bpp, 128 bytes each; the
  tile base is set by $2022/$2023.
- Colours: 15-bit, `0RRRRRGGGGGBBBBB`, background palette at PPU $3C00,
  sprite palette at $3E00.

Details and the converters: [data_formats.md](data_formats.md).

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

A second 6502 core, started by writing $0D to $4162 once its program is in
shared RAM. It does not decrypt opcodes. Everything below is in
`include/sound.inc`, and the driver itself is in `src/sndcpu.s`.

Memory: $0000-$1FFF RAM (8 KiB; $1800-$1FFF is the main CPU's $4800-$4FFF),
$2000-$2FFF registers.

Extra opcodes, on top of NMOS 6502 (ca65 macros in `sound.inc`):

| Opcode | Mnemonic | Operation |
|---|---|---|
| $C2 / $D2 | `phx` / `phy` | push X / Y |
| $3C / $34 | `plx` / `ply` | pull X / Y |
| $5A / $7A | `tad` / `tda` | A -> data bank / data bank -> A |
| $A7 | `ldaxd (zp),y` | A = PRG ROM[data bank << 16 \| (zp) + Y] |
| $BF | `ldad abs,x` | A = PRG ROM[data bank << 16 \| abs + X] |
| $62 | `adx abs` | X = X + mem + C |

`ldaxd` is how the driver streams samples straight out of PRG ROM: no
banking and no copying.

Registers used by the driver:

| Address | Use |
|---|---|
| $2100/$2101 | sample timer period (the game uses $FAC2) |
| $2102 | timer control: bit 0 run, bit 1 IRQ |
| $2103 | timer IRQ acknowledge |
| $2205/$2206 (+$2204/$2207) | hardware adder (sum of four 16-bit values); set up, never used |
| $2400/$2401 | hardware ADPCM decoder: point it at an 8-byte channel state; the write to $2401 decodes one nibble |
| $2402/$2403 | decoder output (sample * volume), $2404 busy |
| $2800-$2803 | two 16-bit DACs (the driver writes the same value to both) |

Boot: the main CPU uploads the 32-byte boot stub to $1F60, the 1 KiB
driver to $1900 and the vectors to $1FF4 (reset $1F60, IRQ $02A0). The stub
copies the driver to $0200 and jumps to its init code.

Driver: every timer IRQ (one output sample), it starts channels whose
`Snd_Start` bit rose, honours `Snd_Stop`, fetches ADPCM frame headers and
data bytes from ROM, runs the hardware decoder for each active channel, and
mixes the 4 outputs with clipping into the DAC. Its main loop restarts
finished channels that have their loop flag set; that is how the music
loops.

Sample format: frames of 48 nibbles. Each frame starts with a header byte
(`$FF` = end of sample) followed by data bytes with 2 nibbles each. The
decoding itself is done by the hardware.

Checked in Furbtendulator: running this driver on the emulator's real
sound CPU core (`--set VT369SoundHLE=0`) gives audio that matches its
high-level emulation (correlation 0.95, loudness within 1% over 10 s).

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
