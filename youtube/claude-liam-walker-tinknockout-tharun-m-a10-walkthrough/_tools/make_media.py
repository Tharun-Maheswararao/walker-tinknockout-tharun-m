#!/usr/bin/env python3
"""Build the A10 walkthrough's own gameplay media (film tool, Claude) from real engine captures only.

Every game image placed here is a PNG that Godot's Movie Maker wrote for one of this film's captures
(CAPTURE.md), read from the scratch folder FRAMES: the same frames encoded into capture/<take>-4k60.mp4, whose
SHA-256 values CAPTURE.md lists. The right-hand readout is read from that take's own logs
(evidence/runs/capture/<take>/ticks.txt and events.txt); file panels are the recorded files in evidence/runs/.
Nothing is typed in by hand and no output is invented.

Timing (same rules as the A9 film): each panel segment [anchor, take, first, last, label] starts on its spoken
cue (patch_timing.py) and plays at REAL SPEED (every second 60 fps movie frame at 30 fps, so game time = film
time); if the narration runs longer, the last frame is shown as a labelled HELD FRAME until the next cue. Each
media/Bxx.mp4 has exactly ceil(duration x 30) frames, so the compositor's ratio is 1.000000.

Game sound: the take's own frame.wav, cut to the same frames (silence on held frames), mixed under the voice at
BED_LU below it (UP_LU in B13's mute stretch, so the music cut can be heard). The untouched voice stays in
mp3/beat-Bxx.voice.mp3; the mix is written to mp3/beat-Bxx.mp3. Levels are logged to _qc/audio-mix.json.

Usage: make_media.py all | B02 B05 ...   (add --no-audio to skip the mix, --jobs N for parallel beats)
"""
import json, math, re, subprocess, sys
from functools import lru_cache
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REEL / '_tools'))
import takes  # noqa: E402

REV = '2c48f55'
CAP = REEL / 'evidence' / 'runs' / 'capture'
RUNS = REEL / 'evidence' / 'runs'
FRAMES = Path('/private/tmp/claude-501/s/459297457493/scratchpad/frames')   # Movie Maker PNGs, see CAPTURE.md
FONTS = Path('/Users/tharunmaheswararao/Documents/csye7270/_brutalist/runtime/fonts')
SERIF = str(FONTS / 'EB_Garamond/static/EBGaramond-Medium.ttf')
SANS = str(FONTS / 'Inter/static/Inter_28pt-Medium.ttf')
SANSB = str(FONTS / 'Lato/static/Lato-Bold.ttf')
MONO = str(FONTS / 'PT_Mono/PTMono-Regular.ttf')
W, H, FPS, SRC_FPS = 3840, 2160, 30, 60
X0, X1 = 192, 3648
PAGE, INK, SOFT, RULE, CARD = (250, 249, 245), (61, 57, 41), (95, 91, 78), (205, 199, 187), (255, 255, 255)
ACC = (150, 72, 48)
TERM, TTEXT, TBLUE = (32, 37, 49), (237, 241, 247), (139, 199, 243)
MIN_PT = 44
VX, VY, VW, VH = X0, 336, 2880, 1620            # the game view: 75 % of the 4K frame, no crop
CX = VX + VW + 44                               # right column
CW = X1 - CX
WORK = REEL / 'media' / '_work'
BED_LU, UP_LU = 18.0, 8.0
SR = 48000
HOME_PREFIX = '/Users/tharunmaheswararao/Documents/csye7270/'


def F(path, size):
    return ImageFont.truetype(path, max(size, MIN_PT))


def short(s):
    return s.replace(HOME_PREFIX, '…/')


def wrap(d, text, font, width):
    out, line = [], ''
    for w in text.split(' '):
        t = (line + ' ' + w) if line else w
        if d.textlength(t, font=font) <= width:
            line = t
        else:
            if line:
                out.append(line)
            while d.textlength(w, font=font) > width:
                k = len(w)
                while k > 1 and d.textlength(w[:k], font=font) > width:
                    k -= 1
                out.append(w[:k]); w = w[k:]
            line = w
    out.append(line)
    return out


