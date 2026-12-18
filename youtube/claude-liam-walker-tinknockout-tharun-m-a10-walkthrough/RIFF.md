# RIFF.md — commentary tied to inspected output

The narration (SCRIPT.md v2) was written by Claude and approved by Tharun as drafted on 2026-12-18. Every riff below points at something inspected for this film; none describes imagined play. The fact tables in SCRIPT.md give a source for every spoken number.

| Beat | Riff | What it rests on |
|---|---|---|
| B01 | "everyone" struck and corrected to "this Mac only" (SCRIPT.md drafted "every Mac"; see FACTCHECK) | CHANGE-BRIEF.md §5 ("export-ready on this Mac only"); TEST-REPORT A10-10 (Tharun's play of the export) still open on 2026-12-18 |
| B02 | "so this is scripted input, not a playtest" | `evidence/runs/capture/main2/inputs.jsonl` (every key the driver sent); the guard line in main2's events.txt (foreign input 0) |
| B06 | "The A9 brain let that go." | `evidence/a10/audit/SUMMARY.md` and CHANGE-BRIEF revision 3 (the a9 brain rewinds through 97 ticks next to a defenceless Bolt) |
| B07 | "Rivet's overlay sits right over the centre banners" | CAPTURE.md "Observed in the frames": the F2 panel covers the PAUSED, EMPTY!, K.O. and "rewinding" banners (main take frames) |
| B11 | "it runs off both edges of the screen" | save_corrupt frames 0–240 (`_qc/capture/saves/`); the full line in save_corrupt's events.txt |
| B12 | "the overlay still shows the old round's last scores" | restart frames 675–747 and the round-2 F0 tick row (`choice retreat`, retreat=0.95) in restart/ticks.txt |
| B13 | "No time on that screen: only Bolt's wins count." | extras event "K.O.: winner rivet; last_win_s <null>"; CHANGE-BRIEF §3 ("Rivet's wins do not count") |
| B14 | "That's all this shot shows: a launch, with no input." | `evidence/runs/capture/export/command.txt` (no driver, no input; binary and pack hashes equal to the export) |
| B15 | "whether Rivet is fair and fun. That's Tharun's call, after he plays." | TEST-REPORT A10 human checks, all open on 2026-12-18 |
