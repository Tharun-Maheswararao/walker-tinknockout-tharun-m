#!/usr/bin/env python3
"""Build the A9 film's own media from real files, recorded output and real engine captures only.

Every game image placed here is a frame of one of the six Movie Maker captures made for this film (CAPTURE.md):
the PNGs Movie Maker wrote, read from the scratch folder FRAMES (the same frames encoded into capture/<take>-4k60.mp4,
whose SHA-256 values CAPTURE.md lists). Code panels are read from `git show 1561260:<path>` (the old brain from
ce488bd); terminal and diff panels are the recorded files in evidence/runs/; every other quotation goes through Q(),
which asserts it is verbatim in its source file at DOCS. Score bars are drawn from values in the take logs. This
script lays them out, adds provenance labels and switches states on the spoken cue times written by
patch_timing.py. It invents no output. Helpers copied from the A7 film's make_media.py (REV/DOCS and Q changed).

Usage: make_media.py all | B02 B05 ...
"""
import json, re, subprocess, sys
from functools import lru_cache
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
REV = '1561260'                                  # game and teaching code shown
DOCS = '76a2d12'                                 # docs quoted (film records commit before the film docs)
RUNS = REEL / 'evidence' / 'runs'
FONTS = Path('/Users/tharunmaheswararao/Documents/csye7270/_brutalist/runtime/fonts')
SERIF = str(FONTS / 'EB_Garamond/static/EBGaramond-Medium.ttf')
SANS = str(FONTS / 'Inter/static/Inter_28pt-Medium.ttf')
SANSB = str(FONTS / 'Lato/static/Lato-Bold.ttf')
MONO = str(FONTS / 'PT_Mono/PTMono-Regular.ttf')
W, H, FPS = 3840, 2160, 30
X0, X1, Y0, Y1 = 192, 3648, 108, 2052          # title-safe (5 %)
PAGE, INK, SOFT, RULE, CARD = (250, 249, 245), (61, 57, 41), (95, 91, 78), (205, 199, 187), (255, 255, 255)
ACC = (150, 72, 48)                             # dark terracotta, ≥4.5:1 on cream (text use)
RING = (217, 119, 87)                           # the spark terracotta, for rings/rules only
TERM, TTEXT, TMUTED, TMARK, TBLUE = (32, 37, 49), (237, 241, 247), (190, 200, 215), (69, 90, 113), (139, 199, 243)
TGREEN, TYELLOW, TRED = (174, 231, 209), (236, 224, 161), (255, 170, 160)
WORK = REEL / 'media' / '_work'
MIN_PT = 44


def F(path, size):
    return ImageFont.truetype(path, max(size, MIN_PT))


def canvas():
    return Image.new('RGB', (W, H), PAGE)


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


def text_block(d, xy, text, font, width, fill=INK, lh=None):
    x, y = xy
    lh = lh or int(font.size * 1.32)
    for para in text.split('\n'):
        for ln in wrap(d, para, font, width):
            d.text((x, y), ln, font=font, fill=fill); y += lh
    return y


def header(d, title, sub=None):
    d.text((X0, 112), title, font=F(SERIF, 108), fill=INK)
    if sub:
        d.text((X0, 252), sub, font=F(SANS, 44), fill=SOFT)


def badge(d, text):
    d.text((X1, 150), text, font=F(SANSB, 44), fill=ACC, anchor='ra')


def footer(d, text):
    f = F(SANS, 44)
    lines = wrap(d, text, f, 2950)
    y = 2040 - 58 * len(lines)
    for ln in lines:
        d.text((X0, y), ln, font=f, fill=SOFT); y += 58
    d.text((X1, 1984), '@NikBearBrown', font=F(SERIF, 56), fill=INK, anchor='ra')


def label(d, xy, who, path, maxw=None):
    """Provenance label above an embedded image: bold 'who', then the file path (on the next line if needed)."""
    x, y = xy
    d.text((x, y), who, font=F(SANSB, 46), fill=ACC)
    wx = d.textlength(who, font=F(SANSB, 46)) + 24
    if maxw and wx + d.textlength(path, font=F(SANS, 42)) > maxw:
        d.text((x, y + 58), path, font=F(SANS, 42), fill=SOFT)
        return y + 58 + 56
    d.text((x + wx, y + 2), path, font=F(SANS, 42), fill=SOFT)
    return y + 60


def fit(im, bw, bh, nearest=False):
    s = min(bw / im.width, bh / im.height)
    return im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))),
                     Image.NEAREST if nearest else Image.LANCZOS), s


RECTS = {}          # beat -> image rectangles (real embedded images), for _tools/selfcheck.py masks
CUR = ['']


def put(c, im, xy):
    c.paste(im, xy)
    RECTS.setdefault(CUR[0], set()).add((xy[0], xy[1], xy[0] + im.width, xy[1] + im.height))


def paste_framed(c, d, im, x, y):
    put(c, im, (x, y))
    d.rectangle((x - 2, y - 2, x + im.width + 1, y + im.height + 1), outline=RULE, width=3)


def card(d, xy, title, body, on=False, fsize=46, tsize=48):
    x0, y0, x1 = xy
    ft, fb = F(SANS if any(ch in title for ch in '→≤≥') else SANSB, tsize), F(SANS, fsize)
    lines = []
    for para in body.split('\n'):
        lines += wrap(d, para, fb, x1 - x0 - 70)
    tl = wrap(d, title, ft, x1 - x0 - 70)
    th = int(ft.size * 1.3) * len(tl)
    hgt = 40 + th + int(fb.size * 1.32) * len(lines) + 30
    d.rectangle((x0, y0, x1, y0 + hgt), fill=CARD, outline=ACC if on else RULE, width=6 if on else 3)
    d.rectangle((x0, y0, x0 + 12, y0 + hgt), fill=ACC if on else RULE)
    for k, t in enumerate(tl):
        d.text((x0 + 40, y0 + 26 + k * int(ft.size * 1.3)), t, font=ft, fill=ACC if on else INK)
    y = y0 + 30 + th
    for ln in lines:
        d.text((x0 + 40, y), ln, font=fb, fill=INK); y += int(fb.size * 1.32)
    return y0 + hgt


def quote_card(d, xy, who, text, on=False, fsize=46):
    return card(d, xy, who, '“' + text + '”', on=on, fsize=fsize, tsize=48)


def terminal(d, xy, title, rows, size=40):
    """rows: [(text, colour or None, highlighted)]"""
    x0, y0, x1, y1 = xy
    d.rounded_rectangle(xy, radius=16, fill=TERM)
    d.text((x0 + 30, y0 + 22), title, font=F(SANS, 40), fill=TBLUE)
    fm = F(MONO, size)
    lh = int(fm.size * 1.36)
    y = y0 + 100
    for text, col, hi in rows:
        lines = wrap(d, text, fm, x1 - x0 - 80) if text else ['']
        if hi:
            d.rectangle((x0 + 10, y - 6, x1 - 10, y - 6 + lh * len(lines)), fill=TMARK)
            d.rectangle((x0 + 10, y - 6, x0 + 20, y - 6 + lh * len(lines)), fill=TBLUE)
        for ln in lines:
            d.text((x0 + 38, y), ln, font=fm, fill=col or TTEXT); y += lh
    assert y <= y1 + 4, ('terminal overflow', title, y, y1)
    return y


