# HANDOFF — A10 runs

Each run rewrites the "Latest run" section and adds one line to the log at the bottom. The next run starts by reading this file and rerunning every command listed under "Tests to rerun".

## Latest runs: Run 4, the prop room's 3D interaction, and Run 5, the frame-data overlay (2026-12-17)

- **Who:** Claude (Opus 5.5), interactive desktop session. One commit for both runs, because both edit `main.gd` and `hud.gd`.
- **Files added:** `godot/prop_room/prop_room_play.gd` and `.tscn`, `godot/ui/frame_data_overlay.gd`, `godot/tests/test_prop_room.gd`, `godot/tests/test_frame_overlay.gd` (with `.uid`), `evidence/a10/run45/`.
- **Files changed:**
  - `godot/game/main.gd`: `open_prop_room()` and `close_prop_room()`, a SubViewport with its own 3D world, Space and Esc inside the room, and the `frame_overlay` toggle on F3.
  - `godot/ui/hud.gd`: the prop room's help line and the F2/F3 hint.
  - `godot/game/controls.gd`: one new action, `debug_frames` on F3.
- **Not changed:** `godot/prop_room/prop_room.tscn` (A3, still checked by `check_props3d.gd`), `fighter.gd`, the brain.

### Tests to rerun

```bash
godot --headless --path godot --import
./scripts/run-all-checks.sh
```

### Real results (`evidence/a10/run45/SUMMARY.txt`)

- run-all-checks: 34 runs, 0 unexpected; no stray save file. ERROR lines are the same two as at the baseline.
- `test_prop_room`: 15/0. The key rests on the lid with a clearance of −0.0014 m (contact margin), with its centre over the lid, speed 0.0001 m/s, asleep, and both drops identical. The physics engine setting is DEFAULT.
- **Mutation** (toy-box collider removed, `mutation_no_toybox_collider.log`): 3 failures, with a clearance of −0.7514 m (the key lies on the floor inside the box). The "centre over the lid" check alone still passed in the mutant, which is why clearance is measured.
- `test_frame_overlay`: 6/0. The fight with the overlay on matches the fight with it off over 360 ticks (7 hits). Through the overlay, the jab reads 5/6/10 and the cutlass 9/7/18 ticks, matching A7.
- **A failure on the way, fixed:** v1 read O2 off a mixed fight. Its jab never started, and its cutlass landed, so hitstop ticks counted as active. O2 now uses whiffs, as A7 measured them.

### The next run may rely on

- `main.in_prop_room`, `main.prop_room` (with `key`, `key_bottom()`, `lid_top()`, `key_on_lid()`), and `main.frame_overlay` (with `phase(f)` and `line(f, label)`).

### Unverified

- HUMAN CHECKS: the room's look (the key reads as resting and does not jitter), the overlay's readability at 1280×720, and both in a window.

---

## Log

- Run 0 (2026-12-17): baseline, 31 runs green; CLAUDE.md updated for A10.
- Run 1 (2026-12-17): two audits; carry-over across rounds confirmed; low-wind Rivet ignores a defenceless Bolt for 97 ticks.
- Run 2 (2026-12-17): SaveStore + main/HUD hookup; save 42/0, isolation 4/0 and 5/0; JSON float round-trip bug found and fixed.
- Run 3 (2026-12-17): title + pause menus; test_menus 30/0; Enter-on-Quit bug found and fixed; audit 1 rerun through the real menu.
- Runs 4-5 (2026-12-17): prop room 3D interaction (15/0, mutation caught) and F3 frame-data overlay (6/0).
