; =============================================================================
; PRG ROM data banks that are not (yet) disassembled.
;
; Their contents are copied from baserom.nes at build time, so no game assets
; live in this repository.  See docs/rom_map.md for what each range holds.
; =============================================================================

.segment "PRGDATA"

; $00000-$3FFFF  banks $00-$1F: graphics (CHR, read by the PPU through the
;                $2012-$201A video bank registers)
        .incbin "baserom.nes", $10 + $00000, $40000

; $40000-$41FFF  bank $20
        .incbin "baserom.nes", $10 + $40000, $2000

; $42000-$63FFF  banks $21-$31
        .incbin "baserom.nes", $10 + $42000, $22000

; $64000-$75FFF  banks $32-$3A: UNUSED, all zero
        .repeat 9               ; 9 x 8 KiB
        .res    $2000, $00
        .endrepeat

.segment "PRGEMPTY"
; $78000-$7BFFF  banks $3C-$3D: UNUSED, all zero.  Mapped at $8000-$BFFF at
;                reset (VT_PRG8000 = $3C, VT_PRGA000 = $3D) until the game
;                points those windows at data.
        .res    $4000, $00