def sheet():
    return json.loads((REEL / 'beat_sheet.json').read_text())


def beat(bid):
    return next(b for b in sheet()['beats'] if b['beat_id'] == bid)


def nframes(b):
    return round(b['actual_duration_s'] * FPS)


def ct(b, key):
    return b['shot']['cue_times'][str(key)]


def states_video(bid, states, n):
    """states: [(t_start_s, PIL image)], first at 0. Hard cuts on the cue times."""
    WORK.mkdir(parents=True, exist_ok=True)
    (WORK / f'{bid}-masks.json').write_text(json.dumps(sorted(RECTS.get(bid, []))))
    lst = WORK / f'{bid}.txt'
    starts = [max(0, round(t * FPS)) for t, _ in states] + [n]
    rows = []
    for k, (t, im) in enumerate(states):
        p = WORK / f'{bid}-{k}.png'
        im.save(p)
        m = starts[k + 1] - starts[k]
        if m > 0:
            rows.append(f"file '{p}'\nduration {m / FPS:.6f}\n")
    rows.append(f"file '{WORK / f'{bid}-{len(states) - 1}.png'}'\n")
    lst.write_text(''.join(rows))
    out = REEL / 'media' / f'{bid}.mp4'
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', str(lst),
                    '-vf', f'fps={FPS},format=yuv420p', '-frames:v', str(n), '-r', str(FPS),
                    '-c:v', 'libx264', '-preset', 'medium', '-crf', '14', '-an', str(out)], check=True)
    print('wrote', out, n, 'frames', len(states), 'states')


def staged(bid, keys, img):
    """img(i) for state i (0 = before the first cue); state i>0 starts at cue keys[i-1]."""
    CUR[0] = bid
    b = beat(bid)
    st = [(0.0, img(0))] + [(ct(b, k), img(i + 1)) for i, k in enumerate(keys)]
    if st[1][0] < 0.4:
        st = [(0.0, st[1][1])] + st[2:]
    states_video(bid, st, nframes(b))


GL_KW = (r'\b(?:extends|const|var|func|if|elif|else|for|in|while|return|and|or|not|true|false|null|'
         r'self|preload|await)\b')
GTOK = re.compile(r'("[^"\n]*"|##?[^\n]*|' + GL_KW + r'|-?\b\d+(?:\.\d+)?\b)')


def gl_line(d, x, y, text, font):
    for s in GTOK.split(text):
        if not s:
            continue
        col = TTEXT
        if s.startswith('#'):
            col = (186, 197, 188)
        elif s[0] == '"':
            col = TYELLOW
        elif re.fullmatch(r'-?\d+(?:\.\d+)?', s):
            col = TGREEN
        elif re.fullmatch(GL_KW, s):
            col = (243, 155, 206)
        d.text((x, y), s, font=font, fill=col)
        x += d.textlength(s, font=font)


@lru_cache(None)
def rev_text(path, rev=REV):
    return subprocess.run(['git', '-C', str(REPO), 'show', f'{rev}:{path}'], capture_output=True, text=True,
                          check=True).stdout


def src_lines(path, a, b, rev=REV):
    return rev_text(path, rev).splitlines()[a - 1:b]


def code_lines(path, a, b, rev=REV):
    return list(zip(range(a, b + 1), src_lines(path, a, b, rev)))


