# SCRIPT.md — A9 film narration, v1 (AI-written, approved by Tharun as is)

- **Written by:** Claude, 2026-12-12. The narration is AI-written, and SOURCES.md will say so. It does not reuse Tharun's tutorial prose. On-screen quotes of his objectives and of check output are labelled as his words or as output.
- **Status:** approved. Tharun approved v1 as is on 2026-12-12, without edits, so every line is still Claude's. That also settles the four ⟨TH⟩ points below: each drafted choice stands.
- **Voice:** Liam, in for Bear (Kokoro `am_onyx`). Numbers are written as they should be spoken.
- **Length:** 1,881 words of narration (counted). At the A7 film's measured Kokoro rate (about 190 words a minute) that is about 10 min, plus the gameplay that plays without narration. The target is about 12 min; the cap is 15:00.
- **Footage timing:** each take plays at normal speed with no retiming. When the narration runs longer than the action, the extra time is a labelled REPLAY or HELD FRAME, never slowed play.
- **Fact column:** every number spoken is traced to a log, the code at `1561260`, or a committed record.

**Decisions for Tharun are marked ⟨TH⟩.** All four were settled on 2026-12-12 by his "Approve as is": the drafted wording stands.

---

## Opening

### B00 — ASK · ClaudeComposerAsk · about 0:20
**On screen:** composer, labelled RECONSTRUCTED PROMPT — illustrative, not a transcript. The prompt: "Please use Walker to convert my game design document about tin wind-up toys boxing in an empty goldfish bowl into a utility AI for Rivet, the computer's fighter, with a debug view and three exercises that teach it."

> Hola, this is Liam, in for Bear. Today, assignment nine of Tin Knockout, Tharun Maheswararao's game about tin wind-up toys boxing in an empty goldfish bowl. The assignment: teach one game AI technique. Tharun picked utility AI, as the brain of Rivet, the computer's fighter. The prompt on screen is an illustrative reconstruction, not a saved transcript.

| Fact | Source |
|---|---|
| Technique and target | CHANGE-BRIEF.md §1 (Tharun) |

### B01 — BLUF · BrutalistHesitantWriter · about 0:25
**On screen:** "Rivet's new brain is a ranked list of rules." The word "rules" is struck and corrected to "scores".

> Here's what got built. Rivet used to run a chain of if and else. Now, on every physics tick, he gives seven actions a score between zero and one, and does the best one. F2 shows those scores live. Three exercises teach the idea. And all that thinking costs about five thousandths of a millisecond a frame.

| Fact | Source |
|---|---|
| 7 actions, scores in [0, 1], one think per physics tick | `rivet_brain.gd:15`, `:5-10`; `main.gd:155` |
| 0.0054 ms per agent per frame (mean of 3 runs) | `evidence/a9/cost/SUMMARY.md`. **Correction:** `film-plan.md` B01 says 0.0055, which is run 3 only. The film uses 0.0054. |

---

## Explain (about 2:30)

### B02 — WHY · drawn picture: if/else ladder vs. score bars · about 0:50
**On screen:** the old chain's fixed order next to seven bars. Source credits: T2 (overview), S1, S2, T3 (overview).

> Start with the problem. The old Rivet was a priority chain: the first true condition wins, in a fixed order. Low on wind? Retreat. Always. Even when Bolt is one jab from a knockout. Kevin Dill and Dave Mark made this case at GDC in twenty ten: hard if-then switches make harsh behaviour. Utility AI swaps the fixed order for numbers. Every action gets a score, and the conditions push on the scores instead of on each other. Shipped games do this. In Forbus and Wright's notes on The Sims, objects advertise which needs they meet, and a Sim picks what best raises its happiness. And Mike Lewis writes that Guild Wars 2, Heart of Thorns, modelled its creatures' decisions on Dave Mark's Infinite Axis Utility System.

