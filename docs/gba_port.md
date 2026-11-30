# Game Boy Advance build

`make gba` builds `build/gba/zuma.gba` from this repository and your own
`baserom.nes`. No game data is stored in the repository: graphics and sound
come from the ROM built by `make`, so edits to `assets/` reach the GBA
version too.

```bash
make gba ADPCM_TABLE=path/to/ADPCM_VT369.cpp     # with sound (see data_formats.md)
make gba                                         # silent
make gba GBA_LOGO=some.gba                       # for real hardware, see below
```

Needs `arm-none-eabi-gcc` and newlib (Debian/Ubuntu: `gcc-arm-none-eabi
libnewlib-arm-none-eabi`), plus Python 3 with Pillow and numpy. devkitPro is not
needed: `port/gba/crt0.s` and `port/gba/gba.ld` replace its start-up files, and
`tools/gbafix.py` fixes the header.

## How it works

| Part | Where | What |
|---|---|---|
| Game logic | `port/core/zuma.c` | The original's code, ported routine by routine to C. It keeps the original's RAM layout and reads all data (paths, metasprites, tables) from the original's address space, generated from the built ROM by `tools/gen_port.py`. |
| Platform | `port/gba/main.c` | Shows the core's state on the GBA and plays its sounds. |
| Data | `tools/gba_assets.py` | Converts the ROM's graphics and samples to GBA formats at build time. |

- **Picture**: stretched to the GBA screen, 256x240 -> 240x160 (15/16 across,
  2/3 down). Backgrounds are scaled with smoothing at build time into a mode 4
  bitmap; the palette starts with the stage's own colours. The HUD strip (the
  bottom 48 original rows) is redrawn from original pixels with nearest
  neighbour when the level or score digits change.
- **Sprites**: the original's 128 sprites become the GBA's 128 objects, one to
  one. The 16x16 4bpp pixel data is copied unchanged (both use the low nibble
  for the left pixel) and shrunk by the GBA's affine hardware. Palettes are
  converted from VT369 to GBA colour order.
- **Sound**: the 9 samples are decoded to 8-bit PCM at build time. 4 channels
  are mixed in software into Direct Sound A at 18,157 Hz, 304 samples per
  frame. The mix matches the original driver: start/stop/loop, and a clipped
  sum at the driver's level.
- **Input**: D-pad Left/Right moves, A or B fires; Start and Select are passed
  through but the game does not use them.
- **Frame rate**: one game frame per GBA frame (59.73 Hz; the original runs at
  60.10 Hz, 0.6% faster). Measured with `port/test/gbarun.c`: no dropped
  frames in a 3,000-frame session. A typical frame uses 20% of the frame time,
  and the worst case (a frame that redraws the HUD) 66%. The mixer, sprite
  update and HUD redraw run as ARM code from IWRAM. The screen mappings are
  tables because the GBA has no divide instruction.

## Verification

- The core is checked against the original running in Furbtendulator: RAM
  compared after every frame (`make lockstep FURB=path/to/furb_cli`,
  `tools/lockstep.py`). About 21,000 frames covering every game state, game
  over and restart, and level clears into all four stages
  (`tools/patch_state.py` sets up those test situations) were identical.
- The GBA build is checked with `port/test/gbarun.c` (headless mGBA):
  screenshots, audio, and the game's frame counter read from GBA memory every
  frame.

## Real hardware

The GBA BIOS refuses cartridges without Nintendo's logo in the header. The
logo is not in this repository. Emulators (mGBA, ...) run the ROM as it is.
For a flash cartridge, pass `GBA_LOGO=` any GBA ROM you own; `tools/gbafix.py`
copies the 156 logo bytes from it.

## Not done (ideas)

- Pause (Start) and a soft reset key combination.
- Options to restore unused content, e.g. the GAME OVER banner (with its
  missing spacing fixed) and the cut match effect (see unused.md).
- The original's level-progress bar is never updated; the graphics exist
  (unused.md) and could be hooked up.
