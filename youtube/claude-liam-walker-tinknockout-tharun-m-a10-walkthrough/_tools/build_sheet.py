#!/usr/bin/env python3
"""Author beat_sheet.json for the Tin Knockout Assignment 10 walkthrough film (walker mode, godot-waikthrough).

Narration: read verbatim from SCRIPT.md, so the beat sheet cannot drift from the text Tharun approves.
Game shown: source revision 2c48f55; every shown code path is asserted unchanged between the working tree and
2c48f55. Every play segment's frames come from the driver's own logs of that capture (_tools/takes.py), never typed
in by hand. Re-running keeps measured audio fields for beats whose narration did not change.
Modelled on the A9 film's _tools/build_sheet.py.
"""
import json, re, subprocess
from pathlib import Path
from takes import ev, tick_frame, first_tick, n_frames, CAP

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
SLUG = 'claude-liam-walker-tinknockout-tharun-m-a10-walkthrough'
TITLE = 'Tin Knockout, Final Walkthrough'
REV = '2c48f55'
MAIN, RELAUNCH = 'main2', 'relaunch2'

for f in ['godot', 'teach', 'scripts']:
    s = subprocess.run(['git', '-C', str(REPO), 'diff', '--quiet', REV, '--', f])
    assert s.returncode == 0, f + ' differs from ' + REV


def narration():
    out, cur = {}, None
    for ln in (REEL / 'SCRIPT.md').read_text().splitlines():
        m = re.match(r'### (B\d\d) ', ln)
        if m:
            cur = m[1]; out[cur] = []
        elif ln.startswith('## ') or ln.startswith('---'):
            cur = None
        elif cur and ln.startswith('> '):
            out[cur].append(ln[2:].strip())
    return {k: ' '.join(v) for k, v in out.items()}


N = narration()
assert sorted(N) == [f'B{i:02d}' for i in range(18)], sorted(N)
V = {'engine': 'kokoro', 'voice': 'am_onyx'}
PROV = ('Composite of real engine captures (Movie Maker, 4K60) and recorded files, built by _tools/make_media.py; '
        'labels name the provenance of every embedded image.')
CAPLABEL = 'MOVIE MAKER CAPTURE · SCRIPTED INPUT, not a playtest · game source ' + REV + ' · 4K60 · scratch save folder'


def est(bid, extra=4.0):
    return round(len(N[bid].split()) / 190 * 60 + extra, 1)


def play(bid, act, role, title, segs, phrases, **panel):
    """segs: [anchor_key or None, take, first movie frame, last movie frame, label]. Each segment plays its frames
    at real speed (every second frame of the 60 fps capture at 30 fps) from its cue, then holds its last frame,
    labelled HELD FRAME, until the next cue."""
    for s in segs:
        assert 0 <= s[2] <= s[3] < n_frames(s[1]), (bid, s, n_frames(s[1]))
    show = [{'at': (k or '0.00'), 'event': f'{lab}: {t} frames {a}-{b}'} for k, t, a, b, lab in segs]
    return {'beat_id': bid, 'act': act, 'role_note': role, 'narration_text': N[bid],
            'shot': {'type': 'STILL', 'source': 'own', 'motion': 'hold', 'treatment': 'none',
                     'evidence_media': f'media/{bid}.mp4', 'show': show, 'anchors': [list(p) for p in phrases],
                     'panel': dict(kind='play', title=title, take=segs[0][1], segs=segs, caption=CAPLABEL, **panel),
                     'note': PROV},
            'estimated_duration_s': est(bid), **V}


def remotion(bid, act, role, pattern, props, event, motion='hold', **extra):
    return {'beat_id': bid, 'act': act, 'role_note': role, 'narration_text': N[bid],
            'shot': {'type': 'GRAPHIC', 'source': 'remotion', 'motion': motion,
                     'show': [{'at': '0.10', 'event': event}],
                     'remotion': {'pattern': pattern, 'props': props}},
            'estimated_duration_s': est(bid, 3.0), **V, **extra}


