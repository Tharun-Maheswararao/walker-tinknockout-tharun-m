#!/usr/bin/env python3
"""Author beat_sheet.json for the Tin Knockout Assignment 9 utility-AI film (walker mode).

Narration: read verbatim from SCRIPT.md (v1, written by Claude, approved by Tharun as is on 2026-12-12), so the
beat sheet cannot drift from the approved text. Code and teaching projects shown: revision 1561260. Every shown
code path is asserted unchanged between the working tree and 1561260, and every excerpt is read from
`git show 1561260:<path>`. Re-running keeps measured audio fields for beats whose narration did not change.
Modelled on the A7 film's _tools/build_sheet.py.
"""
import json, re, subprocess
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
SLUG = 'claude-liam-walker-tinknockout-tharun-m-a9-utility-ai'
TITLE = 'Tin Knockout, Utility AI'
REV = '1561260'
OLD = 'ce488bd'

CODE = ['godot', 'teach/starter', 'teach/solution', 'scripts']
for f in CODE:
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
assert sorted(N) == [f'B{i:02d}' for i in range(22)], sorted(N)
V = {'engine': 'kokoro', 'voice': 'am_onyx'}
PROV = ('Composite of real files, recorded output and real engine captures, built by _tools/make_media.py; labels '
        'name the provenance of every embedded image.')


def own(bid, act, role, title, kind, show, anchors, est, **panel):
    return {'beat_id': bid, 'act': act, 'role_note': role, 'narration_text': N[bid],
            'shot': {'type': 'STILL', 'source': 'own', 'motion': 'hold', 'treatment': 'none',
                     'evidence_media': f'media/{bid}.mp4', 'show': show, 'anchors': anchors,
                     'panel': dict(kind=kind, title=title, **panel), 'note': PROV},
            'estimated_duration_s': est, **V}


def play(bid, role, title, take, segs, est, **panel):
    """segs: [anchor_key or None, take, first movie frame, last movie frame, label]. Each segment plays its frames
    at real speed (every second frame of the 60 fps capture at 30 fps) from its cue, then holds its last frame,
    labelled HELD FRAME, until the next cue."""
    anchors = [[k, p] for k, p in panel.pop('phrases')]
    show = [{'at': (k or '0.00'), 'event': f'{lab}: {t} frames {a}-{b}'} for k, t, a, b, lab in segs]
    return own(bid, 'SHOW', role, title, 'play', show, anchors, est, take=take, segs=segs, **panel)


def remotion(bid, act, role, pattern, props, est, event, motion='hold', **extra):
    return {'beat_id': bid, 'act': act, 'role_note': role, 'narration_text': N[bid],
            'shot': {'type': 'GRAPHIC', 'source': 'remotion', 'motion': motion,
                     'show': [{'at': '0.10', 'event': event}],
                     'remotion': {'pattern': pattern, 'props': props}},
            'estimated_duration_s': est, **V, **extra}


B = []
B.append(remotion('B00', 'ASK', 'COLD OPEN / walker B00 — ClaudeComposerAsk. Illustrative reconstruction, not a '
                  'transcript.', 'ClaudeComposerAsk', {
    'greeting': 'Hola, Liam',
    'topic': 'WALKER · GAME AI · ASSIGNMENT 9',
    'segment': 'walker-tinknockout-tharun-m',
    'command': ('Please use Walker to convert my game design document about tin wind-up toys boxing in an empty '
                'goldfish bowl into a utility AI for Rivet, the computer\'s fighter, with a debug view and three '
                'exercises that teach it.'),
    'runningText': 'reading the brief…',
    'output': [
        '■ walker-tinknockout-tharun-m  ·  Godot 4.7.2  ·  Forward+  ·  ' + REV,
        '  rivet_brain.gd   7 actions scored in [0, 1]  ·  one think per physics tick',
        '  F2               read-only overlay: scores, choice, pop_cd, ties',
        '  teach/           starter + solution  ·  3 exercises, 3 checks',
        '  RECONSTRUCTED PROMPT — illustrative, not a transcript']}, 20,
    'composer types the reconstructed Walker ask; output lines land', motion='type-on'))

