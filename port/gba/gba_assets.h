/* Data made by tools/gba_assets.py from the built ROM (build/gba/gba_assets.c). */
#include <stdint.h>
extern const uint16_t *const gfx_bg[4];        /* 240x160 mode 4 bitmaps, 2 pixels per halfword */
extern const uint16_t *const pal_bg[4];        /* 256 GBA colours each */
extern const uint8_t *const hud_strip[4];      /* original rows 192-239, 256 wide, 8bpp */
extern const uint8_t *const attr[4];           /* attribute tables (tile pages) */
extern const uint8_t *const hud_tiles[4];      /* 4 pages x tiles 0-39, 64 bytes each */
extern const uint8_t bg_black[4];              /* palette index of black */
extern const uint8_t gfx_sprites[];            /* 16x16 4bpp objects, 128 bytes each */
extern const uint32_t gfx_sprites_size;
extern const uint16_t pal_sprites[64];
extern const int8_t *const pcm[9];             /* samples, signed 8-bit, 8002 Hz */
extern const uint32_t pcm_len[9];
