#!/usr/bin/env python3
"""Finish a GBA ROM: header checksum, optional boot logo, padding.

    gbafix.py ROM.gba [--logo OTHER.gba]

The GBA BIOS only boots cartridges whose header holds Nintendo's logo.
Emulators normally do not care, so the logo is left empty unless you pass
--logo with any GBA ROM you have, from which the 156 bytes are copied (they
are not part of this repository).
"""
import argparse


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('rom')
    ap.add_argument('--logo')
    a = ap.parse_args()
    d = bytearray(open(a.rom, 'rb').read())
    if a.logo:
        d[0x04:0xA0] = open(a.logo, 'rb').read()[0x04:0xA0]
    c = 0
    for b in d[0xA0:0xBD]:
        c = (c - b) & 0xFF
    d[0xBD] = (c - 0x19) & 0xFF
    while len(d) % 4:
        d.append(0)
    open(a.rom, 'wb').write(d)


if __name__ == '__main__':
    main()
