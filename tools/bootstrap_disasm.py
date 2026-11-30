#!/usr/bin/env python3
"""One-shot bootstrap disassembler for Zuma (VT369, mapper 256.13).

Generates the initial ca65 sources in src/ from baserom.nes.  After the first
run the sources in src/ are the source of truth and are edited by hand; this
script is kept for reference and should NOT be re-run over annotated sources
(it refuses to overwrite unless --force is given).

What it does:
  * recursive-descent trace from the vectors and the RAM trampoline targets,
    decrypting every opcode byte (bits D1<->D4 swapped, see vt6502.py)
  * also traces code that is never referenced ("unused" entry points listed
    below), so it is shown as code and tagged UNUSED rather than as bytes
  * labels branch/jump/call targets and data referenced by absolute operands
  * names hardware registers from include/vt369.inc
"""
import argparse, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from vt6502 import OPS, MODES, crypt

# CPU-visible code regions: cpu start, cpu end (exclusive), PRG bank (8 KiB)
REGIONS = [
    ('bank3b', 0x6000, 0x8000, 0x3B),   # $6000 window, $4112 = $3B, $411C bit 6 set
    ('bank3e', 0xC000, 0xE000, 0x3E),   # fixed $C000 window ($FE masked to 64 banks)
    ('bank3f', 0xE000, 0x10000, 0x3F),  # fixed $E000 window
]

ENTRY = {
    0xC3C9: 'Reset',
    0xC500: 'NMI',          # reached through RAM trampoline at $0100 (JMP $C500)
    0xC548: 'IRQ',          # reached through RAM trampoline at $0103 (JMP $C548)
}
# Code that no reachable code refers to.  Traced so it disassembles cleanly.
UNUSED_ENTRY = [0xC24D, 0xC8B9, 0xCFD0, 0xD148, 0xD343, 0xD34E,
                0x6027, 0x6034, 0x603A, 0x6040, 0x6046, 0x60BA, 0x60DB]


def load_regs():
    regs = {}
    for line in open(os.path.join(ROOT, 'include', 'vt369.inc')):
        m = re.match(r'\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\$([0-9A-Fa-f]{4})\b', line)
        if m:
            regs.setdefault(int(m.group(2), 16), m.group(1))
    return regs


