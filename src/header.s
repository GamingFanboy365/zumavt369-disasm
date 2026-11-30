; NES 2.0 header
.segment "HEADER"
        .byte   "NES", $1A
        .byte   $20             ; PRG ROM: 32 x 16 KiB = 512 KiB
        .byte   $00             ; CHR ROM: none (OneBus: graphics live in PRG ROM)
        .byte   $00             ; mapper 256 low nibble 0, horizontal mirroring
        .byte   $0B             ; NES 2.0, console type 3 = extended
        .byte   $D1             ; submapper 13 (Cube Tech opcode encryption), mapper bits 8-11 = 1
        .byte   $00             ; PRG/CHR size MSBs
        .byte   $00             ; PRG RAM / NVRAM: none
        .byte   $00             ; CHR RAM: none
        .byte   $00             ; timing: NTSC
        .byte   $0A             ; extended console type $A = VT369
        .byte   $00             ; misc ROMs: none (the VT369 internal ROM is not included)
        .byte   $01             ; default expansion device: standard controller
