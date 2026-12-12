# Evaluation & Implementation Report: Utility AI for Rivet

## Tryout Status & Observation Sources

No live learner tryout took place for this submission, so every claim in this report about how effectively teach/TUTORIAL.md and the exercises teach a new learner is predicted, not observed on a student. All "observed" findings below come from non-learner verification runs:

- A fresh-clone walkthrough of teach/TUTORIAL.md executed by Claude (who authored the solution, rather than a naive learner), recorded in evidence/a9/step4/follow-through.md.
- In-editor F6 inspection of teach/starter/ and in-game F2 debug overlay checks performed by Tharun, recorded in evidence/a9/human-check-overlay.md and evidence/a9/step4/follow-through.md.
- Deliberately planted mutations (m1–m5) run against the exercise checks, recorded in evidence/a9/step3/mutation_*.log and rerun in evidence/a9/step4/warnings-fix/.

## 1. Learner, Learning Objectives, and Pedagogical Rationale

### Target Learner & Motivation

The tutorial targets a Godot 4 programmer—or a CSYE 7270 student coming off the fighter state machine and animation work—who already knows basic GDScript (RefCounted, dictionaries, and fixed-timestep physics loops) and wants to build an inspectable, deterministic AI opponent without relying on rigid if/else chains.

Up to commit ce488bd (before the Utility AI swap in 4b084b0), Rivet's brain used a 59-line priority if/else chain (low wind -> close startup block -> long-range pop -> advance and swing). Priority order breaks down when rules conflict—for example, when Rivet's wind is low while an opponent at <= 7.0 HP stands within jab range (7.0 damage, fighter.gd:42), forcing a retreat instead of finishing the round. Utility AI converts raw combat variables into [0.0, 1.0] considerations so competing trade-offs can be scored and compared directly.

### Learning Objectives (LO1–LO3)

- LO1 — Consideration normalization & scoring (utility_scorer.gd): Convert raw combat state (wind, hp, foe_hp, gap, wall_margin, and foe_attacking_soon) into bounded [0.0, 1.0] consideration scores.
- LO2 — Context-sensitive selection, trade-offs & seeded tie-breaking (utility_selector.gd): Select the highest-scoring legal action, count down pop_cd using dt, and resolve close ties within 0.02 deterministically using a seeded RandomNumberGenerator.
- LO3 — Read-only debug visualization & boundary safety (debug_overlay.gd): Toggle an on-screen readout (F2 / debug_ai) showing the chosen action, candidate scores, and pop_cd without mutating fighter state, intent, or brain fields.

### Rationale for Exercise Ordering (Ex1 -> Ex2 -> Ex3)

The three exercises follow the exact runtime data flow of the pipeline: ArenaSnapshot -> five considerations (Ex1, utility_scorer.gd) -> action_scores() (provided in utility_scorer.gd) -> choose_action() (Ex2, utility_selector.gd) -> agent.gd writing intent, while DebugOverlay (Ex3, debug_overlay.gd) reads the final snapshot.

- Isolated verification: Each exercise check stands alone so a stub in one file cannot mask what the next check tests. Exercise 2 uses fixed ScoreProvider tables rather than calling Exercise 1's stubs, and Exercise 3 reads a ScriptedBrainSnapshot without depending on Exercise 1 or 2. On teach/starter/, all three checks parse cleanly and fail on explicit assertions (6/7, 5/7, and 3/5 checks failing in evidence/a9/step4/warnings-fix/starter_*.log).
- Focused learner scope: Because action_scores() is provided with fixed cross-action weights in utility_scorer.gd, the learner focuses on shaping individual [0.0, 1.0] consideration curves, deterministic selection/cooldowns, and read-only inspection across 12 standalone greybox scenes (Compatibility renderer; MIT license for code and CC BY 4.0 for written docs in teach/LICENSE).

## 2. Implementation Analysis

### Architecture: Full Game vs. Standalone Teaching Projects

| Component | File | Size / Details | Role |
|---|---|---|---|
| Game Brain | godot/fighter/rivet_brain.gd | 153 lines | Replaces the 59-line priority if/else chain (ce488bd -> 4b084b0) |
| Utility Curves | godot/ai/utility_curves.gd | 24 lines | Reusable response curves (linear, inverse, below, above, flag) |
| Game Debug Overlay | godot/ui/ai_debug_overlay.gd | 63 lines | CanvasLayer on layer 11, hidden by default, toggled via F2 (debug_ai), highlights chosen action in gold |
| Named Scenarios | godot/ai/scenarios.gd | 40 lines | Loads low_wind_retreat, close_startup_threat, long_range_pop, and low_hp_finisher via --scenario= |
| Main Loop Hookup | godot/game/main.gd | +15 lines | Wires scenario loading, brain.reseed() in _reset_fighters(), and F2 overlay toggling |

