#!/usr/bin/env python3
"""Run GATE T's own pixel checks (runtime/scripts/type_check.py functions, unmodified, called with no
pattern so no pattern exemption applies) on this film's STILL-typed beats, which GATE T skips.

Those beats embed a REAL image: a Movie Maker game frame (B05, B07, B11, B21; footage in B08, B20) or a
design figure read from Git at e29ac3c (B09, B10, B12, B14, B16, B18, B30 panels). The image box is masked
to the page colour, so what is checked is the film's own type: titles, excerpts, cards, labels, sources.
The images' diegetic text (game HUD, overlay numbers, figure labels) is not film type.

Masks (4K px):
  GodotDesignBoard layout 'image': the container [1676, 545, 3629, 1285] (constant, measured from frames)
  GodotDevWorkbench asset mode (B21): the game image, detected inside the asset panel as the box of
      pixels that differ from the panel's cream by more than 40 (sum of channel differences)
  footage beats (B08, B20): the video rect make_footage.py places, [200, 400, 2760, 1840]
Usage (toolkit venv): .venv/bin/python _tools/selfcheck.py [B11 ...]  -> _qc/SELFCHECK.md
"""
import json, sys
from pathlib import Path
import numpy as np
from PIL import ImageDraw

REEL = Path(__file__).resolve().parents[1]
sys.path.insert(0, '/Users/tharunmaheswararao/Documents/csye7270/_brutalist/runtime/scripts')
import type_check as tc  # noqa: E402

PAGE = (250, 249, 245)
BOARD = (1676, 545, 3629, 1285)
VIDEO = (200, 400, 2760, 1840)
ASSET_PANEL = (2070, 700, 3590, 1690)   # inside B21's right panel, below its label strip


def asset_box(arr):
    x0, y0, x1, y1 = ASSET_PANEL
    sub = arr[y0:y1, x0:x1].astype(int)
    bg = np.median(sub[:12, :, :].reshape(-1, 3), axis=0)   # the panel's cream, from its top rows
    m = np.abs(sub - bg).sum(2) > 40
    rows, cols = np.nonzero(m.sum(1) > 50)[0], np.nonzero(m.sum(0) > 50)[0]
    return (x0 + int(cols.min()), y0 + int(rows.min()), x0 + int(cols.max()) + 1, y0 + int(rows.max()) + 1)


sheet = json.loads((REEL / 'beat_sheet.json').read_text())
rows, bad, masks_used = [], 0, {}
ONLY = set(sys.argv[1:])
for b in sheet['beats']:
    if b['shot'].get('type') != 'STILL' or (ONLY and b['beat_id'] not in ONLY):
        continue
    bid = b['beat_id']
    v = REEL / 'media' / f'{bid}.mp4'
    pat = (b['shot'].get('remotion') or {}).get('pattern', 'footage')
    dur = tc.video_duration(v)
    for frac in (0.2, 0.5, 0.97):
        img = tc.extract_frame(v, dur * frac)
        arr0 = np.array(img)
        box = BOARD if pat == 'GodotDesignBoard' else VIDEO if pat == 'footage' else asset_box(arr0)
        masks_used.setdefault(bid, set()).add(box)
        ImageDraw.Draw(img).rectangle((box[0] - 4, box[1] - 4, box[2] + 4, box[3] + 4), fill=PAGE)
        arr = np.array(img)
        pol, bg = tc.detect_polarity(arr)
        res = [('min-size', tc.check_min_size(img, bid, '', polarity=pol)),
               ('overflow', tc.check_overflow(img, bid, polarity=pol, pattern='')),
               ('contrast', tc.check_contrast(img, bid, '', polarity=pol, bg_rgb=bg)),
               ('contrast-local', tc.check_contrast_per_blob(img, polarity=pol)),
               ('bbox-overlap', tc.check_bbox_overlap(img, polarity=pol))]
        for name, (s, m) in res:
            bad += s == 'FAIL'
            rows.append(f'| {bid} | {pat} | {frac:.2f} | {list(box)} | {name} | {s} | {m[:140].replace("|", "/")} |')
out = ['# SELFCHECK.md — GATE T functions on the STILL-typed beats (real images masked)', '',
       'Written by `_tools/selfcheck.py` (Claude). GATE T skips STILL beats; this runs its unmodified pixel',
       'checks, with no pattern exemptions, at 20 %, 50 % and 97 % of each beat, after masking the embedded',
       'real image to the page colour. It checks the film\'s own type, not the images\' diegetic text.', '',
       f'FAILs: {bad}', '', '| beat | pattern | t | mask (4K px) | check | status | detail |',
       '|---|---|---|---|---|---|---|'] + rows
(REEL / '_qc').mkdir(exist_ok=True)
name = 'SELFCHECK-' + '-'.join(sorted(ONLY)) + '.md' if ONLY else 'SELFCHECK.md'
(REEL / '_qc' / name).write_text('\n'.join(out) + '\n')
print('FAILS', bad)
for r in rows:
    if '| FAIL |' in r:
        print(r)
