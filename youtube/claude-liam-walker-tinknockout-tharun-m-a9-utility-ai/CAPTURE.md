# CAPTURE.md — the engine captures made for the A9 film

All captures were made by Claude on 2026-12-12. Each one is **SCRIPTED INPUT**, and the film labels it that way on screen; none is a human playtest. Tharun's own in-play checks are recorded separately in `evidence/a9/human-check-overlay.md` and `evidence/a9/human-check-scenarios.md`.

## Set-up

| Field | Value |
|---|---|
| Game source | `1561260` (the A9 game, which the film shows), and `ce488bd` for the old brain only (the last commit before the swap `4b084b0`; its `rivet_brain.gd` is unchanged from `ed3c096`). Each was taken with `git archive <rev> godot` into a scratch folder. |
| Source hash (`build_id`) | SHA-256 of `git archive --format=tar <rev> godot`: `1561260` → `e2c49155438b354b8f61c693e6b0c3de4af5be0e74888b00e8cdaf6b8763c26d` (tree `dbefa3da`); `ce488bd` → `d4979af0f3973522fc72dffe7f476a9ead7822bf96233a3dc095c7c6b8c682d2` (tree `a439b8ba`). |
| Isolation | Identical to the revision except for the window override in the copy's `project.godot` (1280×720 → 3840×2160, as in the A3–A7 films). Stretch mode is `canvas_items`, so the 640×360 game renders natively at 3840×2160. The repository was not touched. `git diff 1561260 fdc8ee7 -- godot teach/starter teach/solution scripts` is empty. |
| Import | `godot --headless --path <copy>/godot --import`, once per copy. For `1561260`: exit 0. For `ce488bd`, the **first run crashed** (signal 11, after "The caller thread can't call the function `propagate_notification()`"; `evidence/runs/import-ce488bd-run1-crash.txt`). A second run exited 0 (`import-ce488bd-run2.txt`). Nothing was changed between the two runs. |
| Engine | Godot `4.7.2.stable.official.ed1daf0bf`, Vulkan 1.2.334, Forward+, Apple M4, macOS 15.6.1 (first lines of each capture log). |
| Flags | windowed (never `--headless`), `--resolution 3840x2160 --disable-vsync --always-on-top --write-movie <dir>/frame.png --fixed-fps 60` (the CLAUDE.md capture rule). At 60 fps, every physics tick is one film frame. |
| Driver | `_tools/film_a9_play.gd`, copied into each copy as `res://film_a9_play.gd` (a film tool, not part of the game). |
| Encode | Movie Maker's PNG sequence plus its WAV, encoded to H.264 CRF 14 (`-preset slow`, yuv420p, 60 fps) with AAC 192k. Each MP4 was decoded back and its frame count checked against the PNG count. |

## What the driver does, and what it does not do

- It loads the unchanged `game/main.tscn`. Main keeps the brain it creates itself: the driver never replaces it, never calls `think`, and never writes a score.
- **Scenarios** are applied by the game itself, through main's own `--scenario=<name>` flag (`main.gd`, `ai/scenarios.gd`), so the title screen already shows the scenario's positions.
- **Exception, the old brain (`close_old`):** `ce488bd` has no `--scenario` flag. The driver therefore SETS five values (Bolt x 260, Rivet x 320, Rivet wind 100, facing −1, Bolt hp 100) once, during INTRO, at frame 33. These are the same values as `close_startup_threat` and the same moment the A9 tests use (`a9_harness.gd` `fresh()`). The title frames 0–32 of that take still show the default positions, and the fighters **jump** at frame 33. The film must label this or cut before it.
- **Input**, all as key events through `Input.parse_input_event`:
  - Enter on the title (frame 31);
  - F2 during INTRO (frame 53), on `1561260` only, since the old revision has no `debug_ai`;
  - Bolt's J taps at FIGHT ticks 2 and 32, in the two close-range takes only. Three other takes have no Bolt input at all.
  - In `natural_tie` only, two Bolt key holds (`--film_hold`, added to the driver for this take): A (walk left) on FIGHT ticks 423–462, then D (walk right) on 614–653.
  - Per-take logs: `capture/<take>-inputs.jsonl`.
- **The overlay** appears on the first FIGHT tick, not at the F2 press, because it draws nothing until the brain has scores.
- **Checks:** each take checks its expected result and would have quit 1 without it. All six printed `PASS`.
- **Logs:** one line per FIGHT tick, written after both fighters stepped, plus every hit (`evidence/runs/capture/<take>-capture-log.txt`).
- **Headless trials:** each take was first run with `--headless` (`evidence/runs/trial/`). Every `F` and `HIT` line of each trial is **identical** to the windowed capture, frame numbers included.

**Captured later the same day:** `natural_tie`, after Tharun chose to look for a natural tie. The driver's new `--film_hold` option is the only change to it. With no holds it reproduces the committed `close_new` trial exactly (`evidence/runs/tie-search/SUMMARY.md`), and the first five takes were not re-captured.

FIGHT tick 0 is movie frame 110 in every take, so **frame = 110 + FIGHT tick**.

## The takes

