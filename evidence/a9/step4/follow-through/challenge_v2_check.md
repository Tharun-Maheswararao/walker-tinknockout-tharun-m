# Check of the proposed challenge revision (2026-12-12, Claude)

- **Setup:** the same fresh clone as `../follow-through.md`.
- **Starter:** the learner version from `learner_exercises.diff`.
- **Probe:** `probe_jitter2.gd`, which is `../probe_jitter.gd` plus the true maximum wind and the final wind.
- **Scene:** `low_wind_retreat`, 900 ticks.
- **The bonus:** `+b` added to last tick's action in `agent.gd`, before `choose_action`.
- **"All modes":** the bonus is placed after the mode branch, so it also applies to Exercise 2's fixed score tables.
- **"Scorer only":** the bonus is placed inside the `scorer` branch.

| Curves | Bonus placement | Bonus | Ex2 check | Changes in 900 ticks | Max wind | Final wind |
|---|---|---|---|---|---|---|
| learner | none | 0 | 7 checks, 0 failed | 398 | 36.43 | 35.73 |
| learner | all modes | +0.04 | **7 checks, 2 failed** (tie checks) | 88 | 37.43 | 35.70 |
| learner | scorer only | +0.04 | 7 checks, 0 failed | 88 | 37.43 | 35.70 |
| learner | scorer only | +0.08 | 7 checks, 0 failed | 37 | 39.17 | 35.42 |
| learner | scorer only | +0.15 | 7 checks, 0 failed | 20 | 41.20 | 23.52 |
| learner | scorer only | +0.30 | 7 checks, 0 failed | 17 | 46.73 | 15.13 |
| solution | scorer only | 0 | — | 434 | 37.33 | 37.03 |
| solution | scorer only | +0.08 | — | 50 | 40.07 | 38.48 |
| solution | scorer only | +0.30 | — | 16 | 47.87 | 16.52 |
| solution | scorer only | +0.50 | — | 12 | 50.53 | 0.00 |

## What this shows

- **Placement:** moving the bonus into `agent.gd` keeps Exercise 2 green only if it is applied in the `scorer` branch. Placed after the branch (in every mode), it fails the same two Ex2 tie checks as before.
- **The two targets together:** "fewer than 40 changes" is reachable (learner curves +0.08 gives 37). "Wind recovering past 50.0" was not reached with any bonus up to +0.30. With the solution's curves it took +0.50, and then the agent ended the run at wind 0.00.
- **Why:** a bonus only delays the point where advance overtakes rewind. Reaching high wind needs a different mechanism, such as committing to rewind until a wind threshold. The game's brain does this with its `retreating` flag, cleared at wind 90.

## Tharun's rewritten section, followed as written (2026-12-12)

The challenge section of `teach/TUTORIAL.md` was replaced with Tharun's text. I followed it in the clone:

- **The test:** written from the section's description (`test_challenge_jitter.gd`). It opens `low_wind_retreat` with `open()`, counts changes in `agent.history`'s `action`, and expects fewer than 40. I ran it with the section's command.
- **Before the bonus:** `FAIL CHALLENGE: 399 action changes in 901 ticks, expected under 40`, exit 1. The section says "around `398`"; the extra one comes from `run_ticks` recording 901 entries.
- **After `+0.08`,** inside the scorer path of `agent.gd` (`challenge_v2_agent.diff`): `PASS CHALLENGE: 37 action changes in 901 ticks (under 40)`, exit 0. The full log is `challenge_v2_test_after.log`.
- **The exercises:** with the bonus in, Ex1 7/0, Ex2 7/0, Ex3 5/0.
- **Wording, not a break:** `agent.gd` has no literal `mode == "scorer"`. The scorer path is the `else:` under `if mode == "table":` in `think()`, and its comment says "scorer". A learner searching for the string `mode == "scorer"` won't find it.
