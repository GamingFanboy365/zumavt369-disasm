/*
 * Zuma (VT369) game logic, ported to portable C from src/bank3e.s.
 *
 * The port keeps the original's RAM layout (zuma_ram[], names from
 * include/ram.inc via the generated ram.h) and reads all constant data
 * through the original's CPU address space (generated romdata.c), so it can
 * be checked byte for byte against the original running in an emulator.
 *
 * One call to zuma_frame() is one NMI of the original: the whole game
 * advances one 60 Hz frame, then the main loop's work (start level, game
 * over) runs.  The platform draws from the shadow OAM (OAM_Y/Tile/Attr/X
 * planes) and the HUD values, and plays sounds through the callbacks below.
 */
#ifndef ZUMA_H
#define ZUMA_H

#include <stdint.h>

extern uint8_t zuma_ram[0x1000];       /* original RAM $0000-$0FFF */
extern uint8_t zuma_ntwin[0x1000];     /* VT369 $3000-$3FFF nametable window (HUD) */

/* Buttons as the original reads them (Joy1): bit 7..0 = A B Select Start Up Down Left Right */
enum {
    ZUMA_RIGHT = 0x01, ZUMA_LEFT = 0x02, ZUMA_DOWN = 0x04, ZUMA_UP = 0x08,
    ZUMA_START = 0x10, ZUMA_SELECT = 0x20, ZUMA_B = 0x40, ZUMA_A = 0x80,
};

/* Power on: the original's Reset up to and including the first StartLevel. */
void zuma_power_on(void);

/* Continue from a RAM image of the original (taken right after an NMI and
 * outside the game-over wait), e.g. for testing from a savestate. */
void zuma_resume(const uint8_t ram[0x1000]);

/* One frame (one NMI).  buttons = what the joypad read at the end of this
 * NMI returns (it is used from the next frame on, as in the original). */
void zuma_frame(uint8_t buttons);

/* ---- provided by the platform ---------------------------------------------- */
/* Start sample `sample` (0-8) on channel `ch` (0-3); `loop` from SampleTable. */
void zuma_plat_play(int ch, int sample, int loop);
/* Bit n set while channel n is still playing (the driver's Snd_Active). */
uint8_t zuma_plat_active(void);
/* Called when the original would load a stage's palette and nametable
 * (StartLevel -> SetVideoMode). */
void zuma_plat_load_stage(int stage);

#endif
