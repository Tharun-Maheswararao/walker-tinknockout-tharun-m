# A9 Change Brief: Utility AI for Rivet

- **Version:** 1.3 (jab damage line reference corrected to `fighter.gd:42`; round carry-over tightened)
- **Date:** 2026-12-10
- **Authorship & Drafting Record:**
  - Technique choice (utility AI replacing priority if/else in `rivet_brain.gd`), learner profile, learning objectives, observable rules, boundaries, evidence split, CPU budget, exercise plan, and predicted learner/implementation failures decided by Tharun.
  - Revised by Tharun after Claude's audits against `design/a9/BRIEF-FACTS.md` (at `ed3c096`, tag `a8`), `godot/fighter/rivet_brain.gd`, `godot/fighter/fighter.gd`, `godot/game/main.gd`, and `godot/game/controls.gd`.
  - Design choices made for A9:
    - **Randomness:** Seeded `RandomNumberGenerator` tie-break (`rng.seed` initialized deterministically per brain instance from a fixed base seed + instance index) when top candidate actions tie within `0.02` score delta. This revises `GDD.md`'s "no randomness" opponent rule (`GDD.md:526, 551, 583`) for close tie-breaks while preserving identical replay per fresh `main.tscn` / fixed seed; we record the rule change in this brief and keep `GDD.md` untouched in this change.
    - **Pre-swap pin & post-swap re-pin:** Before replacing `rivet_brain.gd`, we add a pin test (`test_rivet_legacy_pin.gd`) recording current Rivet behaviour in its own commit; after swapping in Utility AI in a separate commit, we run the pin test and re-pin expected differences (including low-HP finisher trade-offs and close-range block facing/cadence) in a dedicated re-pin commit.
    - **Agent count & scenarios:** `1` utility AI agent (`Rivet`) in `main.tscn` (cost measured at `1` agent at 60 fps). We use distinct combat situations within `main.tscn` plus named deterministic scenario setups (e.g., `low_wind_retreat`, `close_startup_threat`, `long_range_pop`, `low_hp_finisher`) loadable by tests and the film, alongside standalone greybox scenes in `teach/starter/` and `teach/solution/`.
    - **Round state & reset:** In `main._reset_fighters()` (`main.gd:116-117`), `brain.pop_cd` is reset to `1.5` on every rematch while combo counters carry over across rounds; we re-seed `rng` deterministically in `_reset_fighters()` as part of the minimal `main.gd` hookup.

---

## 1. The technique

- **What it is:** A **Utility AI** decision controller for Rivet (`godot/fighter/rivet_brain.gd`), scoring candidate actions (`Retreat`, `Rewind`, `Block`, `Pop`, `Advance`, `Jab`, `Cutlass`) on `[0.0, 1.0]` from normalized considerations (own wind, own HP, opponent HP, horizontal gap, opponent `state` and `state_t`, facing alignment, arena wall margin, and cooldowns) and selecting the highest-scoring action (using a seeded `RandomNumberGenerator` tie-break when top scores are within `0.02`).
- **Why it is worth teaching:** Priority `if/else` chains force rigid branch orders—such as always retreating whenever `wind < 25` even when a single `7.0`-damage jab (`fighter.gd:42`) can finish a `<= 7.0` HP opponent, or skipping blocks every second startup regardless of threat. Utility AI makes competing pressures explicit so considerations (like wind conservation vs. finishing a `<= 7.0` HP foe) can weigh against each other cleanly.
- **Where it does real work & what it replaces:** Replaces the 59-line priority `if/else` controller in `godot/fighter/rivet_brain.gd` (`rivet_brain.gd:2-57`). It plugs into the existing brain seam (`me: Fighter`, `think(dt)` writing `me.intent`, plus `pop_cd` read/set by `main.gd:116-117`) called once per physics tick in `FIGHT` when unpaused (`main.gd:155`), after `_read_player()` and before `_simulate(dt)`.

---

## 2. The learner

