#!/usr/bin/env python3
"""Build the two footage beats (B08 prop room, B20 F3 overlay) as media/Bxx.mp4, 3840x2160, 30 fps, no audio.

* Source: capture/<take>-4k60.mp4 (Movie Maker, scripted input, game source 2c48f55; see CAPTURE.md).
* Played at normal speed from the beat's start_frame (60 fps movie frames), sampled to 30 fps.
  Nothing is sped up, slowed, cut or reordered.
* If the narration outlasts the rest of the take, the last frame is held and a HELD FRAME badge shows.
* Layout: the game picture (2560x1440, scaled from 3840x2160) with a SCRIPTED INPUT strip above it, and
  side cards that light at the narration cue times written by patch_timing.py. Card and page colours
  follow the house GodotDesignBoard (claude palette).
Run after patch_timing.py.
"""
import json, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
FONTS = Path('/Users/tharunmaheswararao/Documents/csye7270/_brutalist/runtime/fonts')
SERIF = FONTS / 'EB_Garamond/static/EBGaramond-Regular.ttf'
UI = FONTS / 'Inter/static/Inter_28pt-Regular.ttf'
UIB = FONTS / 'Inter/static/Inter_28pt-Medium.ttf'
W, H, FPS = 3840, 2160, 30
VX, VY, VW, VH = 200, 400, 2560, 1440
CX, CW = 2850, 790
PAGE, INK, SOFT = '#FAF9F5', '#3D3929', '#564739'


def font(p, s):
    return ImageFont.truetype(str(p), s)


def wrap(d, text, f, width):
    out, cur = [], ''
    for w in text.split():
        t = (cur + ' ' + w).strip()
        if d.textlength(t, font=f) <= width:
            cur = t
        else:
            out.append(cur); cur = w
    out.append(cur)
    return out


def overlay(b, lit, path):
    fo = b['shot']['footage']
    im = Image.new('RGBA', (W, H), PAGE)
    d = ImageDraw.Draw(im)
    d.text((VX, 70), fo['title'], font=font(SERIF, 120), fill=INK)
    # label strip
    d.rounded_rectangle((VX, VY - 110, VX + VW, VY - 20), 18, fill='#303d34')
    d.text((VX + 40, VY - 65), fo['label'], font=font(UIB, 50), fill='#fffdf8', anchor='lm')
    d.text((VX + VW - 40, VY - 65), 'REAL SPEED', font=font(UIB, 50), fill='#fffdf8', anchor='rm')
    # hole for the video
    d.rectangle((VX, VY, VX + VW - 1, VY + VH - 1), fill=(0, 0, 0, 0))
    d.rectangle((VX - 4, VY - 4, VX + VW + 3, VY + VH + 3), outline='#cfc6b5', width=4)
    d.rectangle((VX, VY, VX + VW - 1, VY + VH - 1), fill=(0, 0, 0, 0))
    # cards
    y = VY - 110
    fl, ft = font(UIB, 56), font(UI, 52)
    for i, c in enumerate(fo['cards']):
        lines = wrap(d, c['text'], ft, CW - 90)
        labs = wrap(d, c['label'], fl, CW - 90)
        top = 40 + 70 * len(labs) + 10
        h = top + 66 * len(lines) + 40
        on = i == lit
        d.rounded_rectangle((CX, y, CX + CW, y + h), 24, fill='#f2e5d8' if on else '#fffdf8',
                            outline='#985039' if on else '#ccc6ba', width=4)
        d.rectangle((CX, y + 6, CX + 14, y + h - 6), fill='#985039' if on else '#ccc6ba')
        for j, ln in enumerate(labs):
            d.text((CX + 50, y + 40 + 70 * j), ln, font=fl, fill='#663725')
        for j, ln in enumerate(lines):
            d.text((CX + 50, y + top + 66 * j), ln, font=ft, fill=INK)
        y += h + 30
    src = (f"Movie Maker capture, 3840x2160 at 60 fps, scripted input (Input.parse_input_event), "
           f"game source 2c48f55, scratch HOME · take {fo['take']}, from movie frame {fo['start_frame']}")
    for j, ln in enumerate(wrap(d, src, font(UI, 44), 2900)):
        d.text((VX, VY + VH + 60 + 58 * j), ln, font=font(UI, 44), fill=SOFT)
    im.save(path)


