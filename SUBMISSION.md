# SUBMISSION — Assignment 9

*(The Assignment 7 submission note is preserved at tag `a7`; Assignment 6's at `a6`; Assignment 5's at `a5`; Assignment 3's at `a3`; Assignment 2's at `a2`. Assignment 8, the pitch, did not change this file.)*

- **Assignment:** Assignment 9 - Teach One Game-AI Technique: Explain, Show, Try
- **Student:** Tharun Maheswararao (maheswararao.t@northeastern.edu)
- **Project name:** walker-tinknockout-tharun-m (Tin Knockout)
- **GitHub repository URL:** https://github.com/Tharun-Maheswararao/walker-tinknockout-tharun-m
- **Git tag and submitted commit SHA:** tag `a9`. The SHA is given in the Canvas copy of this note, because a commit cannot contain its own hash.
- **Game-source revision shown in the film:** `1561260`, for the game and both teaching projects (the old brain in one comparison shot is `ce488bd`, labelled on screen).
  - Later commits add only documents and film records: `teach/REPORT.md`, one line of `teach/DEBUGGING.md`, TEST-REPORT, FRICTIONAL, README, SOURCES, the film's records (`youtube/claude-liam-walker-tinknockout-tharun-m-a9-utility-ai/`, `evidence/a9/`) and this note.
  - `git diff 1561260 a9 -- godot scripts teach/starter teach/solution` is empty.
- **Godot version, renderer, and operating system:** Godot 4.7.2.stable.official.ed1daf0bf · the game: Forward+ on Vulkan 1.2.334 (MoltenVK); the teaching projects: Compatibility · macOS 15.6.1 (Darwin 24.6.0), Apple M4
- **Technique, and where it works in the game:** utility AI. Rivet, the computer's fighter, scores seven actions (retreat, rewind, block, pop, advance, jab, cutlass) in [0, 1] from response curves over his wind, both fighters' hp, the gap, the wall margin, the foe's attack state and the cooldowns, then takes the highest score; scores within 0.02 are broken by a `RandomNumberGenerator` seeded with 4242. It replaces the priority if/else in `godot/fighter/rivet_brain.gd` (curves in `godot/ai/utility_curves.gd`) and runs once per physics tick in FIGHT through `brain.think(dt)` (`godot/game/main.gd:155`). F2 toggles a read-only overlay of the scores and the choice.
- **Learner (target audience):** from `CHANGE-BRIEF.md` §2, my words: "A Godot 4 programmer or Northeastern CSYE 7270 student who has completed earlier gameplay/state/animation work (such as A7's fighter state machine and rig/animation setup) and is comfortable with GDScript classes, dictionaries, and fixed-timestep loops."
- **Exercises and their checks (starter: all FAIL; solution: all PASS):** `GODOT_PROJECT=teach/<starter|solution> ./scripts/run-test.sh <check>.gd 60`, the same check file in both projects:

  | Exercise | Check | Starter | Solution |
  |---|---|---|---|
  | 1. Normalize combat considerations (LO1) | `test_ex1_considerations.gd` | FAIL, 7 checks, 6 failed | PASS, 7/0 |
  | 2. Select actions: trade-offs, cooldown, seeded tie-break (LO2) | `test_ex2_selection.gd` | FAIL, 7 checks, 5 failed | PASS, 7/0 |
  | 3. Read-only debug overlay and boundary (LO3) | `test_ex3_debug_boundary.gd` | FAIL, 5 checks, 3 failed | PASS, 5/0 |

  Every starter failure is an assertion, with no SCRIPT ERROR. Five planted mistakes in the solution are each caught by one assertion (TEST-REPORT A9-5).
- **Measured cost per agent, at how many agents, on what machine:** 0.0054 ms per `think` (mean of 3 fresh runs: 0.0054, 0.0053, 0.0055; highest single think 0.011 ms), 1 agent at `--fixed-fps 60`, overlay off; headless with the editor binary on an Apple M4, macOS 15.6.1. Budget was under 0.10 ms (`evidence/a9/cost/SUMMARY.md`, TEST-REPORT A9-4).
- **Tryout (who, date, which exercise; or "none, effectiveness labelled predicted"):** none, effectiveness labelled predicted (`teach/REPORT.md`, TEST-REPORT A9-6d).
- **Final film URL and filename:** https://drive.google.com/file/d/1zKt3MHHYHnl4sw77Bwm5HMnM0AUCEHto/view?usp=sharing · `claude-liam-walker-tinknockout-tharun-m-a9-utility-ai.mp4` (4K 3840×2160, 9:33, 30 fps; Explain → Show → Try; Brutalist `godot-waikthrough` walker workflow; narration written by Claude and approved by me as is, Kokoro text-to-speech voice; records in `youtube/claude-liam-walker-tinknockout-tharun-m-a9-utility-ai/`)
- **Final film SHA-256:** `2a5b7554ff29800bf8b3b643091537e1b5c71f03f9a5a2a3ff1e2c8ced51196d`
- **Summary of my work:** From SOURCES.md "Who did what (A9)": I chose the technique, the learner, the three learning objectives, the observable rules R1–R5, the boundaries, the budget, the exercise plan and the predictions (`CHANGE-BRIEF.md` v1.3), and wrote the dated R2 revision, "Hold the block"; added the A9 wrapper; approved the Step 2 and Step 3 plans, chose to pin the old brain's block flicker as it was, chose the `teach/` licence and chose to run no tryout; wrote `teach/TUTORIAL.md` (including the rewritten challenge), `teach/DEBUGGING.md`, `teach/REPORT.md` and the "In my words" lines in FRICTIONAL.md; did the human checks (the F2 overlay, the four scenarios in play, and F6 on the starter in the editor, which found the hidden warnings and overlapping labels); made the film plan's decisions, chose its sources and approved its narration. Claude Code wrote the facts file, CLAUDE.md draft, the legacy pin and rule tests, the utility brain, curves, overlay, scenarios and `main.gd` hookup, the re-pin and cost script, the starter and solution projects and their checks; ran the probes, mutations and fresh-clone follow-through; drafted TEST-REPORT, README and SOURCES; and built the film.
- **Known limitations:**
  - No learner tryout, so nothing shows whether the teaching works for a learner; every effectiveness claim is predicted.
  - The teaching solution dithers in `low_wind_retreat` around wind 36 and gap 160–170 (434 action changes in 900 ticks). The game's Rivet does not, because of its commitment flag; in the tutorial this is the challenge.
  - Exercise 1 checks range and ordering, not magnitudes, so a consideration that is too weak but points the right way passes.
  - Headless runs draw nothing and print no GDScript analyzer warnings; the overlay's look, F6 in the editor and the warnings needed a person at the editor.
  - The cost was measured headless with the editor binary at one agent, not in an exported build.
  - The seeded tie-break revises the GDD's "no randomness" rule; the brief records the change and `GDD.md` is unchanged.
  - The film was built by Claude in the same session as the code; it passed the workflow's checks.
- **Changed games since Assignment 2:** no.
