# A9 real failures: raw material for teach/DEBUGGING.md

- **Gathered by:** Claude, 2026-12-11, from the committed logs.
- **Source rule:** every entry below happened in a real run or review during A9. Each has the symptom, the exact output that showed it, the cause, the fix and the evidence.
- **Not yet available:**
  - FRICTIONAL.md has no A9 entries yet.
  - There has been no tryout yet. The handout lists both as sources, so add them when they exist.
- **Planted entries:** group D was planted on purpose to test the checks. In DEBUGGING.md it must be labelled as planted, not as something a learner did.
- **"Learner use"** is Claude's guess at which exercise an entry could help with. The choice is Tharun's.

## A. Failures while building the game's utility AI

### A1. A script class named `Logger` would not parse
- **Symptom:** the legacy pin test did not run at all.
- **Output:** `SCRIPT ERROR: Parse Error: Class "Logger" hides a native class.` (`evidence/a9/step2/legacy_pin_run0_parse_error.log`)
- **Cause:** Godot 4.7 has a native `Logger` class, and an inner class may not reuse a native class name.
- **Fix:** renamed it `TickLog` (`c7fd378`).
- **Learner use:** general GDScript. Choose class names that Godot does not already use.

### A2. `:=` cannot infer a type from a Dictionary value
- **Symptom:** the first run after the swap failed to load the brain, then cascaded into about 7 MB of errors.
- **Output:** `SCRIPT ERROR: Parse Error: Cannot infer the type of "still_live" variable because the value doesn't have a set type.`, followed by `Failed to compile depended scripts.` and `Nonexistent function 'new' in base 'GDScript'.` (`evidence/a9/step2/swap_run0_parse_error_head.log`)
- **Cause:** `var still_live := ... a.startup + a.active`, where `a` is a Dictionary, so the value has no static type.
- **Fix:** `var still_live: bool = ...` (`4b084b0`).
- **Learner use:** Ex1 and Ex2, whenever a score is read from a Dictionary. Give the variable an explicit type.
- **Lesson:** read the FIRST error. The later errors are consequences of it.

### A3. The old brain's block flickered on and off
- **Symptom:** the pin expected Rivet to block "every other startup", but the opposite jab landed.
- **Output:**
  - `FAIL  P2 the first jab is blocked` and `FAIL  P2 the second jab lands unblocked` (`evidence/a9/step2/legacy_pin_run1_p2_fails.log`).
  - The probe shows block `true false true false true` tick by tick during one jab startup (`evidence/a9/step2/probe_p2_block_flicker.txt`).