| Fact | Source |
|---|---|
| Old brain retreats at low wind even when one jab finishes | CHANGE-BRIEF.md §1 and §4 re-pin; the legacy pin's P1w changed after the swap (TEST-REPORT A9-2) |
| If/then switches give harsh behaviour | T2, GDC 2010 overview (credited "overview") |
| Sims: objects advertise needs; a Sim picks what best raises its happiness | S1, PDF p. 3 (paraphrase) |
| Heart of Thorns "modeled on the Infinite Axis Utility System" | S2 §13.1; the system's GDC talk is T3 (overview) |

⟨TH⟩ "creatures' decisions": S2 talks about NPC decisions. If you prefer, I'll say "N P C decisions".

### B03 — HOW · drawn picture: curve → product → pick · about 1:05
**On screen:** a linear curve and an inverse curve with clamped ends; three factors multiplied, one of them zero; bars with the top one picked, a 0.02 band and a 0.1 floor. Source credit: T1.

> Three moving parts. One: considerations. A consideration turns one raw number, like wind, gap, or the foe's health, into a value between zero and one. The shape that does it is a response curve. Linear rises, inverse falls, and both are clamped, so a wind of a hundred and fifty can't score above one. Two: scores. Rivet multiplies considerations into one score per action. Multiplying means any zero vetoes the action: no wind, no jab. Three: the pick. The highest score wins. If others are within point oh two of the best, a random number generator, seeded with forty-two forty-two, breaks the tie, so the same fight replays the same way. And if nothing clears point one, he stands still. One honest note about Rivet himself: most of his considerations are switches, zero or one. Only two are slopes. That's why, on the overlay, usually just one bar is lit.

