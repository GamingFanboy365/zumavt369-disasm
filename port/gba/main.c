/*
 * Game Boy Advance platform layer for the Zuma port.
 *
 * Runs the portable core (port/core) once per frame and shows its state:
 *   - the stage background, scaled at build time to fill the screen
 *     (256x240 -> 240x160: 15/16 across, 2/3 down), as a mode 4 bitmap;
 *   - the bottom of the screen (HUD) redrawn from original-resolution
 *     pixels when the digits change, scaled with nearest neighbour;
 *   - the original's 128 sprites as 128 GBA objects, scaled in hardware;
 *   - the samples mixed in software (3-4 channels) into Direct Sound A.
 * One game frame per GBA frame: ~59.73 frames per second, the original's speed.
 */
#include <stdint.h>
#include "zuma.h"
#include "ram.h"
#include "gba_assets.h"

/* ---- hardware ------------------------------------------------------------------- */
#define REG16(a)        (*(volatile uint16_t *)(a))
#define REG32(a)        (*(volatile uint32_t *)(a))
#define DISPCNT         REG16(0x04000000)
#define DISPSTAT        REG16(0x04000004)
#define KEYINPUT        REG16(0x04000130)
#define IE              REG16(0x04000200)
#define WAITCNT         REG16(0x04000204)
#define IME             REG16(0x04000208)
#define SOUNDCNT_L      REG16(0x04000080)
#define SOUNDCNT_H      REG16(0x04000082)
#define SOUNDCNT_X      REG16(0x04000084)
#define FIFO_A          0x040000A0
#define DMA1SAD         REG32(0x040000BC)
#define DMA1DAD         REG32(0x040000C0)
#define DMA1CNT_H       REG16(0x040000C6)
#define TM0CNT_L        REG16(0x04000100)
#define TM0CNT_H        REG16(0x04000102)
#define VRAM            ((volatile uint16_t *)0x06000000)
#define OBJ_TILES       ((volatile uint16_t *)0x06014000)   /* mode 4: tiles 512+ */
#define BG_PAL          ((volatile uint16_t *)0x05000000)
#define OBJ_PAL         ((volatile uint16_t *)0x05000200)
#define OAM             ((volatile uint16_t *)0x07000000)

#ifdef PROFILE                          /* make gba GBA_CFLAGS=-DPROFILE */
#define VCOUNT          REG16(0x04000006)
volatile uint16_t prof[4];              /* scanline after each step of the frame */
#define PROF(n)         (prof[n] = VCOUNT)
#else
#define PROF(n)         ((void)0)
#endif

/* Hot code runs as ARM code from IWRAM (32-bit, no wait states). */
#define FAST __attribute__((section(".iwram"), target("arm"), noinline))

static void vblank_wait(void) { __asm__ volatile("swi 0x05" ::: "r0", "r1", "r2", "r3"); }

static void copy16(volatile uint16_t *d, const uint16_t *s, int n)
{
    while (n--)
        *d++ = *s++;
}

/* ---- screen geometry ---------------------------------------------------------- */
/* Original 256x240 -> GBA 240x160: x * 15 / 16, y * 2 / 3.  The GBA has no
 * divide instruction, so the mappings are tables, filled once at start-up. */
#define HUD_Y   192             /* original rows 192-239 = GBA rows 128-159 */
#define T_OFS   32              /* tables cover -32..287 */
static int16_t sx_tab[320], sy_tab[320];
static uint16_t hud_x[240];      /* GBA x -> original x */
static uint8_t hud_y[32];        /* GBA HUD row -> original row - HUD_Y */

static void init_tables(void)
{
    for (int i = 0; i < 320; i++) {
        int v = i - T_OFS;
        sx_tab[i] = v >= 0 ? v * 15 / 16 : -((-v * 15 + 15) / 16);
        sy_tab[i] = v >= 0 ? v * 2 / 3 : -((-v * 2 + 2) / 3);
    }
    for (int x = 0; x < 240; x++)
        hud_x[x] = x * 16 / 15;
    for (int y = 0; y < 32; y++)
        hud_y[y] = y * 3 / 2;
}

