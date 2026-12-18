# FACTCHECK.md — every spoken and on-screen claim, with its source

**Spoken claims:** every number and claim in the narration has a source row in SCRIPT.md's fact table for its beat (B00–B17). The narration in `beat_sheet.json` is read verbatim from SCRIPT.md by `_tools/build_sheet.py`, so the two cannot differ. SCRIPT.md v2 was written by Claude; **Tharun approved it as drafted on 2026-12-18** ("Approve as drafted"), with all four ⟨TH⟩ defaults standing; no word changed between approval and audio.

**How the on-screen material is verified:**
- **Game source:** `_tools/build_sheet.py` asserts that `godot/`, `teach/` and `scripts/` in the working tree are identical to `2c48f55` before it writes the beat sheet. Code facts in the fact tables are read with `git show 2c48f55:<path>`.
- **Game frames:** every frame comes from a Movie Maker capture made for this film (CAPTURE.md), at the source above. Every frame number in the beat sheet and coverage.json is read from that take's own driver log (`evidence/runs/capture/<take>/events.txt`, `ticks.txt`) by `_tools/takes.py`, never typed in. Every readout value on screen (tick, HP, wind, choice, scores, the key's clearance) is parsed from the same logs, or is the game's own HUD in the frame.
- **Real speed:** at 30 fps the film shows every second frame of a 60 fps capture. A frame held past its segment is labelled HELD FRAME with its tick. Out-of-order footage is labelled REPLAY (B12's intro); cut footage is labelled EXCERPT (B13's Rivet win).
- **Recorded files:** the save files shown (B10, B11) are the recorded listings in `evidence/runs/` (`save-after.txt`, `savecases-before.txt`, `savecase-file.txt`), shown line for line.
- **Frames inspected:** stills of every claimed moment were pulled from the PNG sequences and looked at (`_qc/capture/<take>/`). What they showed, including what the logs could not, is in CAPTURE.md "Observed in the frames".

## On-screen claims beyond the narration

| Beat | Claim on screen | Source / verification |
|---|---|---|
| B00 | the reconstructed prompt and its output lines | illustrative, labelled RECONSTRUCTED PROMPT; the scope lines from CHANGE-BRIEF.md §1, §3–§5 |
| B01 | "every Mac" struck, "this Mac only" | README.md "State claimed"; CHANGE-BRIEF.md §5; TEST-REPORT.md A10-10 |
| B02–B13 | SCRIPTED INPUT, not a playtest · game source 2c48f55 · 4K60 · scratch save folder | CAPTURE.md (method, revision, flags, `HOME=…/scratch-home-film1`) |
| B03 | key bottom 0.7486 m, lid top 0.75 m, asleep | main2 events "prop room after first/second drop" |
| B04 | the cork on FIGHT tick 26, Rivet 100 → 90 | main2 events (HP rivet 100.0 → 90.0) |
| B05 | Bolt's jab lands on tick 99; Rivet 83 → 55 over the next four | main2 events |
| B06 | tick 370: jab 0.97 over retreat; the hit on tick 374, Bolt 90.4 → 79.9 | main2 events ("R6: …"; HIT rivet jab blocked false) and the F2 panel in the frame |
| B07 | F2 off on tick 440 because its panel covers the banners | main2 events ("F2 pressed (Rivet AI overlay off)"); the `main` take's frames (`_qc/capture/main/`) |
| B07 | identical fight with or without the pause, F2, F3 | trial `s-chk` vs `s-p1-u0-k0-r64` (890 rows); main2 vs main (CAPTURE.md "Same fight, two takes") |
| B08 | the cork on a rewinding Rivet: 48 → 33 | main2 events; the tick row before shows Rivet REWIND |
| B09 | K.O. on tick 889; NEW BEST! 14.83 s | main2 events; the game's own K.O. text in the frame |
| B10 | the save file's bytes | `evidence/runs/capture/main2/save-after.txt` |
| B11 | the two files' text; the newer file's SHA-256 before and after | `evidence/runs/savecases-before.txt`; `evidence/runs/capture/save_newer/savecase-file.txt` |
| B12 | retreating at wind 13.1; after Restart round, retreating false, cooldown 0.60; advance 0.50 on FIGHT tick 1 | restart events and tick log (round 2) |
| B13 | Rivet 100 → 97.4 (blocked cutlass); Rivet wins; no time line | extras events; `hud.gd` (the time line is drawn only when `last_win_s` is set) |
| B14 | TinKnockout.zip SHA-256 f60de182…; built from 2c48f55; binary and pack unchanged plus a 4K `override.cfg`; no input | `evidence/a10/export/TinKnockout-final.zip.sha256`; rechecked before the take (`evidence/runs/capture/export/command.txt`); the command line has no driver and no input |
| B15 | the verdict lines | coverage.json; TEST-REPORT.md A10-1, A10-6, A10-9, A10-10; GDD.md status F12, F28–F33 |
| B16 | the suggested prompt (not run); "approval" line | CHANGE-BRIEF.md revision 3 ("Open for Tharun"); the approval line states Tharun's recorded approval at render time |
| B17 | the locked outro card | OUTRO-LOCK.md |

