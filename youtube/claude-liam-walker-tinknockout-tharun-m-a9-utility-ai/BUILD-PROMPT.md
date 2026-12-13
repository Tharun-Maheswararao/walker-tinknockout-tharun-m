# BUILD-PROMPT.md — how this reel is produced (paste-ready)

Skill: course-provided Brutalist `godot-waikthrough` with the `walker` modifier, using the ai-explainer bookends and the OUTRO-LOCK card. The show-tell skill was not in this checkout, so Explain uses the ai-explainer chassis (Tharun's decision, `evidence/a9/film-plan.md`). Modelled on the A7 film's tools (`../claude-liam-walker-tinknockout-tharun-m-a7-animation/`).

```text
godot-waikthrough walker /Users/tharunmaheswararao/Documents/csye7270/walker-tinknockout-tharun-m
Reel: youtube/claude-liam-walker-tinknockout-tharun-m-a9-utility-ai  ·  game and teaching code 1561260
Never edit godot/, teach/, scripts/, CHANGE-BRIEF, TEST-REPORT, FRICTIONAL, SOURCES, README or CLAUDE.md.
No commit, tag, push, upload or publish without Tharun's approval. Narration: SCRIPT.md, approved by Tharun.
```

## Order of operations (REEL = the reel folder; toolkit commands from `_brutalist/`)

1. Captures: as CAPTURE.md describes. Six windowed Movie Maker runs of `_tools/film_a9_play.gd` on `git archive` copies (`1561260`, and `ce488bd` for close_old), with `--fixed-fps 60 --disable-vsync --always-on-top`. Each was first run headless as a trial, and every summary reported the full frame count. The PNG frames stay in the scratch folder named in `make_media.py` (`FRAMES`). The encodes are `capture/<take>-4k60.mp4`; they are gitignored and their hashes are in CAPTURE.md.
2. `./art godot-waikthrough --check REEL`: checks coverage.json against the captures.
3. `python3 REEL/_tools/build_sheet.py`: writes `beat_sheet.json`, with the narration read from SCRIPT.md and the code asserted equal to `1561260`.
4. `.venv/bin/python runtime/scripts/generate_audio_kokoro.py REEL` (Kokoro `am_onyx`), then `python3 REEL/_tools/patch_timing.py`.
5. `.venv/bin/python runtime/scripts/remotion_scenes.py REEL --only <beat>` for B00, B01, B19, B20 and B21, one beat per call (`--only` takes a single id), with `.venv/bin` first on PATH.
6. `python3 REEL/_tools/make_media.py all`: builds B02–B18. Every quotation is checked by `Q()`, and code is read from git.
7. `.venv/bin/python REEL/_tools/selfcheck.py`: runs the GATE T functions on the composites, with the real images masked, and writes `_qc/SELFCHECK.md`.
8. `python3 REEL/_tools/make_shotlist.py`, then `./art godot-waikthrough --check REEL` again.
9. `./art final REEL --height 2160 --fps 30 --out REEL/exports/landscape`.
10. `python3 REEL/_tools/review_master.py <master>`. Look at the frames, then write `_qc/HUMAN-REVIEW.md`. Tharun watches the export.
