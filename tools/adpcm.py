#!/usr/bin/env python3
"""Convert VT369 ADPCM samples (as used by Zuma) to and from WAV.

    adpcm.py decode --table FILE IN.adpcm OUT.wav
    adpcm.py encode --table FILE IN.wav OUT.adpcm

WAV files are mono, 16-bit, 8002 Hz; a decoded 8-bit value y is stored as
y * 256, so decoding and re-encoding an unchanged WAV gives the same values.
encode accepts other WAVs too (stereo is mixed down, other rates are
resampled linearly, 8-bit is widened).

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
  * The encoder (encode() and below) is original work written from the same
    spec; emulators only decode, so there is no GPL counterpart to it.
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


# ---- encoder ----------------------------------------------------------------------
# Written from docs/adpcm_spec.md.  For each frame it tries all 255 usable
# headers ($FF would end the sample), picks for every code in turn the
# 4-bit value whose decoded output is nearest to the target (greedy), and
# keeps the header with the smallest total squared error.  Ties go to the
# lowest header, so the output is deterministic.  The predictor state carries
# from frame to frame exactly as in the decoder.

def encode(targets, table):
    """Signed 8-bit target values -> ADPCM bytes (frames + $FF)."""
    import numpy as np                              # only needed for encoding
    T = np.array(table, dtype=np.int32)
    if T.shape != (16, 16):
        raise ValueError("table must be 16 lists of 16 ints")
    hdr = np.arange(256)
    row0 = hdr & 0x0F
    row1 = (row0 - ((hdr >> 6) & 1) + 2 * ((hdr >> 7) & 1)) & 0x0F
    mode = (hdr >> 4) & 3
    idx = np.arange(256)
    out = bytearray()
    y1 = y2 = 0
    x = list(targets)
    if len(x) % CODES_PER_FRAME:
        x += [0] * (CODES_PER_FRAME - len(x) % CODES_PER_FRAME)   # pad with silence
    for f in range(0, len(x), CODES_PER_FRAME):
        Y1 = np.full(256, y1, dtype=np.int32)
        Y2 = np.full(256, y2, dtype=np.int32)
        err = np.zeros(256, dtype=np.int64)
        codes = np.zeros((256, CODES_PER_FRAME), dtype=np.int32)
        for n in range(CODES_PER_FRAME):
            steps = T[row0 if n < 24 else row1]                     # (256, 16)
            pred = np.select([mode == 0, mode == 1, mode == 2],
                             [0, Y1, 2 * Y1 - Y2], Y1 - (Y2 >> 1))
            cand = ((pred[:, None] + steps + 128) & 0xFF) - 128      # 8-bit wrap
            e = (cand - x[f + n]) ** 2
            best = np.argmin(e, axis=1)
            err += e[idx, best]
            codes[:, n] = best
            Y2, Y1 = Y1, cand[idx, best]
        err[0xFF] = np.iinfo(np.int64).max                         # $FF = end marker
        h = int(np.argmin(err))
        out.append(h)
        c = codes[h]
        out += bytes(int(c[i]) | int(c[i + 1]) << 4 for i in range(0, CODES_PER_FRAME, 2))
        y1, y2 = int(Y1[h]), int(Y2[h])
    out.append(END_MARKER)
    return bytes(out)


def decode8(data, table):
    """ADPCM bytes -> signed 8-bit values (the decoder at volume 1)."""
    return decode(data, table, volume=1)


def to_wav(data, table, path):
    write_wav(path, [y * 256 for y in decode8(data, table)])


def read_wav8(path, rate=SAMPLE_RATE):
    """WAV -> signed 8-bit target values at the sample rate."""
    with wave.open(str(path), 'rb') as w:
        ch, width, r, n = w.getnchannels(), w.getsampwidth(), w.getframerate(), w.getnframes()
        raw = w.readframes(n)
    if width == 1:
        vals = [(b - 128) * 256 for b in raw]
    elif width == 2:
        vals = list(struct.unpack('<%dh' % (len(raw) // 2), raw))
    else:
        raise ValueError('%s: only 8- and 16-bit WAVs are supported' % path)
    if ch > 1:
        vals = [sum(vals[i:i + ch]) // ch for i in range(0, len(vals), ch)]
    if r != rate:                                   # linear resampling
        m = int(len(vals) * rate / r)
        res = []
        for i in range(m):
            p = i * r / rate
            j = int(p)
            k = min(j + 1, len(vals) - 1)
            res.append(vals[j] + (vals[k] - vals[j]) * (p - j))
        vals = res
    return [max(-128, min(127, int(round(v / 256)))) for v in vals]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('command', choices=('decode', 'encode'))
    ap.add_argument('--table', required=True, help='step table: ADPCM_VT369.cpp or a text file of 256 values')
    ap.add_argument('input')
    ap.add_argument('output')
    a = ap.parse_args()
    table = load_table(a.table)
    if a.command == 'decode':
        data = open(a.input, 'rb').read()
        to_wav(data, table, a.output)
        print('%s: %.2f s' % (a.output, len(decode8(data, table)) / SAMPLE_RATE))
    else:
        data = encode(read_wav8(a.input), table)
        open(a.output, 'wb').write(data)
        print('%s: %d frames, %d bytes' % (a.output, (len(data) - 1) // FRAME_SIZE, len(data)))


if __name__ == '__main__':
    main()
