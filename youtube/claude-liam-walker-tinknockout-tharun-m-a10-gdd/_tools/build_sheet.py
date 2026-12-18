#!/usr/bin/env python3
"""Author beat_sheet.json and gdd-evidence.json for Tin Knockout A10 Film 2 (godot-gdd, walker).

* Narration is read verbatim from SCRIPT.md (v1, written by Claude, approved by Tharun as is on 2026-12-17).
* GDD excerpts are whole lines of GDD.md, read with `git show e29ac3c:GDD.md`, and asserted equal to the
  working-tree file and to the hash recorded in gdd-evidence.json.
* Code is read with `git show 2c48f55:<path>`; the game source is asserted unchanged at HEAD.
* Images are files under media/ (gitignored). In the sheet, an image prop holds a reel path
  ("media/stills/B05.jpg"); `--embed` replaces it with a data URI just for rendering, and
  `--compact` (run after rendering) puts the path back, so beat_sheet.json stays small.
* Re-running keeps measured audio fields for beats whose narration did not change.
"""
import base64, hashlib, json, re, subprocess, sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
SLUG = 'claude-liam-walker-tinknockout-tharun-m-a10-gdd'
TITLE = 'Tin Knockout, the Design Contract'
REV = '2c48f55'
DOC_REV = 'e29ac3c'
GDD_SHA = 'a4636abe00e0f30d5d6c74d466459af936892c84765d9cb380fb811e9a4ecb64'


def git(*a):
    return subprocess.run(['git', '-C', str(REPO), *a], capture_output=True, check=True).stdout


for f in ['godot', 'teach', 'scripts']:
    assert subprocess.run(['git', '-C', str(REPO), 'diff', '--quiet', REV, 'HEAD', '--', f]).returncode == 0, f
GDD_BYTES = git('show', f'{DOC_REV}:GDD.md')
assert hashlib.sha256(GDD_BYTES).hexdigest() == GDD_SHA
assert (REPO / 'GDD.md').read_bytes() == GDD_BYTES, 'GDD.md differs from ' + DOC_REV
GDD = GDD_BYTES.decode().splitlines()


def lines(a, b):
    return '\n'.join(GDD[a - 1:b])


def code(path, a, b, rev=REV):
    return '\n'.join(git('show', f'{rev}:{path}').decode().splitlines()[a - 1:b])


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
assert sorted(N) == [f'B{i:02d}' for i in range(36)], sorted(N)
V = {'engine': 'kokoro', 'voice': 'am_onyx'}
EXCERPTS, SECTIONS = [], {}
SRC = f'GDD.md v2.0 at {DOC_REV} · game source {REV}'


def beat(bid, act, role, pattern, props, show, anchors=(), status=None, **extra):
    b = {'beat_id': bid, 'act': act, 'role_note': role, 'narration_text': N[bid],
         'shot': {'type': 'GRAPHIC', 'source': 'remotion', 'motion': 'hold', 'show': show,
                  'anchors': [list(x) for x in anchors],
                  'remotion': {'pattern': pattern, 'props': props}}, **V, **extra}
    if status:
        b['design_status'] = status
    return b


def board(bid, role, status, title, section, ex, cards, anchors, status_text, visual_label, layout='cards',
          image='', source_extra=''):
    a, z = ex
    text = lines(a, z)
    EXCERPTS.append({'beat_id': bid, 'start_line': a, 'end_line': z, 'text': text})
    props = {'title': title, 'section': section, 'excerpt': text,
             'source': f'Excerpt: GDD.md lines {a}–{z} · {SRC}' + (f' · {source_extra}' if source_extra else ''),
             'status': status_text, 'visualLabel': visual_label, 'layout': layout,
             'cards': [{'label': l, 'text': t} for l, t in cards],
             'cues': [{'at': k, 'card': i} for i, (k, _) in enumerate(anchors)], 'image': image}
    show = [{'at': '0.00', 'event': f'excerpt lines {a}-{z} and status banner'}] + \
           [{'at': k, 'event': f'card {i + 1} lights: {cards[i][0]}'} for i, (k, _) in enumerate(anchors)]
    return beat(bid, 'BODY', role, 'GodotDesignBoard', props, show, anchors, status)


def figure(bid, role, status, title, image, image_label, cards, anchors, status_text, source):
    props = {'title': title, 'status': status_text, 'image': image, 'imageLabel': image_label, 'excerpt': '',
             'source': source, 'cards': [{'label': l, 'text': t} for l, t in cards],
             'cues': [{'at': k, 'card': i} for i, (k, _) in enumerate(anchors)]}
    show = [{'at': '0.00', 'event': f'{image_label}'}] + \
           [{'at': k, 'event': f'card {i + 1} lights: {cards[i][0]}'} for i, (k, _) in enumerate(anchors)]
    return beat(bid, 'BODY', role, 'GodotDesignFigure', props, show, anchors, status)


def bench(bid, role, status, title, path, a, z, notes, cues, source, mode='code', image='', image_label='',
          output=(), font=26, rev=REV, inspector='Source notes — not Inspector values'):
    props = {'mode': mode, 'title': title, 'project': 'walker-tinknockout-tharun-m', 'path': f'{path} @ {rev}',
             'source': source, 'code': code(path, a, z, rev), 'startLine': a, 'codeFontSize': font,
             'inspectorLabel': inspector, 'notes': [{'label': l, 'value': v} for l, v in notes],
             'cues': [{'at': k, 'line': ln, 'label': lab} for k, ln, lab in cues], 'image': image,
             'imageLabel': image_label, 'output': list(output)}
    show = [{'at': '0.00', 'event': f'{path} lines {a}-{z} at {rev}'}] + \
           [{'at': k, 'event': f'line {ln} highlighted: {lab}'} for k, ln, lab in cues]
    anchors = [(k, p) for k, p in ANCH[bid]]
    return beat(bid, 'BODY', role, 'GodotDevWorkbench', props, show, anchors, status)


