# A10 Change Brief: Final Project, from brief to export

- **Version:** 1.0
- **Date:** 2026-12-17
- **Base:** tag `a9` (`2b00ea2`). Earlier briefs stay at their tags (`git show a9:CHANGE-BRIEF.md`).
- **Authorship and drafting record:**
  - Decisions by Tharun, given in chat on 2026-12-17: export target macOS with templates downloaded; the persisted datum is Bolt's fastest win; build only the frame-data overlay from the unbuilt pitch items; build a small 3D interaction in the prop room and link it from the title menu; Claude drafts this brief and Tharun edits it.
  - Drafted by Claude (Opus 5.5) from those answers and from the repository at `a9`. Tharun approved the draft as is on 2026-12-17 ("commit it as is under my name"); no edits.

---

## 1. The element: Rivet's utility AI, finished in the full game

- **What it is:** the Assignment 9 utility brain, `godot/fighter/rivet_brain.gd`. It scores seven actions on [0, 1] from considerations (`godot/ai/utility_curves.gd`) and breaks ties within 0.02 with its own `RandomNumberGenerator`, seeded 4242. The technique is unchanged, so no table row needs a new justification.
- **Where it already works:** `main.tscn` calls `brain.think(dt)` once per unpaused FIGHT tick (`main.gd:155`). So it already does its job in real play, not only in the four named scenarios (`godot/ai/scenarios.gd`, loaded with `-- --scenario=<name>`).
- **What finishing it means in A10:** the brain now meets four systems it never met in A9.
  - **A pause menu with "Restart round" and "Quit to title".** A round can now end without a KO. Rematch after KO is the only reset A9 specified (`_reset_fighters()`; combo carries over, the RNG is re-seeded, `pop_cd` = 1.5).
  - **A title menu**, which gives a second path into a new round.
  - **The save.** A Bolt win against this brain becomes a stored best time, so the brain's difficulty now affects persisted data.
  - **The exported build**, where the same code runs in a release binary rather than the editor binary.
- **Scenes it works in:** `res://game/main.tscn` (fight). The prop room (`res://prop_room/prop_room.tscn`) has no AI.

## 2. The test contract

Tests read only observable state. They never read a private helper, and they never call `think()` themselves outside the brain seam.

| System | Tests read | Tests never read |
|---|---|---|
| Rivet's AI (unchanged from A9) | `rivet.intent`, `rivet.state`, `state_t`, `wind`, `hp`, positions; the brain's read-only telemetry `scores`, `choice`, `ties_broken` | the brain's private functions; any curve helper directly |
| Bolt | moved only by real key events (`Input.parse_input_event`), printed as a fixture | — |
| Save | the bytes on disk at an injected path; the store's public fields `best_win_s`, `read_only`, `last_warning`; the best time `main` shows | the parse and validate helpers |
| Menus | the focus owner (`get_viewport().gui_get_focus_owner()`), each button's `accessibility_name`, `round_state`, `paused`, menu visibility; driven by real key events | button internals |
| Prop room | the key's `global_position`, its linear velocity and sleep state; the toy box's top from its collision shape | "never inside" (physics stops a body at the surface, so that check cannot fail); clearance is measured instead |
| Frame-data overlay | the fight's per-tick trace with the overlay on vs off | the overlay's drawing |

Every frame-counted test runs at 60 (and at 30 where A7 already ran it). Audio stays out of new tests.

## 3. Save rules (written before any save code)

- **Datum:** `best_win_s`, Bolt's fastest win against Rivet, in game seconds of **unpaused** FIGHT time (60 ticks = 1 s), from the FIGHT bell to the tick Rivet is KO'd. Rivet's wins do not count. A round started with `--scenario` does not count, since scenarios edit the fighters.
- **Path:** `user://tin_knockout_save.json`. On macOS that is `~/Library/Application Support/Godot/app_userdata/walker-tinknockout/tin_knockout_save.json`, and the exported build uses the same folder, because `config/name` is unchanged and there is no custom user directory.
- **Format:** a UTF-8 JSON object, `{"version": 1, "best_win_s": 42.5}`. `best_win_s` is `null` until the first win. `version` is a whole number.
- **Load, in this order:**
  1. Read the text and parse it. It must be a JSON object, or the file is **corrupt**.
  2. Read `version` **before any other field**. If it is missing, not a whole number, or below 1, the file is **corrupt**. If it is above 1, the file is **newer**.
  3. For version 1, validate the **whole file** before touching live state. `best_win_s` must be present and be `null` or a number in (0, 3600]. Unknown keys are ignored and kept on the next write.
  4. Only then set the live best.
