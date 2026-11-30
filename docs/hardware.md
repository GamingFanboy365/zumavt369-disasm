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