B.append(remotion('B01', 'BLUF', 'walker B01 — what was built. The correction is the idea the body dismantles: '
                  'Rivet\'s brain is not a ranked list of rules, it is scores.', 'BrutalistHesitantWriter', {
    'text': "Rivet's new brain:\nseven actions,\na ranked list of rules.",
    'triggerWords': 'rules', 'replacementWords': 'scores',
    'charMs': 10, 'mistakeRate': 2, 'hesitateBetween': 4, 'seed': SLUG,
    'face': 'serif', 'fontSize': 150, 'lineSpacing': 2.35, 'align': 'left', 'ink': '#2b2118'}, 24,
    'writer types the overview; "rules" is struck and corrected to "scores"', lead_silence_s=0.8))

# ------------------------------------------------------------------------------------------ Explain
B.append(own('B02', 'EXPLAIN', 'Why utility AI: the old priority chain (verbatim at ce488bd) beside seven score '
             'bars from a real tick; commercial examples credited to sources Tharun chose.',
             'Why Not a Chain of If and Else', 'why',
             [{'at': '0.00', 'event': f'old rivet_brain.gd, verbatim at {OLD}: the priority chain'},
              {'at': 'retreat', 'event': 'the low-wind branch highlighted'},
              {'at': 'swaps', 'event': 'seven score bars from long_range_pop tick 0 (log)'},
              {'at': 'sims', 'event': 'S1 card: Forbus and Wright, The Sims notes'},
              {'at': 'gw2', 'event': 'S2 card: Lewis, Game AI Pro 3 ch. 13; T3 overview'}],
             [['retreat', 'Low on wind? Retreat.'], ['dill', 'Kevin Dill and Dave Mark'],
              ['swaps', 'Utility AI swaps'], ['sims', "In Forbus and Wright's notes"],
              ['gw2', 'And Mike Lewis writes']], 50))
B.append(own('B03', 'EXPLAIN', 'How it works: response curves (utility_curves.gd), a product with a zero veto, '
             'the pick with the 0.02 tie band and the 0.1 floor; credit T1.', 'Three Moving Parts', 'how',
             [{'at': '0.00', 'event': 'one: considerations, linear and inverse curves drawn from utility_curves.gd'},
              {'at': 'scores', 'event': 'two: a product, one factor zero vetoes it'},
              {'at': 'pick', 'event': 'three: the pick, 0.02 band, 0.1 floor, seed 4242'},
              {'at': 'switches', 'event': "Rivet's considerations: switches vs slopes"}],
             [['curve', 'The shape that does it'], ['scores', 'Two: scores.'], ['pick', 'Three: the pick.'],
              ['tie', 'If others are within'], ['floor', 'And if nothing clears'],
              ['switches', 'One honest note']], 65))
B.append(own('B04', 'EXPLAIN', "Who it is for: the learner (CHANGE-BRIEF §2) and Tharun's three objectives (§3), "
             'verbatim.', 'Who It Is For', 'who',
             [{'at': '0.00', 'event': 'the learner, CHANGE-BRIEF §2, verbatim'},
              {'at': 'objectives', 'event': "LO1–LO3, Tharun's words, light in turn"}],
             [['objectives', 'Tharun wrote three objectives'], ['lo1', 'Normalize considerations.'],
              ['lo2', 'Select with trade-offs'], ['lo3', 'And show the scores'], ['each', 'Each one maps']], 35))

# ------------------------------------------------------------------------------------------ Show
B.append(play('B05', 'close_startup_threat with the new brain: F2 overlay and the held block (R2).',
              'Close Startup Threat · The Block', 'close_new',
              [[None, 'close_new', 30, 110, 'REAL SPEED · menu, intro, F2 on frame 53, first FIGHT tick'],
               ['jab', 'close_new', 110, 113, 'REAL SPEED · Bolt jabs (tick 2), block 0.90 on tick 3'],
               ['hit', 'close_new', 113, 116, 'REAL SPEED · the hit on tick 6, blocked'],
               ['hold', 'close_new', 116, 128, 'REAL SPEED · block held through the active window'],
               ['second', 'close_new', 128, 160, 'REAL SPEED · second jab (tick 32), blocked on 36']], 36,
              phrases=[['jab', 'Bolt jabs.'], ['hit', 'The hit lands on tick six'], ['hold', 'He holds the block'],
                       ['second', 'Second jab, same answer']]))