class Dis:
    def __init__(self, prg):
        self.prg = prg
        self.code = {}          # addr -> (op, [operands])
        self.unused = set()     # instruction addrs only reachable from UNUSED_ENTRY
        self.labels = {}        # addr -> name
        self.jsr_targets = set()

    def region(self, a):
        for r in REGIONS:
            if r[1] <= a < r[2]:
                return r
        return None

    def rd(self, a):
        r = self.region(a)
        return None if r is None else self.prg[r[3] * 0x2000 + (a - r[1])]

    def trace(self, entries, unused=False):
        todo = list(entries)
        while todo:
            pc = todo.pop()
            while pc not in self.code:
                b = self.rd(pc)
                if b is None:
                    break
                op = crypt(b)
                if op not in OPS:
                    raise SystemExit('invalid opcode %02X (raw %02X) at %04X' % (op, b, pc))
                m, md = OPS[op]
                n = MODES[md][0]
                ops = [self.rd(pc + 1 + i) for i in range(n)]
                self.code[pc] = (op, ops)
                if unused:
                    self.unused.add(pc)
                nx = pc + 1 + n
                if md == 'rel':
                    todo.append((nx + ((ops[0] ^ 0x80) - 0x80)) & 0xFFFF)
                if m == 'jsr':
                    t = ops[0] | ops[1] << 8
                    self.jsr_targets.add(t)
                    todo.append(t)
                if m == 'jmp' and md == 'abs':
                    pc = ops[0] | ops[1] << 8
                    continue
                if m in ('rts', 'rti', 'brk', 'jmp'):
                    break
                pc = nx

    def covered(self):
        cov = {}
        for a, (op, o) in self.code.items():
            for i in range(1 + len(o)):
                cov[a + i] = a
        return cov


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--rom', default=os.path.join(ROOT, 'baserom.nes'))
    ap.add_argument('--out', default=os.path.join(ROOT, 'src'))
    ap.add_argument('--force', action='store_true')
    args = ap.parse_args()

    rom = open(args.rom, 'rb').read()
    prg = rom[16:]
    regs = load_regs()
    D = Dis(prg)
    D.trace(ENTRY)
    used = set(D.code)
    D.trace(UNUSED_ENTRY, unused=True)
    D.unused -= used
    cov = D.covered()
    for a, (op, o) in D.code.items():
        for i in range(1, 1 + len(o)):
            if a + i in D.code:
                raise SystemExit('overlapping instructions at %04X and %04X' % (a, a + i))

    # ---- labels -------------------------------------------------------
    L = D.labels
    L.update(ENTRY)
    for a in UNUSED_ENTRY:
        L.setdefault(a, 'unused_%04X' % a)
    for a, (op, o) in D.code.items():
        m, md = OPS[op]
        if md == 'rel':
            t = (a + 2 + ((o[0] ^ 0x80) - 0x80)) & 0xFFFF
            L.setdefault(t, 'L_%04X' % t)
        elif m in ('jsr', 'jmp') and md == 'abs':
            t = o[0] | o[1] << 8
            L.setdefault(t, ('sub_%04X' if m == 'jsr' else 'L_%04X') % t)
    # data references
    datarefs = set()
    for a, (op, o) in D.code.items():
        m, md = OPS[op]
        if len(o) == 2 and md != 'rel' and not (m in ('jsr', 'jmp') and md == 'abs'):
            t = o[0] | o[1] << 8
            if D.region(t) and t not in cov:
                datarefs.add(t)
    alias = {}   # addr -> (label addr, offset) for refs close after another label
    for t in sorted(datarefs):
        base = next((t - k for k in (1, 2, 3) if (t - k) in L and (t - k) not in cov), None)
        if base is not None and t not in L:
            alias[t] = (base, t - base)
        else:
            L.setdefault(t, 'D_%04X' % t)

    def sym(t, md, m):
        """Symbolic operand for a 16-bit value."""
        if t in L:
            return L[t]
        if t in alias:
            b, k = alias[t]
            return '%s+%d' % (L[b], k)
        if t in cov and cov[t] in L and m not in ('jsr', 'jmp'):
            return '%s+%d' % (L[cov[t]], t - cov[t])
        if t in regs:
            return regs[t]
        return '$%04X' % t

    # ---- emit ---------------------------------------------------------
    def fmt_ins(a):
        op, o = D.code[a]
        m, md = OPS[op]
        n, f = MODES[md]
        if md == 'rel':
            v = L[(a + 2 + ((o[0] ^ 0x80) - 0x80)) & 0xFFFF]
        elif n == 1:
            v = '$%02X' % o[0]
            if md in ('zp', 'zpx', 'zpy') and o[0] in regs:
                v = regs[o[0]]
        elif n == 2:
            t = o[0] | o[1] << 8
            v = sym(t, md, m)
            if t < 0x100:
                v = 'a:' + v
        else:
            v = ''
        return f.format(m=m, v=v)

    def is_str_run(bs, i):
        j = i
        while j < len(bs) and 0x20 <= bs[j] < 0x7F and bs[j] != 0x22:
            j += 1
        return j - i

    def emit_bytes(lines, lo, hi, base_off):
        """Emit .byte lines for cpu range [lo, hi), splitting at labels."""
        a = lo
        while a < hi:
            if a in L:
                lines.append('%s:' % L[a])
            end = a + 1
            while end < hi and end not in L:
                end += 1
            chunk = prg[base_off + (a - lo_reg): base_off + (end - lo_reg)]
            i = 0
            while i < len(chunk):
                sl = is_str_run(chunk, i)
                if sl >= 8:
                    lines.append('        .byte   "%s"' % chunk[i:i + sl].decode())
                    i += sl
                    continue
                j = i
                row = []
                while j < len(chunk) and len(row) < 16 and is_str_run(chunk, j) < 8:
                    row.append(chunk[j]); j += 1
                lines.append('        .byte   ' + ','.join('$%02X' % b for b in row))
                i = j
            a = end

    os.makedirs(args.out, exist_ok=True)
    for name, lo_reg, hi_reg, bank in REGIONS:
        path = os.path.join(args.out, name + '.s')
        if os.path.exists(path) and not args.force:
            raise SystemExit('%s exists; refusing to overwrite hand-edited source (use --force)' % path)
        base = bank * 0x2000
        data = prg[base:base + 0x2000]
        # trailing zero fill
        end = 0x2000
        if name == 'bank3f':
            end = 0x1FFA           # vectors are emitted separately
        tail = end
        while tail > 0 and data[tail - 1] == 0:
            tail -= 1
        lines = []
        lines.append('; ' + '=' * 76)
        lines.append('; PRG bank $%02X (ROM $%05X-$%05X), mapped at CPU $%04X-$%04X'
                     % (bank, base, base + 0x1FFF, lo_reg, hi_reg - 1))
        lines.append('; ' + '=' * 76)
        lines.append('')
        lines.append('.include "vt369.inc"')
        lines.append('.include "ram.inc"')
        lines.append('')
        lines.append('.segment "%s"' % name.upper())
        lines.append('')
        a = lo_reg
        stop = lo_reg + tail
        prev_unused = False
        while a < stop:
            if a in D.code:
                if prev_unused and a not in D.unused:
                    lines.append('; ---- end of unused code ----')
                    lines.append('')
                if a in D.unused and not prev_unused:
                    lines.append('')
                    lines.append('; ' + '-' * 76)
                    lines.append('; UNUSED: nothing in the game refers to this code.')
                    lines.append('; ' + '-' * 76)
                prev_unused = a in D.unused
                if a in L:
                    if a in D.jsr_targets or a in ENTRY or a in UNUSED_ENTRY:
                        lines.append('')
                    lines.append('%s:' % L[a])
                lines.append('        ' + fmt_ins(a))
                m = OPS[D.code[a][0]][0]
                a += 1 + len(D.code[a][1])
                if m in ('rts', 'rti', 'jmp'):
                    lines.append('')
            else:
                e = a
                while e < stop and e not in D.code:
                    e += 1
                if prev_unused:
                    lines.append('; ---- end of unused code ----')
                    lines.append('')
                prev_unused = False
                emit_bytes(lines, a, e, base)
                lines.append('')
                a = e
        if tail < end:
            lines.append('; $%04X-$%04X: zero fill (unused space)' % (lo_reg + tail, lo_reg + end - 1))
            lines.append('        .res    $%04X, $00' % (end - tail))
        if name == 'bank3f':
            lines.append('')
            lines.append('.segment "VECTORS"')
            v = [prg[base + 0x1FFA + i * 2] | prg[base + 0x1FFB + i * 2] << 8 for i in range(3)]
            assert v == [0x0100, 0xC3C9, 0x0103], v
            lines.append('        .addr   NMI_Trampoline          ; $0100: JMP set up by sub_D371')
            lines.append('        .addr   Reset')
            lines.append('        .addr   IRQ_Trampoline          ; $0103: JMP set up by sub_D389')
        open(path, 'w').write('\n'.join(lines).rstrip() + '\n')
        print('wrote', path, '(%d instructions, %d unused)' % (
            sum(1 for x in D.code if lo_reg <= x < hi_reg),
            sum(1 for x in D.unused if lo_reg <= x < hi_reg)))


if __name__ == '__main__':
    main()