def code_box(d, box, path, rows, active=(), size=46, note=None):
    """rows: [(line_no, text)]; long lines wrap under their number. Returns bottom y."""
    x0, y0, x1, _ = box
    fm = F(MONO, size)
    lh = int(fm.size * 1.42)
    lay = []
    for no, text in rows:
        text = text.replace('\t', '    ')
        body = text.lstrip(' ')
        iw = d.textlength(' ' * (len(text) - len(body)), font=fm)    # keep the source indentation
        parts = wrap(d, body, fm, x1 - x0 - 210 - iw) if body else ['']
        lay.append((no, iw, parts))
    h = 130 + sum(len(p) for _, _, p in lay) * lh + 40 + (90 if note else 0)
    d.rounded_rectangle((x0, y0, x1, y0 + h), radius=18, fill=TERM)
    d.rectangle((x0, y0 + 18, x1, y0 + 96), fill=(52, 61, 77))
    d.text((x0 + 36, y0 + 30), path, font=F(MONO, 44), fill=TTEXT)
    y = y0 + 124
    for no, iw, parts in lay:
        if no in active:
            d.rectangle((x0 + 12, y - 8, x1 - 12, y - 8 + lh * len(parts)), fill=TMARK)
            d.rectangle((x0 + 12, y - 8, x0 + 24, y - 8 + lh * len(parts)), fill=TBLUE)
        if no is not None:
            d.text((x0 + 40, y + (size - 44) // 2), str(no), font=F(MONO, 44), fill=TMUTED)
        for p in parts:
            gl_line(d, x0 + 170 + iw, y, p, fm); y += lh
    if note:
        d.text((x0 + 40, y + 14), note, font=F(SANS, 44), fill=TBLUE)
    return y0 + h


def norm(s):
    return re.sub(r'\s+', ' ', s.replace('**', '').replace('*', '').replace('`', '')).strip()


def Q(s, *files, rev=DOCS):
    """Assert a quoted string is verbatim in one of the files at rev ('…' separates verbatim parts). Returns s."""
    texts = [norm(rev_text(f, rev)) for f in files]
    for part in [p.strip(' .') for p in s.split('…')]:
        if part:
            assert any(norm(part) in t for t in texts), ('not verbatim', part[:80], files)
    return s


def lastline(p, pat):
    return [ln for ln in Path(p).read_text().splitlines() if re.search(pat, ln)][-1].strip()


def md_rows(path, start, n_after=40):
    """Markdown table rows (cells, ** and ` stripped) after the line containing `start`, at REV."""
    lines = rev_text(path).splitlines()
    i = next(k for k, ln in enumerate(lines) if start in ln)
    out = []
    for ln in lines[i:i + n_after]:
        if ln.startswith('|') and not re.match(r'\|[-| ]+\|$', ln):
            out.append([norm(c) for c in ln.strip().strip('|').split('|')])
        elif out and not ln.startswith('|'):
            break
    return out


# ================================================================== A7 sources
STRIP = REPO / 'captures' / 'jab_action'
PLAY = WORK / 'play'          # frames decoded from capture/play-4k60.mp4
KEYC = WORK / 'key'           # frames decoded from capture/key-cycle-4k60.mp4
PLOG = RUNS / 'play-capture-log.txt'
KLOG = RUNS / 'key-cycle-capture-log.txt'
OFF = json.loads((RUNS / 'frame-alignment.json').read_text()) if (RUNS / 'frame-alignment.json').exists() else {}
STRIP_CROP = (330, 300, 650, 600)               # r0/r1/r2 window frames (1280x720): Bolt at x 207 view
PZ = (1290, 960, 2730, 1770)                    # 4K zoom on both fighters (view 215..455 x 160..295)


# ================================================================== A9 sources
FRAMES = Path('/private/tmp/claude-501/s/387308026315/scratchpad/film/frames')   # Movie Maker PNGs, see CAPTURE.md
CAPLOG = RUNS / 'capture'
OV = (1460, 225, 2380, 980)          # the F2 overlay panel in a 4K frame (measured on natural_tie frame 881)
RV = (1580, 860, 2300, 1800)         # Rivet and Bolt at the close-range start (x 260 / 320 in the 640 view)
FIGHT0 = 110                         # movie frame of FIGHT tick 0 in every take (CAPTURE.md)
ACTIONS = ['retreat', 'rewind', 'block', 'pop', 'advance', 'jab', 'cutlass']
TAKE_FILE = {t: f'capture/{t}-4k60.mp4' for t in
             ['close_new', 'close_old', 'long_range_pop', 'low_hp_finisher', 'low_wind_retreat', 'natural_tie']}


@lru_cache(None)
def takelog(take):
    rows = {}
    rx = re.compile(r'F (\d+) frame (\d+) round \d+ rivet (\w+) t \S+ x (\S+) wind (\S+) hp (\S+) facing (\S+) \| '
                    r'bolt (\w+) t \S+ x (\S+) hp (\S+) \| gap (\S+) \| intent (.*?) \| choice (\S+) \| pop_cd (\S+) '
                    r'retreating (\w+) ties (\S+) \| overlay (\S+) \|(.*)$')
    for ln in (CAPLOG / f'{take}-capture-log.txt').read_text().splitlines():
        m = rx.match(ln)
        if m:
            sc = dict(re.findall(r'(\w+)=([\d.]+)', m[18]))
            rows[int(m[2])] = dict(tick=int(m[1]), frame=int(m[2]), rivet=m[3], wind=float(m[5]), hp=float(m[6]),
                                   bolt=m[8], bolt_hp=float(m[10]), gap=float(m[11]), choice=m[13],
                                   pop_cd=float(m[14]), retreating=m[15], ties=m[16], scores=sc)
    return rows


def frame(take, f):
    return Image.open(FRAMES / take / f'frame{f:08d}.png').convert('RGB')


def readout(take, f):
    r = takelog(take).get(f)
    if r is None:
        return [('FIGHT tick', '— (menu / intro)', False)]
    out = [('FIGHT tick', f"{r['tick']}  (frame {f})", False), ('Rivet', r['rivet'], True),
           ('choice', r['choice'], True), ('wind', f"{r['wind']:.1f}", False), ('gap', f"{r['gap']:.1f} px", False),
           ('pop_cd', f"{max(r['pop_cd'], 0):.3f}" if r['choice'] != '-' else '—', False),
           ('retreating', r['retreating'], False), ('Bolt', f"{r['bolt']} · {r['bolt_hp']:.0f} hp", False)]
    return out


PV = dict(x=X0, y=360, w=2304, h=1296)                       # main view of the whole frame
PX = X0 + 2304 + 70                                          # right column
PW = X1 - PX


def play_base(title, take, footer_text, old=False):
    c = canvas(); d = ImageDraw.Draw(c)
    header(d, title)
    if old:
        label(d, (X0, 280), 'OLD REVISION ce488bd · SCRIPTED INPUT', 'start values SET by the driver at frame 33',
              maxw=2304)
    else:
        label(d, (X0, 280), 'MOVIE MAKER CAPTURE · SCRIPTED INPUT', f'revision 1561260 · 4K60 · {TAKE_FILE[take]}',
              maxw=2304)
    d.text((PX, 290), 'F2 OVERLAY · zoom, same frame', font=F(SANSB, 44), fill=ACC)
    d.rectangle((PV['x'] - 2, PV['y'] - 2, PV['x'] + PV['w'] + 1, PV['y'] + PV['h'] + 1), outline=RULE, width=3)
    footer(d, footer_text)
    return c


@lru_cache(maxsize=8)
def scaled(take, f):
    im = frame(take, f)
    main = im.resize((PV['w'], PV['h']), Image.LANCZOS)
    oz = im.crop(OV)
    oz = oz.resize((PW, round(oz.height * PW / oz.width)), Image.LANCZOS)
    return main, oz


def play_frame(base, take, f, mode, extra=None):
    c = base.copy(); d = ImageDraw.Draw(c)
    main, oz = scaled(take, f)
    c.paste(main, (PV['x'], PV['y']))
    c.paste(oz, (PX, 360))
    d.rectangle((PX - 2, 358, PX + oz.width + 1, 360 + oz.height + 1), outline=RULE, width=3)
    s = PV['w'] / 3840
    d.rectangle((PV['x'] + int(OV[0] * s), PV['y'] + int(OV[1] * s), PV['x'] + int(OV[2] * s),
                 PV['y'] + int(OV[3] * s)), outline=RING, width=4)
    y = 360 + oz.height + 40
    for k, v, big in readout(take, f):
        d.text((PX, y), k, font=F(SANS, 44), fill=SOFT)
        d.text((PX + 330, y - (6 if big else 0)), v, font=F(SANSB, 52 if big else 46), fill=ACC if big else INK)
        y += 64 if big else 58
    col = ACC if ('HELD' in mode or 'REPLAY' in mode) else SOFT
    d.text((PV['x'], PV['y'] + PV['h'] + 22), mode, font=F(SANSB, 50), fill=col)
    if extra:
        extra(c, d, f)
    return c


def writer(bid, n):
    out = REEL / 'media' / f'{bid}.mp4'
    pr = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}',
                           '-r', str(FPS), '-i', '-', '-c:v', 'libx264', '-preset', 'medium', '-crf', '14',
                           '-pix_fmt', 'yuv420p', '-an', str(out)], stdin=subprocess.PIPE)
    return pr, out


def timeline(b, segs):
    """Per output frame: ('play', take, src frame, mode, seg index) or ('still', key). segs carry cue keys."""
    n = nframes(b)
    starts = [0 if k is None else round(ct(b, k) * FPS) for k, *_ in segs] + [n]
    for i in range(len(starts) - 1):
        assert starts[i] <= starts[i + 1], (b['beat_id'], 'cues out of order', segs[i][0])
    seq = []
    for i, (k, take, a, z, lab) in enumerate(segs):
        slot = starts[i + 1] - starts[i]
        need = (z - a + 1) // 2 + 1
        if need > slot:
            print(f"  note {b['beat_id']} seg {i} ({lab[:40]}): {need} frames in a {slot}-frame slot, cut at "
                  f"frame {a + 2 * (slot - 1)}")
        for j in range(slot):
            src = a + 2 * j
            if src < z:
                seq.append((take, src, lab, i))
            elif j > 0 and a + 2 * (j - 1) < z:
                seq.append((take, z, lab, i))
            else:
                tk = takelog(take).get(z, {}).get('tick', '—')
                seq.append((take, z, f'HELD FRAME · FIGHT tick {tk} (frame {z})', i))
    return seq