def held_badge(path):
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((VX + VW // 2 - 300, VY + 40, VX + VW // 2 + 300, VY + 150), 16, fill='#985039')
    d.text((VX + VW // 2, VY + 95), 'HELD FRAME', font=font(UIB, 56), fill='#fffdf8', anchor='mm')
    im.save(path)


def probe_frames(p):
    r = subprocess.run(['ffprobe', '-v', 'error', '-count_frames', '-select_streams', 'v:0', '-show_entries',
                        'stream=nb_read_frames', '-of', 'csv=p=0', str(p)], capture_output=True, text=True, check=True)
    return int(r.stdout.strip())


def build(b):
    bid, fo = b['beat_id'], b['shot']['footage']
    src = REEL / 'capture' / f"{fo['take']}-4k60.mp4"
    total = probe_frames(src)
    dur = b['actual_duration_s']
    last = min(total, (fo.get('end_frame') or total - 1) + 1)   # play up to and including end_frame
    avail = (last - fo['start_frame']) / 60
    play = min(dur, avail)
    hold = round(dur - play, 3) if dur > avail else 0.0
    work = REEL / 'media' / '_work' / bid
    work.mkdir(parents=True, exist_ok=True)
    cues = sorted(((t, k) for k, t in b['shot']['cue_times'].items()))
    keys = [a[0] for a in b['shot']['anchors']]
    states = [(0.0, -1)] + [(t, keys.index(k)) for t, k in cues]
    inputs, chain = [], []
    for n, (t, lit) in enumerate(states):
        p = work / f'overlay-{n}.png'
        overlay(b, lit, p)
        inputs += ['-loop', '1', '-framerate', str(FPS), '-t', f'{dur}', '-i', str(p)]
    held_badge(work / 'held.png')
    inputs += ['-loop', '1', '-framerate', str(FPS), '-t', f'{dur}', '-i', str(work / 'held.png')]
    ss = fo['start_frame'] / 60
    vf = (f"[0:v]trim=duration={play},setpts=PTS-STARTPTS,fps={FPS},scale={VW}:{VH}:flags=lanczos,"
          f"tpad=stop_mode=clone:stop_duration={hold + 1},trim=duration={dur},setpts=PTS-STARTPTS,"
          f"pad={W}:{H}:{VX}:{VY}:color={PAGE}[v0]")
    chain.append(vf)
    cur = 'v0'
    for n, (t, lit) in enumerate(states):
        end = states[n + 1][0] if n + 1 < len(states) else dur + 1
        chain.append(f"[{cur}][{n + 1}:v]overlay=0:0:enable='between(t,{t},{end})'[v{n + 1}]")
        cur = f'v{n + 1}'
    hb = len(states) + 1
    if hold:
        chain.append(f"[{cur}][{hb}:v]overlay=0:0:enable='gte(t,{play})'[vh]"); cur = 'vh'
    out = REEL / 'media' / f'{bid}.mp4'
    cmd = ['ffmpeg', '-v', 'error', '-y', '-ss', f'{ss}', '-i', str(src), *inputs,
           '-filter_complex', ';'.join(chain), '-map', f'[{cur}]', '-t', f'{dur}', '-r', str(FPS),
           '-c:v', 'libx264', '-preset', 'medium', '-crf', '14', '-pix_fmt', 'yuv420p', '-an', str(out)]
    subprocess.run(cmd, check=True)
    n = probe_frames(out)
    b['shot']['footage'].update({'played_s': round(play, 3), 'held_s': hold, 'source_frames': total,
                                 'movie_frames_used': [fo['start_frame'], fo['start_frame'] + round(play * 60)]})
    b['render_duration_s'] = round(n / FPS, 3)
    print(bid, 'frames', n, 'dur', dur, 'played', round(play, 2), 'held', hold)


sheet = json.loads((REEL / 'beat_sheet.json').read_text())
only = sys.argv[1:]
for b in sheet['beats']:
    if 'footage' in b['shot'] and (not only or b['beat_id'] in only):
        build(b)
(REEL / 'beat_sheet.json').write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + '\n')
