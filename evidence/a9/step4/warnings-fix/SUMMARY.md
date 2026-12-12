# Warning and editor fixes after Tharun's F6 check (2026-12-12, Claude)

**The trigger:** Tharun's editor run of `teach/starter` (F4 in `../follow-through.md`). It showed 11 Debugger warnings and overlapping labels. Opening the project also left 13 new `.uid` files and a rewritten `project.godot` header. Headless logs print no GDScript analyzer warnings, so Step 3's "0 warnings" had missed all of this.

**How warnings are now checked headless:**
- A scratch copy of each project gets every default-on warning raised to an error (`strict_warning_settings.txt`).
- Then `godot --headless --path <copy> --check-only --script res://<file>` runs on every script.
- The repository's own settings are unchanged.

## Changes
- **Teach, both projects** (provided code; the copies stay identical):
  - `scripted_brain_snapshot.gd:20`: `(tick / 20)` became `floori(tick / 20.0)`. Same value; it removes the integer-division warning.
  - `fighter.gd`: the label carries the fighter's name and sits at `label_y`.
  - `arena.gd`: sets the agent's `label_y` to -126, so the labels no longer overlap at close range.
- **Starter stubs:** comments now say the "never used" warnings are expected until each method uses its parameter. A leftover warning points at a forgotten parameter, such as `dt`.
- **`.uid` files:** committed for all 26 teach scripts and the 13 game scripts that lacked one. Opening a project in the editor no longer leaves untracked files.
- **`teach/*/project.godot`:** the editor's standard header replaces the custom comment, which the editor rewrites anyway.
- **Game A9 tests (no expectation changed):**
  - local `tr` renamed `t_rw`, because it shadowed `Object.tr` (4 places);
  - `cost_ai.gd:76`: `sorted[n / 2]` became `sorted[floori(n / 2.0)]`;
  - `a9_harness.gd:86`: `code as Key`.

## Results after the changes
- **Teach checks:**
  - **Starter:** 6, 5 and 3 failed, exit 1. Its PASS/FAIL lines are identical to Step 3's.
  - **Solution:** 7/0, 7/0, 5/0, exit 0.
  - **Both:** 0 SCRIPT ERROR; `tests/*.gd` identical in both projects (`*_test_*.log`).
- **Mutations:** replanted in scratch copies; each is still caught by exactly one assertion, with exit 1 and 0 SCRIPT ERROR (`mutation_*.log`). The replanted m5 drains the other fighter's wind, so its numbers differ from Step 3's.
- **Game:** `game_runs.txt`.
  - The 18 baseline runs: all exit 0 with 0 error lines, the counts unchanged.
  - `test_a9_utility_rules` 40/0, `test_rivet_legacy_pin` 27/0.
  - `cost_ai` 0.0055 ms per agent per frame, against 0.0054 at Step 2.6.
- **Warning scan:**
  - **Solution:** all 13 scripts clean.
  - **Starter:** 8 of 13 clean. The other 5 report only the 10 intended stub parameters; `agent.gd` and `arena.gd` show them because they load the stubs (`warning_scan_teach.txt`).
  - **Game A9 scripts:** `rivet_brain`, `utility_curves`, `scenarios`, `ai_debug_overlay`, `controls`, and the four A9 tests are all clean.
- **Not in scope:** `godot/audio/sfx.gd:16` (pre-A9) names a variable `log`, which shadows a built-in. It is outside this change.