# ------------------------------------------------------------------------------------------ frames from the logs
M = MAIN
m_prop = ev(M, 'prop room open'); m_space = ev(M, 'Space: drop'); m_esc = ev(M, 'Esc: back to the title')
m_intro = ev(M, 'round 1 INTRO'); m_f0 = tick_frame(M, 0)
m_cork = ev(M, r'HP rivet 100\.0 -> 90\.0'); m_block1 = ev(M, 'HIT rivet .* blocked true')
m_jab1 = ev(M, 'HIT bolt jab blocked false'); m_f3 = ev(M, r'F3 pressed .*on')
m_ret = tick_frame(M, first_tick(M, 'retreating true')); m_mistake = ev(M, 'the mistake begins')
m_empty = ev(M, 'Bolt EMPTY'); m_r6 = ev(M, 'R6:'); m_r6hit = ev(M, r'HIT rivet jab blocked false -> bolt')
m_f2off = ev(M, r'F2 pressed .*off'); m_pause = ev(M, 'paused: pause menu'); m_resume = ev(M, 'Resume: fight continues')
m_corkr = ev(M, r'HP rivet 48\.0 -> 33\.0')
m_rwalk = next(int(l.split()[5]) for l in (CAP / M / 'ticks.txt').read_text().splitlines()
               if int(l.split()[5]) > m_corkr + 40 and '| rivet WALK' in l)   # Rivet walks back in
m_ko = ev(M, 'K.O.: winner bolt'); m_title = ev(M, 'Esc on K.O.'); m_quit = ev(M, 'Quit focused'); m_last = n_frames(M) - 1

R = 'restart'
r_intro = ev(R, 'round 1 INTRO'); r_ret = ev(R, 'Rivet retreating'); r_pause = ev(R, 'paused: pause menu')
r_restart = ev(R, 'Restart round'); r_f0 = tick_frame(R, 0, 2); r_title = ev(R, 'Quit to title')

X = 'extras'
x_f1 = ev(X, 'F1: hitboxes on'); x_m = ev(X, 'M: music off'); x_n = ev(X, 'N: effects off')
x_mn = ev(X, 'M, N: music and effects back on'); x_sw = ev(X, 'Bolt swings the cutlass')
x_blk = ev(X, 'HIT bolt cutlass blocked true'); x_ko = ev(X, 'K.O.: winner rivet'); x_r = ev(X, 'R: rematch')
x_f0 = tick_frame(X, 0, 2); x_title = ev(X, 'Quit to title')

B = []
B.append(remotion('B00', 'ASK', 'COLD OPEN / walker B00 — ClaudeComposerAsk. Illustrative reconstruction, not a '
                  'transcript.', 'ClaudeComposerAsk', {
    'greeting': 'Hola, Liam',
    'topic': 'WALKER · FINAL PROJECT · ASSIGNMENT 10',
    'segment': 'walker-tinknockout-tharun-m',
    'command': ('Please use Walker to convert my game design document about tin wind-up toys boxing in an empty '
                'goldfish bowl into a finished, playable Godot game: a title and pause menu, a saved best time, a 3D '
                'prop room, a frame-data overlay, and a macOS build.'),
    'runningText': 'reading the brief…',
    'output': [
        '■ walker-tinknockout-tharun-m  ·  Godot 4.7.2  ·  Forward+  ·  ' + REV,
        '  title + pause menus  ·  best time saved  ·  prop room  ·  F3  ·  macOS export',
        '  RECONSTRUCTED PROMPT — illustrative, not a transcript']},
    'composer types the reconstructed Walker ask; output lines land', motion='type-on'))
B.append(remotion('B01', 'BLUF', 'walker B01 — what was built; the correction is the export claim: this Mac only.',
                  'BrutalistHesitantWriter', {
    'text': 'Tin Knockout, finished:\none round against Rivet,\na best time that survives a restart,\na Mac build for everyone.',
    'triggerWords': 'everyone', 'replacementWords': 'this Mac only',
    'charMs': 10, 'mistakeRate': 2, 'hesitateBetween': 4, 'seed': SLUG,
    'face': 'serif', 'fontSize': 120, 'lineSpacing': 2.2, 'align': 'left', 'ink': '#2b2118'},
    'writer types the overview; "everyone" is struck and corrected to "this Mac only"', lead_silence_s=0.8))

