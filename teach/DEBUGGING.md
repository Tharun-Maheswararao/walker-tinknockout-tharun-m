# Debugging utility AI

A learner guide to real failures that happened while building, testing, and checking Rivet's utility AI in Godot 4.7.2, gathered from committed test/probe logs, implementation commits, and deliberate check-verification runs (including entries from building and testing the game itself as well as the teaching exercises).

## Exercise 1: considerations

### Unclamped consideration scores outside `[0.0, 1.0]` (planted to test the check; not yet seen in a learner)

* Symptom: A consideration method returns a value below `0.0` or above `1.0` when fed extreme or out-of-range snapshot values such as `wind 150` or `gap 999`.
* Output:

```
FAIL EX1: considerations outside [0.0, 1.0]: retreat_need=-0.80 in high_wind_retreat, retreat_need=-1.00 in close_startup_threat, retreat_need=-1.00 in long_range_pop, retreat_need=-2.00 in out_of_range — clamp every score (clampf(x, 0.0, 1.0)) so even silly inputs stay in range
```

* Fix: Clamp every consideration score to `[0.0, 1.0]` using `clampf(value, 0.0, 1.0)` so no score leaves bounds on any input.

### Inverted wind slope in retreat need (planted to test the check; not yet seen in a learner)

* Symptom: `score_retreat_need` increases with higher wind instead of rising when wind is low, causing low-wind urgency to score below high-wind urgency.
* Output:

```
FAIL EX1: expected retreat score at wind=10 (foe_hp=80) to exceed wind=90, got 0.20 vs 1.00 — clamp and normalize wind into [0.0, 1.0] in UtilityScorer.score_retreat_need().
```

* Fix: Invert and normalize the wind curve so lower wind produces a higher retreat-need score in `[0.0, 1.0]`.

### `:=` type inference failing on a `Dictionary` value

* Symptom: Loading the script fails with a parse error that cascades into a large wave of downstream compilation and instantiation errors.
* Output:

```
SCRIPT ERROR: Parse Error: Cannot infer the type of "still_live" variable because the value doesn't have a set type.
```

followed by `Failed to compile depended scripts.` and `Nonexistent function 'new' in base 'GDScript'.`.
* Fix: Give the variable an explicit static type annotation (`var still_live: bool = ...`) rather than `:=` when reading from an untyped `Dictionary` entry, and always fix the first reported error before chasing later ones.

## Exercise 2: selection, cooldowns, tie-break

### Calling global `randf()` instead of the passed-in `rng` (planted to test the check; not yet seen in a learner)

* Symptom: Two runs with the same `RandomNumberGenerator` seed (`4242`) produce different tie-break picks instead of replaying identically.
* Output:

```
FAIL EX2: expected the same choices from the same seed (4242) on two runs, but they differed — use the rng you are given (rng.randf()), never the global randf()
```

* Fix: Draw tie-break rolls from `rng.randf()` on the provided `RandomNumberGenerator` instance instead of calling the global `randf()` function.

### Cooldown using wall-clock time instead of `dt` (planted to test the check; not yet seen in a learner)

* Symptom: After firing a first `"pop"` on tick `0`, a second `"pop"` never triggers `168 +/- 1` ticks (`2.8 s` at 60 Hz) later in fast headless execution.
* Output:

```
FAIL EX2: expected the second pop 168 +/- 1 ticks (2.8 s) after the first, got pops on ticks [0] — subtract dt from pop_cd on every call (never below 0.0) and skip 'pop' while pop_cd > 0.0
```

* Fix: Decrement `pop_cd` by `dt` on every call (clamped to `>= 0.0`) rather than reading `Time.get_ticks_msec()`, and skip `"pop"` while `pop_cd > 0.0`.

### Near-tie never reached during a normal fight

* Symptom: A fight check passes replay consistency, yet the tie-break branch never executes (`ties_broken == 0`), leaving tie selection untested.
* Output:

```
FAIL  R5 the run reached the tie-break: ties_broken > 0 (got 0) -- otherwise R5 is untested
```

* Fix: Test the tie-break in a dedicated scenario constructed to hit the tie window (such as holding wind around `45` on a cutlass slot) and assert that at least one tie actually occurred.

