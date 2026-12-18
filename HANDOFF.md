# HANDOFF — A10 runs

Each run rewrites the "Latest run" section and adds one line to the log at the bottom. The next run starts by reading this file and rerunning every command listed under "Tests to rerun".

## Latest run: Run 7, the audit response (2026-12-17)

- **Who:** Claude (Opus 5.5). Decisions by Tharun (CHANGE-BRIEF.md revision 1, A and B).
- **Files changed:**
  - `godot/fighter/rivet_brain.gd`: `new_round()`, the `helpless` consideration, and the retreat, rewind and jab terms.
  - `godot/game/main.gd`: `_reset_fighters()` calls `brain.new_round()`.
  - `godot/audit/restart_carryover.gd`: the Spy forwards `new_round`.
  - `godot/audit/helpless_in_sight.gd`: the cornered case.
  - `scripts/run-all-checks.sh`, `CHANGE-BRIEF.md` (revision 3), `evidence/a10/audit/SUMMARY.md`.
- **Files added:** `godot/tests/test_a10_round_rules.gd` (17 checks), `evidence/a10/run7/`.

### Tests to rerun

```bash
godot --headless --path godot --import
./scripts/run-all-checks.sh
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/restart_carryover.gd
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/helpless_in_sight.gd
```

### Real results

- run-all-checks: 35 runs, 0 unexpected (`evidence/a10/run7/SUMMARY.txt`). The A9 tests are unchanged and still pass: rules 40/0, legacy pin 27/0, slice 25/0.
- `test_a10_round_rules`: 17/0. On the a9 brain it fails 4 checks (N1 twice, R6 twice).
- Both audits rerun; see `evidence/a10/audit/SUMMARY.md`, "After Run 7".

### The next run may rely on

- The game source is final, unless a human check finds a problem. The export (Run 6's zip) was built before Run 7, so it must be rebuilt from this commit.

### Unverified

- HUMAN CHECK (Tharun): play against the new Rivet. Does R6 read as fair? Does the new round feel the same as round 1?

---

## Log

- Run 0 (2026-12-17): baseline, 31 runs green; CLAUDE.md updated for A10.
- Run 1 (2026-12-17): two audits; carry-over across rounds confirmed; low-wind Rivet ignores a defenceless Bolt for 97 ticks.
- Run 2 (2026-12-17): SaveStore + main/HUD hookup; save 42/0, isolation 4/0 and 5/0; JSON float round-trip bug found and fixed.
- Run 3 (2026-12-17): title + pause menus; test_menus 30/0; Enter-on-Quit bug found and fixed; audit 1 rerun through the real menu.
- Runs 4-5 (2026-12-17): prop room 3D interaction (15/0, mutation caught) and F3 frame-data overlay (6/0).
- Run 6 (2026-12-17): macOS export-ready on this Mac (zip 953b842d...); ETC2/ASTC setting needed (revision 2).
- Run 7 (2026-12-17): new_round() + R6; test_a10_round_rules 17/0 (4 fails on the a9 brain); 35 runs green.
