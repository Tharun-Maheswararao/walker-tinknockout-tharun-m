# SCRIPT.md — A10 Film 1 (godot-walkthrough, walker), narration v2 (approved as drafted)

- **Written by:** Claude, 2026-12-17 (v1) and 2026-12-18 (v2: the save-failure launches, the extras take and the F2 fix added after the captures). The narration is AI-written. It does not reuse Tharun's prose. On-screen quotes of documents and recorded output are labelled as such.
- **Status: APPROVED AS DRAFTED by Tharun, 2026-12-18** (his answer "Approve as drafted", given in this Claude Code session, to the question "Does Tharun approve the narration and make his four ⟨TH⟩ choices?"). No word was changed. All four ⟨TH⟩ defaults stand: B11 shows the corrupt-save frames as captured, username path included; B12 keeps the "Tharun's decision" label and the stale-overlay remark; B16 offers the open question as an experiment; B17's title is "Tin Knockout, Final Walkthrough". His approval covers this narration text only, not the rendered film, which he has not watched. Nothing here says Tharun played, checked or approved anything he has not: every A10 human check is still open (TEST-REPORT.md A10-4 to A10-13, read 2026-12-18 at `e29ac3c`).
- **Voice:** Liam, in for Bear (local Kokoro `am_onyx`). Numbers are written as they should be spoken.
- **Episode title (the outro re-reads it):** "Tin Knockout, Final Walkthrough".
- **Length:** counted by `_tools/count_words.py`; see the last line of this file. At the A7–A9 films' Kokoro rate (about 190 words a minute) that is the spoken time. The action plays at normal speed under it; when the narration is longer than the action, the extra time is a labelled HELD FRAME or REPLAY, never slowed play.
- **Footage:** Movie Maker captures made for this film at game source `2c48f55`, all SCRIPTED INPUT except the export take, which has no input at all (CAPTURE.md). The fight beats use one continuous take, `main2`, from launch to quit.
- **Game sound:** the captures carry the game's own sound (Movie Maker's WAV). Plan: keep it quietly under the narration in the gameplay beats (A2's sound, in context), up full where the narration pauses (the M and N keys in B13), and none on the bookends or the outro card. See SHOTLIST.md.
- **Fact column:** every number spoken is traced to a capture log (`evidence/runs/capture/<take>/`), the code at `2c48f55`, or a committed record.

**Decisions for Tharun are marked ⟨TH⟩** (lines that state his decision, opinion or judgement, or a choice that is his to make). Each has a drafted default.

---

## Opening

### B00 — ASK · ClaudeComposerAsk
**On screen:** the composer, labelled RECONSTRUCTED PROMPT — illustrative, not a transcript. Prompt: "Please use Walker to convert my game design document about tin wind-up toys boxing in an empty goldfish bowl into a finished, playable Godot game: a title and pause menu, a saved best time, a 3D prop room, a frame-data overlay, and a macOS build." Output lines: `walker-tinknockout-tharun-m · Godot 4.7.2 · Forward+ · 2c48f55`; `title + pause menus · best time saved · prop room · F3 · macOS export`; the label.

> Hola, this is Liam, in for Bear. Today, the final project of Tin Knockout, Tharun Maheswararao's game about tin wind-up toys boxing in an empty goldfish bowl. Assignment ten asks for the finished game, played from launch to quit. The prompt on screen is an illustrative reconstruction, not a saved transcript.

| Fact | Source |
|---|---|
| The A10 scope (menus, best time, prop room, F3, macOS export) | CHANGE-BRIEF.md §1, §3–§5 (Tharun's decisions of 2026-12-17) |

### B01 — BLUF · BrutalistHesitantWriter
**On screen:** "Tin Knockout, finished: / one round against Rivet, / a best time that survives a restart, / a Mac build for every Mac." The words "every Mac" are struck and corrected to "this Mac only".

> Here's what got built. One round: you play Bolt, against Rivet, a toy run by a utility AI. A title menu and a pause menu, keyboard only. Your fastest win, saved to disk. A prop room, where a winding key drops onto a toy box. A frame-data overlay on F3. And a Mac build. Careful with that last one. It's export-ready on this Mac only, and Tharun's own play of the exported build is still to come.

| Fact | Source |
|---|---|
| One round, Bolt vs Rivet, utility AI | README.md (top section); CHANGE-BRIEF.md §1 |
| "export-ready on this Mac only", play of the export pending | README.md "State claimed"; TEST-REPORT.md A10-10 (HUMAN CHECK not done) |

---

## The game, from launch (main2 take)

### B02 — LAUNCH · main2, title
**On screen:** the title as launched, held. Labels: MOVIE MAKER CAPTURE · SCRIPTED INPUT, not a playtest · game source 2c48f55 · 4K60 · scratch save folder, empty at launch.

> Everything from here on is a real run of the game, at source revision two c four eight f five five, recorded at 4K with Godot's Movie Maker. A script presses the keys, so this is scripted input, not a playtest. The save folder is a scratch folder, empty at launch, so the title says: no best yet. Focus starts on Start fight, set in code, so the keyboard works from the first frame.

| Fact | Source |
|---|---|
| Revision, Movie Maker, 4K60, scripted input | CAPTURE.md |
| Scratch save folder empty at launch; title text "No best yet" | `evidence/runs/capture/main2/save-before.txt`; capture log `FILM title text: No best yet`; frame check `_qc/capture/` |
| Focus set in code | `godot/ui/menus.gd` `refresh()` (`grab_focus.call_deferred()`); CHANGE-BRIEF.md §4 |

### B03 — PROP ROOM · main2
**On screen:** Down, Enter; the prop room; the key falls and rests on the red box; Space; it falls again; Esc; the title with Prop room focused. Readout: the key's measured clearance.

> Down, Enter: the prop room. These are the Blender props from assignment three: the sunken castle, the winding key, and the toy box, twice, in the two painted-tin materials from assignment five, fresh and worn. New in this build: a second key, as a rigid body. It drops from one point six metres onto the fresh box and comes to rest on the lid. Measured in this take, its lowest point sits one point four millimetres into the lid's top, inside the two-centimetre tolerance the test allows. Space drops it again: the same rest. The room renders at the game's own six-forty by three-sixty, which is why its edges step at 4K. Escape goes back, and focus lands on Prop room, where you left it.

| Fact | Source |
|---|---|
| Castle, winding key, toy box from A3 | README.md A3 section; `godot/prop_room/prop_room.tscn` (`castle`, `windkey`, `toybox`, `toybox_worn`) |
| Two toy boxes, `toybox_fresh` and `toybox_worn` (A5 painted tin) | README.md A5 section ("Two materials … on two toy boxes"); `prop_room/materials/toybox_worn.tres` (`painted_tin.gdshader`) |
| A second key as a RigidBody3D, 0.3 kg, dropped from 1.6 m over the fresh box (x 2.0) | `godot/prop_room/prop_room_play.gd` (`DROP`, `BOX_X`, `mass`) |
| Key bottom 0.7486 m, lid top 0.75 m (−1.4 mm), on the lid, asleep, both drops | capture events "prop room after first/second drop" (the scene's read-only `key_bottom()`, `lid_top()`) |
| Tolerance 0.02 m | TEST-REPORT.md A10-8 |
| 640 × 360 SubViewport | `godot/game/main.gd` `open_prop_room()` (`vp.size = Vector2i(640, 360)`); frames `_qc/capture/` (stepped edges) |
| Esc returns with focus on Prop room | `main.gd` `close_prop_room()` → `menus.refresh("PropRoomButton")`; driver focus check |

### B04 — START · main2
**On screen:** Up, Enter: ROUND 1; F2 during the intro; FIGHT!; Bolt's cork pop lands. The AI overlay fills in on the first think.

> Up, Enter: Start fight. During the round intro, F2 turns on Rivet's overlay from assignment nine: seven actions, each scored between zero and one, the choice in gold. Bolt opens with the cork pop-gun. Thirty wind, ten damage, and it lands. Everything you see is the game's generated art from assignment two, and everything you hear, quietly, is its generated sound.

| Fact | Source |
|---|---|
| F2 overlay: 7 actions, scores in [0, 1], choice in gold | `godot/ui/ai_debug_overlay.gd`; `rivet_brain.gd` `ACTIONS`; frames |
| Pop costs 30, damage 10 | `fighter.gd` `ATTACKS` |
| The cork lands on FIGHT tick 26: Rivet 100 → 90 | capture events (HP rivet 100.0 → 90.0) |
| Generated art and sound (A2) | README.md credits and layer table |

### B05 — THE CORE LOOP · main2
**On screen:** the exchanges up to Rivet's retreat: Rivet attacks, Bolt blocks, Bolt's jab lands in Rivet's recovery; bursts; Rivet's wind dial falling.

> Here's the core loop. Every move unwinds your spring. A jab costs twelve, the cutlass twenty-two, the pop-gun thirty, and even walking drains it. Rivet walks in and swings. Bolt holds block, then jabs while Rivet is still recovering, and it lands. That jab is the assignment seven clip: the body leans into the punch on a keyed track. Every hit throws an assignment six impact burst. Rivet keeps swinging, and keeps paying for it. Watch his spring dial.

| Fact | Source |
|---|---|
| Costs: jab 12, cutlass 22, pop 30; walking 3 wind/s | `fighter.gd` `ATTACKS`, `WALK_DRAIN` |
| Rivet's attacks blocked, Bolt's jabs land in Rivet's recovery (six times, FIGHT ticks 81–296) | capture events (HIT lines: rivet … blocked true; bolt jab blocked false) |
| Jab clip (A7) | `godot/animations/jab_action.tres`; CLAUDE.md "One authority" |
| Impact bursts on every hit (A6) | `main.gd` `_spawn_impact()`; frames |

### B06 — FAILURE: EMPTY, AND R6 · main2
**On screen:** F3 on (FIGHT tick 300); "retreating until wind 90" appears; Bolt's last jab; Bolt EMPTY; Rivet's jab at 0.97; knockdown. HELD FRAME on the R6 tick.

> Now the failure. Rivet's spring drops under twenty-five, and his retreat rule switches on: the overlay says, retreating until wind ninety. Bolt has seven wind left, and spends it on one more jab anyway. It lands, but at zero wind a move ends in EMPTY: a stalled toy, defenceless, for one point six seconds. The F3 frame-data overlay, down in the corner, says it plainly: Bolt, empty. The A9 brain let that go. In this assignment's audit, a cornered Rivet with low wind rewound through the whole stall and never hit. So the new rule, R6: Bolt empty, in reach, and wind for one jab, and the jab scores point nine seven, over retreat. Rivet hits, for half again the damage, and knocks Bolt down.

| Fact | Source |
|---|---|
| Retreat below 25 wind, until 90; the overlay line | `rivet_brain.gd` `LOW_WIND`, `RECOVERED_WIND`; `ai_debug_overlay.gd`; frames ("retreating until wind 90") |
| Bolt jabs with 7.0 wind; EMPTY after the jab | capture events ("the mistake begins: Bolt jabs with his last 7.0 wind"; "Bolt EMPTY") |
| F3 reads "BOLT empty … wind 0" | frames `_qc/capture/` (R6 tick) |
| A move at 0 wind ends in EMPTY; EMPTY lasts 1.6 s | `fighter.gd` `_attack()`, `EMPTY_TIME` |
| Audit: cornered at low wind, the a9 brain rewinds through all 97 ticks and never hits | TEST-REPORT.md A10-5; `evidence/a10/audit/helpless_in_sight_v3_a9_brain.log` |
| R6 condition and the 0.97 jab | CHANGE-BRIEF.md revision 1 B; `rivet_brain.gd` (`helpless`, `scores["jab"]`); capture event "R6 … jab 0.97"; frames |
| Damage ×1.5 and knockdown on an EMPTY fighter: Bolt 90.4 → 79.9 | `fighter.gd` `receive_hit()` (`VULNERABLE_MULT`, `KNOCKDOWN_TIME`); capture events |

### B07 — PAUSE MENU · main2
**On screen:** F2 off (FIGHT tick 440); Esc: PAUSED, the pause menu with Resume focused; held; Enter: the fight resumes.

> One honest note first: Rivet's overlay sits right over the centre banners, so the script switches it off for the rest of this round. Escape: the pause menu. Resume, Restart round, Quit to title, with Resume focused. The game's own pause flag does the freezing; the menu only drives it. Enter, and the fight picks up on the next tick, as if nothing happened.

| Fact | Source |
|---|---|
| The F2 panel covers EMPTY!, PAUSED, K.O. and stays over the title | frames of the first take, `main` (`_qc/capture/main/`); CAPTURE.md "Observed in the frames" |
| Pause menu buttons, Resume focused | `godot/ui/menus.gd`; driver focus check (capture event "paused: pause menu, Resume focused") |
| The pause flag freezes | CLAUDE.md "Pause"; `main.gd` `set_paused()` |
| "As if nothing happened": every FIGHT row with the pause (and with F2, F3 toggled) matches the trial without them | `evidence/runs/trial/` (`s-chk` vs `s-p1-u0-k0-r64`, 890 rows identical); `main2` vs `main` rows identical (CAPTURE.md) |

### B08 — RECOVERY · main2
**On screen:** Bolt, knocked down, then rewinding at zero wind (the rewind tint, the key turning, steam); Rivet retreating and rewinding; Bolt's cork lands on the rewinding Rivet; Rivet walks back in; block, jab, four times.

> Recovery is the core loop again. At zero wind Bolt can't even walk; the only move is to rewind. Holding rewind turns the key, ten wind a click, and while he winds, the assignment five shader tints him, and leaves him open. Under twenty-five wind both toys vent steam from their keys, the other assignment six effect. Rivet backs off to rewind as well. So Bolt spends thirty on a cork, and it catches Rivet mid-rewind, for half again. Both wind back up. Rivet walks back in, and Bolt's block, then jab, decides it.

| Fact | Source |
|---|---|
| At 0 wind a fighter cannot walk; rewind 10 wind per click | `fighter.gd` `_neutral()`, `WIND_PER_CLICK` |
| Rewind tint (A5): Bolt, then Rivet, tinted blue while rewinding | `godot/fighter/rewind_tint_driver.gd`; frames |
| Steam below 25 wind (A6) | `main.gd` `steam_ratio()`; frames |
| Rivet retreats and rewinds; Bolt rewinds where he stands | capture tick log, FIGHT ticks 400–650 |
| A cork on a rewinding Rivet: 48 → 33 (10 × 1.5) | capture events (HP rivet 48.0 → 33.0, Rivet REWIND at the tick before); `receive_hit()` ×1.5; frames |
| Rivet advances again, retreating false; the last four hits are Bolt's jabs after blocks | capture tick log, ticks 675–889; capture events |

### B09 — K.O. AND THE BEST TIME · main2
**On screen:** K.O., BOLT WINS, "NEW BEST! 14.83 s"; Esc; the title reads "Fastest win: 14.83 s"; Down, Down to Quit; Enter; the last frame.

> Knockout. Fourteen point eight three seconds of fight time, and the pause doesn't count: the clock only runs on unpaused fight ticks. It's a new best, written at the knockout tick: a temporary file first, then renamed over the old one. Escape: the title now reads fastest win, fourteen point eight three. Down, down, Quit, Enter. That's a real quit; the game process ends there.

| Fact | Source |
|---|---|
| 14.83 s, new best | capture event "K.O.: winner bolt; last_win_s 14.8333…; new best true"; frames |
| Unpaused FIGHT ticks only | CHANGE-BRIEF.md §3; `main.gd` `fight_ticks` |
| Written at the KO tick, `.tmp` then rename | CHANGE-BRIEF.md §3; `godot/game/save_store.gd` `_write()` |
| The process ends on Quit | `main.gd` `request_quit()`; Movie Maker's summary line ("Done recording movie") in the capture log |

### B10 — RELAUNCH · relaunch2 take
**On screen:** a new launch, the same scratch folder; the title reads "Fastest win: 14.83 s"; a RECORDED FILE panel with the save's contents.

> Now launch it again, same scratch folder. The title reads the file back: fourteen point eight three. The file holds two fields: a version, which the game reads first, and the best time.

| Fact | Source |
|---|---|
| Relaunch reads 14.83 | relaunch2 capture log (`FILM title text: Fastest win: 14.83 s`); frames |
| The file's content | `evidence/runs/capture/main2/save-after.txt` (and `relaunch2/save-before.txt`) |
| Version read first | CHANGE-BRIEF.md §3; `save_store.gd` `load_file()` |

### B11 — TWO BAD SAVE FILES · save_corrupt and save_newer takes
**On screen:** two launches, each pointed at its own file in the scratch folder (`-- --save-path=…`): first a file cut off mid-write, then a version-2 file. A RECORDED FILE panel shows each file's text; the title's orange "Save:" line (the corrupt one cut off at both edges, with the full line from the log in a RECORDED OUTPUT panel); after the newer take, "byte-identical after launch: yes" from the hashes.

> Two bad files, each launched once from the scratch folder. First, a file cut off mid-write. The title warns in orange, but the message prints the whole file path, so it runs off both edges of the screen. The full line, from the log, says the file is damaged, and you play with no best until you set a new one. The game stays playable, and the broken file is left alone until then. Second, a file from a newer version of the game. No best again, and a different warning: it will not be overwritten. Saving is off for the whole session, and after the launch the file is the same, byte for byte.

| Fact | Source |
|---|---|
| The two files' contents | `evidence/runs/savecases-before.txt` |
| Corrupt: warning, no best, playable, file untouched until the first new best | CHANGE-BRIEF.md §3; `save_store.gd` `_corrupt()`; save_corrupt capture event ("title reads 'No best yet'; save warning …") and frames |
| Newer: warning "…will not be overwritten", `read_only` true | `save_store.gd` `load_file()`; save_newer capture event (read_only true); frames |
| Byte-identical after the launch | `evidence/runs/capture/save_newer/savecase-file.txt` (SHA-256 before and after) |
| The corrupt warning runs off both edges (it includes the absolute path); the full text | frames `_qc/capture/saves/pair.jpg`; save_corrupt capture log (`FILM save path … warning '…'`); `save_store.gd` `_corrupt()`; `hud.gd` `_save_warning()` (one centred line, size 9) |

⟨TH⟩ The corrupt-file warning shows the scratch path, which includes your macOS user name (`/Users/tharunmaheswararao/…`). Default: show the frames as captured. Say if you would rather the path be covered by a labelled blur box in the film (the game frames are otherwise never altered).

### B12 — ROUND RESET · restart take
**On screen:** a new launch; Start; F2; Bolt only blocks; Rivet's wind falls and "retreating until wind 90" appears; Esc, Down, Restart round; ROUND 1; Rivet walks straight in (advance 0.50); then Esc, Quit to title, the title.

> One more rule from this assignment's audit. In this take Bolt only blocks, and Rivet spends himself down until he's retreating. Escape, Restart round. Before the fix, the A9 brain carried that retreat into the new round, and rewound at full wind on tick zero. Now every new round clears the retreat and restores the point six second opening guard, so Rivet walks straight in. One thing to notice: during the new intro the overlay still shows the old round's last scores. It only updates on Rivet's first think. Then Escape, Quit to title.

| Fact | Source |
|---|---|
| Bolt only blocks; Rivet retreating at wind 13.1 | restart capture events |
| Restart: retreating false, cooldown 0.60 | restart capture event ("Restart round: … retreating false cooldown 0.60") |
| Before: rewind at full wind on tick 0 | TEST-REPORT.md A10-5; `evidence/a10/audit/SUMMARY.md` (REMATCH, RESTART rows) |
| Rule: clear retreat, restore 0.6 s guard (Tharun's decision) | CHANGE-BRIEF.md revision 1 A; `rivet_brain.gd` `new_round()` |
| Overlay shows the previous scores until the first think | `ai_debug_overlay.gd` draws `brain.scores`; `main.gd` calls `think` only in FIGHT; restart tick log (round 2, F0 row "retreat=0.95", F1 row "advance=0.50"); frames |

⟨TH⟩ "Tharun's decision" is on screen as a label (CHANGE-BRIEF revision 1 records it as his). The stale-overlay remark is my observation from the frames; say if you would rather leave it out. Default: keep it.

### B13 — A SECOND LOSS, AND A REMATCH · extras take
**On screen:** a new launch for the keys the main take never pressed. F1: hit and hurt boxes; M: "MUSIC OFF (M)"; N: "EFFECTS OFF (N)"; both back on (game sound up full here, narration paused); Bolt's cutlass into Rivet's block; Bolt stops defending; Rivet's K.O.: "RIVET WINS", no time line; R: ROUND 1; pause, Quit to title: "Fastest win: 14.83 s".

> One more launch, for the keys the main take never pressed. F1 draws the hit and hurt boxes. M mutes the music. N mutes the effects. And both come back. Bolt swings the cutlass once, twenty-two wind, straight into Rivet's block: two point six damage, and a big dent in his spring. Then the script stops defending, and Rivet takes the round. No time on that screen: only Bolt's wins count. R, and it's round one again. Back at the title, the best still reads fourteen point eight three.

| Fact | Source |
|---|---|
| F1 debug boxes; M and N mute the Music and SFX buses, with on-screen labels | CLAUDE.md "Debug input"; `godot/game/controls.gd`; `hud.gd` `_mutes()`; extras capture events; frames |
| Cutlass costs 22; blocked: Rivet 100 → 97.4 | `fighter.gd` `ATTACKS`; extras capture events (HIT bolt cutlass blocked true → rivet hp 97.4) |
| Rivet wins at FIGHT tick 1047; no time line; best unchanged | extras capture event ("K.O.: winner rivet; last_win_s <null>"); `hud.gd` (time line only when `last_win_s` is set); CHANGE-BRIEF.md §3 ("Rivet's wins do not count") |
| R starts a rematch | extras capture event ("R: rematch"); `main.gd` |
| Title after Quit to title reads 14.83 | extras capture event; frames |

### B14 — THE EXPORT · export take
**On screen:** the exported app, `walker-tinknockout.app` from `TinKnockout.zip` (SHA-256 f60de182…), launched with the same scratch folder: its title reads "Fastest win: 14.83 s". Labels: EXPORTED BUILD · binary and pack unchanged, plus a 4K window override (`override.cfg`) · launch only, no input · not Tharun's play check.

> And the export. This is the exported Mac app, built from the same revision, launched against the same scratch folder, and its title shows the same best time. That's all this shot shows: a launch, with no input. A full round in the exported build, and its frame rate, are Tharun's checks, and they're still open.

| Fact | Source |
|---|---|
| App, zip, SHA-256, built from 2c48f55 | TEST-REPORT.md A10-10; `evidence/a10/export/TinKnockout-final.zip.sha256` (rechecked before the capture: `evidence/runs/capture/export/command.txt`) |
| The 4K window override; binary and pack unchanged | `evidence/runs/capture/export/command.txt` (hashes, `diff -rq`, `override.cfg`); CAPTURE.md deviation 4 |
| The export uses the same user folder | CHANGE-BRIEF.md §3; frames (title reads 14.83) |
| Play and FPS pending | TEST-REPORT.md A10-10; PERFORMANCE.md §3 |

---

## Close

### B15 — VERDICT · ClaudeVerdictArtifact
**On screen:** SEEN WORKING (menus by keyboard · prop-room key drop · F1, F2, F3 · pause, restart, quit to title · mute keys); SEEN WORKING (EMPTY punished by R6 · round reset · a win and a loss · best time after a relaunch · corrupt and newer save files); TESTED, NOT SHOWN (unwritable save · F3 changes nothing, 6/0 · 34 runs, 0 unexpected); BUILT, NOT PLAYED (macOS export: launch only; Tharun's play pending); NOT TESTED (whether Rivet is fair and fun: Tharun's check); NOT BUILT (the GDD's six nights, five more opponents, story).

> Verdict. Seen working, from launch to quit: the keyboard menus, the key drop, all three debug views, pause, restart and quit, Rivet punishing an empty Bolt, the round reset, a win and a loss, a best time that survives a relaunch, and two bad save files handled. Tested but not shown: an unwritable save folder. Built but not played: the Mac export. Not tested: whether Rivet is fair and fun. That's Tharun's call, after he plays. And not built: most of the design document, the six nights, the other opponents, the story.

| Fact | Source |
|---|---|
| Seen working | coverage.json (each item with its capture and times) |
| Unwritable save tested; 6/0; 34 runs | TEST-REPORT.md A10-6, A10-9, A10-1 |
| Export not played | TEST-REPORT.md A10-10 |
| Fair and fun: human decision pending | GDD.md status F12 |
| Proposed, not built | GDD.md status F28–F33 |

### B16 — YOUR TURN · ClaudeComposerAsk
**On screen:** "Your turn." The prompt: "Please use Walker to change one rule in walker-tinknockout's Rivet: when Bolt is EMPTY just out of reach, and Rivet has wind for a jab, step in and jab. Prove it with a test that fails on the current brain, and keep R1 to R6 green." Output: predict first; the test command; SOURCE game at 2c48f55; NARRATION written by Claude · approved by Tharun as drafted, 2026-12-18; VOICE Liam, Kokoro am_onyx, AI text-to-speech.

> Your turn. Here's the open question this build leaves: Rivet still ignores an empty Bolt who's just out of reach. Predict first: should he step in, or is that too cruel? Then ask for the rule, with a test that fails on today's brain. Liam, in for Bear. Thanks for watching.

| Fact | Source |
|---|---|
| Open question, not built | CHANGE-BRIEF.md revision 3 ("Open for Tharun"); README.md Known limitations 2; GDD.md F11 |

⟨TH⟩ This is your open design question (revision 3). Default: offer it to viewers as an experiment, without saying what you will decide. Say if you would rather the Your Turn prompt be something else.

### B17 — OUTRO · ClaudeTitleOutro (OUTRO-LOCK)
**On screen:** the locked card: "Tin Knockout, Final Walkthrough", @NikBearBrown, the slug-seeded mascot. Spoken, never scored; 1.0 s silent tail. No game sound.

> Tin Knockout, Final Walkthrough. At Nik Bear Brown.

⟨TH⟩ The episode title. Default: "Tin Knockout, Final Walkthrough".

---

**Word count** (`python3 _tools/count_words.py`, 2026-12-18): 1,353 spoken words, about 7.1 min at 190 words a minute. With held frames and game-sound stretches, expected total about 8 to 9 min.