def footage(bid, role, status, take, start, cards, anchors, title, end=None):
    """Real-speed capture from movie frame `start` (60 fps take), every second frame at 30 fps; a held
    last frame (labelled HELD FRAME) if the narration outlasts the take. Built by _tools/make_footage.py."""
    b = {'beat_id': bid, 'act': 'BODY', 'role_note': role, 'narration_text': N[bid], 'design_status': status,
         'shot': {'type': 'STILL', 'source': 'own', 'motion': 'hold', 'treatment': 'none',
                  'evidence_media': f'media/{bid}.mp4',
                  'show': [{'at': '0.00', 'event': f'{take} from movie frame {start}, normal speed'}] +
                          [{'at': k, 'event': f'side card {i + 1}: {cards[i][0]}'} for i, (k, _) in enumerate(anchors)],
                  'anchors': [list(x) for x in anchors],
                  'footage': {'take': take, 'start_frame': start, 'end_frame': end, 'title': title,
                              'label': f'SCRIPTED INPUT · game source {REV} · Movie Maker 4K60',
                              'cards': [{'label': l, 'text': t} for l, t in cards]}}, **V}
    return b


IMG = lambda name: f'media/stills/{name}'
# Anchor phrases per Workbench beat (key, spoken phrase); cue keys name the line they light.
ANCH = {
    'B19': [('228', 'An input buffer would keep'), ('237', 'such a press is lost')],
    'B21': [('15', 'scores seven actions'), ('18', 'two hundredths'), ('17', 'seeded forty-two')],
    'B23': [('58', 'Reset the retreat'), ('60', 'opening guard'), ('59b', 'tick for tick')],
    'B24': [('91', 'rule R six'), ('91b', 'jabs on tick thirty-five')],
    'B27': [('61', 'Version first'), ('67', 'Above one'), ('70', 'validated as a whole')],
    'B28': [('162', 'save path is injectable'), ('166', 'dash dash script'), ('171', 'scratch home')],
}

B = []
B.append(beat('B00', 'ASK', 'COLD OPEN / walker B00 — ClaudeComposerAsk. Illustrative reconstruction, not a transcript.',
              'ClaudeComposerAsk', {
                  'greeting': 'Ciao, Liam', 'topic': 'WALKER · GAME DESIGN DOCUMENT · ASSIGNMENT 10',
                  'segment': 'walker-tinknockout-tharun-m',
                  'command': ('Please use Walker to convert my game design document about tin wind-up toys who fight in '
                              'a toy shop after closing time into a finished macOS build, and keep what is proposed, '
                              'built, tested and still mine to decide visibly apart.'),
                  'runningText': 'reading the design document…',
                  'output': [f'■ walker-tinknockout-tharun-m  ·  Godot 4.7.2  ·  Forward+  ·  game source {REV}',
                             '  GDD.md v2.0   Status at A10  ·  35 rows  ·  4 labels',
                             '  build/macos/TinKnockout.zip   SHA-256 f60de182…cf9ed0',
                             '  RECONSTRUCTED PROMPT — illustrative, not a transcript']},
              [{'at': '0.10', 'event': 'composer types the reconstructed Walker ask; output lines land'}]))
B[-1]['shot']['motion'] = 'type-on'
B.append(beat('B01', 'BLUF', 'walker B01 — the hesitant writer. The correction is the film\'s claim: the GDD is not a '
              'description of a finished game but a ledger of promises in four states.', 'BrutalistHesitantWriter', {
                  'text': "Tin Knockout's design document\ndescribes the finished game.\nProposed, implemented, tested,\nor Tharun's call.",
                  'triggerWords': 'describes the finished game.', 'replacementWords': 'sorts every promise four ways:',
                  'charMs': 10, 'mistakeRate': 2, 'hesitateBetween': 4, 'seed': SLUG, 'face': 'serif',
                  'fontSize': 118, 'lineSpacing': 2.2, 'align': 'left', 'ink': '#2b2118'},
              [{'at': '0.10', 'event': 'writer types; "describes the finished game." struck, corrected to "sorts every promise four ways:"'}],
              lead_silence_s=0.8))

B.append(board('B02', 'The four labels, as GDD v2.0 defines them.', 'comparison', 'Four labels, one table',
               'How to read this document', (17, 20),
               [('Proposed', 'designed, not in the game'), ('Implemented', 'in the game; no test checks it'),
                ('Tested', 'a named automated check covers it'), ('Human decision pending', 'a call only Tharun can make')],
               [('p', 'Proposed: designed'), ('i', 'Implemented: in the game'), ('t', 'Tested: a named'),
                ('h', 'human decision pending')],
               'COMPARISON · the four labels of GDD v2.0', 'Explanation (paraphrase) — the exact words are at left'))
B.append(board('B03', 'The status table counted; the labels are Claude\'s unreviewed draft.', 'comparison',
               'The table, counted', 'How to read this document', (22, 22),
               [('Tested', '17 rows (3 only in part: F20, F23, F24)'), ('Implemented', '5 rows'),
                ('Human decision pending', '7 rows'), ('Proposed', '6 rows')],
               [('t', 'Seventeen tested'), ('i', 'Five implemented'), ('h', 'Seven waiting'), ('p', 'Six proposed')],
               'COMPARISON · 35 rows, F01–F34 and F19b', 'Counted from GDD.md lines 46–80 (status column)'))
B.append(board('B04', 'The document disagrees with itself; the film flags it and edits nothing.', 'comparison',
               'The document disagrees with itself', 'Header table (v1.0, never updated)', (11, 12),
               [('Line 15', 'Version 2.0 (2026-12-17, Assignment 10)'), ('§10, line 555', 'Forward+ on Vulkan, since A5'),
                ('§3, line 149', 'Pause: Built (resume only)'), ('F02, line 47', 'Resume, Restart round, Quit to title — Tested')],
               [('v', 'version one point oh'), ('r', 'Section ten says'), ('s', 'Section three still'),
                ('f', 'row F two')],
               'COMPARISON · stale header and body marks vs the A10 status table',
               'Other GDD lines, quoted in short — nothing here was edited'))