B.append(play('B02', 'SHOW', 'Launch: the title with no best (scratch save folder), focus on Start fight.',
              'Launch', [[None, M, 0, 150, 'REAL SPEED · launch: title, Start fight focused, "No best yet"']], []))
B.append(play('B03', 'SHOW', 'Prop room: A3 props, A5 painted tin, the A10 key drop; Esc back with focus kept.',
              'The Prop Room', [
    [None, M, 150, m_prop + 10, 'REAL SPEED · Down, Enter: the prop room'],
    ['drops', M, m_prop + 10, m_space - 2, 'REAL SPEED · the key falls and rests: bottom 0.7486 m, lid 0.75 m, asleep'],
    ['again', M, m_space - 2, m_esc - 4, 'REAL SPEED · Space: it drops again, the same rest'],
    ['escape', M, m_esc - 4, m_esc + 60, 'REAL SPEED · Esc: the title, Prop room focused']],
    [['drops', 'It drops from one point six metres'], ['again', 'Space drops it again'], ['escape', 'Escape goes back']]))
B.append(play('B04', 'SHOW', 'Start, F2 during the intro, the opening cork (A2 art and sound).', 'Start Fight', [
    [None, M, m_esc + 60, m_f0 + 20, 'REAL SPEED · Up, Enter: ROUND 1; F2 on during the intro'],
    ['cork', M, m_f0 + 20, m_cork + 40, "REAL SPEED · Bolt's cork lands on tick 26: Rivet 100 to 90"]],
    [['cork', 'Bolt opens with the cork pop-gun']]))
B.append(play('B05', 'SHOW', 'The core loop: spend wind; block, then punish recovery; A7 jab clip; A6 bursts.',
              'The Core Loop', [
    [None, M, m_cork + 40, m_block1 + 20, 'REAL SPEED · Rivet walks in and swings; Bolt blocks (tick 81)'],
    ['clip', M, m_block1 + 20, m_jab1 + 30, "REAL SPEED · Bolt's jab lands in Rivet's recovery (tick 99)"],
    ['dial', M, m_jab1 + 30, m_f3 - 5, 'REAL SPEED · the same exchange four more times; Rivet 83 to 55']],
    [['clip', 'That jab is the assignment seven clip'], ['dial', 'Rivet keeps swinging']]))
B.append(play('B06', 'SHOW', 'The failure: Bolt spends his last wind and stalls EMPTY in reach; R6 punishes it.',
              'Failure: EMPTY, and R6', [
    [None, M, m_f3 - 5, m_mistake - 2, 'REAL SPEED · F3 on (tick 300); Rivet below 25 wind: retreating'],
    ['seven', M, m_mistake - 2, m_r6 - 1, "REAL SPEED · Bolt's last jab with 7 wind lands; he stalls EMPTY"],
    ['rule', M, m_r6, m_r6, 'HELD FRAME · tick 370: Bolt EMPTY in reach; jab 0.97 over retreat'],
    ['hits', M, m_r6, m_r6hit + 50, 'REAL SPEED · the hit on tick 374: Bolt 90.4 to 79.9, knocked down']],
    [['seven', 'Bolt has seven wind left'], ['rule', 'So the new rule, R6'], ['hits', 'Rivet hits, for half again']]))
B.append(play('B07', 'SHOW', 'Pause menu by keyboard; F2 off first because its panel covers the banners.',
              'Pause Menu', [
    [None, M, m_f2off - 20, m_pause - 4, 'REAL SPEED · F2 off on tick 440: its panel covers the centre banners'],
    ['escape', M, m_pause - 4, m_resume - 2, 'REAL SPEED · Esc: PAUSED; Resume focused'],
    ['enter', M, m_resume - 2, m_resume + 20, 'REAL SPEED · Enter: the fight picks up on the next tick']],
    [['escape', 'Escape: the pause menu'], ['enter', 'Enter, and the fight picks up']]))
