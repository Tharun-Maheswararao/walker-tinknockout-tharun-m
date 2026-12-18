#!/usr/bin/env python3
"""Write coverage.json for the A10 walkthrough film from the capture records (film tool, Claude).

Every time is a MOVIE frame of the take / 60 (Movie Maker at --fixed-fps 60: one PNG per process frame,
frame00000000.png = movie frame 0). Event frames are read from evidence/runs/capture/<take>/events.txt and
ticks.txt (the driver's own log of that capture), never typed in by hand. Hashes are of the encoded MP4s.
"""
import hashlib, json, re
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
CAP = REEL / 'evidence/runs/capture'
BUILD_ID = '873ac08cf3bc4daf1ac8c4b1dfed7caf59c7643e2e6c789d17c3207dcdd2e4a8'   # sha256(git archive --format=tar 2c48f55 godot)
FPS = 60.0


def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for c in iter(lambda: f.read(1 << 20), b''):
            h.update(c)
    return h.hexdigest()


def events(take):
    out = []
    for ln in (CAP / take / 'events.txt').read_text().splitlines():
        m = re.match(r'EVENT tick (\d+) frame (\d+) fight_f (-?\d+): (.*)', ln)
        if m:
            out.append((int(m[2]), int(m[3]), m[4]))
    return out


def ev(take, pattern, nth=0):
    hits = [e for e in events(take) if re.search(pattern, e[2])]
    assert len(hits) > nth, (take, pattern)
    return hits[nth][0]


def tick_frame(take, f, rnd=1):
    """Movie frame of FIGHT tick f (row logged at the end of that tick) in round rnd."""
    for ln in (CAP / take / 'ticks.txt').read_text().splitlines():
        m = re.match(r'F (\d+) tick \d+ frame (\d+) round (\d+)', ln)
        if m and int(m[1]) == f and int(m[3]) == rnd:
            return int(m[2])
    raise KeyError((take, f, rnd))


def iv(take, beat, a, act, b, obs, riff):
    return {'capture': take, 'beat_id': beat, 'start_s': round(a / FPS, 3), 'action_s': round(act / FPS, 3),
            'end_s': round(b / FPS, 3), 'observation': obs, 'riff': riff}