B.append(board('B05', '§1–2: the hook, and the difference between a tested rule and an arithmetic claim.', 'comparison',
               'The hook: a spring, not a health bar', '2. Concept', (115, 115),
               [('Wind costs', 'Tested (F04)'), ('"About 59 damage"', 'arithmetic from the attack table'),
                ('Forced rewind', 'a calculation, not a measured fight')],
               [('c', 'Every action costs wind'), ('a', 'Fifty-nine damage'), ('r', 'The forced rewind')],
               'COMPARISON · rule TESTED (F04) · "59 damage" is arithmetic',
               'HELD FRAME · SCRIPTED INPUT · game source 2c48f55 · F3 overlay on', layout='image',
               image=IMG('B05.jpg')))
B.append(board('B06', 'Pillar 1 walked as a causal chain: rule → owner → feedback → check.', 'observed',
               'From pillar to check', '2. Concept · Design pillars', (121, 121),
               [('Rule', 'one click per quarter-turn = +10 wind'), ('Owner', 'one tuning table in fighter.gd'),
                ('Feedback', 'the dial, and a click you can count'),
                ('Check', 'test_slice.gd: one click per 10 wind, none once full')],
               [('r', 'The rule'), ('o', 'The owner'), ('f', 'The feedback'), ('c', 'The check')],
               'OBSERVED · TESTED by test_slice.gd (25/0)', 'Explanation: the chain the document implies', layout='flow'))
B.append(board('B07', '§3: the dashed flow vs the A10 front door.', 'comparison', 'Game flow: a front door, not a ladder',
               '3. Game Flow · Screen by screen', (149, 149),
               [('Proposed (F28)', 'main menu, night map, story panels'),
                ('Proposed (F29)', 'best of 3, shop clock'),
                ('Built at A10', 'title and pause menus (F01, F02 Tested)'),
                ('A round can end without a K.O.', 'where audit 1 looked')],
               [('m', 'a main menu'), ('b3', 'a best-of-three'), ('b', 'What A ten built'), ('x', 'A round can now end')],
               'COMPARISON · body says "resume only" · F02 TESTED: three buttons',
               'HELD FRAME · SCRIPTED INPUT · the A10 pause menu at 2c48f55', layout='image', image=IMG('B07.jpg')))
B.append(footage('B08', '§4: the prop room, played. Clearance measured, look pending.', 'comparison', 'prop_room', 500,
                 [('F15 · Tested', 'clearance −0.0014 m'), ('Mutation', 'no lid collider → 3 checks fail'),
                  ('F16 · Human decision pending', 'does it look at rest?')],
                 [('c', 'measured clearance'), ('m', 'Remove the lid'), ('l', 'Whether it looks')],
                 'The prop room: the A3 props, with physics'))
B.append(board('B09', '§5: the roster — two built, five sketched, numbers untuned.', 'comparison', 'The roster and its tells',
               '5. Main Characters', (208, 208),
               [('Bolt and Rivet', 'in the game (F20)'), ("Rivet's utility AI", 'Tested (F08)'),
                ('Five more toys', 'Proposed (F32)'), ('Their numbers', 'untuned, no playtest (F34)')],
               [('b', 'Two fighters exist'), ('r', 'the same art recoloured'), ('p', 'The other five'),
                ('n', 'Row F thirty-four')],
               'COMPARISON · 2 fighters IMPLEMENTED · 5 PROPOSED',
               'GDD figure 5 (design): five of seven are concept sketches', layout='image', image=IMG('roster.svg')))
B.append(board('B10', '§6: the story is entirely proposed; why it is empty in the build.', 'proposed',
               'The story: all proposal', '6. Story · Logline', (263, 263),
               [('Six nights', 'Proposed (F28)'), ('Smallest complete game (P0)', 'nights 1–3, with story panels'),
                ('Built', 'night 1 only, no panels')],
               [('n', 'None of it is in the build'), ('p', 'priority zero'), ('b', 'The build stops')],
               'PROPOSED · no story panel or night map in the build',
               'GDD figure 7: the A2 storyboard (design reference, not footage)', layout='image',
               image=IMG('storyboard.png')))
B.append(board('B11', '§7.2: the vulnerable-state rule that makes winding a bet.', 'observed', 'The bet: rewinding is risky',
               '7.2 Game mechanics', (333, 333),
               [('Rule', '1.5× damage on REWIND or EMPTY'), ('Cost', '0.80 s knockdown, not the 0.32 s stun'),
                ('Status', 'Tested (F04)'), ('Open', 'does Rivet collect? → audit 2')],
               [('d', 'one and a half times'), ('k', 'long knockdown'), ('t', 'makes winding a bet'),
                ('o', 'the second audit')],
               'OBSERVED · TESTED (F04: test_a7_pins P1–P9, test_slice)',
               'HELD FRAME · SCRIPTED INPUT · Bolt rewinding, F3 on', layout='image', image=IMG('B11.jpg')))
B.append(board('B12', '§7.3–7.4: one new idea per night; one night built.', 'comparison', 'Six nights, one built',
               '7.4 Levels and challenges', (377, 377),
               [('Built', 'rewind, block, low-wind warning'), ('Proposed', 'hop, overwind, specials (F30)'),
                ('Proposed', 'toy-box pickups, hazards (F31)'), ('Rule', 'one new idea per night')],
               [('r', 'one new idea'), ('h', 'a hop'), ('p', 'pickups from the toy box'), ('o', 'Only night one')],
               'COMPARISON · night 1 IMPLEMENTED · nights 2–6 PROPOSED',
               'GDD figure 9 (design): the night map; one of six arenas built', layout='image',
               image=IMG('shop-map.svg')))
B.append(board('B13', '§7.5–7.6: losing, restarting, and player skills as a hypothesis.', 'comparison',
               'Not a loss, and what a good player knows', '7.5 Losing or restarting', (411, 411),
               [('Not a loss', 'running out of wind (Empty) is a stall'),
                ('Skills (7.6)', 'wind budgeting, spacing, safe rewinding'),
                ('K.O., rematch, Esc to title', 'Tested (F07)'),
                ('Learned by players?', 'needs a playtest; none yet')],
               [('n', 'never a loss'), ('s', 'Seven point six'), ('k', 'Knockout and rematch'),
                ('p', 'needs a playtest')],
               'COMPARISON · K.O. and rematch TESTED · skills a hypothesis', 'Explanation'))