## Exercise 3: debug overlay

### Debug overlay mutating fighter state when toggled (planted to test the check; not yet seen in a learner)

* Symptom: Toggling the debug overlay changes simulation values (such as fighter wind) compared to running without toggling it.
* Output:

```
FAIL EX3: toggling the overlay changed the fight: with [357.833, 100.0, 65.15, 200.0, 100.0, 100.0] vs without [357.833, 100.0, 85.15, 200.0, 100.0, 100.0] (x, hp, wind per fighter) — the overlay must only read the snapshot, never write a fighter or the brain
```

* Fix: Make overlay input handling and text formatting strictly read-only so they only read the snapshot and toggle visibility without modifying any fighter, brain, or `intent` state.

### Reading a node reference after the scene was freed

* Symptom: A test asserts visibility on a saved node reference after freeing the scene and sees `false` even though the overlay toggled as expected.
* Output:

```
FAIL  B2 an AIDebugOverlay exists, hidden by default, shown after F2 (got false / true)
```

* Fix: Copy needed booleans or values into local variables before calling `queue_free()` or tearing down the scene, instead of reading freed nodes afterward.

## Writing your own test (challenge)

### Agent dithers around wind `36` near `gap = 170.0`

* Symptom: In `low_wind_retreat` starting around tick `105`, the agent alternates between `advance`, `retreat`, and `rewind`—often every tick—and stalls instead of rewinding past roughly `37` wind.
* Output:

```
tick 105 -> advance  wind 36.33 gap 170.0
```

followed by `tick 106 -> rewind ...`, `tick 108 -> advance ...`, `tick 111 -> retreat ...`, and `action changes in 900 ticks: 434` (`evidence/a9/step4/probe_jitter.log`).
* Fix: Left unpatched in the solution so you can tackle it in the hysteresis challenge—for example by adding persistence/hysteresis near score crossings so brief score edges do not repeatedly interrupt an action.

### Test hanging past timeout after a knockout

* Symptom: A loop waiting for a fixed number of ticks hits the test timeout (`exit 124`) after the opponent is knocked out and stops acting.
* Output: The log stops after the `P5` scenario header (`P5 low wind vs a 5 hp Bolt in range (bolt 260, rivet 320, wind 20) [changes after swap: jabs]`) without reaching `P6` or completing.
* Fix: Cap tick-waiting loops with a maximum frame guard (such as `n + 200` frames or early exit on KO) so a test never hangs forever when combat ends early.

### A check passing on broken code because a precondition never happened

* Symptom: An assertion reports `PASS` on a broken or stubbed run only because an earlier condition never occurred, or reports a misleading failure message.
* Output: `PASS EX3: a second F2 hides the overlay again` when the first toggle never showed the overlay, or `FAIL EX2: expected a different seed (7) to change the tie choices, but they were identical — the tied pick must come from rng.randf()` when no tie occurred.
* Fix: Guard dependent assertions so they report that the prerequisite never happened instead of claiming a `PASS` or blaming the wrong mechanism.

## General GDScript / Godot

### Inner `class Logger extends Node` hiding a native Godot class

* Symptom: A test script fails to parse before running any checks.
* Output:

```
SCRIPT ERROR: Parse Error: Class "Logger" hides a native class.
```

* Fix: Rename the inner class (`class Logger extends Node` at `godot/tests/test_rivet_legacy_pin.gd:67`) to something that does not collide with built-in Godot types (such as `class TickLog extends Node`).

### `Performance.TIME_PHYSICS_PROCESS` reading `0.0000` in headless mode

* Symptom: Physics timing reads `0.0000 ± 0.0000` across every test case, making frame-cost comparisons look identical.
* Output:

```
game_frozen  frame wall 0.0237 ms ... phys 0.0000 ± 0.0000
```

* Fix: Do not rely on `Performance.TIME_PHYSICS_PROCESS` in this headless setup; time `think` / the target loop directly with explicit timing measurements instead.

## From the tryout

No learner tryout took place, so there are no tryout entries here; teach/REPORT.md states that no tryout took place and labels every effectiveness claim as predicted.
