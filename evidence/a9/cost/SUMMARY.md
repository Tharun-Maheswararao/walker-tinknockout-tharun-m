# A9 cost of Rivet's utility AI (Step 2.6, 2026-12-11)

- **Command:** `./scripts/run-test.sh cost_ai.gd 60 300`, run 3 times, each a fresh process.
- **Setup:**
  - Godot 4.7.2.stable.official.ed1daf0bf, headless, Apple M4. Rev `6b5d76b` plus `godot/tests/cost_ai.gd`.
  - Brief's method (CHANGE-BRIEF.md §4, Budget): an empty-scene control, 60 warm-up frames, 300 timed frames, 3 processes, debug overlay off (checked), 1 agent.
- **Prediction:** under 0.10 ms per agent per frame.

## Result

| Run | think, mean ± sd (ms) | median | p95 | max | do-nothing brain (instrument) |
|---|---|---|---|---|---|
| 1 | 0.0054 ± 0.0007 | 0.0050 | 0.0060 | 0.0090 | 0.0001 |
| 2 | 0.0053 ± 0.0008 | 0.0050 | 0.0060 | 0.0110 | 0.0001 |
| 3 | 0.0055 ± 0.0007 | 0.0060 | 0.0060 | 0.0080 | 0.0001 |

**0.0054 ms per agent per frame** is the mean of the three runs. That is within the prediction, about 18 times under 0.10 ms. The highest single think in 900 was 0.011 ms.

## How to read it

- **What "think" times:** only the brain's `think(dt)` call, through a Timed wrapper that main calls where it calls the brain (`main.gd:155`).
  - The same wrapper around a do-nothing brain reads 0.0001 ms. That is the instrument's own cost.
  - The timer counts whole microseconds, so each reading is ± 0.001 ms. The mean over 300 readings is finer than that.
- **What the brain was doing:** while timed it chose advance 107, idle 103, retreat 84, jab 4, cutlass 1 and rewind 1 times, the same in all three runs.
  - Every think computes all considerations and all seven scores, whatever it picks, so the cost hardly depends on the situation.
- **Frame wall time:** game_ai minus game_frozen is +0.0115 to +0.0145 ms, which is within the spread (0.03–0.05 ms). At the frame level, a fight with the AI and one with a frozen Rivet read the same.
  - That difference would also include Rivet's movement and animation, not only thinking.
- **Limits:**
  - This is a headless run, which draws nothing and runs faster than real time. Time spent inside `think` is CPU work and does not depend on the renderer.
  - It used the editor binary (the official Godot build), not an exported release.
  - Only 1 agent was measured, as the brief specifies.
- **Dropped instrument:** `Performance.TIME_PHYSICS_PROCESS` read 0.0000 in every case, in A6's `cost_effects.gd` log and in this script's first version (`cost_ai_v1_run*.log`), so it measures nothing headless here. The final script does not use it.

Logs: `cost_ai_run1.log`, `cost_ai_run2.log`, `cost_ai_run3.log`.