| Fact | Source |
|---|---|
| Considerations in [0, 1], response curves, highest score | T1 §9.5–9.6 |
| linear and inverse clamped | `utility_curves.gd:7-12` |
| Multiplying; "no wind, no jab" | `rivet_brain.gd:101` (`strike` includes `has_wind`) |
| TIE 0.02, SEED 4242, IDLE_FLOOR 0.1 | `rivet_brain.gd:17-19`, `:109-117` |
| Only two slopes | `rivet_brain.gd:82` (`afford`) and `:93` (pop's wind term) are `C.linear`. The other considerations are `flag` or `above`. |
| Usually one bar lit | CAPTURE.md, "The scores are gated" |

### B04 — WHO · learner and objectives · about 0:35
**On screen:** Tharun's LO1–LO3 from CHANGE-BRIEF.md §3, verbatim, labelled "Tharun's objectives". The learner line from §2.

> Who is this for? A Godot programmer who has built a fighter's state machine and knows GDScript and fixed timesteps, but has never turned game numbers into scores. Tharun wrote three objectives, on screen in his words. Normalize considerations. Select with trade-offs, cooldowns and a seeded tie-break. And show the scores without touching the game. Each one maps to one exercise, and each exercise has its own check.

| Fact | Source |
|---|---|
| Learner, LO1–LO3, one check each | CHANGE-BRIEF.md §2, §3 (Tharun) |

---

## Show (about 5:30)

**Label on every take:** SCRIPTED INPUT · revision 1561260 · 4K60 Movie Maker. B10 is labelled OLD REVISION ce488bd.

### B05 — close_startup_threat, new brain: overlay and block · about 0:45
**Capture:** `close_new`, frames 30–175, at normal speed, then a labelled REPLAY of frames 108–130 with the overlay zoomed.

> Show time. Every take here is scripted input. Bolt is pressed through Godot's real input path, Rivet runs his own brain, and nothing is set by hand mid-fight. First, close startup threat. F2 goes down during the intro, and the panel fills on the first fight tick, because it draws nothing until the brain has scores. Bolt jabs. On the next tick, block jumps to point nine. Block is threat times facing: an attack has just started within ninety pixels, and he's already facing it. The hit lands on tick six. Blocked. He holds the block through the jab's active window, a revision Tharun made on December eleventh after the old brain let a cutlass through. Second jab, same answer.

| Fact | Source |
|---|---|
| F2 frame 53; overlay from frame 110 | `close_new-inputs.jsonl`; CAPTURE.md |
| J on tick 2; block 0.90 on 3–18; hit on 6 blocked; second hit 36 blocked | `close_new-capture-log.txt` (`HIT F 6 … blocked true`, `HIT F 36 … blocked true`) |
| Block = 0.9 × threat × facing; THREAT_GAP 90 | `rivet_brain.gd:91`, `:26`, `:132-138` |
| Hold-the-block revision, 2026-12-11; old brain's cutlass got through | CHANGE-BRIEF.md "A9 revisions"; `rules_old_brain.log:32` (TEST-REPORT A9-6e) |

### B06 — close_startup_threat, new brain: the attack rhythm · about 0:30
**Capture:** `close_new`, frames 128–350.

> After the blocks, look at the bars. Between them, every one reads zero, and he idles: his opening attack cooldown is still running, and with nothing above point one, standing still is the choice. Then, tick fifty, a jab at point seven. Jab, jab, cutlass. Every third attack slot lifts the cutlass, as long as he has the wind to spare for it.

| Fact | Source |
|---|---|
| Idle 19–31 with all scores 0; cooldown 0.6 s at start | log; `rivet_brain.gd:35` |
| Jab 0.70 on 50; jab 95, cutlass 140, jabs 185, 230 | log; CAPTURE.md |
| Third slot, `afford` | `rivet_brain.gd:81-82`, `:102-103` |

### B07 — low_wind_retreat · about 0:55
**Capture:** `low_wind_retreat`, all 591 frames (9.85 s), at normal speed. The narration runs over it, then over a labelled HELD FRAME at frame 532.

> Low wind retreat. Wind twenty, Bolt sixty pixels away at full health. Retreat, at point nine five. Below twenty-five wind, Rivet sets a flag called retreating, and he keeps it until he's back up to ninety. At a hundred and seventy pixels, retreat drops out and rewind takes over, also at point nine five. He winds his key, and the blue is the rewind tint from assignment five. Wind climbs from seventeen to ninety-seven. Then he walks in: two jabs, a cutlass, two more jabs. On tick four twenty-two, his wind is twenty-three point seven, and he backs off again. Nobody pressed a key in this take. Why the flag? Without it, a score sitting right on an edge can flip every tick. You'll meet that in the challenge.

| Fact | Source |
|---|---|
| Start: wind 20, gap 60, Bolt 100 hp | `scenarios.gd` `low_wind_retreat` |
| Retreat 0.95 on 0–59 to gap 170; rewind 0.95 on 60–181; wind 17 → 97 | log; CAPTURE.md |
| LOW_WIND 25, RECOVERED_WIND 90, SAFE_GAP 170 | `rivet_brain.gd:20-24`, `:65-66`, `:125-126` |
| Jabs 241, 286; cutlass 331; jabs 376, 421; wind 23.7 on 422 | log |
| Blue = A5 rewind tint | CAPTURE.md frame observations |
| No input in this take | `low_wind_retreat-inputs.jsonl` (Enter and F2 only) |

### B08 — long_range_pop · about 0:50
**Capture:** `long_range_pop`, frames 90–330, at normal speed, then a labelled REPLAY of frames 135–215 with the overlay's pop_cd zoomed.

> Long range pop. Wall to wall, full wind, pop ready. Tick zero: pop at point nine, and advance at point five. Two actions live at once, and the higher one wins. The cork lands on tick fifty-eight, and Bolt drops to ninety. Now watch pop cooldown on the panel. For about seventy-five ticks, Rivet is far enough, wound enough, facing Bolt and free to act, and pop still reads zero. The cooldown is one factor in the product, and while it runs, that factor is zero. By the time it reaches zero, he has walked in to a hundred and nine pixels, too close for a pop. So this take has no second pop. The two point eight second rhythm is checked headless.

| Fact | Source |
|---|---|
| bolt 132, rivet 500, wind 100, pop_cd 0 | `scenarios.gd` `long_range_pop` |
| Pop 0.90, advance 0.50 on tick 0; pop_cd 2.8 | log; `rivet_brain.gd:30`, `:123-124` |
| Cork hits on 58, hp 100 → 90 | log |
| Ticks 27–101: WALK, gap > 230, wind > 50, pop 0.00, pop_cd counting down | log (for example tick 90: gap 252.5, wind 66.9, pop_cd 1.300) |
| pop_cd 0.000 on 168 at gap 109.5 | log; CAPTURE.md |
| 168 ± 1 ticks between pops | TEST-REPORT A9-7 #3 (R3, headless) |

### B09 — low_hp_finisher · about 0:35
**Capture:** `low_hp_finisher`, frames 100–270.

> Low HP finisher: the trade-off the old brain couldn't make. Wind twenty, so the retreating flag is on. But Bolt is at five health, inside sixty-four pixels, and one jab does seven. The finisher term zeroes retreat. For thirty-five ticks every bar reads zero: that's his opening attack cooldown. Then, jab at point nine seven, just above retreat's best of point nine five. The hit lands on tick thirty-nine. Knockout on forty.

| Fact | Source |
|---|---|
| Wind 20, Bolt 5 hp, gap 60 | `scenarios.gd` `low_hp_finisher` |
| Jab damage 7 | `fighter.gd:42` |
| Retreat × (1 − finisher); jab max(…, 0.97 × finisher) | `rivet_brain.gd:86`, `:102` |
| Idle, all scores 0 on 0–34; jab 0.97 on 35; hit 39; KO 40 | log; CAPTURE.md |

### B10 — the old brain against the new · about 0:55
**Capture:** `close_old` frames 100–175 beside `close_new` frames 100–175, both at normal speed. The old one is labelled OLD REVISION ce488bd · SCRIPTED INPUT · START VALUES SET BY DRIVER AT FRAME 33. The cut starts after frame 33.

> Same input, old brain, from revision c-e-four-eight-eight-b-d, the last commit before the swap. One label to read: this old revision has no scenario flag, so the capture driver set the same five starting values during the intro. Watch Rivet's guard. The old chain flips block every tick of the startup: block, idle, block, idle. Bolt's first jab lands, unblocked, and Rivet is hurt for twenty-four ticks. The second jab is blocked. On the right, the new brain blocks both. That flicker was pinned in a test before the brain was swapped, and re-pinned after. So the change shows up as a difference in a test, not just as a feeling.

| Fact | Source |
|---|---|
| ce488bd is the last commit before swap 4b084b0 | `film-plan.md`; git log |
| SET at frame 33; start values equal `close_startup_threat` | CAPTURE.md |
| BLOCK 3, IDLE 4, BLOCK 5, IDLE 6; hit 6 unblocked; HURT 7–30; hit 36 blocked | `close_old-capture-log.txt` |
| Pin before swap (`c7fd378`), re-pin after (P2 changed) | TEST-REPORT A9-2 |

### B11 — key lines 1: curves and the finisher · about 0:30
**On screen:** `utility_curves.gd:7-12`, then `rivet_brain.gd:76-77`, verbatim at 1561260, labelled "editor view reconstruction · source verbatim". Then a 2 s cut back to `low_hp_finisher` frame 145.

> The curves are four lines. Linear: subtract the low end, divide by the range, clamp between zero and one. Inverse is one minus that. Now line seventy-seven, the finisher: foe at seven health or less, times close, times has wind. Three factors, and any zero vetoes it. That is the term you just watched zero out retreat.

| Fact | Source |
|---|---|
| Code | `utility_curves.gd:7-12`; `rivet_brain.gd:76-77` at 1561260 |

### B12 — key lines 2: the trade-off in two numbers · about 0:35
**On screen:** `rivet_brain.gd:86`, `:91`, `:102`. Then a cut back to `close_new` frame 113 (block 0.90).

> Line eighty-six: retreat is point nine five, times low wind, times one minus finisher. Line one-oh-two: the jab takes the larger of its normal value and point nine seven times finisher. Those two numbers, point nine five and point nine seven, are the whole trade-off. Line ninety-one: block is point nine, times threat, times facing. That's the gate you saw open on tick three.

| Fact | Source |
|---|---|
| Code | `rivet_brain.gd:86`, `:91`, `:102` at 1561260 |

### B13 — key lines 3: the pick, and a natural tie · about 0:55
**On screen:** `rivet_brain.gd:106-117`. Then the `natural_tie` take (SCRIPTED INPUT · EXCERPT, FIGHT ticks 590–800), with an input strip showing Bolt's two holds: A on ticks 423–462, D on 614–653. Then a labelled HELD FRAME at frame 881 with the overlay zoomed: JAB 0.60, CUTLASS 0.59.

> And the pick. Find the best score. Under point one? Idle. Otherwise, collect every action within point oh two of the best. If there's more than one, the brain's own generator, seeded forty-two forty-two, chooses. Ties are rare in a real fight. The first five takes had none, so we went looking for one, with keys only. In this take, Bolt walks away while Rivet retreats, and walks back in while he advances: two holds, forty ticks each. That leaves Rivet at forty-three point seven wind on a cutlass slot. Jab, point six oh. Cutlass, point five nine. A tie. The generator picks the jab, and ties broken goes to one. Same seed, same pick: the 4K capture and the headless run agree on every tick.

| Fact | Source |
|---|---|
| Code | `rivet_brain.gd:106-117` |
| `ties 0` in the first five takes | their capture logs |
| Bolt holds A 423–462 and D 614–653; no other Bolt input | `capture/natural_tie-inputs.jsonl` |
| Wind 43.7 before tick 771; jab 0.60, cutlass 0.59; choice jab; ties 0 → 1 | `natural_tie` tick log, ticks 770–771 |
| Why 43.7 ties: cutlass = 0.3 + 0.5 × (43.7 − 22) / 38 = 0.586 vs jab 0.6 on the cutlass slot | `rivet_brain.gd:82`, `:102-103`, `:112` |
| How the route was found: a headless sweep of Bolt key holds | CAPTURE.md "The natural tie" |
| Capture log = headless trial log | CAPTURE.md |

---

## Try (about 2:30)

### B14 — the starter · about 0:30
**On screen:** the `teach/` folder tree; `teach/starter/utility_scorer.gd` with its five `return 0.0` stubs.

> Your turn to try, in the teaching projects. There are two standalone Godot projects, a starter and a solution, with the same checks in both. Exercise one is five consideration functions: retreat need, finisher value, block threat, pop value and advance value. In the starter, each one returns zero. Run the check on the starter.

| Fact | Source |
|---|---|
| Two projects, same check names; five stubs | CHANGE-BRIEF.md §5; `ex1-fix-starter-to-solution.diff` |

### B15 — the check fails, and says why · about 0:35
**On screen:** `ex1-starter-terminal.txt`, the real output, labelled RECORDED OUTPUT, with the first FAIL line highlighted.

> Seven checks, six failed. The range check passes, because zero is inside zero to one. Every other line says what it expected, what it got, and where to look. Retreat at wind ten should beat retreat at wind ninety. It got zero against zero, and it points you to score retreat need.

| Fact | Source |
|---|---|
| "7 checks, 6 failed", exit 1; first PASS is the range check | `ex1-starter-terminal.txt` |

### B16 — the fix · about 0:35
**On screen:** `ex1-fix-starter-to-solution.diff`.

> The fix, from the solution. Retreat need is an inverse curve on wind, from zero to fifty. The finisher multiplies two inverse curves, the foe's health and the gap, and returns zero with no wind left. Block threat is zero unless an attack is starting. Pop multiplies two linear curves, gap and wind. Advance rises with the gap. Two helper curves, both clamped.

| Fact | Source |
|---|---|
| Each line of the fix | `ex1-fix-starter-to-solution.diff` |

### B17 — pass, then the challenge · about 0:50
**On screen:** `ex1-solution-terminal.txt` (RECORDED OUTPUT), then the challenge's recorded FAIL line (`FAIL CHALLENGE: 399 action changes in 901 ticks, expected under 40`), labelled "Claude's follow-through run".

> The same command on the solution: seven checks, zero failed. Now the challenge. The teaching agent has no retreating flag. So in the low wind retreat scene, it flips between advance, retreat and rewind around wind thirty-six: three hundred and ninety-nine action changes in nine hundred ticks. Your target: under forty, without breaking exercise two. In Claude's follow-through run, a small bonus for the action it was already doing brought it down to thirty-seven. But even then it never wound back up past fifty. A bonus damps the flicker; a commitment fixes the cause. Try both.

| Fact | Source |
|---|---|
| "7 checks, 0 failed", exit 0 | `ex1-solution-terminal.txt` |
| 399 changes in 901 ticks; under 40; 37 with +0.08 | `evidence/a9/step4/follow-through/challenge_v2_check.md`; TEST-REPORT A9-6e |
| Never winds back past 50 with the bonus alone | teach/REPORT.md "Known Limits" (Tharun) |
| Must not break Ex2 | TUTORIAL challenge section (Tharun's rewrite, `26690ec`) |

⟨TH⟩ "Try both" goes a little past what your challenge section asks. Keep it, or end at "a commitment fixes the cause".

---

## Close (about 1:00)

### B18 — what the checks prove, and who did what · about 1:00
**On screen:** two columns, PROVES and DOESN'T PROVE; then Tharun | Claude; then "revision 1561260".

> What do the checks prove? That each rule fires on the tick after its condition, through the real game loop. That the same seed replays the same fight. And that the teaching checks fail on the starter for the right reason, and pass on the solution. What they don't prove is that anyone learns from it. Exercise one checks direction, not size, so a weak curve that points the right way still passes. And there was no tryout. Tharun chose the honest fallback, so every claim about teaching is a prediction. The next step is one real learner, working through exercise one while someone watches. Who did what: Tharun chose the technique, and wrote the brief, the objectives, the exercise designs, the tutorial, the debugging guide and the report. He also did every in-play check, including the editor run that turned up eleven warnings. Claude wrote the brain, the overlay, the tests and the teaching code, captured the footage, and wrote this narration. The revision you've been watching is one-five-six-one-two-six-zero.

| Fact | Source |
|---|---|
| Rules through the real loop; R5 seeded replay | TEST-REPORT A9-3 |
| Starter fails on assertions; solution passes | TEST-REPORT A9-5 |
| Ex1 checks direction, not magnitude | teach/REPORT.md "Known Limits"; TEST-REPORT A9-9 |
| No tryout | TEST-REPORT A9-6d; teach/REPORT.md |
| Authorship | CLAUDE.md "Ownership"; SOURCES.md A9 |
| 11 warnings from Tharun's F6 run | TEST-REPORT A9-8 |

⟨TH⟩ **The next step is your call.** I wrote "one real learner, working through exercise one while someone watches", because REPORT.md names no next step. Replace it with yours if you have a different one.

---

## Walker close

### B19 — VERDICT · about 0:30
**On screen:** three lists: SEEN WORKING · SHOWN HEADLESS ONLY · NOT TESTED.

> Verdict. Seen working on screen: the block, the retreat and rewind cycle, the pop and its cooldown, the finisher, a seeded tie-break, and the overlay. Working, but only shown headless: the timing of a second pop. Measured: about five thousandths of a millisecond per think, on the headless editor build, with one agent. Not tested: whether it teaches. And one known limit, kept on purpose: the teaching solution dithers, because that's the challenge.

| Fact | Source |
|---|---|
| Lists | `coverage.json`; TEST-REPORT A9-9; cost SUMMARY |

### B20 — YOUR TURN · ClaudeComposerAsk · about 0:25
**On screen:** "Please use Walker to add a commitment flag to the teaching agent in teach/starter, so that in low_wind_retreat it rewinds to full wind and changes action fewer than forty times in nine hundred ticks, without breaking Exercise 2."

> Your turn. Here's a prompt worth trying on the starter project. Ask for a commitment flag instead of a bonus, then run the challenge check yourself, and see which one actually stops the flicker. Liam, in for Bear. Thanks for watching.

### B21 — OUTRO · ClaudeTitleOutro (OUTRO-LOCK) · about 0:04
> Tin Knockout, Utility AI. At Nik Bear Brown.

⟨TH⟩ Title: "Tin Knockout, Utility AI", in the pattern of the A7 film ("Tin Knockout, Animation").
