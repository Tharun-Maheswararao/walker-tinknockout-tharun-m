# HANDOFF — A10 runs

Each run rewrites the "Latest run" section and adds one line to the log at the bottom. The next run starts by reading this file and rerunning every command listed under "Tests to rerun".

## Latest run: Run 3, the front door (2026-12-17)

- **Who:** Claude (Opus 5.5), interactive desktop session.
- **Files added:** `godot/ui/menus.gd`, `godot/tests/test_menus.gd` (with `.uid`), `evidence/a10/run3/`, `evidence/a10/audit/restart_carryover_v3_menu.log` and `_v4_menu.log`.
- **Files changed:**
  - `godot/game/main.gd`: `menus`, `in_prop_room`, `quit_hook`, `set_paused()`, `start_fight()`, `restart_round()`, `quit_to_title()`, `open_prop_room()` (a stub until Run 4), and `request_quit()`; Esc on the KO screen goes to the title; the title Enter fallback is gated on menu focus.
  - `godot/ui/hud.gd`: the title, pause and KO text moved around the menus.
  - `godot/audit/restart_carryover.gd`: a MENU run through the real pause menu.

### Tests to rerun

```bash
godot --headless --path godot --import
./scripts/run-all-checks.sh
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/restart_carryover.gd
HOME="$PWD/../scratch-home" timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/helpless_in_sight.gd
```

### Real results (`evidence/a10/run3/SUMMARY.txt`)

- run-all-checks: 32 runs, 0 unexpected; no stray save file. ERROR lines: "N resources still in use at exit" (19 runs) and `Parameter "material" is null` (2 runs), both as at the baseline.
- `test_menus`: 30/0. Groups: F 7 (focus set in code at launch; six buttons with `accessibility_name`), T 7, P 14, K 2. Predicted failure 1 did not occur: after Resume, focus is released and Left moves Bolt 36.7 px in 20 ticks.
- Audit 1 through the real menu (v4) matches the direct reset: `retreating` true and `combo` 1 carried; a tick-0 rewind; attacks jab@68, cutlass@113, jab@158.
- **Failures on the way, fixed:**
  - The real bug: the title Enter fallback acted on the key press, before the focused button's release, so Enter on Quit started a fight (`evidence/a10/run3/quit-fallback-bug.md`).
  - My audit's v3 recorded one round-1 tick as the new round's tick 0 (`restart_carryover_v3_menu.log`); v4 marks the start after the restart.

### The next run may rely on

- `main.menus.buttons[<name>]`: StartButton, PropRoomButton, QuitButton, ResumeButton, RestartButton, TitleButton.
- `main.menus.refresh(focus_name)` re-shows the right menu, focusing `focus_name`. `main.menus.focused()` returns the focused button's name.
- `in_prop_room` already hides the title menu; Run 4 must set it and call `menus.refresh("PropRoomButton")` on return.

### Unverified

- HUMAN CHECK: the menus' look at 1280×720 (a headless run draws nothing), and play by keyboard alone in a window.
- Screen reader: not tried (optional; Godot's support is experimental).

---

## Log

- Run 0 (2026-12-17): baseline, 31 runs green; CLAUDE.md updated for A10.
- Run 1 (2026-12-17): two audits; carry-over across rounds confirmed; low-wind Rivet ignores a defenceless Bolt for 97 ticks.
- Run 2 (2026-12-17): SaveStore + main/HUD hookup; save 42/0, isolation 4/0 and 5/0; JSON float round-trip bug found and fixed.
- Run 3 (2026-12-17): title + pause menus; test_menus 30/0; Enter-on-Quit bug found and fixed; audit 1 rerun through the real menu.