def text_block(d, xy, text, font, width, fill=INK, lh=None, max_lines=None):
    x, y = xy
    lh = lh or int(font.size * 1.3)
    lines = []
    for para in text.split('\n'):
        lines += wrap(d, para, font, width)
    if max_lines and len(lines) > max_lines:
        lines = lines[:max_lines]
        lines[-1] = lines[-1].rstrip(' .,;:') + ' …'
    for ln in lines:
        d.text((x, y), ln, font=font, fill=fill); y += lh
    return y


# ------------------------------------------------------------------ sheet
def sheet():
    return json.loads((REEL / 'beat_sheet.json').read_text())


def beat(bid):
    return next(b for b in sheet()['beats'] if b['beat_id'] == bid)


def nframes(b):
    return math.ceil(b['actual_duration_s'] * FPS - 1e-8)


def ct(b, key):
    return b['shot']['cue_times'][str(key)]


# ------------------------------------------------------------------ take logs
@lru_cache(None)
def tick_rows(take):
    rows = {}
    p = CAP / take / 'ticks.txt'
    if not p.exists():
        return rows
    rx = re.compile(r'F (\d+) tick \d+ frame (\d+) round (\d+) \| bolt (\w+) t\S+ x \S+ wind (\S+) hp (\S+) face \S+ '
                    r'\| rivet (\w+) t\S+ x \S+ wind (\S+) hp (\S+) face \S+ \| gap (\S+) \| choice (\S+) '
                    r'retreating (\w+)')
    for ln in p.read_text().splitlines():
        m = rx.match(ln)
        if m:
            rows[int(m[2])] = dict(tick=int(m[1]), round=int(m[3]), bolt=m[4], bwind=float(m[5]), bhp=float(m[6]),
                                   rivet=m[7], rwind=float(m[8]), rhp=float(m[9]), gap=float(m[10]), choice=m[11],
                                   retreating=m[12])
    return rows


@lru_cache(None)
def take_events(take):
    p = CAP / take / 'events.txt'
    if not p.exists():
        return []
    return [e for e in takes.events(take) if not e[2].startswith(('WINDOW focus', 'guard:'))]


def last_event(take, f):
    ev = [e for e in take_events(take) if e[0] <= f]
    return ev[-1] if ev else None


def row_at(take, f):
    r = tick_rows(take)
    return r.get(f)


# ------------------------------------------------------------------ the composite
CAPTION = {
    'default': ('SCRIPTED INPUT, not a playtest',
                'Movie Maker 4K60 · game source 2c48f55 · scratch save folder'),
    'export': ('EXPORTED APP · NO INPUT',
               'TinKnockout.zip f60de182… · built from 2c48f55 · Movie Maker 4K60 · scratch save folder'),
}


@lru_cache(None)
def base_image(title, take, kind):
    c = Image.new('RGB', (W, H), PAGE); d = ImageDraw.Draw(c)
    d.text((X0, 96), title, font=F(SERIF, 104), fill=INK)
    who, path = CAPTION[kind]
    fw, fp = F(SANSB, 46), F(SANS, 42)
    wx = d.textlength(who, font=fw) + 24
    d.text((X0, 250), who, font=fw, fill=ACC)
    d.text((X0 + wx, 252), path, font=fp, fill=SOFT)
    assert X0 + wx + d.textlength(path, font=fp) <= X1, ('caption too long', title)
    d.rectangle((VX - 3, VY - 3, VX + VW + 2, VY + VH + 2), outline=RULE, width=3)
    d.line((CX - 22, VY, CX - 22, VY + VH), fill=RULE, width=3)
    foot = (f'Frames: capture/{take}-4k60.mp4 (SHA-256 in CAPTURE.md) · readout: '
            f'evidence/runs/capture/{take}/')
    ff = F(SANS, 44)
    assert d.textlength(foot, font=ff) <= 2950, ('footer too long', foot)
    d.text((X0, 1996), foot, font=ff, fill=SOFT)
    d.text((X1, 1990), '@NikBearBrown', font=F(SERIF, 56), fill=INK, anchor='ra')
    return c


