#!/usr/bin/env python3
"""Write SHOTLIST.md from beat_sheet.json (measured durations, show events, provenance labels). From the A7 film's."""
import json
from pathlib import Path
REEL = Path(__file__).resolve().parents[1]
s = json.loads((REEL / 'beat_sheet.json').read_text())
CAP = 'MOVIE MAKER CAPTURE · SCRIPTED INPUT · revision 1561260 · 4K60; REAL SPEED / REPLAY / HELD FRAME labels'
LAB = {'B00': 'RECONSTRUCTED PROMPT — illustrative, not a transcript',
       'B02': 'SOURCE VIEW · old brain at ce488bd, verbatim; score bars from a take log; sources credited (overview '
              'only where so)',
       'B03': 'curves plotted from utility_curves.gd; rivet_brain.gd verbatim; bars from a take log; T1 credited',
       'B04': "Tharun's words · CHANGE-BRIEF §2 and §3, verbatim",
       'B05': CAP, 'B06': CAP, 'B07': CAP, 'B08': CAP, 'B09': CAP,
       'B10': 'OLD REVISION ce488bd · SCRIPTED INPUT · start values SET by the driver at frame 33; REVISION 1561260; '
              'HELD FRAME labels; TEST-REPORT verbatim',
       'B11': 'SOURCE VIEW · verbatim at 1561260; then HELD FRAME (capture)',
       'B12': 'SOURCE VIEW · verbatim at 1561260; then HELD FRAME (capture)',
       'B13': 'SOURCE VIEW · verbatim at 1561260; then ' + CAP + '; EXCERPT; input strip from the input log',
       'B14': 'git ls-tree 1561260; SOURCE VIEW · verbatim at 1561260',
       'B15': 'RECORDED OUTPUT, verbatim', 'B16': 'RECORDED DIFF, verbatim',
       'B17': "RECORDED OUTPUT (excerpt labelled); CLAUDE'S FOLLOW-THROUGH RUN, verbatim; REPORT (Tharun) verbatim",
       'B18': 'film text; sources in the footer',
       'B19': 'film text (verdict)', 'B20': 'suggested prompt (not run); credits', 'B21': 'OUTRO-LOCK card'}
rows = ['# SHOTLIST.md — what is on screen in each beat, and where it came from', '',
        'Generated from beat_sheet.json (measured durations) by _tools/make_shotlist.py. Lane: REMOTION = toolkit '
        'composition; OWN = composite of real files / recorded output / real engine captures built by '
        '_tools/make_media.py.', '',
        '| Beat | Act | s | Lane | On screen | Provenance label on screen |', '|---|---|---|---|---|---|']
tot = 0
for b in s['beats']:
    sh = b['shot']; rem = sh.get('remotion')
    lane = 'REMOTION ' + rem['pattern'] if rem else 'OWN ' + sh['panel']['kind']
    ev = '; '.join(e['event'] for e in sh['show'])
    rows.append(f"| {b['beat_id']} | {b['act']} | {b['actual_duration_s']:.2f} | {lane} | {ev} | "
                f"{LAB.get(b['beat_id'], '—')} |")
    tot += b['actual_duration_s']
rows += ['', f'Total {tot:.2f} s ({int(tot // 60)}:{tot % 60:05.2f}).']
(REEL / 'SHOTLIST.md').write_text('\n'.join(rows) + '\n')
print('SHOTLIST', round(tot, 2))
