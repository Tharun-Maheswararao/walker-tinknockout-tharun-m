# A9 Step 2 plan: utility AI for Rivet

- **Proposed by:** Claude, after inspection only, 2026-12-10.
- **Approved by:** Tharun, 2026-12-10 ("Yes, all as recommended"), covering D1–D6 and sub-step 2.1.
- **Contract:** `CHANGE-BRIEF.md` v1.3 (`76d21f6`).

## Decisions (approved as recommended)

- **D1. Score exposure.** After each `think`, the brain keeps:
  - `scores`: a map from each action to a value in 0..1;
  - `choice`: the action it picked;
  - `ties_broken`: a counter.

  The overlay and the tests only read these fields. Rule tests assert mainly on `intent` and `state`.
- **D2. Named scenarios.** They live in `godot/ai/scenarios.gd`: starting values for positions, wind and hp, applied during INTRO.
  - Tests apply them directly.
  - The game loads one with `-- --scenario=<name>`.
- **D3. Seed.** The seed is 4242 (base 4242 + index 0). It is set when the brain is created and again in `_reset_fighters()`.
- **D4. `retreat_wall_x`.** This is the arena edge behind Rivet: 132 if Bolt is to his right, 500 if Bolt is to his left (`main.gd:13`).
- **D5. R4 cadence.** Attacks stay 0.75 s apart, in the order jab, jab, cutlass, as in the old brain.
- **D6. Retreat commitment.** Once Rivet starts retreating, he keeps retreating or rewinding until his wind reaches 90.
  - Retreat also beats block at low wind, as in the old brain.

## Sub-steps

Each sub-step is approved separately and committed separately.

1. **2.1 Legacy pin.** `godot/tests/test_rivet_legacy_pin.gd` runs against the old brain.
2. **2.2 Rule tests.** `godot/tests/test_a9_utility_rules.gd` is written before the swap and run against the old brain.
3. **2.3 The swap.** Add `godot/ai/utility_curves.gd` and rewrite `godot/fighter/rivet_brain.gd`.
4. **2.4 Re-pin.** Change only the legacy-pin expectations that the brief predicts will change.
5. **2.5 Debug view.** Add the overlay, `debug_ai` on F2 in `controls.gd`, and the `main.gd` hookup.
6. **2.6 Price.** Add `godot/tests/cost_ai.gd`.

## Corrections found while doing 2.1

- **P6, facing away.** The plan said the old brain still sets block when facing away. That was wrong: `rivet_brain.gd:40` already requires `me.facing == toward`. P6 is therefore not expected to change after the swap.
- **P2, "every other startup".** This was wrong too.
  - The old brain flips `block_toggle` on **every tick** that it sees a startup (`rivet_brain.gd:37-39`). That is 5 ticks for a jab, because `state_t` < 0.08.
  - So during a startup, block switches on and off each tick: T, F, T, F, T.
  - Whether a jab is blocked depends on the toggle's value on the tick before the hit (Bolt steps first, `main.gd:181`).
  - Measured: the first jab landed **unblocked** although block was chosen on tick 3. The second jab was **blocked** although block was not chosen on tick 33.
  - Evidence: `evidence/a9/step2/probe_p2_block_flicker.txt` and `evidence/a9/step2/legacy_pin_run1_p2_fails.log`.
  - `GDD.md:178` ("block every other jab or cutlass startup he sees") and the brief's phrase "alternating block skip" describe the intent, not what the code does.

## The P2 pin

- **Tharun's decision (2026-12-10):** pin the flicker ("Yes, pin the flicker").
  - P2 now records the T F T F T and F T F T F block patterns.
  - It also records which jab lands. The first jab lands unblocked, because Rivet is out of BLOCK on the tick before the hit. The second jab is blocked, because Rivet is in BLOCK on that tick.
- **Run 2:** 26 checks, 0 failed (`evidence/a9/step2/legacy_pin_run2_pass.log`).
- **Run 3:** exit 0, with every check line identical to run 2. Only the engine's leak counts at exit differ.

## 2.2 Rule tests on the old brain (2026-12-10)

- **Run:** `test_a9_utility_rules.gd` at 60 fps gave 31 checks, 12 failed, exit 12, and no SCRIPT ERROR (`evidence/a9/step2/rules_old_brain.log`).
- **Failures:** every failure is an assertion that was predicted before the run.

  | Group | Result | Failed checks |
  |---|---|---|
  | R1 | 3 of 6 failed | wall margin: rewinds at x 497.5, not 488; finisher: retreats on tick 0, Bolt survives at 5 hp |
  | R2 | 3 of 8 failed | block flickers T F T F T and F T F T F; the first jab lands |
  | R5 | 2 of 3 failed | no RNG seeded 4242; no `ties_broken` |
  | D1 | 2 of 2 failed | no scores |
  | B2 | 2 of 3 failed | no `debug_ai`; no overlay. The overlay arrives in Step 2.5. |

- **Passes:** R1 retreat and rewind; R3 pops on ticks 90 and 259, across a 90-frame pause; R4; R5 replay identical on 600 ticks; B1 0 violations.
- **Vacuous on the old brain:** "B2 the fight ends identically with the overlay on" passes trivially, because F2 does nothing yet. It only means something once the overlay exists. The check before it guards that.
- **Open question for Tharun, the cutlass.** The brief covers only the first 5 of the cutlass's 9 startup ticks (`state_t` < 0.08). On the old brain, the cutlass hit on tick 11 landed unblocked.
  - If the new brain stops blocking after those 5 ticks, the cutlass will still land.
  - Holding the block until the attack's active window ends would need a brief revision.