B.append(board('B14', '§8: the look; contrast measured before generating; look checks owed.', 'comparison',
               'Painted tin, and a contrast rule', '8. Graphics and Styling · Character art rules', (472, 472),
               [('Art', 'in the game (F20)'), ('Measured', 'helmet vs castle 1.02 : 1'),
                ('Headless tests', 'draw nothing'), ('Look checks owed', 'F16, F18')],
               [('a', 'painted tin'), ('m', 'measure contrast'), ('h', 'a headless test'), ('o', "wait for Tharun's eyes")],
               'COMPARISON · art IMPLEMENTED · look checks PENDING (F16, F18)',
               'GDD figure 10: accepted sprite vs the rejected photo-real batch (A2)', layout='image',
               image=IMG('style-this-not-that.png')))
B.append(board('B15', '§9: sound as a listener; tested by a muted/unmuted replay; listening pass owed.', 'observed',
               'Sound never decides', '9. Music and Sound Effects · Audio rules', (539, 539),
               [('Owner', 'gameplay emits signals; audio listens'), ('Check', 'muted and unmuted fights end the same (F21)'),
                ('Built', '6 effects and 1 waltz'), ('Not checked', 'chosen by signal analysis, not by ear')],
               [('o', 'Gameplay emits signals'), ('c', 'muted and unmuted'), ('b', 'The six effects'),
                ('n', 'not by ear')],
               'OBSERVED · TESTED (F21, test_slice.gd) · listening pass PENDING', 'Explanation'))
B.append(board('B16', '§10: the intent seam, which made the A9 swap and the A10 audits possible.', 'observed',
               'One seam for every controller', '10. Technical Description · Architecture', (568, 568),
               [('Seam', 'human, AI or player 2 fill the same intent'), ('Brain', 'brain.think once per FIGHT tick (main.gd:155)'),
                ('Proposed', 'FighterData files, arena scenes')],
               [('s', 'by filling in its intent'), ('a', 'swap Rivet'), ('p', 'The FighterData files')],
               'OBSERVED · fighter.gd unchanged from a7 to 2c48f55',
               'GDD figure 14 (design): solid = the slice, dashed = what the full game adds', layout='image',
               image=IMG('architecture.svg')))
B.append(board('B17', '§10: testing, performance, risks — what the document admits it does not know.', 'pending',
               'What the document does not know yet', '10. Technical Description · Risks', (647, 647),
               [('Checks', '34 runs at a10, 0 unexpected'), ('AI think', '0.0057 ms per frame, headless'),
                ('On-screen fps', 'not measured (F27)'), ('Outside playtesters', 'none yet')],
               [('c', 'Thirty-four check runs'), ('a', "The brain's think"), ('f', 'sixty frames'),
                ('p', 'So far there are none')],
               'PENDING · fps unmeasured (F27) · playtesters: none', 'TEST-REPORT A10-1; PERFORMANCE.md §2–3; SOURCES A10'))
B.append(board('B18', 'The A8 pitch ledger: delivered 1, changed 1, dropped 3.', 'comparison', 'Five promises, counted',
               'Status at A10 · pitch items', (82, 82),
               [('Delivered 1', 'macOS export (frame rate pending)'), ('Changed 1', 'overlay in, buffer out'),
                ('Dropped 3', 'Fighter scene, three animations, AnimationTree')],
               [('d', 'Delivered: one'), ('c', 'Changed: one'), ('x', 'Dropped: three')],
               'COMPARISON · A8 "Will exist" → A10 outcome', 'Redrawn from README.md, pitch ledger (e29ac3c)',
               layout='image', image='media/panels/ledger.png', source_extra='ledger: README.md, pitch/PROJECT-BRIEF.md'))
B.append(bench('B19', 'Why each pitch item went: the A7 pin that a buffer would break.', 'observed',
               'Why the buffer was dropped', 'godot/tests/test_a7_pins.gd', 228, 237,
               [('P5, line 224', '"a second jab press … (no buffering)"'),
                ('Fighter.tscn', "A9's utility AI took its time"),
                ('Animations, AnimationTree', 'an edge suite each; the tree needed the cutlass')],
               [('228', 228, 'a second press at each offset from a jab'), ('237', 237, 'a press landing near the end is lost: one JAB only')],
               f'Read from Git: test_a7_pins.gd at {REV} · reasons: FRICTIONAL.md A10, CHANGE-BRIEF.md §6', font=23))
B.append(footage('B20', 'The changed pitch item, running: F3 in a real fight.', 'observed', 'front_door', 240,
                 [('F17 · Tested', 'same 360-tick fight, overlay on and off'),
                  ('Read through it (TEST-REPORT A10)', 'a whiffed jab: 5 / 6 / 10 ticks'),
                  ('F18 · Human decision pending', 'readable in play?')],
                 [('t', 'the test proves it'), ('j', 'a whiffed jab'), ('r', 'Whether the text')],
                 'F3: the frame-data overlay', end=779))
B.append(bench('B21', "The technique: A9's utility AI, seven scores and a seeded tie.", 'observed',
               'Seven scores and a seeded tie', 'godot/fighter/rivet_brain.gd', 15, 18,
               [], [('15', 15, '7 actions, each scored in [0, 1]'), ('18', 18, 'within 0.02 = a tie'),
                    ('17', 17, 'seeded RNG 4242 breaks it: identical replays')],
               f'Read from Git: rivet_brain.gd at {REV} · image: HELD FRAME, SCRIPTED INPUT, F2 overlay at {REV}',
               mode='asset', image=IMG('B21.jpg'), image_label='HELD FRAME · F2 overlay · SCRIPTED INPUT',
               output=['test_a9_utility_rules.gd 40/0', 'test_rivet_legacy_pin.gd 27/0'], font=28))