@lru_cache(maxsize=4)
def game_view(take, f):
    im = Image.open(FRAMES / take / f'frame{f:08d}.png').convert('RGB')
    assert im.size == (3840, 2160), (take, f, im.size)
    return im.resize((VW, VH), Image.LANCZOS)


def kv(d, y, k, v, big=False):
    y = text_block(d, (CX, y), k, F(SANS, 44), CW, fill=SOFT, lh=54)
    return text_block(d, (CX, y), v, F(SANSB, 50 if big else 46), CW, fill=ACC if big else INK,
                      lh=64 if big else 60) + 8


def column_readout(d, take, f, y):
    r = row_at(take, f)
    if r:
        y = kv(d, y, 'FIGHT tick · round', f"{r['tick']} · {r['round']}  (frame {f})")
        y = kv(d, y, 'Bolt', f"{r['bolt']} · {r['bhp']:g} hp\nwind {r['bwind']:.1f}", big=True)
        y = kv(d, y, 'Rivet', f"{r['rivet']} · {r['rhp']:g} hp\nwind {r['rwind']:.1f}", big=True)
        y = kv(d, y, 'choice · retreating', f"{r['choice']} · {r['retreating']}")
    elif tick_rows(take):
        y = kv(d, y, 'FIGHT tick', f'none on frame {f}')
        y = text_block(d, (CX, y), 'menu, intro, pause or K.O.: the fight clock is not running', F(SANS, 44), CW,
                       fill=SOFT) + 20
    e = last_event(take, f)
    if e:
        d.line((CX, y, X1, y), fill=RULE, width=3); y += 24
        y = text_block(d, (CX, y), f'LAST LOGGED EVENT · frame {e[0]}', F(SANSB, 44), CW, fill=SOFT, lh=56) + 6
        y = text_block(d, (CX, y), short(e[2]), F(SANS, 44), CW, fill=INK, max_lines=7)
    return y


def file_panel(d, y, title, rows, note=None, sans=False):
    fm = F(SANS if sans else MONO, 44)
    lh = 56
    lines = []
    for r in rows:
        lines += wrap(d, r, fm, CW - 60)
    hgt = 96 + lh * len(lines) + 30
    tl = wrap(d, title, F(SANS, 44), CW - 48)
    hgt += 56 * (len(tl) - 1)
    d.rounded_rectangle((CX, y, X1, y + hgt), radius=14, fill=TERM)
    for k, ln in enumerate(tl):
        d.text((CX + 24, y + 22 + 56 * k), ln, font=F(SANS, 44), fill=TBLUE)
    yy = y + 96 + 56 * (len(tl) - 1)
    for ln in lines:
        d.text((CX + 30, yy), ln, font=fm, fill=TTEXT); yy += lh
    y += hgt + 20
    if note:
        y = text_block(d, (CX, y), note, F(SANS, 44), CW, fill=SOFT) + 10
    return y


def sha_line(path_txt, which):
    for ln in path_txt.read_text().splitlines():
        if ln.startswith(which):
            return ln.split()[3 if which.startswith('save file') else 2][:8] + '…'
    raise KeyError((path_txt, which))


