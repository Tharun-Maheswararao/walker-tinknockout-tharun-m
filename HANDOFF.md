# HANDOFF — A10 runs

Each run rewrites the "Latest run" section and adds one line to the log at the bottom. The next run starts by reading this file and rerunning every command listed under "Tests to rerun".

## Latest run: Run 2, persistence (2026-12-17)

- **Who:** Claude (Opus 5.5), interactive desktop session.
- **Files added:** `godot/game/save_store.gd` (`class_name SaveStore`), `godot/tests/test_save_store.gd`, `godot/tests/test_save_isolation.gd` (all with `.uid`), `evidence/a10/save/json-float-roundtrip.txt`, `evidence/a10/run2/`.
- **Files changed:**
  - `godot/game/main.gd`: `save`, `fight_ticks`, `last_win_s`, `save_path()`, `best_text()`, `_record_result()`, and `fight_ticks` reset on FIGHT.
  - `godot/ui/hud.gd`: the best time on the title, the time or "NEW BEST!" on KO, and a save warning line.
  - `scripts/run-all-checks.sh`: a real-HOME isolation run, plus a check for stray save files.
  - `CHANGE-BRIEF.md`: revision 1, committed `1abb64c`.

### Tests to rerun

```bash
godot --headless --path godot --import
./scripts/run-all-checks.sh
HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_save_store.gd 60
./scripts/run-test.sh test_save_isolation.gd 60
HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_save_isolation.gd 60
```

### Real results (`evidence/a10/run2/SUMMARY.txt`)

- run-all-checks: 33 runs, 0 unexpected; no save file written under the scratch HOME by any suite.
- `test_save_store`: 42/0. The groups: RT 8, MI 3, CO 13, NV 5, UW 3, GM 10.
- `test_save_isolation`: 4/0 with the real HOME and 5/0 with the scratch HOME. The real save file was absent before and after.
- ERROR lines: only "N resources still in use at exit". The `WARNING: SaveStore: ...` lines in `test_save_store`'s log are the expected warnings of the corrupt, newer and unwritable cases.
- **Failures on the way, all fixed:**
  - My test's `write()` helper did not create subfolders, so 14 checks failed.
  - The real bug: the default 15-digit JSON did not round-trip a time. Even full precision is off by one unit in the last place for 8.5% of tick times in Godot 4.7.2, so equal times now use a 1e-6 s tolerance.
  - The real brain blocked the isolation test's jab (R2), so that test now uses a stand-in brain.

### The next run may rely on

- `main.save` is a `SaveStore`. Its path is `""` under `--script`, `-- --save-path=<p>` if given, or `user://tin_knockout_save.json` otherwise.
- Tests inject a path with `main.save = SaveStore.new(p); main.save.load_save()`.
- `main.best_text()` is the one string for the best time.

### Unverified

- HUMAN CHECK still to do: quit, relaunch and confirm the best time, in the editor run and later in the exported build.
- The isolation test has only seen the real save file absent. Rerun it after Tharun's first real win, so it compares an existing file's MD5 and modified time.

---

## Log

- Run 0 (2026-12-17): baseline, 31 runs green; CLAUDE.md updated for A10.
- Run 1 (2026-12-17): two audits; carry-over across rounds confirmed; low-wind Rivet ignores a defenceless Bolt for 97 ticks.
- Run 2 (2026-12-17): SaveStore + main/HUD hookup; save 42/0, isolation 4/0 and 5/0; JSON float round-trip bug found and fixed.
