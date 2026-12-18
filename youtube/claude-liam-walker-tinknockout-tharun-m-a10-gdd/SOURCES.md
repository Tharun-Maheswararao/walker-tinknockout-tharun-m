# SOURCES.md — Film 2, "Tin Knockout, the Design Contract"

Reel: `youtube/claude-liam-walker-tinknockout-tharun-m-a10-gdd/`. Game source shown: `2c48f55`. Documents read at `e29ac3c`.

## Who did what

- **Tharun Maheswararao:** the game, its design decisions (revisions 1A and 1B, the A10 scope, the A8 pitch), and the
  choice of the five Supervisory Capacity moments (Claude drafted them; Tharun approved them, with the whole narration,
  as is on 2026-12-17). Tharun has not yet watched this film or done any A10 human check.
- **Claude (Opus 5.5, Claude Code):** the narration, the beat sheet, the capture driver and captures, the evidence
  panels, the footage composites, every record in this folder, and the QC review in `_qc/` (Claude's, not a human's).
- **Liam's voice:** Kokoro-82M (`kokoro-onnx` 0.6.1, model `kokoro-v1.0.onnx`, voice `am_onyx`), run locally. AI
  text-to-speech; credited on screen in B34.

## What appears on screen

| Material | Origin | Licence / terms | Beats |
|---|---|---|---|
| GDD.md excerpts and figures (`roster.svg`, `shop-map.svg`, `architecture.svg`, `style-this-not-that.png`) | this repository, `e29ac3c`; figures by Claude in earlier assignments, generated sprites as SOURCES.md (repo root) records | the project's own | B02–B18, B25, B26, B30, B31 |
| A2 storyboard contact sheet | `design/storyboard/contact-sheet.png` at `e29ac3c` | the project's own | B10 |
| Game footage and held frames | Movie Maker captures of the game at `2c48f55`, scripted input (CAPTURE.md) | the project's own; game assets as the repository SOURCES.md records | B05, B07, B08, B11, B20, B21 |
| Code panels | `git show 2c48f55:<path>`, never retyped | the project's own | B19, B21, B23, B24, B27, B28 |
| Evidence panels (README ledger, audit log, JSON probe, export logs) | `_tools/make_panels.py`, read from Git at `e29ac3c` | the project's own | B18, B22, B29, B30 |
| Fonts | EB Garamond, Inter, PT Mono (SIL Open Font License, `_brutalist/runtime/fonts/*/OFL.txt`) | as named | all |
| Scene components | Brutalist toolkit (course-provided), Remotion 4 | course terms; Remotion licence | all |

## Tools

Godot 4.7.2.stable.official.ed1daf0bf (Movie Maker), FFmpeg 9.0.2, Pillow 10.4.0, Remotion 4 (via the Brutalist
toolkit), kokoro-onnx 0.6.1. No paid service was used, and nothing was uploaded.

## Facts

Every number in the narration is checked in FACTCHECK.md against a file at a named revision. GDD coverage is in
GDD-COVERAGE.md and `gdd-evidence.json`.
