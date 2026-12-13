# walker-tinknockout-tharun-m — Tin Knockout

Tin wind-up toys box in a glass bowl in a toy shop after closing. You play **Bolt**, a tin deep-sea-diver toy. Every punch, cutlass swing and cork-gun shot unwinds your spring, and rewinding leaves you open.

This repository is the **CSYE 7270 Assignment 2 asset slice**: generated art, sound effects and music, proven together in one small playable Godot scene.

- **Started from:** an empty Godot 4.7 project. Patterns (viewport, input-driven tests, capture contract) come from my Assignment 1, [walker-jumpman-tharun-m @ bb63748](https://github.com/Tharun-Maheswararao/walker-jumpman-tharun-m), which extends [nikbearbrown/walker-jumpman @ 9387542](https://github.com/nikbearbrown/walker-jumpman). No game code was reused. See [SOURCES.md](SOURCES.md).
- **Engine:** Godot 4.7.2.stable, Forward+ on Vulkan (MoltenVK on macOS) from Assignment 5 on; Assignments 2 and 3 used GL Compatibility. Tested on macOS 15.6, Apple M4.

## Run

```bash
git clone https://github.com/Tharun-Maheswararao/walker-tinknockout-tharun-m.git
cd walker-tinknockout-tharun-m
godot --path godot          # or open godot/project.godot in the Godot editor and press F5
```

## Controls

| Key | Action | Pad |
|---|---|---|
| Enter / Space | start | A |
| A / D or ← / → | walk (Bolt turns to face the way he walks) | D-pad |
| J | jab (12 wind) | X |
| K | tin cutlass (22 wind) | Y |
| L | cork pop-gun (30 wind) | B |
| I or ↑ (hold) | block (in front only) | RB |
| S or ↓ (hold) | rewind the spring (one click = 10 wind) | LB |
| Esc / P | pause (music muffles) | Start |
| **M** | **mute / unmute music** | |
| **N** | **mute / unmute effects** | |
| R | rematch after K.O. | Back |
| F1 | show hurtboxes (green) and hitboxes (red) | |
| **F2** | **show / hide Rivet's AI debug overlay (A9): every action's utility score, the choice in gold** | |
| F9 | (debug builds) A5 in-engine tint captures | |
| **F10** | **(debug builds) toggle vsync, for the A6 GPU-price FPS comparison** | |

## What the slice demonstrates

- **Character:** 11 generated static poses, one per state, swapped on state change, flipped at runtime for left-facing, and anchored to a 50×106 hurtbox. Rivet is a palette swap.
- **Environment:** a generated toy-shop / glass-bowl background, plus generated props (key, cutlass, pop-gun, cork).
- **Sound:** 6 generated event sounds (bell, jab, cutlass, pop, rewind click, spring-empty). Each fires once per event from gameplay signals. Gameplay never calls audio.
- **Music:** a generated waltz loop. It slows below 25 % spring, muffles on pause, and stops on K.O.
- **Readable muted:** spring dials, state labels, distinct poses, hit sparks, hitstop and K.O. text.

## Tests

```bash
godot --headless --path godot --script res://tests/test_slice.gd   # 25 checks
python tools/edit/check_seam.py                                     # music loop seam
```

## Documents

| File | Contents |
|---|---|
| [GDD.md](GDD.md) ([PDF](GDD.pdf)) | game design document for the full game; figures in `design/gdd/`, PDF built by `tools/gdd/build_pdf.py` |
| [CONCEPT.md](CONCEPT.md) | concept, core loop, pillars, art and audio direction |
| [STORYBOARD.md](STORYBOARD.md) | 7 panels |
| [CHARACTER-SHEET.md](CHARACTER-SHEET.md) | the character spec |
| [CHANGE-BRIEF.md](CHANGE-BRIEF.md) | plan and predictions (committed before generation) |
| [ASSET-LOG.md](ASSET-LOG.md) | every generation: prompt, seed, outcome, edits |
| [SOURCES.md](SOURCES.md) | models, licenses, who did what |
| [TEST-REPORT.md](TEST-REPORT.md) | results |
| [FRICTIONAL.md](FRICTIONAL.md) | design log |
| [SUBMISSION.md](SUBMISSION.md) | Canvas submission |

## Known limitations

1. The sound effects and music were picked by Claude's signal analysis, not by ear (see SOURCES / TEST-REPORT).
2. The background shows the bowl from outside.
3. Rivet followed a fixed priority pattern up to Assignment 8. Since Assignment 9 he runs a utility AI (see below).
4. Bolt's eyes are hand-painted on every pose.
5. Bolt's yellow helmet has low luminance contrast against the pink castle at his start position.
6. Only one round; there are no weapon pickups yet.

## Film

**Final film:** [claude-liam-walker-tinknockout-tharun-m-gamedev.mp4](https://drive.google.com/file/d/1vp5DGYY0RXe-cttXE4endf4W7YCuIrck/view?usp=sharing) (Google Drive, 4K, 6:46). SHA-256 `8c6c491bb59df135f083786f04832c0b68c3f74a2b47c13303581a1e86edeb83`. Shows source revision `64c037a`. The MP4 is kept out of GitHub; the reel's beat sheet, evidence ledger and QC records are in `youtube/claude-liam-walker-tinknockout-tharun-m-gamedev/`.

---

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