Game Brain Execution (rivet_brain.gd): main.gd:155 calls think(dt) once per physics tick during unpaused FIGHT state, writing only me.intent and internal brain tracking fields (scores, choice, ties_broken, pop_cd). It evaluates seven actions (`retreat`, `rewind`, `block`, `pop`, `advance`, `jab`, `cutlass`), resolves ties within `TIE = 0.02` via a seeded `RandomNumberGenerator` (`SEED = 4242`), uses `IDLE_FLOOR = 0.1` as a floor (`rivet_brain.gd:17-19`), and relies on a `retreating` commitment flag (`rivet_brain.gd:21, 38`) so Rivet continues retreating/rewinding until wind recovers to `90`.

Teaching Projects (teach/starter/ & teach/solution/): Use the same pipeline (ArenaSnapshot -> UtilityScorer -> UtilitySelector -> agent.gd -> DebugOverlay), deliberately simplified to five considerations without the game's commitment flag, attack cooldowns, or combos.

### Measured Performance vs. Budget

| Metric | Value | Notes & Source |
|---|---|---|
| Target Budget (CHANGE-BRIEF.md §4) | < 0.10 ms / agent / frame | 1 AI agent at 60 fps |
| Measured Mean (think(dt)) | 0.0054 ms / agent / frame | Mean across 3 fresh headless processes, 300 timed frames each after 60 warm-up frames, overlay off (~18× under budget; evidence/a9/cost/SUMMARY.md) |
| Post-Warning-Fix Rerun | 0.0055 ms / agent / frame | evidence/a9/step4/warnings-fix/game_runs.txt |
| Worst Single Tick | 0.011 ms | Well below the 0.10 ms per-frame budget |
| Instrumentation Overhead | 0.0001 ms | Measured via a do-nothing brain |

Because think(dt) evaluates all considerations and all seven action scores on every tick regardless of which action wins, per-tick execution time stays flat. (Performance.TIME_PHYSICS_PROCESS reported 0.0000 in headless mode, so think(dt) was instrumented directly instead.)

### Automated Verification Coverage

- Game rule suite (test_a9_utility_rules.gd): Passes 40/0 at 60 fps across all nine groups (R1: 6, R2: 10, R3: 4, R4: 4, R5: 5, D1: 2, B1: 1, B2: 3, S1: 5) by running main.tscn, wrapping the brain in a spy, and injecting Bolt inputs via Input.parse_input_event rather than calling decision helpers in isolation.
- Legacy pin & baseline suites (test_rivet_legacy_pin.gd): Pinned the pre-swap brain (26/0 in c7fd378), re-pinned post-swap (27/0 in cb184e5), and kept all 18 baseline runs green with identical counts (evidence/a9/baseline/SUMMARY.txt, warnings-fix/game_runs.txt).
- Teaching checks & mutations: teach/solution/ passes 7/0 (Ex1), 7/0 (Ex2), and 5/0 (Ex3), while each of the five planted mutations (m1–m5) fails on its single corresponding assertion.

### Known Limits

- Single-agent scope: Only one AI opponent exists and was benchmarked, matching the change brief's scope.
- Score-edge dithering in the teaching solution: Without the main game's retreating commitment flag, teach/solution/ oscillates between advance, retreat, and rewind around wind = 36 and gap = 160–170 px (434 action changes in 900 ticks in evidence/a9/step4/probe_jitter.log; 398 changes in follow-through/learner_starter_probe_jitter.log). Adding a +0.08 persistence bonus in agent.gd reduces switching to 37 changes, though recovering wind past 50 requires explicit state commitment rather than a score bonus alone (follow-through/challenge_v2_check.md). This behavior is left unpatched in teach/solution/ as the tutorial's challenge exercise.
- Ordering-only assertions in Exercise 1: test_ex1_considerations.gd:33-74 verifies [0.0, 1.0] bounds and directional ordering (>), not exact magnitudes, so an overly weak curve with the right direction still passes.
- Rare natural tie-breaks: In standard mixed combat, cutlass slots occurred at 70.45 and 87.15 wind where jab and cutlass never tied (step2/probe_attack_winds.txt), requiring a dedicated scenario holding wind around 45 to exercise R5.
- Headless blind spots & GDD revision: Headless runs do not render UI layout or emit GDScript analyzer warnings, requiring human editor checks (warnings-fix/SUMMARY.md), and cost was measured on the headless editor binary rather than an exported build (cost/SUMMARY.md). In addition, the seeded tie-break revises the GDD's original "no randomness" rule (documented in CHANGE-BRIEF.md, while GDD.md remains untouched).

## 3. Predicted vs. Observed Outcomes

Because no student tryout was conducted, all entries under "Observed" reflect Claude's fresh-clone walkthrough, planted mutations (m1–m5), and Tharun's in-editor/in-game checks rather than learner behavior.

### Predicted Learner Pitfalls (CHANGE-BRIEF.md §6)

