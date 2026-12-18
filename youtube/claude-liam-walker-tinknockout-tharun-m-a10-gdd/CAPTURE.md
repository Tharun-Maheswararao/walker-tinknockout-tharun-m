# CAPTURE.md: the three game captures for Film 2

All three were made on 2026-12-18 by Claude with `_tools/film_a10_play.gd`. That driver sends **key events only**, through `Input.parse_input_event`, on scheduled physics frames. It never sets game state and never calls the brain. On screen, every capture is labelled `SCRIPTED INPUT · game source 2c48f55 · Movie Maker 4K60`. Any held still is labelled `HELD FRAME`.

## Setup

- **Game copy:** `git archive 2c48f55 godot` (archive SHA-256 `873ac08c…dd2e4a8`, `evidence/source-identity.txt`), unpacked in the session scratchpad and imported once (exit 0).
  - The only change to the copy: `project.godot` window override 1280x720 → 3840x2160, so Movie Maker writes 4K. The viewport (640x360, `canvas_items` stretch) is unchanged.
  - The driver was copied in. The repository's `godot/` was not touched.
- **HOME:** `HOME=/Users/tharunmaheswararao/Documents/csye7270/scratch-home-film2`.
  - Under `--script`, `main.gd` gives the save store an empty path (`main.gd:165-167`), so saving was off as well.
  - Afterwards the scratch HOME holds no `tin_knockout_save*` file. The real save folder was never touched.
- **Command (windowed):**
  ```text
  godot --path <copy>/godot --resolution 3840x2160 --disable-vsync --always-on-top \
    --write-movie <dir>/frame.png --fixed-fps 60 --script res://film_a10_play.gd -- --film_case=<take>
  ```
  - Each take was first run headless (no `--write-movie`) as a trial.
  - The windowed per-frame log (round state, pause, focus, both fighters, overlays, key) was then compared line by line with the trial.
- **Encode:** `_tools/encode_take.sh <take>` turns the PNG frames plus Movie Maker's WAV into H.264 CRF 14, yuv420p, 60 fps, AAC 192k, saved as `capture/<take>-4k60.mp4` (gitignored). Decoded frame counts were checked with ffprobe.
- The PNG frames stay in the scratchpad and are not kept.

## Takes

| Take | Schedule (frame: key) | Frames | Windowed log vs headless trial | Movie Maker summary | Encode (decoded frames) | Used in |
|---|---|---|---|---|---|---|
| `prop_room` | 90 Down, 150 Enter (Prop room), 1000 Space (drop the key again) | 1800 | identical, 1800 lines | 1800 frames, 30:00 | 1800, 3840x2160, 60/1 | B08 (frames 500–1795) |
| `f2_overlay` | 60 Enter, 150 F2, 200–240 D held, 270 J, 330 J, 420 K | 900 | identical, 900 lines | 900 frames, 15:00 | 900, 3840x2160, 60/1 | B21 held frame 560 (Rivet REWIND 0.95, "retreating until wind 90") |
| `front_door` (take 2) | 150 Enter, 240 F3, 255–300 D held, 320 J, 380 J, 450 K, 560–700 S held, 780 Esc, 960 Down, 1020 Enter (Restart round), 1230 Esc, 1290 Down, 1320 Down, 1380 Enter (Quit to title) | 1560 | identical, 1560 lines (trial v2) | **1332 frames, 22:12** (see below) | 1560, 3840x2160, 60/1 | B20 (frames 240–779, then HELD FRAME of 779); held frames B05 (395), B07 (800), B11 (620) |

Every take printed `FILM <take> PASS` for its expected states, apart from the front_door purity check described below.

## What the footage shows (from the logs)

- **front_door:** title ("No best yet") → round intro → F3 on at frame 240.
  - Bolt walks in (255–300). Rivet jabs Bolt repeatedly. Bolt's J at 380 lands (Rivet HURT, hp 93 at frame 395).
  - Bolt and Rivet both rewind (560–700). Esc at 780 opens the pause menu with Resume focused. Down moves focus to Restart round. Enter at 1020 restarts the round.
  - Esc at 1230, then Down, Down to Quit to title, then Enter: back to the title.
  - There is no whiffed jab in this take. B20's "5 / 6 / 10 ticks" card cites TEST-REPORT A10, not the footage.
