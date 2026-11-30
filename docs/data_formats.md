# Data formats

All of PRG ROM banks $00-$31 is data. `tools/assets.py` converts every region
to an editable file and back. The build uses the converted-back files, and
`make` checks the ROM's SHA-1, so each format below is known to round-trip
exactly. Region boundaries are in `REGIONS` in `tools/assets.py`; ROM
offsets below exclude the 16-byte header.

```bash
make            # first build extracts assets/ from baserom.nes, then builds from it
make dump       # extract everything + previews into dump/ (does not touch assets/)
python3 tools/assets.py report baserom.nes    # tile / sprite usage
```

Ranges are those of the original ROM. The code finds every region through
its label in `src/prg_data.s`, so edited regions may change size and move. Only the
formats fix some sizes (a nametable is 1 KiB). If a path's length changes,
update its entry in `PathEndTable` (`src/bank3e.s`).

| ROM range | Region | Editable file |
|---|---|---|
| $00000-$01FFF | sprite graphics | `gfx/sprites.png` |
| $02000-$0FFFF | stage 0 background tiles (base bank $01) | `gfx/stage0_tiles.png` |
| $10000-$1FFFF | stage 1 background tiles (base bank $08) | `gfx/stage1_tiles.png` |
| $20000-$2DFFF | stage 2 background tiles (base bank $10) | `gfx/stage2_tiles.png` |
| $2E000-$3DFFF | stage 3 background tiles (base bank $17) | `gfx/stage3_tiles.png` |
| $3E000-$3E07F | sprite palette (64 colours) | `palettes/sprites_pal.gpl` |
| $3E080 / $3E560 / $3EA3C / $3EF18 | stage 0-3 background palettes (112 / 110 / 110 / 112 colours) | `palettes/stageN_pal.gpl` |
| $3E160 / $3E63C / $3EB18 / $3EFF8 | stage 0-3 nametables (1 KiB each) | `stage/stageN_nt.txt` |
| $3F3F8 / $3FA38 / $4022A / $40976 | stage 0-3 paths | `stage/pathN.csv` |
| $411B6-$41FFF | zero | |
| $42000-$63C44 | 9 ADPCM samples (may change size) | `sound/sampleN.adpcm`, optionally `sound/sampleN.wav` |
| $63C45-$75FFF | free (zero), room for longer samples | |

Bank $1F (CPU $8000 when mapped) holds, back to back, the sprite palette,
then for each stage its palette and nametable, then the paths, which run on
into bank $20. The code's tables for these are `PaletteSrcTable`,
`NametableSrcTable`, `Palette2Table`, `PathBaseTable`, `PathBankTable` and
`PathEndTable` in `src/bank3e.s`.

## Colours (palettes)

Each colour is 2 bytes, little-endian: `0RRRRRGGGGGBBBBB` (5 bits per
channel, red in the high bits). The `.gpl` files hold 8-bit values
`v8 = v5 * 255 // 31`. That converts back exactly; the build rejects colours
that are not exact 5-bit steps.

The game DMAs 512 bytes for each palette (`DMA_LoadPalette`,
`DMA_LoadPalette2`), more than the palettes' real size. The extra bytes are
whatever follows in ROM and land in palette entries nothing uses.

- **Background palette** → PPU $3C00: up to 256 colours, indexed directly by
  the 8-bit pixel value. Stage palettes have 110-112 colours, matching the
  highest pixel value in each stage's tiles.
- **Sprite palette** → PPU $3E00: 4 palettes of 16 colours (one per ball
  colour). Colour 0 of each is transparent.

## Background tiles (8bpp)

VT369 enhanced mode with `$201C = $12`: **8 bits per pixel**, 8x8 tiles, 64
bytes per tile, one byte per pixel, rows top to bottom. Tile data starts at
the bank in `BGTileBankTable` ($2020/$2021, 8 KiB units). Up to 1,024 tiles per stage.

`gfx/stageN_tiles.png`: indexed PNG, 16 tiles per row, tile n at
(n % 16, n / 16). Pixel value = palette index. Keep it indexed and in the
same size when editing.

## Nametables

Standard NES layout, 1 KiB: 32x30 tile bytes, then a 64-byte attribute table.
In this mode the 2 attribute bits of each 16x16 block are **bits 8-9 of the
tile number**, not a palette: tile = attribute bits << 8 | nametable byte.
So the four tiles of each 16x16 block must come from the same 256-tile page.
The attribute bits for the invisible rows 30-31 are 0 in all stages.

`stage/stageN_nt.txt`: 30 lines of 32 tile numbers (0-1023). The build checks
the 16x16 page rule.

The HUD is part of each nametable. At runtime `DrawHUD` overwrites the level
and score digits through the VT369's $3000-$3FFF VRAM window, using tiles
10-19 (top halves) and 29-38 (bottom halves) of each stage's tile set.

## Sprites (4bpp)

Settings `$201D = $0B`, `$201E = $0F`, PPUCTRL bit 5 make sprites **16x16
pixels, 4 bits per pixel**: 8 bytes per row (low nibble = left pixel), 128
bytes per sprite. Sprite data starts at the bank in $2022/$2023 (0 for
Zuma). OAM tile numbers count 64-byte units, so sprite n has OAM tile 2n;
`DrawMetasprite` doubles the numbers in its data.

`gfx/sprites.png`: indexed PNG, 16 sprites per row, values 0-15.

| Sprite | Content |
|---|---|
| 0 | blank |
| 1 | ball |
| 2-4 | ball pop animation (`State_Pop`) |
| 5-7 | shooter |
| 8-11 | path end hole, 2x2 |
| 12-15 | "LEVEL" |
| 16-25 | digits 0-9 (level intro) |
| 26-31 | "GAME OVER" (only used by the dead `DrawGameOver_Dead`) |

