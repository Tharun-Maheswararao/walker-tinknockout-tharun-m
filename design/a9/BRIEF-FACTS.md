# A9 brief facts (utility AI for Rivet)

These facts were gathered by Claude on 2026-12-10 from the code at `ed3c096` (tag a8), before any A9 prompt. They contain no decisions.
The brief's decisions belong to Tharun: the learner, the learning objectives, the exercise designs, the rules and numbers, the budget and the predictions.

## 1. What utility AI replaces

- **Rivet's controller today:** `godot/fighter/rivet_brain.gd`, 59 lines, `extends RefCounted`.
  - It is a priority-ordered if/else on distance, wind, the foe's state and cooldowns.
  - The header comment says it is "not real AI - that is a next step" and has "no randomness, so scripted tests replay identically" (`rivet_brain.gd:2-6`).
- **What it does** (`rivet_brain.gd`, matching `GDD.md:178`):
  - Below 25 wind, it retreats: it walks away while the gap is under 170 px and it is not at a wall, otherwise it rewinds, until it reaches 90 wind (`:26-35`).
  - It blocks every other JAB or CUTLASS startup it sees within 90 px when the foe's `state_t` is under 0.08 s (`:37-42`).
  - It fires a pop shot beyond 230 px with more than 50 wind, at most every 2.8 s, and not in a round's first 1.5 s (`:43-45`, `main.gd:116-117`).
  - It walks in until the gap is 64 px (`:46-47`).
  - In range, it runs jab, jab, cutlass with a 0.75 s cooldown, turning first if it faces away (`:48-57`).
- **The seam:** a brain is any object with `me: Fighter` and `think(dt)` that writes `me.intent`.
  - `intent` is `{move: -1|0|1, jab, cutlass, pop, block, rewind}` (`fighter.gd:59`).
  - The fighter reads it in `step` and never knows who wrote it (`fighter.gd:10`, `GDD.md:511`).
  - `main.gd:28` declares `var brain`. `main.gd:82-83` creates it with `brain.me = rivet`. `main.gd:155` calls `brain.think(dt)` once per physics tick in FIGHT, when not paused, after `_read_player()` and before `_simulate(dt)`.
  - In INTRO and KO, main writes a neutral intent itself (`main.gd:147-148`, `:165`), so no brain runs.
- **What a brain can read without writing:** `me` and `me.opponent`, with their `position`, `state`, `state_t`, `wind`, `hp` and `facing`, plus `arena_min` and `arena_max` (`fighter.gd:47-60`).
  - The attack table lists costs, startup, active and recovery times, and boxes (`fighter.gd:37-41`).
  - Corks in flight live in `main.corks`. The brain has no reference to `main` today.

## 2. The clock

- `think(dt)` runs on the physics clock: 60 ticks per game second under any `--fixed-fps` (`CLAUDE.md`, Headless facts; `evidence/a7/probes/probe_phase_ticks_60fps.txt`, `_30fps.txt`).
- At `--fixed-fps 30`, each process frame runs two ticks.
- Today the brain decides on every tick. Its only timers are its own float counters (`cooldown`, `pop_cd`), decremented by `dt`.

## 3. Tests that touch the brain (pins to keep green)

- **Only one existing test runs the real brain:** `test_slice.gd:192-215`, `scripted_fight` / `test_mute_does_not_change_game`. It calls `fresh(true)` (`:193`) and plays the same scripted fight twice, muted and unmuted. It asserts that the two end states are equal.
  - It does not pin what Rivet does, only that two runs match. It needs the new brain to be deterministic per fresh `main.tscn`.
  - An RNG seeded the same way at each brain's creation would satisfy it. A shared global RNG that is never reseeded might not, which nothing has tested yet.
- **Every other test that loads `main.tscn` replaces the brain before the fight** with a frozen or scripted stand-in. These tests do not see the new brain, provided the replacement still works by assigning `main.brain`:
  - `test_slice.gd:55`;
  - `test_rewind_tint.gd:102`;
  - `test_impact_effect_state.gd:100`;
  - `test_wind_steam_state.gd:86`;
  - `test_a7_pins.gd:91`;
  - `test_a7_structure.gd:128`;
  - `test_a7_edges.gd:84`;
  - `cost_effects.gd:87`.
