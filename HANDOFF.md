# HANDOFF — A10 runs

Each run rewrites the "Latest run" section and adds one line to the log at the bottom. The next run starts by reading this file and rerunning every command listed under "Tests to rerun".

## Latest run: Run 8, release documents and clean-clone rehearsal (2026-12-17)

- **Who:** Claude (Opus 5.5). No game source changed: `git diff 2c48f55 -- godot teach scripts` is empty.
- **Files changed:** `README.md` (new top section: name, credits, run, controls, every test with its time mode, state claimed, pitch ledger, licence, films; the history kept below), `GDD.md` (v2.0: every feature labelled Proposed / Implemented / Tested / Human decision pending, plus a status table F01-F34), `TEST-REPORT.md` (Assignment 10), `SOURCES.md` (A10), `FRICTIONAL.md` (A10 facts; Tharun's lines blank), `CLAUDE.md` (baseline count corrected to 27; F3), this file.
- **Files added:** `PERFORMANCE.md`, `LICENSE`, `SUBMISSION.md` (A10 draft), `evidence/a10/perf/` (cost scripts ×3 on `2c48f55`), `evidence/a10/clean-clone-rehearsal/`, the final export logs in `evidence/a10/export/`.

### Tests to rerun

```bash
godot --headless --path godot --import
./scripts/run-all-checks.sh
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/restart_carryover.gd
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/helpless_in_sight.gd
timeout 120 godot --headless --path godot --quit-after 120
```

### Real results

- **Clean-clone rehearsal** (local clone at `2c48f55`): the import exits 0 and `git status --short` is empty; run-all-checks gives 34 runs, 0 unexpected, and no save file under the scratch HOME; `--quit-after 120` exits 0. After the checks, 33 untracked logs (`evidence/a10/clean-clone-rehearsal/`).
- **Cost scripts ×3:** effects within the noise, as at a6; AI 0.0057 ms per think against 0.0054 at a9 (PERFORMANCE.md).
- **Final export from `2c48f55`:** `TinKnockout.zip`, SHA-256 `f60de182f51fd13a9f852b282596525abe459f19d5623afa2b8b56b29bcf9ed0`; the headless 300-frame run exits 0.

### The next run may rely on

- The game source `2c48f55` is final, unless a human check finds a problem. If anything under `godot/` changes, rebuild the export, rerun everything, and update the SHA-256 everywhere it appears (README, TEST-REPORT A10-10, SUBMISSION).

### Unverified (Tharun's)

- Every A10 HUMAN CHECK: done by Tharun on 2026-12-20 in the exported app (TEST-REPORT A10-4 to A10-13); `test_save_isolation.gd` rerun against his real save, 4/0. Not covered: the editor look of the toy box, a quarantined download, other players.
- Brief revisions 1C, 1D, 2 and 3: confirmed by Tharun on 2026-12-20, with the step-in question answered (keep the current behavior), in brief revision 4.
- The clean clone of the pushed tag `a10` (only the local rehearsal has run).
- Both A10 films: rendered, records committed, uploaded by Tharun to Google Drive (links in README).

---

## Log

- Run 0 (2026-12-17): baseline, 27 runs green (logged here as 31 until Run 8 recounted); CLAUDE.md updated for A10.
- Run 1 (2026-12-17): two audits; carry-over across rounds confirmed; low-wind Rivet ignores a defenceless Bolt for 97 ticks.
- Run 2 (2026-12-17): SaveStore + main/HUD hookup; save 42/0, isolation 4/0 and 5/0; JSON float round-trip bug found and fixed.
- Run 3 (2026-12-17): title + pause menus; test_menus 30/0; Enter-on-Quit bug found and fixed; audit 1 rerun through the real menu.
- Runs 4-5 (2026-12-17): prop room 3D interaction (15/0, mutation caught) and F3 frame-data overlay (6/0).
- Run 6 (2026-12-17): macOS export-ready on this Mac (zip 953b842d...); ETC2/ASTC setting needed (revision 2).
- Run 7 (2026-12-17): new_round() + R6; test_a10_round_rules 17/0 (4 fails on the a9 brain); 34 runs green (logged here as 35 until Run 8: that count included the stray-save line).
- Run 8 (2026-12-17): release documents (README, GDD v2.0, TEST-REPORT A10, PERFORMANCE, LICENSE, SOURCES, FRICTIONAL facts); final export f60de182...; clean-clone rehearsal 34 runs, 0 unexpected.
