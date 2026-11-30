; =============================================================================
; PRG ROM data banks $00-$31.
;
; Built from the editable files in assets/ by tools/assets.py (`make` runs
; `assets.py build`); assets/ itself is extracted from baserom.nes the first
; time you build.  No game data is stored in the repository.
; Formats: docs/data_formats.md.  Region list: REGIONS in tools/assets.py.
;
; Every region has a label, and the code finds its data only through these
; labels (bank = label >> 13, CPU address = $8000 + (label & $1FFF)), so
; regions may change size.  Labels in this segment are ROM offsets (24-bit).
; The PRGDATA_* segments start on 8 KiB boundaries (align = $2000 in
; zuma.cfg): that reproduces the original layout and keeps tile data where
; the hardware needs it (tile bases are set in 8 KiB units).
; =============================================================================


.segment "PRGDATA_SPR"                    ; starts on an 8 KiB boundary (zuma.cfg)
; sprites (original: $00000-$01FFF): sprite graphics, 4bpp 16x16
Gfx_Sprites:
        .incbin "build/data/sprites.bin"

.segment "PRGDATA_BG0"                    ; starts on an 8 KiB boundary (zuma.cfg)
; stage0_tiles (original: $02000-$0FFFF): background tiles, 8bpp 8x8 (8 KiB aligned: the tile base is set in 8 KiB units)
Gfx_Stage0Tiles:
        .incbin "build/data/stage0_tiles.bin"

.segment "PRGDATA_BG1"                    ; starts on an 8 KiB boundary (zuma.cfg)
; stage1_tiles (original: $10000-$1FFFF): background tiles, 8bpp 8x8 (8 KiB aligned: the tile base is set in 8 KiB units)
Gfx_Stage1Tiles:
        .incbin "build/data/stage1_tiles.bin"

.segment "PRGDATA_BG2"                    ; starts on an 8 KiB boundary (zuma.cfg)
; stage2_tiles (original: $20000-$2DFFF): background tiles, 8bpp 8x8 (8 KiB aligned: the tile base is set in 8 KiB units)
Gfx_Stage2Tiles:
        .incbin "build/data/stage2_tiles.bin"

.segment "PRGDATA_BG3"                    ; starts on an 8 KiB boundary (zuma.cfg)
; stage3_tiles (original: $2E000-$3DFFF): background tiles, 8bpp 8x8 (8 KiB aligned: the tile base is set in 8 KiB units)
Gfx_Stage3Tiles:
        .incbin "build/data/stage3_tiles.bin"

.segment "PRGDATA_STAGE"                    ; palettes, nametables, paths (follows BG3)
; sprites_pal (original: $3E000-$3E07F): palette, 15-bit colours
Pal_Sprites:
        .incbin "build/data/sprites_pal.bin"

; stage0_pal (original: $3E080-$3E15F): palette, 15-bit colours
Pal_Stage0:
        .incbin "build/data/stage0_pal.bin"

; stage0_nt (original: $3E160-$3E55F): nametable + attributes
NT_Stage0:
        .incbin "build/data/stage0_nt.bin"

; stage1_pal (original: $3E560-$3E63B): palette, 15-bit colours
Pal_Stage1:
        .incbin "build/data/stage1_pal.bin"

; stage1_nt (original: $3E63C-$3EA3B): nametable + attributes
NT_Stage1:
        .incbin "build/data/stage1_nt.bin"

; stage2_pal (original: $3EA3C-$3EB17): palette, 15-bit colours
Pal_Stage2:
        .incbin "build/data/stage2_pal.bin"

; stage2_nt (original: $3EB18-$3EF17): nametable + attributes
NT_Stage2:
        .incbin "build/data/stage2_nt.bin"

; stage3_pal (original: $3EF18-$3EFF7): palette, 15-bit colours
Pal_Stage3:
        .incbin "build/data/stage3_pal.bin"

; stage3_nt (original: $3EFF8-$3F3F7): nametable + attributes
NT_Stage3:
        .incbin "build/data/stage3_nt.bin"

; path0 (original: $3F3F8-$3FA37): path table, (Y, X) per step
Path0:
        .incbin "build/data/path0.bin"

; path1 (original: $3FA38-$40229): path table, (Y, X) per step
Path1:
        .incbin "build/data/path1.bin"

; path2 (original: $4022A-$40975): path table, (Y, X) per step
Path2:
        .incbin "build/data/path2.bin"

; path3 (original: $40976-$411B5): path table, (Y, X) per step
Path3:
        .incbin "build/data/path3.bin"

.segment "PRGDATA_SND"                    ; starts on an 8 KiB boundary (zuma.cfg)
; sample0 (original: $42000-$4EFD0): ADPCM sample
Sample0:
        .incbin "build/data/sample0.bin"

; sample1 (original: $4EFD1-$5CC3A): ADPCM sample
Sample1:
        .incbin "build/data/sample1.bin"

; sample2 (original: $5CC3B-$5DA4B): ADPCM sample
Sample2:
        .incbin "build/data/sample2.bin"

; sample3 (original: $5DA4C-$5FCF7): ADPCM sample
Sample3:
        .incbin "build/data/sample3.bin"

; sample4 (original: $5FCF8-$6036A): ADPCM sample
Sample4:
        .incbin "build/data/sample4.bin"

; sample5 (original: $6036B-$609F6): ADPCM sample
Sample5:
        .incbin "build/data/sample5.bin"

; sample6 (original: $609F7-$616C2): ADPCM sample
Sample6:
        .incbin "build/data/sample6.bin"

; sample7 (original: $616C3-$63027): ADPCM sample
Sample7:
        .incbin "build/data/sample7.bin"

; sample8 (original: $63028-$63C44): ADPCM sample
Sample8:
        .incbin "build/data/sample8.bin"

SamplesEnd:
; Free space up to $75FFF (end of bank $3A): filled with zeros by ld65
; (MEMORY PRG00 in zuma.cfg).  In the original the samples end at $63C44,
; so about 73 KiB are free for longer samples or bigger data; ld65 reports
; an overflow if the data no longer fits.

.segment "PRGEMPTY"
; $78000-$7BFFF  banks $3C-$3D: UNUSED, all zero (filled by ld65).  Mapped
;                at $8000-$BFFF at reset (VT_PRG8000 = $3C, VT_PRGA000 = $3D)
;                until the game points those windows at data.
