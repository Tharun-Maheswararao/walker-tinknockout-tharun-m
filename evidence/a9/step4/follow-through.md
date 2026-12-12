# A9 follow-through: teach/TUTORIAL.md from a fresh clone, exactly as written

- **Done by:** Claude, 2026-12-12.
- **The clone:**
  - `git clone` of the local repository at `d4794c7` into a scratch folder. GitHub does not have these commits yet; the final from-GitHub check comes with the tag.
  - There was no `.godot` import cache in either teach project.
  - Godot was `/opt/homebrew/bin/godot`, version 4.7.2.stable.official.ed1daf0bf.
- **Honesty note:** Claude built the solution, so this is not a naive learner's run. It tests whether the steps *as written* work and whether the text is enough to pass the checks. Whether a newcomer can follow it is for the real tryout.
- **Logs and diffs:** `evidence/a9/step4/follow-through/`.
- **Fixes:** this record only finds problems. Any change to the tutorial's text is Tharun's.

## Step by step

| Tutorial line | What it says | What happened | Evidence |
|---|---|---|---|
| 22 | `godot` on the `PATH`; run from the repository root | Worked. No import step was needed: the first cold run gave no SCRIPT ERROR or warning. | `asis_*.log` |
| 26, 50, 78, 105 | Starter checks fail on assertions; see `evidence/a9/step3/starter_*.log` | As stated. Ex1 had 6 failed, Ex2 5 failed, Ex3 3 failed, every one exit 1. The PASS/FAIL lines match the cited logs exactly. | `asis_starter_*.log` |
| 59, 87, 114 | Solution passes | As stated: 7/0, 7/0, 5/0, exit 0 | `asis_solution_*.log` |
| 32 | Import `teach/starter/project.godot`, open a scene, press F6 | **Not followed.** It needs the editor, and a headless run can't press F6. All 12 scenes load and run headless for 120 frames with no ERROR or WARNING. Needs a human: Tharun or the tryout. | (command output only) |
| 42–46 | Ex1: the five `score_*` methods | Written from the tutorial's text only, taking the simplest reading where it leaves a choice (step functions for finisher and block, `gap/300`, `gap/200`). Passed 7/0. | `learner_exercises.diff`, `learner_starter_test_ex1_considerations.log` |
| 70–74 | Ex2: `choose_action` | Written from the text. Passed 7/0. | `learner_starter_test_ex2_selection.log` |
| 98–101 | Ex3: toggle and `format_debug_text` | Written from the text. Passed 5/0. | `learner_starter_test_ex3_debug_boundary.log` |
| 119 | Challenge: dithering "around `wind = 36` near `gap = 170.0`" | **Holds** with the learner's own curves, not just the solution's: 398 action changes in 900 ticks, flipping from tick 104 at wind 34.3–36.4 and gap 150–170. | `learner_starter_probe_jitter.log` |
| 119 | Challenge: `+0.04` for the previous tick's action | **Breaks Exercise 2** (F1 below). Changes fell from 398 to 88. | `learner_with_challenge.diff`, `challenge_*.log` |
| 122 | Challenge: "Add a scenario and test in `teach/starter/tests/`" | Unclear (F3 below). | — |

## Where it breaks

### F1. Doing the challenge as written makes the Exercise 2 check fail, with misleading advice
- **What the tutorial says:** "Once your own starter implementation passes all three checks, try adding hysteresis (a small bonus, such as `+0.04`, for the action chosen on the previous tick)."
- **What happened:** a `+0.04` bonus for last tick's action, added in `choose_action`, gave this result (`challenge_starter_test_ex2_selection.log`):
  ```
  FAIL EX2: expected both 'jab' and 'cutlass' when they score 0.60 and 0.61 (a tie: within 0.02), got jab 301, cutlass 0, idle 0 — treat every candidate within TIE of the best as tied and let rng.randf() pick
  FAIL EX2: cannot tell yet whether the rng decides: no tie was ever broken — fix the tie-break first (see above)
  test_ex2_selection: 7 checks, 2 failed
  ```