def column_files(d, bid, take, y):
    if bid == 'B10':
        txt = (CAP / 'main2' / 'save-after.txt').read_text()
        body = txt[txt.index('{'):txt.index('}') + 1]
        sha = re.search(r'([0-9a-f]{64})\s+.*tin_knockout_save\.json', txt)[1]
        rows = [ln.strip() for ln in body.splitlines()]
        return file_panel(d, y, 'RECORDED FILE · scratch save, after main2', rows,
                          f'sha256 {sha[:8]}… · evidence/runs/capture/main2/save-after.txt')
    if bid == 'B11' and take == 'save_corrupt':
        txt = (RUNS / 'savecases-before.txt').read_text().split('==')[1]
        body = txt.splitlines()[1]
        f = CAP / 'save_corrupt' / 'savecase-file.txt'
        return file_panel(d, y, 'RECORDED FILE · the cut-off save', [body],
                          f"34 bytes, no closing brace; unchanged after launch (sha256 {sha_line(f, 'save file after')})"
                          if sha_line(f, 'save file before') == sha_line(f, 'save file after') else 'CHANGED')
    if bid == 'B11' and take == 'save_newer':
        txt = (RUNS / 'savecases-before.txt').read_text().split('==')[2]
        body = txt.splitlines()[1]
        f = CAP / 'save_newer' / 'savecase-file.txt'
        same = sha_line(f, 'save file before') == sha_line(f, 'save file after')
        return file_panel(d, y, 'RECORDED FILE · the version-2 save', [body],
                          f"byte-identical after launch: {'yes' if same else 'NO'} (sha256 "
                          f"{sha_line(f, 'save file before')} before and after)")
    if bid == 'B14':
        cmd = (CAP / 'export' / 'command.txt').read_text()
        g = lambda k: re.search(k + r'\s*([0-9a-f]{64})', cmd)[1][:8] + '…'
        assert g(r'binary \(pristine\):') == g(r'binary \(run\):') and g(r'pck \(pristine\):') == g(r'pck \(run\):')
        rows = [f"binary {g(r'binary \(run\):')}", '  = as exported', f"pack   {g(r'pck \(run\):')}",
                '  = as exported', '+ override.cfg:', '  window 3840x2160']
        return file_panel(d, y, 'RECORDED · capture/export/command.txt', rows,
                          'The exported binary and pack, unchanged; only a window-size file added for 4K. '
                          'Launch only: not Tharun\'s play check.')
    return y


def _empty_at_launch():
    txt = (CAP / 'main2' / 'save-before.txt').read_text()
    assert 'tin_knockout_save' not in txt
    return ('SCRATCH SAVE FOLDER', 'empty at launch: no save file (capture/main2/save-before.txt)')


RULE_B12 = ("RULE · Tharun's decision", 'every new round clears the retreat and restores the 0.6 s guard '
            '(CHANGE-BRIEF revision 1 A)')
NOTES = {('B02', 0): _empty_at_launch(), ('B12', 1): RULE_B12, ('B12', 2): RULE_B12, ('B12', 3): RULE_B12}


def compose(bid, title, take, kind, f, mode, seg=0):
    c = base_image(title, take, kind).copy(); d = ImageDraw.Draw(c)
    c.paste(game_view(take, f), (VX, VY))
    hot = any(mode.startswith(k) for k in ('HELD', 'REPLAY', 'EXCERPT', 'EXPORTED'))
    y = text_block(d, (CX, VY), mode, F(SANSB, 48), CW, fill=ACC if hot else INK, max_lines=7) + 18
    d.line((CX, y, X1, y), fill=RULE, width=3); y += 26
    if bid == 'B11' and take == 'save_corrupt':
        y = column_files(d, bid, take, y)
        e = last_event(take, f)
        if e:
            warn = short(e[2][e[2].index('save warning'):])
            y = file_panel(d, y, 'RECORDED OUTPUT · from the log', [warn],
                           f'events.txt, frame {e[0]} · path shortened', sans=True)
    elif bid in ('B10', 'B11', 'B14'):
        y = column_files(d, bid, take, y)
        e = last_event(take, f)
        if e and bid != 'B14':
            y = text_block(d, (CX, y), f'LAST LOGGED EVENT · frame {e[0]}', F(SANSB, 44), CW, fill=SOFT, lh=56) + 6
            y = text_block(d, (CX, y), short(e[2]), F(SANS, 44), CW, max_lines=5)
    else:
        y = column_readout(d, take, f, y)
    note = NOTES.get((bid, seg))
    if note:
        d.line((CX, y + 4, X1, y + 4), fill=RULE, width=3)
        y = text_block(d, (CX, y + 26), note[0], F(SANSB, 44), CW, fill=ACC, lh=56)
        y = text_block(d, (CX, y), note[1], F(SANS, 44), CW, fill=INK, lh=56)
    assert y <= VY + VH + 10, ('column overflow', bid, take, f, y)
    return c


