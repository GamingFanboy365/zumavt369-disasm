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


def load():
    exact, arrays = {}, []
    for line in open(os.path.join(ROOT, 'include', 'ram.inc')):
        m = re.match(r'\s*([A-Za-z_]\w*)\s*=\s*\$([0-9A-Fa-f]{2,4})\b(?:\s*;\s*\[(\d+)\])?', line)
        if not m:
            continue
        name, val, size = m.group(1), int(m.group(2), 16), m.group(3)
        if name.startswith('GS_') or val >= 0x2000:
            continue
        exact.setdefault(val, name)
        if size:
            arrays.append((val, int(size), name))
    return exact, arrays


def main():
    dry = '--dry-run' in sys.argv
    exact, arrays = load()

    def name_for(v):
        if v in exact:
            return exact[v]
        for base, size, name in arrays:
            if base <= v < base + size:
                return '%s+%d' % (name, v - base)
        return None

    total = 0
    left = {}
    for fn in sorted(os.listdir(os.path.join(ROOT, 'src'))):
        if not fn.endswith('.s'):
            continue
        path = os.path.join(ROOT, 'src', fn)
        out = []
        for line in open(path):
            if is_instruction(line):
                code, sep, comment = line.partition(';')
                m = re.match(r'^(\s*(?:\S+:\s*)?[a-z]{3}\s+)(.*)$', code.rstrip('\n'))
                if m and not m.group(2).lstrip().startswith('#'):
                    def rep(mm):
                        global_total = None
                        v = int(mm.group(1), 16)
                        if v >= 0x2000:
                            return mm.group(0)
                        n = name_for(v)
                        if n is None:
                            left[v] = left.get(v, 0) + 1
                            return mm.group(0)
                        return n
                    new = re.sub(r'\$([0-9A-Fa-f]{2,4})\b', rep, m.group(2))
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