- **Missing file:** defaults (no best), no warning, writing allowed. This is a first launch.
- **Corrupt file:** a warning (`push_warning` plus `last_warning`); defaults; the game stays playable. The file is left untouched until the first new best. Then it is renamed to `tin_knockout_save.json.corrupt`, and the new file is written.
- **Newer version:** a warning; defaults in memory; `read_only = true` for the whole session. **The file is never overwritten, whatever else changes.** A new best is shown for the session only.
- **Unwritable** (the folder or temporary file cannot be created, or the rename fails): a warning; the best is kept in memory for the session; the game stays playable.
- **Write:** only when a new best is set, at the KO tick. Write `tin_knockout_save.json.tmp` in full, close it, then rename it over the old file.
- **Test isolation, in code (primary):** the path is injectable (`SaveStore.new(path)`). An empty path means saving is off. Any session started with `--script` (every test does) gets an empty path unless the test sets one. A test asserts the real save file is unchanged by a Bolt win.
- **Test isolation, backstop:** every save-touching run uses `HOME="$PWD/../scratch-home"`. Verified on this Mac (macOS 15.6) on 2026-12-17: with that override, `OS.get_user_data_dir()` moves to `../scratch-home/Library/Application Support/Godot/app_userdata/walker-tinknockout`, and Godot's own `logs/` folder goes there too.

## 4. The front door, and the two smaller additions

- **Title menu** (`TITLE` state): the buttons **Start fight**, **Prop room** and **Quit**, built from `Button` nodes on a `CanvasLayer`. Focus moves to Start fight in code when the menu appears (`grab_focus.call_deferred()`). Up and Down (and Tab) move between buttons, and Enter or Space presses one. Each button sets `accessibility_name`. The title also shows the best time, or "No best yet".
- **Pause menu** (Esc or P in FIGHT): **Resume**, **Restart round** and **Quit to title**, with Resume focused. Esc resumes. The existing `paused` flag keeps doing the freezing; the menu only drives it.
- **When a menu hides, it releases focus**, so arrow keys go back to Bolt.
- **Prop room** (A3 props, plus the 3D interaction this build adds): the floor, the castle and the toy box get static collision. **Space** drops the winding key (a `RigidBody3D`) from above the toy box, and it comes to rest on the lid. **Esc** returns to the title, with focus on the Prop room button. HUMAN CHECK: it reads as resting and does not jitter.
- **Frame-data overlay (F3, pitch item):** a read-only view showing, for each fighter, the state, ticks in that state, the attack phase with its tick count (startup/active/recovery), wind and hitstop. With it on, a fight plays out exactly as with it off.

## 5. Export target and renderer

- **Target:** macOS desktop, one preset named `macOS`, output `build/macos/TinKnockout.zip`. Signing is ad-hoc or none, with no notarization. A public release is not planned.
- **Renderer:** Forward+, unchanged; macOS supports it, and the project already sets the Vulkan driver for macOS (`project.godot:31`). **No renderer switch**, so no earlier feature is put at risk by a renderer change. The Web target was rejected because it needs Compatibility. That would put at risk the A6 `GPUParticles2D` bursts and steam with their process shader, and possibly the A5 tint and `painted_tin` shaders.
- **What the export could still break** (to check by playing the exported build): A5 shaders compiling in a release binary, A6 particles, A7 clips loaded from `godot/animations/`, and files read by path (`ResourceLoader.exists("res://assets/env/bowl.png")`).
- **Preset filters:** exclude `tests/*`, `tools/*`, `previews/*` and `*.md`. Keep `hint_experiment/` (an A5 layer) and `prop_room/` (now in the game). `export_presets.cfg` is committed; `.godot/export_credentials.cfg` never is.
- **The state I expect to claim:** **export-ready on this Mac only** (Apple M4, macOS 15.6, the official 4.7.2 templates). That means the exported build launches, plays a full round and keeps its save. It does not show that the build runs on another Mac, an Intel Mac or a Mac with Gatekeeper quarantine.

## 6. The pitch ledger (from `pitch/PROJECT-BRIEF.md`, "Will exist", tag `a8`)

| # | Will exist (A8) | Prediction |
|---|---|---|
| 1 | `Fighter.tscn` usable without `main.gd`, and the training room scene | **Dropped.** A9's utility AI took that time, and Fighter is still built in code. |
| 2 | Animated cutlass, block and hurt, each with an edge suite and a tuning entry | **Dropped.** Only the jab is animated (A7). |
| 3 | An input buffer (with its own pins), and the frame-data overlay | **Changed.** The overlay is delivered (F3). The buffer is dropped, because it would change `fighter.gd` timings that 196 pinned checks depend on. |
| 4 | A macOS desktop export, with its frame rate measured on the Apple M4 | **Delivered**, if the export plays. |
| 5 | An `AnimationTree` comparison on the cutlass, kept or dropped on evidence | **Dropped.** It depends on item 2. |