B.append(play('B06', 'close_startup_threat with the new brain: idle under the opening cooldown, then jab, jab, '
              'cutlass (R4).', 'Close Startup Threat · The Rhythm', 'close_new',
              [[None, 'close_new', 128, 159, 'REAL SPEED · every score 0, idle (opening cooldown)'],
               ['fifty', 'close_new', 159, 250, 'REAL SPEED · jab 0.70 on tick 50, jab on 95, cutlass on 140'],
               ['third', 'close_new', 250, 350, 'REAL SPEED · jabs on 185 and 230']], 20,
              phrases=[['fifty', 'Then, tick fifty'], ['third', 'Every third attack slot']]))
B.append(play('B07', 'low_wind_retreat: retreat, rewind, advance and strike, retreat again (R1), with no key '
              'pressed.', 'Low Wind Retreat', 'low_wind_retreat',
              [[None, 'low_wind_retreat', 100, 170, 'REAL SPEED · retreat 0.95, ticks 0–59'],
               ['rew', 'low_wind_retreat', 170, 292, 'REAL SPEED · rewind 0.95, ticks 60–181, wind 17 to 97'],
               ['walk', 'low_wind_retreat', 292, 531, 'REAL SPEED · advance; jabs 241, 286; cutlass 331; jabs 376, 421'],
               ['tick', 'low_wind_retreat', 531, 532, 'REAL SPEED · tick 422: wind 23.7, retreat again'],
               ['nobody', 'low_wind_retreat', 532, 590, 'REAL SPEED · backing off; no key pressed in this take']], 42,
              phrases=[['rew', 'At a hundred and seventy pixels'], ['walk', 'Then he walks in'],
                       ['tick', 'his wind is twenty-three'], ['nobody', 'Nobody pressed a key']]))
B.append(play('B08', 'long_range_pop: pop beats advance on tick 0; the cooldown factor holds pop at 0 for ticks '
              '27–101 (R3).', 'Long Range Pop', 'long_range_pop',
              [[None, 'long_range_pop', 90, 110, 'REAL SPEED · tick 0: pop 0.90, advance 0.50'],
               ['cork', 'long_range_pop', 110, 168, 'REAL SPEED · the cork lands on tick 58, Bolt 100 to 90'],
               ['watch', 'long_range_pop', 137, 211, 'REPLAY · real speed · ticks 27–101: pop 0 while pop_cd runs'],
               ['zero', 'long_range_pop', 211, 278, 'REAL SPEED · pop_cd reaches 0 on tick 168 at gap 109.5'],
               ['second', 'long_range_pop', 278, 330, 'REAL SPEED · in reach: advance, then jab']], 40,
              phrases=[['cork', 'The cork lands'], ['watch', 'Now watch pop cooldown'],
                       ['zero', 'By the time it reaches zero'], ['second', 'So this take has no second pop']]))
B.append(play('B09', 'low_hp_finisher: the finisher zeroes retreat; jab 0.97 beats retreat\'s 0.95 (R1).',
              'Low HP Finisher', 'low_hp_finisher',
              [[None, 'low_hp_finisher', 100, 110, 'REAL SPEED · wind 20, retreating on, Bolt 5 hp, gap 60'],
               ['idle', 'low_hp_finisher', 110, 144, 'REAL SPEED · every score 0 for 35 ticks (opening cooldown)'],
               ['jab', 'low_hp_finisher', 144, 145, 'REAL SPEED · tick 35: jab 0.97'],
               ['hit', 'low_hp_finisher', 145, 149, 'REAL SPEED · the hit lands on tick 39'],
               ['ko', 'low_hp_finisher', 149, 270, 'REAL SPEED · knockout on tick 40']], 30,
              phrases=[['idle', 'For thirty-five ticks'], ['jab', 'Then, jab at point nine seven'],
                       ['hit', 'The hit lands on tick thirty-nine'], ['ko', 'Knockout on forty']]))