static int stage = -1;
static uint8_t hud[48 * 256] __attribute__((section(".ewram")));   /* bottom of the screen, original resolution */
static uint8_t hud_shown[0x1000] __attribute__((section(".ewram")));

void zuma_plat_load_stage(int s)
{
    stage = s;
    copy16(BG_PAL, pal_bg[s], 256);
    copy16(VRAM, gfx_bg[s], 240 * 160 / 2);
    for (int i = 0; i < 48 * 256; i++)
        hud[i] = hud_strip[s][i];
    for (int i = 0; i < 0x1000; i++)
        hud_shown[i] = 0xFF;            /* force a HUD redraw */
}

/* Tile page of nametable cell (row, col): the attribute bits (see data_formats.md). */
static int tile_page(int row, int col)
{
    return attr[stage][row / 4 * 8 + col / 4] >> ((row & 2) << 1 | (col & 2)) & 3;
}

/* Copy changed HUD cells (written by the core's DrawHUD) into hud[] and
 * rescale the bottom of the screen. */
FAST static void update_hud(void)
{
    int changed = 0;
    for (int row = 24; row < 30; row++)
        for (int col = 0; col < 32; col++) {
            int a = row * 32 + col;     /* $3000 window offset = nametable cell */
            uint8_t t = zuma_ntwin[a];
            if (t == 0 || t == hud_shown[a] || t >= 40)
                continue;               /* DrawHUD only writes digit tiles (10-38) */
            hud_shown[a] = t;
            const uint8_t *g = hud_tiles[stage] + (tile_page(row, col) * 40 + t) * 64;
            for (int y = 0; y < 8; y++)
                for (int x = 0; x < 8; x++)
                    hud[(row * 8 + y - HUD_Y) * 256 + col * 8 + x] = g[y * 8 + x];
            changed = 1;
        }
    if (!changed)
        return;
    for (int dy = 0; dy < 32; dy++) {
        const uint8_t *src = hud + hud_y[dy] * 256;
        volatile uint16_t *dst = VRAM + (128 + dy) * 120;
        for (int dx = 0; dx < 240; dx += 2)
            *dst++ = src[hud_x[dx]] | src[hud_x[dx + 1]] << 8;
    }
}

/* ---- sprites -------------------------------------------------------------------- */
static uint16_t oam[128 * 4];

FAST static void update_sprites(void)
{
    for (int i = 0; i < 128; i++) {
        uint8_t a = OAM_Attr[i];
        int x = OAM_X[i] - (a & 0x40 ? 256 : 0);       /* $201D bit 3: bits 6/7 = negative */
        int y = OAM_Y[i] - (a & 0x80 ? 256 : 0);
        uint16_t *o = &oam[i * 4];
        if (y >= 240 || y <= -16 || x >= 256 || x <= -16) {    /* table range: -8..263 */
            o[0] = 0x0200;              /* hidden */
            continue;
        }
        int tile = (OAM_Tile[i] | (a << 6 & 0x700)) >> 1;  /* 16x16 sprite number */
        int pal = (a & 3) | (a >> 3 & 4);
        int gx = sx_tab[x + 8 + T_OFS] - 8;                /* scale the centre */
        int gy = sy_tab[y + 8 + T_OFS] - 8;
        o[0] = (gy & 0xFF) | 0x0100;                       /* affine, 4bpp, square */
        o[1] = (gx & 0x1FF) | 0x4000;                      /* 16x16, affine group 0 */
        o[2] = (512 + tile * 4) | pal << 12;
    }
    /* affine group 0: texture steps 16/15 across, 3/2 down (8.8 fixed point) */
    oam[3] = 273;
    oam[7] = 0;
    oam[11] = 0;
    oam[15] = 384;
}

/* ---- sound ---------------------------------------------------------------------- */
#define MIX_RATE    18157           /* 16.78 MHz / 924 */
#define MIX_LEN     304             /* per frame at 59.73 Hz */
#define FRAC        12              /* sample position: 20.12 fixed point */
#define STEP        ((uint32_t)((8002ull << FRAC) / MIX_RATE))

