#!/usr/bin/env python3
"""Apply VT369 'Cube Tech' opcode encryption to a linked ROM.

ca65 emits plain 6502 opcodes.  The VT369 in this cartridge decrypts every
opcode fetch by swapping bits D1 and D4 (operands are not touched), so after
linking, the first byte of every *instruction* has to be scrambled.

Instruction positions come from the ld65 debug file: every source line has
spans (segment + offset), and every segment has its offset in the output
file.  A span is an instruction if the source line it belongs to starts
with a 6502 mnemonic (after an optional label).  This works for code in
macros and keeps working when code moves around.

Segments whose name ends in _NOCRYPT are left alone (for code that runs on
the sound CPU, which does not decrypt opcodes).

usage: vtcrypt.py ROM DBGFILE
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from vt6502 import OPS, crypt

MNEMONICS = {m for m, _ in OPS.values()}
LABEL = re.compile(r'^\s*(?:(?:@?[A-Za-z_][A-Za-z0-9_@]*|:)\s*:\s*)*')


def parse(path):
    recs = {}
    for line in open(path):
        kind, _, rest = line.rstrip('\n').partition('\t')
        f = {}
        for m in re.finditer(r'(\w+)=("(?:[^"\\]|\\.)*"|[^,]*)', rest):
            f[m.group(1)] = m.group(2).strip('"')
        recs.setdefault(kind, []).append(f)
    return recs


def is_instruction(text):
    text = text.split(';', 1)[0]
    text = LABEL.sub('', text, count=1).strip()
    if not text:
        return False
    word = re.split(r'\s', text, maxsplit=1)[0].lower()
    return word in MNEMONICS


def main():
    rom_path, dbg_path = sys.argv[1:3]
    D = parse(dbg_path)
    dbg_dir = os.path.dirname(os.path.abspath(dbg_path))
    files = {f['id']: f['name'] for f in D.get('file', [])}
    segs = {s['id']: s for s in D.get('seg', [])}
    spans = {s['id']: s for s in D.get('span', [])}
    cache = {}

    def src_line(fid, n):
        name = files[fid]
        if name not in cache:
            p = name if os.path.isabs(name) else os.path.join(os.getcwd(), name)
            cache[name] = open(p, encoding='latin-1').read().split('\n')
        return cache[name][int(n) - 1]

    offsets = set()
    for ln in D.get('line', []):
        if 'span' not in ln or ln.get('type') == '1':   # type 1: external/assembler-generated
            continue
        if not files[ln['file']].lower().endswith(('.s', '.asm', '.inc')):
            continue                                    # e.g. .incbin'd binaries
        if not is_instruction(src_line(ln['file'], ln['line'])):
            continue
        for sid in ln['span'].split('+'):
            sp = spans[sid]
            seg = segs[sp['seg']]
            if seg['name'].endswith('_NOCRYPT') or 'ooffs' not in seg:
                continue
            offsets.add(int(seg['ooffs']) + int(sp['start'], 0))

    rom = bytearray(open(rom_path, 'rb').read())
    for o in offsets:
        rom[o] = crypt(rom[o])
    open(rom_path, 'wb').write(rom)
    print('vtcrypt: encrypted %d opcodes' % len(offsets))


if __name__ == '__main__':
    main()
