# A9 Step 3 plan: teach/starter and teach/solution

- **Proposed by:** Claude, 2026-12-11, after reading the handout's Step 3 and `CHANGE-BRIEF.md` §5. Nothing is built yet.
- **Contract:** the exercise plan in `CHANGE-BRIEF.md` §5: what each starter provides, what the learner writes, what each check asserts, and the three failure messages. This plan only adds what §5 leaves open.

## Decisions to approve

- **E1. Checks run through the real loop (reconciles the brief with the handout).**
  - The handout says each check "drives the scenario through the real loop with seeded randomness". It also lists "a test that calls the decision function directly" as a pitfall.
  - So no check calls `score_*`, `choose_action` or `format_debug_text` itself.
  - Each check loads a scenario scene and lets the physics loop run. The agent calls the learner's code every tick and publishes what it got: `last_scores`, `last_action`, and a per-tick action log. The check reads those and the world (hp, wind, position).
  - The brief's assertions and messages stay as written; only the route to the values changes.
- **E2. Two standalone projects with the same layout.** The starter is the solution with the learner's parts replaced by stubs that parse and run.
  - `project.godot`: Godot 4.7, Compatibility renderer, so it opens on more learner laptops. `debug_ai` on F2 is in the project's Input Map, where a learner can see it.
  - No `class_name`. Scripts `preload` each other, so a fresh clone runs without an editor import having built the class cache.
  - Greybox only: fighters are rectangles drawn in code, with no art and no audio.
  - Each project has its own `.gitignore` for `.godot/`.
- **E3. What the solution contains**, a small version of the game's brain with the same numbers (25, 7, 64, 170, 90, 230, 50, 2.8 s, 0.02, seed 4242):

  | File | What it is |
  |---|---|
  | `arena.tscn` / `arena.gd` | two greybox fighters, a floor, the physics loop; its exported start values make each scenario |
  | `fighter.gd` | hp, wind, facing, position, a small state (idle, walk, jab, block, rewind, pop), simple moves |
  | `agent.gd` | each tick: builds an `ArenaSnapshot`, gets scores, asks the selector, acts, publishes `last_scores`, `last_action` and an action log |
  | `arena_snapshot.gd` | the brief's fields: `wind`, `hp`, `foe_hp`, `gap`, `wall_margin`, `foe_attacking_soon` |
  | `utility_scorer.gd` | Ex1, five `score_*` methods |
  | `score_provider.gd` | Ex2, fixed score tables, so Ex2 does not depend on Ex1 |
  | `utility_selector.gd` | Ex2, `choose_action(scores, dt, rng)` |
  | `debug_overlay.gd` and `scripted_brain_snapshot.gd` | Ex3 |
  | `scenes/*.tscn` | one per scenario |

- **E4. Scenario scenes (one per scenario, as the handout asks).** Each instances `arena.tscn` with its own start values:
  - the game's four: `low_wind_retreat`, `close_startup_threat`, `long_range_pop`, `low_hp_finisher`;
  - for Ex1, the contrasts its ordering checks need: `high_wind_retreat` (wind 90) and `far_low_hp` (foe 5 hp at 200 px), plus `out_of_range` (wind 150, gap 999), which catches unclamped curves (your predicted challenge 1);
  - for Ex2: `ex2_finisher_table`, `ex2_pop_cooldown`, `ex2_tie`, which use `ScoreProvider` tables;
  - for Ex3: `ex3_debug`, using `ScriptedBrainSnapshot`.
  - A learner can open any of them and press F6.
- **E5. What the starter stubs.** Exactly the brief's list, nothing more:
  - `UtilityScorer`: the five `score_*` methods return 0.0.
  - `UtilitySelector.choose_action`: returns `"idle"` and leaves `pop_cd` as it is.
  - `DebugOverlay.format_debug_text`: returns `""`, and the toggle does nothing.
  - Every other file is identical in both projects; `git diff --no-index` will show exactly where they differ. The `tests/` folders are byte-identical (checked with `cmp`).
- **E6. Ex2 detail the brief leaves open.**
  - The agent, not the learner, sets `pop_cd = 2.8` when it carries out a pop.
  - The learner's selector decrements `pop_cd` by `dt` (clamped at 0) and never picks `"pop"` while `pop_cd > 0`.
  - The tie window uses `rng.randf()`, as the brief says.
- **E7. Assertions beyond the brief's examples.**
  - The ones I'd add per check are below. The brief's three failure messages are used word for word; the messages for the extra assertions are mine.
  - Because the messages teach, they are close to tutorial prose. Change any you like, and I'll record yours as yours.
- **E8. Output and exit.** One PASS/FAIL line per assertion, and exit 1 on any failure, as the handout says. That differs from the game tests, which exit with the failure count.
- **E9. The licence for teach/ is your call.** The handout asks for "a licence a learner can use". Common choices are MIT for the code and CC0 or CC BY 4.0 for the text. I'll add whichever you pick as `teach/LICENSE` in Step 3 or with the tutorial.

## The three checks

**`test_ex1_considerations.gd`** (LO1). It loads the Ex1 scenes, runs 3 ticks each, and reads `agent.last_scores`.

1. All five scores are in [0, 1] in every scene, including `out_of_range`. This passes on the 0.0 stubs, as the brief says.
2. Retreat at wind 10 (foe 80 hp) is greater than retreat at wind 90. This is the brief's message.
3. Finisher with the foe at 5 hp within 64 px is greater than finisher with the foe at 80 hp.
4. Finisher with the foe at 5 hp close is greater than with the foe at 5 hp at 200 px.
5. Block threat with a foe startup within 90 px is greater than with no startup.
6. Pop value at 300 px with wind 100 is greater than at 100 px.
7. Advance value at 200 px is greater than at 40 px.

