# VT369 ADPCM sample format (specification for an independent implementation)

This is the complete specification `tools/adpcm.py`'s decoder was written
from, by an implementer that had seen nothing else (see
[data_formats.md](data_formats.md)). Keep it that way: changes to the decoder
should be justified by this text, not by emulator source.

A sample is a byte string made of frames of 25 bytes, followed by one byte $FF.
A frame never starts with $FF; a $FF where a frame would start ends the sample.

Frame layout:
- byte 0: header H
- bytes 1..24: 48 four-bit codes. Code n (n = 0..47) is in byte 1 + n/2 (integer
  division): the low 4 bits for even n, the high 4 bits for odd n.

Decoding uses a step table T with 16 rows and 16 columns of signed integers in
the range -128..127. The table is NOT part of this specification; the decoder
must take it as a parameter (a list of 16 lists of 16 ints).

For each code n of a frame, in order:
1. row = H AND $0F. If n >= 24 (second half of the frame): subtract 1 if bit 6
   of H is set, and add 2 if bit 7 of H is set. Then take row AND $0F
   (so it wraps within 0..15).
2. step = T[row][code]
3. mode = (H >> 4) AND 3. With y1 = the previous output and y2 = the output
   before that (both 0 at the start of the sample; they carry over from one
   frame to the next):
   - mode 0: y = step
   - mode 1: y = step + y1
   - mode 2: y = step + 2*y1 - y2
   - mode 3: y = step + y1 - floor(y2 / 2)   (arithmetic shift right by 1)
4. y is stored as a signed 8-bit value: wrap it into -128..127 (two's
   complement, i.e. keep the low 8 bits and sign-extend).
5. The produced sample value is y * V, where V is the channel volume (0..127,
   default 127). Then y2 = y1, y1 = y (the 8-bit values, not the scaled ones).

Output: one value per code, so 48 values per frame, at 8002 samples per second,
written as a mono 16-bit little-endian WAV (clamp to -32768..32767).
