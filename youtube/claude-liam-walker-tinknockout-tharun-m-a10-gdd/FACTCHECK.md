# FACTCHECK.md — A10 Film 2, narration draft v1

Every number and factual claim in SCRIPT.md, with its source and how it was checked. Checked by Claude on 2026-12-17 against HEAD `e29ac3c` (documents, evidence) and game source `2c48f55` (`git show 2c48f55:<path>`). "Read" means the file was opened and the value read, not inferred from a file name.

**Build identity:** game source `2c48f55`; `git diff 2c48f55 HEAD -- godot teach scripts` is empty (checked). GDD.md SHA-256 `a4636abe00e0f30d5d6c74d466459af936892c84765d9cb380fb811e9a4ecb64`, identical in the working tree and at HEAD (checked with `shasum` and `git show HEAD:GDD.md | shasum`); the GDD has no uncommitted change.

## Corrections and discrepancies found while checking (not edited in any source)

1. **GDD.md contradicts itself** (B04). Line 11: "Version 1.0 · 2026-10-19"; line 15: "Version 2.0 (2026-12-17, Assignment 10)". Line 12: "GL Compatibility renderer"; line 555: "**Forward+** on Vulkan … since A5". Line 149: Pause "**Built** (resume only)"; line 47 (F02): Resume, Restart round, Quit to title, **Tested**. Line 142: Title "Enter to start"; line 46 (F01): a three-button title menu. Line 647: "Pattern opponents can feel …", while Rivet is a utility AI since A9 (line 233). The film shows the first three; it edits nothing.
2. **`app-inspection.txt` inspects the earlier zip.** It records zip SHA-256 `953b842d…` (the `734b59d` export, written 21:40), not the final `f60de182…` (21:44). README cites it for the final zip. I re-checked the final zip read-only in my scratchpad: `file` gives "Mach-O universal binary with 2 architectures: [x86_64 …] [arm64]"; `codesign -dv` gives `Signature=adhoc`, `flags=0x10002(adhoc,runtime)`; its unzipped tree is identical (`diff -rq`) to `build/macos/unzipped/`, binary SHA-256 `23e5dc1b…ee6d`. So B30's "universal, ad-hoc signed" holds for the final zip, on my check rather than on the committed file. Reported to the parent session in the shared notes.
3. **The ETC2/ASTC problem was in the first error.** `export-release-no-templates.log` prints both "No export template found …" and "Cannot export for universal or arm64 if ETC2 ASTC texture format is disabled". Revision 2 says the refusal was "not predicted by §5", which is true; B30 adds that the first log already named it.
4. **"196 pinned checks"** (brief §6, README ledger, FRICTIONAL) has no recorded derivation, and I could not reproduce it from the A7 counts (pins 49, structure 57, edges 70, read-backs 58 and 26, at one or two fps). The film does not say the number; B19 shows the P5 pin's own text instead.
5. **Test counts on the a9 brain:** `test_a10_round_rules_on_a9_brain_v2.log` ends "13 checks, 4 failed" (17 on the A10 brain). B24 says "fails four checks on the old brain", which matches.

## Per beat

