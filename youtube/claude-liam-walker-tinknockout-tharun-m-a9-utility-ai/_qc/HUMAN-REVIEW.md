# _qc/HUMAN-REVIEW.md — review of the actual master (by eye and by measurement)

Reviewer: Claude Code (agent), not a human. Tharun has not watched the master yet. `_qc/REPORT.md` is GATE V's own output and is overwritten on each run.

Master: `exports/landscape/claude-liam-walker-tinknockout-tharun-m-a9-utility-ai.mp4` (not in Git)
SHA-256 `2a5b7554ff29800bf8b3b643091537e1b5c71f03f9a5a2a3ff1e2c8ced51196d` · 573.3 s (9:33) · 3840×2160 H.264
30 fps + AAC 48 kHz stereo · receipt `….verified.json` status `ready`, hash matches the file.
Game and teaching code: revision 1561260 (asserted unchanged by `_tools/build_sheet.py`). Narration: SCRIPT.md v1, AI-written, approved by Tharun as is (2026-12-12).

## Gates (final run, 2026-12-12)

| Gate | Result |
|---|---|
| `./art godot-waikthrough --check` (before the build, after the beat sheet, after the master) | PASS |
| GATE T (`type_check.py`, TYPECHECK.md) | PASS, 22 beats, 0 FAILs |
| Masked self-check on the composites (`_tools/selfcheck.py`, `_qc/SELFCHECK.md`) | 0 FAILs |
| GATE V (`final_frame_check.py`, `_qc/REPORT.md`) | 44 frames, 0 BLOCKER, 0 MAJOR |
| Audio (`_tools/review_master.py`, `_qc/master-review.log`) | per-beat mean −26.9 to −28.0 dB, max peak −3.1 dB; outro tail (last 0.85 s) −52.1 dB; full decode no errors; timeline 572.96 s |
| Capture provenance | all six capture MP4 SHA-256 values found in CAPTURE.md |

## Findings and fixes during the build

1. **GATE V refused the final render twice**, both for B01 underfill (26 %, then 54 %; minimum 55 %). Fixed by
   setting the writer text on three lines at 150 px, line spacing 2.35. Third render: 0 BLOCKER, 0 MAJOR. No gate was
   disabled or changed. Logs: `_qc-final-render1-REFUSED.log`, `_qc-final-render2-REFUSED.log` (reel folder).
2. **Masked self-check** first failed 8 times in B11/B12: the held game frames were not masked as images. Registered
   their rectangles; 0 FAILs.
3. **B07:** the walk clip ends at frame 590 (no frame 591); the segment now ends at 590 and the cut moved to the
   narration anchor "his wind is twenty-three". B09's last segment is cut only by the end of the beat.
4. **B02, B03, B14, B16, B17:** code overflowed into the footer or labels overlapped; excerpts narrowed, B16 diff
   wrapped into two columns, B17 split into a labelled excerpt plus separate terminals. Lato Bold has no "→"; replaced
   with "to".
5. `remotion_scenes.py --only` takes one beat id; each Remotion beat was rendered in its own call.

## Inspected on the master (`_qc/master-contact.png`, `_qc/master/` at 15/50/92 % of every beat)

* All 22 beats present and in order: ask (B00), writer (B01), Explain B02–B04, Show B05–B13, Try B14–B17,
  what the checks prove (B18), verdict (B19), your turn (B20), outro (B21).
* Gameplay beats: every one is labelled MOVIE MAKER CAPTURE · SCRIPTED INPUT with revision and capture file; every
  held frame says HELD FRAME with its FIGHT tick and movie frame. The zoomed F2 overlay matches the in-game overlay
  in the same frame (checked B05–B08, B10, B13).
* B13 at full size: tick 771 (frame 881), jab 0.60, ~cutlass 0.59, ties 1, readout matches; the input strip shows
  Bolt's only input (A held 423–462, D held 614–653).
* B10: the old revision's panel says its start values were SET by the driver at frame 33 (ce488bd has no scenario
  flag); the new side shows the same key events. At tick 65 the new overlay shows choice IDLE with all scores 0 while
  Rivet is in JAB — the brain scores nothing during a committed attack; both values come from the game, not the film.
* Code panels say SOURCE VIEW · verbatim at 1561260 (or ce488bd for the old brain) with path and lines.
* Terminal output panels say RECORDED OUTPUT with the evidence file.
* Nothing in the film shows a learner; B19 item 5 says "NOT TESTED whether it teaches: no tryout".

## Not checked

* Lip-sync is not applicable (no presenter); narration-to-picture sync was checked only at the cue anchors, not by
  watching the whole film at speed. Tharun's own watch is the remaining check.
