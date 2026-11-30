#!/usr/bin/env python3
"""Replace raw RAM addresses in instruction operands with the names in
include/ram.inc.

Reads every "NAME = $XXXX" definition from ram.inc.  "; [N]" after the value
declares an array of N bytes, so an address inside it becomes NAME+k.  An
exact match wins over an array.  Only instruction operands below $2000 are
changed; immediates (#$xx) and data are left alone.  Safe to run repeatedly.

usage: name_ram.py [--dry-run]
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from vtcrypt import is_instruction

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# Which names apply where.  The main CPU and the sound CPU see different
# things at the same addresses, so each source file gets its own set.
SOUND_FILES = ('sndcpu.s',)


def load(sound):
    exact, arrays = {}, []
    incs = [('sound.inc', 'Snd_')] if sound else [('ram.inc', ''), ('sound.inc', 'SndMB_')]
    for inc, prefix in incs:
        for line in open(os.path.join(ROOT, 'include', inc)):
            m = re.match(r'\s*([A-Za-z_]\w*)\s*=\s*\$([0-9A-Fa-f]{2,4})\b(?:\s*;\s*\[(\d+)\])?', line)
            if not m:
                continue
            name, val, size = m.group(1), int(m.group(2), 16), m.group(3)
            if name.startswith('GS_') or not name.startswith(prefix):
                continue
            exact.setdefault(val, name)
            if size:
                arrays.append((val, int(size), name))
    return exact, arrays


def in_range(v, sound):
    if sound:
        return v < 0x2000
    return v < 0x2000 or 0x4800 <= v < 0x5000


def main():
    dry = '--dry-run' in sys.argv
    sets = {False: load(False), True: load(True)}

    def name_for(v, sound):
        exact, arrays = sets[sound]
        if v in exact:
            return exact[v]
        for base, size, name in arrays:
            if base <= v < base + size:
                k = v - base
                return ('%s+%d' if k < 16 else '%s+$%X') % (name, k)
        return None

    total = 0
    left = {}
    for fn in sorted(os.listdir(os.path.join(ROOT, 'src'))):
        if not fn.endswith('.s'):
            continue
        path = os.path.join(ROOT, 'src', fn)
        sound = fn in SOUND_FILES
        out = []
        for line in open(path):
            if is_instruction(line) or re.match(r'\s+(adx|ldaxd|ldad)\s', line):
                code, sep, comment = line.partition(';')
                m = re.match(r'^(\s*(?:\S+:\s*)?[a-z]{3,5}\s+)(.*)$', code.rstrip('\n'))
                if m and not m.group(2).lstrip().startswith('#'):
                    # Only a bare address at the start of the operand is
                    # renamed: "$0850,x", "($80),y", "a:$0047".  Numbers
                    # inside expressions ("Table+$100,y") are offsets, not
                    # addresses, and are left alone.
                    def rep(mm):
                        v = int(mm.group(3), 16)
                        name = name_for(v, sound) if in_range(v, sound) else None
                        if name is None:
                            if in_range(v, sound):
                                left[v] = left.get(v, 0) + 1
                            return mm.group(0)
                        return mm.group(1) + (mm.group(2) or '') + name
                    new = re.sub(r'^(\(?)(a:)?\$([0-9A-Fa-f]{2,4})\b(?![+\-*/])', rep, m.group(2))
                    if new != m.group(2):
                        total += 1
                        line = m.group(1) + new + (sep + comment if sep else '\n')
                        if not line.endswith('\n'):
                            line += '\n'
            out.append(line)
        if not dry:
            open(path, 'w').write(''.join(out))
    print('name_ram: %d operands named' % total)
    if left:
        print('still raw:', ' '.join('$%04X(%d)' % kv for kv in sorted(left.items())))


if __name__ == '__main__':
    main()
