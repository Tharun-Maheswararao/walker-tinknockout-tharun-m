# PERFORMANCE — Tin Knockout, final build (A10)

- **Revision measured:** `2c48f55` (the A10 game source, after Run 7's brain change).
- **Engine:** Godot 4.7.2.stable.official.ed1daf0bf. The official editor binary, headless (dummy renderer), not the exported build.
- **Machine:** Apple M4, 16 GB, macOS 15.6.1. **Date:** 2026-12-17.
- **Scripts:** unchanged since A9: no diff in `godot/tests/cost_effects.gd` or `godot/tests/cost_ai.gd` between `1561260` and `2c48f55`. Same warm-up and frame counts as their a6/a9 runs.
- **Commands,** each run 3 times as a fresh process:

```bash
./scripts/run-test.sh cost_effects.gd 60 300
./scripts/run-test.sh cost_ai.gd 60 300
```

- **Logs:** `evidence/a10/perf/cost_effects_run{1,2,3}.log`, `evidence/a10/perf/cost_ai_run{1,2,3}.log`. Every run printed "0 setup problems". The only ERROR line in them is the known exit-time notice "N resources still in use at exit".

## 1. The Assignment 6 particle cost script (`cost_effects.gd`)

Wall time per frame, mean ± sd, in ms. 60 warm-up frames, then 600 measured frames per case.

| Case | a6 (`66c8cbc`, 1 run, `evidence/a6/cost/`) | a10 run 1 | a10 run 2 | a10 run 3 |
|---|---|---|---|---|
| empty (control) | 0.0028 ± 0.0014 | 0.0023 ± 0.0006 | 0.0023 ± 0.0005 | 0.0025 ± 0.0006 |
| game_off | 0.0230 ± 0.0066 | 0.0230 ± 0.0012 | 0.0227 ± 0.0011 | 0.0228 ± 0.0011 |
| a_peak (4 impact bursts every 15 ticks) | 0.0289 ± 0.0157 | 0.0308 ± 0.0149 | 0.0304 ± 0.0153 | 0.0307 ± 0.0154 |
| b_heavy (both steam emitters at full) | 0.0223 ± 0.0022 | 0.0232 ± 0.0012 | 0.0228 ± 0.0014 | 0.0231 ± 0.0011 |

**Reading:**
- **game_off is unchanged:** 0.0227–0.0230 ms against a6's 0.0230 ms. The A10 additions (the fight timer, the menus layer, the save hook, the hidden F3 overlay) add nothing the wall clock can see in a fight.
- **Each effect still reads the same as the game without it,** in every run, by the script's own comparison:
  - a_peak − game_off is +0.0077 to +0.0079 ms, inside a spread of about 0.015 ms.
  - b_heavy − game_off is +0.0001 to +0.0003 ms, inside a spread of about 0.0012 ms.
- **a_peak reads about 0.0017 ms above a6's single run.** That difference is about a tenth of a_peak's own spread, so I do not read it as a change.
- **What this cannot show:** any GPU cost. The dummy renderer neither simulates nor draws GPU particles, as A6-4 in `TEST-REPORT.md` explains. The `proc` and `phys` monitors still read 0.0000 in every case, as in A6, and are not used.

## 2. The Assignment 9 AI cost script (`cost_ai.gd`)

Time inside Rivet's `think(dt)` per agent per frame, in ms. 60 warm-up frames, then 300 timed thinks per case, 1 agent.

| | a9 (`289e007`, `evidence/a9/cost/SUMMARY.md`) | a10 run 1 | a10 run 2 | a10 run 3 |
|---|---|---|---|---|
| think, mean ± sd | 0.0054 (runs: 0.0054, 0.0053, 0.0055) | 0.0056 ± 0.0006 | 0.0058 ± 0.0007 | 0.0056 ± 0.0006 |
| think, max | 0.011 (of 900) | 0.008 | 0.011 | 0.008 |
| do-nothing brain (the instrument) | 0.0001 | 0.0001 | 0.0001 | 0.0001 |
| prediction (A9 brief) | < 0.10 | within | within | within |

**Reading:**
- **The A10 brain costs about 0.0003 ms more per think:** 0.0057 ms against 0.0054 ms, means of three runs each. That fits Run 7's change, one more consideration (`helpless`) and one more term in the jab score. But it is the same size as the timer's ±0.001 ms resolution per reading, so I would not claim it is real.
- **It is still about 17 times under the 0.10 ms prediction.**
- **What the brain chose while timed** is identical to a9 in all three runs: advance 107, idle 103, retreat 84, jab 4, cutlass 1, rewind 1. R6 never fires here, because the timed fight never leaves Bolt EMPTY within reach. So these runs time the new term but do not exercise it.
- **Frame wall time:** game_ai − game_frozen is +0.0128 to +0.0130 ms, inside a spread of about 0.03 ms, as in A9.

## 3. What these numbers do not cover

- **The exported build.** Both scripts ran on the editor binary. The release export (`build/macos/TinKnockout.zip`) was only smoke-run headless for 300 frames (`evidence/a10/export/exported-headless-run-final.log`), with no timing.
- **The frame rate on screen.** Pitch item 4 promised the macOS export's frame rate measured on the Apple M4. **Measured on 2026-12-20 (HUMAN CHECK, Tharun's play):** median 120 FPS over an 851-second session (V-Sync on; plateaus at 120 and about 145; 14 one-second dips below 60). The relaunch, on the title, ran at a median of 145 FPS for 34 s. Logs: `evidence/a10/export/exported-play-print-fps-2026-12-20.log`, `exported-relaunch-print-fps-2026-12-20.log`; table in `TEST-REPORT.md` A10-10. The log does not record which scene or display each second belongs to. The command (the same binary, run from a scratch copy of the final zip):

```bash
build/macos/unzipped/walker-tinknockout.app/Contents/MacOS/walker-tinknockout --print-fps
```

- **GPU cost** of the A5 shaders and A6 particles. That would need the Visual Profiler in a window. The A6 GPU price was skipped in A6 (`TEST-REPORT.md` A6-4), and it is still not measured.