| Take | File | Frames | SHA-256 | Revision | Logged result (FIGHT ticks) |
|---|---|---|---|---|---|
| close_startup_threat, new brain | `capture/close_new-4k60.mp4` | 351 (0–350), 5.85 s | `e64954f3c18fdd9fe1210b55854684af4a534edce92f77940919974b3ec86853` | 1561260 | J reaches the game on 2 and 32. Choice `block` (0.90) on 3–18 and 33–48. Bolt's hits on 6 and 36 are both **blocked**. Rivet then attacks: jab 50, jab 95, cutlass 140, jab 185, jab 230, with `idle` between attacks while his attack cooldown runs. |
| same input, old brain | `capture/close_old-4k60.mp4` | 351 | `696db554912fb5d990f4d60fafcff0b84501f477c14c1fd794f71a7f58f2866c` | ce488bd | Rivet's state goes BLOCK 3, IDLE 4, BLOCK 5, IDLE 6. The hit on 6 is **unblocked**, and Rivet is HURT 7–30. BLOCK 34, IDLE 35, BLOCK 36–41; the hit on 36 is blocked. This matches `probe_p2_block_flicker.txt` and the pin recorded at `c7fd378`. |
| low_hp_finisher | `capture/low_hp_finisher-4k60.mp4` | 271 | `d39655ab4a5b804613d3cce7d5969e81818e6a39c92967caa3f30de3a9567254` | 1561260 | Choice `idle` with every score 0.00 on 0–34. Wind is 20, so `retreating` is set, but no retreat happens: Bolt is at 5 hp within 64 px, and the attack cooldown (shown as `atk`) is still running. Jab 0.97 on 35, hit on 39, Bolt hp 0, KO on 40. The take holds the KO for 2 s. |
| long_range_pop | `capture/long_range_pop-4k60.mp4` | 411 | `f374b085746fc5cefb228111531ef8a538ee1a2f32122d0d3fa00bd0a51aae48` | 1561260 | Choice `pop` (0.90, with advance at 0.50) on tick 0, and pop_cd goes to 2.8. The cork reaches Bolt on 58 (hp 100 → 90). `advance` on 1–193: Rivet walks in, so when pop_cd reaches 0.000 on 168 the gap is 109.5 px. There is no second pop, because R3 needs a gap above 230; the 168-tick cadence is shown only by the headless R3 test. Then jabs on 194, 239 and 284. |
| low_wind_retreat | `capture/low_wind_retreat-4k60.mp4` | 591 | `b800c9cfcb07b728d630527d90704fc89bf7accf8f6f96aa8936b333716e943b` | 1561260 | `retreat` (0.95) on 0–59, until the gap is 170. `rewind` (0.95) on 60–181, with wind 17 → 97 (above 90 from tick 180). `advance` from 182, then jabs on 241 and 286, a cutlass on 331, and jabs on 376 and 421. On 422 the wind is 23.7, so `retreat` starts again. The whole R1 cycle is in one take. |
| natural_tie (low_wind_retreat with two Bolt holds) | `capture/natural_tie-4k60.mp4` | 911 (0–910), 15.18 s | `3927ac548c2be111fe07d9c82b2e610bdfb055eebbb1402c1827c465a4860f73` | 1561260 | The first cycle is the same as low_wind_retreat until Bolt's A hold from 423. On tick 771 (frame 881) Rivet is on a cutlass slot at wind 43.7: jab 0.60, cutlass 0.59, a tie within 0.02. The seeded RNG picks jab, and `ties` goes 0 → 1. It is the only tie in the take. Found by a headless search (`evidence/runs/tie-search/SUMMARY.md`). |

## Observed in the frames (contact sheets in `_qc/capture/`)

- Every overlay value on the sheets matches the log line of the same frame. Examples:
  - `close_new` frame 150: BLOCK 0.90, pop_cd 0.8;
  - `long_range_pop` frame 110: POP 0.90;
  - `low_hp_finisher` frame 145: JAB 0.97.
- **The scores are gated:** on most ticks only the chosen action has a non-zero bar (and pop/advance at the long-range start). The narration must not suggest that all seven actions compete with live scores on every tick.
- **The overlay over the banner:** for about the first 0.5 s of FIGHT, the round's "FIGHT!" banner shows through the overlay's panel. Rivet's state label ("block", "rewinding") sits just under the panel's lower edge. In the KO frames, "K.O." shows through the panel. This is how the game at `1561260` draws them; it is not an artefact of the capture.
- **The tie** (`natural_tie` frame 881): the overlay reads "choice: JAB", jab 0.60, "~cutlass" 0.59 and "ties 1". The overlay marks the tied runner-up with `~`. Frame 880 is idle, with every score at 0.00. Contact sheet frames, in order: 110, 533, 572, 616, 724, 763, 840, 880, 881, 884, 895, 910.
- **Rewinding:** while rewinding, Rivet takes the A5 rewind tint (blue), which is the game's own effect.
- **Audio:** each MP4 carries the game's own sound (Movie Maker's WAV). Whether to keep it quietly under the narration is decided at assembly and recorded in the shot list.

## Exercise 1 runs for the Try segment (`evidence/runs/`)

These were run from a `git archive 1561260 teach scripts` copy (each teach project imported once), through the handout's wrapper:
- `ex1-starter-terminal.txt`: `GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_ex1_considerations.gd 60` gives "7 checks, 6 failed", exit 1. Each FAIL line carries its teaching message. This is the same count as Step 3.
- `ex1-solution-terminal.txt`: the same command on `teach/solution` gives "7 checks, 0 failed", exit 0.
- `ex1-fix-starter-to-solution.diff`: the fix, which replaces each `return 0.0` with clamped `linear` / `inverse` response curves.