def render_play(bid, base_fn, extra=None):
    """A gameplay beat from its panel segs: real speed from each cue, then HELD FRAME until the next."""
    CUR[0] = bid
    b = beat(bid)
    segs = b['shot']['panel']['segs']
    seq = timeline(b, segs)
    RECTS.setdefault(bid, set()).update({(PV['x'], PV['y'], PV['x'] + PV['w'], PV['y'] + PV['h']),
                                         (PX, 360, X1, 360 + 900)})
    WORK.mkdir(parents=True, exist_ok=True)
    (WORK / f'{bid}-masks.json').write_text(json.dumps(sorted(RECTS[bid])))
    pr, out = writer(bid, len(seq))
    bases = {}
    last = None
    for take, src, mode, i in seq:
        key = (take, src, mode)
        if key != last:
            if take not in bases:
                bases[take] = base_fn(take)
            img = play_frame(bases[take], take, src, mode, extra).tobytes()
            last = key
        pr.stdin.write(img)
    pr.stdin.close(); pr.wait()
    print('wrote', out, len(seq), 'frames')


def std_footer(take):
    return (f'{TAKE_FILE[take]} (not in the repository; SHA-256 in CAPTURE.md). Bolt: key events through '
            'Input.parse_input_event only; nothing set mid-fight. Readout: the take\'s per-tick log, '
            f'evidence/runs/capture/{take}-capture-log.txt.')


def gameplay(bid):
    take = beat(bid)['shot']['panel']['take']
    title = beat(bid)['shot']['panel']['title']
    render_play(bid, lambda t: play_base(title, t, std_footer(t)))


# ------------------------------------------------------------------ B02 why
def bars(d, box, scores, chosen=None, band=None, floor=None, size=46):
    """Horizontal score bars for the seven actions (values from a log), drawn on [0, 1]."""
    x0, y0, x1, y1 = box
    lw = 300
    bw = x1 - x0 - lw - 170
    rh = (y1 - y0) // 7
    for k, a in enumerate(ACTIONS):
        v = float(scores.get(a, 0))
        y = y0 + k * rh
        on = a == chosen
        d.text((x0, y + 6), a, font=F(SANSB if on else SANS, size), fill=ACC if on else INK)
        d.rectangle((x0 + lw, y + 10, x0 + lw + bw, y + rh - 22), fill=(236, 232, 222))
        if v > 0:
            d.rectangle((x0 + lw, y + 10, x0 + lw + int(bw * v), y + rh - 22), fill=ACC if on else (170, 160, 140))
        d.text((x1 - 140, y + 6), f'{v:.2f}', font=F(MONO, size), fill=ACC if on else INK)
    if band is not None:
        bx0, bx1 = x0 + lw + int(bw * (band - 0.02)), x0 + lw + int(bw * band)
        d.rectangle((bx0, y0 - 10, bx1, y0 + 7 * rh - 10), outline=RING, width=5)
        d.text((bx0 - 40, y0 + 7 * rh), 'best − 0.02 … best', font=F(SANSB, 44), fill=ACC)
    if floor is not None:
        fx = x0 + lw + int(bw * floor)
        d.line((fx, y0 - 10, fx, y0 + 7 * rh - 10), fill=INK, width=4)
        d.text((fx + 10, y0 + 7 * rh), 'floor 0.1', font=F(SANSB, 44), fill=INK)
    return y0 + 7 * rh


def b02():
    b = beat('B02')
    old = code_lines('godot/fighter/rivet_brain.gd', 26, 43, rev='ce488bd')
    t0 = takelog('long_range_pop')[FIGHT0]
    srcs = {
        'T2': ('T2 · GDC 2010 AI Summit (overview only)', 'Kevin Dill and Dave Mark, "Improving AI Decision Modeling '
               'Through Utility Theory"'),
        'S1': ('S1 · The Sims (Maxis/EA, 2000)', 'Forbus and Wright, "Some notes on programming objects in The Sims", '
               '2001, p. 3'),
        'S2': ('S2 · Guild Wars 2: Heart of Thorns (ArenaNet, 2015)', 'Mike Lewis, Game AI Pro 3, ch. 13, §13.1: “' +
               Q('modeled on the Infinite Axis Utility System', 'evidence/a9/film-sources-check.md') +
               '”. T3: Dave Mark, GDC 2013 (overview).'),
    }

    def img(i):
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, 'Why Not a Chain of If and Else')
        label(d, (X0, 280), 'SOURCE VIEW · the old brain', 'godot/fighter/rivet_brain.gd:26-43 at ce488bd, verbatim')
        code_box(d, (X0, 350, 2050, 0), 'rivet_brain.gd (old) · first true branch wins', old,
                 active=(26, 27, 28, 29, 30, 31, 32) if i >= 1 else (), size=40)
        rx = 2150
        if i >= 3:
            d.text((rx, 300), 'SCORES · long_range_pop, FIGHT tick 0 (log)', font=F(SANSB, 44), fill=ACC)
            bars(d, (rx, 380, X1, 900), t0['scores'], chosen=t0['choice'], size=44)
            d.text((rx, 915), 'every action scored; the highest wins', font=F(SANS, 44), fill=SOFT)
        y = 1010
        keys = [k for k, j in (('T2', 2), ('S1', 4), ('S2', 5)) if i >= j]
        for k in keys:
            y = card(d, (rx, y, X1), srcs[k][0], srcs[k][1], on=(k == keys[-1]), fsize=40, tsize=44) + 24
        footer(d, 'Sources chosen by Tharun from evidence/a9/film-sources-check.md (opened and checked). Narration '
                  'paraphrases them; the S2 phrase on screen is quoted.')
        return c
    staged('B02', ['retreat', 'dill', 'swaps', 'sims', 'gw2'], img)


# ------------------------------------------------------------------ B03 how
def curve_plot(d, box, title, fn, xlab, lo, hi, xmax, on):
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=CARD, outline=ACC if on else RULE, width=5 if on else 3)
    d.text((x0 + 30, y0 + 20), title, font=F(SANSB, 46), fill=ACC if on else INK)
    gx0, gy0, gx1, gy1 = x0 + 120, y0 + 110, x1 - 40, y1 - 110
    d.line((gx0, gy1, gx1, gy1), fill=SOFT, width=3); d.line((gx0, gy0, gx0, gy1), fill=SOFT, width=3)
    d.text((gx0 - 90, gy0 - 20), '1', font=F(SANS, 44), fill=SOFT); d.text((gx0 - 90, gy1 - 30), '0', font=F(SANS, 44),
                                                                          fill=SOFT)
    pts = [(gx0 + (gx1 - gx0) * k / 300, gy1 - (gy1 - gy0) * fn(xmax * k / 300)) for k in range(301)]
    d.line(pts, fill=ACC, width=8)
    for v in (lo, hi):
        x = gx0 + (gx1 - gx0) * v / xmax
        d.line((x, gy1, x, gy1 + 16), fill=INK, width=3)
        d.text((x, gy1 + 22), f'{v:g}', font=F(SANS, 44), fill=INK, anchor='ma')
    d.text((gx1, gy1 + 22), f'{xlab} {xmax:g}', font=F(SANS, 44), fill=SOFT, anchor='ra')


