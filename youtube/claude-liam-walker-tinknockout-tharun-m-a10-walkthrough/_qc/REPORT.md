# _qc/REPORT.md — QC of the Film 1 master (2026-12-18)

**Master:** `exports/landscape/claude-liam-walker-tinknockout-tharun-m-a10-walkthrough.mp4` (gitignored)
SHA-256 `f5712bf9cf53229deb5d5a9afa3964ff1268f2a1613331c1d14b62f68e4d169b` · 403.1 s (6:43.1) · 3840×2160 · H.264 yuv420p 30 fps · 12,093 frames · AAC 48 kHz stereo · 76 MB.
Game source shown: `2c48f55` (build_id 873ac08c…). Narration: Claude, approved by Tharun as drafted 2026-12-18. **Tharun has not watched this film.**

A first master (sha256 `9a7feaa5…`) was superseded: QC found that B01's correction never played (see FACTCHECK.md, "Render-time fix, B01").

| Check | Result | Record |
|---|---|---|
| `./art godot-waikthrough --check` before and after the final | PASS (37 implemented, 6 planned, 7 captures at 3840×2160) | `walkthrough-check.json`, `walkthrough-check-pre-final.json` |
| GATE T (type check, inside `./art final`) | PASS | `../TYPECHECK.md`, `final.log` |
| GATE T functions on the composites, game images masked | 0 FAILs | `SELFCHECK.md` |
| Every media file's frame count = ceil(duration × 30); compositor slot ratio | all 18 equal; every ratio 1.000000; no retime, slow-down or centre-cut lines in `final.log` | `final.log`; B13 needed a stream-copy remux (identical decoded frames) to fix a last-packet duration, logged in `make-media.log` |
| **Frame by frame:** all 12,093 master frames against the frame the beat sheet places there (concatenated media, 1920×1080 PSNR) | 12,093 compared = 12,093 expected; **0 frames below 30 dB**; lowest beat minimum 38.3 dB (B00) | `frame-compare.json`, `frame-compare.log` |
| Audio against each beat's audio file | correlation ≥ 0.989 in every beat, lag 0 ms | `frame-compare.json` |
| `master_check.py` | PASS 3840×2160 30 fps yuv420p h264 403.1 s | `toolkit-checks.log` |
| `loudness_check.py` | PASS −24.92 LUFS, true peak −3.09 dBTP, no silent beat | `toolkit-checks.log` |
| `sharpness_check.py` | PASS, 18 beats, median LV 610.3 (run through a temporary link `mp4/<slug>.mp4`, removed) | `toolkit-checks.log` |
| `bookend_check.py` | PASS, four bookends | `toolkit-checks.log` |
| Outro | exact title, @NikBearBrown, mascot, spoken "<title>. At Nik Bear Brown.", last 0.85 s at −91 dB, no game sound | `master-review.log`, `stills/master-outro.png` |
| Full decode | no errors | `master-review.log` |

## Frames looked at (by Claude)
Contact sheet of every beat (`master-contact.png`); 1 fps tiles of B00, B01, B15 (`stills/*-grid.png`) and of B03, B09's game view (`stills/*-scan.png`); full frames of B01's end, B06, B08, B11, B12, B13's N key, B14, the outro (`stills/`). Seen: the reconstructed-prompt label; "everyone" struck and corrected to "this Mac only"; every gameplay beat labelled SCRIPTED INPUT, not a playtest, with the source revision and scratch save folder; REAL SPEED / HELD FRAME / REPLAY / EXCERPT labels; MUSIC OFF (M) and EFFECTS OFF (N) in-game; the K.O. → NEW BEST → title → Quit sequence; the export panel; the verdict lines; the Your Turn credits with the approval line. No text past the right margin (checked in code on every distinct composite frame).

## Per beat
| Beat | master frames | min PSNR dB | frames < 30 dB | audio corr | lag ms |
|---|---|---|---|---|---|
| B00 | 0–526 | 38.32 | 0 | 0.9998 | 0.0 |
| B01 | 527–1153 | 61.87 | 0 | 0.9906 | 0.0 |
| B02 | 1154–1751 | 60.39 | 0 | 0.9916 | 0.0 |
| B03 | 1752–2850 | 57.4 | 0 | 0.9998 | 0.0 |
| B04 | 2851–3416 | 55.2 | 0 | 0.991 | 0.0 |
| B05 | 3417–4096 | 54.5 | 0 | 0.9998 | 0.0 |
| B06 | 4097–5241 | 53.95 | 0 | 0.9904 | 0.0 |
| B07 | 5242–5786 | 56.18 | 0 | 0.9911 | 0.0 |
| B08 | 5787–6668 | 54.29 | 0 | 0.9998 | 0.0 |
| B09 | 6669–7236 | 53.88 | 0 | 0.9998 | 0.0 |
| B10 | 7237–7547 | 57.91 | 0 | 0.9889 | 0.0 |
| B11 | 7548–8492 | 57.29 | 0 | 0.9999 | 0.0 |
| B12 | 8493–9382 | 53.75 | 0 | 0.9999 | 0.0 |
| B13 | 9383–10175 | 54.17 | 0 | 0.991 | 0.0 |
| B14 | 10176–10657 | 55.78 | 0 | 0.9998 | 0.0 |
| B15 | 10658–11528 | 60.64 | 0 | 0.9914 | 0.0 |
| B16 | 11529–11950 | 63.56 | 0 | 0.9998 | 0.0 |
| B17 | 11951–12092 | 66.86 | 0 | 0.9897 | 0.0 |

## Limitations to know before watching
- **76 % of gameplay-beat frames are labelled HELD FRAMEs** (7263 held, 2241 real speed). The rule is real speed, never slowed; the narration is longer than the action it describes, so each segment plays once and then holds its last frame until the next spoken cue.
- The F1/F2 overlays persist over the title; the F2 panel covers the centre banners (B07 says so). The corrupt-save warning runs off both edges and shows the macOS user name (Tharun's ⟨TH⟩ choice: kept as captured). The best-time line touches the bottom of the Quit button. These are the game as captured at `2c48f55`, not film defects.
- B13: game sound is raised to 8 LU under the narration for the mute keys, not "full, narration paused" as SCRIPT.md's on-screen note said (deviation in SHOTLIST.md and FACTCHECK.md).
- B14 shows the exported app launching with no input, through a 4K `override.cfg` (binary and pack unchanged). It is not Tharun's play check (TEST-REPORT A10-10).
- `extras` was captured before the foreign-input guard existed (CAPTURE.md); it matches its headless trial exactly.
- No captions (none requested). No Short.
