/*
 * Headless host build of the Zuma core, for testing.
 *
 *   zuma_host INPUT OUTPUT [START_RAM]
 *
 * START_RAM (optional): 4 KiB RAM image to continue from instead of power-on.
 *
 * INPUT: one hex byte per line, the joypad value (Joy1) the original read at
 * the end of each NMI.  OUTPUT: zuma_ram[] (4 KiB) after each frame,
 * concatenated.  tools/lockstep.py compares that with the original running
 * in an emulator.
 */
#include <stdio.h>
#include <stdlib.h>
#include "zuma.h"

/* Sound: only "is channel still playing" matters to the game (State_Lose).
 * Approximate it with each sample's length in frames. */
static int busy_until[4];
static long frame_no;
static const int sample_frames[9] = { 1704, 1808, 116, 285, 53, 54, 105, 209, 100 };

void zuma_plat_play(int ch, int sample, int loop)
{
    busy_until[ch] = loop ? 0x7FFFFFFF : (int)frame_no + sample_frames[sample];
}

uint8_t zuma_plat_active(void)
{
    uint8_t m = 0;
    for (int ch = 0; ch < 4; ch++)
        if (busy_until[ch] > frame_no)
            m |= 1 << ch;
    return m;
}

void zuma_plat_load_stage(int stage) { (void)stage; }

int main(int argc, char **argv)
{
    if (argc != 3 && argc != 4) {
        fprintf(stderr, "usage: zuma_host INPUT OUTPUT [START_RAM]\n");
        return 2;
    }
    FILE *in = fopen(argv[1], "r"), *out = fopen(argv[2], "wb");
    if (!in || !out) {
        perror("zuma_host");
        return 1;
    }
    if (argc == 4) {
        static uint8_t start[0x1000];
        FILE *r = fopen(argv[3], "rb");
        if (!r || fread(start, 1, sizeof start, r) != sizeof start) {
            perror(argv[3]);
            return 1;
        }
        fclose(r);
        zuma_resume(start);
    } else {
        zuma_power_on();
    }
    unsigned b;
    while (fscanf(in, "%x", &b) == 1) {
        zuma_frame((uint8_t)b);
        frame_no++;
        fwrite(zuma_ram, 1, sizeof zuma_ram, out);
    }
    fclose(out);
    return 0;
}
