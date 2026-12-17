# HANDOFF — A10 runs

Each run rewrites the "Latest run" section and adds one line to the log at the bottom. The next run starts by reading this file and rerunning every command listed under "Tests to rerun".

## Latest run: Run 1, audits of the A9 brain in the finished game (2026-12-17)

- **Who:** Claude (Opus 5.5), interactive desktop session.
- **Files added:** `godot/audit/restart_carryover.gd`, `godot/audit/helpless_in_sight.gd` (with `.uid`), `evidence/a10/audit/` (four logs and `SUMMARY.md`).
- **Game code changed:** none.

### Tests to rerun

```bash
godot --headless --path godot --import
./scripts/run-all-checks.sh
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/restart_carryover.gd
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/helpless_in_sight.gd
```

### Real results

- run-all-checks: unchanged from Run 0 (31 runs, 0 unexpected); no game file changed.
- Audit 1: a rematch or a mid-fight restart carries `retreating` true and `combo` 1 into the new round. Tick 0 is a rewind at full wind, and the attack order becomes jab, cutlass, jab instead of jab, jab, cutlass.
- Audit 2: at 20 wind, Rivet retreats and rewinds for all 97 ticks of a defenceless Bolt's EMPTY window and never strikes.
- Each audit prints "N setup problems"; both ended with 0. Other ERROR line: "N resources still in use at exit", the same as the baseline.

### The next run may rely on

- The audits work through the real loop. Audit 1's `FwdSpy` must be used by any test that resets a round with a wrapped brain, because the plain A9 Spy hides `pop_cd` and `reseed()` from `_reset_fighters()`.

### Unverified / open

- Whether to change the brain for either finding is Tharun's decision. Any change needs a dated revision in CHANGE-BRIEF.md first, since the brief forbids changing the scoring.
- Audit 1's RESTART run calls the reset directly; rerun it through the real pause menu once that exists.

---

## Log

- Run 0 (2026-12-17): baseline, 31 runs green; CLAUDE.md updated for A10.
- Run 1 (2026-12-17): two audits; carry-over across rounds confirmed; low-wind Rivet ignores a defenceless Bolt for 97 ticks.
