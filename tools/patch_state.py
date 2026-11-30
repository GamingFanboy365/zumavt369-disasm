#!/usr/bin/env python3
"""Patch RAM bytes in a Furbtendulator (furb_cli) savestate, for tests.

    patch_state.py IN.state OUT.state ADDR=VALUE ...    (hex, e.g. 0107=02)

The main CPU's RAM is stored in the "CPUS" chunk after 10 bytes of
registers. Used with tools/lockstep.py --load-state to reach game situations
quickly, e.g. a level about to be cleared.
"""
import struct, sys


def main():
    if len(sys.argv) < 4:
        raise SystemExit(__doc__)
    s = bytearray(open(sys.argv[1], 'rb').read())
    if s[:4] != b'NSS\x1a':
        raise SystemExit('not a Nintendulator savestate')
    i = 12
    while i < len(s) and s[i:i + 4] != b'CPUS':
        if s[i:i + 4] == b'NSAV':
            i += 4
            continue
        i += 8 + struct.unpack('<I', s[i + 4:i + 8])[0]
    if s[i:i + 4] != b'CPUS':
        raise SystemExit('no CPUS chunk')
    ram = i + 8 + 10
    for kv in sys.argv[3:]:
        a, v = (int(x, 16) for x in kv.split('='))
        s[ram + a] = v
    open(sys.argv[2], 'wb').write(s)


if __name__ == '__main__':
    main()