B.append(own('B10', 'SHOW', 'Old brain (ce488bd) against new, same input: the block flicker, the unblocked first '
             'jab; pinned before the swap and re-pinned after.', 'The Old Brain Against the New', 'versus',
             [{'at': '0.00', 'event': 'close_old (OLD REVISION ce488bd) beside close_new, frames 100–175'},
              {'at': 'flips', 'event': 'one frame per tick, ticks 3–6, both brains, states from the logs'},
              {'at': 'lands', 'event': 'old: first jab unblocked, HURT 7–30'},
              {'at': 'pinned', 'event': 'pin and re-pin, TEST-REPORT A9-2'}],
             [['one', 'One label to read'], ['flips', 'The old chain flips block'], ['lands', "Bolt's first jab lands"],
              ['second', 'The second jab is blocked'], ['right', 'On the right'], ['pinned', 'That flicker was pinned']],
             40))

# ------------------------------------------------------------------------------------------ key lines
B.append(own('B11', 'MECHANISM', 'Key lines 1: utility_curves.gd:7-12 and rivet_brain.gd:76-77, then the finisher '
             'firing (low_hp_finisher tick 35).', 'Key Lines · Curves and the Finisher', 'code1',
             [{'at': '0.00', 'event': 'utility_curves.gd:6-12 at 1561260, line 8 highlighted'},
              {'at': 'inverse', 'event': 'lines 11-12 highlighted'},
              {'at': 'finisher', 'event': 'rivet_brain.gd:76-77, line 77 highlighted'},
              {'at': 'watched', 'event': 'HELD FRAME low_hp_finisher frame 145: jab 0.97'}],
             [['inverse', 'Inverse is one minus that'], ['finisher', 'Now line seventy-seven'],
              ['watched', 'That is the term you just watched']], 22))
B.append(own('B12', 'MECHANISM', 'Key lines 2: rivet_brain.gd:86, :91, :102, then close_new tick 3 (block 0.90).',
             'Key Lines · The Trade-off', 'code2',
             [{'at': '0.00', 'event': 'rivet_brain.gd:85-103 at 1561260; line 86 highlighted'},
              {'at': 'jab', 'event': 'line 102 highlighted'},
              {'at': 'block', 'event': 'line 91 highlighted'},
              {'at': 'gate', 'event': 'HELD FRAME close_new frame 113: block 0.90'}],
             [['jab', 'Line one-oh-two'], ['two', 'Those two numbers'], ['block', 'Line ninety-one'],
              ['gate', "That's the gate"]], 25))
B.append(own('B13', 'MECHANISM', 'Key lines 3: the pick (rivet_brain.gd:106-117), then the natural tie on tick 771 '
             '(natural_tie take, two Bolt key holds).', 'Key Lines · The Pick, and a Natural Tie', 'tie',
             [{'at': '0.00', 'event': 'rivet_brain.gd:105-117 at 1561260'},
              {'at': 'floor', 'event': 'lines 109-110 highlighted'},
              {'at': 'within', 'event': 'line 112 highlighted'},
              {'at': 'more', 'event': 'lines 113-115 highlighted'},
              {'at': 'walks', 'event': 'natural_tie EXCERPT, A hold ticks 423–462, input strip'},
              {'at': 'back', 'event': 'D hold ticks 614–653'},
              {'at': 'leaves', 'event': 'to tick 771'},
              {'at': 'tie', 'event': 'HELD FRAME 881: jab 0.60, ~cutlass 0.59, ties 1'}],
             [['floor', 'Under point one?'], ['within', 'Otherwise, collect'], ['more', "If there's more than one"],
              ['rare', 'Ties are rare'], ['walks', 'In this take, Bolt walks away'],
              ['back', 'and walks back in'], ['leaves', 'That leaves Rivet'], ['tie', 'Jab, point six oh']], 48))

# ------------------------------------------------------------------------------------------ Try
B.append(own('B14', 'TRY', 'The teaching projects and the five Exercise 1 stubs (teach/starter/utility_scorer.gd).',
             'Try It · The Starter', 'starter',
             [{'at': '0.00', 'event': 'teach/ tree at 1561260: starter and solution, same tests'},
              {'at': 'five', 'event': 'utility_scorer.gd:20-39, the five stubs'},
              {'at': 'zero', 'event': 'each return 0.0 highlighted'}],
             [['five', 'Exercise one is five'], ['zero', 'In the starter, each one returns zero'],
              ['run', 'Run the check']], 25))
