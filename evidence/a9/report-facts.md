# Facts for teach/REPORT.md

- **Gathered by:** Claude, 2026-12-12, from the committed files and logs.
- **Purpose:** this is raw material, not the report. Tharun writes `teach/REPORT.md` in his own words. Every fact below gives its source.

## 0. The ground rule: there was no tryout

- **The decision:** on 2026-12-12 Tharun chose the handout's fallback, so no real learner tried an exercise.
- **The handout says:** "If no one is available, say so in REPORT.md and label every effectiveness claim as predicted" (Step 5). The handout's verification checklist accepts "the tryout is recorded, or its absence is stated".
- **What was observed, and by whom.** None of this is a learner:

  | Observation | By | Record |
  |---|---|---|
  | The fresh-clone walkthrough, following the tutorial exactly | Claude, who built the solution, so not a naive learner | `evidence/a9/step4/follow-through.md` |
  | The F2 overlay in the game | Tharun | `evidence/a9/human-check-overlay.md` |
  | F6 on the starter in the editor | Tharun | F4 in `follow-through.md` |
  | The brief's predicted mistakes, planted on purpose | Claude | `evidence/a9/step3/mutation_*.log`, rerun in `evidence/a9/step4/warnings-fix/` |

- **Consequence:** everything about whether the teaching helps a learner stays *predicted*.

## 1. Learner, objectives, rationale

