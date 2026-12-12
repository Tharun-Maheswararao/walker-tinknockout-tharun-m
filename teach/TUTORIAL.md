# Teaching Utility AI for Rivet: From If/Else Chains to Scored Decisions

## Who This Tutorial Is For & Why Utility AI

This tutorial is for a Godot 4 programmer—or a CSYE 7270 student coming off the fighter state machine and animation work—who already knows basic GDScript and fixed-timestep physics loops, and wants to see how Utility AI works under the hood instead of writing another priority `if/else` chain.

Up to `ce488bd` (before the swap in `4b084b0`), Rivet's original brain used a priority `if/else` chain that worked when rules stayed separate: check low wind first, then an incoming close startup to block, then a pop-gun shot at long range, and otherwise walk in and swing. The trouble with priority chains shows up when two pressures compete—such as when Rivet's wind is low in the game (under `25`), yet a single `7.0`-damage jab could finish an opponent at `7.0` HP or less. Hardcoded `if/else` order locks in a rigid choice instead of weighing competing considerations.

Utility AI scores candidate actions from bounded considerations in `[0.0, 1.0]` so trade-offs can be compared directly. A response curve maps an input value—such as wind or distance—into a `[0.0, 1.0]` score, using either a direct (linear) ramp when higher values mean more urgency or an inverse ramp when lower values mean more urgency. In `action_scores()`, multiplying considerations together means "all of these must hold," while `(1.0 - x)` means "unless `x`." Because scores are continuous numbers, two actions can land right next to each other—within a small tie window (`0.02`)—which is why `utility_selector.gd` uses a seeded `RandomNumberGenerator` to break close ties reproducibly rather than relying on unseeded randomness.

```mermaid
flowchart LR
    A["ArenaSnapshot (arena_snapshot.gd)<br/>wind, hp, foe_hp, gap,<br/>wall_margin, foe_attacking_soon"] --> B["Considerations (utility_scorer.gd, Ex1)<br/>clamped to 0.0..1.0"]
    B --> C["Action Scores (utility_scorer.gd)<br/>action_scores() — provided"]
    C --> D["Pick Action (utility_selector.gd, Ex2)<br/>pop_cd, best score, seeded tie-break"]
    D --> E["Intent (agent.gd)"]
    D -. read-only .-> F["Debug Overlay (debug_overlay.gd, Ex3)"]
```

## Progression from Starter to Working AI

Before running any commands below, make sure `godot` is on your `PATH` and run every command from the repository root (`walker-tinknockout-tharun-m`), not from inside `teach/starter/` or `teach/solution/`.

`teach/starter/` and `teach/solution/` are standalone Godot projects built around greybox scenes in `teach/starter/scenes/`. Each project opens on its own without the rest of the game, and each exercise targets one piece of the flow so a stub in one place does not hide what the next exercise tests:

1. Starter (`teach/starter/`): All scripts parse and run, with `TODO` stubs in `utility_scorer.gd`, `utility_selector.gd`, and `debug_overlay.gd`. Running the starter checks fails on assertions with messages pointing to what each exercise needs.
2. Considerations (`utility_scorer.gd` — Exercise 1): Normalizes raw `ArenaSnapshot` fields into `[0.0, 1.0]` considerations (`action_scores()` is already provided in `utility_scorer.gd` to combine them into action utilities).
3. Selection (`utility_selector.gd` — Exercise 2): Counts down `pop_cd` with `dt`, excludes `"pop"` while `pop_cd > 0.0`, takes the top-scoring action, and uses the seeded `RandomNumberGenerator` when candidates sit within `0.02` of the best score.
4. Debug View (`debug_overlay.gd` — Exercise 3): Toggles on `debug_ai` (`F2`) and formats the chosen action, candidate scores, and `pop_cd` read-only without mutating fighter state, intent, or the brain.
5. Solution (`teach/solution/`): Shows the complete implementation across the same greybox scenes and checks.

To see a greybox scenario by hand, import `teach/starter/project.godot` in Godot's Project Manager, open a scene from `scenes/`, and press F6 to run the current scene.

## Exercise 1: Normalize Considerations (`utility_scorer.gd`)

### Learning Objective (LO1)

After the tutorial, the learner can convert raw combat state (`wind`, `hp`, `foe_hp`, `gap`, `wall_margin`, and incoming foe attack state) into bounded `[0.0, 1.0]` consideration scores and combine them into action utilities.

### What to Do

From the repository root, open `teach/starter/utility_scorer.gd` and implement the five `score_*` methods (`score_retreat_need`, `score_finisher_value`, `score_block_threat`, `score_pop_value`, and `score_advance_value`) from `ArenaSnapshot` (`wind`, `hp`, `foe_hp`, `gap`, `wall_margin`, `foe_attacking_soon`):