def b03():
    lin = lambda x, lo, hi: max(0.0, min(1.0, (x - lo) / (hi - lo)))
    curves = code_lines('godot/ai/utility_curves.gd', 7, 12)
    cons = code_lines('godot/fighter/rivet_brain.gd', 69, 82)
    strike = code_lines('godot/fighter/rivet_brain.gd', 101, 101)
    tie = takelog('natural_tie')[881]

    def img(i):
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, 'Three Moving Parts')
        if i < 6:
            label(d, (X0, 280), 'ONE · considerations', 'utility_curves.gd:7-12')
            curve_plot(d, (X0, 350, 1290, 1150), 'linear(wind, 22, 60)', lambda x: lin(x, 22, 60), 'wind', 22, 60,
                       150, i <= 1)
            curve_plot(d, (X0, 1190, 1290, 1990 - 120), 'inverse(wind, 0, 50)', lambda x: 1 - lin(x, 0, 50), 'wind',
                       0, 50, 150, i <= 1)
            mx = 1360
            label(d, (mx, 280), 'TWO · scores', 'rivet_brain.gd:101, verbatim')
            code_box(d, (mx, 350, 2480, 0), 'one product', strike, active=(101,) if i == 2 else (), size=40)
            d.text((mx, 760), 'any factor 0 makes the score 0', font=F(SANSB, 50), fill=ACC if i == 2 else INK)
            d.text((mx, 840), 'has_wind = 0: no wind, no jab', font=F(SANS, 46), fill=INK)
            d.text((mx, 940), 'pick: highest score, ties broken by', font=F(SANS, 44), fill=SOFT)
            d.text((mx, 1000), 'RandomNumberGenerator, seed 4242', font=F(SANS, 44), fill=SOFT)
            px = 2560
            label(d, (px, 280), 'THREE · the pick', 'natural_tie, FIGHT tick 771 (log)')
            bars(d, (px, 380, X1, 1250), tie['scores'], chosen=tie['choice'],
                 band=0.60 if i >= 4 else None, floor=0.1 if i >= 5 else None, size=44)
            if i >= 4:
                d.text((px, 1400), 'jab 0.60 · cutlass 0.59: within 0.02,', font=F(SANS, 44), fill=INK)
                d.text((px, 1460), 'so the seeded generator picks', font=F(SANS, 44), fill=INK)
        else:
            label(d, (X0, 280), "RIVET'S CONSIDERATIONS", 'godot/fighter/rivet_brain.gd:69-82 at 1561260, verbatim')
            code_box(d, (X0, 350, 2700, 0), 'rivet_brain.gd · flag / above are switches; linear is a slope', cons,
                     active=(82,), size=44)
            card(d, (2780, 350, X1), 'Switches: 0 or 1', 'flag, above, below\n(lines 69-81)', fsize=46)
            card(d, (2780, 700, X1), 'Slopes: two', 'line 82: afford = linear(wind, 22, 60)\nline 93: pop\'s '
                 'linear(wind, 50, 100)', on=True, fsize=46)
        footer(d, 'Concept credit T1: David "Rez" Graham, "An Introduction to Utility Theory", Game AI Pro, ch. 9, '
                  '§9.5–9.6. Curves plotted from the functions in utility_curves.gd; bar values from the take log.')
        return c
    staged('B03', ['curve', 'scores', 'pick', 'tie', 'floor', 'switches'], img)


# ------------------------------------------------------------------ B04 who
def b04():
    who = Q('A Godot 4 programmer or Northeastern CSYE 7270 student who has completed earlier gameplay/state/animation '
            'work (such as A7\'s fighter state machine and rig/animation setup) and is comfortable with GDScript '
            'classes, dictionaries, and fixed-timestep loops.', 'CHANGE-BRIEF.md')
    los = [
        ('LO1 — Consideration normalization & scoring', Q(
            'After the tutorial, the learner can convert raw combat state (wind, hp, foe_hp, gap, wall_margin, and '
            'incoming foe attack state) into bounded [0.0, 1.0] consideration scores and combine them into action '
            'utilities.', 'CHANGE-BRIEF.md')),
        ('LO2 — Context-sensitive selection, trade-offs & seeded tie-breaking', Q(
            'After the tutorial, the learner can implement action scoring that weighs competing considerations (such '
            'as low-wind retreat vs. finishing a <= 7.0 HP foe with a jab), tracks cooldowns with dt, and uses a '
            'seeded RandomNumberGenerator for close score tie-breaks.', 'CHANGE-BRIEF.md')),
        ('LO3 — Read-only debug visualization & boundary safety', Q(
            'After the tutorial, the learner can render live utility scores and the chosen action on a toggleable '
            'debug overlay without writing to Fighter state or intent outside think(dt), keeping player controls '
            'and state authority intact.', 'CHANGE-BRIEF.md'))]
    checks = ['Exercise 1 · test_ex1_considerations.gd', 'Exercise 2 · test_ex2_selection.gd',
              'Exercise 3 · test_ex3_debug_boundary.gd']

    def img(i):
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, 'Who It Is For')
        label(d, (X0, 280), "THE LEARNER · Tharun's words", 'CHANGE-BRIEF.md §2, verbatim')
        y = card(d, (X0, 350, X1), 'Who they are', '“' + who + '”', fsize=44) + 50
        label(d, (X0, y), "THE OBJECTIVES · Tharun's words", 'CHANGE-BRIEF.md §3, verbatim')
        y += 70
        for k, (t, body) in enumerate(los):
            on = i == k + 2 or i == 5
            yb = card(d, (X0, y, 2900), t, '“' + body + '”', on=on, fsize=42, tsize=46)
            d.text((2960, y + 30), checks[k].split(' · ')[0], font=F(SANSB, 46), fill=ACC if on else INK)
            d.text((2960, y + 95), checks[k].split(' · ')[1], font=F(MONO, 40), fill=SOFT)
            y = yb + 30
        footer(d, 'The objectives, the learner and the exercise designs are Tharun\'s (CLAUDE.md, Ownership). '
                  'One check per exercise, run in both teaching projects.')
        return c
    staged('B04', ['objectives', 'lo1', 'lo2', 'lo3', 'each'], img)


