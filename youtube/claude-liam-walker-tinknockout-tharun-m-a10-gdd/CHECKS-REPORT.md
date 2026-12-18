# CHECKS-REPORT.md — Film 2 (godot-gdd, walker)

Written by Claude (Opus 5.5) on 2026-12-18. Every result below is from a command run in this session. This
is Claude's review of the master, not a human's: **Tharun has not watched the film yet.**

## The master

| Field | Value |
|---|---|
| File | `exports/landscape/claude-liam-walker-tinknockout-tharun-m-a10-gdd.mp4` (gitignored) |
| SHA-256 | `abb76fc417c3d3f5e68fcfd923b9683aac5e24345996e8c5b20b4f0b8a9f8698` |
| Size | 61,214,102 bytes |
| Duration | 744.433 s (12:24.4); narration timeline 743.85 s |
| Video | H.264, 3840×2160, 30 fps |
| Audio | AAC, 48 kHz, stereo |
| Built by | `PATH=$PWD/.venv/bin:$PATH ./art final REEL --height 2160 --fps 30 --out REEL/exports/landscape` (toolkit `_brutalist`), exit 0 |
| Toolkit stamp | `exports/landscape/…verified.json` (status, sha256, duration, input hashes) |

## Scope held

- Repository HEAD `e29ac3c`; `git diff --quiet 2c48f55 HEAD -- godot teach scripts` → no difference.
- `GDD.md` SHA-256 `a4636abe…ecb64`, unchanged from the hash in `evidence/gdd-sha256.txt`.
- No file outside this reel folder was written. Nothing was committed, pushed or uploaded. No paid service was used.
- The captures ran with `HOME=…/scratch-home-film2`. That folder holds no save file, and no save file was written to the real `user://` folder.
- Untracked files that Git would pick up in this folder: 81 files, 14.2 MB in all, the largest 5.8 MB (`_qc/master-contact.png`). The MP4s, PNG frames, audio and the 4K review frames are under ignored paths (`exports/`, `media/`, `mp3/`, `capture/`, `_qc/master/`, `_qc/frames/`).
- Noticed, not mine: untracked `logs/godot_*_60fps.log` files at the repository root (from `scripts/run-test.sh` runs). This session did not run that wrapper and did not touch them.

## The three final runs

1. **Render 1: refused by GATE T (typography), 9 beats** (`TYPECHECK.md` at that time):
   - B05, B07, B10, B11, B12, B14, B16 and B21 failed on text **inside the embedded real images**: game HUD and overlay text in the Movie Maker frames, and labels in the GDD figures read from Git. That is diegetic text, not film type.
   - B11 and B13 also failed min-size on one word: the all-caps "EMPTY" in a card is 39 px tall at 4K, under the 41 px floor; mixed-case words in the same card pass.
   - Fixes:
     - (a) In those two cards, "EMPTY" became "Empty" (card text only; the GDD excerpts are unchanged). B11 and B13 were re-rendered.
     - (b) As the A9 reel did, every beat that embeds a real image is typed `STILL`: B05, B07, B09, B10, B11, B12, B14, B16, B18, B21 and B30, plus the footage beats B08 and B20, which already were. GATE T skips STILL beats. Each carries `shot.typecheck` naming its image and mask.
     - (c) The film's own type on those beats is still checked by `_tools/selfcheck.py` (see below).
2. **Render 2: refused by GATE V (`final_frame_check.py`): B22 low-contrast, 2 MAJOR** (`_qc/REPORT-render2-gateV.md`, `_qc/final-render2-REFUSED.log`).
   - The whole-frame average-ink measure counts the panel outline, the card borders and the tinted highlight rows as "ink", which gives 0.24 against a 0.30 floor. All text on B22 is dark ink.
   - Fix: the toolkit's documented contract, `qc.contrast_regions` with a written `contrast_reason`, declaring 12 regions: every text line and each card's text.
   - Every region passes at 2, 15, 50, 85 and 97 % of the beat. Regions are in `_tools/build_sheet.py` (`B22_REGIONS`).
3. **Render 3: exit 0.**
   - GATE T: PASS.
   - GATE V (`_qc/REPORT.md`): 72 frames sampled, BLOCKER 0, MAJOR 0, with the regional check declared for B22.
   - Slots: 36/36 filled.