| Beat | Claim | Source | Check |
|---|---|---|---|
| B00 | second of two final-project films; the other shows what the game does | handout, via the task; README "Films" (two A10 films) | read |
| B00 | game source 2c48f55; SHA-256 f60de182… | TEST-REPORT A10-10; `evidence/a10/export/TinKnockout-final.zip.sha256`; `shasum -a 256 build/macos/TinKnockout.zip` = `f60de182…9ed0` | read + recomputed |
| B00 | 35 rows, 4 labels | GDD.md lines 46–80 | counted by script: 35 rows starting `| F` |
| B01 | most of the six-night game is a proposal | GDD §7.4 line 377 (Night 1 Built), rows F28–F33 Proposed | read |
| B02 | v2.0 replaced Built/Planned with four labels; definitions | GDD lines 15–20 | read; excerpt is lines 17–20 verbatim |
| B03 | 35 rows: 17 Tested (3 in part), 5 Implemented, 7 pending, 6 Proposed | GDD lines 46–80 | counted: 14 plain Tested + F20, F23, F24 qualified = 17; F03, F05, F06, F19b, F26 = 5; F11, F12, F14, F16, F18, F27, F34 = 7; F28–F33 = 6 |
| B03 | labels drafted by Claude, not reviewed by Tharun | GDD line 22 | read |
| B04 | header v1.0 + GL Compatibility; §10 Forward+; §3 pause resume only; F02 three buttons Tested | GDD lines 11, 12, 555, 149, 47 | read |
| B05 | every action costs wind, even walking | GDD line 113; §7.2 line 317 (walk −3/s) | read |
| B05 | one spring can't K.O.; 59 damage at best | GDD line 115. Arithmetic: 4 cutlass (88 wind, 52 dmg) + 1 jab (12 wind, 7 dmg) = 100 wind, 59 dmg; jab 7 dmg/12 wind, cutlass 13/22, cork 10/30 (lines 318–320) | recomputed |
| B05 | costs are Tested | F04, `test_a7_pins.gd` P1–P9 (GDD line 49) | read |
| B06 | one click per quarter-turn, +10 wind | GDD line 113, line 322 | read |
| B06 | one tuning table in fighter.gd | GDD line 568; `fighter.gd` attack table (CLAUDE.md `:42`) | read |
| B06 | test_slice: one click per 10 wind, none once full | GDD line 612; `test_slice.gd` 25/0 (TEST-REPORT A10-1) | read |
| B06 | counting by ear untested | no test or playtest records it (TEST-REPORT A10-13: no playtest) | read |
| B07 | main menu, night map, story panels, best of 3, shop clock: proposed | GDD lines 143–146, 157–158; F28, F29 | read |
| B07 | title and pause menus with Restart round and Quit to title | F01, F02; `test_menus.gd` 30/0 (A10-7) | read |
| B07 | a round can end without a K.O.; the first audit looked there | brief §1 ("A round can now end without a KO"); §7 prediction; audit 1 | read |
| B08 | key is a rigid body dropped onto the toy box lid | GDD line 189; A10-8 (RigidBody3D, 0.3 kg, 1.6 m) | read |
| B08 | clearance −0.0014 m (−1.4 mm) | A10-8; GDD line 60 | read |
| B08 | "not inside" can't fail | brief §2 (prop room row) | read |
| B08 | collider removed → 3 checks fail | A10-8, `evidence/a10/run45/mutation_no_toybox_collider.log` | read (A10-8) |
| B08 | look is Tharun's call | F16 | read |
| B09 | key on its back; one tell | GDD line 208 | read |
| B09 | two fighters built; Rivet same art recoloured | GDD lines 186, 227 | read |
| B09 | five more are concept sketches; numbers are starting values | GDD line 212 (Figure 5 caption), line 239 | read |
| B09 | F34: untuned, no playtest yet | GDD line 80 | read |
| B10 | closing Sunday, six nights, Golden Key | GDD line 263 | read |
| B10 | no story panel, no night map in the build | F28 Proposed; brief §4 builds only title/pause | read |
| B10 | P0 includes nights 1–3 with story panels | GDD line 638 | read |
| B11 | 1.5× damage on REWIND or EMPTY, long knockdown (0.80 s vs 0.32 s) | GDD line 333 | read |
| B11 | the second audit found a Rivet who didn't collect | audit 2 (`helpless_in_sight_v3_a9_brain.log`, cornered rows) | read |
| B12 | one new idea per night | GDD line 390 | read |
| B12 | hop, overwind that creaks, toy-box pickups, hazards telegraphed 1.5 s | GDD lines 323, 351, 356, 179 | read |
| B12 | only night one exists; it teaches spend, back off, rewind | GDD line 377 | read |
| B13 | running out of wind is never a loss | GDD line 411 | read |
| B13 | skills: budgeting, spacing, safe rewinding | GDD lines 417–419 | read |
| B13 | K.O. and rematch Tested | F07 | read |
| B13 | no playtest has happened | TEST-REPORT A10-13; SOURCES A10 ("Playtesters and feedback: none yet") | read |
| B14 | painted tin, not pixel art, not photo-real | GDD line 430 | read |
| B14 | rejected batch too detailed at 112 px | GDD line 434 | read |
| B14 | helmet vs pink castle 1.02:1 | GDD line 472 | read |
| B14 | headless draws nothing; overlay readability and toy box textures pending | CLAUDE.md headless facts; F18, F16; A10-4 | read |
| B15 | sound never decides game state; muted/unmuted test | GDD line 539 | read |
| B15 | six effects; picked by signal analysis; listening pass in every playtest | GDD lines 190, 544 | read |
| B16 | human, AI or player 2 fill the same intent | GDD line 568 | read |
| B16 | A9 swapped the brain without touching fighter code | `git diff a7 a9 -- godot/fighter/fighter.gd` is empty; and `git diff a9 2c48f55 -- godot/fighter/fighter.gd godot/ai/` is empty | checked |
| B16 | FighterData and arena scenes proposed | GDD lines 581–582 | read |
| B17 | 34 check runs, 0 unexpected | A10-1; `evidence/a10/run7/SUMMARY.txt` | read (A10-1) |
| B17 | think about six thousandths of a ms, headless | PERFORMANCE §2: 0.0056, 0.0058, 0.0056 → mean 0.0057 ms | read |
| B17 | 60 fps target not measured | GDD line 632; PERFORMANCE §3 | read |
| B17 | at least two outside playtesters per night; none so far | GDD line 647; SOURCES A10 | read |
| B18 | five "will exist" items; 1 delivered, 1 changed, 3 dropped; as predicted | `pitch/PROJECT-BRIEF.md` "Will exist"; README ledger; brief §6 | read |
| B18 | export frame rate on the M4 unmeasured | README ledger row 4; PERFORMANCE §3 | read |
| B19 | a press near the end of a move is lost | `test_a7_pins.gd` lines 224, 237 at 2c48f55 ("no buffering"; "is lost: one JAB only") | read from Git |
| B19 | Fighter scene lost its time to the utility AI; animations each need an edge suite; AnimationTree needed the cutlass clip | FRICTIONAL A10 ledger items 1, 2, 5; brief §6 | read |
| B20 | F3 shows state, ticks in state, attack phase, wind | brief §4; README controls | read |
| B20 | same 360-tick fight identical on and off | A10-9 | read |
| B20 | whiffed jab 5 / 6 / 10 ticks, matching the code | A10-9; pitch brief "5 / 6 / 10 frames" | read |
| B21 | 7 actions in [0, 1]; tie within 0.02; seed 4242; replays identically | `rivet_brain.gd` lines 15, 17–18, 126–129 at 2c48f55; GDD line 233 | read from Git |
| B21 | A10 kept that machinery | brief §1 ("The technique is unchanged"); revision 1B added one consideration and one score term (R6), introduced in B24 as an addition | read |
| B21 | 40/0, 27/0 | A10-5 | read |
| B22 | restart keeps retreat flag; rewind at full wind on tick 0 | `restart_carryover_v2.log` (REMATCH/RESTART: retreating=true, tick 0 rewind vs move-1); SUMMARY.md ("rewound at full wind on tick 0") | read |
| B22 | fresh: 66, 111, 156; restarted: 68, cutlass 113 | same log, attack order lines | read |
| B22 | predicted in the brief | brief §7 | read |
| B23 | Tharun's decision after reading the audit; keep the combo | brief revision 1A; SOURCES A10 decisions | read |
| B23 | matches fresh until tick 111, where combo picks the cutlass | `restart_carryover_v6_after_fix.log` ("tick 111: cutlass vs jab") | read |
| B24 | cornered, 44 px, 97 ticks, never struck (a9 brain) | `helpless_in_sight_v3_a9_brain.log` rows 4–5 | read |
| B24 | jab on tick 35, hit on tick 40 | revision 3; `helpless_in_sight_v4_after_fix.log` row 4 (hit at 40) | read |
| B24 | test fails four checks on the old brain | `evidence/a10/run7/test_a10_round_rules_on_a9_brain_v2.log` ("13 checks, 4 failed") | read |
| B25 | first write-up said "in front of him"; Bolt ≥ 144 px away | revision 3; SUMMARY.md "After Run 7"; v3 log row 3 ("min gap seen 144.0 px") | read |
| B25 | open question; not built | revision 3; F11 | read |
| B26 | one number, Bolt's fastest win; rules before save code | brief §3; `ba996e7` precedes `4461933` | read; commit order checked in `git log` |
| B26 | version first; newer never overwritten; whole-file validation; warn and play; tmp then rename | brief §3 | read |
| B26 | "a failed write can't leave half a save" | explanation of tmp-then-rename (Claude's), not a claim from the brief | labelled as explanation in SCRIPT |
| B27 | version first; >1 read-only; null or (0, 3600]; only then live state | `save_store.gd` lines 61–87 at 2c48f55 | read from Git |
| B27 | v2 file byte for byte unchanged | A10-6 NV group | read |
| B27 | 42/0 | A10-6 | read |
| B28 | injectable path; `--script` → empty path | `main.gd` lines 162–171 at 2c48f55; brief §3 | read from Git |
| B28 | scratch HOME backstop | brief §3; A10-6 | read |
| B28 | real-HOME test compared absence with absence | A10-6 | read |
| B29 | probe, not a test | `json-float-roundtrip.txt` header ("Run 2 probe") | read |
| B29 | 18,393 of 215,999; one unit in the last place | `json-float-roundtrip.txt`; revision 1D | read. Spoken "nearly two hundred sixteen thousand" for 215,999 |
| B29 | 7/60 back as 0.11666666666666668 | probe line 4 (`s=0.11666666666666667 back=0.11666666666666668239`) | read |
| B29 | equalling the best after relaunch counted as new; fix: full precision + 1e-6 s | probe footer; `save_store.gd` lines 26, 94, 122 | read |
| B30 | pack: 169 files; nothing from tests/tools/audits | `pack-listing.txt` (last line "169 files"); A10-10 listing review | read |
| B30 | no templates: exit 1, as predicted | `export-release-no-templates.log` ("export-release exit 1"); brief §7 | read |
| B30 | the first error named ETC2/ASTC | same log | read |
| B30 | ETC2/ASTC not predicted; one setting | revision 2 | read |
| B30 | final from A10 source: universal, ad-hoc | `export-release-final.log`; my re-inspection (discrepancy 2) | checked |
| B31 | "export-ready on this Mac only, with Tharun's play pending" | README "State claimed"; A10-10 (no play recorded at HEAD `e29ac3c`; recheck before audio) | read |
| B31 | headless 300 frames, exit 0 | `exported-headless-run-final.log` ("exit 0"); A10-10 command `--quit-after 300` | read |
| B31 | not shown: another Mac, Intel, Gatekeeper | README "What this does not show" | read |
| B32 | 17 of 35; 34 runs; export built; correction; 7 pending; proposals | as above | — |
| B33 | PF draft: R1–R5 are Tharun's | `git log -1 76d21f6`: "Learner, learning objectives, rules R1-R5, boundaries, evidence split, budget … are Tharun's. Claude's part: the facts file … and two audits" | read |
| B33 | candidate moments and commits | FRICTIONAL A10 "five Supervisory Capacities"; `git log` for each hash | hashes exist: checked with `git cat-file -t` before render |
| B33 | eight runs | runs 0, 1, 2, 3, 4–5, 6 (6a, 6b), 7: numbered 0–7 (`e305253` … `2c48f55`) | read |
| B34 | the example claim | Claude's illustration for viewers, labelled in SCRIPT; not a Tin Knockout result | — |

## To recheck immediately before audio
- TEST-REPORT A10-10 and A10-13: has Tharun recorded play of the export or a playtest? If so, B17, B31, B32 change.
- FRICTIONAL: have the five capacities been written? B33 must match Tharun's own text.
- `git diff 2c48f55 HEAD -- godot teach scripts` still empty, and the GDD hash unchanged (a GDD edit changes every excerpt check).

**Rechecked 2026-12-18 about 12:20 ET, after audio and before the final render:** HEAD still `e29ac3c`; `git diff --stat 2c48f55 HEAD -- godot teach scripts` empty; GDD.md SHA-256 `a4636abe…ecb64` unchanged. TEST-REPORT A10-10 and A10-13 still say "HUMAN CHECK owed (Tharun)" with nothing recorded; the five FRICTIONAL "Mine:" lines are still blank. So B17, B31, B32 and B33 stand as written.

## Added while building (after audio)
| Beat | Claim on screen | Source | Check |
|---|---|---|---|
| B20 | side card "Read through it (TEST-REPORT A10): a whiffed jab: 5 / 6 / 10 ticks" | TEST-REPORT.md line 1263 | read. The footage itself shows jabs that land (Rivet's, and Bolt's at about movie frame 385), not a whiff; the card names its source, so it does not claim the footage shows the whiff |
| B20 | footage ends at movie frame 779, then HELD FRAME | the take continues into the pause menu at frame 780 (Esc), which belongs to B07, so it is not played under the overlay narration | front_door log |
| B08 | key already resting when the beat starts; Space at movie frame 1000 drops it again, asleep again by frame 1055 | prop_room capture log: `sleep true` from frame 206; last `sleep false` frame 1054 | log read |
| B03 | counts 17 / 5 / 7 / 6 of 35 | `evidence/status-counts.txt` (`_tools/count_status.py`) | script |
| B30 | final zip universal, ad-hoc signed | `evidence/export-final-zip-check.txt` | rerun 2026-12-18 |
