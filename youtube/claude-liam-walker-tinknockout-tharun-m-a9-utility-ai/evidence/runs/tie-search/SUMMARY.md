# Search for a natural tie (Claude, 2026-12-12)

**Why:** none of the first five takes has a tie: `ties 0` on every logged tick. The R5 test makes ties by holding Rivet's wind at 45 on every tick, which a capture may not do. Tharun chose "Look for a natural tie": a route that reaches one with Bolt's keys only.

**Where a tie can happen** (`rivet_brain.gd` at `1561260`):
- Only the jab and the cutlass on a cutlass slot (`combo % 3 == 2`) can come within 0.02 of each other. There the jab is 0.60 and the cutlass is 0.3 + 0.5 × `linear(wind, 22, 60)`, so they tie when Rivet's wind is 43.3–46.3 as he picks. Every other pair is either never non-zero on the same tick or is further apart than 0.02.
- Rivet's wind changes only through attacks (jab 12, cutlass 22, pop 30; `fighter.gd:42-44`), walking (3 a second, `fighter.gd:29`) and rewinding (+10 a click, `fighter.gd:31`). Being hit does not change it.

**How:** `_tools/film_a9_play.gd` gained `--film_hold=KEY:a:b`, which holds one of Bolt's keys through `Input.parse_input_event` from FIGHT tick a to b. It also gained a `natural_tie` case, which passes if `ties_broken` becomes non-zero. Every run was headless, in the `1561260` capture copy. `_tools/tie_search_run1.sh` is the per-run script; it uses this session's scratch paths. All logs are in `sweep-logs.tgz`.

**Regression check:** with no holds, the edited driver reproduces the committed `close_new` trial's `F` and `HIT` lines exactly (`regress_close_new.log`; the only extra line is the one extra tick asked for).

| Route | Runs | Result |
|---|---|---|
| No Bolt input, 3000 ticks: `low_wind_retreat`, `close_startup_threat`, `long_range_pop` | 3 | No tie. Bolt is knocked out first (ticks 1175, 982, 1141). Every cutlass slot scored cutlass 0.80 against jab 0.60, except in `long_range_pop`, where jab won 0.60 to 0.51. (`noinput_*.log`) |
| A: `long_range_pop`, Bolt holds D (walks in) from tick 1 to 30–700 | 9 | No tie. The best was cutlass 0.56 against jab 0.60: Rivet walks too far after his pop. (`A_D_*.log`) |
| B: `low_wind_retreat`'s second cycle, with Bolt holding A (walking away) from tick 423 for 0–60 ticks and D (walking in) from tick 614 or 630 for 0–40 ticks | 24 | **Ties in 10 runs**, on ticks 767–779. (`B_*.log`) |

**Why route B works:** after the first cycle Rivet has made 5 attacks, so his first attack after the second rewind is a cutlass slot, and so is his fourth (tick 808 with no input, at 41.6 wind: jab 0.60, cutlass 0.56). Walking away during his retreat shortens it, so he starts rewinding with more wind and ends higher. Walking in during his advance shortens his walk. Together they put about 2 more wind into that slot.

**Chosen:** `A:423:463,D:614:654`, two holds of 40 ticks each. The tie comes on tick 771 at wind 43.7 (jab 0.60, cutlass 0.59, displayed); the RNG picks jab.
- `D:614:654` alone also ties (tick 779), but at wind 43.3, a margin of 0.0197, and the overlay would show 0.58 against 0.60, which reads as a full 0.02 apart.

**Capture:** the chosen route was then run headless with F2 (`../trial/natural_tie-headless-trial-log.txt`: PASS, first tie F 771) and captured windowed at 4K60 (`../capture/natural_tie-capture-log.txt`: PASS, 911 frames). The two logs' `F` and `HIT` lines are identical.
