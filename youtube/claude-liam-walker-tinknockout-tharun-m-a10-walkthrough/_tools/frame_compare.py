#!/usr/bin/env python3
"""Frame-by-frame check of the master (film tool, Claude): every frame of the final MP4 against the frame the
beat sheet says should be there, i.e. the concatenation of media/Bxx.mp4 in beat order. A dropped, duplicated or
shifted frame, a retimed slot or a wrong beat shows up as a PSNR dip at that frame; the final encode alone
(x264 CRF 16) keeps every frame well above 30 dB. Compared at 1920x1080 (luma+chroma PSNR, ffmpeg psnr filter).
Also checks the audio: the master's track against the concatenation of the beat audio files, per beat.

Usage: frame_compare.py <master.mp4>   -> _qc/frame-compare.json and a summary on stdout
"""
import json, math, re, subprocess, sys
from pathlib import Path

import numpy as np

REEL = Path(__file__).resolve().parents[1]
FPS = 30
master = Path(sys.argv[1])
sheet = json.loads((REEL / 'beat_sheet.json').read_text())
beats = sheet['beats']
work = REEL / 'media' / '_work'
lst = work / 'master-concat.txt'
lst.write_text(''.join(f"file '{REEL / 'media' / (b['beat_id'] + '.mp4')}'\n" for b in beats))
stats = work / 'psnr.log'
r = subprocess.run(['ffmpeg', '-v', 'error', '-i', str(master), '-f', 'concat', '-safe', '0', '-i', str(lst),
                    '-lavfi', f'[0:v]scale=1920:1080:flags=area,setpts=PTS-STARTPTS[a];'
                              f'[1:v]scale=1920:1080:flags=area,setpts=PTS-STARTPTS[b];'
                              f'[a][b]psnr=stats_file={stats}', '-f', 'null', '-'], capture_output=True, text=True)
assert r.returncode == 0, r.stderr[-2000:]
vals = []
for ln in stats.read_text().splitlines():
    m = re.search(r'psnr_avg:(\S+)', ln)
    vals.append(float('inf') if m[1] == 'inf' else float(m[1]))
bounds, t = [], 0
for b in beats:
    n = math.ceil(b['actual_duration_s'] * FPS - 1e-8)
    bounds.append((b['beat_id'], t, t + n)); t += n
out = {'master': str(master), 'frames_compared': len(vals), 'frames_expected': t, 'beats': {}}
low_all = 0
for bid, a, z in bounds:
    seg = vals[a:z]
    low = [a + k for k, v in enumerate(seg) if v < 30]
    low_all += len(low)
    out['beats'][bid] = dict(first=a, last=z - 1, min_psnr=round(min(seg), 2) if seg else None,
                             mean_psnr=round(float(np.mean([v for v in seg if v != float('inf')] or [99])), 2),
                             frames_below_30db=len(low), first_low=low[:5])
out['frames_below_30db'] = low_all


def pcm(args):
    p = subprocess.run(['ffmpeg', '-v', 'error', *args, '-f', 's16le', '-ac', '1', '-ar', '8000', '-'],
                       capture_output=True, check=True)
    return np.frombuffer(p.stdout, dtype=np.int16).astype(np.float32)


ma = pcm(['-i', str(master), '-vn'])
aud = {}
t = 0.0
for b, (bid, a, z) in zip(beats, bounds):
    dur = (z - a) / FPS
    src = pcm(['-i', str(REEL / b['audio_file'])])
    seg = ma[int(round(t * 8000)):int(round(t * 8000)) + len(src)]
    k = min(len(seg), len(src))
    x, y = seg[:k], src[:k]
    best = max(range(-80, 81, 4), key=lambda s: float(np.dot(np.roll(x, s), y)))
    corr = float(np.dot(x, y) / (np.linalg.norm(x) * np.linalg.norm(y) + 1e-9))
    aud[bid] = dict(start_s=round(t, 3), corr=round(corr, 4), best_lag_ms=best / 8)
    t += dur
out['audio'] = aud
(REEL / '_qc' / 'frame-compare.json').write_text(json.dumps(out, indent=1) + '\n')
print('frames compared', len(vals), 'expected', out['frames_expected'], '· frames below 30 dB:', low_all)
for bid, v in out['beats'].items():
    print(bid, v['first'], v['last'], 'min', v['min_psnr'], 'mean', v['mean_psnr'], 'low', v['frames_below_30db'],
          '· audio corr', aud[bid]['corr'], 'lag ms', aud[bid]['best_lag_ms'])
