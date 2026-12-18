#!/usr/bin/env python3
"""Print CAPTURE.md's table of takes from the take records in evidence/runs/capture/<take>/ (film tool, Claude):
encode.txt (PNG count, decoded size and frames, WAV length, MP4 SHA-256), exit.txt, Movie Maker's summary line and
the driver's PASS/FAIL and guard lines from capture-log.txt, and the driver's SHA-256."""
import re, sys
from pathlib import Path

CAP = Path(__file__).resolve().parents[1] / 'evidence/runs/capture'


def grab(text, pat, default='—'):
    m = re.search(pat, text, re.M)
    return m[1] if m else default


rows = ['| Take | Use in the film | PNG frames | Movie Maker summary | Decoded MP4 (w×h, frames) | WAV s | Driver result | '
        'Foreign input (guard) | MP4 SHA-256 | Driver SHA-256 |', '|---|---|---|---|---|---|---|---|---|---|']
USE = {'main2': 'B02–B09', 'relaunch2': 'B10', 'save_corrupt': 'B11', 'save_newer': 'B11', 'restart': 'B12',
       'extras': 'B13', 'export': 'B14'}
for d in sorted(p for p in CAP.iterdir() if p.is_dir()):
    enc = (d / 'encode.txt').read_text() if (d / 'encode.txt').exists() else ''
    log = ''
    for name in ('capture-log.txt', 'capture-log-godot-userlog.txt'):
        if (d / name).exists():
            log += (d / name).read_text(errors='replace')
    summ = grab(log, r'^(\d+) frames at 60 FPS')
    res = grab(log, r'FILM \w+: (PASS|FAIL[^\n]*)')
    if d.name == 'export':
        res = 'no driver (launch only)'
    guard = grab(log, r'guard: foreign mouse motion events (\d+);', None)
    foreign = 'FOREIGN INPUT' in log
    gtxt = ('FAILED: foreign input' if foreign else
            (f'none; mouse motion {guard}' if guard is not None else ('n/a' if d.name == 'export' else 'not logged (before the guard)')))
    drv = (d / 'driver.sha256').read_text().split()[0][:12] + '…' if (d / 'driver.sha256').exists() else '—'
    use = USE.get(d.name, 'not used (superseded or failed; kept as evidence)')
    rows.append(f"| `{d.name}` | {use} | {grab(enc, r'png frames (\d+)')} | {summ} | {grab(enc, r'decoded \(width,height,frames\) (\S+)')} | "
                f"{grab(enc, r'wav duration (\S+)')} | {res} | {gtxt} | `{grab(enc, r'sha256 (\w+)')}` | `{drv}` |")
print('\n'.join(rows))
