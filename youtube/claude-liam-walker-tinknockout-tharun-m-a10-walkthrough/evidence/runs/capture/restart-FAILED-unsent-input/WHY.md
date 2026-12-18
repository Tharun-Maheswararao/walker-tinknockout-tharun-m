# Why this take was discarded

The first `restart` take (2026-12-18, 12:05–12:18) failed its own check: after Esc opened the pause menu
(`events.txt`, frame 537), the driver waited 90 ticks and pressed Down, expecting focus on Restart round.
Focus was empty (`capture-log.txt`: `FAIL focus expected RestartButton, got ''`).

`ticks.txt` shows why: FIGHT rows continue from tick 364 to 425 after the pause opened, so the game left the
pause about 20 frames after it appeared, with no key from the driver in between (`inputs.jsonl`: ESC down/up at
frames 533/535, then nothing until DOWN at 627). The driver's Down then reached Bolt (rows F 384-385: REWIND,
held DOWN). Up to the pause, every FIGHT row matches the headless trial (`evidence/runs/trial/restart-full`).

In `main` the pause lasted exactly until the driver's Enter (114 frames), so the game does not resume by itself.
The likely cause is an input the driver did not send (a click or key reaching the full-screen, always-on-top
window). Not proven: the driver did not log foreign input then. It does now (the foreign-input guard,
`_tools/film_a10_play.gd` `_input()`), and every later take reports it. The film uses none of this take.
