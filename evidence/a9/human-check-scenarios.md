# A9 human check: the other three scenarios in play (2026-12-12)

- **Who:** Tharun, in the real game (not headless). The earlier check covered `close_startup_threat` (`human-check-overlay.md`).
- **Commands:** `godot --path godot -- --scenario=<name>` for `low_wind_retreat`, `long_range_pop` and `low_hp_finisher`, at rev `b81b16f`.
  - Each run printed only the engine banner (Godot 4.7.2.stable.official.ed1daf0bf, Vulkan 1.2.334, Forward+, Apple M4) and exited 0.
- **Why it is needed:** the handout's Use It, "In play (HUMAN CHECK)": the technique in every scenario, several times.

## Tharun's notes (his words, pasted by him, saved verbatim by Claude)

`low_wind_retreat`

* Rivet backed away from Bolt and then rewound—holding position while winding up—until his wind recovered.
* The gold highlight in the `F2` overlay matched his behavior, showing `RETREAT` while backing off and `REWIND` while winding up.
* Toggling `F2` on and off did not alter the fight at all—position, wind, HP, and timing stayed unaffected.

`long_range_pop`

* Rivet fired the pop-gun at Bolt from range and waited through a roughly `2.8 s` cooldown pause before firing again.
* The gold overlay selection showed `POP` when he took the shot.
* Toggling `F2` did not change anything in the fight.

`low_hp_finisher`

* With his own wind low and Bolt's HP low, Rivet moved in with a jab to finish Bolt rather than backing away.
* The gold overlay choice showed `JAB` at that moment.
* Toggling `F2` did not change anything in the fight.

## Matching headless evidence (Claude)

- **`low_wind_retreat`:** "S1 low_wind_retreat: Retreat on tick 0", and the R1 retreat/rewind checks pass. "B2 the fight ends identically with the overlay on" passes (`test_a9_utility_rules.gd`, 40/0).
- **`long_range_pop`:** "S1 long_range_pop: Pop on tick 0". R3: "second pop 168 +/- 1 unpaused ticks after the first".
  - The scenario's own comment says that after the first pop Rivet walks in, and he pops again 2.8 s later only if Bolt has kept the gap above 230 (`godot/ai/scenarios.gd`).
- **`low_hp_finisher`:** "R1 finisher: Jab by tick 36 ... got jab 35, retreat -1"; "S1 low_hp_finisher: the finishing jab KOs Bolt (hp 0.0)".
  - With Bolt idle, the pin records Rivet standing his ground until the jab: "P5 tick 0: stands its ground (move 0)" (`test_rivet_legacy_pin.gd`). The fighters start 60 px apart, inside the 64 px strike range.
- **Confirmed by Tharun (2026-12-12):** asked about these two notes, he answered "Yes, I moved Bolt" in `long_range_pop` and `low_hp_finisher`.
  - That accounts for the second pop, since a gap kept above 230 allows one, and for Rivet stepping in before the finishing jab.
  - The headless checks cover only the idle-Bolt case.