# ------------------------------------------------------------------ timing
def timeline(b):
    """Per output frame: (take, src frame, mode, seg index, playing?)."""
    n = nframes(b)
    segs = b['shot']['panel']['segs']
    starts = [0 if k is None else round(ct(b, k) * FPS) for k, *_ in segs] + [n]
    notes = []
    for i in range(len(starts) - 1):
        assert starts[i] <= starts[i + 1], (b['beat_id'], 'cues out of order', segs[i][0])
    seq = []
    for i, (k, take, a, z, lab) in enumerate(segs):
        slot = starts[i + 1] - starts[i]
        need = (z - a) // 2 + 1
        if need > slot:
            notes.append(f"{b['beat_id']} seg {i} ({lab[:50]}): needs {need} frames, slot {slot}: CUT at movie "
                         f"frame {a + 2 * (slot - 1)} of {z}")
        else:
            notes.append(f"{b['beat_id']} seg {i}: plays {need} frames, then holds {slot - need}")
        for j in range(slot):
            src = a + 2 * j
            if src < z:
                seq.append((take, src, lab, i, True))
            elif a + 2 * (j - 1) < z or (j == 0 and z == a):
                seq.append((take, z, lab, i, z != a))
            else:
                r = row_at(take, z)
                where = f"FIGHT tick {r['tick']} (frame {z})" if r else f'movie frame {z}'
                seq.append((take, z, f'HELD FRAME · {where}', i, False))
    assert len(seq) == n
    return seq, notes


# ------------------------------------------------------------------ video
def render_video(bid):
    b = beat(bid)
    p = b['shot']['panel']
    kind = 'export' if bid == 'B14' else 'default'
    seq, notes = timeline(b)
    WORK.mkdir(parents=True, exist_ok=True)
    (WORK / f'{bid}-masks.json').write_text(json.dumps([[VX, VY, VX + VW, VY + VH]]))
    (WORK / f'{bid}-timeline.json').write_text(json.dumps(
        [dict(out=j, take=t, src=s, mode=m, seg=i, playing=pl) for j, (t, s, m, i, pl) in enumerate(seq)]))
    out = REEL / 'media' / f'{bid}.mp4'
    pr = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}',
                           '-r', str(FPS), '-i', '-', '-c:v', 'libx264', '-preset', 'medium', '-crf', '14',
                           '-pix_fmt', 'yuv420p', '-an', str(out)], stdin=subprocess.PIPE)
    last, img = None, None
    for take, src, mode, i, _ in seq:
        key = (take, src, mode, i)
        if key != last:
            img = compose(bid, p['title'], take, kind, src, mode, i).tobytes()
            last = key
        pr.stdin.write(img)
    pr.stdin.close(); pr.wait()
    assert pr.returncode == 0
    return bid, len(seq), notes


# ------------------------------------------------------------------ audio
def lufs(path, extra=()):
    r = subprocess.run(['ffmpeg', '-hide_banner', '-nostats', '-i', str(path), *extra, '-af', 'ebur128',
                        '-f', 'null', '-'], capture_output=True, text=True)
    return float(re.findall(r'I:\s+(-?[\d.]+) LUFS', r.stderr)[-1])


def decode(path):
    r = subprocess.run(['ffmpeg', '-v', 'error', '-i', str(path), '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-'],
                       capture_output=True, check=True)
    return np.frombuffer(r.stdout, dtype=np.float32).reshape(-1, 2)


@lru_cache(None)
def take_wav(take):
    return decode(FRAMES / take / 'frame.wav')