## Checks

| Check | Result | Record |
|---|---|---|
| `./art godot-gdd --check REEL --gdd GDD.md` | PASS: 12 sections, 20 excerpts, 9 evidence files ("structural coverage only") | rerun after the last sheet rebuild |
| GATE T (in `art final`) | PASS | `TYPECHECK.md` |
| GATE T's functions on the STILL beats, real images masked, no pattern exemptions | 0 FAILs: 13 beats × 3 points (20/50/97 %) × 5 checks | `_qc/SELFCHECK.md`, `_tools/selfcheck.py` |
| GATE V (in `art final`) | clean, 72 frames | `_qc/REPORT.md` |
| Probe, per-beat audio, outro tail, full decode (`_tools/review_master.py`) | see below | `_qc/review_master.log`, `_qc/master/` (ignored) |
| Frame review | 1,489 frames at 2 fps in 50 sheets of 6×5, all viewed by Claude; 4K frames at 15/50/92 % of each beat | `_qc/master/frames2fps-NN.png` (ignored) |

- **Audio, per beat:**
  - Mean −26.7 to −27.9 dB in every one of the 36 beats.
  - Peaks −2.9 dB at the loudest (B06, B21, B26); no clipping.
  - Outro tail, last 0.85 s: max −51.2 dB (silent).
- **Full decode:** no errors.
- **Masks used by the selfcheck** (4K px):
  - Image boards: the image container `[1676, 545, 3629, 1285]`.
  - B21: the game image `[2104, 782, 3562, 1690]`, detected inside the asset panel.
  - Footage: the video rect `[200, 400, 2760, 1840]`.
  - Claude drew these boxes on frames and looked: they cover only the images.

## What Claude saw in the frames

- **Order and timing.** All 36 beats appear in order with no black, blank or torn frames. Cards and code lines light in the order of the narration's anchor words.
- **Bookends.** The opening typing beat and the Verdict, capacities and Your Turn cards animate in from a blank card over their first few frames, by design. The outro card ends the film.
- **B20 (footage).** It plays 9.0 s of real-speed capture, then holds the last frame for 10.71 s under a "HELD FRAME" badge.
- **Labels.** "SCRIPTED INPUT" and "REAL SPEED" are visible on both footage beats. Every held or reconstructed image says so on screen.
- **B33 heading.** It reads "FIVE SUPERVISORY CAPACITIES · Claude's drafts, approved by Tharun".
- **Not judged here.**
  - Pronunciation, pacing and whether the voice suits the film: that needs a listen.
  - Whether the GDD excerpts' markdown asterisks (shown verbatim, e.g. `**1.5× damage**`) read well on screen.

## What Tharun must still watch or decide

Nothing below is done by this film; each is Tharun's.

1. **Watch the film end to end** (12:24), and listen to the narration. In it, Claude speaks for the film; Tharun's own judgements are marked ⟨TH⟩ in SCRIPT.md.
2. All human checks owed in the A10 records: A10-4 to A10-13, including the two the film shows as pending:
   - A10-10, the exported build played by hand;
   - A10-13, the overlay's readability in play.
   The film never says any of them was done.
3. Confirm or reject brief revisions 1C, 1D, 2 and 3 ("Tharun to confirm" on screen). Answer R6's open question: should a low-wind Rivet step in toward a defenceless Bolt just out of reach?
4. The FRICTIONAL "Mine:" lines, which are still blank.
5. Two GDD self-contradictions the film shows, both Tharun's to fix or keep:
   - the header (v1.0, GL Compatibility) against the v2.0 body and Forward+;
   - §3's "resume only" against the built pause menu.
6. The `app-inspection.txt` citation covers the earlier zip, not the final one. The film uses its own zip check (`evidence/export-final-zip-check.txt`).
7. The front_door capture (take 2):
   - 12 CapsLock events at frames 1173–1184 and some mouse motion were not scripted, and Movie Maker reported 1332 of 1560 frames.
   - The film uses frames 240–800 only, before any foreign event, and the state log matches the headless trial line for line.
   - Re-capturing on an idle machine is optional (`CAPTURE.md`).
8. B20's 10.7 s held frame: accept it, or shorten the narration of B20 in a v2 script.