- **prop_room:** the room opens at 150. The key is asleep on the lid from frame 206. Space at 1000 drops it again, and it is asleep again after frame 1054.
- **f2_overlay:** Rivet presses Bolt with jabs and a cutlass, runs low on wind, then walks away and rewinds (from about frame 540).

## Problems found, and what was done

1. **front_door take 1: rejected.**
   - The windowed run left the title at frame 134, 16 frames before the scripted Enter at 150. The headless trial stays on the title until 150.
   - Movie Maker reported 1378 frames for 1560 PNGs.
   - A real click or key on the always-on-top window is the likely cause. Since the label would then be false, the take was not used. Its log is kept as `evidence/capture/front_door-take1-REJECTED-log.txt`.
2. **Purity check added to the driver** (after take 1).
   - The driver now counts every input event the window receives, compares key events with its own schedule, and lists anything else. Any extra key or mouse button fails the case.
   - Verified headless: 28 sent, 28 received, nothing foreign (`evidence/capture/front_door-headless-trial-v2-log.txt`).
3. **front_door take 2: used, with this disclosure.**
   - The driver reports `sent_keys 28 got_keys 40`: twelve **CapsLock** events at frames 1173–1184, plus mouse motion. The case therefore prints FAIL on `pure_input`. Probably the machine's user typing while the capture ran.
   - CapsLock is bound to no action, and the whole 1560-line state log is identical to the headless trial. So no game state was changed.
   - Every frame the film uses (240–800) comes before frame 1173.
   - Mouse motion leaves no mark in the frames used: the pause-menu still shows only keyboard focus (Resume), and the 1560 PNGs were checked for repeats.
     - The only runs of identical frames are the static screens, and each matches the schedule exactly: title 0–150, intro 152–228, pause 781–960 and 961–1020, intro 1022–1098, pause 1231–1380, title 1382–1559.
     - No frame of the fight (229–780) repeats.
4. **Movie Maker's summary line** says 1332 frames for take 2, although 1560 PNGs were written and decode, and the log has 1560 lines.
   - CLAUDE.md asks for the summary to report the full count. For take 2 it does not.
   - The cause is not determined. Both front_door takes that received outside input show a short count, while the two clean takes report exact counts.
   - Recorded for Tharun's review. A third take could be made on an idle machine if wanted.

## Hashes (`evidence/capture/captures.sha256`)

| File | SHA-256 |
|---|---|
| `capture/prop_room-4k60.mp4` | `91f5fc94583a93c3de8c22cd33d43a26a073dc29c46aa85ce8a11de36928e516` |
| `capture/f2_overlay-4k60.mp4` | `51e2f479617aecfbc93d5456da093d33f98fcd99e0b5a657784169a38aa82b21` |
| `capture/front_door-4k60.mp4` (take 2) | `003fa09ff21dada3d7e76402327fe151f8fe44fd4a28e697c17b8a0d00042c8e` |
| `media/stills/B05.jpg` (front_door 395) | `9edcffff04818ced1f738d3f11f00cab42ba1a691740b9f3baeedf43532efc36` |
| `media/stills/B07.jpg` (front_door 800) | `27ab4783c5dbfc11f94492e89b2a9a38110df21faea240894536510fbc804100` |
| `media/stills/B11.jpg` (front_door 620) | `f26d2a8bc9cb0633201ec8dd9565b91bdffe3b8d52a894e50f9613baa04814dd` |
| `media/stills/B21.jpg` (f2_overlay 560) | `ff42b7dd4b0ad92b5316fcf51f5e51fcd67c87180146d8bd8fc9412644962d19` |

Contact sheets: `_qc/capture/prop_room-sheet.png`, `_qc/capture/f2_overlay-sheet.png`, `_qc/capture/front_door-sheet.png`.
