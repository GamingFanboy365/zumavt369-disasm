# Zuma (VT369) disassembly

A disassembly of the Zuma game for a VT369-based plug & play / handheld
(NES 2.0 mapper 256, submapper 13). The game was programmed by Cube Technology.
It rebuilds into a ROM that is **byte-identical** to the original.

<!-- progress:begin -->
**Disassembly progress: 100%**

`██████████████████████████████`

Byte-identical rebuild: yes. Details and how the percentage is computed: [STATUS.md](STATUS.md).
<!-- progress:end -->

- Progress: [STATUS.md](STATUS.md)
- Unused content: [docs/unused.md](docs/unused.md)
- ROM layout: [docs/rom_map.md](docs/rom_map.md)
- Data formats (graphics, palettes, nametables, paths, samples): [docs/data_formats.md](docs/data_formats.md)
- Hardware notes (opcode encryption, VT369 registers and behaviour, sources): [docs/hardware.md](docs/hardware.md)
- Game Boy Advance build (`make gba`, a C port of the game verified against the original): [docs/gba_port.md](docs/gba_port.md)

## Building

You need cc65 (`ca65`, `ld65`), Python 3, and the original ROM, which is not
included:

| | |
|---|---|
| file | `baserom.nes` (in the repository root) |
| size | 524 304 bytes |
| SHA-1 | `5213b5b9f4fe0db26f3ea552a9f8a9374d22eefa` |
| MD5 | `3d04ff70004319aad209bb0e4f997c7a` |
| CRC32 | `AAFE68B7` (PRG ROM) |

```bash
make            # builds build/zuma.nes and checks its SHA-1
make status     # rebuilds and updates the progress table in STATUS.md
make dump       # dumps all sprites, tiles, palettes, paths and samples, plus previews, into dump/
make dump ADPCM_TABLE=path/to/ADPCM_VT369.cpp   # ...and the samples as WAV
make wavs ADPCM_TABLE=path/to/ADPCM_VT369.cpp   # put the samples in assets/ as WAV to edit them
make gba ADPCM_TABLE=path/to/ADPCM_VT369.cpp    # Game Boy Advance version: build/gba/zuma.gba
```

No game data is stored in the repository. The first `make` extracts it from
`baserom.nes` into `assets/` as editable files: indexed PNG tile sheets, GIMP
palettes, nametable and path text files, and the ADPCM samples, optionally
as WAV (`make wavs`). Every build
converts them back (`tools/assets.py`). Edit the files in `assets/` to mod the
game; the SHA-1 check will then report a difference, as it should.
`make dump` writes a fresh copy (with previews: every sprite in all four
palettes, each stage's background, and each path drawn over it) without
touching `assets/`.

## The opcode encryption

The VT369 swaps bits 1 and 4 of every opcode byte the CPU fetches; operand
bytes are not changed. Sources are written as normal 6502. After linking,
`tools/vtcrypt.py` uses the ld65 debug file to find every instruction and
scramble its first byte. Code can be edited and moved without bookkeeping.
Code for the sound CPU, which does not decrypt, lives in segments whose names end in
`_NOCRYPT`, and those are left alone.

## Layout

| Path | |
|---|---|
| `src/main.s` | top-level file; includes everything as one module |
| `src/header.s` | NES 2.0 header |
| `src/prg_data.s` | data banks $00-$31: one `.incbin` per data region (built from `assets/`) and the empty banks |
| `src/bank3b.s` | bank $3B at $6000: sound CPU interface, sample table |
| `src/bank3e.s` | bank $3E at $C000: the main program |
| `src/sndcpu.s` | the sound CPU's boot stub and driver (stored in bank $3E, not encrypted) |
| `src/bank3f.s` | bank $3F at $E000: vectors |
| `include/vt369.inc` | hardware register names |
| `include/ram.inc` | RAM variable names |
| `include/sound.inc` | sound CPU opcodes (macros), registers and the shared mailbox (`Snd_*` / `SndMB_*`) |
| `zuma.cfg` | ld65 memory layout (ROM file order) |
| `tools/vtcrypt.py` | post-link opcode encryption |
| `tools/vt6502.py` | opcode table and bit swap |
| `tools/rename.py` | rename a symbol everywhere: `tools/rename.py OldName NewName` |
| `tools/name_ram.py` | replace raw RAM addresses in code with the names in `include/ram.inc` / `include/sound.inc` |
| `tools/assets.py` | data converter: `extract` (ROM -> editable files + previews), `build` (files -> binary), `report` (tile/sprite usage) |
| `tools/adpcm.py` | ADPCM <-> WAV decoder (clean-room) and encoder; the step table is read from a file you supply, see docs/data_formats.md |
| `port/core/` | the game logic ported to C (same RAM layout as the original) |
| `port/gba/` | GBA platform layer, start-up code and linker script |
| `port/host/`, `port/test/` | host build of the core and a headless mGBA runner, for testing |
| `tools/gen_port.py`, `tools/gba_assets.py`, `tools/gbafix.py` | port build helpers |
| `tools/lockstep.py`, `tools/patch_state.py` | compare the port with the original frame by frame |
| `tools/status.py` | progress metrics for STATUS.md |
| `tools/bootstrap_disasm.py` | the tracing disassembler that produced the first sources. The sources are now edited by hand; do not re-run it over them |

## Conventions

- Every routine, table and variable has a name; branch targets inside a
  routine are ca65 local labels (`@ball_loop`, `@done`). Code nothing refers
  to is named `unused_*`. `tools/rename.py` renames symbols everywhere.
- The source is shiftable: no addresses are hard-coded. Tables of data
  addresses are computed from the data labels in `src/prg_data.s`
  (bank = label >> 13, address = $8000 + (label & $1FFF)), 8 KiB alignment
  comes from the linker config, and unused space is linker fill. Code and data
  can grow or move; the SHA-1 check then reports a different ROM, as it should.
- Unused code is enclosed between `; UNUSED` and `; ---- end of unused code ----`.
- Absolute-mode operands below $100 are written `a:$xx` so ca65 keeps the
  original 3-byte encoding.
