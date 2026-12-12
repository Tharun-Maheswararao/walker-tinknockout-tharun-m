# A9 human check: the F2 debug overlay (2026-12-11)

- **Who:** Tharun, in the real game (not headless).
- **Command:** `godot --path godot -- --scenario=close_startup_threat`, at rev `240e604`.
- **What he did:** pressed Enter, then F2, then J/K in close range.
- **Why it is needed:** CHANGE-BRIEF.md §4, Evidence split, "Debug overlay & combat feel (Human check)". A headless run draws nothing, so no test can judge the panel's look.

## Tharun's notes (his words, pasted by him, saved verbatim by Claude)

* Panel readability & placement: The F2 AI debug panel was readable and sat clear of the HP bars and round text.
* Gold choice vs. Rivet's action: When I pressed J/K in close range while Rivet faced me, the gold selection matched  Rivet entering and holding Block through the strike window.
* Effect of F2: Toggling F2  does not changed the fight state, timers, wind, HP, or movement.

## Matching headless evidence

- **Read-only:** "B2 the fight ends identically with the overlay on" passes, with identical intents on all 600 ticks and the same end state (`evidence/a9/step2/overlay_run2.log`).
- **Hold through the strike:** "R2 cutlass ... block held on all 9 startup ticks" and "the cutlass hit is blocked" both pass (same log).
