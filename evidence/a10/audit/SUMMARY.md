# A10 Run 1: audits of Rivet's utility AI in the finished game (2026-12-17)

Run on rev `e305253` (the a9 brain, unchanged), Godot 4.7.2.stable.official.ed1daf0bf, headless, `--fixed-fps 60`, macOS 15.6.1, `HOME=../scratch-home`. Written and run by Claude. Neither audit is a pass/fail test: each prints a measurement, and its exit code counts only setup problems.

```bash
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/restart_carryover.gd
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/helpless_in_sight.gd
```

## Audit 1: `godot/audit/restart_carryover.gd`, a new round vs round 1

**Prediction (CHANGE-BRIEF.md §7):** a round restarted mid-fight keeps the brain's `retreating`, `cooldown` and `combo`, so Rivet's first second differs from a fresh launch's.

**Result (`restart_carryover_v2.log`):** confirmed, for the KO rematch (the real R key) and for the planned pause-menu restart alike.

| Run | Carried into the new round | First difference from a fresh launch | Attack order |
|---|---|---|---|
| FRESH (and FRESH2, identical: the control) | retreating false, cooldown 0.600, combo 0 | none in 240 ticks | jab@66, jab@111, cutlass@156 |
| REMATCH (KO, then R) | **retreating true**, cooldown 0.667, **combo 1** | tick 0: **rewind** at full wind instead of walking in | jab@68, **cutlass@113**, jab@158 |
| RESTART (mid-retreat reset) | **retreating true**, cooldown 0.350, **combo 1** | tick 0: **rewind** | jab@68, **cutlass@113**, jab@158 |

- The `retreating` carry-over was never specified. A9 specified only the combo carry-over ("combo counters carry over across rounds").
- The 0.6 s no-attack guard at the start of a round exists only in round 1, since `cooldown` is set once, in the brain's constructor. From the default spawn positions it changes nothing here, because Rivet needs more than 0.6 s to walk into reach.
- **A mistake in my own instrument, caught on the way:** v1 (`restart_carryover_v1.log`) used A9's plain Spy, and read `pop_cd = 0.50` right after a reset that should have set 1.50. `_reset_fighters()` looks for `pop_cd` and `reseed()` on whatever `main.brain` is. The Spy has neither, so the reset was silently skipped. v2 uses a Spy that forwards both. A9's tests never reset a round, so they were not affected.

## Audit 2: `godot/audit/helpless_in_sight.gd`, Bolt defenceless in front of Rivet

**Lens:** Module 14's guards ignored a visible player for about 165 frames because Search had no specification. No A9 rule (R1-R5) mentions a defenceless foe.

**SETUP:** Bolt at x 200 with 5 wind; Rivet at x 300 facing him. Bolt whiffs one jab (on tick 2), so he goes EMPTY: out of wind and defenceless for up to 1.6 s.

**Result (`helpless_in_sight_v2.log`):**

| Rivet's wind | Bolt's EMPTY window | Rivet's choices inside it | Hit Bolt? |
|---|---|---|---|
| 100 | ticks 23-40 | advance 5, **idle 11**, jab 1 | yes, jab at tick 40 (ends the window) |
| 40 | ticks 23-40 | advance 5, **idle 11**, jab 1 | yes, tick 40 |
| 20 | ticks 23-120 (**97 ticks**) | retreat 15, **rewind 82** | **no**; min gap 144 px |

- At 100 or 40 wind, Rivet stands in reach for 11 ticks before striking. That is round 1's 0.6 s guard (`cooldown`), not a missing rule.
- **At 20 wind, Rivet ignores a helpless Bolt for the whole window**: 97 ticks, retreating and then rewinding. Yet he holds 18.8 wind, a jab costs 12, and a hit on an EMPTY fighter knocks him down (`fighter.gd:270`). R1 tells him to retreat below 25 wind unless the foe has 7 hp or less, and nothing covers a defenceless foe.
- v1 of this audit had a setup problem of my own: a key tapped on tick 0 is parsed during INTRO and arrives as a held key, not a press. Bolt never jabbed, so the audit reported setup problems instead of a result. v2 taps on tick 2.

## What these do not show

Whether either behaviour feels wrong to a player. Both need a human decision, and a human check in play.

## After Run 7 (2026-12-17): the response, and a correction

Tharun chose, in chat, after reading the sections above: (A) reset the retreat and the opening guard every round, keeping the combo carry-over; (B) a new rule R6, punish a defenceless Bolt in reach. See CHANGE-BRIEF.md revisions 1 and 3.

- **Audit 1** (`restart_carryover_v6_after_fix.log`): REMATCH, RESTART and MENU all start with retreating false and cooldown 0.600, and match FRESH until tick 111 (cutlass vs jab, the carried combo). One more instrument fix: v5 (`restart_carryover_v5_spy_lacked_new_round.log`) still showed the old carry-over, because the audit's Spy did not forward the new `new_round()`.
- **Audit 2, a correction:** the table above says Rivet "ignores a helpless Bolt for the whole window" at 20 wind. That is true, but he was at least 144 px away the whole time, so Bolt was not "in front of him", out of reach of any strike. R6 as decided ("in reach") leaves that case unchanged (`helpless_in_sight_v4_after_fix.log`, row 3).
- **Audit 2's added cornered case** (Rivet at the right wall, Bolt 44 px away): the a9 brain rewinds through all 97 ticks (`helpless_in_sight_v3_a9_brain.log`). The A10 brain jabs and hits on tick 40, and at 10 wind it rewinds to 12+ and then hits on tick 42 (`helpless_in_sight_v4_after_fix.log`).
- **Pinned by `godot/tests/test_a10_round_rules.gd`:** 17/0 on the A10 brain, and 4 failures on the a9 brain (`evidence/a10/run7/test_a10_round_rules_on_a9_brain_v2.log`). Its v1 let the a9 brain pass the "jabs the defenceless Bolt" check by jabbing after the window had ended; v2 bounds it to the window.