B.append(own('B15', 'TRY', 'The check on the starter: real output, 7 checks, 6 failed, each with its teaching '
             'message.', 'Try It · The Check Fails', 'fail',
             [{'at': '0.00', 'event': 'ex1-starter-terminal.txt, RECORDED OUTPUT'},
              {'at': 'range', 'event': 'the range PASS line highlighted'},
              {'at': 'first', 'event': 'the first FAIL line highlighted'}],
             [['range', 'The range check passes'], ['every', 'Every other line'], ['first', 'Retreat at wind ten']],
             25))
B.append(own('B16', 'TRY', 'The fix, from the solution: ex1-fix-starter-to-solution.diff.', 'Try It · The Fix', 'fix',
             [{'at': '0.00', 'event': 'the recorded diff, starter → solution'},
              {'at': 'retreat', 'event': 'score_retreat_need hunk'}, {'at': 'finisher', 'event': 'finisher hunk'},
              {'at': 'block', 'event': 'block hunk'}, {'at': 'pop', 'event': 'pop and advance hunks'},
              {'at': 'helpers', 'event': 'the two helper curves'}],
             [['retreat', 'Retreat need is'], ['finisher', 'The finisher multiplies'], ['block', 'Block threat is'],
              ['pop', 'Pop multiplies'], ['helpers', 'Two helper curves']], 28))
B.append(own('B17', 'TRY', 'Pass on the solution, then the challenge: 399 changes in 901 ticks, target under 40; '
             '37 with a +0.08 bonus in Claude\'s follow-through run.', 'Try It · Pass, Then the Challenge', 'pass',
             [{'at': '0.00', 'event': 'ex1-solution-terminal.txt, RECORDED OUTPUT: 7 checks, 0 failed'},
              {'at': 'challenge', 'event': "the challenge FAIL line (Claude's follow-through run)"},
              {'at': 'bonus', 'event': 'the PASS line after +0.08: 37 changes'},
              {'at': 'never', 'event': "teach/REPORT.md known limit (Tharun), verbatim"}],
             [['challenge', 'Now the challenge'], ['target', 'Your target'], ['bonus', "In Claude's follow-through run"],
              ['never', 'But even then']], 40))

# ------------------------------------------------------------------------------------------ Close
B.append(own('B18', 'CLOSE', 'What the checks prove and do not; no tryout; one next step; who did what; revision.',
             'What the Checks Prove', 'close',
             [{'at': '0.00', 'event': 'PROVES column'}, {'at': 'dont', 'event': "DOESN'T PROVE column"},
              {'at': 'next', 'event': 'NEXT STEP card'}, {'at': 'who', 'event': 'Tharun | Claude columns'},
              {'at': 'rev', 'event': 'revision 1561260'}],
             [['dont', "What they don't prove"], ['tryout', 'And there was no tryout'], ['next', 'The next step is'],
              ['who', 'Who did what'], ['claude', 'Claude wrote the brain'], ['rev', 'The revision you']], 62))

B.append(remotion('B19', 'VERDICT', 'VERDICT — seen working / headless only / measured / not tested / known limit.',
                  'ClaudeVerdictArtifact', {
    'artifactTitle': 'walker-tinknockout-tharun-m · Assignment 9',
    'artifactHeading': 'VERDICT · revision ' + REV,
    'brandLabel': 'WALKER · GODOT 4.7.2 · UTILITY AI',
    'artifactLines': [
        'SEEN WORKING  block held · retreat → rewind · pop + cooldown',
        'SEEN WORKING  low-HP finisher · seeded tie-break (tick 771) · F2 overlay',
        'HEADLESS ONLY  second pop 168 ± 1 ticks later (R3)',
        'MEASURED  0.0054 ms per think · 1 agent · headless editor build',
        'NOT TESTED  whether it teaches: no tryout',
        'KNOWN LIMIT  teaching solution dithers (the challenge)']}, 32,
    'verdict artifact lines land'))
