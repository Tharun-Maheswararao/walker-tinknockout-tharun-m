#!/usr/bin/env python3
"""Bind visuals to the measured narration (run after generate_audio_kokoro.py, before make_media.py).

Copied from the A9 film's patch_timing.py (film tool, Claude), lead-silence and pad cases dropped.
Cue time = (word index of the beat's spoken anchor phrase / total words) x voice duration - 0.3 s, so a
segment starts as its words are said. Proportional estimate; no speech recognition.

Voice files: the untouched Kokoro output is kept as mp3/beat-Bxx.voice.mp3 (idempotent). make_media.py later
writes mp3/beat-Bxx.mp3 for gameplay beats (voice + game sound bed); for the outro this script writes it with
the OUTRO-LOCK 1.0 s silent tail; every other beat's mp3/beat-Bxx.mp3 is a byte copy of the voice file.
"""
import json, shutil, subprocess
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]


def probe(p):
    r = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(p)],
                       capture_output=True, text=True)
    return float(r.stdout.strip())


sheet = json.loads((REEL / 'beat_sheet.json').read_text())
for b in sheet['beats']:
    bid = b['beat_id']
    if 'audio_file' not in b:
        continue
    out = REEL / 'mp3' / f'beat-{bid}.mp3'
    raw = REEL / 'mp3' / f'beat-{bid}.voice.mp3'
    if not raw.exists():
        out.rename(raw)
    voice = probe(raw)
    if b.get('kind') == 'outro_voice':
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(raw), '-af', 'apad=pad_dur=1.0',
                        '-c:a', 'libmp3lame', '-b:a', '192k', str(out)], check=True)
        b['outro_tail_s'] = 1.0
    elif not (b['shot'].get('panel') or {}).get('segs'):
        shutil.copyfile(raw, out)
    b['voice_duration_s'] = round(voice, 3)
    b['actual_duration_s'] = round(probe(out) if out.exists() else voice, 3)
    times = {}
    words = b['narration_text'].split()
    text = ' '.join(words).lower()
    for key, phrase in b['shot'].get('anchors', []):
        i = text.find(phrase.lower())
        assert i >= 0, (bid, phrase)
        times[key] = round(max(0.0, len(text[:i].split()) / len(words) * voice - 0.3), 2)
    if times:
        b['shot']['cue_times'] = times
    rem = b['shot'].get('remotion')
    if rem:
        rem['props']['durationSeconds'] = b['actual_duration_s']
(REEL / 'beat_sheet.json').write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + '\n')
for b in sheet['beats']:
    print(b['beat_id'], b.get('actual_duration_s'), b['shot'].get('cue_times'))