* Clamp every score to `[0.0, 1.0]`: Even on out-of-range inputs (like `wind 150` or `gap 999`), no consideration may go below `0.0` or above `1.0`.
* Watch the wind curve vs. the game's retreat rule: In the main game, Rivet starts backing off below `25` wind; in the teaching exercise's scoring curve, retreat need rises smoothly from `0.0` at `wind = 50` up to `1.0` as wind approaches `0` (while staying in `[0.0, 1.0]`).
* Support trade-offs and threats: Score finisher value high when the opponent is at `7.0` HP or less (one jab deals `7.0` damage) within close strike range (`<= 64.0` px) with wind available to swing, score block threat high when `foe_attacking_soon` is active nearby, and scale pop/advance values with range and wind. `action_scores()` is already provided in `utility_scorer.gd`.

### Run the Check

Run from the repository root with `godot` on your `PATH`. Starter fails on an assertion with a teaching message (see `evidence/a9/step3/starter_test_ex1_considerations.log`):

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_ex1_considerations.gd 60
```

Solution passes:

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_ex1_considerations.gd 60
```

## Exercise 2: Action Selection, Cooldowns & Seeded Tie-Break (`utility_selector.gd`)

### Learning Objective (LO2)

After the tutorial, the learner can implement action scoring that weighs competing considerations (such as low-wind retreat vs. finishing a `<= 7.0` HP foe with a jab), tracks cooldowns with `dt`, and uses a seeded `RandomNumberGenerator` for close score tie-breaks.

### What to Do

From the repository root, open `teach/starter/utility_selector.gd` and implement `choose_action(scores: Dictionary, dt: float, rng: RandomNumberGenerator) -> String`:

* Decrement `pop_cd` by `dt`: Subtract `dt` on every call (clamped at `0.0`), never using wall-clock time or frame counts, and skip `"pop"` as a candidate whenever `pop_cd > 0.0` (the agent sets `pop_cd = 2.8` when it fires).
* Ignore non-positive scores and handle empty candidates: Only consider actions with score `> 0.0`, returning `"idle"` if none qualify.
* Break close ties (`<= 0.02`) with the seeded `rng`: Find the highest score, gather all candidate actions within `TIE` (`0.02`) of that best score, and pick among them with `rng.randf()`—never global `randf()`—so runs with the same seed replay identically.

### Run the Check

Run from the repository root with `godot` on your `PATH`. Starter fails on an assertion with a teaching message (see `evidence/a9/step3/starter_test_ex2_selection.log`):

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_ex2_selection.gd 60
```

Solution passes:

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_ex2_selection.gd 60
```

## Exercise 3: Read-Only Debug Overlay & State Boundaries (`debug_overlay.gd`)

### Learning Objective (LO3)

After the tutorial, the learner can render live utility scores and the chosen action on a toggleable debug overlay without writing to `Fighter` state or `intent` outside `think(dt)`, keeping player controls and state authority intact.

### What to Do

From the repository root, open `teach/starter/debug_overlay.gd` and implement `_unhandled_input(event: InputEvent)` and `format_debug_text(snapshot) -> String` (`_ready()` already hides the overlay initially):

* Toggle on `debug_ai`: Flip `visible` when `event.is_action_pressed("debug_ai")` (`F2`).
* Format read-only snapshot data: Return a string showing the chosen action, all candidate scores, and `pop_cd` while keeping `format_debug_text()` and `_unhandled_input()` strictly read-only so toggling the overlay never alters fighters, intents, or brain state.

### Run the Check

Run from the repository root with `godot` on your `PATH`. Starter fails on an assertion with a teaching message (see `evidence/a9/step3/starter_test_ex3_debug_boundary.log`):

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_ex3_debug_boundary.gd 60
```

Solution passes:

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_ex3_debug_boundary.gd 60
```

## Challenge Beyond the Exercises: Prevent Score-Edge Jitter

Once your own starter implementation passes all three checks, try adding hysteresis (a persistence bonus for the action chosen on the previous tick) when candidate scores sit near a boundary where the agent switches back and forth rapidly—such as near `gap = 170.0` px or around `wind = 36` near `gap = 170.0` px.

* Where to put the bonus: Put it in `agent.gd` inside the `mode == "scorer"` branch where scores come from the scorer. Do not put it in `choose_action()` or after the `mode` branch—both of those break the Exercise 2 tie checks (and a `+0.04` bonus exceeds the `0.02` tie window).
* Measurable target: On a `900`-tick `low_wind_retreat` run, no bonus produces around `398` action changes, `+0.04` drops it to `88`, and `+0.08` reaches `37`. Aim for fewer than 40 action changes over `900` ticks. (A bonus alone does not guarantee recovering wind past `50`—if you want wind past `50`, add explicit commitment such as staying on rewind until wind reaches a chosen threshold.)
* How to write and run the test: Reuse `teach/starter/scenes/low_wind_retreat.tscn`, open it using `open()` from `tests/check.gd` like the existing tests, inspect the per-tick choices (`action`) from `agent.history`, and run it from the repository root with:

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh <your_test>.gd 60
```
