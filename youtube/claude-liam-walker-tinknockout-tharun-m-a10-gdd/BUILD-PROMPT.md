# BUILD-PROMPT.md — how this reel is produced (paste-ready)

Skill: course-provided Brutalist `godot-gdd` with the `walker` modifier (bookends: ask, BLUF, body, verdict, Your Turn, OUTRO-LOCK card).
Modelled on the A9 film's tools (`../claude-liam-walker-tinknockout-tharun-m-a9-utility-ai/_tools/`).

```text
godot-gdd walker /Users/tharunmaheswararao/Documents/csye7270/walker-tinknockout-tharun-m --gdd GDD.md
Reel: youtube/claude-liam-walker-tinknockout-tharun-m-a10-gdd  ·  game source 2c48f55  ·  documents e29ac3c
Never edit godot/, teach/, scripts/, GDD.md or any document outside the reel folder. No commit, tag, push or upload.
Captures: Movie Maker 4K, --fixed-fps 60 --disable-vsync --always-on-top, scripted input, HOME=../scratch-home-film2.
Narration: SCRIPT.md (Claude), approved by Tharun as is on 2026-12-17. Voice: Kokoro am_onyx, local.
```

## Order of operations (REEL = the reel folder; toolkit commands from `_brutalist/`)

1. Captures, as CAPTURE.md describes: three windowed Movie Maker runs of `_tools/film_a10_play.gd` on a `git archive 2c48f55 godot` copy (window override 3840x2160 in the copy only), each first run headless as a trial. PNG frames stay in the scratch folder; the encodes are `capture/<take>-4k60.mp4` (gitignored), hashed in CAPTURE.md.
2. `python3 REEL/_tools/make_panels.py`: the four evidence panels, read from Git at e29ac3c, into `media/panels/`.
3. `python3 REEL/_tools/build_sheet.py`: `beat_sheet.json` and `gdd-evidence.json`; narration from SCRIPT.md, excerpts from `git show e29ac3c:GDD.md` (hash asserted), code from `git show 2c48f55:…` (game source asserted unchanged at HEAD).
4. `./art godot-gdd --check REEL --gdd ../walker-tinknockout-tharun-m/GDD.md`.
5. `.venv/bin/python runtime/scripts/generate_audio_kokoro.py REEL`, then `python3 REEL/_tools/patch_timing.py`.
6. `python3 REEL/_tools/make_footage.py`: B08 and B20 from the captures, normal speed, labelled SCRIPTED INPUT.
7. `python3 REEL/_tools/build_sheet.py --embed`, then `PATH=.venv/bin:$PATH .venv/bin/python runtime/scripts/remotion_scenes.py REEL --only <beat>` for every Remotion beat, one at a time; then `build_sheet.py --compact`.
8. `.venv/bin/python REEL/_tools/selfcheck.py`: GATE T's own functions on the STILL-typed beats (those embedding a real image) with the image masked, into `_qc/SELFCHECK.md`; must report 0 FAILs. `./art godot-gdd --check …` again, then `PATH=$PWD/.venv/bin:$PATH ./art final REEL --height 2160 --fps 30 --out REEL/exports/landscape`. A rebuild of the sheet drops the footage fields, so after any `build_sheet.py` run, rerun `patch_timing.py` and `make_footage.py` before the final.
9. QC: `.venv/bin/python REEL/_tools/review_master.py <master.mp4>` (probe, per-beat audio, outro tail, full decode, 2 fps sheets), the sheets read by Claude; `_tools/make_shotlist.py`. Results and the three final runs (two refusals and their fixes) are in `CHECKS-REPORT.md`; `_qc/REPORT.md` is GATE V's. That is Claude's review, not a human's. Tharun watches the export.