**`test_ex2_selection.gd`** (LO2). Agents use `ScoreProvider` tables.

1. In `ex2_finisher_table` (jab 0.85, retreat 0.40), the agent jabs: its action log shows `jab` and the foe loses 7 hp. This is the brief's message.
2. In `ex2_pop_cooldown` (pop always 0.9), there is a first pop, then none for 168 ± 1 ticks, then a second. This uses `dt`.
3. In `ex2_tie` (jab 0.60, cutlass 0.61), two runs with seed 4242 give the same 300-tick action log, and at least one tie was broken.
4. An empty table gives `"idle"`.

**`test_ex3_debug_boundary.gd`** (LO3). It uses `ex3_debug` with a `ScriptedBrainSnapshot`.

1. The overlay is hidden and its text is empty before F2.
2. After F2 (`Input.parse_input_event`, over real ticks), the overlay is visible and its text contains the action and the scores. This is the brief's message.
3. After a second F2 it is hidden again.
4. The same 120 ticks with and without toggling end with identical wind, hp and position for both fighters.

## How I'll run and record it

- Every check, through the wrapper, on both projects:
  - `GODOT_PROJECT=teach/solution ./scripts/run-test.sh <check>.gd 60` must give all PASS, exit 0.
  - `GODOT_PROJECT=teach/starter ./scripts/run-test.sh <check>.gd 60` must FAIL on an assertion, exit 1, with no SCRIPT ERROR.
- Both logs for each check go in `evidence/a9/step3/`, with a `diff` of starter against solution and a `cmp` of the test folders.
- The game's tests are run again to show that nothing outside `teach/` changed.
- I won't edit `TUTORIAL.md` (it's yours, Step 4), and I won't commit without your OK.

## Results (2026-12-11, working tree, not committed)

- **Approved:** Tharun, 2026-12-11 ("Yes, build Step 3"). The licence (E9) is still open.
- **Built:** `teach/solution/` and `teach/starter/`.
  - In each: 9 scripts, `arena.tscn`, 12 scenario scenes, `project.godot` with the input map (F2 = `debug_ai`), and `.gitignore`.
  - In each `tests/`: `check.gd` (the shared harness) and the three checks.
- **Starter against solution:** `evidence/a9/step3-starter-vs-solution.diff`.
  - The only differences are the five `score_*` bodies and the curve helpers (`utility_scorer.gd`), the `choose_action` body and its helper (`utility_selector.gd`), the two Exercise 3 functions (`debug_overlay.gd`), and the project name.
  - The `tests/` folders are byte-identical (`cmp`).

### Runs (all `GODOT_PROJECT=teach/<p> ./scripts/run-test.sh <check>.gd 60`)

1. **Run 1:** the solution passed 7/0, 7/0 and 5/0. The starter failed every check on assertions, with exit 1 and no SCRIPT ERROR (`step3/run1_*.log`).
   - Two of Claude's assertions read badly on the starter:
     - "a second F2 hides the overlay" passed only because the overlay never showed;
     - "a different seed changes the tie choices" blamed the rng when no tie had been broken.
   - Both now depend on the step before them and say "cannot test ... yet" when it is missing.
2. **Final runs** (`step3/<project>_<check>.log`): 0 SCRIPT ERROR and 0 ERROR/WARNING lines in all six.

   | Check | Solution | Starter |
   |---|---|---|
   | `test_ex1_considerations` | 7 checks, 0 failed, exit 0 | 7 checks, 6 failed, exit 1 |
   | `test_ex2_selection` | 7 checks, 0 failed, exit 0 | 7 checks, 5 failed, exit 1 |
   | `test_ex3_debug_boundary` | 5 checks, 0 failed, exit 0 | 5 checks, 3 failed, exit 1 |

   - **Assertions that pass on the starter, by design:**
     - EX1 range: the brief says it passes on 0.0 stubs.
     - EX2 empty table gives "idle".
     - EX3 hidden before F2.
     - EX3 fight unchanged.

     They catch wrong answers, not empty stubs; see the mutations below.
   - **The brief's three failure messages** print word for word on the starter.
3. **Mutations:** the brief's predicted mistakes, each planted in a scratch copy of the solution (`step3/mutation_*.log`). Each one failed exactly one assertion, with exit 1 and no SCRIPT ERROR.

   | Mutation | Caught by |
   |---|---|
   | m1, unclamped `1 - wind/50` (challenge 1) | EX1 range: retreat_need -2.00 in `out_of_range` |
   | m2, inverted polarity `linear(wind)` (challenge 1) | EX1 retreat ordering: 0.20 vs 1.00 |
   | m3, global `randf()` (challenge 3, failure 1) | EX2 same seed: runs differed |
   | m4, wall-clock cooldown with `Time.get_ticks_msec()` (failure 3) | EX2 second pop: only one pop in 400 ticks, because headless runs faster than real time |
   | m5, overlay writes a fighter's wind (challenge 3, failure 2) | EX3 fight unchanged: wind 65.15 vs 85.15 |

4. **The game:** nothing outside `teach/` and `evidence/` changed. The 18 baseline runs are all exit 0 with 0 error lines.

### For Tharun

- **The brief's Ex1 message on an inverted curve (m2):** it says "clamp and normalize wind". An inverted curve is already clamped; the mistake is the direction, since low wind should give a high retreat score. Rewording it is your call; the check prints whatever the brief says.
- **The messages for the other assertions are Claude's (E7).** Change any of them, and they will be recorded as yours.
- **Still open:** the licence for `teach/` (E9).