B.append(play('B08', 'SHOW', 'Recovery is the core loop: rewind (A5 tint, A7 key clip, A6 steam), the cork on a '
              'rewinding Rivet, then block and jab to the end.', 'Recovery', [
    [None, M, m_resume + 20, m_corkr - 30, 'REAL SPEED · Bolt rewinds at 0 wind: tint, key, steam; Rivet backs off'],
    ['cork', M, m_corkr - 30, m_corkr + 40, 'REAL SPEED · the cork catches Rivet mid-rewind: 48 to 33'],
    ['back', M, m_rwalk - 48, m_ko - 60, 'REAL SPEED · Rivet ends his rewind, walks back in; block, jab, block, jab']],
    [['cork', 'So Bolt spends thirty on a cork'], ['back', 'Rivet walks back in']]))
B.append(play('B09', 'SHOW', 'The K.O., the new best written at the K.O. tick, the title best, a real quit.',
              'K.O. and the Best Time', [
    [None, M, m_ko - 60, m_ko + 90, 'REAL SPEED · K.O. on tick 889: BOLT WINS, NEW BEST! 14.83 s'],
    ['escape', M, m_title - 10, m_title + 60, 'REAL SPEED · Esc: the title reads "Fastest win: 14.83 s"'],
    ['quit', M, m_quit - 60, m_last, 'REAL SPEED · Down, Down, Quit, Enter: the process ends (last frame)']],
    [['escape', 'Escape: the title now reads'], ['quit', 'Down, down, Quit, Enter']]))
B.append(play('B10', 'SHOW', 'Relaunch with the same scratch folder: the best survives.', 'Relaunch', [
    [None, RELAUNCH, 0, 240, 'REAL SPEED · a new launch, same scratch folder: "Fastest win: 14.83 s"']], [],
    files=['evidence/runs/capture/' + MAIN + '/save-after.txt']))
B.append(play('B11', 'SHOW', 'Two bad save files, each launched once: corrupt and newer.', 'Two Bad Save Files', [
    [None, 'save_corrupt', 0, ev('save_corrupt', 'title reads'), 'REAL SPEED · a cut-off file: orange warning, no best'],
    ['newer', 'save_newer', 0, ev('save_newer', 'title reads'), 'REAL SPEED · a version-2 file: warning, saving off']],
    [['newer', 'Second, a file from a newer version']],
    files=['evidence/runs/savecases-before.txt', 'evidence/runs/capture/save_newer/savecase-file.txt']))
B.append(play('B12', 'SHOW', 'The A10 round reset: Restart round clears the retreat and restores the guard.',
              'Round Reset', [
    [None, R, r_ret + 20 - 378, r_ret + 20, 'REAL SPEED · Bolt only blocks until Rivet retreats (wind 13.1)'],
    ['restart', R, r_pause - 4, r_restart + 2, 'REAL SPEED · Esc, Down, Restart round'],
    ['walks', R, r_f0 - 2, r_f0 + 90, 'REAL SPEED · FIGHT: retreating false, advance 0.50; Rivet walks in'],
    ['notice', R, r_restart + 2, r_f0 - 2, "REPLAY · real speed · the new intro: the overlay still shows the old scores"],
    ['title', R, r_title - 88, r_title + 24, 'REAL SPEED · paused (Esc at frame 899); Down, Down, Enter: Quit to title']],
    [['restart', 'Escape, Restart round'], ['walks', 'so Rivet walks straight in'],
     ['notice', 'One thing to notice'], ['title', 'Then Escape, Quit to title']]))
B.append(play('B13', 'SHOW', 'The keys the main take never pressed, a second failure (Rivet wins) and a rematch.',
              'A Second Loss, and a Rematch', [
    [None, X, x_f1 - 30, x_m - 4, 'REAL SPEED · F1: hit and hurt boxes'],
    ['m', X, x_m - 2, x_n - 4, 'REAL SPEED · M: MUSIC OFF (game sound up)'],
    ['n', X, x_n - 4, x_mn - 12, 'REAL SPEED · N: EFFECTS OFF'],
    ['back', X, x_mn - 6, x_sw - 2, 'REAL SPEED · M, N: both back on'],
    ['cutlass', X, x_sw - 2, x_blk + 40, "REAL SPEED · Bolt's cutlass into Rivet's block: 100 to 97.4"],
    ['stops', X, x_ko - 120, x_ko + 120, 'EXCERPT · real speed · Bolt passive; Rivet K.O.s him: RIVET WINS, no time'],
    ['r', X, x_r, x_f0 + 30, 'REAL SPEED · R: ROUND 1 again'],
    ['title', X, x_title - 10, x_title + 80, 'REAL SPEED · Quit to title: "Fastest win: 14.83 s"']],
    [['m', 'M mutes the music'], ['n', 'N mutes the effects'], ['back', 'And both come back'],
     ['cutlass', 'Bolt swings the cutlass once'], ['stops', 'Then the script stops defending'],
     ['r', "R, and it's round one again"], ['title', 'Back at the title']]))