- **Why:** the bonus (0.04) is bigger than the tie window (0.02). Whichever tied action wins first keeps winning, so the tie never comes up again. That is what hysteresis is supposed to do, but Ex2's check expects a fresh tie-break on every tick. The message then sends the learner to fix a tie-break they did not break.
- **Ex1 and Ex3:** still pass (7/0, 5/0).
- **Fix options (Tharun's call):**
  - say the Ex2 check is expected to fail once hysteresis is in, and why;
  - do the challenge in a copy of the project;
  - put the bonus somewhere the Ex2 check does not exercise, such as the agent rather than `choose_action`;
  - make the bonus only apply outside the tie window.

### F2. `+0.04` reduces the dithering but does not end the stall
- **What happened:** with the bonus, changes in 900 ticks fell from 398 to 88. But the agent still flips between advance, retreat and rewind at wind 34.1–37.4 up to the last ticks. For example `tick 888 -> rewind wind 34.77` and `tick 891 -> advance wind 36.10` (`challenge_probe_jitter.log`). It never rewinds up to full wind.
- **Why it matters:** the tutorial's success test, "action switches stay controlled instead of oscillating on every tick", is met loosely (88 is not every tick). Yet the behaviour the challenge describes, being stuck at about 36, remains. A learner may not know whether they have succeeded.
- **Possible fix (Tharun's call):** give a measurable target, such as "the agent rewinds past wind 50" or "fewer than N changes in 900 ticks", or say that `+0.04` alone is not enough.

### F3. The challenge's "scenario and test" step gives no handle on how
- **What the tutorial says:** "Add a scenario and test in `teach/starter/tests/` that holds inputs near a boundary across multiple physics ticks."
- **What a learner would need, which the tutorial never mentions:**
  - **Where scenarios live:** in `teach/starter/scenes/`, not `tests/`. `scenes/low_wind_retreat.tscn` already reproduces the dithering.
  - **How a test opens a scene and reads choices:** `tests/check.gd` (`open()`, `physics_frame`, `ok()`), and the agent's `history`.
  - **How to run a new test:** the same command with the new file name, `GODOT_PROJECT=teach/starter ./scripts/run-test.sh <file>.gd 60`. This can be inferred, but the tutorial doesn't say it.
- **How this run did it:** by reading `tests/check.gd` and the existing tests, and by reusing `evidence/a9/step4/probe_jitter.gd`.

### F4. The by-hand step needs the editor (line 32)
- **First result (Claude):** not a failure, but not covered by a headless run.
- **Result (Tharun, in the editor, 2026-12-12 ~11:57–12:00):**
  - **Steps:** imported `teach/starter/project.godot`, opened `scenes/low_wind_retreat.tscn`, pressed F6.
  - **The run:** the scene runs. The arena (floor, two walls) and both fighters show, standing still. That is correct for the starter: every stub scores 0.0, so the agent picks "idle".
  - **Before running:** the editor shows an empty 3D grid with only the root `LowWindRetreat`, because the arena builds everything in code when it starts. The tutorial does not say what to expect here.
  - **Labels overlap:** the two "hp … wind …" labels run into each other ("wind1h0p000"), because the fighters start 60 px apart.
  - **Warnings:** the Debugger shows **Errors (11)**. Ten are "The parameter … is never used" in the stubs: `s` in the five `score_*`, `scores`/`dt`/`rng` in `choose_action()`, `event` in `_unhandled_input()`, `snapshot` in `format_debug_text()`. The eleventh is "Integer division. Decimal part will be discarded.", from provided code (`scripted_brain_snapshot.gd:20`, `tick / 20`). The Output panel showed 0 errors, 0 warnings.
- **Why the headless checks missed it:** a headless run prints none of the GDScript analyzer's warnings. Step 3's "0 warnings" covered only what the logs print.
- **Headless check that does show them:** a scratch copy with every default-on warning raised to an error, then `--check-only --script` on each file:
  - **Solution:** exactly 1 warning (`scripted_brain_snapshot.gd:20`).
  - **Starter:** that one plus the 10 stub parameters.
  - **`tests/`:** none.
- **Fixed (Claude, 2026-12-12):**
  - the integer division;
  - the overlapping labels;
  - stub comments that explain the "never used" warnings;
  - `.uid` files and the editor's `project.godot` header, so opening a project leaves no changes.
  
  Everything was rerun green; see `evidence/a9/step4/warnings-fix/SUMMARY.md`. The tutorial's line 32 could mention the empty editor view and the stub warnings; that is Tharun's text.

## Vague, but did not break

- **Block threat "nearby" (line 46):** the tutorial gives no distance. The check presses J at 60 px, so any threshold of 60 px or more passes. A threshold below 60 would fail with "use foe_attacking_soon and the gap in score_block_threat()".
- **"Scale pop/advance values with range and wind" (line 46):** any curve that rises with the gap passed. The learner's `gap/300` and `gap/200` passed although they differ from the solution's.
- **The repository root's name (line 22):** given as `walker-tinknockout-tharun-m`. A clone into another folder name works the same; the name is only a hint.