Predicted counts: delivered 1, changed 1, dropped 3. Each change or drop gets a FRICTIONAL entry.

## 7. Predictions

- **A gap my A9 tests do not cover, which the audit will probe:** a round restarted from the new pause menu, or reached through Quit to title and Start, keeps the brain's `retreating`, `cooldown` and `combo` from the abandoned round. A9's tests always build a fresh `main.tscn` or go through KO and rematch. I predict that Rivet's first second after a mid-fight restart differs from a fresh launch's. The audit (`audit/restart_carryover.gd`) runs the same key fixture from a fresh launch and after a restart, and prints the first tick where Rivet's intent differs.
- **Where existing tests' runs will be saved once persistence exists:** nowhere. Every suite runs with `--script`, so saving is off. If that detection failed, the backstop would catch the write in `../scratch-home/.../walker-tinknockout/tin_knockout_save.json`. Godot's own `logs/godot.log` is a separate matter: it already goes to the real `user://logs/` on every unprotected run.
- **Files a fresh clone's import creates that are not committed:** `godot/.godot/`, which is ignored. After the tests run: `teach/solution/.godot/` and `teach/starter/.godot/`, and new log files in `logs/` (32 logs are tracked, so a rerun shows them as modified). Every `.uid` and `.import` file for new scripts and assets must be committed. If one is missing, the clone's `git status --short` shows it.
- **Without templates:** `--export-pack` writes the pack, since it needs no templates. `--export-release` fails with a "no export template found" error, naming the missing file under `~/Library/Application Support/Godot/export_templates/4.7.2.stable/`, and writes no app.

## 8. Predicted failure cases, and how I will check each