if (CAP / 'export/encode.txt').exists():
    B.append(play('B14', 'SHOW', 'The exported app, launch only, no input: same best from the same scratch folder.',
                  'The Export', [[None, 'export', 0, n_frames('export') - 1,
                                  'EXPORTED BUILD · launch only, no input · not Tharun\'s play check']], [],
                  caption_override='EXPORTED APP · TinKnockout.zip sha256 f60de182… · built from ' + REV
                                   + ' · binary + pack unchanged, 4K window override.cfg · Movie Maker 4K60 · NO INPUT · scratch save folder'))
else:
    raise SystemExit('export take missing: drop B14 from SCRIPT.md first')

B.append(remotion('B15', 'VERDICT', 'VERDICT — seen working / tested, not shown / built, not played / not tested / '
                  'not built.', 'ClaudeVerdictArtifact', {
    'artifactTitle': 'walker-tinknockout-tharun-m · Assignment 10',
    'artifactHeading': 'VERDICT · game source ' + REV,
    'brandLabel': 'WALKER · GODOT 4.7.2 · FINAL PROJECT',
    'artifactLines': [
        'SEEN WORKING  keyboard menus · key drop · F1 F2 F3 · pause, restart, quit · mute keys',
        'SEEN WORKING  R6 punishes EMPTY · round reset · a win and a loss · best after relaunch · 2 bad saves',
        'TESTED, NOT SHOWN  unwritable save · F3 changes nothing (6/0) · 34 runs, 0 unexpected',
        "BUILT, NOT PLAYED  macOS export: launch only · Tharun's play pending",
        "NOT TESTED  whether Rivet is fair and fun: Tharun's check",
        'NOT BUILT  six nights · five more opponents · story']},
    'verdict artifact lines land'))
B.append(remotion('B16', 'YOUR_TURN', 'YOUR TURN — the open design question (CHANGE-BRIEF revision 3) as a Walker '
                  'prompt, prediction first; Liam signs off before the locked outro.', 'ClaudeComposerAsk', {
    'greeting': 'Your turn.',
    'topic': 'WALKER · YOUR TURN',
    'segment': 'one bounded change',
    'command': ("Please use Walker to change one rule in walker-tinknockout's Rivet: when Bolt is EMPTY just out of "
                'reach, and Rivet has wind for a jab, step in and jab. Prove it with a test that fails on the current '
                'brain, and keep R1 to R6 green.'),
    'runningText': 'over to you…',
    'output': [
        '■ predict first: should he step in, or is that too cruel?',
        '■ ./scripts/run-test.sh <your_test>.gd 60',
        '  SOURCE     game at revision ' + REV,
        '  NARRATION  written by Claude · approved by Tharun as drafted, 2026-12-18',
        '  VOICE      Liam — Kokoro am_onyx, AI text-to-speech']},
    'composer types the suggested prompt; check and credits land', motion='type-on'))
B.append({'beat_id': 'B17', 'act': 'OUTRO', 'kind': 'outro_voice',
          'role_note': 'OUTRO-LOCK — exact title, @NikBearBrown, slug-seeded mascot. Spoken, never scored; 1.0 s '
                       'silent tail.',
          'narration_text': N['B17'],
          'shot': {'type': 'GRAPHIC', 'source': 'remotion', 'motion': 'hold',
                   'show': [{'at': '0.10', 'event': 'locked title card'}],
                   'remotion': {'pattern': 'ClaudeTitleOutro', 'props': {'title': TITLE, 'slug': SLUG, 'handle': '@NikBearBrown'}}},
          'estimated_duration_s': 5, **V})
