# CLAUDE.md — Tin Knockout (Godot 4, GDScript)

## Project context

- **Engine:** Godot 4.7.2.stable.official.ed1daf0bf (`godot --version`; `evidence/a9/baseline/SUMMARY.txt:1`); `config/features` "4.7" (`godot/project.godot:15`).
- **Renderer:** Forward+ (`godot/project.godot:15`); macOS driver Vulkan (`:31`). Viewport 640×360, window 1280×720, stretch `canvas_items` (`:23-27`).
- **Main scene:** `res://game/main.tscn` (`godot/project.godot:14`), one `Node2D` running `game/main.gd`. Everything else, both fighters included, is built in code in `main.gd:_ready()` (`godot/game/main.gd:40-107`). Main is `PROCESS_MODE_ALWAYS` (`main.gd:41`).
- **Pause** is a game flag, not a tree pause: `var paused` (`main.gd:22`), toggled at `main.gd:134-136`. While it is set, FIGHT skips both `brain.think` and `_simulate` (`main.gd:152-156`).
- **Fighter** (`godot/fighter/fighter.gd`), one per fighter, no `.tscn`: states `enum S` (`:19`); attack table with cost, startup/active/recovery, damage (jab 7, `:42`). `step(dt)` (`:169-197`) returns early in hitstop, adds `dt` to `state_t`, runs the state; KO and WIN ignore `intent` (`:193-194`). An attack starts only if `wind > 0.0` (`:207`); facing changes only when moving (`:215`); a block stops a hit only when facing the attacker (`:265`).
- **Clock:** `main._physics_process` (`main.gd:143-168`) runs at 60 ticks per game second under any `--fixed-fps`; at 30 each process frame runs two ticks (`evidence/a7/probes/probe_phase_ticks_60fps.txt`, `_30fps.txt`).
- **Who writes `intent`** (`{move, jab, cutlass, pop, block, rewind}`, `fighter.gd:56`):
  - Bolt: `main._read_player()` from input actions (`main.gd:170-178`), in FIGHT.
  - Rivet: `brain.think(dt)`, once per tick in FIGHT when not paused, after `_read_player()` and before `_simulate(dt)` (`main.gd:153-156`).
  - INTRO: main writes a neutral intent for both (`main.gd:147-148`). KO: main writes Bolt's only (`main.gd:164`); Rivet keeps his last intent, which KO/WIN ignore.
  - `_simulate` steps Bolt, then Rivet (`main.gd:180-182`). So a condition that becomes true during tick N is first seen by the brain on tick N+1 (`CHANGE-BRIEF.md` §4).
- **Rivet's brain:** `godot/fighter/rivet_brain.gd`, the A9 utility AI (7 actions scored in [0, 1] from `godot/ai/utility_curves.gd`, seeded RNG 4242 breaks ties within 0.02). Created once in `_ready` and not recreated on rematch; `_reset_fighters()` sets `pop_cd = 1.5` and calls `reseed()`. Read-only telemetry: `scores`, `choice`, `ties_broken`. Named scenarios: `godot/ai/scenarios.gd` (`-- --scenario=<name>`).
- **Test seam:** most tests that load `main.tscn` replace `main.brain` before FIGHT; `test_slice.gd`'s muted/unmuted replay and the A9 rule tests run the real brain.
- **Debug input:** actions are registered in code (`godot/game/controls.gd:5-19` keys, `:20-25` pad). F1 is `debug_boxes` (`:18`, toggled `main.gd:132-133`, drawn `:261`). F9 and F10 are raw-key debug tools (`godot/game/debug_capture.gd:18`, `debug_vsync.gd:9`). F2 is `debug_ai` (A9 overlay). F3 is `debug_frames` (A10 frame-data overlay, `godot/ui/frame_data_overlay.gd`).
- **A5–A7 presentation still live:** the A7 rig and clips (`fighter.gd:88-119`, `_apply_pose` `:305-330`, `_sync_clips` `:350-369`; clips in `godot/animations/`). The A6 impact bursts and wind steam (`main.gd:228-238`, `:69-70`, `godot/effects/steam_mount.gd`). The A5 tint driver (`godot/fighter/rewind_tint_driver.gd`).

### Checks, always through the wrapper, from the repository root

