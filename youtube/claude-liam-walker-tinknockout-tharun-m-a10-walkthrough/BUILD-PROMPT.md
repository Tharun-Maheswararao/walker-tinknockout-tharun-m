# BUILD-PROMPT.md — how this reel is produced (paste-ready)

Skill: course-provided Brutalist `godot-waikthrough` (`_brutalist/skills/make/godot-waikthrough/SKILL.md`) with the `walker` modifier: ai-explainer bookends, a gameplay body from real captures, verdict, Your Turn, and the OUTRO-LOCK card. Modelled on the A9 film's tools (`../claude-liam-walker-tinknockout-tharun-m-a9-utility-ai/_tools/`).

```text
godot-waikthrough walker /Users/tharunmaheswararao/Documents/csye7270/walker-tinknockout-tharun-m
Reel: youtube/claude-liam-walker-tinknockout-tharun-m-a10-walkthrough  ·  game source 2c48f55
Never edit godot/, teach/, scripts/ or any document outside this reel. Never touch the real save: every run uses
HOME=/Users/tharunmaheswararao/Documents/csye7270/scratch-home-film1. No commit, tag, push, upload or publish.
Narration: SCRIPT.md, Claude-drafted, approved by Tharun as drafted (2026-12-18).
```

## Order of operations (REEL = the reel folder; toolkit commands from `_brutalist/`)

1. Captures, as CAPTURE.md describes: windowed Movie Maker runs of the autoload driver `_tools/film_a10_play.gd` on a `git archive 2c48f55` copy, with `--resolution 3840x2160 --disable-vsync --always-on-top --write-movie … --fixed-fps 60`, through `_tools/capture.sh` (and `_tools/capture_final.sh`, which retakes until the foreign-input guard and Movie Maker's summary both pass). The export take is `_tools/capture_export.sh`: the exported app with a 4K `override.cfg`, no input. Each take was first run headless (`_tools/trial.sh`). `_tools/encode.sh` writes `capture/<take>-4k60.mp4` (gitignored); hashes in CAPTURE.md. The PNG frames and WAVs stay in the scratch folder named in `_tools/make_media.py` (`FRAMES`).
2. `python3 REEL/_tools/make_coverage.py`, then `./art godot-waikthrough --check REEL`.
3. `python3 REEL/_tools/build_sheet.py`: writes `beat_sheet.json`; narration read verbatim from SCRIPT.md; asserts `godot`, `teach`, `scripts` equal `2c48f55`; every frame number from the take logs (`_tools/takes.py`).
4. `.venv/bin/python3 runtime/scripts/generate_audio_kokoro.py REEL` (Kokoro `am_onyx`, local, $0), then `python3 REEL/_tools/patch_timing.py` (cue times; voice kept as `mp3/beat-Bxx.voice.mp3`; OUTRO-LOCK 1.0 s tail on B17).
5. `python3 runtime/scripts/remotion_scenes.py REEL --only <beat>` for B00, B01, B15, B16, B17, one beat per call.
6. `python3 REEL/_tools/make_media.py all`: gameplay beats B02–B14 at real speed from the Movie Maker PNGs, labelled held frames, readouts from the take logs, and the game-sound bed mixed into `mp3/beat-Bxx.mp3` (levels in `_qc/audio-mix.json`). Every media file has exactly ceil(duration × 30) frames.
7. `.venv/bin/python REEL/_tools/selfcheck.py`: GATE T's pixel checks on the composites, game images masked → `_qc/SELFCHECK.md`.
8. `python3 REEL/_tools/make_shotlist.py`, then `./art godot-waikthrough --check REEL` again.
9. `./art final REEL --height 2160 --fps 30 --out REEL/exports/landscape`, then `./art godot-waikthrough --check REEL`.
10. QC on the master: `python3 REEL/_tools/review_master.py <master>`, the toolkit's `master_check.py`, `loudness_check.py`, `sharpness_check.py`, `bookend_check.py`, and the frame-by-frame comparison in `_qc/REPORT.md`. Tharun watches the export.