B.append(figure('B22', 'Audit 1: a restarted round remembered the old one.', 'observed', 'Audit 1: a new round remembers',
                'media/panels/audit1.png', 'Audit log, a9 brain, run at e305253',
                [('Predicted', 'CHANGE-BRIEF §7'), ('Carried', 'retreating true, combo 1'),
                 ('Tick 0', 'rewind at full wind'), ('A9 spec', 'never covered it')],
                [('p', 'tested a prediction'), ('c', 'carried his retreat'), ('t', 'tick zero'), ('n', 'never specified')],
                'OBSERVED · audit 1 on the unchanged a9 brain',
                'Verbatim log lines · evidence/a10/audit/restart_carryover_v2.log at e29ac3c'))
B.append(bench('B23', "Decision 1A (Tharun's): reset retreat and guard every round, keep the combo.", 'observed',
               'Decision 1A: forget the retreat', 'godot/fighter/rivet_brain.gd', 53, 60,
               [('HUMAN DECISION', 'Tharun, in chat, 2026-12-17 (revision 1A)'),
                ('After', 'matches a fresh launch until tick 111'),
                ('Tick 111', 'the carried combo picks the cutlass')],
               [('58', 58, 'new_round(): called from main._reset_fighters()'), ('60', 60, 'the 0.6 s opening guard restored'),
                ('59b', 59, 'retreating cleared → fresh until tick 111')],
               f'Read from Git: rivet_brain.gd at {REV} · audit rerun: restart_carryover_v6_after_fix.log'))
B.append(bench('B24', 'Audit 2 and R6: a defenceless Bolt in reach now gets jabbed.', 'observed',
               'Audit 2 → rule R6', 'godot/fighter/rivet_brain.gd', 89, 91,
               [('a9 brain, cornered, 44 px', 'rewinds all 97 ticks'),
                ('A10 brain', 'jab tick 35, hit tick 40'),
                ('Pinned test', '17/0; 4 fail on a9 brain')],
               [('91', 91, 'R6: EMPTY foe × in reach × wind ≥ 12'), ('91b', 91, 'jab now outscores retreat and rewind')],
               f'Read from Git: rivet_brain.gd at {REV} · helpless_in_sight_v3/v4 logs; run7 test logs', font=27))
B.append(board('B25', 'Revision 3: a correction made in the open, and the open question.', 'pending',
               'A correction, and an open question', 'Status at A10 · F11', (56, 56),
               [('Run 1 wrote', 'Rivet ignores Bolt "in front of him"'), ('Fact', 'at least 144 px away: out of reach'),
                ('R6 (in reach)', 'leaves that case unchanged'), ('Open', 'step in? Not built. Tharun decides.')],
               [('w', "Claude's first write-up"), ('f', 'a hundred and forty-four'), ('r', 'R six, as decided'),
                ('o', 'should a low-wind Rivet')],
               'PENDING · CHANGE-BRIEF.md revision 3', 'Explanation · audit SUMMARY.md "After Run 7"'))
B.append(board('B26', 'The save: one number, rules in order, written before any save code.', 'observed',
               'One number, five rules', '10. Technical Description · What the full game adds', (585, 585),
               [('Version first', 'read before any other field'),
                ('Newer version', 'read-only, never overwritten'),
                ('Validate the whole file', 'then, and only then, set the best'),
                ('Write', '.tmp in full, close, rename over')],
               [('r', 'Read the version'), ('n', 'A newer file'), ('v', 'Validate the whole'), ('w', 'write a temporary')],
               'OBSERVED · TESTED (test_save_store.gd 42/0) · relaunch check PENDING (F14)',
               'Rules: CHANGE-BRIEF.md §3 (ba996e7, before any save code)', layout='flow'))
B.append(bench('B27', 'The load order in save_store.gd.', 'observed', 'The order, in the code',
               'godot/game/save_store.gd', 61, 72,
               [('test_save_store.gd 42/0, NV', 'a version 2 file is byte for byte unchanged after a best'),
                ('Line 82', '"valid: now, and only now, change live state"'), ('Unreadable = newer', "rev 1C: Tharun to confirm")],
               [('61', 61, 'version first, before any other field'), ('67', 67, 'newer → read_only for the session'),
                ('70', 70, 'version 1: validate the whole file before touching live state')],
               f'Read from Git: save_store.gd at {REV}', font=23))
B.append(bench('B28', 'Isolation: injectable path, --script saves nothing, scratch HOME backstop.', 'comparison',
               'Tests never touch the real save', 'godot/game/main.gd', 162, 171,
               [('Primary', 'injectable path; --script → saving off'), ('Backstop', 'HOME=../scratch-home on every run'),
                ('Real-HOME check', 'absent before, absent after: no real win yet')],
               [('162', 162, 'the save path is chosen here'), ('166', 166, '--script (every test) → empty path'),
                ('171', 171, 'otherwise user:// — which a scratch HOME moves')],
               f'Read from Git: main.gd at {REV} · TEST-REPORT A10-6', font=23))
B.append(figure('B29', 'The JSON float bug, found by a probe.', 'observed', 'A bug found by a probe',
                'media/panels/probe.png', 'Probe output, Run 2',
                [('18,393', 'of 215,999 tick times'), ('7/60 s', 'does not survive the round trip'),
                 ('Fix', 'full precision + 1e-6 s = equal'), ('Rev 1D', 'Tharun to confirm')],
                [('n', 'eighteen thousand'), ('s', 'Seven sixtieths'), ('f', 'The fix'), ('d', 'within a millionth')],
                'OBSERVED · pinned by test_save_store.gd GM (relaunch)',
                'Verbatim · evidence/a10/save/json-float-roundtrip.txt at e29ac3c'))
B.append(board('B30', 'The export in five steps; the first error already named the next problem.', 'implemented',
               'Five steps to a build', '10. Technical Description · Platform and engine', (556, 556),
               [('Pack', '169 files; no tests, tools or audits'), ('No templates', 'exit 1, as predicted'),
                ('ETC2/ASTC', 'refused; one project setting'), ('Final, from 2c48f55', 'exit 0; universal, ad-hoc signed')],
               [('p', 'First a pack'), ('n', 'without templates'), ('e', 'ETC2 ASTC'), ('f', 'the final export')],
               'IMPLEMENTED · F26 built and run headless · play PENDING',
               'Log lines, read from Git (evidence/a10/export/)', layout='image', image='media/panels/export.png'))