def mix_audio(bid, log):
    b = beat(bid)
    seq, _ = timeline(b)
    voice_p = REEL / 'mp3' / f'beat-{bid}.voice.mp3'
    voice = decode(voice_p)
    v_lufs = lufs(voice_p)
    spf = SR // FPS
    bed = np.zeros((len(seq) * spf, 2), dtype=np.float32)
    up_segs = {i for i, s in enumerate(b['shot']['panel']['segs']) if bid == 'B13' and s[0] in ('m', 'n', 'back')}
    fade = 240
    prev = None
    gains = {}
    for j, (take, src, mode, i, playing) in enumerate(seq):
        if not playing:
            prev = None
            continue
        if take not in gains:
            g_lufs = lufs(FRAMES / take / 'frame.wav')
            gains[take] = (g_lufs, 10 ** ((v_lufs - BED_LU - g_lufs) / 20), 10 ** ((v_lufs - UP_LU - g_lufs) / 20))
        wav = take_wav(take)
        s0 = round(src / SRC_FPS * SR)
        chunk = wav[s0:s0 + spf].copy()
        if len(chunk) < spf:
            chunk = np.pad(chunk, ((0, spf - len(chunk)), (0, 0)))
        chunk *= gains[take][2] if i in up_segs else gains[take][1]
        if prev is None or prev != (take, src - 2, i):
            chunk[:fade] *= np.linspace(0, 1, fade)[:, None]
            if j > 0:
                bed[j * spf - fade:j * spf] *= np.linspace(1, 0, fade)[:, None]
        bed[j * spf:(j + 1) * spf] = chunk
        prev = (take, src, i)
    n = len(voice)
    bed = np.pad(bed, ((0, max(0, n - len(bed))), (0, 0)))[:n]
    mix = voice + bed
    peak = float(np.abs(mix).max())
    if peak > 0.98:
        mix *= 0.98 / peak
    out = REEL / 'mp3' / f'beat-{bid}.mp3'
    pr = subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-i', '-',
                         '-c:a', 'libmp3lame', '-b:a', '192k', str(out)], input=mix.astype(np.float32).tobytes(),
                        check=True)
    log[bid] = dict(voice_lufs=v_lufs, takes={t: dict(take_lufs=g[0], bed_gain_db=round(20 * math.log10(g[1]), 2),
                                                      up_gain_db=round(20 * math.log10(g[2]), 2))
                                              for t, g in gains.items()},
                    up_segments=sorted(up_segs), peak_before_limit=round(peak, 3),
                    played_frames=sum(1 for s in seq if s[4]), held_frames=sum(1 for s in seq if not s[4]),
                    mix_lufs=lufs(out))
    return out


# ------------------------------------------------------------------ main
def play_beats():
    return [b['beat_id'] for b in sheet()['beats'] if (b['shot'].get('panel') or {}).get('segs')]


if __name__ == '__main__':
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    jobs = int(next((a.split('=')[1] for a in sys.argv if a.startswith('--jobs=')), '4'))
    ids = play_beats() if args in ([], ['all']) else args
    all_notes = []
    if '--audio-only' not in sys.argv:
        with Pool(jobs) as pool:
            for bid, n, notes in pool.imap_unordered(render_video, ids):
                print('wrote', REEL / 'media' / f'{bid}.mp4', n, 'frames', flush=True)
                all_notes += notes
        (REEL / '_qc' / 'media-timeline-notes.txt').write_text('\n'.join(sorted(all_notes)) + '\n')
    if '--no-audio' not in sys.argv:
        logp = REEL / '_qc' / 'audio-mix.json'
        log = json.loads(logp.read_text()) if logp.exists() else {}
        for bid in ids:
            print('mixed', mix_audio(bid, log), flush=True)
        log['_rule'] = (f'game sound from each take\'s frame.wav on the same frames as the picture (silence on held '
                        f'frames), {BED_LU:g} LU under the voice; {UP_LU:g} LU under it in B13 segments m, n, back')
        logp.write_text(json.dumps(log, indent=1) + '\n')
