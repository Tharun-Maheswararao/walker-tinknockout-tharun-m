# walker-tinknockout-tharun-m — Tin Knockout

Tin wind-up toys box in a glass bowl in a toy shop after closing. You play **Bolt**, a tin deep-sea-diver toy, against **Rivet**, a toy run by a utility AI. Every punch, cutlass swing and cork-gun shot unwinds your spring, and rewinding leaves you open.

This is the **CSYE 7270 final project (Assignment 10, tag `a10`)**: one game built in one repository from Assignment 2 on, tagged `a3` to `a9`, finished here with a title and pause menu, a saved best time, a small 3D prop-room interaction, a frame-data overlay and a macOS export.

- **Name:** Tin Knockout (repository `walker-tinknockout-tharun-m`).
- **Started from:** an empty Godot 4.7 project. Patterns (viewport, input-driven tests, capture contract) come from my Assignment 1, [walker-jumpman-tharun-m @ bb63748](https://github.com/Tharun-Maheswararao/walker-jumpman-tharun-m), which extends [nikbearbrown/walker-jumpman @ 9387542](https://github.com/nikbearbrown/walker-jumpman). No code from either was reused, and neither carries a licence file. See [SOURCES.md](SOURCES.md).
- **Credits:** art generated with SDXL-Turbo (Stability AI), sound effects with AudioLDM 2 (CVSSP), music with MusicGen (Meta AI), all run locally. Metal-plate textures by Rob Tuytel (Poly Haven, CC0). Code, tests and documents written by Claude Code (Claude Opus 5.5) at my direction, with my decisions, checks and play. Who did what: [SOURCES.md](SOURCES.md).
- **Engine and renderer:** Godot **4.7.2.stable.official.ed1daf0bf**, **Forward+** on Vulkan (MoltenVK on macOS), unchanged for export. Assignments 2 and 3 used GL Compatibility; the switch to Forward+ was in Assignment 5. Tested on macOS 15.6.1, Apple M4.

## Run

You need Godot 4.7.2 on your `PATH` as `godot`.

```bash
git clone https://github.com/Tharun-Maheswararao/walker-tinknockout-tharun-m.git
```
```bash
cd walker-tinknockout-tharun-m
```
```bash
godot --headless --path godot --import
```
```bash
godot --path godot
```

Or open `godot/project.godot` in the Godot editor and press F5. The game opens on the title menu with **Start fight** focused: press Enter.

A short headless run of the main scene, as in the clean-clone check:

```bash
timeout 120 godot --headless --path godot --quit-after 120
```

**The exported build** (macOS, universal, ad-hoc signed, not notarized) is not in GitHub; see [State claimed](#state-claimed-and-its-evidence).

## Controls

Keyboard alone is enough for everything. The pad column is from Assignment 2.

| Where | Key | Action | Pad |
|---|---|---|---|
| Title menu | ↑ / ↓ (or Tab), Enter or Space | choose **Start fight**, **Prop room** or **Quit** | |
| Fight | A / D or ← / → | walk (Bolt turns to face the way he walks) | D-pad |
| Fight | J | jab (12 wind) | X |
| Fight | K | tin cutlass (22 wind) | Y |
| Fight | L | cork pop-gun (30 wind) | B |
| Fight | I or ↑ (hold) | block (in front only) | RB |
| Fight | S or ↓ (hold) | rewind the spring (one click = 10 wind) | LB |
| Fight | Esc / P | pause: menu with **Resume**, **Restart round**, **Quit to title** (↑ / ↓, Enter); Esc resumes | Start |
| K.O. screen | R or Enter | rematch | Back |
| K.O. screen | Esc | back to the title menu | |
| Prop room | Space | drop the winding key onto the toy box again | |
| Prop room | Esc | back to the title menu | |
| Anywhere in a fight | M / N | mute / unmute music / effects | |
| Anywhere in a fight | F1 | hurtboxes (green) and hitboxes (red) | |
| Anywhere in a fight | F2 | Rivet's AI overlay (A9): every action's utility score, the choice in gold | |
| Anywhere in a fight | **F3** | **frame-data overlay (A10):** each fighter's state, ticks in it, attack phase (startup / active / recovery with its tick count), wind and hitstop | |
| Debug builds only | F9 / F10 | A5 tint captures / vsync toggle (A6) | |

Every menu button carries an `accessibility_name` and `accessibility_description`. No screen reader was tried.

**Your best time:** a win against Rivet records Bolt's fastest win (unpaused fight time, bell to K.O.). The title and K.O. screens show it. It lives in `~/Library/Application Support/Godot/app_userdata/walker-tinknockout/tin_knockout_save.json` on macOS. The save rules are in [CHANGE-BRIEF.md](CHANGE-BRIEF.md) §3.

## What is in the finished build

Each earlier layer is still in the one build, working together:

| Layer (assignment) | Where it is in the game |
|---|---|
| Generated art and sound (A2) | Bolt's and Rivet's 11 poses, the toy-shop background and props; 6 sound effects and the waltz, which slows below 25 % spring and muffles on pause |
| Blender assets (A3) | the castle, winding key and toy box, in the **Prop room** (title menu) |
| GDD and a 3D interaction with physics (A4) | [GDD.md](GDD.md), now with status labels; in the prop room the key is a `RigidBody3D` that drops onto the toy box's lid and rests there (A10) |
| A shader and a material (A5) | the rewind tint on either fighter while he rewinds (`godot/shaders/rewind_tint.gdshader`), and the painted-tin material (`painted_tin.gdshader`) on the prop-room toy box |
| Particle effects (A6) | impact bursts on every hit and wind steam from both keys |
| Animation wired to player actions (A7) | the jab's body clip and the winding key's cycle |
| Game AI (A9) | Rivet's utility brain, in every fight; seen with F2 |
| Front door, save, overlay, export (A10) | title and pause menus, best time, F3, macOS preset |

No layer was removed. Two A8 pitch items were not built; see the ledger below.

## Tests

Run from the repository root, through the course wrapper `scripts/run-test.sh <test> <fps|realtime> [timeout]`. It exits 1 if the log has `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource`. A missing test file still exits 0, so read the count line too. Every test is frame-counted and runs in fixed-fps mode; none uses `realtime`. Every run that can touch the save gets a scratch HOME, so the real save folder is never used:

```bash
mkdir -p ../scratch-home
```

**Everything at once** (34 runs; it prints one line per run with its exit code, count line and every `ERROR:` text, and exits with the number of unexpected results):

```bash
./scripts/run-all-checks.sh
```

**One at a time.** Each line runs the same check `run-all-checks.sh` runs; expected counts are from the last full run (TEST-REPORT.md, "Assignment 10").

| Command | Time mode | Expected |
|---|---|---|
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_slice.gd 60` | 60 fps | 25 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh check_props3d.gd 60` | 60 | RESULT: PASS (0 failing) |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_rewind_tint.gd 30` (also `60`, `144`) | 30, 60, 144 | 50 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_materials.gd 60` | 60 | 55 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_impact_effect_config.gd 60` | 60 | 136 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_impact_effect_state.gd 60` | 60 | 44 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_wind_steam_config.gd 60` | 60 | 33 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_wind_steam_state.gd 60` | 60 | 37 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_a7_pins.gd 60` (also `30`) | 60, 30 | 49 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_a7_structure.gd 60` (also `30`) | 60, 30 | 57 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_a7_edges.gd 60` | 60 | 70 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_jab_action_readback.gd 60` | 60 | 58 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_wind_key_cycle_readback.gd 60` | 60 | 26 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_rivet_legacy_pin.gd 60` | 60 | 27 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_a9_utility_rules.gd 60` | 60 | 40 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_a10_round_rules.gd 60` | 60 | 17 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_save_store.gd 60` | 60 | 42 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_save_isolation.gd 60` | 60 | 5 checks, 0 failed |
| `./scripts/run-test.sh test_save_isolation.gd 60` (real HOME, on purpose: it checks the real save is untouched) | 60 | 4 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_menus.gd 60` | 60 | 30 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_prop_room.gd 60` | 60 | 15 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_frame_overlay.gd 60` | 60 | 6 checks, 0 failed |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh cost_effects.gd 60 300` | 60 | cost_effects done, 0 setup problems ([PERFORMANCE.md](PERFORMANCE.md)) |
| `HOME="$PWD/../scratch-home" ./scripts/run-test.sh cost_ai.gd 60 300` | 60 | cost_ai done, 0 setup problems ([PERFORMANCE.md](PERFORMANCE.md)) |

**The A9 teaching projects** (`teach/`). Each check must PASS on the solution and FAIL on an assertion on the starter:

| Command | Expected |
|---|---|
| `GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_ex1_considerations.gd 60` | 7 checks, 0 failed |
| `GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_ex1_considerations.gd 60` | 7 checks, 6 failed (exit 1) |
| `GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_ex2_selection.gd 60` | 7 checks, 0 failed |
| `GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_ex2_selection.gd 60` | 7 checks, 5 failed (exit 1) |
| `GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_ex3_debug_boundary.gd 60` | 5 checks, 0 failed |
| `GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_ex3_debug_boundary.gd 60` | 5 checks, 3 failed (exit 1) |

**The two audits** (A10, `godot/audit/`). They print traces, not pass/fail:

```bash
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/restart_carryover.gd
```
```bash
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/helpless_in_sight.gd
```

Known `ERROR:` lines, all present before A10: "N resources still in use at exit" (an exit-time leak notice) and `Parameter "material" is null` from the headless dummy renderer after `check_props3d.gd` and `test_materials.gd`.

## State claimed and its evidence

**Export-ready on this Mac only:** macOS, an Apple M4 on macOS 15.6.1, with the official 4.7.2 templates. I played the exported build on 2026-12-20: full rounds, a saved best kept across a relaunch, and the frame rate measured (HUMAN CHECK, below; TEST-REPORT.md A10-10).

| Step | Result | Evidence |
|---|---|---|
| Preset `macOS` committed, tests excluded, no credentials | `godot/export_presets.cfg`; excludes `tests/*, tools/*, previews/*, audit/*, *.md` | the file; `.godot/export_credentials.cfg` is not in the repository |
| `--export-pack` (no templates needed) | exit 0, 169 files, 6.2 MB, nothing from tests/tools/previews/audit | `evidence/a10/export/export-pack.log`, `pack-listing.txt` |
| `--export-release` **without** templates | exit 1, "No export template found", as predicted | `evidence/a10/export/export-release-no-templates.log` |
| Templates installed | `Godot_v4.7.2-stable_export_templates.tpz`, 1,281,349,702 bytes, SHA-512 matches the release's `SHA512-SUMS.txt` | TEST-REPORT.md A10 |
| `--export-release` with templates, first try | refused: universal/arm64 needs ETC2/ASTC; fixed in `project.godot` (brief revision 2) | `export-release-v1-etc2-astc-off.log` |
| `--export-release` from `2c48f55` | exit 0: `TinKnockout.zip`, 66,655,976 bytes, universal (x86_64 + arm64), ad-hoc signed | `export-release-final.log`, `app-inspection-final.txt` (`app-inspection.txt` covers the earlier `734b59d` zip) |
| Exported binary, headless 300 frames | exit 0, no script errors | `exported-headless-run-final.log` |
| **HUMAN CHECK: play the exported app** (a round, the save kept after relaunch, `--print-fps`) | **done 2026-12-20**: wins and a loss; best 21.38 s saved and shown after relaunch; median 120 FPS over an 851-second session (V-Sync on; plateaus at 120 and about 145; 14 one-second dips below 60) | TEST-REPORT.md A10-6, A10-10; `exported-play-print-fps-2026-12-20.log`, `exported-relaunch-print-fps-2026-12-20.log`, `real-save-after-play-2026-12-20.txt` |

**Export package:** `TinKnockout.zip`, SHA-256 `f60de182f51fd13a9f852b282596525abe459f19d5623afa2b8b56b29bcf9ed0`, built from `2c48f55`. It is not in GitHub (course rule on export packages).

**What this does not show:** that the build runs on another Mac, an Intel Mac, or with Gatekeeper's quarantine flag set by a download (the copy I played was unzipped locally, so it had none).

## Pitch ledger (A8 `pitch/PROJECT-BRIEF.md`, "Will exist")

| # | Will exist (A8) | Outcome | Evidence or reason |
|---|---|---|---|
| 1 | `Fighter.tscn` usable without `main.gd`, and the training room scene | **Dropped** | A9's utility AI took that time; Fighter is still built in code. FRICTIONAL.md A10 |
| 2 | Animated cutlass, block and hurt, each with an edge suite and a tuning entry | **Dropped** | only the jab is animated (A7). FRICTIONAL.md A10 |
| 3 | An input buffer (with its own pins), and the frame-data overlay | **Changed**: overlay delivered, buffer dropped | F3 overlay, `godot/ui/frame_data_overlay.gd`; `test_frame_overlay.gd` 6/0 (the fight is identical with it on and off). The buffer would change `fighter.gd` timings that 196 pinned checks depend on. FRICTIONAL.md A10 |
| 4 | A macOS desktop export, with its frame rate measured on the Apple M4 | **Delivered** | the export above; frame rate on the M4: median 120 FPS over an 851-second session (V-Sync on; plateaus at 120 and about 145; 14 one-second dips below 60) (TEST-REPORT.md A10-10) (PERFORMANCE.md §3) |
| 5 | An `AnimationTree` comparison on the cutlass, kept or dropped on evidence | **Dropped** | depends on item 2 |

Counts: delivered 1, changed 1, dropped 3. This matches the brief's prediction (§6).

## Documents

| File | Contents |
|---|---|
| [CHANGE-BRIEF.md](CHANGE-BRIEF.md) | the A10 brief (committed before the first run) and its dated revisions |
| [HANDOFF.md](HANDOFF.md) | the last run's handoff: files, commands, results, what is unverified |
| [CLAUDE.md](CLAUDE.md) | agent context; imports the brief |
| [GDD.md](GDD.md) ([PDF](GDD.pdf), A4 version) | game design document, with A10 status labels |
| [TEST-REPORT.md](TEST-REPORT.md) | every assignment's results; "Assignment 10" at the end |
| [PERFORMANCE.md](PERFORMANCE.md) | A6 and A9 cost scripts on the final build |
| [FRICTIONAL.md](FRICTIONAL.md) | design log, and the five Supervisory Capacities |
| [SOURCES.md](SOURCES.md) | models, assets, tools, who did what, labor-separation disclosure |
| [SUBMISSION.md](SUBMISSION.md) | Canvas submission |
| [LICENSE](LICENSE) | licences |
| `evidence/a10/` | baseline, audits, run logs, save, export, perf |
| [ASSET-LOG.md](ASSET-LOG.md), [CONCEPT.md](CONCEPT.md), [STORYBOARD.md](STORYBOARD.md), [CHARACTER-SHEET.md](CHARACTER-SHEET.md), [TUNING.md](TUNING.md) | earlier assignments' design records |

## Known limitations

1. **Export state:** checked and played on one Mac only (above).
2. **Rivet** is one utility-AI agent with fixed weights. With low wind he still does not step in toward a defenceless Bolt who is just out of reach; I decided on 2026-12-20 to keep that behavior for A10 (brief revision 4), so it is not built.
3. **One opponent, one round format:** no other toys, no pickups, no story nights (the GDD marks them proposed).
4. **The sound effects and music** were picked by Claude's signal analysis, not by ear (A2).
5. **Two pitch items** (Fighter scene, more animations) and the input buffer were dropped.
6. **Headless tests draw nothing,** so no test judges a colour, an overlay's readability, or whether the prop-room key looks at rest. Those are human checks (TEST-REPORT.md A10).
7. **No screen reader was tried.** The menu buttons carry accessible names, but whether a screen reader announces them is unverified.
8. **The save is one number** (best time); no settings are saved.

## License

My own contributions are under the **MIT License**, Copyright (c) 2026 Tharun Maheswararao. `teach/` has its own licence file (MIT code, CC BY 4.0 text). The generated art, sound and music keep their models' non-commercial terms, and the Poly Haven textures are CC0. The full terms are in [LICENSE](LICENSE).

## Films

**A10, Film 1: godot-walkthrough** (what the finished game does). Rendered 2026-12-18 by a Claude film session; narration approved by me as drafted. [claude-liam-walker-tinknockout-tharun-m-a10-walkthrough.mp4](https://drive.google.com/file/d/1K1lyn0HwkzYGtnBkGJ48hImQwPb9THAX/view?usp=sharing) (Google Drive), 6:43, 3840×2160, 30 fps · SHA-256 `f5712bf9cf53229deb5d5a9afa3964ff1268f2a1613331c1d14b62f68e4d169b`. Records: `youtube/claude-liam-walker-tinknockout-tharun-m-a10-walkthrough/`.

**A10, Film 2: godot-gdd** (why it is specified that way, the pitch ledger, the five capacities). Rendered 2026-12-18 by a Claude film session; narration approved by me as is on 2026-12-17. It shows `GDD.md` as of `e29ac3c`; the next documents commit fixes the stale v1.0 header, renderer and pause row and the leftover **Built** marks that the film points out. [claude-liam-walker-tinknockout-tharun-m-a10-gdd.mp4](https://drive.google.com/file/d/1FqwbUM1HxFLheBYfhezOkF93sgve97YZ/view?usp=sharing) (Google Drive), 12:24, 3840×2160, 30 fps · SHA-256 `abb76fc417c3d3f5e68fcfd923b9683aac5e24345996e8c5b20b4f0b8a9f8698`. Records: `youtube/claude-liam-walker-tinknockout-tharun-m-a10-gdd/`.

Earlier films:
- **A2:** [claude-liam-walker-tinknockout-tharun-m-gamedev.mp4](https://drive.google.com/file/d/1vp5DGYY0RXe-cttXE4endf4W7YCuIrck/view?usp=sharing) (Google Drive, 4K, 6:46), SHA-256 `8c6c491bb59df135f083786f04832c0b68c3f74a2b47c13303581a1e86edeb83`, shows `64c037a`. Reel: `youtube/claude-liam-walker-tinknockout-tharun-m-gamedev/`.
- A3 to A9 films are listed in their sections below.

---

# History: what each assignment added

The sections below are kept from each assignment's tag. Their commands still work. Where they describe controls or a start screen, the table above is current.

## Assignment 2 — the asset slice (tag `a2`)

The slice proved generated art, sound effects and music together in one small playable scene:

- **Character:** 11 generated static poses, one per state, swapped on state change, flipped at runtime for left-facing, and anchored to a 50×106 hurtbox. Rivet is a palette swap.
- **Environment:** a generated toy-shop / glass-bowl background, plus generated props (key, cutlass, pop-gun, cork).
- **Sound:** 6 generated event sounds (bell, jab, cutlass, pop, rewind click, spring-empty). Each fires once per event from gameplay signals. Gameplay never calls audio.
- **Music:** a generated waltz loop. It slows below 25 % spring, muffles on pause, and stops on K.O.
- **Readable muted:** spring dials, state labels, distinct poses, hit sparks, hitstop and K.O. text.
- **Music seam check:** `python tools/edit/check_seam.py`.

## Assignment 3 — three 3D props (tag `a3`)

**Added:** a small Godot 3D scene `godot/prop_room/prop_room.tscn` (floor, one light, a camera) with three props at character scale (Bolt = 1.80 m): the **sunken-castle ornament** (environment), the **winding key** pickup (collectible) and the **toy box** (prop). Built in Blender from primitives, exported as `.glb` to `godot/assets/props3d/`, with `.blend` sources in `assets/blender/` and build code in `tools/blender/`.

**Versions:** Godot 4.7.2.stable · Blender 5.2.2 LTS · MCP for Blender 2.1.9 (add-on 1.8) · macOS 15.6.

**Routes:** castle and windkey = Blender MCP; toybox = script route (headless Blender). See TEST-REPORT.md "Assignment 3".

**Run the check** (from the repo root; `timeout` is from Homebrew coreutils):
```bash
godot --headless --path godot --import
```
```bash
timeout 120 godot --headless --path godot --script res://tests/check_props3d.gd --fixed-fps 60
```
Expect `RESULT: PASS (0 failing)`. Read that line: Godot exits 0 even if the script fails to parse.

**Open the scene:** `godot --path godot -e`, then open `res://prop_room/prop_room.tscn` and press F6.

**Rebuild an asset:** `blender -b --factory-startup --python-exit-code 1 --python tools/blender/build_<asset>.py`, then `blender -b assets/blender/<asset>.blend --python-exit-code 1 --python tools/blender/export_glb.py -- godot/assets/props3d/<asset>.glb`.

**Known limitations (A3):** the toy box used the script route, not the MCP. The cream lid reads near-white under the scene light. The prop room is not connected to the 2D game. 

**A3 film:** [claude-liam-walker-tinknockout-tharun-m-a3-props.mp4](https://drive.google.com/file/d/1l_fboMP7sHmJDt0vd_IM93I63KSMIbgk/view?usp=sharing) · SHA-256 `007d0d984c9a34eb36d3d741db9ebbe062b661158db73b57ffa9557b87630b5e` · 4K, 9:28 · shows game source `1d93dcb`. Beat sheet, script, evidence ledger and QC records: `youtube/claude-liam-walker-tinknockout-tharun-m-a3-props/` (the MP4 itself is not in GitHub).

Docs for A3: CHANGE-BRIEF.md (bottom), BLENDER-NOTES.md, TEST-REPORT.md (bottom), FRICTIONAL.md (bottom), SOURCES.md (bottom).

---

## Assignment 5 — shaders, materials and the shading language (tag `a5`)

**Added:**
- **REWIND tint, a shader from code:** `godot/shaders/rewind_tint.gdshader`, hand-written. Each fighter's body sprite fades toward blue while that fighter rewinds its spring (the vulnerable state): 0.15 s in, 0.30 s out, using one ShaderMaterial per fighter. The driver is `godot/fighter/rewind_tint_driver.gd`.
- **Painted-tin textured shader:** `godot/shaders/painted_tin.gdshader`, hand-written, with Poly Haven "Metal Plate" (CC0) colour, normal and roughness textures. Two materials, `toybox_fresh` and `toybox_worn`, sit on two toy boxes in `prop_room.tscn`.
- **Hint experiment:** `godot/shaders/hint_experiment.gdshader`, hand-written, in `godot/hint_experiment/hint_experiment.tscn`. It reads the same 3×1 grey PNG as colour and as data.
- **Generated shader:** `godot/shaders/standard_generated.gdshader`, converted from a StandardMaterial3D and annotated. Nothing in the game uses it.
- **F9:** a debug-build in-engine capture key (`godot/game/debug_capture.gd`).

**Run the tests** from the repo root, always through the handout's wrapper (`timeout` is from Homebrew coreutils). Run `godot --headless --path godot --import` once after cloning, then:
```bash
./scripts/run-test.sh test_slice.gd 60
```
```bash
./scripts/run-test.sh check_props3d.gd 60
```
```bash
./scripts/run-test.sh test_rewind_tint.gd 30
```
```bash
./scripts/run-test.sh test_rewind_tint.gd 60
```
```bash
./scripts/run-test.sh test_rewind_tint.gd 144
```
```bash
./scripts/run-test.sh test_materials.gd 60
```

Expected results:
- `test_slice`: 25 checks, 0 failed;
- `check_props3d`: RESULT PASS;
- `test_rewind_tint`: 50 checks, 0 failed at each rate;
- `test_materials`: 55 checks, 0 failed.

**See it:**
- The tint: `godot --path godot`, then press Enter and hold **S**.
- The hint quads: open `res://hint_experiment/hint_experiment.tscn` in the editor and press F6.
- The toy boxes: open `res://prop_room/prop_room.tscn` and press F6.

**Docs for A5:**
- CLAUDE.md (agent context; imports CHANGE-BRIEF.md);
- CHANGE-BRIEF.md ("Assignment 5");
- godot/MATERIALS.md (the audit);
- LANGUAGE-NOTES.md;
- TEST-REPORT.md ("Assignment 5");
- FRICTIONAL.md;
- SOURCES.md;
- evidence/a5/ (headless facts, session transcripts, mutations, captures).

**Known limitations (A5):**
- `painted_tin` writes no METALLIC, so worn bare metal is shaded as a non-metal (MATERIALS.md M5).
- Bolt's tint starts up to one physics tick (1/60 s) after the key press at high frame rates.
- The `claude -p` sessions hit the account's spend limit, so the later agent work ran in the interactive session (SOURCES.md).
- The film's narration and visuals were built by a Claude film session (Brutalist `godot-gamedev` workflow); I watched it in full before uploading.

**A5 film:** [claude-liam-walker-tinknockout-tharun-m-a5-shaders.mp4](https://drive.google.com/file/d/1x90bbSlU_QSjNzabapgok6JhSpoYX68V/view?usp=sharing) · SHA-256 `6568f966a28b65ffad73d3aac36430b4f222d5f065af60dfd930946d141b2ed8` · 4K 3840×2160, 7:02 · shows game source `2e6946d`. Beat sheet, script, evidence ledger and QC records: `youtube/claude-liam-walker-tinknockout-tharun-m-a5-shaders/` (the MP4 itself is not in GitHub).


---

## Assignment 6 — particle effects (tag `a6`)

**Started from:** tag `a5` (`f4dda68`). Godot 4.7.2.stable, Forward+ on Vulkan (MoltenVK), Apple M4, window 1280×720 (viewport 640×360, `canvas_items`).

**Added:**
- **Effect A, impact burst** (`godot/effects/impact_effect.tscn`, plus `impact_effect_blocked.tscn` for blocked hits). It fires on every melee or cork impact through `main._on_impact`:
  - two GPUParticles2D emitters: dark tin shards (MIX) and a cyan core (ADD), drawn above the kept star spark;
  - a fresh instance per hit, so bursts overlap, each freed on `finished`;
  - blocked hits get a smaller grey burst.
- **Effect B, wind steam** (`godot/effects/wind_steam.tscn`). One emitter per fighter at the back key, on `godot/effects/steam_mount.gd`, which follows the key but not its rewind spin squash. `amount_ratio` follows wind: 0 at 25 and above, rising to 1 at 0.
- **Textures written by code:** `godot/tools/generate_shard_texture.gd` and `generate_steam_texture.gd` (credits: `godot/effects/textures/ATTRIBUTION.md`).
- **Generated process shader:** `godot/shaders/particles_generated.gdshader`, Effect B's ParticleProcessMaterial converted in the editor. Nothing in the game uses it.
- **Fixtures, not part of the game,** in `godot/previews/`:
  - `impact_preview`, `steam_preview` and `steam_rewind_preview` for the frame strips;
  - `gpu_price` for the Visual Profiler.
- **F10:** a debug-build vsync toggle (`godot/game/debug_vsync.gd`).

**Run the tests** from the repo root, through the wrapper. Run `godot --headless --path godot --import` once after cloning (it also registers the `SteamMount` class):
```bash
./scripts/run-test.sh test_impact_effect_config.gd 60
```
```bash
./scripts/run-test.sh test_impact_effect_state.gd 60
```
```bash
./scripts/run-test.sh test_wind_steam_config.gd 60
```
```bash
./scripts/run-test.sh test_wind_steam_state.gd 60
```
```bash
./scripts/run-test.sh cost_effects.gd 60 300
```

Expected results:
- `test_impact_effect_config`: 136 checks, 0 failed;
- `test_impact_effect_state`: 44 checks, 0 failed;
- `test_wind_steam_config`: 33 checks, 0 failed;
- `test_wind_steam_state`: 37 checks, 0 failed;
- `cost_effects`: a table of the four cases, exit 0.

The A5 commands above still give their baseline counts.

**See it:**
- **In the game:** `godot --path godot`, Enter. Jab Rivet (J) for Effect A. Whiff 7–8 jabs to bring Bolt's wind under 25 for Effect B, then hold S to rewind.
- **Strip fixtures** (capture commands are at the top of each script):
  ```bash
  godot --path godot res://previews/impact_preview.tscn -- --loop
  ```
  ```bash
  godot --path godot res://previews/steam_preview.tscn -- --loop
  ```
  ```bash
  godot --path godot res://previews/steam_rewind_preview.tscn -- --loop
  ```
- **GPU price:** open `res://previews/gpu_price.tscn` in the editor and press F6. Keys: **0** off, **1** Effect A at 4 bursts, **2** Effect B at full ratio on both fighters, **9** remove the steam, **F10** vsync. Read Debugger → Visual Profiler.
- **Captures:** use `--disable-vsync --always-on-top`. Without them, Movie Maker can write repeated frames (TEST-REPORT A6-3).

**Docs for A6:**
- CLAUDE.md (reviewed; imports the brief);
- CHANGE-BRIEF.md (v1 plus dated revisions);
- TUNING.md (both tuning loops);
- TEST-REPORT.md ("Assignment 6", "The process shader");
- FRICTIONAL.md;
- SOURCES.md;
- `godot/effects/textures/ATTRIBUTION.md`;
- `evidence/a6/` (plans, mutation logs, probes, cost log, profiler screenshot);
- `captures/` (strip frames);
- `prompts/`.

**Known limitations (A6):**
- Rivet's steam rarely shows. His pattern brain retreats and rewinds as soon as his wind drops below 25, the same threshold where the steam starts (TEST-REPORT A6-3).
- The headless price is near zero by construction (the dummy renderer). Two engine timing monitors read 0 headless, so only the wall clock is used.
- The GPU price was not measured (skipped, 2026-11-09), so the GPU budgets in CHANGE-BRIEF F are unchecked. The fixture `gpu_price.tscn` is there to measure it later (TEST-REPORT A6-5).
- `claude -p` was spend-limited until 2026-12-01, so all agent prompts ran in the interactive Claude Code session (SOURCES.md).

**A6 film:** [claude-liam-walker-tinknockout-tharun-m-a6-particles.mp4](https://drive.google.com/file/d/10_Dj02-oApqbA52NZSiLufxgmR-TbomC/view?usp=sharing) (Google Drive) · SHA-256 `04d435e30352681ac1bfecd855072acf700a9afc3a02cc5e601407e4b010630a` · 4K 3840×2160, 11:57 · shows game source `c844ab2`. Watched in full by Tharun on 2026-11-09. Beat sheet, script, evidence ledger and QC records: `youtube/claude-liam-walker-tinknockout-tharun-m-a6-particles/` (the MP4 itself is not in GitHub).

---

## Assignment 7 — animation (tag `a7`)

**Started from:** tag `a6` (`66c8cbc`). Godot 4.7.2.stable, Forward+ on Vulkan (MoltenVK), Apple M4, window 1280×720 (viewport 640×360). Physics 60 ticks/s.

**Added:**
- **`wind_key_cycle`, the looping clip.** Route: Sprite2D + AnimationPlayer frame track. The wind-up key on each fighter's back turns while he rewinds, one turn per second (8 frames at 8 fps, `LOOP_LINEAR`), and holds at full wind.
  - Sheet: `godot/assets/props/key-bolt-sheet.png` / `key-rivet-sheet.png`, written by `godot/tools/generate_key_sheets.gd` from the committed key art (credits: `godot/assets/props/ATTRIBUTION.md`).
  - Clip: `godot/animations/wind_key_cycle.tres`.
- **`jab_action`, the committing action.** Route: cutout rig keyed as resource text. A wind-up lean back, a lunge held through the active window, and a linear return, keyed at every phase boundary of the 60 fps phase table (startup 0–4, active 5–10, recovery 11–20). Clip: `godot/animations/jab_action.tres`.
- **One authority per animated node** (`godot/fighter/fighter.gd`):
  - each fighter now builds a named rig, `FacingPivot/BodyPivot/{sprite, KeyMount/KeyBob/key_sprite}`;
  - `FighterAnimPlayer` is the only writer of `BodyPivot` and `KeyBob`; `KeyAnimPlayer` is the only writer of `key_sprite.frame`;
  - both run MANUAL and are put at `state_t` at the end of each physics step, so they freeze with hitstop and pause;
  - `SteamMount` (A6) now follows `KeyMount`.
- **Fixtures, not part of the game:** `godot/previews/jab_preview.tscn` (the strip; `--loop`, `--boxes`, `--dark`, `--left`, `--clocks`) and `key_cycle_preview.tscn` (the seam; `--dark`, `--zoom`).

**Run the tests** from the repo root, through the wrapper. Run `godot --headless --path godot --import` once after cloning:
```bash
./scripts/run-test.sh test_wind_key_cycle_readback.gd 60
```
```bash
./scripts/run-test.sh test_jab_action_readback.gd 60
```
```bash
./scripts/run-test.sh test_a7_structure.gd 60
```
```bash
./scripts/run-test.sh test_a7_edges.gd 60
```
```bash
./scripts/run-test.sh test_a7_pins.gd 60
```

Expected results:
- `test_wind_key_cycle_readback`: 26 checks, 0 failed;
- `test_jab_action_readback`: 58 checks, 0 failed;
- `test_a7_structure`: 57 checks, 0 failed (also at 30);
- `test_a7_edges`: 70 checks, 0 failed (60 only: at 30, input can't land on odd ticks);
- `test_a7_pins`: 49 checks, 0 failed (also at 30).

The A5 and A6 commands above still give their counts.

**See it:**
- **In the game:** `godot --path godot`, Enter. Jab with **J**. Walk or jab until the wind is low, then hold **S** to see the key turn.
- **Fixtures:**
  ```bash
  godot --path godot res://previews/jab_preview.tscn -- --loop
  ```
  ```bash
  godot --path godot res://previews/key_cycle_preview.tscn
  ```
- **Captures:** `--fixed-fps 60 --disable-vsync --always-on-top` (the capture command is at the top of each preview script).

**Docs for A7:**
- CLAUDE.md (reviewed; imports the brief);
- CHANGE-BRIEF.md (v1 plus two dated revisions);
- TUNING.md ("A7 jab_action");
- TEST-REPORT.md ("Assignment 7");
- FRICTIONAL.md;
- SOURCES.md;
- `godot/assets/props/ATTRIBUTION.md`;
- `design/a7/BRIEF-FACTS.md`;
- `evidence/a7/` (probes, baseline, pins, Step 5 plan and logs, edges, mutations, seam fix);
- `captures/jab_action/` (strip frames r0–r2);
- `prompts/a7/`.

**Known limitations (A7):**
- The fighter's jab picture appears on the first JAB tick, five frames before the hitbox, and swaps back on the IDLE tick. Mashing J shows the idle picture for one frame between jabs. Both come from the A2 art per state, not the clips (TEST-REPORT A7-12).
- Rivet is drawn facing right on the title and intro until the first FIGHT tick. This was there before A7.
- A single rewind in the game reaches full wind after at most 2.5 turns, and the key then holds.
- `claude -p` was spend-limited until 2026-12-01, so all agent prompts ran in the interactive Claude Code session.

**A7 film:** [claude-liam-walker-tinknockout-tharun-m-a7-animation.mp4](https://drive.google.com/file/d/1gdxG-RNG4bh9KgMArhkk_oH-PP5GQH_9/view?usp=sharing) (Google Drive) · SHA-256 `0318373f1799c3629c910038feb023871aa5eefdf6fdf4ee6d88a873776046bd` · 4K 3840×2160, 11:57 · shows game source `a5978c0`. Watched in full by Tharun on 2026-11-22. Beat sheet, script, evidence ledger and QC records: `youtube/claude-liam-walker-tinknockout-tharun-m-a7-animation/` (the MP4 itself is not in GitHub).

## Assignment 9 — utility AI for Rivet, and teaching it (tag `a9`)

**Started from:** tag `a8` (`ed3c096`).
- **The game:** Godot 4.7.2.stable, Forward+ on Vulkan (MoltenVK), Apple M4, macOS 15.6.1; physics 60 ticks/s.
- **The teaching projects:** Compatibility renderer.

**Added to the game:**
- **Rivet's brain is now a utility AI** (`godot/fighter/rivet_brain.gd`, swap `4b084b0`). It replaces the 59-line priority if/else.
  - **Every physics tick** it scores seven actions in [0, 1] from response curves (`godot/ai/utility_curves.gd`): retreat, rewind, block, pop, advance, jab, cutlass.
  - **It picks the best.** Scores within 0.02 count as tied, and a `RandomNumberGenerator` seeded 4242 breaks the tie, so a fight replays the same.
  - **A commitment flag** holds retreat and rewind until wind 90.
  - **It writes only Rivet's intent.**
- **The F2 debug overlay** (`godot/ui/ai_debug_overlay.gd`): it shows every action's score and the choice in gold, reads only, and is hidden by default.
- **Named scenarios** (`godot/ai/scenarios.gd`): `low_wind_retreat`, `close_startup_threat`, `long_range_pop`, `low_hp_finisher`.
- **Tests:** `test_rivet_legacy_pin.gd` (the old brain pinned, then re-pinned), `test_a9_utility_rules.gd` (rules R1–R5 through the real loop) and `cost_ai.gd` (the price).

**Added for teaching (`teach/`):**
- **Two standalone Godot projects,** `teach/starter/` (stubs) and `teach/solution/`, with 12 greybox scenes and three exercises:
  - Ex1: considerations in [0, 1];
  - Ex2: selection, the `dt` cooldown and the seeded tie-break;
  - Ex3: a read-only F2 overlay.
- **Documents:** `teach/TUTORIAL.md`, `teach/DEBUGGING.md`, `teach/REPORT.md`.
- **Licence:** MIT for code, CC BY 4.0 for text (`teach/LICENSE`).

**See it in the game:**
- **A scenario:** run it, press Enter, then F2.
  ```bash
  godot --path godot -- --scenario=close_startup_threat
  ```
  Then press J or K close to Rivet to watch him hold Block. The other scenario names work the same way.
- **The normal game:** `godot --path godot` works as before, and F2 toggles the overlay in any fight.

**Run the tests** from the repo root, through the wrapper. Run `godot --headless --path godot --import` once after cloning:
```bash
./scripts/run-test.sh test_a9_utility_rules.gd 60
```
```bash
./scripts/run-test.sh test_rivet_legacy_pin.gd 60
```
```bash
./scripts/run-test.sh cost_ai.gd 60 300
```

Expected results:
- `test_a9_utility_rules`: 40 checks, 0 failed;
- `test_rivet_legacy_pin`: 27 checks, 0 failed;
- `cost_ai`: `cost_ai done, 0 setup problems`, with about 0.005 ms per agent per frame (budget under 0.10).

The A5–A7 commands above still give their counts.

**The exercise checks.** Each check runs against both projects. Against the solution it must PASS; against the starter it must FAIL on an assertion until you do the exercise:
```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_ex1_considerations.gd 60
```
```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_ex1_considerations.gd 60
```

Expected results:

| Check | Solution | Starter |
|---|---|---|
| `test_ex1_considerations.gd` | 7/0 | 6 failed |
| `test_ex2_selection.gd` | 7/0 | 5 failed |
| `test_ex3_debug_boundary.gd` | 5/0 | 3 failed |

Start with `teach/TUTORIAL.md`.

**Docs for A9:**
- CLAUDE.md;
- CHANGE-BRIEF.md (v1.3 plus one dated revision);
- TEST-REPORT.md ("Assignment 9");
- FRICTIONAL.md;
- SOURCES.md;
- `design/a9/BRIEF-FACTS.md`;
- `evidence/a9/`:
  - the baseline;
  - the Step 2 plan and logs;
  - cost;
  - the Step 3 plan and logs;
  - the follow-through;
  - the warning fixes;
  - the human checks;
  - the report facts;
- `prompts/a9/`.

**Known limitations (A9):**
- **One agent,** measured at one agent.
- **No learner tryout took place,** so every claim about how well the teaching works is predicted (`teach/REPORT.md`).
- **The teaching solution dithers** between advance, retreat and rewind around wind 36 in `low_wind_retreat`. The game's Rivet does not, because of his commitment flag. In the tutorial this is the challenge.
- **Exercise 1's check** tests range and ordering, not magnitudes.
- **Headless runs** show no GDScript analyzer warnings, and the cost was measured headless with the editor binary (TEST-REPORT A9-9).
- **The seeded tie-break** revises the GDD's "no randomness" rule. The brief records this, and `GDD.md` itself is unchanged.

**A9 film:** [claude-liam-walker-tinknockout-tharun-m-a9-utility-ai.mp4](https://drive.google.com/file/d/1zKt3MHHYHnl4sw77Bwm5HMnM0AUCEHto/view?usp=sharing) (Google Drive) · SHA-256 `2a5b7554ff29800bf8b3b643091537e1b5c71f03f9a5a2a3ff1e2c8ced51196d` · 4K 3840×2160, 9:33 · Explain → Show → Try · shows game and teaching source `1561260`. Narration written by Claude and approved by Tharun as is; voice is Kokoro text-to-speech. Beat sheet, script, evidence ledger and QC records: `youtube/claude-liam-walker-tinknockout-tharun-m-a9-utility-ai/` (the MP4 itself is not in GitHub).