assert N['B17'] == TITLE + '. At Nik Bear Brown.', N['B17']

# anchors must be in the narration, in order
for b in B:
    t = ' '.join(b['narration_text'].split()).lower()
    pos = -1
    for k, p in b['shot'].get('anchors', []):
        i = t.find(p.lower())
        assert i > pos, (b['beat_id'], p)
        pos = i

# keep measured fields when narration unchanged
old = {}
p = REEL / 'beat_sheet.json'
if p.exists():
    for b in json.loads(p.read_text()).get('beats', []):
        old[b['beat_id']] = b
KEEP = ('actual_duration_s', 'audio_file', 'voice_duration_s', 'lead_silence_baked', 'outro_tail_s',
        'render_duration_s', 'build')
for b in B:
    o = old.get(b['beat_id'])
    if o and o.get('narration_text') == b['narration_text'] and 'audio_file' in o:
        for k in KEEP:
            if k in o:
                b[k] = o[k]
        if 'cue_times' in o['shot']:
            b['shot']['cue_times'] = o['shot']['cue_times']
        if 'remotion' in b['shot'] and 'remotion' in o['shot']:
            d = o['shot']['remotion']['props'].get('durationSeconds')
            if d:
                b['shot']['remotion']['props']['durationSeconds'] = d
            if 'rendered' in o['shot']['remotion']:
                b['shot']['remotion']['rendered'] = o['shot']['remotion']['rendered']

meta = {
    'title': TITLE, 'slug': SLUG, 'topic': 'WALKER · FINAL PROJECT · ASSIGNMENT 10', 'kind': 'godot-walkthrough',
    'playlist': 'Walker', 'brand': 'claude-liam', 'audience': 'CSYE 7270 reviewers and Walker users',
    'register': 'Teardown', 'engine': 'kokoro', 'voice': 'am_onyx', 'voice_kokoro': 'am_onyx', 'palette': 'claude',
    'style_preset': 'claude', 'aspect_ratio': '16:9', 'captions': False, 'channel_title': '@NikBearBrown',
    'channel': '@NikBearBrown', 'presenter': 'Liam (in for Bear)', 'persona': 'Liam (in for Bear)',
    'episode_id': 'walker-tinknockout-tharun-m-a10-walkthrough', 'mode': 'walker',
    'game': {'name': 'walker-tinknockout-tharun-m', 'revision': REV, 'godot_path': 'godot',
             'engine_version': '4.7.2.stable.official.ed1daf0bf', 'renderer': 'Forward+ (Vulkan/MoltenVK)',
             'build_id': '873ac08cf3bc4daf1ac8c4b1dfed7caf59c7643e2e6c789d17c3207dcdd2e4a8'},
    'student': 'Tharun Maheswararao', 'course': 'CSYE 7270 Fall 2026 · Assignment 10',
    'fps': 30,   # footage reel at 30 fps (master_check reads this)
    'narration_author': 'Claude (AI-written v2, 2026-12-18); approved as drafted by Tharun 2026-12-18 ("Approve as drafted", in the Film 1 Claude Code session); all four ⟨TH⟩ defaults stand; the rendered film is not yet watched by Tharun',
    'note': ('Walker-mode godot-waikthrough film of the finished game. Game shown: source ' + REV + '. Movie Maker '
             'captures with scripted input (Input.parse_input_event only, an autoload driver added to a git-archive '
             'copy) and one capture of the exported app with no input. B00 is an illustrative reconstruction.'),
}
if p.exists():
    m0 = json.loads(p.read_text()).get('metadata', {})
    if 'build' in m0:
        meta['build'] = m0['build']
p.write_text(json.dumps({'metadata': meta, 'beats': B}, indent=1, ensure_ascii=False) + '\n')
print('wrote', p, len(B), 'beats,', sum(len(b['narration_text'].split()) for b in B), 'words,',
      round(sum(b['estimated_duration_s'] for b in B), 1), 's estimated')
