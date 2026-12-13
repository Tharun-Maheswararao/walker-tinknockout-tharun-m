# FACTCHECK.md — every spoken and on-screen claim, with its source

**Spoken claims:** every number and claim in the narration has a source row in SCRIPT.md's fact table for its beat (B00–B21). The narration in `beat_sheet.json` is read verbatim from SCRIPT.md by `_tools/build_sheet.py`, so the two cannot differ. SCRIPT.md v1 was written by Claude and approved by Tharun as is on 2026-12-12.

**How the on-screen material is verified:**
- **Code:** `_tools/build_sheet.py` asserts that `godot/`, `teach/starter/`, `teach/solution/` and `scripts/` in the working tree are identical to `1561260`. `_tools/make_media.py` reads every code panel from `git show 1561260:<path>`. The old brain (B02) is read from `git show ce488bd:godot/fighter/rivet_brain.gd`.
- **Quotations:** every quotation from a document goes through `Q()`, which asserts it is verbatim in that file at `76a2d12`. Normalisation: `*`, `**` and backticks removed, whitespace collapsed; `…` separates verbatim parts. The quoted files are CHANGE-BRIEF.md (B04), TEST-REPORT.md (B10), teach/REPORT.md (B17), `evidence/a9/film-sources-check.md` (B02) and `challenge_v2_check.md` (B17).
- **Terminal and diff panels:** the recorded files in `evidence/runs/` (B15–B17) are shown line for line. The one shortened panel is labelled "excerpt".
- **Game frames:** frames come from the six Movie Maker captures (CAPTURE.md). Every readout value (tick, state, choice, wind, gap, pop_cd, retreating, Bolt) is parsed from that take's per-tick log. Score bars in B02 and B03 are drawn from logged values: long_range_pop tick 0, and natural_tie tick 771.
- **Real speed:** at 30 fps the film shows every second frame of a 60 fps capture. A frame held past its segment is labelled HELD FRAME with its tick. B08's second pass and B13's first excerpt are labelled REPLAY.

## On-screen claims beyond the narration

| Beat | Claim on screen | Source / verification |
|---|---|---|
| B02 | the old chain, lines 26–43 | `git show ce488bd:godot/fighter/rivet_brain.gd` |
| B02 | S2: "modeled on the Infinite Axis Utility System" | `film-sources-check.md` S2 row, quoting Lewis, *Game AI Pro 3* ch. 13 §13.1 (`Q()`) |
| B02 | T2 and T3 credited "overview only" | `film-sources-check.md` (GDC Vault overviews; talks not watched) |
| B03 | linear(wind, 22, 60) and inverse(wind, 0, 50) curves | `utility_curves.gd:7-12`; the parameters of `rivet_brain.gd:82` and the teaching solution's `score_retreat_need` (B16 diff) |
| B03 | the switch / slope split | `rivet_brain.gd:69-82`, `:93` |
| B04 | the learner and LO1–LO3 | CHANGE-BRIEF.md §2 and §3, verbatim (`Q()`), labelled as Tharun's words |
| B10 | pin `c7fd378`, re-pin `cb184e5`, P2 text | git log; TEST-REPORT A9-2 (`Q()`) |
| B10 | ticks 3–6, old: BLOCK, IDLE, BLOCK, IDLE; new: BLOCK ×4 | `close_old` and `close_new` capture logs |
| B13 | Bolt holds: A on 423–462, D on 614–653 | `capture/natural_tie-inputs.jsonl`; the capture log's INPUT lines |
| B14 | the starter and solution have the same file names | `git ls-tree -r 1561260` (asserted equal by `make_media.py`; `.uid` and `scenes/` omitted from the panel) |
| B17 | 399 and 37 changes; Tharun's known-limit sentence | `challenge_v2_check.md`; teach/REPORT.md Known Limits (`Q()`) |
| B18 | PROVES / DOESN'T PROVE items | TEST-REPORT A9-3, A9-5, A9-6d, A9-9; teach/REPORT.md Known Limits |
| B18 | who did what | SOURCES.md A9; CLAUDE.md Ownership; TEST-REPORT A9-8 (Tharun's F6 run: 11 warnings) |
| B19 | the verdict lines | coverage.json; TEST-REPORT A9-7 #3 (second pop, headless); `evidence/a9/cost/SUMMARY.md` (0.0054 ms, headless, editor binary, 1 agent) |
| B20 | the run command | teach/TUTORIAL.md challenge section (Tharun) |

**Correction kept:** `film-plan.md` B01 says 0.0055 ms, which is run 3 alone. The film says "about five thousandths of a millisecond" and shows 0.0054, the mean of the three runs.