B.append(board('B31', 'The state claimed, and how narrow it is.', 'pending', 'The claim, and its size',
               'Status at A10 · F26', (72, 72),
               [('TinKnockout.zip', 'SHA-256 f60de182…cf9ed0'), ('Headless, 300 frames', 'exit 0'),
                ('Not shown', 'another Mac, Intel, Gatekeeper quarantine'),
                ("Owed (Tharun)", 'a round, the save after relaunch, --print-fps')],
               [('h', 'a zip with this hash'), ('r', 'three hundred frames'), ('n', "What it doesn't show"),
                ('o', 'Until Tharun plays it')],
               'PENDING · "export-ready on this Mac only, with Tharun\'s play of the export pending"',
               'README "State claimed"; TEST-REPORT A10-10'))
B.append(beat('B32', 'VERDICT', 'VERDICT — the GDD as a contract: tested / implemented / corrected / pending / proposed; '
              'what AI did and what stays human.', 'ClaudeVerdictArtifact', {
                  'artifactTitle': 'walker-tinknockout-tharun-m · Assignment 10',
                  'artifactHeading': f'VERDICT · game source {REV} · GDD v2.0',
                  'brandLabel': 'WALKER · GODOT 4.7.2 · GAME DESIGN DOCUMENT',
                  'artifactLines': [
                      'TESTED  17 of 35 rows · 34 check runs, 0 unexpected',
                      'IMPLEMENTED  macOS export, built and run headless',
                      "CORRECTED  audit 2's write-up, in the open (revision 3)",
                      "PENDING  7 human rows: fair and fun, relaunch, two looks, fps, untuned numbers, R6's open question",
                      'PROPOSED  six nights, five toys, pickups, Versus',
                      "AI organised, traced and ran · Tharun owns scope, fairness and whether it's worth playing"]},
              [{'at': '0.10', 'event': 'verdict artifact lines land'}]))
B.append(beat('B33', 'VERDICT', 'VERDICT — the five Supervisory Capacities, moments chosen by Tharun (Claude drafts, '
              'approved as is 2026-12-17).', 'ClaudeVerdictArtifact', {
                  'artifactTitle': 'walker-tinknockout-tharun-m · Assignment 10',
                  'artifactHeading': "FIVE SUPERVISORY CAPACITIES · Claude's drafts, approved by Tharun",
                  'brandLabel': 'WALKER · SUPERVISORY CAPACITIES',
                  'artifactLines': [
                      'PA  Plausibility Auditing · the A9 editor run that caught what headless passed · 1561260',
                      'PF  Problem Formulation · rules R1–R5 in the A9 brief, before any brain code · 76d21f6',
                      "TO  Tool Orchestration · runs 0–7 in the brief's order, audits first · e305253 → 2c48f55",
                      'IJ  Interpretive Judgment · forget the retreat, keep the combo; punish only in reach · 1abb64c',
                      'EI  Executive Integration · the pitch cut to the overlay; every pinned timing kept · ba996e7']},
              [{'at': '0.10', 'event': 'five capacity lines land'}]))
B.append(beat('B34', 'YOUR_TURN', 'YOUR TURN — revise one design hypothesis and specify its test; Liam signs off.',
              'ClaudeComposerAsk', {
                  'greeting': 'Your turn.', 'topic': 'WALKER · YOUR TURN', 'segment': 'one design hypothesis',
                  'command': ('Please use Walker to take one row of my game design document marked Human decision '
                              'pending, rewrite it as a claim a player could prove wrong, and specify the one check, '
                              'automated or human, that would move it to Tested. Change no code.'),
                  'runningText': 'over to you…',
                  'output': ['■ predict first: which of your pending rows could fail?',
                             f'  SOURCE     game source {REV} · GDD.md v2.0 ({DOC_REV})',
                             '  NARRATION  written by Claude; approved by Tharun, 2026-12-17',
                             '  VOICE      Liam — Kokoro am_onyx, AI text-to-speech']},
              [{'at': '0.10', 'event': 'composer types the suggested prompt; source and credits land'}]))
B[-1]['shot']['motion'] = 'type-on'
B.append(beat('B35', 'OUTRO', 'OUTRO-LOCK — exact title, @NikBearBrown, slug-seeded mascot. Spoken, never scored; '
              '1.0 s silent tail.', 'ClaudeTitleOutro', {'title': TITLE, 'slug': SLUG},
              [{'at': '0.10', 'event': 'locked title card'}], kind='outro_voice'))
assert N['B35'] == f'{TITLE}. At Nik Bear Brown.'