## Corrections made while drafting (v1 → v2)

- **The prop room has two toy boxes,** not one: `toybox` (fresh) and `toybox_worn`, both in A5's painted-tin shader (`prop_room.tscn`; README.md A5). The key lands on the fresh one (`BOX_X` 2.0). v1 said "the toy box".
- **The dropped key is a second key,** built in code as a `RigidBody3D` with the winding-key mesh; the A3 winding key stands on the floor beside the castle (`prop_room_play.gd`; frames).
- **The save edge cases:** v1's B10 said they were covered by checks, "not by this film". v2 films the corrupt and newer cases (B11), so the verdict moves them to SEEN WORKING and keeps only the unwritable folder as TESTED, NOT SHOWN.
- **The F2 panel covers the centre banners** (EMPTY!, PAUSED, K.O., "rewinding") and stays over the title after a K.O. Seen in the first take's frames; the fight was re-captured as `main2` with F2 pressed off at FIGHT tick 440, and B07 says why.

## Added at render (2026-12-18, after approval; no narration changed)

| Beat | On screen | Source |
|---|---|---|
| B02 | SCRATCH SAVE FOLDER · empty at launch | `evidence/runs/capture/main2/save-before.txt` (no save file listed; asserted by `make_media.py`) |
| B02–B13 | right-hand readout: FIGHT tick, round, states, hp, wind, choice, retreating, last logged event | each take's `ticks.txt` and `events.txt`, read per frame by `make_media.py`; paths in event text shortened to `…/` |
| B11 | RECORDED FILE for each case; RECORDED OUTPUT (the corrupt warning in full); "byte-identical after launch: yes" | `evidence/runs/savecases-before.txt`; `capture/save_corrupt/events.txt`; `capture/save_*/savecase-file.txt` (SHA-256 before = after, compared in code) |
| B12 | RULE · Tharun's decision | CHANGE-BRIEF.md revision 1 A ("The decisions in A and B are Tharun's") |
| B14 | binary and pack "as exported", + override.cfg | `evidence/runs/capture/export/command.txt` (hashes compared in code) |

**Segment refits after the audio was measured** (so no action is cut; all still real speed, from the take logs): B08 "back" starts 48 frames before Rivet walks in (main2 frame 1440) and runs to 1658; B12's first segment starts at restart frame 135 (after F2 at 116) so it reaches the retreat at 493; B12's last segment starts at frame 976 (the pause menu, opened by Esc at 899) so it reaches Quit to title at 1064; B13's M, N and R segments trimmed by 2–20 movie frames. `_qc/media-timeline-notes.txt` lists every segment's played and held frames.

**Deviation:** SCRIPT.md B13's on-screen note asks for game sound "up full here, narration paused". The narration was approved with continuous speech over the M and N keys, so it is not paused; the game sound is raised to 8 LU under it for those segments (SHOTLIST.md, Game sound).

**Render-time fix, B01 (found in QC of the first master):** the toolkit's BrutalistHesitantWriter matches trigger words one word at a time, so the two-word trigger "every Mac" never fired, and the first master showed "a Mac build for every Mac." uncorrected. The typed line is now "a Mac build for everyone.", with "everyone" struck and corrected to "this Mac only" (seen in `_qc/stills/B01-grid.png`). The narration is unchanged; SCRIPT.md's on-screen note for B01 said "every Mac" → "this Mac only". The first master (sha256 9a7feaa5…) is superseded.