Metasprites (multi-sprite objects) are data in `src/bank3e.s`: `MSpr_*`.

## Paths

2 bytes per step: screen Y, then screen X. `PathPos` (2 per step) indexes the
table directly. `PathEndTable` gives the length that counts. Each table goes on
for 16-19 more steps that repeat or extend its last point: insertion looks up to
20 `PathPos` units past a ball, so those reads must stay on the hole. The CSV
keeps all of them.

| Stage | Steps (to the end / stored) | End point (Y, X) |
|---|---|---|
| 0 | 784 / 800 | 152, 245 |
| 1 | 998 / 1017 | 152, 245 |
| 2 | 918 / 934 | 157, 248 |
| 3 | 1040 / 1056 | 92, 248 |

The game moves balls along the path in steps of 2 `PathPos` units (one table
entry). Balls are 20 units (10 steps) apart.

## ADPCM samples

Played by the sound CPU driver (`src/sndcpu.s`) through the VT369's hardware
ADPCM decoder. A sample is a series of **25-byte frames** followed by a single
`$FF`:

| Byte | Content |
|---|---|
| 0 | frame header: bits 3-0 step-table row, bits 5-4 predictor mode, bits 7-6 adjust the row for the second half of the frame; `$FF` = end of sample |
| 1-24 | 48 nibbles of sample data, low nibble first |

The 9 samples lie back to back with no gaps. `assets.py` checks this
structure and stores the samples as they are (`sound/sampleN.adpcm`).

Samples can be edited as WAV (below). They are placed by label (`Sample0`-`Sample8` in
`src/prg_data.s`; `SampleTable` uses `.faraddr` to them), so an edited
sample may be longer or shorter. After the samples there are about 73 KiB of
free space up to the end of bank $3A ($63C45-$75FFF in the original). The
sound CPU reads samples with 24-bit addresses, so bank boundaries do not
matter, and ld65 reports an error if they would overflow.

### Decoding to WAV and editing

The full decoding rules are in [adpcm_spec.md](adpcm_spec.md): row
adjustment, four predictors, 8-bit wrap, volume, and 8,002 Hz output. The
decoder needs one more input, the hardware's 16x16 step table, which is
**not in this repository**. It is documented only in GPL-licensed emulator
source, and this repository is CC0. You supply it at run time:

```bash
make dump ADPCM_TABLE=path/to/ADPCM_VT369.cpp          # adds dump/sound/sampleN.wav
make wavs ADPCM_TABLE=path/to/ADPCM_VT369.cpp          # adds assets/sound/sampleN.wav for editing
make ADPCM_TABLE=path/to/ADPCM_VT369.cpp               # build, encoding edited WAVs
python3 tools/adpcm.py decode --table FILE in.adpcm out.wav
python3 tools/adpcm.py encode --table FILE in.wav out.adpcm
```

WAVs are mono, 16-bit, 8002 Hz, with the 8-bit sample values times 256.
The encoder also takes other WAVs: it mixes stereo down, resamples other rates
and widens 8-bit. When building, a WAV that still decodes-equal to its
`.adpcm` uses the original bytes. Different ADPCM bytes can give the same
sound, so re-encoding would change the ROM for nothing. Edited WAVs are
encoded. Without `ADPCM_TABLE` the build uses the `.adpcm` files and warns
about edited WAVs; it tells them apart by hashes recorded in
`sound/wav_hashes.txt` when the WAVs were written.

The encoder tries all 255 usable frame headers ($FF ends the sample), picks
the nearest code for each nibble in turn, and keeps the header with the least
squared error. Re-encoding a decoded sample gives exactly the same audio.
A new 100 Hz-3 kHz sweep comes out at about 27 dB signal-to-noise; 4-bit ADPCM
at 8 kHz cannot do much better near 4 kHz. Encoding the 13-second music takes
a few seconds (it uses numpy, which only encoding needs).

`FILE` is NintendulatorNRS / Furbtendulator's `ADPCM_VT369.cpp`, from which
only the 256 numbers after `stepTable` are read, or a text file with the 256
values row by row.

How the GPL source was kept out:
- `tools/adpcm.py`'s decoder was written from `adpcm_spec.md` alone, by an
  implementer that never saw any emulator source (a clean-room
  implementation). It matches a first, reference decoder sample for sample on
  all 9 samples.
- The encoder is original work written from the same spec. Emulators only
  decode, so there is nothing to copy.
- The step table is only read from your file at run time. The repository
  contains none of its values (checked), and decoded WAVs are only written
  where you ask, such as `dump/`, which is gitignored.
- Hardware facts learned from the emulator source (registers, formats) are
  described in our own words in these docs. No code was copied.

Checked:
- The decoded level music and start jingle, mixed, match Furbtendulator's own
  audio output with a correlation of 0.86 (0.07 at the wrong rate).
- A ROM with the fire sound replaced by an encoded sweep (5 times longer,
  so all later samples move): Furbtendulator plays the sweep when firing, the
  next sample on that channel plays correctly from its new address, and the
  audio before the shot and the game state after it are identical to the
  original's.

| Sample | Frames | Use |
|---|---|---|
| 0 | 2128 | game-over music (loops), channel 0 |
| 1 | 2257 | level music (loops), channel 0 |
| 2 | 144 | level start jingle, channel 1 |
| 3 | 355 | level intro over |
| 4 | 66 | fire |
| 5 | 67 | ball inserted |
| 6 | 131 | balls removed |
| 7 | 260 | game-over jingle, channel 1 |
| 8 | 124 | chain rolling into the hole |

The "Use" column comes from where the code plays each sample (`Sound_PlayCh*`
calls); the names are descriptive guesses.
