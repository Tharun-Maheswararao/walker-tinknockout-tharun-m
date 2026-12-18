# SCRIPT.md — A10 Film 2 (godot-gdd, walker), narration v1 (AI-written, approved by Tharun as is)

- **Written by:** Claude (Opus 5.5), 2026-12-17. The narration is AI-written. It quotes the GDD, the brief and the logs on screen; it does not reuse Tharun's own prose as narration.
- **Status: approved.** Tharun approved v1 as is on 2026-12-17 at about 22:39 ET ("Approve as is", in this film's session), without edits, so every line is still Claude's. That also settles the nine ⟨TH⟩ points below: each drafted choice stands, including the five capacity moments in B33, the title and the greeting. The capacity moments are therefore Tharun's choices of Claude's drafts; FRICTIONAL.md's "Mine:" lines are still blank and remain Tharun's to write.
- **Skill:** `godot-gdd walker` (course Brutalist toolkit), Liam in for Bear, Kokoro `am_onyx`, run locally. No captions.
- **Shows:** game source `2c48f55` (the current HEAD's game source; `git diff 2c48f55 HEAD -- godot teach scripts` is empty). Documents are read at HEAD `e29ac3c`: GDD.md v2.0, SHA-256 `a4636abe00e0f30d5d6c74d466459af936892c84765d9cb380fb811e9a4ecb64`.
- **Draft title ⟨TH⟩:** "Tin Knockout, the Design Contract" (same pattern as the series: "Tin Knockout, Utility AI").
- **Length:** 2,532 words of narration (counted by `_tools/count_words.py`). At the A9 film's measured Kokoro rate (1,881 words in 572.9 s of its mp3s, about 197 words a minute), that is about 12:50 of speech, plus a few seconds of footage holds. Duration follows coverage, not a target.
- **Footage:** three short scripted-input captures of `2c48f55` (Movie Maker, 4K60), played at normal speed. If the narration runs longer than the action, the extra time is a labelled HELD FRAME, never slowed play. Every other game image is either a GDD figure (labelled as the document's figure, with its build) or a held frame from those captures (labelled).
- **Facts:** every number spoken is traced in FACTCHECK.md.

**⟨TH⟩ marks a choice that is Tharun's.** There are nine (listed at the end). The five capacity moments in B33 are drafts: each needs Tharun to confirm it or replace it with another moment before audio is made.

**Pronouns:** the narration names Tharun and uses no pronouns for Tharun.

---

## Opening (walker bookends)

### B00 — ASK · ClaudeComposerAsk · ~0:22
**On screen:** greeting "Ciao, Liam". Composer, labelled RECONSTRUCTED PROMPT — illustrative, not a transcript. The prompt: "Please use Walker to convert my game design document about tin wind-up toys who fight in a toy shop after closing time into a finished macOS build, and keep what is proposed, built, tested and still mine to decide visibly apart." Output lines: `walker-tinknockout-tharun-m · Godot 4.7.2 · Forward+ · game source 2c48f55` · `GDD.md v2.0 · Status at A10 · 35 rows · 4 labels` · `build/macos/TinKnockout.zip · SHA-256 f60de182…` · `RECONSTRUCTED PROMPT — illustrative, not a transcript`.

> Ciao, this is Liam, in for Bear. Today, the last assignment of Tin Knockout, Tharun Maheswararao's game about tin wind-up toys who fight in a toy shop after closing time. This is the second of two final-project films. The first shows what the game does. This one asks why it's specified the way it is. The prompt on screen is an illustrative reconstruction, not a saved transcript.

### B01 — BLUF · BrutalistHesitantWriter · ~0:15 (lead silence 0.8 s)
**On screen:** the writer types "Tin Knockout's design document / describes the finished game. / Proposed, implemented, tested, / or Tharun's call." Then "describes the finished game." is struck and corrected to "sorts every promise four ways:".

> Here's the frame. Tin Knockout's design document sorts every promise four ways: proposed, implemented, tested, or Tharun's call. Most of the six-night game is still a proposal. This film checks every label against the game.

---

## Act I — The document and its labels

### B02 — The four labels · GodotDesignBoard (cards) · status COMPARISON
**Excerpt:** GDD.md lines 17–20 (the four label definitions). **Cards** light as each is spoken: Proposed · Implemented · Tested · Human decision pending.

> Version two of the design document, written for this assignment, replaced two old marks, built and planned, with four labels. Proposed: designed, not in the game. Implemented: in the game, but no test checks it. Tested: a named automated check covers it. And human decision pending: a call only Tharun can make. Notice what Tested buys. The rule holds for the cases tested. Not that it feels right.

### B03 — The table, counted · GodotDesignBoard (cards) · status COMPARISON
**Excerpt:** line 22 ("… Labels were drafted by Claude from the tests at `2c48f55`; I have not yet reviewed them."). **Cards:** Tested 17 (3 only in part) · Implemented 5 · Human decision pending 7 · Proposed 6. Each lands on its number.

> Count the table. Thirty-five rows. Seventeen tested, three of them only in part. Five implemented. Seven waiting on a human. Six proposed. And read the line on screen: Claude drafted these labels from the tests, and Tharun hasn't reviewed them yet. So every label in this film is a claim with its evidence beside it, not a signed-off fact.

### B04 — The document disagrees with itself · GodotDesignBoard (cards) · status COMPARISON
**Excerpt:** lines 11–12 (header: "Version 1.0 · 2026-10-19"; "GL Compatibility renderer"). **Cards:** "Line 15: version 2.0, 2026-12-17" · "§10, line 555: Forward+ since A5" · "§3, line 149: Pause **Built** (resume only)" · "F02: Resume, Restart round, Quit to title — **Tested**".

> Now the honest part. The document disagrees with itself. Its header still says version one point oh, and the GL Compatibility renderer. Section ten says Forward plus, which is what ships. Section three still calls the pause screen resume only, while row F two lists three buttons, tested. The status table is the A ten layer, and the body keeps its old marks. This film flags them and edits nothing. Fixing them is Tharun's call.

⟨TH⟩ 1: these three inconsistencies are real (FACTCHECK §B04). Say if you'd rather fix the GDD first and have the film show the fixed version; that would change the hashed document and the excerpts.

---

## Act II — The design, section by section (experience → rule → owner → feedback → check)

### B05 — §1–2 Name and concept: the hook · GodotDesignBoard (image) · status COMPARISON
**Excerpt:** line 115 ("One full spring can't knock out a full-health opponent …"). **Image:** HELD FRAME, scripted-input capture of `2c48f55` with F3 on (wind values visible). **Cards:** "Costs: Tested (F04)" · "59 damage: arithmetic from the attack table" · "Not a measured fight".

> Sections one and two carry the hook. Knocked out is also what a wind-up toy does when it runs down. Every action costs wind, even walking. Then the key claim, on screen: one full spring can't knock out a full-health opponent. Notice what kind of claim it is. Fifty-nine damage at best is arithmetic from the attack table, not a measured fight. The costs are tested. The forced rewind is a calculation.

### B06 — Pillar to check: one causal chain · GodotDesignBoard (flow) · status OBSERVED
**Excerpt:** line 121 (Pillar 1, "Every move costs wind"). **Cards (flow):** Rule: one click per quarter-turn, +10 wind → Owner: one tuning table, `fighter.gd` → Feedback: the dial and a click you can count → Check: `test_slice.gd`, one click per 10 wind, none once full.

> Here's how to read the document: as a chain. Pillar one wants the player always to know their wind. The rule: each quarter-turn of the key is one click, worth ten wind. The owner: one tuning table in fighter dot G D. The feedback: a dial, and a click you can count. The check: test slice confirms one click per ten wind, and none once full. Whether players really count by ear is untested.

### B07 — §3 Game flow · GodotDesignBoard (image) · status COMPARISON
**Excerpt:** line 149 (Pause: "**Built** (resume only)"). **Image:** HELD FRAME, the A10 pause menu, scripted-input capture of `2c48f55`. **Cards:** "Built at A10: title and pause menus (F01, F02 Tested)" · "Proposed: main menu, night map, story, VS, victory (F28)" · "Proposed: best of 3, shop clock (F29)".

> Section three walks from boot to the ending, and most of that flow is dashed: a main menu, a night map, story panels, a best-of-three bout with a shop clock. All proposed. What A ten built is the front door: a title menu, and a pause menu with restart round and quit to title. Those two exits matter more than they look. A round can now end without a knockout, and that's exactly where the first audit went looking.

### B08 — §4 Game elements and assets: the prop room · FOOTAGE (scripted input) · status COMPARISON
**On screen:** live capture, normal speed: title menu → Prop room → the winding key drops onto the toy box and comes to rest; Space drops it again. Label strip: SCRIPTED INPUT · game source 2c48f55 · Movie Maker 4K60. Side cards: "F15 Tested: clearance −0.0014 m" · "F16 look: Human decision pending".

> Section four lists what exists in an arena. Its three D props from assignment three became a small prop room. The winding key is a rigid body that drops onto the toy box and rests on the lid. Look at how the test was designed. Not "is it inside the box", which physics can't fail, but measured clearance: minus one point four millimetres. Remove the lid's collider and three checks fail. Whether it looks at rest is Tharun's call.

### B09 — §5 Main characters · GodotDesignBoard (image) · status COMPARISON
**Excerpt:** line 208 ("… What changes is the spring size, the moves, and one **tell** …"). **Image:** GDD Figure 5 (roster), labelled "GDD figure: five of seven are concept sketches". **Cards:** "Bolt and Rivet: in the game (F20)" · "Rivet's utility AI: Tested (F08)" · "Five more toys: Proposed (F32)" · "Their numbers: untuned (F34)".

> Section five is the roster. Every fighter is a wind-up toy with a key on its back, so they all obey the same spring. What changes is one tell, something you can see before the big attack. Two fighters exist: Bolt, and Rivet, the same art recoloured. The other five are concept sketches, and their springs and damage numbers are starting values. Row F thirty-four is blunt: untuned, no playtest yet.

### B10 — §6 Story · GodotDesignBoard (image) · status PROPOSED
**Excerpt:** line 263 (the logline). **Image:** GDD Figure 7, the A2 storyboard, labelled "design reference, not game footage". **Cards:** "Six nights: Proposed (F28)" · "Smallest complete game (P0): nights 1–3, with panels" · "Built: night 1 only".

> Section six is the whole story: a shop closing on Sunday, six nights, a Golden Key. None of it is in the build. No story panel, no night map. Even the document's smallest complete game, priority zero, has nights one to three with their panels. The build stops at night one. So the story stays proposed: a guess about why a player would care, with no test yet.

### B11 — §7.2 Game mechanics · GodotDesignBoard (image) · status OBSERVED
**Excerpt:** line 333 ("**Vulnerable states hurt more.** …"). **Image:** HELD FRAME from the F3 capture (Bolt's state and wind on the overlay). **Cards:** "1.5× damage on REWIND or EMPTY" · "0.80 s knockdown, not the 0.32 s stun" · "Tested (F04)" · "Does Rivet collect? → audit 2".

> Section seven is the core: the rules that make the actions interesting. This one carries the design's risk. A hit while rewinding, or while stalled empty, does one and a half times the damage, with a long knockdown. That's what makes winding a bet. But a bet only works if the opponent collects. Hold that thought, because the second audit found a Rivet who didn't.

### B12 — §7.3–7.4 Abilities, power-ups and levels · GodotDesignBoard (image) · status COMPARISON
**Excerpt:** line 377 (Night 1 row, "(**Built**)"). **Image:** GDD Figure 9 (the night map), labelled "GDD figure: one of six arenas built". **Cards:** "Built: rewind, block, low-wind warning" · "Proposed: hop, overwind, specials (F30)" · "Proposed: toy-box pickups, hazards (F31)" · "Rule: one new idea per night".

> Sections seven point three and seven point four scale the idea up. Each night adds exactly one new idea: a hop, an overwind that creaks before it snaps, pickups from the toy box, a hazard telegraphed a second and a half ahead. Only night one exists, the goldfish bowl, which teaches spend, back off, rewind. Everything after it is a dashed line on this map.

### B13 — §7.5–7.6 Losing, restarting, player skills · GodotDesignBoard (cards) · status COMPARISON
**Excerpt:** line 411 ("**What is not a loss:** running out of wind. …"). **Cards:** "K.O., rematch, Esc to title: Tested (F07)" · "Medals, Spring Steel, double K.O.: Proposed" · "Skills: wind budgeting, spacing, safe rewinding" · "Learned by players? Needs a playtest".

> Seven point five draws a line worth keeping. Running out of wind is never a loss. Empty is a punishable stall, so the spring stays a risk you choose. Seven point six lists what a good player is good at: budgeting wind, spacing, rewinding only when it's safe. That table is a guess about learning. Knockout and rematch are tested. Whether players pick these skills up needs a playtest, and none has happened.

### B14 — §8 Graphics and styling · GodotDesignBoard (image) · status COMPARISON
**Excerpt:** line 472 ("6. **Contrast check before generating.** …"). **Image:** GDD Figure 10 (accepted sprite vs rejected photo-real batch). **Cards:** "Art: in the game (F20)" · "Measured: helmet vs castle 1.02 : 1" · "Headless tests draw nothing" · "Look checks owed: F16, F18".

> Section eight is the look: painted tin, not pixel art, not photo-real. The rejected batch on the right was too detailed to read at a hundred and twelve pixels. And here's a rule worth stealing: measure contrast before you generate. Bolt's helmet against the pink castle is one point oh two to one, close to invisible. But a headless test draws nothing, so the overlay's readability and the toy box's re-imported textures wait for Tharun's eyes.

### B15 — §9 Music and sound effects · GodotDesignBoard (cards) · status OBSERVED
**Excerpt:** line 539 ("1. **Sound never decides game state.** …"). **Cards:** "Gameplay emits signals; audio listens" · "Muted and unmuted fights end the same: Tested (F21)" · "6 effects and 1 waltz built" · "Chosen by signal analysis, not by ear".

> Section nine's best line is an architecture rule. Sound never decides game state. Gameplay emits signals and audio listens, so a test can run the same fight muted and unmuted and demand the same ending. That's tested. What isn't: whether it sounds right. The six effects were picked by signal analysis, not by ear, and the document itself says a listening pass belongs in every playtest.

### B16 — §10 Technical description: the intent seam · GodotDesignBoard (image) · status OBSERVED
**Excerpt:** line 568 ("- **Fighter (`fighter/fighter.gd`)** is one class for every fighter. … by filling in its `intent` …"). **Image:** GDD Figure 14 (architecture; dashed = what the full game adds). **Cards:** "Human, AI or player 2: same intent" · "`brain.think` once per FIGHT tick (`main.gd:155`)" · "Proposed: FighterData files, arena scenes".

> Section ten is the plumbing, and one sentence holds the whole AI story. A human, the AI, or a second player all control a fighter the same way: by filling in its intent. That's why assignment nine could swap Rivet's brain without touching fighter code, and why A ten could audit that brain inside the finished game. The FighterData files and arena scenes it plans are still proposals.

### B17 — §10 Testing, performance, scope and risks · GodotDesignBoard (cards) · status PENDING
**Excerpt:** line 647 (Risk "**Fair AI**" … "at least two outside playtesters per night"). **Cards:** "34 check runs at a10: 0 unexpected" · "AI think: 0.0057 ms, headless" · "60 fps on screen: not measured (F27)" · "Outside playtesters: none yet".

> The end of section ten is the document admitting what it doesn't know. Thirty-four check runs, none unexpected. The brain's think costs about six thousandths of a millisecond, measured headless. But the sixty frames a second target isn't a measurement yet. And the fair-AI risk promises at least two outside playtesters per night. So far there are none. That's the gap the rest of this film keeps pointing at.

---

## Act III — The pitch ledger (A8 "Will exist")

### B18 — Five promises, counted · GodotDesignBoard (image) · status COMPARISON
**Excerpt:** line 82 ("**Pitch items not built** (A8 "will exist"): …"). **Image:** the ledger, rebuilt from README's "Pitch ledger" table (labelled "Redrawn from README.md, pitch ledger"): five rows, each with its outcome. **Cards:** "Delivered 1: macOS export (fps pending)" · "Changed 1: overlay in, buffer out" · "Dropped 3".

> Now the promise behind A ten: the assignment eight pitch. It listed five things that will exist. Delivered: one, the macOS export, though its frame rate on the M four is still unmeasured. Changed: one. The frame-data overlay shipped; the input buffer didn't. Dropped: three. The reusable Fighter scene and training room, the cutlass, block and hurt animations, and the AnimationTree comparison. That's what the brief predicted: one, one and three.

### B19 — Why each one went · GodotDevWorkbench (code) · status OBSERVED
**Code:** `godot/tests/test_a7_pins.gd` lines 223–224 and 236–237 at `2c48f55` ("P5 … (no buffering)"; "… is lost: one JAB only"), read from Git. **Notes:** "Buffer: would change when a press counts (P5, E1)" · "Fighter scene: A9's utility AI took its time" · "Cutlass, block, hurt: each needs its own edge suite" · "AnimationTree: needed the cutlass clip".

> The reasons are worth more than the counts. An input buffer would keep a press made near the end of a move. But the assignment seven pins say, on screen, that such a press is lost. A buffer means rewriting checks that were pinned on purpose. The Fighter scene lost its time to the utility AI. Each new animation would need its own edge suite, and the AnimationTree comparison needed the cutlass clip.

### B20 — The item that changed, in the game · FOOTAGE (scripted input) · status OBSERVED
**On screen:** live capture, normal speed: a fight with F3 on; Bolt jabs, whiffs a cutlass, rewinds; the overlay counts state ticks, phases and wind. Label strip: SCRIPTED INPUT · game source 2c48f55 · Movie Maker 4K60. Side cards: "F17 Tested: same 360-tick fight on and off" · "Jab 5 / 6 / 10 ticks" · "F18 readability: Human decision pending".

> And here's the item that changed, running. F three shows each fighter's state, the ticks in it, the attack phase and the wind. It's read-only, and the test proves it: the same three-hundred-sixty-tick fight comes out identical with the overlay on and off. Read through it, a whiffed jab is five, six and ten ticks, matching the code. Whether the text is readable in play is Tharun's look check.

---

## Act IV — The technique in the finished game: Rivet's utility AI

### B21 — Seven scores and a seeded tie · GodotDevWorkbench (asset: code + image) · status OBSERVED
**Code:** `godot/fighter/rivet_brain.gd` lines 15–19 at `2c48f55` (ACTIONS, SEED 4242, TIE 0.02, IDLE_FLOOR), read from Git. **Image:** HELD FRAME, the F2 overlay, scripted-input capture of `2c48f55`. **Output line:** `test_a9_utility_rules.gd 40/0 · test_rivet_legacy_pin.gd 27/0`.

> The technique, as it runs in the finished game: assignment nine's utility AI. Every physics tick, Rivet scores seven actions between zero and one, and does the best. Scores within two hundredths count as a tie, and a random number generator seeded forty-two forty-two breaks it, so a fight replays identically. A ten kept that machinery, and asked what happens when this brain meets menus, restarts and a save file.

### B22 — Audit 1: a new round remembers the old one · GodotDesignFigure (log panel) · status OBSERVED
**Image:** `evidence/a10/audit/restart_carryover_v2.log`, the run table and attack orders, rendered verbatim from Git (labelled "Audit log, a9 brain, rev e305253"). **Cards:** "Predicted in brief §7" · "Carried: retreating true, combo 1" · "Tick 0: rewind at full wind" · "Never specified in A9".

> Audit one tested a prediction from the brief: a restarted round keeps the brain's memory. It did. After a rematch or a restart, Rivet carried his retreat flag into the new round and rewound at full wind on tick zero. A fresh launch attacks on ticks sixty-six, one eleven and one fifty-six. A restarted round: sixty-eight, then a cutlass at one thirteen. Nothing crashed. The behaviour was simply never specified.

### B23 — Decision 1A: forget the retreat, keep the combo · GodotDevWorkbench (code) · status OBSERVED
**Code:** `rivet_brain.gd` lines 53–60 at `2c48f55` (`new_round()`), read from Git. **Notes:** "HUMAN DECISION · Tharun, in chat, 2026-12-17 (revision 1A)" · "After: matches a fresh launch until tick 111" · "Tick 111: the carried combo picks the cutlass" · "Pinned: `test_a10_round_rules.gd` N1".

> Then a human decision, and it's Tharun's, made after reading the audit. Reset the retreat and the opening guard every round, but keep the combo, as assignment nine specified. That's interpretation, not a bug fix: a rematched Rivet should forget he was tired, but keep his rhythm. Rerun, every restart path matches a fresh launch tick for tick, until tick one eleven, where the carried combo picks the cutlass.

⟨TH⟩ 2: "forget he was tired, but keep his rhythm" is Claude's gloss on your decision, spoken as an explanation, not as your words. Keep, reword, or cut.

### B24 — Audit 2 and rule R6 · GodotDevWorkbench (code) · status OBSERVED
**Code:** `rivet_brain.gd` lines 89–91 at `2c48f55` (the `helpless` consideration), read from Git. **Notes:** "Cornered, 44 px, wind 20 — a9 brain: rewind 97 of 97 ticks" · "A10 brain: jab tick 35, hit tick 40" · "Wind 10: rewinds to 12, hits tick 42" · "`test_a10_round_rules.gd`: 17/0; on the a9 brain, 4 fail".

> Audit two put Bolt in the stall the document calls punishable. Cornered, forty-four pixels apart, the assignment nine brain rewound through all ninety-seven ticks of Bolt's empty window and never struck. Tharun's second decision became rule R six: a defenceless Bolt in reach gets jabbed. Now Rivet jabs on tick thirty-five and lands on tick forty. And the test that pins it fails four checks on the old brain, so it can actually fail.

### B25 — Revision 3: a correction, and an open question · GodotDesignBoard (cards) · status PENDING
**Excerpt:** line 56 (F11, "Low-wind Rivet steps in toward a defenceless Bolt just out of reach | **Human decision pending** …"). **Cards:** "Run 1 wrote: ignores Bolt 'in front of him'" · "Fact: at least 144 px away, out of reach" · "R6 (in reach) leaves that case unchanged" · "Open: step in? Not built. Tharun decides."

> And then a correction, which is better shown than hidden. Claude's first write-up said Rivet ignored a helpless Bolt in front of him. Building the test showed Bolt was at least a hundred and forty-four pixels away, out of reach. R six, as decided, doesn't touch that case. So revision three records it, with the real open question: should a low-wind Rivet step in toward a defenceless Bolt just out of reach? It isn't built. Tharun decides.

---

## Act V — The save rules

### B26 — One number, five rules · GodotDesignBoard (flow) · status OBSERVED
**Excerpt:** line 585 (Save row: "… **Tested** at A10: one value, Bolt's fastest win …"). **Cards (flow):** Read and parse: an object, or corrupt → Version first: newer = read-only, never overwritten → Validate the whole file, then set the best → Write `.tmp` in full, close, rename over.

> Assignment ten saves exactly one number: Bolt's fastest win. The rules were written before any save code, and their order is the design. Read the version before any other field. A newer file is never overwritten. Validate the whole file before anything live changes. A damaged file means a warning, and the game stays playable. And write a temporary file in full, then rename it over the old one, so a failed write can't leave half a save.

### B27 — The order, in the code · GodotDevWorkbench (code) · status OBSERVED
**Code:** `godot/game/save_store.gd` lines 61–76 at `2c48f55`, read from Git. **Notes:** "`test_save_store.gd` 42/0: round trip, missing, corrupt, newer, unwritable" · "Newer file: byte for byte unchanged after a best (NV)" · "Write: `.tmp`, then rename (lines 115–131)" · "Unreadable = newer (rev 1C, Claude's; Tharun to confirm)".

> Here's that order in the code. Version first, before any other field. Above one, the store goes read-only for the whole session: a new best is shown, never written. Version one is validated as a whole: the best must be empty, or a number up to an hour. Only then does anything live change. And the check that matters most compares bytes: a version two file is byte for byte unchanged after a new best.

### B28 — Tests never touch the real save · GodotDevWorkbench (code) · status COMPARISON
**Code:** `godot/game/main.gd` lines 162–171 at `2c48f55` (empty save path under `--script`), read from Git. **Notes:** "Primary: injectable path; `--script` → saving off" · "Backstop: `HOME=../scratch-home` on every run" · "Real HOME test: absent before, absent after" · "Quit, relaunch, confirm: Human decision pending (F14)".

> Tests must never touch a player's real save, so isolation has two layers. In code, the save path is injectable, and any session started with dash dash script, which is every test, gets an empty path: saving off. As a backstop, every run gets a scratch home folder. One honest limit: the real-folder check so far compared absence with absence, because no real win exists yet. It needs a rerun after Tharun's first win.

### B29 — The JSON float bug · GodotDesignFigure (probe panel) · status OBSERVED
**Image:** `evidence/a10/save/json-float-roundtrip.txt`, verbatim from Git (labelled "Probe output, Run 2"). **Cards:** "7/60 s back as 0.11666666666666668" · "18,393 of 215,999 tick times" · "Fix: full precision + 1e-6 s equal" · "Rev 1D: Claude's proposal, Tharun to confirm".

> And the save found a real bug, through a probe rather than a test. Godot four point seven point two's JSON parse comes back one unit in the last place off for eighteen thousand three hundred and ninety-three of nearly two hundred sixteen thousand tick times. Seven sixtieths of a second doesn't survive the round trip. So equalling your best after a relaunch counted as a new best. The fix: write full precision, and treat times within a millionth of a second as equal.

---

## Act VI — The export, and the state claimed

### B30 — Five steps to a build · GodotDesignBoard (image) · status IMPLEMENTED
**Excerpt:** line 556 (Targets: "macOS: a release export is built and runs headless (**Implemented** …)"). **Image:** the five export steps as a timeline, each with its log line verbatim from `evidence/a10/export/` (labelled "Log lines, read from Git"). **Cards:** "Pack: 169 files, no tests, tools or audits" · "No templates: exit 1, as predicted" · "ETC2/ASTC: refused, one setting" · "Final, from 2c48f55: exit 0, universal, ad-hoc".

> The export, step by step. First a pack, which needs no templates: a hundred and sixty-nine files, and nothing from tests, tools or audits. Then a release export without templates, which failed exactly as predicted. But look at that first error. It already named the next problem: an arm sixty-four build needs ETC2 ASTC textures. That one wasn't predicted. One project setting fixed it, and the final export from the A ten source is a universal app, ad-hoc signed.

### B31 — The claim, and its size · GodotDesignBoard (cards) · status PENDING
**Excerpt:** line 72 (F26, "**Implemented** | … playing it is pending"). **Cards:** "TinKnockout.zip · SHA-256 f60de182…cf9ed0" · "Headless, 300 frames: exit 0" · "Not shown: another Mac, Intel, Gatekeeper quarantine" · "Owed: a round, the save after relaunch, --print-fps".

> So here's the state claimed, and it's deliberately narrow. Export-ready on this Mac only, an Apple M four, with Tharun's play of the export still pending. The evidence: a zip with this hash, and a headless run of three hundred frames that exits clean. What it doesn't show: another Mac, an Intel Mac, a downloaded copy with Gatekeeper's quarantine. Until Tharun plays it, relaunches it and reads the frame rate, the claim stays exactly this size.

⟨TH⟩ 3: if you play the export before audio is made and record it in TEST-REPORT A10-10, B31 and B32 will be rewritten to the claim your record supports. Otherwise they say "pending".

---

## Verdict, Your Turn, outro

### B32 — VERDICT · ClaudeVerdictArtifact · ~0:30
**On screen:** artifact "walker-tinknockout-tharun-m · Assignment 10", heading "VERDICT · game source 2c48f55 · GDD v2.0". Lines: "TESTED  17 of 35 rows · 34 check runs, 0 unexpected" · "IMPLEMENTED  macOS export, built and run headless" · "CORRECTED  audit 2's write-up, in the open (revision 3)" · "PENDING  7 human rows: fair and fun, relaunch, two looks, fps, untuned numbers, R6's open question" · "PROPOSED  six nights, five toys, pickups, Versus" · "AI organised, traced and ran · Tharun owns scope, fairness and whether it's worth playing".

> Verdict. As a contract, this document is unusually honest. Seventeen rows are tested, and the export is built. One write-up was corrected in the open. Seven rows wait on a human, and most of the six-night game is still a proposal. Claude organised the requirements, traced the evidence and ran the checks. What no check can settle is whether the scope is right, whether Rivet is fair, and whether it's worth playing. That's Tharun's, and it isn't done yet.

⟨TH⟩ 4: "unusually honest" is Claude's judgement of the document, spoken as Liam's. Keep or cut.

### B33 — VERDICT: the five Supervisory Capacities · ClaudeVerdictArtifact · ~0:35
**On screen:** heading "FIVE SUPERVISORY CAPACITIES · chosen by Tharun". Five lines, each with its tag or commit (final wording follows Tharun's choices):
- "PA  Plausibility Auditing · the A9 editor run that caught what headless passed · 1561260"
- "PF  Problem Formulation · rules R1–R5 in the A9 brief, before any brain code · 76d21f6"
- "TO  Tool Orchestration · runs 0–7 in the brief's order, audits first · e305253 → 2c48f55"
- "IJ  Interpretive Judgment · forget the retreat, keep the combo; punish only in reach · 1abb64c"
- "EI  Executive Integration · the pitch cut to the overlay; every pinned timing kept · ba996e7"

> And the five supervisory capacities, with the moments Tharun chose. Plausibility auditing: an editor run in assignment nine that caught warnings and overlapping labels every headless check had passed. Problem formulation: rules R one to R five, written into the assignment nine brief before any brain code. Tool orchestration: eight runs in the brief's order, the audits before any change. Interpretive judgment: Rivet forgets his retreat, keeps his combo, and punishes only in reach. Executive integration: cutting the pitch to the overlay, which kept every pinned timing.

**⟨TH⟩ 5–9, one per capacity. These are drafts: confirm each, or replace it with your own moment.** Each draft is the FRICTIONAL.md candidate Claude judges strongest. The table speaks to you, Tharun: why each was picked, and the alternatives.

| | Draft (strongest candidate) | Why this one | Alternatives in FRICTIONAL.md |
|---|---|---|---|
| ⟨TH⟩ 5 · **PA** | A9: your F6 run in the editor found hidden warnings and overlapping labels that every headless check had passed (`1561260`) | It is your own check, and it caught what the suite passed. No A10 human check is done yet, so no A10 moment can be PA yet. | A7: the key-cycle preview showed 7 → 1 → 0 at each wrap, which the suite missed (`b4046b1`); A6: the rewind squash, fixed after your check in play (TUNING.md, Effect B rev 1) |
| ⟨TH⟩ 6 · **PF** | A9: rules R1–R5 and the budget, in the brief before any brain code (`76d21f6`) | The commit records the learner, objectives, R1–R5, budget and predictions as yours, with Claude only auditing drafts. It also set the combo carry-over that decision 1A later kept. | A10: the save rules before any save code (`ba996e7`). It is this film's own topic, but Claude drafted those rules from your choice of datum and you approved them unedited, so it is a weaker claim to your formulation. |
| ⟨TH⟩ 7 · **TO** | A10: runs 0–7 in the brief's order, audits before any game change, each run starting from HANDOFF.md (`e305253` … `2c48f55`) | The order shaped the result: the audits ran on the untouched a9 brain. | A9: the pin before the swap (`c7fd378`, then `4b084b0`) |
| ⟨TH⟩ 8 · **IJ** | A10: a rematched Rivet forgets his retreat but keeps his combo; a defenceless Bolt is punished only "in reach" (`1abb64c`) | Both are calls no check could make, and they are recorded as yours in revision 1. | A5: the controlled-values verdict; A7: keeping jab revision 1 after play (`247d64c`) |
| ⟨TH⟩ 9 · **EI** | A10: of the unbuilt pitch items, build only the frame-data overlay; the input buffer and the other pitch items stay unbuilt, so every A7 pin keeps its timing (`ba996e7`, brief §6) | It holds A7's pins, A9's brain and A10's scope together. The choice was yours in chat; "kept every pinned timing" is a consequence, not a claim about your motive. | A10: keeping Forward+ and rejecting Web, because Compatibility would put the A5 shaders and A6 particles at risk (brief §5) |

### B34 — YOUR TURN · ClaudeComposerAsk · ~0:35
**On screen:** greeting "Your turn.", runningText "over to you…". The prompt (typed): "Please use Walker to take one row of my game design document marked Human decision pending, rewrite it as a claim a player could prove wrong, and specify the one check, automated or human, that would move it to Tested. Change no code." Output lines: "■ predict first: which of your pending rows could fail?" · "  SOURCE     game source 2c48f55 · GDD.md v2.0 (e29ac3c)" · "  NARRATION  written by Claude; approved by Tharun, 2026-12-17" · "  VOICE      Liam — Kokoro am_onyx, AI text-to-speech".

> Your turn. Here's a prompt for your own design document. Please use Walker to take one row of my game design document marked human decision pending, rewrite it as a claim a player could prove wrong, and specify the one check, automated or human, that would move it to tested. Change no code. The rewrite is the point. "Rivet is fair" can't fail. "A new player wins a round within five tries" can. Look for a check you could run this week. Liam, in for Bear. Thanks for watching.

The example claim ("wins a round within five tries") is an illustration for viewers, not a Tin Knockout requirement or a measured result.

### B35 — OUTRO · ClaudeTitleOutro (OUTRO-LOCK) · ~0:05
**On screen:** "Tin Knockout, the Design Contract" · @NikBearBrown · one slug-seeded mascot · no subline. No music.

> Tin Knockout, the Design Contract. At Nik Bear Brown.

---

## Decisions for Tharun (⟨TH⟩)

1. B04: show the GDD's three inconsistencies as they are (draft), or fix the GDD first.
2. B23: keep or cut Claude's gloss "forget he was tired, but keep his rhythm".
3. B31/B32: the export claim stays "pending" unless you record your play of the export first.
4. B32: keep or cut "unusually honest".
5–9. B33: the five capacity moments (PA, PF, TO, IJ, EI): confirm each draft or give your own, with its tag or commit.

Also open for you: the title ("Tin Knockout, the Design Contract") and the greeting ("Ciao, Liam").