static struct { const int8_t *data; uint32_t len, pos; int loop, on; } chan[4];
static int8_t mixbuf[2][MIX_LEN] __attribute__((aligned(4)));
static int mixcur;

void zuma_plat_play(int ch, int sample, int loop)
{
    chan[ch].data = pcm[sample];
    chan[ch].len = pcm_len[sample] << FRAC;
    chan[ch].pos = 0;
    chan[ch].loop = loop;
    chan[ch].on = pcm_len[sample] != 0;
}

uint8_t zuma_plat_active(void)
{
    uint8_t m = 0;
    for (int ch = 0; ch < 4; ch++)
        if (chan[ch].on)
            m |= 1 << ch;
    return m;
}

static void sound_init(void)
{
    SOUNDCNT_X = 0x0080;                    /* sound on */
    SOUNDCNT_L = 0;
    SOUNDCNT_H = 0x0B04;                    /* DS A: 100%, left+right, timer 0, reset FIFO */
    TM0CNT_L = 65536 - 924;
    TM0CNT_H = 0x0080;
}

/* Called right after vblank: start playing the buffer mixed last frame,
 * then mix the next one. */
FAST static void sound_frame(void)
{
    DMA1CNT_H = 0;
    DMA1SAD = (uint32_t)mixbuf[mixcur];
    DMA1DAD = FIFO_A;
    DMA1CNT_H = 0xB640;                     /* repeat, 32-bit, FIFO timing, enable */
    mixcur ^= 1;
    int8_t *out = mixbuf[mixcur];
    for (int i = 0; i < MIX_LEN; i++) {
        int s = 0;
        for (int ch = 0; ch < 4; ch++) {
            if (!chan[ch].on)
                continue;
            s += chan[ch].data[chan[ch].pos >> FRAC];
            chan[ch].pos += STEP;
            if (chan[ch].pos >= chan[ch].len) {
                if (chan[ch].loop)
                    chan[ch].pos -= chan[ch].len;
                else
                    chan[ch].on = 0;
            }
        }
        s >>= 1;                            /* the driver's level: high byte of y * 127 */
        out[i] = s > 127 ? 127 : s < -128 ? -128 : s;
    }
}

/* ---- input ---------------------------------------------------------------------- */
static uint8_t read_buttons(void)
{
    uint16_t k = ~KEYINPUT;
    uint8_t b = 0;
    if (k & 0x001) b |= ZUMA_A;
    if (k & 0x002) b |= ZUMA_B;
    if (k & 0x004) b |= ZUMA_SELECT;
    if (k & 0x008) b |= ZUMA_START;
    if (k & 0x010) b |= ZUMA_RIGHT;
    if (k & 0x020) b |= ZUMA_LEFT;
    if (k & 0x040) b |= ZUMA_UP;
    if (k & 0x080) b |= ZUMA_DOWN;
    return b;
}

int main(void)
{
    WAITCNT = 0x4317;                       /* fast ROM access with prefetch */
    DISPCNT = 0x0080;                       /* forced blank while setting up */
    init_tables();
    copy16(OBJ_TILES, (const uint16_t *)gfx_sprites, gfx_sprites_size / 2);
    copy16(OBJ_PAL, pal_sprites, 64);
    for (int i = 0; i < 128; i++)
        oam[i * 4] = 0x0200;
    sound_init();
    DISPSTAT = 0x0008;                      /* vblank interrupt */
    IE = 0x0001;
    IME = 1;
    zuma_power_on();                        /* loads stage 0 */
    DISPCNT = 0x1444;                       /* mode 4, BG2, objects, 1D tiles */
    for (;;) {
        vblank_wait();
        copy16(OAM, oam, 128 * 4);
        sound_frame();
        PROF(0);
        zuma_frame(read_buttons());
        PROF(1);
        update_sprites();
        PROF(2);
        update_hud();
        PROF(3);
    }
}
