#!/usr/bin/env python3
"""Convert Zuma's data banks between the ROM's binary formats and editable files.

    assets.py extract baserom.nes assets/ [--adpcm-table FILE]
                                              ROM -> editable files (+ previews)
    assets.py build assets/ build/data/       editable files -> .bin for the ROM
    assets.py wavs assets/ --adpcm-table FILE add sound/sampleN.wav for editing
    assets.py report baserom.nes              unused tiles / sprites

extract also writes previews/ (not used by the build): every sprite in all
four palettes, each stage's background, and each path drawn over it.  With
--adpcm-table (or the ADPCM_TABLE environment variable) it also decodes
each sample to sound/sampleN.wav; see tools/adpcm.py for the table file.

Regions may change size: the code finds them through labels.  If a
path's length changes, update PathEndTable in src/bank3e.s (the point where
the chain is lost) to match.

Samples: if sound/sampleN.wav exists and still decodes-equal to
sampleN.adpcm, the build uses the .adpcm bytes unchanged (several encodings
give the same sound, so this keeps the ROM identical).  If the WAV was edited,
or there is no .adpcm, the build encodes the WAV; that needs the step table
(ADPCM_TABLE).  Samples may change length.

Every data region of PRG ROM banks $00-$31 is listed once in REGIONS, and both
directions use that list, so `make` (which builds the ROM from the
assets and checks its SHA-1) proves that every format round-trips exactly.
The formats are described in docs/data_formats.md.

Editable formats:
  gfx/*.png        indexed PNG.  Pixel values ARE the stored values:
                   0-15 for 4bpp sprites, 0-255 for 8bpp background tiles.
                   The PNG palette is only for viewing (the real palettes are
                   the .gpl files); keep the image indexed when editing.
  palettes/*.gpl   GIMP palettes, 8-bit RGB converted from 15-bit BGR555-style
                   values (0RRRRRGGGGGBBBBB): v8 = v5 * 255 // 31, exact both ways.
  stage/nt*.txt    nametable: 30 rows of 32 tile numbers (0-1023).  The two
                   high bits of a tile number live in the attribute table, so
                   all four tiles of each 16x16 block must share them.
  stage/path*.csv  path: one "y,x" screen position per path step.
  sound/*.adpcm    VT369 ADPCM samples (25-byte frames, $FF end marker).
  sound/*.wav      optional: the same samples as WAV (mono 16-bit 8002 Hz),
                   edited and re-encoded with the user's step table; see
                   tools/adpcm.py and docs/data_formats.md.
"""
import os, struct, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import adpcm

from PIL import Image

# (name, start, end, kind, extra) - PRG ROM offsets, end exclusive, in ROM order
REGIONS = [
    ('sprites',      0x00000, 0x02000, 'gfx4', {}),
    ('stage0_tiles', 0x02000, 0x10000, 'gfx8', {'pal': 'stage0'}),
    ('stage1_tiles', 0x10000, 0x20000, 'gfx8', {'pal': 'stage1'}),
    ('stage2_tiles', 0x20000, 0x2E000, 'gfx8', {'pal': 'stage2'}),
    ('stage3_tiles', 0x2E000, 0x3E000, 'gfx8', {'pal': 'stage3'}),
    ('sprites_pal',  0x3E000, 0x3E080, 'pal',  {}),
    ('stage0_pal',   0x3E080, 0x3E160, 'pal',  {}),
    ('stage0_nt',    0x3E160, 0x3E560, 'nt',   {}),
    ('stage1_pal',   0x3E560, 0x3E63C, 'pal',  {}),
    ('stage1_nt',    0x3E63C, 0x3EA3C, 'nt',   {}),
    ('stage2_pal',   0x3EA3C, 0x3EB18, 'pal',  {}),
    ('stage2_nt',    0x3EB18, 0x3EF18, 'nt',   {}),
    ('stage3_pal',   0x3EF18, 0x3EFF8, 'pal',  {}),
    ('stage3_nt',    0x3EFF8, 0x3F3F8, 'nt',   {}),
    ('path0',        0x3F3F8, 0x3FA38, 'path', {}),
    ('path1',        0x3FA38, 0x4022A, 'path', {}),
    ('path2',        0x4022A, 0x40976, 'path', {}),
    ('path3',        0x40976, 0x411B6, 'path', {}),
    ('zero_411B6',   0x411B6, 0x42000, 'zero', {}),
] + [
    ('sample%d' % i, a, b, 'adpcm', {}) for i, (a, b) in enumerate(zip(
        [0x42000, 0x4EFD1, 0x5CC3B, 0x5DA4C, 0x5FCF8, 0x6036B, 0x609F7, 0x616C3, 0x63028],
        [0x4EFD1, 0x5CC3B, 0x5DA4C, 0x5FCF8, 0x6036B, 0x609F7, 0x616C3, 0x63028, 0x63C45]))
] + [
    ('zero_63C45',   0x63C45, 0x64000, 'zero', {}),
]

