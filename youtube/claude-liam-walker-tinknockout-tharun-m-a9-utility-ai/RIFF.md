# RIFF.md — commentary tied to inspected output

The narration (SCRIPT.md v1) was written by Claude and approved by Tharun as is on 2026-12-12. Every riff line below
points at something inspected for this film; none describes imagined play.

| Beat | Riff | What it rests on |
|---|---|---|
| B01 | "rules" corrected to "scores" | the idea the body takes apart: the old brain is a priority chain (`rivet_brain.gd` at `ce488bd`), the new one scores seven actions (`rivet_brain.gd:84-103` at `1561260`) |
| B03 | "usually just one bar is lit" | `rivet_brain.gd:69-82`: every consideration except `afford` (line 82) and pop's wind term (line 93) is a `flag`/`above` switch; CAPTURE.md, "The scores are gated"; the take logs |
| B05 | "it draws nothing until the brain has scores" | close_new frames 53–109 (F2 pressed, panel empty) and frame 110 (panel filled), checked in the frames and the log |
| B06 | "standing still is the choice" | close_new log, ticks 19–31: every score 0.00, choice idle; opening cooldown 0.6 s (`rivet_brain.gd:35`) |
| B07 | "Nobody pressed a key in this take." | `capture/low_wind_retreat-inputs.jsonl`: Enter and F2 only |
| B08 | "pop still reads zero" | long_range_pop log, ticks 27–101: gap > 230, wind > 50, facing, WALK, pop 0.00 while pop_cd counts down |
| B10 | "a difference in a test, not just as a feeling" | TEST-REPORT A9-2: pin `c7fd378` before the swap, P2 changed in the re-pin `cb184e5` |
| B13 | "Same seed, same pick" | `natural_tie` capture log F/HIT lines identical to the headless trial (CAPTURE.md) |
| B17 | "A bonus damps the flicker; a commitment fixes the cause." | `challenge_v2_check.md` (399 → 37 changes) and teach/REPORT.md Known Limits (Tharun): a bonus alone does not recover wind past 50 |
| B19 | "kept on purpose" | teach/REPORT.md Known Limits: "left unpatched in teach/solution/ as the tutorial's challenge exercise" |