# Image boards: with a 370 px image only two cards fit above the source line (pilot render, 2026-12-18),
# so each image board keeps its two most important cards.
IMAGE_CARDS = {
    'B05': [('Wind costs', 'Tested (F04)', 'Every action costs wind'),
            ('"About 59 damage"', 'arithmetic, not a measured fight', 'Fifty-nine damage')],
    'B07': [('Proposed (F28, F29)', 'main menu, night map, story, best of 3', 'a main menu'),
            ('Built at A10', 'title and pause menus (F01, F02 Tested)', 'What A ten built')],
    'B09': [('Bolt and Rivet', 'in the game (F20); the AI Tested (F08)', 'Two fighters exist'),
            ('Five more toys', 'Proposed (F32); numbers untuned (F34)', 'The other five')],
    'B10': [('Six nights', 'Proposed (F28)', 'None of it is in the build'),
            ('Built', 'night 1 only, no panels (P0 wants nights 1–3)', 'The build stops')],
    'B11': [('Rule', '1.5× damage, 0.80 s knockdown on Rewind or Empty', 'one and a half times'),
            ('Open', 'does Rivet collect? → audit 2', 'the second audit')],
    'B12': [('Proposed (F30, F31)', 'hop, overwind, pickups, hazards', 'a hop'),
            ('Built', 'night 1, the goldfish bowl', 'Only night one')],
    'B14': [('Measured', 'helmet vs castle 1.02 : 1', 'measure contrast'),
            ('Look checks owed (F16, F18)', 'a headless test draws nothing', 'a headless test')],
    'B16': [('Seam', 'human, AI or player 2 fill the same intent', 'by filling in its intent'),
            ('Proposed', 'FighterData files, arena scenes', 'The FighterData files')],
    'B18': [('Delivered 1 · Changed 1', 'export (fps pending); overlay in, buffer out', 'Delivered: one'),
            ('Dropped 3', 'Fighter scene, three animations, AnimationTree', 'Dropped: three')],
    'B30': [('Predicted', 'no templates → exit 1', 'without templates'),
            ('Not predicted', 'ETC2/ASTC refused; one project setting', 'ETC2 ASTC')],
}
for b in B:
    if b['beat_id'] in IMAGE_CARDS:
        cs = IMAGE_CARDS[b['beat_id']]
        assert b['shot']['remotion']['props']['layout'] == 'image'
        keys = [f'c{i}' for i in range(len(cs))]
        b['shot']['anchors'] = [[k, c[2]] for k, c in zip(keys, cs)]
        b['shot']['remotion']['props']['cards'] = [{'label': c[0], 'text': c[1]} for c in cs]
        b['shot']['remotion']['props']['cues'] = [{'at': k, 'card': i} for i, k in enumerate(keys)]
        b['shot']['show'] = b['shot']['show'][:1] + [{'at': k, 'event': f'card {i + 1} lights: {c[0]}'}
                                                     for i, (k, c) in enumerate(zip(keys, cs))]

# Beats whose frame embeds a REAL image (a Movie Maker game frame or a GDD figure from Git) are typed STILL,
# as A9 did, so GATE T does not read the image's own diegetic text (game HUD, figure labels) as film type.
# The film's own type on those beats is still checked: _tools/selfcheck.py runs GATE T's unmodified functions
# on their frames with the image box masked to the page colour (_qc/SELFCHECK.md).
IMAGE_BOX = {'GodotDesignBoard': [1676, 545, 3629, 1285]}   # 4K px; the layout:'image' container
for b in B:
    if b['beat_id'] in IMAGE_CARDS or b['beat_id'] == 'B21':
        sh = b['shot']
        sh['type'] = 'STILL'
        sh['source'] = 'own'
        sh['typecheck'] = {'embedded_image': sh['remotion']['props']['image'] if not sh['remotion']['props']['image'].startswith('data:') else 'embedded',
                           'mask': IMAGE_BOX.get(sh['remotion']['pattern'], 'detected in the asset panel by _tools/selfcheck.py'),
                           'checked_by': '_tools/selfcheck.py -> _qc/SELFCHECK.md'}

# B22 (audit-1 log panel): Gate V's whole-frame average-ink contrast counts the panel outline, the card
# borders and the tinted highlight rows as "ink", so it reads 0.24 although every line of text is dark ink.
# The toolkit's documented answer is declared text regions; each must pass on its own. Measured by Claude
# on media/B22.mp4 at 2, 15, 50, 85 and 97 % of the beat: all 12 regions pass.
B22_REGIONS = [{"label": "title", "box": [0.0531, 0.0444, 0.4375, 0.1111]}, {"label": "status chip and label", "box": [0.055, 0.1333, 0.575, 0.1889]}, {"label": "log header and FRESH rows", "box": [0.075, 0.2867, 0.925, 0.3511]}, {"label": "REMATCH and RESTART rows (tinted)", "box": [0.0762, 0.3533, 0.9237, 0.4167]}, {"label": "attack-order FRESH row", "box": [0.075, 0.42, 0.925, 0.4811]}, {"label": "attack-order rows (tinted)", "box": [0.0762, 0.4833, 0.9237, 0.5456]}, {"label": "log source line", "box": [0.0781, 0.7278, 0.5, 0.7556]}, {"label": "card 1 text", "box": [0.0675, 0.8089, 0.2637, 0.8756]}, {"label": "card 2 text", "box": [0.2913, 0.8089, 0.4875, 0.8756]}, {"label": "card 3 text", "box": [0.515, 0.8089, 0.7113, 0.8756]}, {"label": "card 4 text", "box": [0.7394, 0.8089, 0.9356, 0.8756]}, {"label": "source line", "box": [0.0531, 0.9278, 0.45, 0.9578]}]
for b in B:
    if b['beat_id'] == 'B22':
        b['qc'] = {'contrast_regions': B22_REGIONS,
                   'contrast_reason': 'Dark ink text on cream and on the tinted rows; the whole-frame average '
                                      'counts the panel outline, card borders and row tints as ink. Every '
                                      'text line and card is declared as its own region and must pass.'}

