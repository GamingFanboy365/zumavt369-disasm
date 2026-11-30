#!/usr/bin/env python3
"""Measure disassembly progress and update the generated section of STATUS.md.

Everything is computed from the built ROM's debug file and the sources, so
run it after `make` (the Makefile's `status` target does both).

Metrics:
  * ROM bytes by kind: code, data (.byte/.word/.addr in src/), opaque
    binary (.incbin from baserom.nes, not analysed yet), zero fill (.res)
  * labels: named by hand vs still auto-generated (sub_XXXX, L_XXXX, ...)
  * subroutines: named vs auto
  * RAM: instruction operands that are still raw addresses vs symbols

usage: status.py BUILD/zuma.dbg STATUS.md
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from vtcrypt import parse, is_instruction, LABEL
from vt6502 import SOUND_OPS

SOUND_MNEMONICS = {m for m, _ in SOUND_OPS.values()}

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUTO = re.compile(r'^(sub|L|D|unused)_[0-9A-F]{4}$')
BEGIN, END = '<!-- status:begin -->', '<!-- status:end -->'


def kind_of(text):
    t = text.split(';', 1)[0]
    t = LABEL.sub('', t, count=1).strip()
    if not t:
        return None
    w = t.split()[0].lower()
    if is_instruction(text) or w in SOUND_MNEMONICS:
        return 'code'
    if w in ('.byte', '.word', '.addr', '.dbyt', '.faraddr', '.dword', '.lobytes', '.hibytes'):
        return 'data'
    if w == '.incbin':
        return 'opaque' if ('baserom' in t or 'not editable yet' in text) else 'data'
    if w == '.res':
        return 'fill'
    return None


def main():
    dbg, status_md = sys.argv[1:3]
    D = parse(dbg)
    files = {f['id']: f['name'] for f in D['file']}
    spans = {s['id']: s for s in D['span']}
    segs = {s['id']: s for s in D['seg']}
    cache = {}
    sizes = {'code': 0, 'data': 0, 'opaque': 0, 'fill': 0}
    seen = set()
    for ln in D['line']:
        if 'span' not in ln or ln.get('type') == '1':
            continue
        name = files[ln['file']]
        if not name.endswith(('.s', '.inc')):
            continue
        if name not in cache:
            cache[name] = open(os.path.join(ROOT, name), encoding='latin-1').read().split('\n')
        k = kind_of(cache[name][int(ln['line']) - 1])
        if not k:
            continue
        for sid in ln['span'].split('+'):
            if sid in seen:
                continue
            seen.add(sid)
            sp = spans[sid]
            if segs[sp['seg']]['name'] == 'HEADER':
                continue
            sizes[k] += int(sp['size'], 0)

    # labels / subroutines / RAM operands, from sources
    labels = auto = subs = subs_auto = ins = raw_ram = named_ram = 0
    branch_auto = 0
    ram_names = set()
    for inc in ('ram.inc', 'sound.inc'):
        ram_names |= set(re.findall(r'^\s*([A-Za-z_]\w*)\s*=\s*\$', open(os.path.join(ROOT, 'include', inc)).read(), re.M))
    unused_ins = 0
    in_unused = False
    jsr_targets = set()
    srcs = [os.path.join(ROOT, 'src', f) for f in sorted(os.listdir(os.path.join(ROOT, 'src'))) if f.endswith('.s')]
    for f in srcs:
        for line in open(f):
            m = re.match(r'\s*jsr\s+([A-Za-z_]\w*)', line)
            if m:
                jsr_targets.add(m.group(1))
    for f in srcs:
        for line in open(f):
            if line.startswith('; UNUSED: nothing in the game refers to this code.'):
                in_unused = True
            elif line.startswith('; ---- end of unused'):
                in_unused = False
            m = re.match(r'^([A-Za-z_]\w*):', line)
            if m:
                name = m.group(1)
                labels += 1
                auto += bool(AUTO.match(name))
                branch_auto += bool(re.match(r'^L_[0-9A-F]{4}$', name))
                if name in jsr_targets or name.startswith('unused_'):
                    subs += 1
                    subs_auto += bool(AUTO.match(name))
            first = line.split(';', 1)[0].split()
            if is_instruction(line) or (first and not line[:1].strip() and first[0] in SOUND_MNEMONICS):
                ins += 1
                unused_ins += in_unused
                op = line.split(';', 1)[0].split(None, 1)
                if len(op) > 1 and re.match(r'^\(?(a:)?\$[0-9A-Fa-f]{2,4}\b', op[1].strip()):
                    v = int(re.search(r'\$([0-9A-Fa-f]+)', op[1]).group(1), 16)
                    if v < 0x2000:
                        raw_ram += 1
                elif len(op) > 1:
                    w = re.match(r'^\(?(?:a:)?([A-Za-z_]\w*)', op[1].strip())
                    if w and w.group(1) in ram_names:
                        named_ram += 1

    # Space the linker fills (e.g. after the samples) has no source line.
    rom = os.path.join(os.path.dirname(os.path.abspath(dbg)), 'zuma.nes')
    if os.path.exists(rom):
        sizes['fill'] += max(0, os.path.getsize(rom) - 16 - sum(sizes.values()))
    total = sum(sizes.values())
    analysed = sizes['code'] + sizes['data'] + sizes['fill']
    nonempty = total - sizes['fill']
    pct = lambda a, b: '%.1f%%' % (100.0 * a / b) if b else 'n/a'
    frac = lambda a, b: (a / b) if b else 1.0
    named = labels - auto
    # checklist: "## Disassembly checklist" section of STATUS.md
    text = open(status_md).read()
    sec = re.search(r'^## Disassembly checklist\n(.*?)(?=^## |\Z)', text, re.M | re.S)
    done = len(re.findall(r'^- \[x\]', sec.group(1), re.M)) if sec else 0
    todo = len(re.findall(r'^- \[ \]', sec.group(1), re.M)) if sec else 0
    gsec = re.search(r'^## GBA port checklist\n(.*?)(?=^## |\Z)', text, re.M | re.S)
    gdone = len(re.findall(r'^- \[x\]', gsec.group(1), re.M)) if gsec else 0
    gtodo = len(re.findall(r'^- \[ \]', gsec.group(1), re.M)) if gsec else 0

    parts = [   # (weight, fraction, description)
        (20, frac(subs - subs_auto, subs), 'Subroutines named'),
        (10, frac(named - (0), labels - branch_auto) if labels - branch_auto else 1.0, 'Labels named (excluding branch targets)'),
        (15, frac(named_ram, named_ram + raw_ram), 'RAM operands named'),
        (25, frac(sizes['code'] + sizes['data'], nonempty), 'ROM data understood (not opaque `.incbin`)'),
        (30, frac(done, done + todo), 'Disassembly checklist'),
    ]
    # labels named excluding branch targets: named labels that are not L_ autos / all non-L_ labels
    nb_total = labels - branch_auto
    nb_named = labels - auto
    parts[1] = (10, frac(nb_named, nb_total), parts[1][2])
    overall = sum(w * f for w, f, _ in parts)

    def bar(f, width=20):
        n = int(round(f * width))
        return '`' + '\u2588' * n + '\u2591' * (width - n) + '`'

    out = [
        BEGIN,
        '_Generated by `make status` (tools/status.py). Do not edit by hand._',
        '',
        '**Disassembly: %d%%** %s' % (round(overall), bar(overall / 100)),
        '',
        '| Component (weight) | Progress | |',
        '|---|---|---|',
    ] + ['| %s (%d%%) | %s | %s |' % (d, w, bar(f, 10), pct(f, 1)) for w, f, d in parts] + [
        '',
        '| Metric | Value |',
        '|---|---|',
        '| Builds byte-identical to the original ROM | yes (checked by `make`) |',
        '| PRG ROM bytes accounted for (code + data + known-empty) | %d / %d (%s) |' % (analysed, total, pct(analysed, total)),
        '| &nbsp;&nbsp;code (disassembled instructions) | %d bytes |' % sizes['code'],
        '| &nbsp;&nbsp;data (`.byte`/`.word` tables in source) | %d bytes |' % sizes['data'],
        '| &nbsp;&nbsp;zero fill / empty space | %d bytes |' % sizes['fill'],
        '| &nbsp;&nbsp;opaque (`.incbin` without an editable format) | %d bytes |' % sizes['opaque'],
        '| Instructions | %d (%d of them in unused code) |' % (ins, unused_ins),
        '| Labels named by hand | %d / %d (%s) |' % (named, labels, pct(named, labels)),
        '| &nbsp;&nbsp;of which auto-named branch targets left | %d |' % branch_auto,
        '| Subroutines named by hand | %d / %d (%s) |' % (subs - subs_auto, subs, pct(subs - subs_auto, subs)),
        '| RAM operands named | %d / %d (%s) |' % (named_ram, named_ram + raw_ram, pct(named_ram, named_ram + raw_ram)),
        '| Disassembly checklist | %d / %d |' % (done, done + todo),
        '| GBA port checklist | %d / %d |' % (gdone, gdone + gtodo),
        END,
    ]
    replace_block(status_md, out)

    readme = os.path.join(ROOT, 'README.md')
    rb, re_ = '<!-- progress:begin -->', '<!-- progress:end -->'
    rout = [rb,
            '**Disassembly progress: %d%%**' % round(overall),
            '',
            bar(overall / 100, 30),
            '',
            'Byte-identical rebuild: yes. Details and how the percentage is computed: [STATUS.md](STATUS.md).',
            re_]
    replace_block(readme, rout, rb, re_)
    print('\n'.join(out[3:-1]))


def replace_block(path, lines, begin=BEGIN, end=END):
    text = open(path).read()
    if begin in text and end in text:
        a = text.index(begin)
        b = text.index(end) + len(end)
        text = text[:a] + '\n'.join(lines) + text[b:]
    else:
        text += '\n' + '\n'.join(lines) + '\n'
    open(path, 'w').write(text)


if __name__ == '__main__':
    main()