`scripts/run-test.sh <test-file.gd> <fps|realtime> [timeout-seconds]` (`scripts/run-test.sh:2`):
- The project is `$GODOT_PROJECT`, default `godot` (`:5`), run with `--path "$project"` (`:13`). Tests live in each project's `tests/`.
- Log: `logs/<project-basename>_<test>_<n>fps.log` (`:12`).
- Timeout 120 s by default (`:13`). Exits 1 if the log contains `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource` (`:15`).
- A missing test file still exits 0, so read the count line, not only the exit code.
- After cloning, run `godot --headless --path godot --import` once (README.md, "Run").

**Everything at once:** `./scripts/run-all-checks.sh [summary-file]` runs every check below (game, benchmarks, both teach projects) with `HOME=../scratch-home`, and prints one line per run with exit code, the test's count line and the text of every `ERROR:` line. A10 baseline: 27 runs, 0 unexpected (`evidence/a10/baseline/SUMMARY.txt`); at `2c48f55`: 34 runs, 0 unexpected, also in a clean clone (`evidence/a10/clean-clone-rehearsal/`). Known, pre-existing ERROR lines: "N resources still in use at exit" (exit-time leak notice) and `Parameter "material" is null` from the headless dummy renderer after `check_props3d.gd` and `test_materials.gd`.

**The game:**

```bash
./scripts/run-test.sh test_slice.gd 60                    # "N checks, N failed" (godot/tests/test_slice.gd:73)
./scripts/run-test.sh check_props3d.gd 60                 # "RESULT: PASS (0 failing)" (godot/tests/check_props3d.gd:101)
./scripts/run-test.sh test_rewind_tint.gd 30              # also 60 and 144 (godot/tests/test_rewind_tint.gd:158)
./scripts/run-test.sh test_materials.gd 60                # (godot/tests/test_materials.gd:42)
./scripts/run-test.sh test_impact_effect_config.gd 60     # (godot/tests/test_impact_effect_config.gd:145)
./scripts/run-test.sh test_impact_effect_state.gd 60      # (godot/tests/test_impact_effect_state.gd:113)
./scripts/run-test.sh test_wind_steam_config.gd 60        # (godot/tests/test_wind_steam_config.gd:92)
./scripts/run-test.sh test_wind_steam_state.gd 60         # (godot/tests/test_wind_steam_state.gd:179)
./scripts/run-test.sh test_a7_pins.gd 60                  # also 30 (godot/tests/test_a7_pins.gd:331)
./scripts/run-test.sh test_a7_structure.gd 60             # also 30 (godot/tests/test_a7_structure.gd:420)
./scripts/run-test.sh test_a7_edges.gd 60                 # (godot/tests/test_a7_edges.gd:230)
./scripts/run-test.sh test_jab_action_readback.gd 60      # (godot/tests/test_jab_action_readback.gd:204)
./scripts/run-test.sh test_wind_key_cycle_readback.gd 60  # (godot/tests/test_wind_key_cycle_readback.gd:179)
./scripts/run-test.sh cost_effects.gd 60 300              # "cost_effects done, N setup problems" (godot/tests/cost_effects.gd:171)
```

A9: `./scripts/run-test.sh test_rivet_legacy_pin.gd 60` (27 checks), `./scripts/run-test.sh test_a9_utility_rules.gd 60` (40), `./scripts/run-test.sh cost_ai.gd 60 300`.

**Save-touching runs** always use the scratch HOME (`CHANGE-BRIEF.md` §3): `HOME="$PWD/../scratch-home" ./scripts/run-test.sh <test> 60`.

