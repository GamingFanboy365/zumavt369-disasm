; =============================================================================
; PRG ROM data banks $00-$31.
;
; Built from the editable files in assets/ by tools/assets.py (`make` runs
; `assets.py build`); assets/ itself is extracted from baserom.nes the first
; time you build.  No game data is stored in the repository.
; Formats: docs/data_formats.md.  Region list: REGIONS in tools/assets.py
; (keep this file in the same order).
; The samples may change size (edited WAVs are re-encoded): SampleTable in
; bank3b.s points at the Sample0-Sample8 labels, so it follows them.
; =============================================================================

.segment "PRGDATA"                   ; labels here are ROM offsets (24-bit)

; $00000-$01FFF  sprites: sprite graphics, 4bpp 16x16
        .incbin "build/data/sprites.bin"

; $02000-$0FFFF  stage0_tiles: background tiles, 8bpp 8x8
        .incbin "build/data/stage0_tiles.bin"

; $10000-$1FFFF  stage1_tiles: background tiles, 8bpp 8x8
        .incbin "build/data/stage1_tiles.bin"

; $20000-$2DFFF  stage2_tiles: background tiles, 8bpp 8x8
        .incbin "build/data/stage2_tiles.bin"

; $2E000-$3DFFF  stage3_tiles: background tiles, 8bpp 8x8
        .incbin "build/data/stage3_tiles.bin"

; $3E000-$3E07F  sprites_pal: palette, 15-bit colours
        .incbin "build/data/sprites_pal.bin"

; $3E080-$3E15F  stage0_pal: palette, 15-bit colours
        .incbin "build/data/stage0_pal.bin"

; $3E160-$3E55F  stage0_nt: nametable + attributes
        .incbin "build/data/stage0_nt.bin"

; $3E560-$3E63B  stage1_pal: palette, 15-bit colours
        .incbin "build/data/stage1_pal.bin"

; $3E63C-$3EA3B  stage1_nt: nametable + attributes
        .incbin "build/data/stage1_nt.bin"

; $3EA3C-$3EB17  stage2_pal: palette, 15-bit colours
        .incbin "build/data/stage2_pal.bin"

; $3EB18-$3EF17  stage2_nt: nametable + attributes
        .incbin "build/data/stage2_nt.bin"

; $3EF18-$3EFF7  stage3_pal: palette, 15-bit colours
        .incbin "build/data/stage3_pal.bin"

; $3EFF8-$3F3F7  stage3_nt: nametable + attributes
        .incbin "build/data/stage3_nt.bin"

; $3F3F8-$3FA37  path0: path table, (Y, X) per step
        .incbin "build/data/path0.bin"

; $3FA38-$40229  path1: path table, (Y, X) per step
        .incbin "build/data/path1.bin"

; $4022A-$40975  path2: path table, (Y, X) per step
        .incbin "build/data/path2.bin"

; $40976-$411B5  path3: path table, (Y, X) per step
        .incbin "build/data/path3.bin"

; $411B6-$41FFF  zero fill (unused)
        .res    $0E4A, $00

; at $42000-$4EFD0  sample0: ADPCM sample
Sample0:
        .incbin "build/data/sample0.bin"

; at $4EFD1-$5CC3A  sample1: ADPCM sample
Sample1:
        .incbin "build/data/sample1.bin"

; at $5CC3B-$5DA4B  sample2: ADPCM sample
Sample2:
        .incbin "build/data/sample2.bin"

; at $5DA4C-$5FCF7  sample3: ADPCM sample
Sample3:
        .incbin "build/data/sample3.bin"

; at $5FCF8-$6036A  sample4: ADPCM sample
Sample4:
        .incbin "build/data/sample4.bin"

; at $6036B-$609F6  sample5: ADPCM sample
Sample5:
        .incbin "build/data/sample5.bin"

; at $609F7-$616C2  sample6: ADPCM sample
Sample6:
        .incbin "build/data/sample6.bin"

; at $616C3-$63027  sample7: ADPCM sample
Sample7:
        .incbin "build/data/sample7.bin"

; at $63028-$63C44  sample8: ADPCM sample
Sample8:
        .incbin "build/data/sample8.bin"

SamplesEnd:
; Free space up to $75FFF (end of bank $3A): filled with zeros by ld65
; (MEMORY PRG00 in zuma.cfg).  In the original ROM the samples end at $63C44,
; so $63C45-$75FFF (about 73 KiB) is free for longer samples; ld65 reports
; an overflow if they ever need more.

.segment "PRGEMPTY"
; $78000-$7BFFF  banks $3C-$3D: UNUSED, all zero.  Mapped at $8000-$BFFF at
;                reset (VT_PRG8000 = $3C, VT_PRGA000 = $3D) until the game
;                points those windows at data.
        .res    $4000, $00