- No test today pins Rivet's actual choices (when it blocks, retreats or pops). If the brief wants the old behaviour on record before the change, that would be a new pin test.

## 4. Randomness today

- No gameplay code uses randomness.
- The one random call is presentation: camera shake, `main.gd:247`, the global `randf_range` with no seed.
- `GDD.md` makes "no randomness" a design rule for opponents (`GDD.md:526, 551, 583`). A utility AI with a seeded random tie-break or weighted pick would revise that rule, and the brief would need to say so. A utility AI with a pure argmax would keep it.

## 5. Debug input and keys in use

- Input actions are registered in code, not in `project.godot`: `godot/game/controls.gd:5-19` (keyboard), `:20-25` (pad).
- **Keys in use:** A/D/arrows, J, K, L, I/Up, S/Down, Esc/P, Enter/Space, R, M, N, F1 (`debug_boxes`, toggles hitbox drawing: `main.gd:132-133`, `:261`), F9 (capture, `debug_capture.gd:18`) and F10 (vsync, `debug_vsync.gd:9`).
  - F9 and F10 read raw keys and are not actions.
- A new debug toggle as an **input action** needs a new entry in `controls.gd` (for example F2 to F8, which are free).

## 6. Agents and the cost method

- The game has two fighters and one brain (Rivet's). Bolt is always the player (`main._read_player`).
- A CPU-versus-CPU scenario, or a second brain on Bolt, needs a change to main or a separate scene. None exists.
- **The A6 cost method** in `godot/tests/cost_effects.gd`: load `main.tscn`, freeze the brain (`:87`), reach FIGHT, warm up, then time `FRAMES` frames. It records wall time and `Performance` `TIME_PROCESS` / `TIME_PHYSICS_PROCESS` (`:60-78`). It was run as `./scripts/run-test.sh cost_effects.gd 60 300`.
  - The handout asks for an empty-scene baseline, 60 warm-up frames, 300 timed frames, and three repeats in three fresh processes.
- **Machine:** Apple M4, 10 cores, macOS (Darwin 24.6.0). Godot 4.7.2.stable.official.ed1daf0bf, Forward+.

## 7. Built-ins

- Godot 4.7.2 has no utility AI, behaviour tree or planner node.
  - It has `AStarGrid2D`, `AStar2D/3D` and `NavigationAgent2D/3D` for navigation, and `RandomNumberGenerator` with `seed` and `state`.
- Utility AI would be written from scratch, so the built-ins rule ("show what it does underneath") does not apply to the technique itself.

## 8. Things the handout changes in this repository

- **The wrapper:** A9's `scripts/run-test.sh` adds `GODOT_PROJECT` (default `godot`) and changes the log name to `logs/<project-basename>_<test>_<tag>.log`, for example `logs/godot_test_slice_60fps.log`.
  - Agents never edit the wrapper (`CLAUDE.md`, Ownership), so Tharun replaces it.
- **Baseline:** `evidence/a7/baseline/SUMMARY.txt` covers 11 runs and predates the A7 tests (`test_a7_pins`, `test_a7_structure`, `test_a7_edges`, `test_jab_action_readback`, `test_wind_key_cycle_readback`). A9's baseline should cover all of them under the new wrapper.
- **New folders:** `teach/starter/` and `teach/solution/` are standalone Godot projects (their own `project.godot`), each with a `tests/` folder.
  - The root `.gitignore` already ignores `.godot/` at any depth.
  - `logs/` is not ignored: some logs are tracked.
- **The film skill:** the local `_brutalist/skills/` has `make`, `upload`, `SILENT-MODE.md` and `TIERS.md`. It has no `show-tell` skill (as in A8); the handout says to request the course copy.
- **The A8 pitch** was option (c), a gameplay system: the fighter controller and the animation state machine (`pitch/EXISTS-FACTS.md`). It was not an AI system, so the handout's "first piece of the pitch" note applies only if Tharun decides the brain belongs to that system.
