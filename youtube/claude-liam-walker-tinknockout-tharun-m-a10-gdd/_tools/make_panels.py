#!/usr/bin/env python3
"""Build the four evidence panels the beat sheet embeds (Pillow; run with the toolkit venv).

Every line of text is READ FROM GIT at a named revision (`git show <rev>:<path>`), never retyped.
Where a panel shows a subset, it selects whole lines by their exact text and asserts each was found.
Outputs (gitignored, hashed in gdd-evidence.json): media/panels/<name>.png, 2800 x 1000.

  ledger    B18  README.md pitch-ledger table (HEAD), rows redrawn, outcome column verbatim
  audit1    B22  evidence/a10/audit/restart_carryover_v2.log (HEAD), table + attack order, verbatim
  probe     B29  evidence/a10/save/json-float-roundtrip.txt (HEAD), verbatim
  export    B30  evidence/a10/export/*.log (HEAD), one verbatim line per step
"""
import re, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
HEAD = 'e29ac3c'
FONTS = REPO.parent / '_brutalist' / 'runtime' / 'fonts'
SERIF = str(FONTS / 'EB_Garamond/static/EBGaramond-Medium.ttf')
SANS = str(FONTS / 'Inter/static/Inter_28pt-Regular.ttf')
SANS_B = str(FONTS / 'Inter/static/Inter_28pt-Medium.ttf')
MONO = str(FONTS / 'PT_Mono/PTMono-Regular.ttf')
W, H = 2800, 1000
PAGE, INK, SOFT, ACCENT, RULE = '#FFFDF8', '#2B2118', '#5E5144', '#B5522F', '#D8CFBF'
OUT = REEL / 'media' / 'panels'


def show(path, rev=HEAD):
    return subprocess.run(['git', '-C', str(REPO), 'show', f'{rev}:{path}'], capture_output=True, text=True,
                          check=True).stdout


def pick(text, starts):
    lines = text.splitlines()
    out = []
    for s in starts:
        hit = [l for l in lines if l.startswith(s)]
        assert hit, f'not found: {s!r}'
        out.append(hit[0])
    return out


def canvas():
    im = Image.new('RGB', (W, H), PAGE)
    return im, ImageDraw.Draw(im)


def font(p, s):
    return ImageFont.truetype(p, s)


def fit(d, text, path, size, width):
    while size > 20 and d.textlength(text, font=font(path, size)) > width:
        size -= 1
    return font(path, size)


def ledger():
    md = show('README.md')
    sec = md.split('## Pitch ledger', 1)[1].split('\n## ', 1)[0]
    rows = [l for l in sec.splitlines() if re.match(r'\| \d \|', l)]
    assert len(rows) == 5, rows
    im, d = canvas()
    d.text((60, 40), 'A8 pitch, "Will exist"  →  A10 outcome', font=font(SERIF, 64), fill=INK)
    y = 135
    for r in rows:
        c = [x.strip() for x in r.strip('|').split('|')]
        n, item, outcome = c[0], c[1].replace('`', ''), c[2].replace('**', '')
        d.line((60, y, W - 60, y), fill=RULE, width=3)
        d.text((60, y + 30), n, font=font(SERIF, 70), fill=ACCENT)
        d.text((150, y + 36), item, font=fit(d, item, SANS, 46, 1560), fill=INK)
        d.text((1780, y + 36), outcome, font=fit(d, outcome, SANS_B, 46, 960), fill=INK)
        y += 150
    d.line((60, y, W - 60, y), fill=RULE, width=3)
    d.text((60, y + 20), 'Redrawn from README.md "Pitch ledger" at e29ac3c: columns 1–3 verbatim, code formatting and bold removed',
           font=font(SANS, 32), fill=SOFT)
    return im


