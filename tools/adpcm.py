#!/usr/bin/env python3
"""Decode VT369 ADPCM samples (as used by Zuma) to WAV.

    adpcm.py --table FILE IN.adpcm OUT.wav [--rate HZ] [--volume N]

Provenance (this repository is CC0; keep it free of GPL code):
  * decode() and write_wav() are a clean-room implementation, written from
    docs/adpcm_spec.md alone by an implementer who never saw any emulator
    source.  It was checked to give identical output on all 9 samples.
  * The 16x16 step table is NOT in this repository.  The hardware's table is
    documented only in GPL-licensed emulator source, so it is read at run
    time from a file you supply with --table:
      - NintendulatorNRS / Furbtendulator's ADPCM_VT369.cpp: only the 256
        numbers after "stepTable" are read; or
      - a text file with the 256 values, row by row (any separators,
        '#' starts a comment).
    Decoded WAVs are written only where you ask (e.g. dump/, gitignored).
"""
import argparse
import re
import struct
import wave

FRAME_SIZE = 25
CODES_PER_FRAME = 48
END_MARKER = 0xFF
SAMPLE_RATE = 8002          # 10.74 MHz / (0x10000 - $FAC2): the timer period Zuma programs


def _to_s8(value):
    """Wrap an int into -128..127 (keep low 8 bits, sign-extend)."""
    value &= 0xFF
    return value - 0x100 if value & 0x80 else value


def decode(data, table, volume=0x7F):
    """Decode one ADPCM sample from `data` into a list of scaled ints.

    `table` is a 16x16 list of signed step values. Decoding stops at the $FF
    that ends the sample (or at the end of `data` on a frame boundary).
    Raises ValueError if a frame is truncated.
    """
    if len(table) != 16 or any(len(row) != 16 for row in table):
        raise ValueError("table must be 16 lists of 16 ints")

    out = []
    y1 = y2 = 0
    pos = 0
    while pos < len(data) and data[pos] != END_MARKER:
        frame = data[pos:pos + FRAME_SIZE]
        if len(frame) < FRAME_SIZE:
            raise ValueError("truncated frame at offset %d" % pos)
        header = frame[0]
        mode = (header >> 4) & 3
        for n in range(CODES_PER_FRAME):
            byte = frame[1 + n // 2]
            code = (byte >> 4) if n & 1 else (byte & 0x0F)

            row = header & 0x0F
            if n >= 24:
                if header & 0x40:
                    row -= 1
                if header & 0x80:
                    row += 2
            row &= 0x0F

            step = table[row][code]
            if mode == 0:
                y = step
            elif mode == 1:
                y = step + y1
            elif mode == 2:
                y = step + 2 * y1 - y2
            else:
                y = step + y1 - (y2 >> 1)  # >> on ints is a floor shift
            y = _to_s8(y)

            out.append(y * volume)
            y2, y1 = y1, y
        pos += FRAME_SIZE
    return out


def write_wav(path, samples, rate=SAMPLE_RATE):
    """Write `samples` as a mono 16-bit little-endian WAV, clamping values."""
    clamped = [max(-32768, min(32767, int(s))) for s in samples]
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(rate)
        wav.writeframes(struct.pack("<%dh" % len(clamped), *clamped))


def load_table(path):
    """Read the 16x16 step table from a user-supplied file (see the module docstring)."""
    text = open(path, encoding='latin-1').read()
    if 'stepTable' in text:                       # emulator source: numbers after the name
        text = text[text.index('stepTable'):]
        text = text[text.index('=') + 1:]         # skip the [16][16] dimensions
    text = re.sub(r'#.*', '', text)
    vals = [int(v) for v in re.findall(r'-?\d+', text)[:256]]
    if len(vals) != 256 or not all(-128 <= v <= 127 for v in vals):
        raise SystemExit('%s: expected 256 step values between -128 and 127' % path)
    return [vals[r * 16:r * 16 + 16] for r in range(16)]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--table', required=True, help='step table: ADPCM_VT369.cpp or a text file of 256 values')
    ap.add_argument('--rate', type=int, default=SAMPLE_RATE)
    ap.add_argument('--volume', type=lambda v: int(v, 0), default=0x7F)
    ap.add_argument('input')
    ap.add_argument('output')
    a = ap.parse_args()
    samples = decode(open(a.input, 'rb').read(), load_table(a.table), a.volume & 0x7F)
    write_wav(a.output, samples, a.rate)
    print('%s: %d samples, %.2f s' % (a.output, len(samples), len(samples) / a.rate))


if __name__ == '__main__':
    main()
