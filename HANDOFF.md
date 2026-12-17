# HANDOFF — A10 runs

Each run rewrites the "Latest run" section and adds one line to the log at the bottom. The next run starts by reading this file and rerunning every command listed under "Tests to rerun".

## Latest run: Run 0, baseline (2026-12-17)

- **Who:** Claude (Opus 5.5), in the interactive Claude Code desktop session; Tharun approved each step in chat.
- **Files changed:** `CHANGE-BRIEF.md` (A10 brief, committed `ba996e7` before this run), `CLAUDE.md` (A10 scope, handoff, save and export facts), `scripts/run-all-checks.sh` (new), `evidence/a10/baseline/SUMMARY.txt` (new), this file.
- **Game code changed:** none.

### Tests to rerun

```bash
godot --headless --path godot --import
./scripts/run-all-checks.sh
```

### Real results (`evidence/a10/baseline/SUMMARY.txt`, rev `ba996e7`, Godot 4.7.2.stable.official.ed1daf0bf, macOS 15.6.1)

- 31 runs, 0 unexpected.
- Game: test_slice 25/0; check_props3d PASS; rewind_tint 50/0 at 30, 60 and 144; materials 55/0; impact config 136/0, state 44/0; steam config 33/0, state 37/0; a7_pins 49/0 at 60 and 30; a7_structure 57/0 at 60 and 30; a7_edges 70/0; jab read-back 58/0; key-cycle read-back 26/0; rivet_legacy_pin 27/0; a9_utility_rules 40/0; cost_effects and cost_ai 0 setup problems.
- Teach: solution ex1 7/0, ex2 7/0, ex3 5/0; starter ex1 6 failed, ex2 5 failed, ex3 3 failed, all on assertions, no SCRIPT ERROR.
- Other ERROR lines, both pre-existing at the A9 baseline: "N resources still in use at exit" (Godot's exit-time leak notice); `Parameter "material" is null` from `servers/rendering/dummy/storage/material_storage.cpp` after `check_props3d.gd` and `test_materials.gd` (the headless dummy renderer).

### The next run may rely on

- Every existing suite is green at `ba996e7`; any new failure comes from the new change.
- `HOME=../scratch-home` moves `user://` and Godot's logs out of the real folder on this Mac.

### Unverified

- Nothing in this run touched game behaviour, so no human check was needed.

---

## Log

- Run 0 (2026-12-17): baseline, 31 runs green; CLAUDE.md updated for A10.