- **Cause:** `block_toggle` flipped on every tick that a startup was visible, not once per startup. Whether a hit was blocked depended on the toggle's value on the tick before the hit.
- **Fix:** pinned as it really was (Tharun's decision), then removed by the utility AI, which gives a steady block (`4b084b0`, re-pin `cb184e5`).
- **Learner use:** why a priority chain with hidden state is hard to reason about, which is the tutorial's motivation. Also: a state that changes every tick needs a per-tick log to see.

### A4. The tie-break never fired in a normal fight
- **Symptom:** the replay check passed, but the RNG had never been used, so the determinism test proved nothing about tie-breaking.
- **Output:** `FAIL  R5 the run reached the tie-break: ties_broken > 0 (got 0) -- otherwise R5 is untested` (`evidence/a9/step2/rules_new_brain_run1.log`)
- **Cause:** jab and cutlass tie only at about 45 wind on the cutlass slot. The fight's cutlass slots came at 70.45 and 87.15 wind (`evidence/a9/step2/probe_attack_winds.txt`).
- **Fix:** the curve was NOT retuned to pass the test. The tie got its own scenario, with wind held at 45: 4 ties, the same choices with the same seed, different choices with seed 1 (`4b084b0`).
- **Learner use:** Ex2. Ties are rare. Test the tie-break in a scenario built to tie, and count that it happened.

### A5. A test read a node after the scene was freed
- **Symptom:** the overlay check failed although the overlay worked.
- **Output:** `FAIL  B2 an AIDebugOverlay exists, hidden by default, shown after F2 (got false / true)`. The visibility values show it worked. (`evidence/a9/step2/overlay_run1_freed_node.log`)
- **Cause:** the test kept a reference to the node, then freed the scene before checking. A freed object reads as null.
- **Fix:** record a plain bool before freeing (`6b5d76b`).
- **Learner use:** Ex3, and writing their own test for the challenge. Copy values out before `queue_free()`.

### A6. A test hung until the timeout after a knockout
- **Symptom:** the legacy pin, run on the new brain, exited 124 (timeout). The P5 header is the last output, and P6 never ran.
- **Output:** the log ends at `P5 low wind vs a 5 hp Bolt in range (bolt 260, rivet 320, wind 20)  [changes after swap: jabs]` (`evidence/a9/step2/legacy_pin_new_brain.log`)
- **Cause:** the new brain KOs the 5 hp Bolt on tick 35. A KO stops the brain, and the test waited for 60 ticks with no frame cap.
- **Fix:** `run_ticks` gives up after n + 200 frames (`cb184e5`). The teach harness's `run_ticks` stops at a KO too.
- **Learner use:** the challenge's own test. Always cap a wait.

### A7. A performance monitor read 0.0000 in every case
- **Symptom:** "phys 0.0000 ± 0.0000" for every case, so the frame comparison read "the same".
- **Output:** `game_frozen  frame wall 0.0237 ms ... phys 0.0000 ± 0.0000` (`evidence/a9/cost/cost_ai_v1_run1.log`). A6's `cost_effects` log shows the same.
- **Cause:** headless, `Performance.TIME_PHYSICS_PROCESS` reads 0 in this setup.
- **Fix:** dropped that instrument, timed `think` directly, and reran (`289e007`).
- **Learner use:** pricing, if REPORT.md or the tutorial talks about cost. A zero is not a measurement.

## B. Failures in the teaching projects

### B1. Two checks gave a misleading result on the starter
- **Symptom:**
  - On the empty starter, "a second F2 hides the overlay" PASSED, only because the overlay never showed.
  - "a different seed changes the tie choices" blamed the rng when no tie had happened.
- **Output:** `PASS EX3: a second F2 hides the overlay again` and `FAIL EX2: expected a different seed (7) to change the tie choices, but they were identical — the tied pick must come from rng.randf()` (`evidence/a9/step3/run1_starter_test_ex3_debug_boundary.log`, `run1_starter_test_ex2_selection.log`)
- **Cause:** each assertion did not depend on the step before it.
- **Fix:** both now say "cannot test ... yet" and point back (`d9aba57`).
- **Learner use:** the challenge's test. A PASS on broken code tests nothing, which is the handout's own point.

### B2. The solution agent dithers at about wind 36
- **Symptom:** in `low_wind_retreat`, from tick 105 the agent flips between advance, retreat and rewind, often every tick. It never rewinds past about wind 37.
- **Output:** `tick 105 -> advance  wind 36.33 gap 170.0`, `tick 106 -> rewind ...`, `tick 108 -> advance ...`, `tick 111 -> retreat ...`, then `action changes in 900 ticks: 434` (`evidence/a9/step4/probe_jitter.log`)
- **Cause:** near gap 170 and wind 36, the advance, retreat and rewind scores are within a few hundredths of each other. Each flip interrupts the rewind, so the wind never rises past the crossing.
- **Fix:** none in the solution. It is the tutorial's challenge (hysteresis).
- **Learner use:** the challenge, and the reason utility AI needs commitment or hysteresis.

## C. Agent (Claude) mistakes caught during A9

| # | Mistake | Caught by | Fixed in |
|---|---|---|---|
| C1 | Three wrong `fighter.gd` line references in `design/a9/BRIEF-FACTS.md` | Claude, while verifying the Step 1 draft | `9482d37` |
| C2 | Jab damage cited as `fighter.gd:39`; it is `:42` | Claude's brief audit | Tharun's brief v1.3 |
| C3 | The plan claimed the old brain blocks while facing away. Wrong: it already needs facing (`rivet_brain.gd@ce488bd:40`). | Claude, while writing the pin | `evidence/a9/step2-plan.md`, "Corrections" |
| C4 | Claude's wording "the version before the swap (`ce488bd`)" led to "prior to `ce488bd`" in the tutorial draft | Claude, in the second review | Tharun's text, `bc1b850` |

**Learner use:** mostly none, because these are about documents, not the exercises. They are useful in REPORT.md or the film's "what the agent got wrong".

## D. Planted mistakes (deliberate, to test the checks; label them as planted)

Each was planted in a scratch copy of the solution. Each was caught by exactly one assertion (`evidence/a9/step3/mutation_*.log`, `d9aba57`).

| # | Planted mistake | Caught by (exact FAIL line) |
|---|---|---|
| D1 | Unclamped `1 - wind/50` | `FAIL EX1: considerations outside [0.0, 1.0]: ... retreat_need=-2.00 in out_of_range — clamp every score ...` |
| D2 | Inverted `linear(wind)` | `FAIL EX1: expected retreat score at wind=10 (foe_hp=80) to exceed wind=90, got 0.20 vs 1.00 — ...` |
| D3 | Global `randf()` | `FAIL EX2: expected the same choices from the same seed (4242) on two runs, but they differed — ...` |
| D4 | Wall-clock cooldown (`Time.get_ticks_msec()`) | `FAIL EX2: expected the second pop 168 +/- 1 ticks (2.8 s) after the first, got pops on ticks [0] — ...` |
| D5 | Overlay writes a fighter's wind | `FAIL EX3: toggling the overlay changed the fight: with [... 65.15 ...] vs without [... 85.15 ...] — ...` |

**Learner use:** high. These are the mistakes the brief predicts, with the exact message the learner would see. Until a tryout shows one, though, they are planted, not observed.