# GDD section coverage (every top-level heading once)
COVER = {
    'Contents': {'exclusion': 'A navigation list with no design content; the film follows its order instead.'},
    'Status at A10': ['B02', 'B03', 'B04', 'B09', 'B17', 'B25', 'B31', 'B32'],
    '1. Name of the Game': ['B05'], '2. Concept': ['B05', 'B06'], '3. Game Flow': ['B07'],
    '4. Game Elements and Assets': ['B08'], '5. Main Characters': ['B09', 'B21', 'B22', 'B23', 'B24', 'B25'],
    '6. Story': ['B10'], '7. Gameplay': ['B11', 'B12', 'B13'], '8. Graphics and Styling': ['B14'],
    '9. Music and Sound Effects': ['B15'],
    '10. Technical Description': ['B16', 'B17', 'B26', 'B27', 'B28', 'B29', 'B30', 'B31'],
}


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def data_uri(rel):
    p = REEL / rel
    mime = {'.jpg': 'image/jpeg', '.png': 'image/png', '.svg': 'image/svg+xml'}[p.suffix]
    return f'data:{mime};base64,' + base64.b64encode(p.read_bytes()).decode()


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else 'write'
    path = REEL / 'beat_sheet.json'
    if mode in ('--embed', '--compact'):
        sheet = json.loads(path.read_text())
        for b in sheet['beats']:
            p = b['shot'].get('remotion', {}).get('props', {})
            if mode == '--embed' and p.get('image', '').startswith('media/') and not (REEL / p['image']).is_file():
                print('embed: missing', b['beat_id'], p['image'])
            elif mode == '--embed' and p.get('image', '').startswith('media/'):
                b['shot']['image_file'] = p['image']; p['image'] = data_uri(p['image'])
            elif mode == '--compact' and b['shot'].get('image_file'):
                p['image'] = b['shot'].pop('image_file')
        path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + '\n')
        print(mode, 'done'); return
    old = {b['beat_id']: b for b in json.loads(path.read_text())['beats']} if path.exists() else {}
    keep = ('actual_duration_s', 'audio_file', 'voice_duration_s', 'lead_silence_baked', 'outro_tail_s',
            'render_duration_s', 'build')
    for b in B:
        o = old.get(b['beat_id'])
        if o and o['narration_text'] == b['narration_text']:
            for k in keep:
                if k in o:
                    b[k] = o[k]
            if o['shot'].get('cue_times'):
                b['shot']['cue_times'] = o['shot']['cue_times']
            rem, orem = b['shot'].get('remotion'), o['shot'].get('remotion')
            if rem and orem and 'durationSeconds' in orem['props']:
                rem['props']['durationSeconds'] = orem['props']['durationSeconds']
                # cue seconds are not kept: rerun patch_timing.py after this script
            if rem and orem and orem.get('rendered'):
                rem['rendered'] = orem['rendered']
    meta = {
        'title': TITLE, 'slug': SLUG, 'topic': 'WALKER · GAME DESIGN DOCUMENT · ASSIGNMENT 10', 'kind': 'godot-gdd',
        'playlist': 'Walker', 'brand': 'claude-liam', 'audience': 'CSYE 7270 reviewers and Walker users',
        'register': 'Teardown', 'engine': 'kokoro', 'voice': 'am_onyx', 'voice_kokoro': 'am_onyx',
        'palette': 'claude', 'style_preset': 'claude', 'aspect_ratio': '16:9', 'captions': False,
        'channel_title': '@NikBearBrown', 'channel': '@NikBearBrown', 'presenter': 'Liam (in for Bear)',
        'persona': 'Liam (in for Bear)', 'episode_id': 'walker-tinknockout-tharun-m-a10-gdd', 'mode': 'walker',
        'greeting_note': "Ciao (Italian); earlier Tin Knockout reels used Merhaba and Hola. Wagwan is Bear's only.",
        'game': {'name': 'walker-tinknockout-tharun-m', 'revision': REV, 'documents_revision': DOC_REV,
                 'godot_path': 'godot', 'engine_version': '4.7.2.stable.official.ed1daf0bf',
                 'renderer': 'Forward+ (Vulkan/MoltenVK)', 'gdd_sha256': GDD_SHA},
        'student': 'Tharun Maheswararao', 'course': 'CSYE 7270 Fall 2026 · Assignment 10 · Film 2',
        'narration_author': 'Claude (AI-written v1, 2026-12-17); approved by Tharun as is, no edits',
        'note': ('godot-gdd walker film of GDD.md v2.0. Game source shown: 2c48f55. Three Movie Maker captures with '
                 'scripted input (Input.parse_input_event only) on a git-archive copy, HOME=scratch-home-film2. '
                 'B00 is an illustrative reconstruction; editor and reading views are labelled reconstructions.'),
    }
    path.write_text(json.dumps({'metadata': meta, 'beats': B}, indent=1, ensure_ascii=False) + '\n')
    # evidence ledger
    sections = []
    heads = [l[3:].strip() for l in GDD if l.startswith('## ')]
    assert sorted(heads) == sorted(COVER), (heads, list(COVER))
    for h in heads:
        c = COVER[h]
        sections.append({'heading': h, **({'beat_ids': c} if isinstance(c, list) else c)})
    ev = []
    for rel, how, sup in EVIDENCE:
        if (REEL / rel).is_file():
            ev.append({'path': rel, 'sha256': sha(REEL / rel), 'method': how, 'supports': sup})
        else:
            print('evidence missing (not yet built):', rel)
    led = {'schema_version': 1,
           'document': {'path': 'GDD.md', 'revision': DOC_REV, 'sha256': GDD_SHA, 'version': '2.0 (2026-12-17)'},
           'game_source': REV, 'sections': sections, 'excerpts': EXCERPTS, 'evidence': ev}
    (REEL / 'gdd-evidence.json').write_text(json.dumps(led, indent=1, ensure_ascii=False) + '\n')
    print('beats', len(B), 'excerpts', len(EXCERPTS), 'evidence', len(ev))


EVIDENCE = [
    ('evidence/gdd-sha256.txt', 'sha256 of GDD.md at e29ac3c and in the working tree', 'the document version the excerpts come from'),
    ('evidence/source-identity.txt', 'git rev-parse, git diff --stat 2c48f55 HEAD -- godot teach scripts, git archive hash',
     'every code panel and capture shows game source 2c48f55'),
    ('evidence/status-counts.txt', 'script count of GDD lines 46-80 status column', 'B03 and B32 counts (17/5/7/6 of 35)'),
    ('evidence/export-final-zip-check.txt', 'read-only unzip of build/macos/TinKnockout.zip in the scratchpad; shasum, file, codesign -dv, diff -rq',
     'B30: the final zip is universal and ad-hoc signed (app-inspection.txt covers the earlier zip)'),
    ('evidence/capture/front_door-capture-log.txt', 'Movie Maker windowed capture log, scripted input', 'B05, B07, B11, B20 footage and held frames'),
    ('evidence/capture/f2_overlay-capture-log.txt', 'Movie Maker windowed capture log, scripted input', 'B21 held frame'),
    ('evidence/capture/prop_room-capture-log.txt', 'Movie Maker windowed capture log, scripted input', 'B08 footage'),
    ('evidence/capture/captures.sha256', 'sha256 of the encoded takes and stills (media gitignored)', 'which media each beat used'),
    ('evidence/panels.sha256', 'sha256 of media/panels/*.png built by _tools/make_panels.py from git', 'B18, B22, B29, B30 panels'),
]

if __name__ == '__main__':
    main()