1. **A focused menu button eats Bolt's arrow keys after Resume.** `ui_left`/`ui_right` share the arrow keys with `move_left`/`move_right`. Check: a test resumes from pause, presses Left, and reads Bolt's x.
2. **An older suite writes a best time** (for example, test_slice's KO of Rivet), as in Module 15. Check: run every suite under the scratch HOME and list that folder for a save file. The isolation test hashes the real save file before and after a Bolt win.
3. **A newer-version file is overwritten** when Bolt sets a best. Check: write a version-2 file, win, and compare its bytes.
4. **The pack ships tests or tools, or misses something the game loads.** Check: `unzip -l` the pack listing, then play the exported build.
5. **The key falls through or into the toy box.** Check: measure the clearance between the key's bottom and the lid's top after it sleeps; do not assert "not inside".
6. **The frame-data overlay changes the fight.** Check: the per-tick trace with F3 on vs off must be identical.

## 9. Run order (Tool Orchestration) and boundaries

Each run starts from `HANDOFF.md` and the brief, reruns every listed test through `scripts/run-test.sh`, and ends by writing `HANDOFF.md`. I read the diff, rerun every test myself and commit before the next run.

1. The audit of the A9 brain in the finished game, before any game change.
2. Persistence (`godot/game/save_store.gd`, the fight timer and hookup in `main.gd`, and its tests).
3. The menus (title and pause, HUD text, and menu tests).
4. The prop room's 3D interaction and its menu entry.
5. The frame-data overlay (F3).
6. The export preset, the pack listing and the export attempt without templates; then the templates installed, the release export, and playing it.
7. The response to the audit, if I decide to change the brain.

**Must not change, unless a dated revision below says why first:** `fighter.gd`; the A9 brain's scoring; the A5 shaders (`godot/shaders/`); the A6 effect scenes; the A7 clips; every existing test and its expected values; `scripts/run-test.sh`; existing key bindings. Allowed: `main.gd` (save, fight timer, menus, scene switch), `hud.gd` (title and KO text), one new `debug_frames` action on F3 in `controls.gd`, and new files under `godot/game/`, `godot/ui/`, `godot/prop_room/`, `godot/tests/`, `audit/`.

---

## Revisions

_(Dated revisions go below this line; the text above is not rewritten.)_

### Revision 1 — 2026-12-17 (after Run 1's audits and during Run 2)

- **Recorded by:** Claude. The decisions in A and B are Tharun's, made in chat on 2026-12-17 after reading `evidence/a10/audit/SUMMARY.md`. C and D are Claude's proposals from Run 2, already implemented, and stand unless Tharun rejects them.
- **A. Round carry-over (audit 1).** Every new round, whether a KO rematch, a pause-menu restart or Start from the title, clears the brain's `retreating` flag and restores the 0.6 s opening guard (`cooldown = 0.6`). `combo` still carries over, as A9 specified. Allowed change: a `new_round()` method in `rivet_brain.gd`, called from `_reset_fighters()`.
- **B. A defenceless foe (audit 2), new rule R6.** When Bolt is EMPTY within strike range (64 px), Rivet faces him and has wind of at least 12 (one jab's cost), the jab outscores Retreat and Rewind, like R1's low-HP finisher. Allowed change: one consideration and one score term in `rivet_brain.gd`, plus R6 tests. R1-R5 and their tests must stay green.
- **C. Save rule added: unreadable file.** A save file that exists but cannot be opened is treated like a newer one: warn, keep defaults, and never overwrite it for the session, because its version cannot be known.
- **D. Save rule added: equal times.** Godot 4.7.2's JSON float parse is off by one unit in the last place for 18,393 of 215,999 tick times (`evidence/a10/save/json-float-roundtrip.txt`). So times within 1e-6 s count as equal, and the file is written at full precision. Without this, equalling the best after a relaunch counted as a new best.
- **Run order:** A and B are Run 7, after the export run, as §9 planned.

### Revision 2 — 2026-12-17 (Run 6, the export)

- **Recorded by:** Claude, as a fact found during Run 6. Tharun to confirm.
- **Not predicted by §5:** with the templates installed, `--export-release "macOS"` refused to export: "Cannot export for universal or arm64 if ETC2 ASTC texture format is disabled" (`evidence/a10/export/export-release-v1-etc2-astc-off.log`).
- **Change:** one line in `godot/project.godot`, `textures/vram_compression/import_etc2_astc=true`. Re-importing changed the four A5 metal-plate `.import` files (the toy boxes' material), which now also store ETC2/ASTC data. The renderer is unchanged.
- **Rechecked after the change:** every suite (run-all-checks, 34 runs, 0 unexpected, including `test_materials` 55/0 and `check_props3d` PASS). HUMAN CHECK still owed: the toy boxes' look in the exported build's prop room, against A5's controlled-values verdict.

### Revision 3 — 2026-12-17 (Run 7, the audit response)

- **Recorded by:** Claude. These are facts found while implementing revision 1 A and B; Tharun to confirm.
- **A is implemented:** `rivet_brain.new_round()`, called from `_reset_fighters()`. Audit 1 rerun (`restart_carryover_v6_after_fix.log`): a rematch, a direct restart and a menu restart now match a fresh launch tick for tick until tick 111. There the carried combo, as A9 specified, gives cutlass@111 instead of jab@111.
- **B is implemented as R6:** a `helpless` consideration in `rivet_brain.gd`, which applies only while `retreating`. **Correction to Run 1's write-up:** in audit 2's original 20-wind case, Rivet retreats from tick 0, so Bolt is already at least 144 px away when he goes EMPTY. He is out of reach, and R6 ("in reach") does not change that case, by design. A cornered case added in Run 7 shows the gap R6 closes: the a9 brain rewinds through all 97 ticks next to a defenceless Bolt, while the A10 brain jabs on tick 35 and hits on tick 40. That is the earliest the 0.6 s opening guard allows; until then Rivet stands idle for 6 ticks (`helpless_in_sight_v3_a9_brain.log`, `_v4_after_fix.log`).
- **Open for Tharun:** whether a low-wind Rivet should also step in toward a defenceless Bolt just out of reach. That is not built.

### Revision 4 — 2026-12-20 (Tharun's confirmations of revisions 1–3, and the step-in decision)

- **Recorded by:** Claude, pasting Tharun's text as he gave it in chat on 2026-12-20. The confirmations and the decision are his.
- **Revision 1:** I approve changes A, B, C and D. Resetting the retreat state and opening guard makes new rounds fair while retaining the intended combo variation. R6 gives Rivet a meaningful response to a vulnerable opponent within reach. Treating unreadable saves as read-only protects existing player data, and the floating-point tolerance prevents an equal completion time from being incorrectly recorded as a new best.
- **Revision 2:** I approve enabling ETC2/ASTC texture compression because it is required for the universal macOS export. Retaining Forward+ preserves the rendering pipeline established in earlier assignments. The successful regression tests support this change, although the exported build's visual appearance still requires a human check.
- **Revision 3:** I accept the corrected interpretation of the original audit. Bolt was outside Rivet's striking range, so the absence of an attack was not a violation of R6. The cornered scenario provides a more appropriate test of the intended behavior. I approve the round-reset implementation and the revised R6 behavior.
- **The step-in question (revision 3, "Open for Tharun"):** I would keep the current behavior for Assignment 10. A low-wind Rivet should prioritize recovering his spring unless Bolt is already within striking distance. Automatically stepping toward a vulnerable opponent could introduce unnecessary movement and interfere with the established retreat strategy. A limited step-in behavior could be explored in a future revision with dedicated tests for distance, wind availability and recovery timing.
- **Effect:** no code change. The step-in behavior stays unbuilt; `GDD.md` F11 moves from Human decision pending to *Proposed*.