STAGES = 4
STAGE_TILE_BANK = [0x01, 0x08, 0x10, 0x17]   # VT2020Table: background tile base, 8 KiB units
SUBDIR = {'gfx4': 'gfx', 'gfx8': 'gfx', 'pal': 'palettes', 'nt': 'stage', 'path': 'stage', 'adpcm': 'sound'}
EXT = {'gfx4': '.png', 'gfx8': '.png', 'pal': '.gpl', 'nt': '.txt', 'path': '.csv', 'adpcm': '.adpcm'}
SHEET_W = 16          # tiles / sprites per row in the PNG sheets


def path_of(root, name, kind):
    return os.path.join(root, SUBDIR[kind], name + EXT[kind])


# ---- colours ---------------------------------------------------------------------
def c15_to_rgb(c):
    if c & 0x8000:
        raise ValueError('palette entry %04X has bit 15 set' % c)
    return ((c >> 10 & 31) * 255 // 31, (c >> 5 & 31) * 255 // 31, (c & 31) * 255 // 31)


def rgb_to_c15(r, g, b):
    to5 = lambda v: (v * 31 + 127) // 255
    for v in (r, g, b):
        if (to5(v) * 255 // 31) != v:
            raise ValueError('colour %d,%d,%d is not an exact 5-bit value' % (r, g, b))
    return to5(r) << 10 | to5(g) << 5 | to5(b)


def decode_pal(data):
    return [c15_to_rgb(data[i] | data[i + 1] << 8) for i in range(0, len(data), 2)]


def view_palette(rgbs, size, fill=(255, 0, 255)):
    flat = []
    for i in range(size):
        flat += rgbs[i] if i < len(rgbs) else fill
    return flat + [0] * (768 - len(flat))


# ---- per-kind converters ------------------------------------------------------------
def gfx4_to_png(data, pal_rgb):
    n = len(data) // 128                                   # 16x16 sprites, 128 bytes each
    rows = (n + SHEET_W - 1) // SHEET_W
    im = Image.new('P', (SHEET_W * 16, rows * 16))
    im.putpalette(view_palette(pal_rgb[:16], 16))
    px = im.load()
    for s in range(n):
        ox, oy = s % SHEET_W * 16, s // SHEET_W * 16
        for y in range(16):
            for xb in range(8):
                b = data[s * 128 + y * 8 + xb]
                px[ox + xb * 2, oy + y] = b & 15            # low nibble = left pixel
                px[ox + xb * 2 + 1, oy + y] = b >> 4
    return im


def png_to_gfx4(im, size):
    if im.mode != 'P':
        raise ValueError('sprite sheet must be an indexed PNG')
    px = im.load()
    out = bytearray()
    for s in range(size // 128):
        ox, oy = s % SHEET_W * 16, s // SHEET_W * 16
        for y in range(16):
            for xb in range(8):
                lo, hi = px[ox + xb * 2, oy + y], px[ox + xb * 2 + 1, oy + y]
                if lo > 15 or hi > 15:
                    raise ValueError('sprite %d: pixel value above 15' % s)
                out.append(lo | hi << 4)
    return bytes(out)


def gfx8_to_png(data, pal_rgb):
    n = len(data) // 64                                    # 8x8 tiles, 1 byte per pixel
    rows = (n + SHEET_W - 1) // SHEET_W
    im = Image.new('P', (SHEET_W * 8, rows * 8))
    im.putpalette(view_palette(pal_rgb, 256))
    px = im.load()
    for t in range(n):
        ox, oy = t % SHEET_W * 8, t // SHEET_W * 8
        for y in range(8):
            for x in range(8):
                px[ox + x, oy + y] = data[t * 64 + y * 8 + x]
    return im


def png_to_gfx8(im, size):
    if im.mode != 'P':
        raise ValueError('tile sheet must be an indexed PNG')
    px = im.load()
    out = bytearray()
    for t in range(size // 64):
        ox, oy = t % SHEET_W * 8, t // SHEET_W * 8
        for y in range(8):
            for x in range(8):
                out.append(px[ox + x, oy + y])
    return bytes(out)


def pal_to_gpl(data, name):
    lines = ['GIMP Palette', 'Name: Zuma %s' % name, 'Columns: 16', '#']
    for i, (r, g, b) in enumerate(decode_pal(data)):
        lines.append('%3d %3d %3d\t%d' % (r, g, b, i))
    return '\n'.join(lines) + '\n'


def gpl_to_pal(text):
    out = bytearray()
    for line in text.splitlines()[1:]:
        f = line.split()
        if len(f) >= 3 and all(x.isdigit() for x in f[:3]):
            out += struct.pack('<H', rgb_to_c15(*map(int, f[:3])))
    return bytes(out)


def nt_to_txt(data):
    attr = data[0x3C0:]
    if any(b & 0xF0 for b in attr[56:]):
        raise ValueError('attribute bits for off-screen rows are set; this format cannot keep them')
    rows = []
    for ty in range(30):
        row = []
        for tx in range(32):
            hi = attr[ty // 4 * 8 + tx // 4] >> ((ty & 2) << 1 | (tx & 2)) & 3
            row.append('%4d' % (hi << 8 | data[ty * 32 + tx]))
        rows.append(' '.join(row))
    return '\n'.join(rows) + '\n'


def txt_to_nt(text):
    rows = [list(map(int, l.split())) for l in text.splitlines() if l.strip()]
    if len(rows) != 30 or any(len(r) != 32 for r in rows):
        raise ValueError('nametable must be 30 rows of 32 tile numbers')
    out = bytearray(0x400)
    for ty in range(30):
        for tx in range(32):
            out[ty * 32 + tx] = rows[ty][tx] & 0xFF
    for by in range(15):
        for bx in range(16):
            his = {rows[ty][tx] >> 8 for ty in (by * 2, by * 2 + 1) for tx in (bx * 2, bx * 2 + 1)}
            if len(his) != 1:
                raise ValueError('16x16 block at tile %d,%d mixes tile pages %s' % (bx * 2, by * 2, sorted(his)))
            hi = his.pop()
            if hi > 3:
                raise ValueError('tile number above 1023 near tile %d,%d' % (bx * 2, by * 2))
            out[0x3C0 + by // 2 * 8 + bx // 2] |= hi << ((by & 1) << 2 | (bx & 1) << 1)
    return bytes(out)


def path_to_csv(data):
    return 'y,x\n' + ''.join('%d,%d\n' % (data[i], data[i + 1]) for i in range(0, len(data), 2))


def csv_to_path(text):
    out = bytearray()
    for line in text.splitlines()[1:]:
        if line.strip():
            y, x = map(int, line.split(','))
            out += bytes((y, x))
    return bytes(out)


def check_adpcm(data, name):
    """25-byte frames (header + 24 data bytes = 48 nibbles), then $FF."""
    if len(data) % 25 != 1 or data[-1] != 0xFF or any(data[i] == 0xFF for i in range(0, len(data) - 1, 25)):
        raise ValueError('%s: not a sequence of 25-byte ADPCM frames ending in $FF' % name)
    return data


# ---- commands -------------------------------------------------------------------------
def load_prg(path):
    rom = open(path, 'rb').read()
    if rom[:4] != b'NES\x1a':
        raise SystemExit('%s is not an NES ROM' % path)
    return rom[16:]


def write(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'wb' if isinstance(data, bytes) else 'w').write(data)


def extract(rom_path, root, adpcm_table=None):
    prg = load_prg(rom_path)
    region = {n: prg[a:b] for n, a, b, k, e in REGIONS}
    pals = {n[:-4]: decode_pal(region[n]) for n, a, b, k, e in REGIONS if k == 'pal'}
    for name, a, b, kind, extra in REGIONS:
        data = prg[a:b]
        if kind == 'zero':
            if any(data):
                raise SystemExit('%s is not all zero' % name)
            continue
        out = path_of(root, name, kind)
        if kind == 'gfx4':
            os.makedirs(os.path.dirname(out), exist_ok=True)
            gfx4_to_png(data, pals['sprites']).save(out)
        elif kind == 'gfx8':
            os.makedirs(os.path.dirname(out), exist_ok=True)
            gfx8_to_png(data, pals[extra['pal']]).save(out)
        elif kind == 'pal':
            write(out, pal_to_gpl(data, name))
        elif kind == 'nt':
            write(out, nt_to_txt(data))
        elif kind == 'path':
            write(out, path_to_csv(data))
        elif kind == 'adpcm':
            write(out, check_adpcm(data, name))
            if adpcm_table:
                write_wav_from_adpcm(out, adpcm_table)
    previews(prg, region, pals, os.path.join(root, 'preview'))
    write(os.path.join(root, '.extracted'), 'extracted from %s\n' % os.path.basename(rom_path))
    print('assets: extracted %d regions to %s' % (sum(1 for r in REGIONS if r[3] != 'zero'), root))


def build(root, outdir):
    os.makedirs(outdir, exist_ok=True)
    for name, a, b, kind, extra in REGIONS:
        size = b - a
        if kind == 'zero':
            data = bytes(size)
        else:
            src = path_of(root, name, kind)
            try:
                if kind == 'gfx4':
                    data = png_to_gfx4(Image.open(src), size)
                elif kind == 'gfx8':
                    data = png_to_gfx8(Image.open(src), size)
                elif kind == 'pal':
                    data = gpl_to_pal(open(src).read())
                elif kind == 'nt':
                    data = txt_to_nt(open(src).read())
                elif kind == 'path':
                    data = csv_to_path(open(src).read())
                elif kind == 'adpcm':
                    data = build_sample(src, name)
            except (ValueError, OSError) as e:
                raise SystemExit('assets: %s: %s' % (src, e))
            # The code finds every region through its label (src/prg_data.s), so
            # regions may change size.  Only the formats themselves fix sizes:
            # a nametable is always 1 KiB, a path has 2 bytes per step.
            if kind == 'path' and len(data) % 2:
                raise SystemExit('assets: %s: odd number of bytes' % src)
        write(os.path.join(outdir, name + '.bin'), data)
    write(os.path.join(outdir, '.built'), 'ok\n')


_table = []


def step_table():
    """The ADPCM step table from $ADPCM_TABLE, or None."""
    if not _table:
        path = os.environ.get('ADPCM_TABLE')
        _table.append(adpcm.load_table(path) if path else None)
    return _table[0]


def build_sample(adpcm_path, name):
    wav = adpcm_path[:-len('.adpcm')] + '.wav'
    have_adpcm = os.path.exists(adpcm_path)
    if not os.path.exists(wav):
        return check_adpcm(open(adpcm_path, 'rb').read(), name)
    table = step_table()
    if table is None:
        if not have_adpcm:
            raise ValueError('only %s exists; encoding it needs ADPCM_TABLE (see tools/adpcm.py)' % wav)
        if wav_hashes(os.path.dirname(wav)).get(os.path.basename(wav)) != file_hash(wav):
            print('assets: warning: %s was edited, but ADPCM_TABLE is not set, '
                  'so the original sample is used' % wav)
        return check_adpcm(open(adpcm_path, 'rb').read(), name)
    target = adpcm.read_wav8(wav)
    if have_adpcm:
        data = check_adpcm(open(adpcm_path, 'rb').read(), name)
        if adpcm.decode8(data, table) == target:
            return data                              # unchanged: keep the original bytes
    print('assets: encoding %s' % wav)
    return check_adpcm(adpcm.encode(target, table), name)


HASHES = 'wav_hashes.txt'      # sound/: hashes of the WAVs as written, to spot edits


def file_hash(path):
    import hashlib
    return hashlib.sha1(open(path, 'rb').read()).hexdigest()


def wav_hashes(sound_dir):
    p = os.path.join(sound_dir, HASHES)
    if not os.path.exists(p):
        return {}
    return dict(l.split() for l in open(p) if l.strip())


def write_wav_from_adpcm(adpcm_path, table):
    wav = adpcm_path[:-len('.adpcm')] + '.wav'
    adpcm.to_wav(open(adpcm_path, 'rb').read(), table, wav)
    d = os.path.dirname(wav)
    h = wav_hashes(d)
    h[os.path.basename(wav)] = file_hash(wav)
    write(os.path.join(d, HASHES), ''.join('%s %s\n' % kv for kv in sorted(h.items())))


def wavs(root, table):
    for name, a, b, kind, extra in REGIONS:
        if kind == 'adpcm':
            write_wav_from_adpcm(path_of(root, name, kind), table)
    print('assets: wrote sound/*.wav in %s' % root)


def render_stage(prg, region, pals, st):
    nt = region['stage%d_nt' % st]
    pal = pals['stage%d' % st]
    base = STAGE_TILE_BANK[st] * 0x2000
    im = Image.new('RGB', (256, 240))
    px = im.load()
    used = set()
    for ty in range(30):
        for tx in range(32):
            hi = nt[0x3C0 + ty // 4 * 8 + tx // 4] >> ((ty & 2) << 1 | (tx & 2)) & 3
            tile = hi << 8 | nt[ty * 32 + tx]
            used.add(tile)
            for y in range(8):
                for x in range(8):
                    v = prg[base + tile * 64 + y * 8 + x]
                    px[tx * 8 + x, ty * 8 + y] = pal[v] if v < len(pal) else (255, 0, 255)
    return im, used


def sprite_preview(data, pal_rgb, scale=2):
    """All sprites in full colour, once per ball palette (rows of 16).
    Colour 0 is transparent and shown dark grey."""
    n = len(data) // 128
    while n and not any(data[(n - 1) * 128:n * 128]):
        n -= 1                                             # drop the empty tail
    rows = (n + SHEET_W - 1) // SHEET_W
    band = rows * 16 + 2
    im = Image.new('RGB', (SHEET_W * 16, band * 4 - 2), (40, 40, 40))
    px = im.load()
    for p in range(4):
        for s in range(n):
            ox, oy = s % SHEET_W * 16, p * band + s // SHEET_W * 16
            for y in range(16):
                for xb in range(8):
                    b = data[s * 128 + y * 8 + xb]
                    for k, v in enumerate((b & 15, b >> 4)):
                        if v:
                            px[ox + xb * 2 + k, oy + y] = pal_rgb[p * 16 + v]
    return im.resize((im.width * scale, im.height * scale), Image.NEAREST)


def previews(prg, region, pals, outdir):
    os.makedirs(outdir, exist_ok=True)
    sprite_preview(region['sprites'], pals['sprites']).save(os.path.join(outdir, 'sprites.png'))
    for st in range(STAGES):
        im, _ = render_stage(prg, region, pals, st)
        im.save(os.path.join(outdir, 'stage%d.png' % st))
        path = region['path%d' % st]
        px = im.load()
        for i in range(0, len(path), 2):
            y, x = path[i], path[i + 1]
            if 0 <= x < 256 and 0 <= y < 240:
                px[x, y] = (255, 0, 0) if i // 2 % 40 else (255, 255, 0)
        im.save(os.path.join(outdir, 'stage%d_path.png' % st))


def report(rom_path):
    prg = load_prg(rom_path)
    region = {n: prg[a:b] for n, a, b, k, e in REGIONS}
    pals = {n[:-4]: decode_pal(region[n]) for n, a, b, k, e in REGIONS if k == 'pal'}
    for st in range(STAGES):
        _, used = render_stage(prg, region, pals, st)
        tiles = region['stage%d_tiles' % st]
        n = len(tiles) // 64
        nonblank = {t for t in range(n) if any(tiles[t * 64:(t + 1) * 64])}
        unused = sorted(nonblank - used)
        maxpix = max(tiles)
        print('stage %d: %d tile slots, %d with data, %d used by the nametable, highest used %d, '
              'non-blank unused: %s; highest pixel value %d (palette has %d colours)'
              % (st, n, len(nonblank), len(used), max(used), unused or 'none', maxpix, len(pals['stage%d' % st])))
    spr = region['sprites']
    nonblank = [s for s in range(len(spr) // 128) if any(spr[s * 128:(s + 1) * 128])]
    print('sprites: %d slots with data: %s' % (len(nonblank), nonblank))


def main():
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    cmd = sys.argv[1]
    if cmd == 'extract' and len(sys.argv) in (4, 6):
        table = os.environ.get('ADPCM_TABLE') or None
        if len(sys.argv) == 6:
            if sys.argv[4] != '--adpcm-table':
                raise SystemExit(__doc__)
            table = sys.argv[5]
        extract(sys.argv[2], sys.argv[3], adpcm.load_table(table) if table else None)
    elif cmd == 'wavs' and len(sys.argv) == 5 and sys.argv[3] == '--adpcm-table':
        wavs(sys.argv[2], adpcm.load_table(sys.argv[4]))
    elif cmd == 'build' and len(sys.argv) == 4:
        build(sys.argv[2], sys.argv[3])
    elif cmd == 'report':
        report(sys.argv[2])
    else:
        raise SystemExit(__doc__)


if __name__ == '__main__':
    main()
