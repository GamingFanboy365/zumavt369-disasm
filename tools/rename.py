#!/usr/bin/env python3
"""Rename symbols across src/ and include/ (whole-word matches only).

usage: rename.py OLD NEW [OLD NEW ...]
       rename.py -f FILE        (lines: "OLD NEW", '#' comments allowed)
"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def pairs_from_args(argv):
    if argv[:1] == ['-f']:
        out = []
        for line in open(argv[1]):
            line = line.split('#', 1)[0].split()
            if line:
                out.append((line[0], line[1]))
        return out
    if len(argv) % 2:
        raise SystemExit(__doc__)
    return list(zip(argv[::2], argv[1::2]))


def main():
    pairs = pairs_from_args(sys.argv[1:])
    files = []
    for d in ('src', 'include'):
        for dp, _, fs in os.walk(os.path.join(ROOT, d)):
            files += [os.path.join(dp, f) for f in fs if f.endswith(('.s', '.inc'))]
    texts = {f: open(f).read() for f in files}
    for old, new in pairs:
        pat = re.compile(r'(?<![\w@])%s(?![\w])' % re.escape(old))
        for f, t in texts.items():
            if re.search(r'^\s*%s\s*(:|=)' % re.escape(new), t, re.M) and old != new:
                raise SystemExit('rename %s -> %s: %s already defines %s' % (old, new, f, new))
        hits = 0
        for f in files:
            texts[f], n = pat.subn(new, texts[f])
            hits += n
        if not hits:
            print('warning: %s not found' % old)
    for f, t in texts.items():
        open(f, 'w').write(t)


if __name__ == '__main__':
    main()
