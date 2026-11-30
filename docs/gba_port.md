# Plan: a 60 fps Game Boy Advance build

Goal: `make gba` builds a Game Boy Advance version of Zuma from this
repository and the user's own `baserom.nes`. No game data is committed. As
with the NES build, graphics, paths and samples are extracted from the
original ROM at build time.

This is a plan, not working code yet. Its progress is tracked in the "GBA
port" section of [STATUS.md](../STATUS.md), separately from the disassembly.

## Approach: port the game logic to C

Three options were considered:

| Option | Verdict |
|---|---|
| Emulate the VT369 on the GBA | No. The game runs the 6502 at 5.37 MHz plus a second sound CPU, and the PPU uses 4bpp tiles, 512-byte planar OAM and DMA. A 16.8 MHz ARM7 cannot emulate that at full speed. |
| Recompile the 6502 code to C automatically | Possible: the code is small, has no self-modifying code, and its only indirect jumps are the two known RAM trampolines. But the C would still talk to emulated VT369 hardware, and the screen-size problem (below) would remain. |
| **Hand-port the game logic to C** | **Chosen.** The whole game is about 2,000 instructions: around 15 state routines plus helpers, all documented in `src/bank3e.s`. A C version can keep the original's exact rules, timings and RNG while drawing through a GBA-native layer. |

Structure:

```
port/
  core/        game logic in portable C (no hardware access)
               - one function per routine in src/bank3e.s, same names
               - the state machine, chain arrays, RNG, score exactly as the original
  gba/         GBA platform layer: video, sprites, HUD, sound mixer, input, main loop
  host/        SDL2 build of the same core, for development and lockstep testing
tools/
  extract_assets.py   baserom.nes -> build/assets/ (images, paths, samples)
```

The core sees only abstract calls: draw a ball at path position N, draw
the shooter at X, play sample K, read buttons. The GBA and host layers
implement them.

## 60 fps

The original runs all of its game logic once per NMI, i.e. 60 times a second
(NTSC). The GBA's vblank runs at 59.73 Hz. The port runs exactly one logic
tick per GBA frame, so it plays at the original speed (0.5% slower) with
one rendered frame per tick: a steady 60 fps. The logic is very cheap (a
few hundred balls' worth of arithmetic at most), so there is lots of
headroom. The squared-distance collision test that used the VT369 ALU
becomes a plain multiply.

## The screen-size problem

The original screen is 256x240 (the playfield fills about 256x192, and the
HUD sits at rows 24-27). The GBA's is 240x160. Options:

1. **Scale everything by 2/3 (recommended first try).** The playfield becomes
   171x128 and the HUD goes below it or into a side strip. Backgrounds are
   downscaled at build time; path coordinates are scaled when they are
   extracted, while game logic keeps original path units. Balls stay 16x16
   OBJs drawn with affine scaling at 2/3, which costs nothing on hardware.
   Small, but the whole path stays visible, which Zuma needs.
2. Non-uniform scale (240/256 x 160/240): uses the full screen, but squashes
   everything vertically by a third. Probably too ugly.
3. Show part of the screen and scroll: not playable, because you need to see
   the whole path.
4. Remake the backgrounds and paths for 240x160: the best result, but it is
   new art rather than a port.

Video mode: start with mode 4 (240x160 8bpp bitmap, 256 colours) for the
prescaled background, because it is simplest. A quantising tile converter
for mode 0 (4bpp tiles + a text layer for the HUD) can come later if mode 4's
smaller OBJ VRAM gets tight.

## Sound

The game plays 9 ADPCM samples on 3 channels (`SampleTable`, banks $21-$31).
Samples 0 and 1, the music, loop. Plan: decode them to 8-bit PCM at build
time, then mix 3 channels in software into Direct Sound A (timer + DMA, about
16 kHz). The original driver (`src/sndcpu.s`) shows exactly what to imitate:
start/stop/loop behaviour, per-channel volume, and a clipped sum of the
channels. The sample rate comes from its timer period ($FAC2).

Licensing: this repository is CC0, while NintendulatorNRS/Furbtendulator,
whose source documents the VT369 ADPCM format, is GPL. The decoder in
`tools/adpcm.py` is a clean-room implementation and the step table is read
from a user-supplied file at build time, so the GBA build can decode the
samples without any GPL material in the repository.

## Input

D-pad Left/Right moves the shooter; A or B fires (the original accepts both).
Start could pause, which is new: the original has no pause.

## Verification

The core can be checked against the original. Run `furb_cli` with an input
script, dump RAM every frame, then run the host build of the core with the
same inputs and compare `GameState`, `BallCount`, the ball arrays and `Score`
frame by frame. The RNG (`Random`, an LFSR on $0106) and the order of calls
in the NMI must match exactly for this to work.

## Prerequisites from the disassembly

All in [data_formats.md](data_formats.md); `tools/assets.py` extracts them.

- [x] Path data format and extraction (banks $1F/$20, `PathBaseTable`/`PathEndTable`)
- [x] Graphics: 8bpp backgrounds, 16x16 4bpp sprites, 15-bit palettes
- [x] Nametables for the 4 stages (`NametableBankTable`/`NametableSrcTable`)
- [x] Metasprite data (shooter, path hole, intro banner, digits)
- [x] ADPCM sample decoding (`tools/adpcm.py`; the GBA build will need the user's step table at build time, like `make dump`)

Notes for the port: the backgrounds are 8bpp with 110-112 colours per stage,
which fits GBA mode 4 (one 256-colour bitmap) directly after scaling.
Sprites are 16x16 4bpp with one 16-colour palette per ball colour, which
maps one-to-one onto GBA 4bpp OBJs and their 16 palette banks.

## Optional extras

The GBA build could offer options to restore unused content (see
[unused.md](unused.md)), for example the GAME OVER banner that the original never
shows because of its bug, and the disabled match effect.