- **Who they are:** A Godot 4 programmer or Northeastern CSYE 7270 student who has completed earlier gameplay/state/animation work (such as A7's fighter state machine and rig/animation setup) and is comfortable with GDScript classes, dictionaries, and fixed-timestep loops.
- **What they already know:** How `Fighter` advances on physics ticks (`state`, `state_t`, `wind`, `hp`, `position`, `facing`, `arena_min`, `arena_max`), how `intent` (`move`, `jab`, `cutlass`, `pop`, `block`, `rewind`) drives actions, and how to run headless Godot test scripts via `./scripts/run-test.sh`.
- **What they don't know:** How to turn raw combat numbers into normalized `[0.0, 1.0]` considerations, how competing considerations trade off instead of hardcoding `if/else` order, how to build a read-only toggleable debug overlay, and how to write headless tests that assert observable behaviour through the real simulation loop rather than calling decision helpers directly.

---

## 3. Learning objectives

1. **LO1 — Consideration normalization & scoring:** After the tutorial, the learner can convert raw combat state (`wind`, `hp`, `foe_hp`, `gap`, `wall_margin`, and incoming foe attack state) into bounded `[0.0, 1.0]` consideration scores and combine them into action utilities. *(Mapped to **Exercise 1**, checked by `test_ex1_considerations.gd`.)*
2. **LO2 — Context-sensitive selection, trade-offs & seeded tie-breaking:** After the tutorial, the learner can implement action scoring that weighs competing considerations (such as low-wind retreat vs. finishing a `<= 7.0` HP foe with a jab), tracks cooldowns with `dt`, and uses a seeded `RandomNumberGenerator` for close score tie-breaks. *(Mapped to **Exercise 2**, checked by `test_ex2_selection.gd`.)*
3. **LO3 — Read-only debug visualization & boundary safety:** After the tutorial, the learner can render live utility scores and the chosen action on a toggleable debug overlay without writing to `Fighter` state or `intent` outside `think(dt)`, keeping player controls and state authority intact. *(Mapped to **Exercise 3**, checked by `test_ex3_debug_boundary.gd`.)*

---

## 4. Implementation specification

### Pre-swap pin and post-swap re-pin workflow
1. **Pin first (separate commit before brain swap):** Add `godot/tests/test_rivet_legacy_pin.gd` against the existing `rivet_brain.gd` to record current Rivet behaviour across scenarios and commit it before changing `rivet_brain.gd`.
2. **Swap implementation (separate commit):** Replace `rivet_brain.gd` logic with Utility AI and add the toggleable debug overlay (`F2` / `debug_ai` in `controls.gd`).
3. **Re-pin differences (separate commit after swap):** Run `test_rivet_legacy_pin.gd` against the new Utility AI and update expected assertions in a dedicated re-pin commit where Utility AI intentionally changes behaviour—specifically:
   - **Low-HP finisher vs. low-wind retreat:** When `wind < 25.0` (with `wind > 0`, since `fighter.gd:207` checks `wind > 0` rather than a 12-wind gate) and the opponent has `foe_hp <= 7.0` within close strike range (`gap <= 64 px`), a `7.0`-damage jab (`fighter.gd:42`) can outscore `Retreat` instead of always retreating.
   - **Close-range block cadence & facing:** Because `Fighter` only blocks hits when facing the attacker (`fighter.gd:265`, `blocked := state == S.BLOCK and int(from) == facing`) and only turns when moving (`fighter.gd:215`), Utility AI requires Rivet to already face the opponent (`me.facing == toward_foe`) to block and drops the old alternating block skip, which may reduce free close jabs for the player.

### Observable rules (observable event -> observable result)
Because `main.gd:155` calls `brain.think(dt)` before `_simulate(dt)` (`main.gd:180-182`, stepping Bolt then Rivet), a condition becoming true on tick `N` is first observed by `brain.think(dt)` on tick `N + 1`.
- **R1 — Low-wind retreat vs. low-HP finisher trade-off:** On the first physics tick after Rivet's `wind` falls below `25.0` while `opponent.hp > 7.0` and Rivet is not at its retreat wall (`abs(me.position.x - retreat_wall_x) > 12.0`), Rivet sets `intent.move` away from the opponent (and once retreated to `gap >= 170 px` or against the back wall with `wind < 90.0` and no incoming close attack, sets `intent.rewind = true`). Conversely, when `wind < 25.0` with `wind > 0`, `opponent.hp <= 7.0`, and `gap <= 64 px`, Rivet sets `intent.jab = true` to finish the low-HP foe rather than retreating.
- **R2 — Incoming startup block:** On the first physics tick after the opponent enters `JAB` or `CUTLASS` with `state_t < 0.08` within `90 px` horizontal distance while Rivet already faces the opponent (`me.facing == toward_foe`), Rivet sets `intent.block = true` (covering all 5 startup ticks of a jab and the first 5 of 9 startup ticks of a cutlass).
- **R3 — Long-range pop & cooldown:** On the first physics tick when horizontal `gap > 230 px`, `me.wind > 50.0`, `pop_cd <= 0.0` (after `main.gd:116-117` initializes `brain.pop_cd = 1.5` at round start), and Rivet faces the opponent (`me.facing == toward_foe`), Rivet sets `intent.pop = true` and sets `pop_cd = 2.8`, after which `intent.pop` remains `false` while `pop_cd > 0.0` decrements by `dt`.
- **R4 — Advance & close-range strike:** On the first physics tick when `me.wind >= 25.0` (or `opponent.hp <= 7.0` in close range), if `gap > 64 px` (outside the `Pop` trigger), Rivet sets `intent.move` toward the opponent; if `gap <= 64 px` and attack cooldown is ready, Rivet sets `intent.jab = true` or `intent.cutlass = true` according to attack cost and combo cadence.
- **R5 — Deterministic seeded tie-break:** When two candidate actions score within `0.02` of each other, the brain breaks the tie using its seeded `RandomNumberGenerator`; running the same scenario twice with the same seed (e.g., `seed = 4242`) produces identical `intent` outputs on every tick.

### Boundaries (what must NOT change)
- Player movement, collision/body separation (`main.gd:184-190`), arena bounds (`arena_min` / `arena_max`), and existing keybindings in `godot/game/controls.gd` stay unchanged (we add only one new toggle action, `debug_ai` bound to `F2`, in `controls.gd`).
- Game-state authority from A7 (`Fighter.step`, `state_t`, `wind`, `hp`, `AnimationPlayer` manual sync, and existing A5/A6/A7 visual effects and tests) stays unchanged.
- **Allowed files to edit or add in the game change:**
  - `godot/fighter/rivet_brain.gd` (keeps `me: Fighter`, `think(dt)`, and `pop_cd`)
  - Any new utility scoring/curve helper scripts under `godot/fighter/` or `godot/ai/`
  - A toggleable read-only debug overlay scene/script (e.g., `godot/ui/ai_debug_overlay.gd` / `.tscn`) and hookup in `godot/game/main.gd` (for toggling the overlay, re-seeding `rng` in `_reset_fighters()`, and optional named scenario setups)
  - `godot/game/controls.gd` (one new action: `debug_ai` on `F2`)
  - New tests under `godot/tests/` (and the pre-swap pin / post-swap re-pin commits).

### Evidence split
- **R1–R4 (Decision rules & cooldowns):** Headless real-loop tests stepping `main.tscn` via `Input.parse_input_event` with pinned `dt = 1.0/60.0`, asserting `intent` and `Fighter.state` on the tick after trigger conditions occur, plus visual observation in play.
- **R5 (Deterministic seeded tie-break & `test_slice.gd`):** Headless real-loop test replaying identical scenarios with `seed = 4242` and running `test_slice.gd` (`scripted_fight` / mute check).
- **Debug overlay & combat feel (Human check):** Opening `main.tscn` in Godot, toggling `F2` (`debug_ai`) during play across scenarios to verify displayed scores/chosen action match Rivet's behaviour without mutating simulation state, and checking close-jab block feel.

### Budget
- **Target frame rate:** `60 fps` (`16.67 ms` total frame budget).
- **Agent count:** `1` utility AI agent (`Rivet`) in `main.tscn`.
- **Budget target (predicted prior to measurement):** `< 0.10 ms` per agent per frame at `1` agent at `60 fps`, measured via the A6 cost method (empty-scene baseline, `60` warm-up frames, `300` timed frames, `3` fresh processes at `--fixed-fps 60`, debug overlay off during timing).

---

## 5. Exercise plan

Exercises in `teach/starter/` and `teach/solution/` are explicitly ordered (`Exercise 1 -> Exercise 2 -> Exercise 3`) and checked independently so earlier stubs do not cause confusing failures in later exercises. Each check is run via:
`GODOT_PROJECT=teach/starter ./scripts/run-test.sh <check>.gd 60`
`GODOT_PROJECT=teach/solution ./scripts/run-test.sh <check>.gd 60`

### Exercise 1: Normalize combat considerations (`test_ex1_considerations.gd`) — maps to LO1
- **Starter provides:** Standalone greybox scene, `ArenaSnapshot` (`wind`, `hp`, `foe_hp`, `gap`, `wall_margin`, `foe_attacking_soon`), and `UtilityScorer` with `TODO` stubs returning `0.0` for `score_retreat_need`, `score_finisher_value`, `score_block_threat`, `score_pop_value`, and `score_advance_value`.
- **Learner writes:** Normalization and scoring methods returning values in `[0.0, 1.0]`.
- **Check asserts:** Evaluates scenarios across low/high wind, low/high opponent HP, close/far gap, and incoming threat; asserts `0.0 <= score <= 1.0` (which passes on the `0.0` stub) and ordering assertions such as `retreat_score` at `wind=10` (`foe_hp=80`) exceeding `retreat_score` at `wind=90`, and `finisher_score` rising when `foe_hp <= 7.0` at close range.
- **Failure message on starter:** `FAIL EX1: expected retreat score at wind=10 (foe_hp=80) to exceed wind=90, got 0.00 vs 0.00 — clamp and normalize wind into [0.0, 1.0] in UtilityScorer.score_retreat_need().`

### Exercise 2: Select actions with trade-offs, cooldowns & seeded tie-break (`test_ex2_selection.gd`) — maps to LO2
- **Starter provides:** A standalone `ScoreProvider` that supplies fixed test score tables for each scenario (so Exercise 2 does not depend on Exercise 1's stubs), a `RandomNumberGenerator` seeded at construction, and a `UtilitySelector` stub returning `"idle"` with `pop_cd` un-decremented.
- **Learner writes:** `choose_action(scores, dt, rng)` that decrements `pop_cd` using `dt` (clamped at `0.0`), applies the `0.02` near-tie window using `rng.randf()`, and picks the winning action (or `"idle"` if candidates are empty).
- **Check asserts:** Runs scenarios covering low-HP finisher (`<= 7.0` HP) vs. retreat scores, active `pop_cd` blocking `"pop"`, and identical `rng` seeds producing identical tie-break choices across runs.
- **Failure message on starter:** `FAIL EX2: expected 'jab' finisher when jab score is 0.85 and retreat score is 0.40, got 'idle' — implement highest-score selection in UtilitySelector.choose_action() (Exercise 2).`

### Exercise 3: Toggleable read-only debug overlay & boundary check (`test_ex3_debug_boundary.gd`) — maps to LO3
- **Starter provides:** A `ScriptedBrainSnapshot` (last chosen action, candidate scores, and `pop_cd`), a `DebugOverlay` node bound to a toggle action, and `format_debug_text(snapshot)` stubbed to return `""`; the test harness snapshots `wind`, `hp`, and `position` before and after toggling.
- **Learner writes:** `format_debug_text(snapshot)` and overlay visibility toggle logic that reads `snapshot` without writing to `Fighter` state or `intent`.
- **Check asserts:** Toggles the debug action on/off over real-loop ticks, asserts non-empty formatted output containing the active action and scores when toggled on (empty/hidden when off), and asserts `wind`, `hp`, and `position` are unchanged by toggling.
- **Failure message on starter:** `FAIL EX3: debug text stayed empty after toggling debug view on — implement read-only formatting in DebugOverlay.format_debug_text() (Exercise 3).`

---

## 6. Predictions

### Predicted learner challenges
1. **Unclamped or inverted consideration curves:** Learners often divide raw values (like `wind / 100.0` or `gap / 230.0`) without clamping to `[0.0, 1.0]` or invert polarity (making high wind boost retreat), producing scores outside `[0.0, 1.0]` or backwards behaviour. *(Compared against tryout and fresh-clone notes in `teach/REPORT.md`.)*
2. **Competing consideration weights (e.g., low-HP finisher `<= 7.0` HP vs. retreat, or Pop vs. Advance):** Learners may leave finisher or threat weights too low so retreat or advance always wins regardless of opponent HP or incoming startup.
3. **Accidentally mutating simulation state or using non-dt / unseeded randomness:** Learners may update a timer with wall/frame count or `Time.get_ticks_msec()` instead of `dt`, mutate fighter state inside a debug helper, or forget to seed `RandomNumberGenerator`.

### Predicted implementation failure cases & catching checks
1. **Non-deterministic tie-break or unseeded RNG:** Using unseeded `randf()` or failing to seed `RandomNumberGenerator` per brain/scenario breaks deterministic replay -> **Caught by:** `test_slice.gd` (`scripted_fight`) and a seeded replay test running the same scenario twice with `seed = 4242` and asserting identical `intent` sequences.
2. **Brain directly mutating `hp` or `position` outside `intent`:** If `think(dt)` writes `me.hp` or `me.position` directly instead of `me.intent` -> **Caught by:** A real-loop test using a spy/wrapper brain installed on `main.brain` that snapshots `me.hp` and `me.position` immediately before and after `think(dt)` and fails if either changes inside `think(dt)`.
3. **Cooldown using wall/real clock (`Time.get_ticks_msec()`) instead of `dt` across a pause:** Because `main.gd` does not call `think(dt)` while paused, reading `pop_cd` during a pause looks unchanged, but a wall-clock timer drifts across a pause or faster-than-realtime headless run -> **Caught by:** A real-loop test triggering a first pop, pausing `main.paused = true` mid-cooldown, resuming, and counting unpaused physics ticks until the second pop, asserting `168 ± 1` unpaused ticks (`2.8 s` at 60 Hz).
4. **Missing `debug_ai` input action or broken toggle:** Forgetting to register `debug_ai` in `godot/game/controls.gd` or failing to toggle overlay visibility -> **Caught by:** A headless check verifying `InputMap.has_action("debug_ai")` and toggling the action via `Input.parse_input_event`.

---

## 7. Short answers

1. **Is your technique built into Godot? If it is, what will your tutorial show of what it does underneath?**
   Godot `4.7.2` has no built-in Utility AI node (`AStarGrid2D` and `NavigationAgent2D/3D` exist for navigation, and `RandomNumberGenerator` exists for seeded randomness). Because Utility AI is built from scratch in GDScript, the tutorial shows how normalized considerations, response curves, competing-score trade-offs, and seeded tie-breaking work underneath rather than wrapping a built-in AI node.
2. **On which clock does your AI decide (every physics tick, every rendered frame, or on a timer), and what does that cost at your agent count?**
   Rivet's brain decides once per **physics tick** (`60` ticks per game second in `main.gd:155` during `FIGHT` when unpaused, regardless of whether `--fixed-fps` is `60` or `30`, where 30 fps steps two physics ticks per frame). For `1` agent at `60 fps`, our budget target is `< 0.10 ms` per agent per frame (a prediction until measured with the A6 cost script).
3. **What makes your AI's behaviour deterministic enough to test: seeded `RandomNumberGenerator` instances, a pinned frame rate, fixed spawn positions?**
   All three together: pinned physics step / `--fixed-fps 60`, fixed fighter spawn positions and initial states, `Input.parse_input_event` for player inputs, and a `RandomNumberGenerator` instance initialized with a known seed (`seed = 4242`) rather than unseeded global `randf()`.
4. **Which of your learning objectives can a headless check verify, and which can only a real learner show?**
   Headless checks can verify **LO1** (score ranges and monotonic ordering), **LO2** (action selection, `dt` cooldowns, and seeded determinism), and **LO3** (toggleable output formatting and read-only boundary safety). Only a **real learner** (in the tryout and fresh-clone walkthrough) can show whether the tutorial's explanations, progression, and failure messages actually help someone solve the exercises without confusion.

## A9 revisions

- 2026-12-11: Updated R2 so entering Block still starts during incoming startup within close range while facing the foe, and once Rivet is blocking, it keeps holding Block through the opponent's active strike window instead of dropping out after the initial startup cutoff.
