/*
 * Headless GBA runner for testing the GBA build, on libmgba (mGBA's library).
 *
 *   gbarun ROM FRAMES OUTPREFIX [FIRST-LAST:KEYS ...] [--shot F,F,...]
 *
 * KEYS is a hex GBA key mask (1 A, 2 B, 4 Select, 8 Start, 10 Right, 20 Left,
 * 40 Up, 80 Down).  Writes OUTPREFIX.raw (mono 16-bit audio, 32768 Hz) and
 * OUTPREFIX_NNNNN.ppm screenshots of the listed frames.  With FCADDR=hexaddr
 * and FCOUT=file it also records one byte of memory per frame (e.g. the
 * game's FrameCounter, to check that no frame is dropped), and with
 * PROFADDR=hexaddr the 4 scanline counts of a GBA_CFLAGS=-DPROFILE build.
 *
 * Build: cc -O2 -o gbarun port/test/gbarun.c -lmgba   (Debian/Ubuntu: libmgba-dev)
 */
#include <mgba/core/core.h>
#include <mgba/core/blip_buf.h>
#include <mgba-util/vfs.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int want(const char *list, int f) {
    char buf[4096]; strncpy(buf, list, sizeof buf - 1); buf[sizeof buf - 1] = 0;
    for (char *t = strtok(buf, ","); t; t = strtok(NULL, ",")) if (atoi(t) == f) return 1;
    return 0;
}
static unsigned FCADDR;
int main(int argc, char **argv) {
    FILE *fc = getenv("FCADDR") ? fopen(getenv("FCOUT"), "wb") : NULL; if (fc) FCADDR = strtoul(getenv("FCADDR"), 0, 16);
    const char *rom = argv[1]; int frames = atoi(argv[2]); const char *pre = argv[3];
    const char *shots = ""; 
    struct mCore *core = mCoreFind(rom);
    if (!core) { fprintf(stderr, "no core\n"); return 1; }
    core->init(core);
    mCoreInitConfig(core, NULL);
    unsigned w, h; core->desiredVideoDimensions(core, &w, &h);
    color_t *buf = malloc(w * h * sizeof(color_t));
    core->setVideoBuffer(core, buf, w);
    core->setAudioBufferSize(core, 2048);
    struct VFile *vf = VFileOpen(rom, 0);
    if (!core->loadROM(core, vf)) { fprintf(stderr, "load failed\n"); return 1; }
    core->reset(core);
    blip_set_rates(core->getAudioChannel(core, 0), core->frequency(core), 32768);
    blip_set_rates(core->getAudioChannel(core, 1), core->frequency(core), 32768);
    char path[512]; snprintf(path, sizeof path, "%s.raw", pre);
    FILE *aud = fopen(path, "wb");
    for (int i = 4; i < argc; i++) if (!strcmp(argv[i], "--shot") && i + 1 < argc) shots = argv[i + 1];
    for (int f = 0; f < frames; f++) {
        uint32_t keys = 0;
        for (int i = 4; i < argc; i++) {
            if (!strcmp(argv[i], "--shot")) { i++; continue; }
            int a, b; unsigned k; if (sscanf(argv[i], "%d-%d:%x", &a, &b, &k) == 3 && f >= a && f <= b) keys |= k;
        }
        core->setKeys(core, keys);
        core->runFrame(core);
        if (fc) { unsigned char v = core->busRead8(core, FCADDR); fwrite(&v, 1, 1, fc); if (getenv("PROFADDR")) { unsigned pa = strtoul(getenv("PROFADDR"), 0, 16); for (int k = 0; k < 4; k++) { unsigned short w = core->busRead16(core, pa + 2 * k); fwrite(&w, 2, 1, fc); } } }
        short s[2048]; int n = blip_read_samples(core->getAudioChannel(core, 0), s, 2048, 0);
        fwrite(s, 2, n, aud); blip_read_samples(core->getAudioChannel(core, 1), s, 2048, 0);
        if (want(shots, f)) {
            snprintf(path, sizeof path, "%s_%05d.ppm", pre, f);
            FILE *o = fopen(path, "wb"); fprintf(o, "P6 %u %u 255\n", w, h);
            for (unsigned p = 0; p < w * h; p++) { uint32_t c = buf[p]; unsigned char rgb[3] = { c & 0xFF, (c >> 8) & 0xFF, (c >> 16) & 0xFF }; fwrite(rgb, 1, 3, o); }
            fclose(o);
        }
    }
    fclose(aud);
    core->deinit(core);
    return 0;
}
