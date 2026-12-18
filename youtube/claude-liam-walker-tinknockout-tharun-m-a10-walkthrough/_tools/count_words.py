#!/usr/bin/env python3
"""Count the spoken words in SCRIPT.md: the '> ' lines under each '### Bxx' heading (film tool, Claude)."""
import re, sys
from pathlib import Path
src = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parents[1] / 'SCRIPT.md').read_text()
beat, per = None, {}
for ln in src.splitlines():
    m = re.match(r'### (B\d\d)\b', ln)
    if m:
        beat = m[1]
    elif ln.startswith('> ') and beat:
        per[beat] = per.get(beat, 0) + len(re.findall(r"[A-Za-z0-9'’-]+", ln[2:]))
total = sum(per.values())
print(' '.join(f'{b}:{n}' for b, n in per.items()))
print(f'{total} words, about {total / 190:.1f} min at 190 words a minute')