These are already Tharun's own words, so the report can draw on them directly:
- **The learner:** `CHANGE-BRIEF.md` §2 (who they are, what they know, what they don't).
- **The objectives:** `CHANGE-BRIEF.md` §3 (LO1–LO3); `teach/TUTORIAL.md` repeats each one under its exercise.
- **Why utility AI:** `CHANGE-BRIEF.md` §1 and `teach/TUTORIAL.md`'s first section. Under a priority chain, low wind always meant retreat, even when one 7-damage jab (`fighter.gd:42`) could finish the foe.

**Facts about the progression, for the rationale:**
- **Order:** Ex1 considerations → Ex2 selection → Ex3 debug overlay, following the data flow in the tutorial's diagram: snapshot → considerations → `action_scores()` (provided) → selector → intent, with the overlay reading alongside.
- **Each check stands alone:**
  - Ex2's scenes use fixed `ScoreProvider` tables, so Ex1's stubs cannot hide an Ex2 result.
  - Ex3 uses a `ScriptedBrainSnapshot`, so it needs neither Ex1 nor Ex2.
  - On the starter all three fail, each on its own assertions: Ex1 6 of 7, Ex2 5 of 7, Ex3 3 of 5 (`evidence/a9/step4/warnings-fix/starter_*.log`).
- **What the learner writes, and what is provided:** the learner writes the five considerations, the selector, and the overlay's toggle and text. `action_scores()`, which combines the considerations with fixed weights, is provided (`teach/starter/utility_scorer.gd`). So the learner never sets the weights between actions.
- **The teaching projects:** standalone greybox, Compatibility renderer, 12 scenes; MIT for code, CC BY 4.0 for text (`teach/LICENSE`).

## 2. Implementation analysis

### Architecture (the game)

| Piece | File | Size | Role |
|---|---|---|---|
| Brain | `godot/fighter/rivet_brain.gd` | 153 lines | Replaces the 59-line priority chain that existed up to `ce488bd`; the swap is `4b084b0`. |
| Curves | `godot/ai/utility_curves.gd` | 24 lines | linear, inverse, below, above, flag |
| Debug overlay | `godot/ui/ai_debug_overlay.gd` | 63 lines | Toggled with F2 (`debug_ai`, `godot/game/controls.gd`); read-only |
| Scenarios | `godot/ai/scenarios.gd` | 40 lines | Named setups, loaded with `--scenario=` |
| Hookup | `godot/game/main.gd` | +15 lines | Overlay, scenario, `brain.reseed()` in `_reset_fighters()`, F2 toggle |

- **The brain:**
  - **The call:** `main.gd:155` calls `think(dt)` once per physics tick in FIGHT, unpaused. It writes only `me.intent` and its own fields (`scores`, `choice`, `ties_broken`, `pop_cd`).
  - **Seven actions:** retreat, rewind, block, pop, advance, jab, cutlass (`rivet_brain.gd:15`).
  - **Selection:** the highest score wins. Scores within `TIE = 0.02` count as tied, and a seeded `RandomNumberGenerator` (`SEED = 4242`) picks among them. Below `IDLE_FLOOR = 0.1`, Rivet stands still (`rivet_brain.gd:17-19`).
  - **Commitment:** a `retreating` flag keeps Rivet retreating or rewinding until wind reaches 90 (`rivet_brain.gd:21, 38`). Because of it, the game's Rivet does not dither at the boundary the teaching solution dithers at (§2, Limits).
- **Overlay:** a CanvasLayer on layer 11, hidden by default. It shows the scores, and the chosen action in gold.
- **Scenarios:** `low_wind_retreat`, `close_startup_threat`, `long_range_pop`, `low_hp_finisher`.

### Architecture (the teaching projects)

- **The flow:** `ArenaSnapshot` → `UtilityScorer` (5 considerations, Ex1; `action_scores()` provided) → `UtilitySelector.choose_action()` (Ex2) → `agent.gd` writes the intent, with `DebugOverlay` (Ex3) reading.
- **Deliberately simpler than the game:**
  - 5 considerations, not the game's full set;
  - no commitment flag;
  - no attack cooldown or combo.

### Measured cost

Source: `evidence/a9/cost/SUMMARY.md`.

| | |
|---|---|
| Budget (`CHANGE-BRIEF.md` §4) | under 0.10 ms per agent per frame, 1 agent, 60 fps |
| Measured | **0.0054 ms** per agent per frame: the mean of 3 fresh processes, 300 timed frames each after 60 warm-up frames, overlay off. That is about 18 times under budget. |
| Highest single think | 0.011 ms |
| The instrument's own cost | 0.0001 ms (a do-nothing brain) |
| Rerun after the warning fixes | 0.0055 ms (`evidence/a9/step4/warnings-fix/game_runs.txt`) |

Two facts about the method:
- **Why the cost barely varies:** every think computes all the considerations and all seven scores, whatever it picks.
- **The instrument:** `Performance.TIME_PHYSICS_PROCESS` read 0.0000 headless, so it was dropped, and `think` was timed directly.

### Tests

| What | Result |
|---|---|
| `test_a9_utility_rules.gd` | 40/0 at 60 fps. Groups: R1 6, R2 10, R3 4, R4 4, R5 5, D1 2, B1 1, B2 3, S1 5. |
| `test_rivet_legacy_pin.gd` | Pinned the old brain before the swap (`c7fd378`, 26/0) and was re-pinned after it (`cb184e5`, 27/0). |
| Earlier suites | All 18 baseline runs stay green, with the same counts (`evidence/a9/baseline/SUMMARY.txt`; rerun in `warnings-fix/game_runs.txt`). |
| Exercise checks | Starter fails on assertions (6, 5, 3 failed) with no SCRIPT ERROR; the solution passes 7/0, 7/0, 5/0. |
| Mutations | 5 planted mistakes, each caught by exactly one assertion. |

**The rule tests drive the real loop:**
- They run `main.tscn`.
- A spy wraps the brain.
- Bolt's keys go in through `Input.parse_input_event`.
- They never call the decision function directly.

### Limits (each with its source)

- **One agent.** Only 1 was measured and only 1 exists, as the brief specifies.
- **The teaching solution dithers:**
  - **What happens:** in `low_wind_retreat` it flips between advance, retreat and rewind around wind 36 and gap 160–170: 434 changes in 900 ticks (`evidence/a9/step4/probe_jitter.log`). A learner's own curves did the same, 398 changes (`follow-through/learner_starter_probe_jitter.log`).
  - **What fixes it:** a persistence bonus reduces it; +0.08 gives 37 changes. No bonus up to +0.30 brought wind past 50 (`follow-through/challenge_v2_check.md`); that needs commitment, like the game's `retreating` flag.
  - **Status:** it is the tutorial's challenge, not fixed in the solution.
- **What Ex1 does not check:** it checks range and ordering (`>`, `teach/solution/tests/test_ex1_considerations.gd:33-74`), not magnitudes. A consideration that is too weak but in the right order passes.
- **Headless runs** draw nothing and print no GDScript analyzer warnings. The overlay's look, the in-editor run and the warnings needed a person at the editor (`warnings-fix/SUMMARY.md`).
- **Ties are rare** in a real fight: the mixed fight never tied, so R5 uses a scenario built to tie, with wind held at 45 (`step2/probe_attack_winds.txt`).
- **Randomness:** the seeded tie-break revises the GDD's "no randomness" rule, which the brief records (`CHANGE-BRIEF.md`, Design choices). `GDD.md` itself is unchanged.
- **The cost** was measured with the editor binary, headless, not an exported build (`cost/SUMMARY.md`).

## 3. Predicted challenges, beside what was actually seen

Every "observed" entry below comes from Claude's walkthrough, planted mutations or Tharun's editor checks. None comes from a learner.

### Predicted learner challenges (`CHANGE-BRIEF.md` §6)

| # | Prediction | What was actually seen | Status |
|---|---|---|---|
| 1 | Unclamped or inverted curves | Planted m1 (unclamped) and m2 (inverted): each caught by one Ex1 assertion. m2 gets the brief's message, "clamp and normalize wind", although an inverted curve is already clamped; its problem is direction (raised with Tharun at Step 3). | Predicted: no learner made it |
| 2 | Weights too low, so retreat or advance always wins | The exercises never ask the learner to set the weights between actions; `action_scores()` is provided. Ex1 checks ordering, not magnitude, so a too-weak consideration would still pass. | Mostly designed out; untested on a learner |
| 3 | Mutating state, a wall clock instead of `dt`, unseeded randomness | Planted m3 (global `randf()`), m4 (`Time.get_ticks_msec()`) and m5 (overlay writes wind): each caught by one assertion. | Predicted: no learner made it |

### Predicted implementation failures (`CHANGE-BRIEF.md` §6)

| # | Prediction | What actually happened |
|---|---|---|
| 1 | Non-deterministic tie-break | Did not happen. But the first R5 run showed the mixed fight never ties (`FAIL R5 ... ties_broken > 0 (got 0)`), so a dedicated tie scenario was added. R5 is now 5/0. |
| 2 | The brain writes hp or position directly | Did not happen. B1 checks every tick: "no fighter hp/wind/position/state/facing changed during think". |
| 3 | A wall-clock cooldown across a pause | Did not happen in the game. R3's "second pop 168 +/- 1 unpaused ticks after the first, with the pause in between" passes. Planted m4 shows the teaching check catches it. |
| 4 | A missing `debug_ai` action or a broken toggle | Did not happen. B2: "the debug_ai input action exists". |

### What happened that the brief did not predict

Details for each are in `evidence/a9/step4/real-failures.md`, `follow-through.md` and `warnings-fix/SUMMARY.md`.

- The old brain's block flickered on every tick of a startup (pinned as it was).
- The `Logger` class name clashed with a native class; a `:=` type couldn't be inferred from a Dictionary.
- A test read a node after it was freed; a test hung after a KO.
- The performance monitor read 0.0000 headless.
- **The tutorial's challenge,** as first written, broke the Exercise 2 check, had no measurable target, and didn't say how to write its test (F1–F3).
- **Headless logs hide GDScript warnings.**
  - **Starter:** the editor showed 11 (10 from stub parameters and 1 integer division).
  - **Fixed:** labels overlapped, and opening a project left untracked `.uid` files.

## 4. Inspect-and-revise cycles

Use It asks for at least one, driven by an observation.

1. **The challenge,** from the fresh-clone walkthrough:
   - **Seen:** a `+0.04` bonus, added as the tutorial said, failed the Ex2 tie check (`FAIL EX2: expected both 'jab' and 'cutlass' ... got jab 301, cutlass 0`).
   - **Revised:** Tharun rewrote the challenge section.
   - **Rechecked:** the learner test fails at 399 changes and passes at 37 with +0.08 in the scorer path, and Ex1–Ex3 still pass (`26690ec`, `follow-through/challenge_v2_check.md`).
2. **The editor check,** Tharun's F6 run:
   - **Seen:** 11 Debugger warnings, overlapping labels, and leftover `.uid` and `project.godot` changes.
   - **Revised:** the fixes in `1561260`.
   - **Rechecked:** every check reran green; the warning scan finds only the 10 intended stub warnings (`warnings-fix/SUMMARY.md`).
3. **Holding the block,** from tests and probes during the swap:
   - **Revised:** on 2026-12-11 Tharun revised R2 ("Hold the block"), so Rivet holds Block through the foe's strike window (`CHANGE-BRIEF.md`, A9 revisions).
   - **Checked:** "R2 cutlass ... block held on all 9 startup ticks" and the cutlass hit blocked (`evidence/a9/step2/overlay_run2.log`); in play, Tharun saw the gold choice match Rivet holding Block (`human-check-overlay.md`).

## 5. Still open

Not report content, but relevant to what it can claim.

- **In-play check:** the handout's "In play (HUMAN CHECK)" asks for every scenario, several times. So far only `close_startup_threat` has been checked in play (`human-check-overlay.md`); the other three scenarios haven't been played by a person.
- **Tutorial line 32** could mention the empty editor view and the stub warnings (Tharun's text).
- **DEBUGGING.md's** "From the tryout" section still says "(To be added after the tryout.)".