def main():
    ALL = ['main2', 'relaunch2', 'restart', 'extras', 'save_corrupt', 'save_newer', 'export']
    takes = {t: t for t in ALL if (REEL / f'capture/{t}-4k60.mp4').exists()}
    caps = {}
    for t in takes:
        # the export take has no input at all (launch only); its "input log" is the command line it ran with
        log = f'evidence/runs/capture/{t}/' + ('command.txt' if t == 'export' else 'inputs.jsonl')
        caps[t] = {'path': f'capture/{t}-4k60.mp4', 'sha256': sha(REEL / f'capture/{t}-4k60.mp4'),
                   'build_id': BUILD_ID, 'method': 'scripted-input', 'input_log': log}
    M = 'main2'
    m_last = int(re.search(r'png frames (\d+)', (CAP / M / 'encode.txt').read_text())[1]) - 1
    F = []

    def feat(fid, *ev_, status='implemented', reason=None):
        d = {'id': fid, 'status': status, 'evidence': list(ev_)}
        if reason:
            d['reason'] = reason
        F.append(d)

    prop_open = ev(M, 'prop room open')
    space = ev(M, 'Space: drop')
    esc_back = ev(M, 'Esc: back to the title')
    intro = ev(M, 'round 1 INTRO')
    f2 = ev(M, 'F2: Rivet AI overlay on')
    fight0 = tick_frame(M, 0)
    cork = ev(M, r'HP rivet 100\.0 -> 90\.0')
    blocked1 = ev(M, 'HIT rivet .* blocked true')
    punish1 = ev(M, 'HIT bolt jab blocked false')
    retreat = tick_frame(M, next(int(re.match(r'F (\d+)', l)[1]) for l in (CAP / M / 'ticks.txt').read_text().splitlines() if 'retreating true' in l))
    mistake = ev(M, 'the mistake begins')
    empty = ev(M, 'Bolt EMPTY')
    r6 = ev(M, 'R6:')
    r6hit = ev(M, r'HIT rivet jab blocked false -> bolt')
    f3on = ev(M, r'F3 pressed .*on')
    f3off = ev(M, r'F3 pressed .*off')
    paused = ev(M, 'paused: pause menu')
    resume = ev(M, 'Resume: fight continues')
    corkr = ev(M, r'HP rivet 48\.0 -> 33\.0')
    ko = ev(M, 'K.O.: winner bolt')
    title_best = ev(M, 'Esc on K.O.')
    quit_ = ev(M, 'Quit focused')
    rewind_bolt = tick_frame(M, next(int(re.match(r'F (\d+)', l)[1]) for l in (CAP / M / 'ticks.txt').read_text().splitlines() if '| bolt REWIND' in l))

    feat('launch-title-no-best', iv(M, 'B02', 0, 30, 150, 'The game opens on its title menu with Start fight focused; "No best yet" under the menu (scratch save folder empty).', 'A first launch says so plainly; the keyboard works from frame one because focus is set in code.'))
    feat('title-menu-keyboard', iv(M, 'B03', 140, 152, prop_open + 20, 'Down moves focus from Start fight to Prop room; Enter opens the prop room.', 'Real Button nodes, keyboard only, with accessible names.'),
         iv(M, 'B04', esc_back + 40, intro - 3, intro + 30, 'Up moves focus back to Start fight; Enter starts ROUND 1.', 'Focus returns where the player left it.'))
    feat('prop-room-a3-props', iv(M, 'B03', prop_open - 2, prop_open + 10, space, 'The A3 castle, winding key and toy box in the 3D prop room.', 'Earlier layers are still in the build, reachable from the menu.'))
    feat('prop-room-key-drop', iv(M, 'B03', prop_open, prop_open + 30, space - 2, 'The RigidBody3D key falls onto the toy box lid and rests (key bottom 0.7486 m, lid 0.75 m, asleep).', 'Clearance is measured, not "never inside".'),
         iv(M, 'B03', space - 10, space + 4, esc_back - 4, 'Space drops the key again; it rests the same way.', 'Repeatable interaction.'))
    feat('prop-room-esc-focus', iv(M, 'B03', esc_back - 20, esc_back, esc_back + 50, 'Esc returns to the title with Prop room focused.', 'Small courtesy, tested in test_prop_room.'))
    feat('painted-tin-toy-box-a5', iv(M, 'B03', prop_open, prop_open + 30, space, 'Two toy boxes in the A5 painted-tin materials, fresh (red, the key lands on it) and worn, rendered at 640x360 in a SubViewport.', 'A5 layer in context (the look is a human check, A10-4).'))
    feat('round-intro', iv(M, 'B04', intro - 5, intro + 2, fight0 + 20, 'ROUND 1 banner, then FIGHT!', '1.3 s intro before control.'))
    feat('ai-overlay-f2-a9', iv(M, 'B04', f2 - 10, f2 + 2, fight0 + 60, 'F2 during the intro; the overlay appears with seven scored actions on the first think.', 'The overlay only reads the brain.'))
    feat('pop-gun-cork', iv(M, 'B04', fight0, cork - 20, cork + 30, "Bolt's cork crosses the bowl and hits Rivet: 100 → 90.", 'Thirty wind for ten damage at range.'))
    feat('core-loop-spend-wind', iv(M, 'B05', fight0, punish1 - 10, retreat, "Bolt's and Rivet's spring dials fall with every move; Rivet's falls fastest.", 'Every move costs spring.'))
    feat('block-front', iv(M, 'B05', blocked1 - 20, blocked1, blocked1 + 20, "Rivet's jab hits Bolt's block (Bolt 100 → 98.6, chip).", 'Blocking costs no wind, but only covers the front.'))
    feat('jab-clip-a7', iv(M, 'B05', punish1 - 20, punish1 - 5, punish1 + 20, "Bolt's jab: the A7 jab_action clip leans the body in; it lands in Rivet's recovery.", 'Animation wired to the action, on its tick.'))
    feat('impact-bursts-a6', iv(M, 'B05', punish1 - 10, punish1, punish1 + 20, 'An impact burst at every hit (and a blocked variant on blocked hits).', 'Feedback at the contact point.'))
    feat('rivet-retreat-r1', iv(M, 'B06', retreat - 30, retreat, mistake, 'Rivet\'s wind drops below 25: the overlay shows "retreating until wind 90" and retreat 0.95.', 'Utility AI doing its job in a real fight.'))
    feat('empty-stall-failure', iv(M, 'B06', mistake - 20, empty, r6hit + 40, 'Bolt jabs with his last 7 wind; the jab lands, then he stalls EMPTY in reach.', 'The genuine failure: spending the last of the spring.'))
    feat('r6-punish-a10', iv(M, 'B06', empty - 10, r6, r6hit + 40, 'Rivet (retreating) jabs the EMPTY Bolt at 0.97; Bolt 90.4 → 79.9 and is knocked down.', 'A10 rule R6, from audit 2.'))
    feat('frame-data-overlay-f3', iv(M, 'B06', f3on - 5, f3on + 2, empty + 30, 'F3 shows both fighters\' state, ticks in state, attack phase and wind; BOLT EMPTY.', 'Read-only frame data; the fight is identical with it on.'),
         iv(M, 'B08', f3off - 30, f3off + 2, f3off + 30, 'F3 again: the overlay hides.', 'Toggle.'))
    feat('pause-menu-resume', iv(M, 'B07', ev(M, r'F2 pressed .*off') - 20, paused + 2, resume + 30, 'F2 off first (its panel covers the centre banners); Esc: PAUSED with Resume / Restart round / Quit to title, Resume focused; Enter resumes.', 'The pause flag freezes; the menu only drives it.'))
    feat('recovery-rewind-core-loop', iv(M, 'B08', r6hit + 40, rewind_bolt, corkr + 60, 'At 0 wind Bolt can only rewind; he rewinds while Rivet retreats and rewinds; a cork catches the rewinding Rivet (48 → 33).', 'Recovery is the same loop: back off, rewind.'))
    feat('rewind-tint-a5', iv(M, 'B08', rewind_bolt - 10, rewind_bolt + 2, rewind_bolt + 60, 'The rewinding fighter takes the A5 rewind tint.', 'A5 shader in play.'))
    feat('wind-key-clip-a7', iv(M, 'B08', rewind_bolt - 10, rewind_bolt + 2, rewind_bolt + 60, 'The winding key turns while Bolt rewinds (A7 wind_key_cycle).', 'Second A7 clip, wired to rewind.'))
    feat('wind-steam-a6', iv(M, 'B08', rewind_bolt - 30, rewind_bolt, rewind_bolt + 60, 'Steam vents from the keys below 25 wind.', 'A6 effect B, driven by the wind the fighter announces.'))
    feat('ko-win', iv(M, 'B09', ko - 60, ko, ko + 120, 'Bolt\'s jab K.O.s Rivet: "K.O.", "BOLT WINS", "NEW BEST! 14.83 s".', 'Completion.'))
    feat('best-time-saved', iv(M, 'B09', ko - 10, ko, title_best + 120, 'The K.O. screen reports a new best; after Esc the title reads "Fastest win: 14.83 s".', 'Written at the K.O. tick.'))
    feat('quit-from-title', iv(M, 'B09', quit_ - 60, quit_ + 1, m_last, 'Down, Down to Quit, Enter: the game process ends (the movie ends at its last frame).', 'A real quit, so the relaunch reads the file.'))
    if 'relaunch2' in takes:
        r_last = int(re.search(r'png frames (\d+)', (CAP / 'relaunch2/encode.txt').read_text())[1]) - 1
        feat('best-time-after-relaunch', iv('relaunch2', 'B10', 0, 30, min(r_last, 238), 'A new launch with the same scratch folder: the title reads "Fastest win: 14.83 s".', 'The persisted datum survives a restart.'))
    if 'restart' in takes:
        rr = 'restart'
        r_ret = ev(rr, 'Rivet retreating')
        r_pause = ev(rr, 'paused: pause menu')
        r_restart = ev(rr, 'Restart round')
        r_f1 = tick_frame(rr, 1, 2)
        r_title = ev(rr, 'Quit to title')
        feat('round-reset-a10', iv(rr, 'B12', r_restart - 30, r_restart, r_f1 + 60, 'After Restart round Rivet is no longer retreating (cooldown 0.60) and walks in (advance 0.50) at full wind.', 'A10 rule from audit 1.'))
        feat('pause-restart-round', iv(rr, 'B12', r_pause - 10, r_restart, r_restart + 40, 'Pause menu: Down to Restart round, Enter: ROUND 1 again.', 'Second pause-menu button.'))
        feat('pause-quit-to-title', iv(rr, 'B12', r_title - 120, r_title, r_title + 60, 'Pause menu: Quit to title; the title with Start fight focused.', 'Third pause-menu button.'))
    if 'extras' in takes:
        x = 'extras'
        x_f1 = ev(x, 'F1: hitboxes on')
        x_m = ev(x, 'M: music off')
        x_n = ev(x, 'N: effects off')
        x_mn = ev(x, 'M, N: music and effects back on')
        x_swing = ev(x, 'Bolt swings the cutlass')
        x_blk = ev(x, 'HIT bolt cutlass blocked true')
        x_ko = ev(x, 'K.O.: winner rivet')
        x_r = ev(x, 'R: rematch')
        x_f0 = tick_frame(x, 0, 2)
        feat('f1-hitboxes', iv(x, 'B13', x_f1 - 10, x_f1 + 2, x_f1 + 120, 'F1 draws the hit and hurt boxes over both fighters.', 'A debug view from A1, still on its key.'))
        feat('mute-keys-m-n', iv(x, 'B13', x_m - 10, x_m + 2, x_mn + 30, 'M mutes the music, N mutes the effects, then both come back (heard in the game audio track).', 'Both mute keys work in the finished game.'))
        feat('cutlass-by-bolt', iv(x, 'B13', x_swing - 20, x_swing, x_blk + 30, "Bolt's cutlass (K, 22 wind) meets Rivet's block: 100 to 97.4 chip.", 'The big swing, and why a blocked one is a waste.'))
        feat('rivet-wins-best-unchanged', iv(x, 'B13', x_ko - 60, x_ko, x_ko + 120, 'Bolt stops defending; Rivet K.O.s him. "RIVET WINS"; the best stays 14.83 s.', "Rivet's wins never count toward the best."))
        feat('ko-rematch-r', iv(x, 'B13', x_r - 30, x_r - 1, x_f0 + 40, 'R on the K.O. screen: ROUND 1 again, both fighters at full health and wind.', 'Rematch without a menu.'))
    for t, label, obs in [('save_corrupt', 'corrupt', 'A cut-off save file: the title reads "No best yet", the game warns and stays playable; the file is left alone.'),
                          ('save_newer', 'newer', 'A version-2 save file: the title reads "No best yet", the game warns and turns saving off for the session; the file is byte-identical afterwards.')]:
        if t in takes:
            tr = ev(t, 'title reads')
            feat(f'save-{label}-file', iv(t, 'B11', 0, 30, tr, obs, 'A bad save never takes the game down, and a newer one is never overwritten.'))
    if 'export' in takes:
        feat('macos-export-launch', iv('export', 'B14', 0, 30, 200, 'The exported walker-tinknockout.app launches to its title and reads the same scratch save: "Fastest win: 14.83 s". No input.', "Export launch only; play and FPS are Tharun's checks."))

    for fid, reason in [
        ('gdd-six-nights-story', 'GDD.md F28/F29 Proposed: main menu with five modes, night map, story panels, best of 3, sudden death; not built.'),
        ('gdd-more-opponents', 'GDD.md F32 Proposed: five more opponents and arenas; not built.'),
        ('gdd-hop-overwind-specials', 'GDD.md F30 Proposed: hop, overwind, wind-up specials; not built.'),
        ('gdd-pickups-hazards', 'GDD.md F31 Proposed: toy-box spawner, pickups, hazards; not built.'),
        ('gdd-versus-rebinding', 'GDD.md F33 Proposed: versus, workbench, rebinding, player 2; not built.'),
        ('rivet-steps-in-out-of-reach', 'GDD.md F11 Human decision pending (CHANGE-BRIEF revision 3): not built.'),
    ]:
        F.append({'id': fid, 'status': 'planned', 'reason': reason, 'evidence': []})

    cov = {'schema_version': 1,
           'game': {'name': 'walker-tinknockout-tharun-m (Tin Knockout)', 'build_id': BUILD_ID,
                    'revision': '2c48f55', 'build_id_method': 'sha256 of `git archive --format=tar 2c48f55 godot`',
                    'engine': 'Godot 4.7.2.stable.official.ed1daf0bf, Forward+ (Vulkan/MoltenVK), macOS 15.6.1, Apple M4'},
           'captures': caps,
           'features': F}
    (REEL / 'coverage.json').write_text(json.dumps(cov, indent=1) + '\n')
    print('coverage.json:', len([f for f in F if f['status'] == 'implemented']), 'implemented,',
          len([f for f in F if f['status'] == 'planned']), 'planned')


if __name__ == '__main__':
    main()
