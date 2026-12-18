#!/usr/bin/env python3
"""Bind visuals to the measured narration (run after generate_audio_kokoro.py).

Adapted from the A9 reel's _tools/patch_timing.py. Cue time = (word index of the beat's spoken
anchor phrase / total words) x voice duration (+ baked lead silence) - 0.3 s, so a card or code
line lights as the words are said. A proportional estimate; no speech recognition.

build_sheet.py writes each cue's `at` as the anchor key; on the first run this script saves those
templates in shot.cue_template and replaces `at` with seconds (idempotent: later runs start from
the template). It also writes shot.cue_times, the shot.show times and Remotion durationSeconds.
Audio edits (the untouched voice file is kept as beat-Bxx.voice.mp3):
  * B01: the 0.8 s lead silence is baked into the file;
  * outro: the OUTRO-LOCK 1.0 s silent tail.
"""
import copy, json, subprocess
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]


def probe(p):
    r = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(p)],
                       capture_output=True, text=True, check=True)
    return float(r.stdout.strip())


def ff(src, dst, af):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(src), '-af', af, '-c:a', 'libmp3lame', '-b:a', '192k',
                    str(dst)], check=True)


sheet = json.loads((REEL / 'beat_sheet.json').read_text())
for b in sheet['beats']:
    bid = b['beat_id']
    if 'audio_file' not in b:
        print('no audio', bid); continue
    out = REEL / 'mp3' / f'beat-{bid}.mp3'
    raw = REEL / 'mp3' / f'beat-{bid}.voice.mp3'
    lead = 0.0
    if b.get('kind') == 'outro_voice' or b.get('lead_silence_s'):
        if not raw.exists():
            out.rename(raw)
        voice = probe(raw)
        if b.get('kind') == 'outro_voice':
            ff(raw, out, 'apad=pad_dur=1.0'); b['outro_tail_s'] = 1.0
        else:
            lead = b['lead_silence_s']
            ff(raw, out, f'adelay={int(lead * 1000)}:all=1'); b['lead_silence_baked'] = True
        b['voice_duration_s'] = round(voice, 2)
    else:
        voice = probe(out)
    b['actual_duration_s'] = dur = round(probe(out), 2)
    words = b['narration_text'].split()
    text = ' '.join(words).lower()
    times = {}
    for key, phrase in b['shot'].get('anchors', []):
        i = text.find(phrase.lower())
        assert i >= 0, (bid, phrase)
        times[key] = round(max(0.0, lead + len(text[:i].split()) / len(words) * voice - 0.3), 2)
    shot = b['shot']
    if 'cue_template' not in shot:
        shot['cue_template'] = {'show': copy.deepcopy(shot.get('show', [])),
                                'cues': copy.deepcopy(shot.get('remotion', {}).get('props', {}).get('cues', []))}
    tpl = shot['cue_template']
    if times:
        shot['cue_times'] = times
    shot['show'] = [{**e, 'at': f"{times[e['at']]:.2f}" if e['at'] in times else e['at']} for e in tpl['show']]
    rem = shot.get('remotion')
    if rem:
        rem['props']['durationSeconds'] = dur
        if tpl['cues']:
            rem['props']['cues'] = sorted(({**c, 'at': times[str(c['at'])]} for c in tpl['cues']), key=lambda c: c['at'])
(REEL / 'beat_sheet.json').write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + '\n')
tot = 0
for b in sheet['beats']:
    tot += b.get('actual_duration_s', 0)
    print(b['beat_id'], b.get('actual_duration_s'), b['shot'].get('cue_times'))
print('total', round(tot, 2))
