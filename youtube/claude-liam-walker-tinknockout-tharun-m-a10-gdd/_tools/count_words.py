#!/usr/bin/env python3
"""Count narration words in SCRIPT.md: every '> ' quote line under a '### Bnn' heading."""
import re, sys, pathlib
p = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else pathlib.Path(__file__).parent.parent / 'SCRIPT.md')
beat, out = None, {}
for line in p.read_text().splitlines():
    m = re.match(r'### (B\d\d)', line)
    if m: beat = m.group(1); continue
    if beat and line.startswith('> '):
        out[beat] = out.get(beat, '') + ' ' + line[2:]
total = 0
for b, t in out.items():
    n = len(t.split()); total += n
    print(f'{b} {n}')
print('TOTAL', total)