def mono_block(title, lines, note, accent_rows=()):
    im, d = canvas()
    d.text((60, 36), title, font=font(SERIF, 60), fill=INK)
    width = W - 120
    size = 44
    longest = max(lines, key=len)
    f = fit(d, longest, MONO, size, width)
    lh = int(f.size * 1.32)
    y = 140
    for i, l in enumerate(lines):
        if i in accent_rows:
            d.rectangle((48, y - 6, W - 48, y + lh - 6), fill='#F2E5D8')
        d.text((60, y), l, font=f, fill=INK)
        y += lh
    d.text((60, H - 70), note, font=font(SANS, 32), fill=SOFT)
    return im


def audit1():
    log = show('evidence/a10/audit/restart_carryover_v2.log')
    lines = pick(log, ['run      |', 'FRESH    |', 'REMATCH  |', 'RESTART  |', 'attack order',
                       '  FRESH    ["jab@', '  REMATCH  ["jab@', '  RESTART  ["jab@'])
    return mono_block('Audit 1 · restart_carryover.gd on the a9 brain', lines,
                      'Verbatim from evidence/a10/audit/restart_carryover_v2.log (rev e305253 run; file at e29ac3c)',
                      accent_rows=(2, 3, 6, 7))


def probe():
    txt = show('evidence/a10/save/json-float-roundtrip.txt')
    lines = txt.rstrip('\n').splitlines()
    wrapped = []
    for l in lines:          # wrap long comment lines at a word boundary, text unchanged
        while len(l) > 96:
            cut = l.rfind(' ', 0, 96)
            wrapped.append(l[:cut]); l = '    ' + l[cut + 1:]
        wrapped.append(l)
    return mono_block('Run 2 probe · JSON round trip of every tick time', wrapped,
                      'Verbatim from evidence/a10/save/json-float-roundtrip.txt at e29ac3c (long lines wrapped)',
                      accent_rows=tuple(i for i, l in enumerate(wrapped) if 'not round-tripping' in l))


def export():
    ev = 'evidence/a10/export/'
    pack = show(ev + 'pack-listing.txt').rstrip().splitlines()[-1].strip()
    nt = show(ev + 'export-release-no-templates.log')
    nt1 = pick(nt, ['No export template found'])[0]
    nt2 = pick(nt, ['Cannot export for universal or arm64'])[0]
    ntx = pick(nt, ['export-release exit'])[0]
    fin = show(ev + 'export-release-final.log')
    finx = pick(fin, ['export exit'])[0]
    sha = show(ev + 'TinKnockout-final.zip.sha256').splitlines()[0]
    hl = show(ev + 'exported-headless-run-final.log')
    hlx = pick(hl, ['exit '])[0]
    steps = [
        ('1  --export-pack, no templates', pack),
        ('2  --export-release, no templates', f'{nt1}  ·  {ntx}'),
        ('   …and the same log already says', nt2.split('. Enable')[0] + '.'),
        ('3  release, templates installed', pick(show(ev + 'export-release-v1-etc2-astc-off.log'), ['Cannot export for universal or arm64'])[0].split('. Enable')[0] + '.'),
        ('4  release from 2c48f55', (finx + '  ·  ' if finx else '') + sha.split()[0]),
        ('5  exported binary, headless 300 frames', hlx),
    ]
    im, d = canvas()
    d.text((60, 36), 'The export, step by step (log lines read from Git)', font=font(SERIF, 60), fill=INK)
    y = 150
    for i, (a, b) in enumerate(steps):
        d.text((60, y), a, font=font(SANS_B, 40), fill=ACCENT if i in (2, 3) else INK)
        d.text((60, y + 54), b, font=fit(d, b, MONO, 38, W - 120), fill=INK)
        y += 132
    d.text((60, H - 64), 'Steps 1–2: 92c2bba · step 3: export-release-v1-etc2-astc-off.log · steps 4–5: 2c48f55 export, 734b59d/e29ac3c records',
           font=font(SANS, 30), fill=SOFT)
    return im


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    want = sys.argv[1:] or ['ledger', 'audit1', 'probe', 'export']
    for n in want:
        im = globals()[n]()
        p = OUT / f'{n}.png'
        im.save(p)
        print('wrote', p.relative_to(REEL))


if __name__ == '__main__':
    main()