# ------------------------------------------------------------------ B10 versus
def b10():
    CUR[0] = 'B10'
    b = beat('B10'); n = nframes(b)
    VW, VH = 1600, 900
    LX, RX, VY = X0, X1 - VW, 420
    base = canvas(); d = ImageDraw.Draw(base)
    header(d, 'The Old Brain Against the New')
    label(d, (LX, 290), 'OLD REVISION ce488bd · SCRIPTED INPUT', '')
    d.text((LX, 340), 'start values SET by the driver at frame 33', font=F(SANS, 42), fill=SOFT)
    label(d, (RX, 290), 'REVISION 1561260 · SCRIPTED INPUT', '')
    d.text((RX, 340), 'scenario close_startup_threat · same key events', font=F(SANS, 42), fill=SOFT)
    footer(d, 'capture/close_old-4k60.mp4 (ce488bd has no scenario flag: start values set during INTRO) and '
              'capture/close_new-4k60.mp4. Same key events. States: both per-tick logs. Pin c7fd378, re-pin cb184e5.')
    RECTS['B10'] = {(LX, VY, LX + VW, VY + VH), (RX, VY, RX + VW, VY + VH)}
    WORK.mkdir(parents=True, exist_ok=True)
    (WORK / 'B10-masks.json').write_text(json.dumps(sorted(RECTS['B10'])))
    cue = {k: round(ct(b, k) * FPS) for k in ('one', 'flips', 'lands', 'second', 'right', 'pinned')}
    segs = [(0, 100, 110), (cue['flips'], 113, 116), (cue['lands'], 116, 141), (cue['second'], 141, 175)]
    olog, nlog = takelog('close_old'), takelog('close_new')
    pin = Q('a steady block, with both jabs blocked. The old brain\'s block flickered on every tick of a startup, so '
            'the first jab landed.', 'TEST-REPORT.md')

    @lru_cache(maxsize=6)
    def vid(take, f):
        return frame(take, f).resize((VW, VH), Image.LANCZOS)

    @lru_cache(maxsize=16)
    def crop(take, f):
        im = frame(take, f).crop(RV)
        return im.resize((280, round(280 * im.height / im.width)), Image.LANCZOS)

    def compose(f, mode, t):
        c = base.copy(); dd = ImageDraw.Draw(c)
        for take, x, log in (('close_old', LX, olog), ('close_new', RX, nlog)):
            c.paste(vid(take, f), (x, VY))
            on = take == 'close_new' and cue['right'] <= t < cue['pinned']
            dd.rectangle((x - 3, VY - 3, x + VW + 2, VY + VH + 2), outline=RING if on else RULE, width=8 if on else 3)
            r = log.get(f, {})
            txt = (f"tick {r.get('tick', '—')} · Rivet {r.get('rivet', '—')} · Bolt {r.get('bolt', '—')}"
                   f" · Rivet hp {r.get('hp', 0):.0f}")
            dd.text((x, VY + VH + 18), txt, font=F(SANSB, 46), fill=INK)
        dd.text((LX, VY + VH + 84), mode, font=F(SANSB, 48), fill=ACC if 'HELD' in mode else SOFT)
        if cue['flips'] <= t < cue['lands']:
            y = VY + VH + 160
            for take, x, log in (('close_old', LX, olog), ('close_new', RX, nlog)):
                for k, fr in enumerate(range(113, 117)):
                    im = crop(take, fr)
                    xx = x + k * (280 + 60)
                    c.paste(im, (xx, y))
                    st = log[fr]['rivet']
                    dd.rectangle((xx - 2, y - 2, xx + im.width + 1, y + im.height + 1),
                                 outline=RING if (take == 'close_old' and st == 'IDLE') else RULE, width=5)
                    dd.text((xx, y + im.height + 8), f'tick {fr - FIGHT0} {st}', font=F(SANSB, 44),
                            fill=ACC if st == 'IDLE' else INK)
                RECTS['B10'].add((x, y, x + 4 * 340, y + 340))
        if t >= cue['pinned']:
            card(dd, (X0, VY + VH + 160, X1), 'Re-pinned after the swap · TEST-REPORT A9-2, P2', '“' + pin + '”',
                 on=True, fsize=44)
        return c

    pr, out = writer('B10', n)
    last, img = None, None
    for t in range(n):
        k = max(i for i, s in enumerate(segs) if s[0] <= t)
        s0, a, z = segs[k]
        src = a + 2 * (t - s0)
        mode = 'REAL SPEED · both takes, same frame'
        if src >= z:
            src = z
            mode = f'HELD FRAME · FIGHT tick {z - FIGHT0} (frame {z})'
        if k == 1:
            mode = 'HELD FRAME · and below: one frame per tick, ticks 3–6'
        state = (src, mode, cue['flips'] <= t < cue['lands'], cue['right'] <= t < cue['pinned'], t >= cue['pinned'])
        if state != last:
            img = compose(src, mode, t).tobytes(); last = state
        pr.stdin.write(img)
    pr.stdin.close(); pr.wait()
    (WORK / 'B10-masks.json').write_text(json.dumps(sorted(RECTS['B10'])))
    print('wrote', out, n, 'frames')


# ------------------------------------------------------------------ B11-B13 key lines
def code_then_frame(bid, title, blocks, keys, active_for, final_take, final_frame, final_mode, final_key):
    """Code states, then the game frame the code produced (HELD FRAME, play layout)."""
    b = beat(bid)

    def img(i):
        if keys[i - 1:i] == [final_key] if i else False:
            base = play_base(title, final_take, std_footer(final_take))
            return play_frame(base, final_take, final_frame, final_mode)
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, title)
        y = 280
        for path, a, z in blocks:
            y = label(d, (X0, y), 'SOURCE VIEW · verbatim at 1561260', f'godot/{path}:{a}-{z}') + 10
            y = code_box(d, (X0, y, X1, 0), path.split('/')[-1], code_lines('godot/' + path, a, z),
                         active=active_for(i, path), size=50) + 40
        footer(d, 'Code read from git show 1561260:<path>; nothing retyped. Highlights follow the narration.')
        return c
    CUR[0] = bid
    RECTS.setdefault(bid, set()).update({(PV['x'], PV['y'], PV['x'] + PV['w'], PV['y'] + PV['h']),
                                         (PX, 360, X1, 360 + 900)})
    staged(bid, keys, img)


def b11():
    def act(i, path):
        if path.endswith('utility_curves.gd'):
            return {0: (7, 8), 1: (11, 12)}.get(i, ())
        return (77,) if i == 2 else ()
    code_then_frame('B11', 'Key Lines · Curves and the Finisher',
                    [('ai/utility_curves.gd', 6, 12), ('fighter/rivet_brain.gd', 76, 77)],
                    ['inverse', 'finisher', 'watched'], act, 'low_hp_finisher', 145,
                    'HELD FRAME · FIGHT tick 35 (frame 145) · jab 0.97, the finisher', 'watched')


def b12():
    def act(i, path):
        return {0: (85, 86), 1: (101, 102), 2: (86, 102), 3: (90, 91)}.get(i, ())
    code_then_frame('B12', 'Key Lines · The Trade-off', [('fighter/rivet_brain.gd', 85, 103)],
                    ['jab', 'two', 'block', 'gate'], act, 'close_new', 113,
                    'HELD FRAME · FIGHT tick 3 (frame 113) · block 0.90', 'gate')