**The A9 teaching projects** stay and must keep passing. Each is a standalone project with its own `project.godot` and `tests/`, and the same check file name in both:

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_ex1_considerations.gd 60   # must PASS (teach/solution/tests/)
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_ex1_considerations.gd 60   # must FAIL on an assertion (teach/starter/tests/)
# likewise test_ex2_selection.gd and test_ex3_debug_boundary.gd
```

On the starter, a `SCRIPT ERROR` is a failure for the wrong reason: the starter's stubs must parse and run.

## Headless facts (measured on this Mac: `evidence/a5/headless-facts.txt`)

- A headless run draws nothing, yet still reports `vulkan` / `forward_plus` (line 3); no headless test can judge a colour or whether an overlay is readable.
- Physics runs at 60 ticks per game second under any `--fixed-fps` (lines 12, 23).
- Headless runs faster than real time: wall-clock time (`Time.get_ticks_*`) does not track game time in a test.
- A headless run uses a dummy renderer: node state is observable; the look is not.
- `set_shader_parameter` reads back whatever was set (lines 9-10): a readback proves nothing.
- Capture with `--disable-vsync --always-on-top` as well as `--fixed-fps`, and check that Movie Maker's summary reports the full frame count (2026-11-08).

## Current change

@CHANGE-BRIEF.md

## Ownership

- **Tharun's, not agents':** the learning objectives, the exercise designs and the tutorial's prose (`teach/TUTORIAL.md` explanations) are Tharun's own words. Agents do not edit them; they may point out problems, and any adopted suggestion is recorded in `SOURCES.md`. The same goes for `CHANGE-BRIEF.md`, tryout records and the "In my words" lines in `FRICTIONAL.md`.
- `teach/starter/` gets stubs that parse and run, never solution code. A check that passes on the starter is a bug in the check or the starter; report it, do not make it pass.
- `teach/DEBUGGING.md` entries must be failures that actually happened, each with the output that showed it.
- Files in `godot/shaders/` are hand-written by the human and never edited by an agent. `scripts/run-test.sh` is the handout's wrapper; agents never edit it.
- Clips live as resources in `godot/animations/` and are never built in code at runtime. Effect settings live in scene files in `godot/effects/`.

## One authority

Exactly one writer per property. The brain reads game state and writes only `me.intent` (plus its own fields, such as `pop_cd` and score telemetry). The debug overlay only reads. Unchanged from A7:

| Node / property | The one writer |
|---|---|
| Rivet's `intent` in FIGHT | `brain.think(dt)` (`main.gd:155`) |
| `FacingPivot.scale.x`, body `sprite`, `KeyMount`, `weapon` | `Fighter._apply_pose()` |
| `BodyPivot` (`position:x`, `rotation`), `KeyBob` (`position:y`) | `FighterAnimPlayer` (`jab_action`) |
| `key_sprite.frame` | `KeyAnimPlayer` (`wind_key_cycle`) |

## Godot 4 names

- Use Godot 4 names for 4.7.2, never Godot 3 names (`design/a7/BRIEF-FACTS.md` §7): `Animation.loop_mode`, `AnimationPlayer.speed_scale`, `AnimatedSprite2D`/`sprite_frames`.
- Randomness: a `RandomNumberGenerator` instance with `seed` (and `state`), `randf()`, `randi_range()`. Never the global `randf()` in AI code.
- Input in tests: `Input.parse_input_event()`; actions exist only after `controls.gd` registers them (`InputMap.has_action`).
- If you are unsure a property exists in this version, say so instead of guessing, or check it with `ClassDB` in a headless script and report the result.

## Handoff

Every A10 run starts by reading `HANDOFF.md` and rerunning every test it lists, and ends by rewriting it: files changed, exact commands and real results, what the next run may rely on, and what is unverified.

## Out of scope (A10, `CHANGE-BRIEF.md` §9)

Must not change unless a dated revision in the brief says why first:

- `fighter.gd` (movement, state machine, timings, numbers, hitboxes, the A7 rig and clip sync).
- The A9 brain's scoring (`rivet_brain.gd`, `utility_curves.gd`).
- The A5 shaders (`godot/shaders/`), the A6 effect scenes, the A7 clips, `scripts/run-test.sh`, existing key bindings.
- Every existing test and its expected values.

Allowed: `main.gd` (save, fight timer, menus, scene switch), `hud.gd` (title and KO text), one new `debug_frames` action on F3 in `controls.gd`, new files under `godot/game/`, `godot/ui/`, `godot/prop_room/`, `godot/tests/`, `audit/`, plus `export_presets.cfg`.

## Save and export facts (A10)

- `user://` is `~/Library/Application Support/Godot/app_userdata/walker-tinknockout/`. Every Godot run, tests included, writes `logs/godot.log` there unless HOME is overridden.
- Tests never touch the real save: the save path is injectable, empty under `--script` unless a test sets it.
- Export templates for 4.7.2 are downloaded (SHA-512 checked) but installed only after the no-template export attempt is recorded.
