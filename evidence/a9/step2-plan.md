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

## Tharun's cutlass decision (2026-12-11)

- **Decision:** "Hold the block".
  - Once Rivet is in BLOCK against a startup he saw, he keeps blocking until that attack's active window ends (`state_t` < startup + active, `fighter.gd:42-43`).
  - The brief's `state_t` < 0.08 still decides when a block starts.
- **Still owed by Tharun:** a dated line under the brief's A9 revisions, in his words. CHANGE-BRIEF.md is his, so Claude has not edited it.
- **Test change (Claude):** `r2_cutlass_and_facing` now asserts what it used to only print:
  - block on all 9 cutlass startup ticks;
  - the cutlass hit is blocked.

## 2.3 The swap (2026-12-11, working tree, not committed)

- **Files:**
  - New `godot/ai/utility_curves.gd`: `linear`, `inverse`, `below`, `above`, `flag`.
  - Rewritten `godot/fighter/rivet_brain.gd`:
    - keeps `me`, `think(dt)` and `pop_cd`;
    - adds `scores`, `choice`, `ties_broken`, and `rng` seeded 4242, with `reseed()` for the 2.5 hookup;
    - writes only `me.intent` and its own fields.
- **Scores:** each is a product of 0/1 or 0..1 considerations, with a ceiling per action.

  | Action | Ceiling | Notes |
  |---|---|---|
  | retreat | 0.95 | |
  | rewind | 0.95 | |
  | block | 0.9 | |
  | pop | 0.6–0.9 | rises with wind |
  | advance | 0.5 | |
  | jab | 0.7, or 0.6 on the cutlass slot | 0.97 as a finisher |
  | cutlass | 0.3, or 0.3 + 0.5 × affordability on the cutlass slot | affordability is `linear(wind, 22, 60)` |

  - If no score reaches 0.1, the choice is "idle".
  - Only one near-tie exists by design: jab against cutlass on the cutlass slot, at about 45 wind.
- **Additions not in the plan:**
  - **"Free to act" consideration:** jab, cutlass and pop need Rivet in IDLE or WALK. The old brain could pick an attack while in BLOCK or HURT, where `fighter.gd` ignores it, and still restart its cooldown.
  - **Retreat suppression:** retreat and rewind drop to 0 while a finisher is on. This is how R1's "jab rather than retreating" holds during the 0.6 s start cooldown. Rivet stands his ground until the jab is ready.

### Runs (all `./scripts/run-test.sh ... 60`)

1. **Run 0: rule tests, parse error.** `Cannot infer the type of "still_live"`. A value read from the attack Dictionary has no static type. Fixed with `: bool`. Log head: `step2/swap_run0_parse_error_head.log`; the full log was 7 MB of cascade errors.
2. **Run 1: rule tests,** 33 checks, 3 failed (`step2/rules_new_brain_run1.log`).
   - B2 failed twice, which is expected: the overlay arrives in 2.5.
   - **"R5 ties_broken > 0" failed:** in the mixed fight the tie-break never fired.
   - A probe (`step2/probe_a9_attack_winds.gd`, output `probe_attack_winds.txt`) shows why. That fight's cutlass slots come at 70.45 and 87.15 wind, far from the tie at about 45.
   - Claude did not retune the curve to make this test pass. Instead, R5's tie got its own scenario, `r5_tie_break`: Rivet's wind is held at 45 close to Bolt.
   - The mixed fight now only prints its `ties_broken`.
3. **Run 2: rule tests,** 35 checks, 2 failed, both B2 (`step2/rules_new_brain_run2.log`).
   - R1 6/0, R2 10/0, R3 4/0, R4 4/0, R5 5/0, D1 2/0, B1 1/0.
   - Tie run, seed 4242: ties on ticks 125, 260, 395 and 530, chosen jab, jab, jab, cutlass, with jab 0.600 against cutlass 0.603.
   - The same seed again gave the same choices.
   - Seed 1 gave cutlass, jab, cutlass, jab. That is printed, not asserted.
4. **Run 3: rule tests,** identical to run 2 apart from leak lines and the RNG object id.
5. **Legacy pin on the new brain:** exit 124, a timeout (`step2/legacy_pin_new_brain.log`).
   - **P1, P3, P4:** pass, unchanged.
   - **P1w:** fails as predicted. Rivet rewinds at 488, not 496.
   - **P2:** 3 checks fail as predicted. The block is steady T T T T T, and the first jab is blocked. "Second jab blocked" still passes.
   - **P5:** hangs. The new brain jabs and KOs the 5 hp Bolt on tick 35, which is the predicted change. A KO stops the brain, and the pin's `run_ticks(60)` has no frame cap, so it waits until the wrapper's 120 s timeout.
   - **P6:** never ran. R2's facing-away check covers the same behaviour on the new brain and passes.
   - The fix belongs in the 2.4 re-pin.
6. **The 18 baseline runs:** all exit 0, 0 error lines, the same counts as `evidence/a9/baseline/SUMMARY.txt`. This includes `test_slice` 25/0, the muted/unmuted replay through the real brain. Summary: `step2/after_swap/SUMMARY.txt`; runner: `step2/run-after-swap.sh`.

## 2.4 Re-pin (2026-12-11, after the swap in `4b084b0`)