def b13():
    CUR[0] = 'B13'
    b = beat('B13'); n = nframes(b)
    title = b['shot']['panel']['title']
    code = code_lines('godot/fighter/rivet_brain.gd', 105, 117)
    cue = {k: round(ct(b, k) * FPS) for k, _ in b['shot']['anchors']}
    act = [((105, 106, 107, 108), 0), ((109, 110), cue['floor']), ((112,), cue['within']),
           ((113, 114, 115), cue['more'])]

    def code_img(active):
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, title)
        y = label(d, (X0, 280), 'SOURCE VIEW · verbatim at 1561260', 'godot/fighter/rivet_brain.gd:105-117') + 10
        code_box(d, (X0, y, X1, 0), 'rivet_brain.gd · the pick', code, active=active, size=54)
        footer(d, 'Code read from git show 1561260:godot/fighter/rivet_brain.gd. TIE = 0.02, IDLE_FLOOR = 0.1, '
                  'rng seeded 4242 (lines 17-19).')
        return c

    segs = [(cue['rare'], 700, 700, 'EXCERPT · FIGHT tick 590: Rivet rewinding'),
            (cue['walks'], 533, 573, 'REPLAY · real speed · Bolt holds A, ticks 423–462: walks away'),
            (cue['back'], 724, 764, 'REAL SPEED · Bolt holds D, ticks 614–653: walks back in'),
            (cue['leaves'], 764, 881, 'REAL SPEED · ticks 654–771'),
            (cue['tie'], 881, 881, 'HELD FRAME · FIGHT tick 771 (frame 881) · jab 0.60, ~cutlass 0.59, ties 1')]
    base = play_base(title, 'natural_tie', 'capture/natural_tie-4k60.mp4 (SHA-256 in CAPTURE.md). Bolt\'s only input: '
                     'two key holds through Input.parse_input_event (capture/natural_tie-inputs.jsonl). The route was '
                     'found by a headless sweep (evidence/runs/tie-search/SUMMARY.md); capture log = trial log.')

    def strip(c, d, f):
        y0 = PV['y'] + PV['h'] + 95
        x0, x1 = PV['x'], PV['x'] + PV['w']
        tk = lambda t: x0 + (x1 - x0) * t / 800
        d.rectangle((x0, y0, x1, y0 + 40), fill=(236, 232, 222))
        for a, z, k in ((423, 462, 'A'), (614, 653, 'D')):
            d.rectangle((tk(a), y0, tk(z), y0 + 40), fill=ACC)
            d.text((tk(a), y0 + 48), f'{k} held {a}–{z}', font=F(SANSB, 44), fill=ACC)
        d.text((x0, y0 + 48), 'Bolt input · FIGHT ticks 0–800', font=F(SANS, 44), fill=SOFT)
        t = f - FIGHT0
        d.line((tk(t), y0 - 12, tk(t), y0 + 52), fill=INK, width=6)
        if t >= 771:
            d.text((tk(771), y0 - 70), 'tie, tick 771', font=F(SANSB, 44), fill=ACC, anchor='ma')
    RECTS['B13'] = {(PV['x'], PV['y'], PV['x'] + PV['w'], PV['y'] + PV['h']), (PX, 360, X1, 1260)}
    WORK.mkdir(parents=True, exist_ok=True)
    (WORK / 'B13-masks.json').write_text(json.dumps(sorted(RECTS['B13'])))
    pr, out = writer('B13', n)
    last, img = None, None
    for t in range(n):
        if t < cue['rare']:
            active = max((a for a in act if a[1] <= t), key=lambda a: a[1])[0]
            key = ('code', active)
            if key != last:
                img = code_img(active).tobytes(); last = key
        else:
            k = max(i for i, s in enumerate(segs) if s[0] <= t)
            s0, a, z, lab = segs[k]
            src = a + 2 * (t - s0)
            mode = lab
            if src >= z:
                src = z
                if 'HELD' not in lab and z != a:
                    mode = f'HELD FRAME · FIGHT tick {z - FIGHT0} (frame {z})'
            key = ('play', src, mode)
            if key != last:
                img = play_frame(base, 'natural_tie', src, mode, strip).tobytes(); last = key
        pr.stdin.write(img)
    pr.stdin.close(); pr.wait()
    print('wrote', out, n, 'frames')


# ------------------------------------------------------------------ B14-B17 try
def term_rows(path, hi=()):
    rows = []
    for k, ln in enumerate(Path(path).read_text().rstrip('\n').splitlines()):
        col = TRED if ln.startswith('FAIL') else TGREEN if ln.startswith('PASS') else TYELLOW if ln.startswith('$') \
            else None
        rows.append((ln, col, k in hi))
    return rows


def b14():
    tree = subprocess.run(['git', '-C', str(REPO), 'ls-tree', '-r', '--name-only', '1561260', 'teach/starter',
                          'teach/solution'], capture_output=True, text=True, check=True).stdout.split()
    tree = [p for p in tree if not p.endswith('.uid') and '/scenes/' not in p]
    starter = [p.split('/', 2)[2] for p in tree if p.startswith('teach/starter/')]
    solution = [p.split('/', 2)[2] for p in tree if p.startswith('teach/solution/')]
    assert starter == solution, (set(starter) ^ set(solution))
    stubs = code_lines('teach/starter/utility_scorer.gd', 20, 39)

    def img(i):
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, 'Try It · The Starter')
        label(d, (X0, 280), 'git ls-tree 1561260', 'both projects')
        rows = [('teach/starter/   teach/solution/', TBLUE, False)] + \
               [(f'  {p}', TGREEN if p.startswith('tests/') else None, i == 0 and p.startswith('tests/'))
                for p in starter]
        terminal(d, (X0, 350, 1500, 1880), 'two projects · same file names · same tests', rows, size=40)
        label(d, (1580, 280), 'SOURCE VIEW · verbatim at 1561260', 'teach/starter/utility_scorer.gd:20-39')
        act = tuple(k for k, s in stubs if 'return 0.0' in s) if i >= 2 else \
            tuple(k for k, s in stubs if s.startswith('func')) if i == 1 else ()
        code_box(d, (1580, 350, X1, 0), 'utility_scorer.gd (starter) · Exercise 1', stubs, active=act, size=38)
        footer(d, 'The starter parses and runs with no solution code (CLAUDE.md, Ownership); the check file has the '
                  'same name in both projects.')
        return c
    staged('B14', ['five', 'zero', 'run'], img)


def b15():
    p = RUNS / 'ex1-starter-terminal.txt'
    lines = p.read_text().splitlines()
    ip = next(k for k, ln in enumerate(lines) if ln.startswith('PASS'))
    i1 = next(k for k, ln in enumerate(lines) if ln.startswith('FAIL'))
    fails = tuple(k for k, ln in enumerate(lines) if ln.startswith('FAIL'))
    last = len(lines) - 2

    def img(i):
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, 'Try It · The Check Fails')
        label(d, (X0, 280), 'RECORDED OUTPUT', 'evidence/runs/ex1-starter-terminal.txt, verbatim')
        hi = {0: (last,), 1: (ip,), 2: fails, 3: (i1,)}[i]
        terminal(d, (X0, 350, X1, 1930), 'teach/starter · test_ex1_considerations.gd', term_rows(p, hi), size=40)
        footer(d, 'Run fresh for this film through scripts/run-test.sh (CAPTURE.md). Exit 1.')
        return c
    staged('B15', ['range', 'every', 'first'], img)