B.append(remotion('B20', 'YOUR_TURN', 'YOUR TURN — a Walker prompt for the challenge, prediction first; Liam signs '
                  'off before the locked outro.', 'ClaudeComposerAsk', {
    'greeting': 'Your turn.',
    'topic': 'WALKER · YOUR TURN',
    'segment': 'one bounded change',
    'command': ('Please use Walker to add a commitment flag to the teaching agent in teach/starter, so that in '
                'low_wind_retreat it rewinds to full wind and changes action fewer than forty times in nine hundred '
                'ticks, without breaking Exercise 2.'),
    'runningText': 'over to you…',
    'output': [
        '■ predict first: does a bonus or a commitment stop the flicker?',
        '■ GODOT_PROJECT=teach/starter ./scripts/run-test.sh <your_test>.gd 60',
        '  SOURCE     game and teaching code at revision ' + REV,
        '  NARRATION  written by Claude, approved by Tharun',
        '  VOICE      Liam — Kokoro am_onyx, AI text-to-speech']}, 22,
    'composer types the suggested prompt; check and credits land', motion='type-on'))
B.append({'beat_id': 'B21', 'act': 'OUTRO', 'kind': 'outro_voice',
          'role_note': 'OUTRO-LOCK — exact title, @NikBearBrown, slug-seeded mascot. Spoken, never scored; 1.0 s '
                       'silent tail.',
          'narration_text': N['B21'],
          'shot': {'type': 'GRAPHIC', 'source': 'remotion', 'motion': 'hold',
                   'show': [{'at': '0.10', 'event': 'locked title card'}],
                   'remotion': {'pattern': 'ClaudeTitleOutro', 'props': {'title': TITLE, 'slug': SLUG}}},
          'estimated_duration_s': 5, **V})
assert N['B21'] == TITLE + '. At Nik Bear Brown.', N['B21']

# anchors must be in the narration
for b in B:
    t = ' '.join(b['narration_text'].split()).lower()
    for k, p in b['shot'].get('anchors', []):
        assert p.lower() in t, (b['beat_id'], p)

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
    'title': TITLE, 'slug': SLUG, 'topic': 'WALKER · GAME AI · ASSIGNMENT 9', 'kind': 'godot-walkthrough',
    'playlist': 'Walker', 'brand': 'claude-liam', 'audience': 'CSYE 7270 reviewers and Walker users',
    'register': 'Teardown', 'engine': 'kokoro', 'voice': 'am_onyx', 'voice_kokoro': 'am_onyx', 'palette': 'claude',
    'style_preset': 'claude', 'aspect_ratio': '16:9', 'captions': False, 'channel_title': '@NikBearBrown',
    'channel': '@NikBearBrown', 'presenter': 'Liam (in for Bear)', 'persona': 'Liam (in for Bear)',
    'episode_id': 'walker-tinknockout-tharun-m-a9', 'mode': 'walker',
    'game': {'name': 'walker-tinknockout-tharun-m', 'revision': REV, 'godot_path': 'godot',
             'engine_version': '4.7.2.stable.official.ed1daf0bf', 'renderer': 'Forward+ (Vulkan/MoltenVK)',
             'old_revision_shown': OLD},
    'student': 'Tharun Maheswararao', 'course': 'CSYE 7270 Fall 2026 · Assignment 9',
    'narration_author': 'Claude (AI-written v1, 2026-12-12); approved by Tharun as is, no edits',
    'note': ('Walker-mode godot-waikthrough film of the A9 utility AI. Game and teaching code shown: 1561260. Six '
             'Movie Maker captures with scripted input (Input.parse_input_event only) made for this film on '
             'git-archive copies; close_old is the old revision ce488bd, with start values set by the driver at '
             'frame 33 (labelled). B00 is an illustrative reconstruction; code views are labelled source views.'),
}
if p.exists():
    m0 = json.loads(p.read_text()).get('metadata', {})
    if 'build' in m0:
        meta['build'] = m0['build']
p.write_text(json.dumps({'metadata': meta, 'beats': B}, indent=1, ensure_ascii=False) + '\n')
print('wrote', p, len(B), 'beats,', sum(len(b['narration_text'].split()) for b in B), 'words')