- **Changed:** in `godot/tests/test_rivet_legacy_pin.gd`, only the three pins the brief predicted would change.

  | Pin | Before the swap (`c7fd378`) | Re-pinned |
  |---|---|---|
  | P1w | Rewinds on the first tick that sees x ≥ 496 | Rewinds at x ≥ 488 (`WALL_MARGIN` 12, `rivet_brain.gd:25`). The "wall, not the gap" check is unchanged. |
  | P2 | Flicker T F T F T and F T F T F; the first jab lands | Block on all 5 startup ticks of both jabs; both jabs meet BLOCK and are blocked |
  | P5 | Retreats from tick 0; never jabs | Stands his ground on tick 0, jabs on tick 35, KOs Bolt. 2 checks became 3. |

- **Harness fix:** `run_ticks` now gives up after n + 200 physics frames. On `4b084b0` the old wait hung at P5 until the 120 s timeout, because a KO stops the brain.
- **Unchanged pins:** P1, P3, P4 and P6 keep their checks. Only their old-brain line citations now read `rivet_brain.gd@ce488bd:N`, which means the file before the swap.
- **Runs 1 and 2:** 27 checks, 0 failed, exit 0. The check and value lines are identical (`step2/repin_run1.log`, `repin_run2.log`).
- **Rule tests,** run again with the brain unchanged: 35 checks, 2 failed, both B2 (Step 2.5).

## 2.5 Debug view, hookup and scenarios (2026-12-11, working tree, not committed)

- **Files:**
  - `godot/game/controls.gd`: one new action, `debug_ai` on F2. Nothing else changed.
  - New `godot/ui/ai_debug_overlay.gd`: a CanvasLayer named `AIDebugOverlay`, layer 11 (above the HUD's 10), hidden by default.
    - It reads the real brain's `scores`, `choice`, `ties_broken`, `pop_cd`, `cooldown` and `retreating`, and only draws.
    - Each row shows the action, a bar and the score. The chosen action is gold, and actions within TIE of the best are marked "~".
  - New `godot/ai/scenarios.gd` (plan D2): `low_wind_retreat`, `close_startup_threat`, `long_range_pop`, `low_hp_finisher`. Each is a set of starting values; `apply(main, name, brain)` returns false for an unknown name.
  - `godot/game/main.gd`, +15 lines:
    - the overlay is created once, next to the brain;
    - F2 toggles it, next to F1's hitboxes;
    - `_reset_fighters()` calls `brain.reseed()`, then applies `-- --scenario=<name>` when one was given.
- **Change from the first scenario draft:** `long_range_pop` starts with `pop_cd` 0 and the fighters at the walls, 368 px apart. With the normal 1.5 s delay, Rivet walks in under 230 px before he could pop. Of the scenario values, `pop_cd` is the only one set on the brain rather than on a fighter.
- **Test changes (Claude):**
  - New group S1: one real-loop check per scenario, plus an unknown name being refused.
  - One fix to B2, described under run 1 below.

### Runs (all at 60)

1. **Rule tests:** 40 checks, 1 failed, B2 "an AIDebugOverlay exists ... (got false / true)" (`step2/overlay_run1_freed_node.log`).
   - This was a bug in the test, not the overlay. `mixed_run` kept the node and freed the scene before the check, and a freed node reads as null.
   - The visibility values show the overlay worked: hidden without F2, shown after F2.
   - Fixed by recording "found" as a bool before the scene is freed.
2. **Rule tests, runs 2 and 3:** 40 checks, 0 failed, exit 0, identical (`step2/overlay_run2.log`, `overlay_run3.log`).
   - R1 6/0, R2 10/0, R3 4/0, R4 4/0, R5 5/0, D1 2/0, B1 1/0, B2 3/0, S1 5/0.
   - No ERROR or WARNING lines apart from the leak counts at exit.
   - With F2 pressed on tick 1, the scripted fight ends exactly as without it.
3. **Legacy pin:** 27 checks, 0 failed (`step2/overlay_pin.log`).
4. **The 18 baseline runs:** all exit 0, 0 error lines, the baseline counts (`step2/after_overlay/SUMMARY.txt`).

### Not checked headless

- A headless run draws nothing (CLAUDE.md, Headless facts). Whether the overlay is placed well and readable has to be checked by opening the game.
- That is the brief's human check: F2 during play, e.g. `godot --path godot -- --scenario=close_startup_threat`.
- The title screen's key list (ui/hud.gd) does not mention F2. `hud.gd` is not among the brief's allowed files.

## 2.6 Price (2026-12-11, working tree, not committed)

- New `godot/tests/cost_ai.gd`. It uses the A6 method plus a Timed wrapper around `think` alone, with a do-nothing brain as the instrument's control.
- **Result:** 0.0054 ms per agent per frame, the mean of 3 fresh processes (0.0054, 0.0053, 0.0055). The highest single think was 0.011 ms.
  - That is within the brief's prediction of under 0.10 ms.
  - The frame-level difference against a frozen Rivet is within the spread.
- The first version also read `TIME_PHYSICS_PROCESS`, which is 0.0000 headless, as in A6. It was dropped, and the three runs were repeated.
- Details: `evidence/a9/cost/SUMMARY.md`.