def b16():
    p = RUNS / 'ex1-fix-starter-to-solution.diff'
    lines = p.read_text().splitlines()
    a0 = next(k for k, ln in enumerate(lines) if '## How badly' in ln)
    a1 = next(k for k, ln in enumerate(lines) if '# ---- provided' in ln)
    body = list(zip(range(a0 + 1, a1 + 2), lines[a0:a1 + 1]))
    find = lambda s: next(no for no, ln in body if s in ln)
    groups = {1: (find('inverse(s.wind'),), 2: tuple(range(find('if s.wind <= 0.0'), find('inverse(s.foe_hp') + 1)),
              3: tuple(range(find('if not s.foe_attacking_soon'), find('inverse(s.gap, 60.0') + 1)),
              4: (find('linear(s.gap, 200.0'), find('linear(s.gap, STRIKE_GAP')),
              5: tuple(range(find('## Response curves'), find('return 1.0 - linear') + 1))}
    half = (len(body) + 1) // 2
    cols = [body[:half], body[half:]]

    def img(i):
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, 'Try It · The Fix')
        label(d, (X0, 280), 'RECORDED DIFF · starter to solution', 'evidence/runs/ex1-fix-starter-to-solution.diff, '
              f'lines {a0 + 1}-{a1 + 1}, verbatim')
        fm = F(MONO, 36); lh = 52
        cw = (X1 - X0 - 60) // 2
        lay = [[(no, ln, wrap(d, ln.replace('\t', '    '), fm, cw - 90)) for no, ln in col] for col in cols]
        hmax = max(sum(len(p) for _, _, p in col) for col in lay)
        for k, col in enumerate(lay):
            x0 = X0 + k * (cw + 60)
            d.rounded_rectangle((x0, 350, x0 + cw, 350 + 60 + lh * hmax), radius=18, fill=TERM)
            y = 380
            for no, ln, parts in col:
                if no in groups.get(i, ()):
                    d.rectangle((x0 + 12, y - 4, x0 + cw - 12, y - 4 + lh * len(parts)), fill=TMARK)
                    d.rectangle((x0 + 12, y - 4, x0 + 22, y - 4 + lh * len(parts)), fill=TBLUE)
                colr = TGREEN if ln.startswith('+') else TRED if ln.startswith('-') else TTEXT
                for q, t in enumerate(parts):
                    d.text((x0 + 36 + (40 if q else 0), y), t, font=fm, fill=colr)
                    y += lh
        assert 350 + 60 + lh * hmax < 1900, ('diff too tall', hmax)
        footer(d, 'Diff of teach/starter/utility_scorer.gd against teach/solution/utility_scorer.gd at 1561260 '
                  '(CAPTURE.md). Red: the starter. Green: the solution.')
        return c
    staged('B16', ['retreat', 'finisher', 'block', 'pop', 'helpers'], img)


def b17():
    p = RUNS / 'ex1-solution-terminal.txt'
    cm = 'evidence/a9/step4/follow-through/challenge_v2_check.md'
    fail = Q('FAIL CHALLENGE: 399 action changes in 901 ticks, expected under 40', cm)
    ok = Q('PASS CHALLENGE: 37 action changes in 901 ticks (under 40)', cm)
    lim = Q('Adding a +0.08 persistence bonus in agent.gd reduces switching to 37 changes, though recovering wind past '
            '50 requires explicit state commitment rather than a score bonus alone', 'teach/REPORT.md')

    def img(i):
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, 'Try It · Pass, Then the Challenge')
        rows = term_rows(p, (len(p.read_text().splitlines()) - 2,) if i == 0 else ())
        if i == 0:
            label(d, (X0, 280), 'RECORDED OUTPUT', 'evidence/runs/ex1-solution-terminal.txt, verbatim')
            terminal(d, (X0, 350, X1, 1930), 'teach/solution · test_ex1_considerations.gd', rows, size=38)
        else:
            label(d, (X0, 280), 'RECORDED OUTPUT · excerpt', 'evidence/runs/ex1-solution-terminal.txt: first line '
                  'and last two, verbatim')
            terminal(d, (X0, 350, X1, 700), 'teach/solution · test_ex1_considerations.gd',
                     [rows[0], ('…', TMUTED, False)] + rows[-2:], size=40)
        if i >= 1:
            label(d, (X0, 790), "CLAUDE'S FOLLOW-THROUGH RUN", cm + ', verbatim')
            terminal(d, (X0, 860, X1, 1110), 'challenge · low_wind_retreat · before any bonus', [(fail, TRED, i in (1, 2))],
                     size=44)
            if i >= 3:
                terminal(d, (X0, 1150, X1, 1400), 'challenge · after a +0.08 persistence bonus in agent.gd (scorer path)',
                         [(ok, TGREEN, i == 3)], size=44)
        if i >= 4:
            card(d, (X0, 1460, X1), "teach/REPORT.md · Known Limits (Tharun)", '“' + lim + '”', on=True, fsize=44)
        footer(d, 'Target from the tutorial\'s challenge section (Tharun): fewer than 40 changes over 900 ticks, '
                  'without breaking Exercise 2.')
        return c
    staged('B17', ['challenge', 'target', 'bonus', 'never'], img)


# ------------------------------------------------------------------ B18 close
def b18():
    proves = ['each rule fires on the tick after its condition, through the real game loop (TEST-REPORT A9-3)',
              'the same seed replays the same fight (R5, test_slice)',
              'teaching checks fail on the starter for the right reason, pass on the solution (A9-5)']
    not_ = ['that anyone learns from it',
            'curve size: Exercise 1 checks direction, not magnitude (REPORT, Known Limits)',
            'no tryout: every teaching claim is a prediction (REPORT, A9-6d)']
    th = 'the technique · the brief · the objectives · the exercise designs · the tutorial · the debugging guide · ' \
         'the report · every in-play check, including the editor run (11 warnings)'
    cl = 'the brain · the overlay · the tests · the teaching code · the captures · this narration (approved by Tharun)'

    def img(i):
        c = canvas(); d = ImageDraw.Draw(c)
        header(d, 'What the Checks Prove')
        y = 300
        ya = card(d, (X0, y, 1880), 'PROVES', '\n'.join('· ' + s for s in proves), on=i == 0, fsize=44)
        yb = card(d, (1960, y, X1), "DOESN'T PROVE", '\n'.join('· ' + s for s in not_), on=i in (1, 2), fsize=44)
        y = max(ya, yb) + 40
        if i >= 3:
            y = card(d, (X0, y, X1), 'NEXT STEP', 'one real learner, working through Exercise 1 while someone '
                     'watches', on=i == 3, fsize=46) + 40
        if i >= 4:
            ya = card(d, (X0, y, 1880), 'THARUN', th, on=i == 4, fsize=44)
            yb = card(d, (1960, y, X1), 'CLAUDE', cl, on=i == 5, fsize=44)
            y = max(ya, yb) + 40
        if i >= 6:
            d.text((X0, y), 'revision shown: 1561260 (game and teaching code)', font=F(SANSB, 60), fill=ACC)
        footer(d, 'Sources: TEST-REPORT A9-3, A9-5, A9-6d, A9-8, A9-9; teach/REPORT.md; SOURCES.md A9; CLAUDE.md '
                  'Ownership. Who did what is as SOURCES.md records it.')
        return c
    staged('B18', ['dont', 'tryout', 'next', 'who', 'claude', 'rev'], img)


BUILD = {'B02': b02, 'B03': b03, 'B04': b04, 'B05': lambda: gameplay('B05'), 'B06': lambda: gameplay('B06'),
         'B07': lambda: gameplay('B07'), 'B08': lambda: gameplay('B08'), 'B09': lambda: gameplay('B09'),
         'B10': b10, 'B11': b11, 'B12': b12, 'B13': b13, 'B14': b14, 'B15': b15, 'B16': b16, 'B17': b17,
         'B18': b18}

if __name__ == '__main__':
    todo = list(BUILD) if sys.argv[1:] == ['all'] else sys.argv[1:]
    for bid in todo:
        print('building', bid)
        BUILD[bid]()