| # | Predicted Pitfall | Non-Learner Observation | Status |
|---|---|---|---|
| 1 | Unclamped curves (< 0 or > 1) or inverted wind direction | Planted m1 (unclamped 1 - wind/50) and m2 (inverted linear(wind)) were each caught by one Ex1 assertion; m2 prints "clamp and normalize wind" even though direction is the flaw | Predicted (verified via planted mutations only) |
| 2 | Misbalanced cross-action weights making retreat or advance always win | Designed out of the exercises because action_scores() is provided; however, Ex1 checks ordering (>) rather than magnitude, so weak considerations pass | Partially designed out; untested on a learner |
| 3 | Overlay mutating state, wall-clock cooldowns, or unseeded randf() | Planted m3 (global randf()), m4 (Time.get_ticks_msec()), and m5 (overlay writing fighter wind) were each caught by a single assertion | Predicted (verified via planted mutations only) |

### Predicted Implementation Risks (CHANGE-BRIEF.md §6)

| # | Predicted Risk | What Actually Happened |
|---|---|---|
| 1 | Non-deterministic tie-break | Seeded rng.randf() stayed deterministic, but the first R5 run failed (ties_broken > 0 (got 0)) because mixed fights never hit the 0.02 tie window; adding a dedicated wind-45 scenario brought R5 to 5/0. |
| 2 | Brain mutating hp or position directly | Did not occur; B1 verifies every tick that fighter hp, wind, position, state, and facing remain untouched during think(dt). |
| 3 | Wall-clock cooldown drifting across pause | Did not occur; R3 verifies the second pop fires 168 +/- 1 unpaused ticks after the first across a pause, and m4 confirms the teaching check catches wall-clock timers. |
| 4 | Missing debug_ai input action or broken toggle | Did not occur; B2 confirms debug_ai exists and toggles visibility cleanly. |

### Unpredicted Issues Surfaced During Development & Walkthrough

- Legacy brain block flicker & GDScript parse errors: Probing the pre-swap brain revealed block_toggle flipping every tick during a single startup (pinned as-is before replacement), while building the new brain hit an inner-class Logger name collision with Godot's native Logger class and a := type-inference parse error on an untyped Dictionary lookup (evidence/a9/step4/real-failures.md).
- Test harness hazards: A test retained a node reference after freeing the scene (B2), another loop hung past timeout after an early KO (P5), and Performance.TIME_PHYSICS_PROCESS returned 0.0000 in headless mode.
- Tutorial challenge defects (`F1`–`F3`): The initial challenge instructions never said where to put the persistence bonus, lacked a numeric target, and omitted instructions on how to structure the test.
- Editor-only warnings & label overlap: Headless runs hid 11 GDScript analyzer warnings in teach/starter/ (10 unused-parameter warnings in stubs and 1 integer-division warning), overlapping UI labels, and untracked .uid / project.godot modifications when opening the projects in the editor (warnings-fix/SUMMARY.md).

## 4. Inspect-and-Revise Cycles

1. Challenge Section Rewrite (from Fresh-Clone Walkthrough):
   - Observation: Following the original challenge prompt and adding a +0.04 bonus inside choose_action() broke the Exercise 2 tie check (FAIL EX2: expected both 'jab' and 'cutlass' ... got jab 301, cutlass 0).
   - Revision: Rewrote the challenge section in teach/TUTORIAL.md to place the persistence bonus inside agent.gd's mode == "scorer" branch, set a measurable < 40 action-change target over 900 ticks, and specify reusing low_wind_retreat.tscn with open() and agent.history (26690ec).
   - Recheck: Confirmed Ex1–Ex3 remain green while the learner test fails at 399 changes with no bonus and passes at 37 changes with +0.08 (follow-through/challenge_v2_check.md).
2. In-Editor Warning & Layout Cleanup (from F6 Run):
   - Observation: Running `teach/starter/` in the Godot editor (`F6`) surfaced 11 Debugger warnings, overlapping fighters' labels, and untracked `.uid` / `project.godot` diffs.
   - Revision: Fixed the integer division, layout spacing, and project metadata in commit 1561260.
   - Recheck: Reran all starter, solution, mutation, and game suites green; the warning scan now shows only the 10 intentional stub-parameter warnings (warnings-fix/SUMMARY.md).
3. Holding Block Through Strike Windows (from Swap Probes & Overlay Playtest):
   - Observation: While Rivet ran the old brain, Bolt's cutlass hit Rivet on tick 11 after its 9 startup ticks, recorded as unblocked (`false`) on line 32 of `evidence/a9/step2/rules_old_brain.log`.
   - Revision: Revised rule R2 on 2026-12-11 (CHANGE-BRIEF.md, A9 revisions) so Rivet holds Block throughout the opponent's strike window.
   - Recheck: Verified "R2 cutlass ... block held on all 9 startup ticks" and the blocked hit in evidence/a9/step2/overlay_run2.log, and confirmed in-play with the F2 overlay (human-check-overlay.md) that the gold block indicator matches Rivet holding guard.
