# ROM map

512 KiB PRG ROM, no CHR ROM (OneBus: the PPU reads graphics from PRG ROM).
Offsets are PRG ROM offsets (subtract 16 from file offsets).

| ROM range | Banks | Contents | Source |
|---|---|---|---|
| $00000-$3DFFF | $00-$1E | graphics (4bpp CHR; read by the PPU via $2012-$201A). Banks $00-$0F and $0F-$1E have very similar layouts, possibly the two plane pairs of 4bpp data. | `.incbin` |
| $3E000-$41FFF | $1F-$20 | stage data: the 4 path tables (2 bytes, Y and X, per path step; read by `GetPathXY` via `PathBankTable`/`PathBaseTable`, lengths in `PathEndTable`), and the nametables and palettes DMA'd by `DMA_LoadNametable` / `DMA_LoadPalette` from bank $1F | `.incbin` |
| $42000-$63C44 | $21-$31 | 9 ADPCM samples, played by the sound CPU (see `SampleTable`) | `.incbin` |
| $64000-$75FFF | $32-$3A | empty | `.res` |
| $76000-$761C9 | $3B | sound CPU interface code + `SampleTable`, mapped at $6000 (`$4112 = $3B`, `$411C` bit 6) | `src/bank3b.s` |
| $78000-$7BFFF | $3C-$3D | empty | `.res` |
| $7C000-$7D437 | $3E | main program, fixed at $C000-$DFFF | `src/bank3e.s` |
| $7D438-$7D857 | $3E | sound CPU boot stub (runs at $1F60) and driver (runs at $0200), plain 6502 | `src/sndcpu.s` |
| $7E000-$7FFFF | $3F | empty apart from the vectors, fixed at $E000-$FFFF | `src/bank3f.s` |

Note on bank numbers at $C000/$E000: the hardware fixes those windows to banks
$FE/$FF, masked by the 64-bank inner size ($410B = $88), which gives $3E/$3F.

## CPU memory map in use

| CPU range | What |
|---|---|
| $0000-$07FF | RAM. $0100-$0105 hold the NMI/IRQ `JMP` trampolines, $0106 the RNG state, $0107-$010B saved settings, $0200-$03FF shadow OAM (512-byte VT369 OAM, four planes) |
| $0800-$0FFF | extra RAM (VT09+). If $0FFF = $55 at reset, `LCD_Init` is skipped. The game never writes $0FFF itself, so the flag is presumably set by whatever ran before it (a multi-game menu or the internal ROM) |
| $2000-$20FF | PPU and VT PPU registers |
| $3000-$3FFF | CPU window onto nametable VRAM $2000-$2FFF; the HUD is drawn through it (`DrawHUD`) |
| $4000-$41FF | APU, DMA, OneBus registers, ALU ($4130-$4137), GPIO ($4140-$415F) |
| $4800-$4FFF | RAM shared with the sound CPU (its $1800-$1FFF) |
| $6000-$7FFF | ROM bank $3B |
| $8000-$BFFF | switchable: stage / screen data banks |
| $C000-$FFFF | fixed: banks $3E/$3F |
