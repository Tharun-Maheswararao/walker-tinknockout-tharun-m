#!/usr/bin/env python3
"""Write SHOTLIST.md from beat_sheet.json: show events, provenance labels, sound plan, and durations (measured
when the audio exists, otherwise the estimate, marked). From the A9 film's make_shotlist.py."""
import json
from pathlib import Path
REEL = Path(__file__).resolve().parents[1]
s = json.loads((REEL / 'beat_sheet.json').read_text())
CAP = ('SCRIPTED INPUT, not a playtest · Movie Maker 4K60 · game source 2c48f55 · scratch save folder; '
       'REAL SPEED / REPLAY / EXCERPT / HELD FRAME labels; readout from the take\'s logs')
LAB = {'B00': 'RECONSTRUCTED PROMPT — illustrative, not a transcript', 'B01': '—',
       **{f'B{i:02d}': CAP for i in range(2, 14)},
       'B02': CAP + '; SCRATCH SAVE FOLDER: empty at launch (save-before.txt)',
       'B10': CAP + '; RECORDED FILE (the save after main2)',
       'B12': CAP + "; RULE · Tharun's decision (CHANGE-BRIEF revision 1 A), from Restart round on",
       'B11': CAP + '; RECORDED FILE (each save case; unchanged after launch, SHA-256); RECORDED OUTPUT (the full '
                    'corrupt-file warning from the log, path shortened); "byte-identical after launch: yes"',
       'B14': 'EXPORTED APP · NO INPUT · TinKnockout.zip f60de182… · built from 2c48f55 · Movie Maker 4K60 · scratch '
              'save folder; EXPORTED BUILD · launch only, no input · not Tharun\'s play check; RECORDED panel: binary '
              'and pack as exported, + override.cfg (window 3840x2160)',
       'B15': 'film text (verdict)', 'B16': 'suggested prompt (not run); credits', 'B17': 'OUTRO-LOCK card'}
SOUND = {**{f'B{i:02d}': 'narration; game sound 18 LU under it (silent on held frames)' for i in range(2, 15)},
         'B13': 'narration; game sound 18 LU under it, raised to 8 LU under it for the M, N and back segments',
         'B14': 'narration; the export\'s own sound quietly under it'}
measured = all('actual_duration_s' in b for b in s['beats'])
rows = ['# SHOTLIST.md — what is on screen in each beat, and where it came from', '',
        'Generated from beat_sheet.json by _tools/make_shotlist.py. Lane: REMOTION = toolkit composition; OWN = '
        'composite of real engine captures and recorded files built by _tools/make_media.py. Each OWN segment names '
        'its take and its first and last movie frame (60 fps; the film shows every second frame at 30 fps, so it '
        'plays at real speed). Every frame number comes from the driver\'s log of that capture (_tools/takes.py).', '',
        ('Durations are measured from the rendered narration.' if measured else
         '**Durations are ESTIMATES** (words ÷ 190 per minute, plus a few seconds); no audio has been rendered. '
         'They are replaced by measured values after Tharun approves the narration.'), '',
        '| Beat | Act | s | Lane | On screen | Provenance label on screen | Sound |', '|---|---|---|---|---|---|---|']
tot = 0
for b in s['beats']:
    sh = b['shot']; rem = sh.get('remotion')
    lane = 'REMOTION ' + rem['pattern'] if rem else 'OWN ' + sh['panel']['kind']
    ev = '; '.join(e['event'] for e in sh['show'])
    d = b.get('actual_duration_s', b['estimated_duration_s'])
    snd = SOUND.get(b['beat_id'], 'narration only' if b['beat_id'] != 'B17' else 'spoken title; 1.0 s silent tail')
    rows.append(f"| {b['beat_id']} | {b['act']} | {d:.1f}{'' if measured else ' (est.)'} | {lane} | {ev} | "
                f"{LAB.get(b['beat_id'], '—')} | {snd} |")
    tot += d
rows += ['', f"Total {tot:.1f} s ({int(tot // 60)}:{tot % 60:04.1f}){'' if measured else ', estimated'}.", '',
         '## Game sound', '',
         'Movie Maker writes the game\'s own mix (music and effects, A2) to each take\'s WAV, at the same 60 fps clock '
         'as its frames. `_tools/make_media.py` cuts that WAV to exactly the frames on screen (silence on held frames, '
         '5 ms fades at joins) and mixes it into the beat\'s audio file, loudness-matched: 18 LU below the voice '
         '(EBU R128 integrated, measured per take), 8 LU below it in B13\'s M, N and back segments so the mute can be '
         'heard. The compositor takes one audio file per beat, so this is the only path; the untouched voice stays in '
         '`mp3/beat-Bxx.voice.mp3` and every level is in `_qc/audio-mix.json`. None on B00, B01, B15–B17.', '',
         '**Deviation from SCRIPT.md B13:** the script\'s on-screen note says game sound "up full here, narration '
         'paused". The approved narration names each key as it is pressed ("M mutes the music. N mutes the effects. '
         'And both come back."), and pausing it would change the approved timing, so the narration runs on and the '
         'game sound is raised to 8 LU under it instead of full.']
(REEL / 'SHOTLIST.md').write_text('\n'.join(rows) + '\n')
print('SHOTLIST', round(tot, 1), 'measured' if measured else 'estimated')
