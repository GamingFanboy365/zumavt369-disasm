#!/usr/bin/env python3
"""Check the C port against the original, frame by frame.

    lockstep.py --furb PATH/TO/furb_cli --frames N [--input "FRAMES:ACTION;..."]
                [--load-state FILE]

With --load-state the original starts from a furb_cli savestate, and the
port starts from the original's RAM after the first frame.

Runs build/zuma.nes in Furbtendulator's headless furb_cli (not part of this
repository; any build of it works) and dumps RAM after every frame. Each
frame in which the original's NMI ran (FrameCounter changed) is one tick.
The port's host build is fed the joypad byte the original read in that tick,
and the RAM of both is compared after every tick:

  $0000-$010D  zero page, interrupt stubs, RNG, level, score, path result
  $0200-$03FF  shadow OAM (every sprite on screen)
  $0400-$0FFF  ball chain arrays and the rest

$010E-$01FF (the 6502 stack) is skipped: the port has no 6502 stack.
Build the host program first (`make port-host`).
"""
import argparse, glob, os, re, shutil, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FRAME_COUNTER = 0x14
JOY1 = 0x32
COMPARE = [(0x0000, 0x010E), (0x0200, 0x1000)]


def ram_names():
    names = {}
    for line in open(os.path.join(ROOT, 'include', 'ram.inc')):
        m = re.match(r'\s*([A-Za-z_]\w*)\s*=\s*\$([0-9A-Fa-f]{2,4})\b(?:\s*;\s*\[(\d+)\])?', line)
        if m and not m.group(1).startswith('GS_'):
            a, n = int(m.group(2), 16), int(m.group(3) or 1)
            for k in range(n):
                names.setdefault(a + k, m.group(1) + ('+%d' % k if k else ''))
    return names


def demo_input(frames):
    """A fixed input script that shoots, moves and eventually loses."""
    items = ['%d-%d:A' % (f, f + 3) for f in range(300, frames, 90)]
    items += ['%d-%d:Left' % (f, f + 20) for f in range(340, frames, 180)]
    items += ['%d-%d:Right' % (f, f + 25) for f in range(430, frames, 360)]
    return ';'.join(items)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--furb', required=True)
    ap.add_argument('--frames', type=int, default=3000)
    ap.add_argument('--input', default='')
    ap.add_argument('--demo', action='store_true', help='use a built-in input script (shoot, move, lose)')
    ap.add_argument('--rom', default=os.path.join(ROOT, 'build', 'zuma.nes'))
    ap.add_argument('--host', default=os.path.join(ROOT, 'build', 'port', 'zuma_host'))
    ap.add_argument('--load-state', help='start the original from this savestate')
    ap.add_argument('--keep', help='keep the per-tick RAM of both in this directory')
    a = ap.parse_args()
    if a.demo:
        a.input = demo_input(a.frames)

    tmp = tempfile.mkdtemp(prefix='lockstep')
    try:
        cmd = [os.path.abspath(a.furb), os.path.abspath(a.rom), '--frames', str(a.frames), '--every', '1',
               '--out', os.path.join(tmp, 'f'), '--no-save', '--data-dir', os.path.join(tmp, 'dd'), '--quiet']
        if a.input:
            cmd += ['--input', a.input]
        if a.load_state:
            cmd += ['--load-state', os.path.abspath(a.load_state)]
        subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

        # original: one RAM image per tick
        ticks, prev, start = [], None, None
        for p in sorted(glob.glob(os.path.join(tmp, 'f_f*.ram'))):
            ram = open(p, 'rb').read()[:0x1000]
            for ext in ('ppm', 'idx', 'txt', 'ram'):
                try:
                    os.remove(p[:-3] + ext)
                except OSError:
                    pass
            fc = ram[FRAME_COUNTER]
            if prev is None:
                start = ram
            elif fc != prev[FRAME_COUNTER]:
                ticks.append(ram)
            prev = ram
        if not ticks:
            raise SystemExit('lockstep: the original never ran its NMI')

        # port: same joypad bytes
        inp = os.path.join(tmp, 'input.txt')
        open(inp, 'w').write(''.join('%02X\n' % t[JOY1] for t in ticks))
        out = os.path.join(tmp, 'port.bin')
        host = [a.host, inp, out]
        if a.load_state:
            open(os.path.join(tmp, 'start.ram'), 'wb').write(start)
            host.append(os.path.join(tmp, 'start.ram'))
        subprocess.run(host, check=True)
        port = open(out, 'rb').read()

        names = ram_names()
        first = None
        bad_ticks = 0
        for k, orig in enumerate(ticks):
            mine = port[k * 0x1000:(k + 1) * 0x1000]
            diff = [i for lo, hi in COMPARE for i in range(lo, hi) if orig[i] != mine[i]]
            if diff:
                bad_ticks += 1
                if first is None:
                    first = (k, diff, orig, mine)
        states = sorted({t[0x47] for t in ticks})
        print('lockstep: %d frames, %d NMI ticks, game states seen: %s, levels seen: %s'
              % (a.frames, len(ticks), ' '.join('%02X' % s for s in states),
                 sorted({t[0x107] for t in ticks})))
        if a.keep:
            os.makedirs(a.keep, exist_ok=True)
            open(os.path.join(a.keep, 'original.bin'), 'wb').write(b''.join(ticks))
            open(os.path.join(a.keep, 'port.bin'), 'wb').write(port)
        if first is None:
            print('lockstep: RAM identical after every tick')
            return
        k, diff, orig, mine = first
        print('lockstep: %d of %d ticks differ; first at tick %d (GameState %02X):'
              % (bad_ticks, len(ticks), k, orig[0x47]))
        for i in diff[:24]:
            print('  $%04X %-18s original %02X  port %02X' % (i, names.get(i, ''), orig[i], mine[i]))
        sys.exit(1)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    main()
