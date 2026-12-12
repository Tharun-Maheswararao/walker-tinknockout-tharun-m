# A9 film plan (Claude draft, 2026-12-12, for Tharun's approval)

Nothing here is rendered or captured yet. This is the plan the film session follows once Tharun approves it.

## Rules it follows

- **Handout:**
  - one landscape film, at most 15 minutes: Explain (short) → Show (longest) → Try (the rest), then the close;
  - Walker opening and summary, then Verdict → Your Turn → regular outro;
  - AI narration (Liam) is allowed;
  - reconstructed views, scripted-input captures and held frames are labelled on screen;
  - native 4K landscape; watch the final export;
  - MP4 not in GitHub; filename and SHA-256 in the README;
  - beat sheet, script, prompts and evidence/coverage records committed.
- **Workflow:** `_brutalist/skills/make/godot-waikthrough/SKILL.md` in `walker` mode, the same chassis as the A3–A7 films. Its riff, ai-explainer, capture-and-coverage, RENDER-TARGETS, OUTRO-LOCK and PIPELINE-SAFETY docs are read in full before production.
- **show-tell skill:** not in this checkout (`_brutalist/skills/make/` has no `show-tell`). The handout says to request the course version. Until it arrives, Explain uses the ai-explainer chassis that godot-waikthrough already points to.
- **Reel folder:** `youtube/claude-liam-walker-tinknockout-tharun-m-a9-utility-ai/`.

## Revision shown

- **Game and exercise source:** `1561260`. `git diff 1561260 HEAD -- godot teach/starter teach/solution scripts` is empty at `fdc8ee7`, so the film shows exactly what is submitted.
- **Capture:** from a `git archive` copy with only the window override changed to 3840×2160 (as in the A3–A7 films). The repository itself is not touched.
- **Order afterwards:** film docs commit → tag `a9` → fresh-clone verify. Following the handout, the final commit adds only film documentation, and SUBMISSION names both revisions.

## Beats (target about 12 min, hard cap 15:00)

| # | Segment | About | What is on screen | Source |
|---|---|---|---|---|
| B00 | Walker opening | 0:20 | ClaudeComposerAsk: a Walker ask for "teach utility AI with Rivet's brain" | RECONSTRUCTED PROMPT, labelled illustrative |
| B01 | Summary | 0:25 | What was built: Rivet's utility brain, F2 overlay, 3 exercises, 0.0055 ms per frame | measured numbers from `evidence/a9/cost/` |
| B02–B04 | **Explain** | 2:30 | considerations → response curves → argmax with the 0.02 tie window and the 0.1 idle floor; why games use it compared with an if/else chain; real examples with sources; the learner and LO1–LO3 | one drawn picture per beat; the examples need verified sources (see Decision 2) |
| B05–B10 | **Show** | 5:30 | four named scenarios with F2 on: `close_startup_threat` (block held through the active window), `low_wind_retreat` (retreat, then rewind), `long_range_pop` (pop, then cooldown), `low_hp_finisher` (jab beats retreat); then old brain vs new on the block flicker | real 4K Movie Maker captures, SCRIPTED INPUT labelled; per-tick logs |
| B11–B13 | Show: key lines | 1:30 | `rivet_brain.gd` / `utility_curves.gd`: curve, scoring, tie-break and idle floor, each followed by the clip it produces | code verbatim at `1561260`, editor view reconstruction labelled |
| B14–B17 | **Try** | 2:30 | Ex1 from the starter: run the check → real FAIL output with its teaching message → the fix → real PASS output; then the score-edge jitter challenge from the tutorial (399 changes → under 40) | real terminal output from fresh runs, not typed text |
| B18 | Close | 1:00 | what the checks prove and don't (a check passing ≠ understanding), no tryout (effectiveness predicted), one next step, human vs AI contributions, revision `1561260` | TEST-REPORT, REPORT, SOURCES |
| B19–B21 | Verdict → Your Turn → outro | 0:50 | Verdict separates working, untested and planned; Your Turn invites the jitter challenge; regular outro card | OUTRO-LOCK |

## Captures needed

1. **Four scenarios, F2 on:** `--scenario=<name>`, `--fixed-fps 60`, `--disable-vsync --always-on-top`, Movie Maker. Bolt is driven only through `Input.parse_input_event`, and F2 is pressed the same way. A film driver lives in the reel's `_tools/` (not part of the game). One log line per tick: Rivet's chosen action, its top scores and its state.
2. **Old vs new brain:** the same input against the legacy brain (P2 block flicker) and the utility brain. The legacy brain is captured from `ce488bd`, the last commit before the swap (`4b084b0`); its `rivet_brain.gd` is unchanged from `ed3c096`. It is labelled as the old revision.
3. **Ex1 terminal runs:** the starter FAIL and the solution PASS, run fresh through `scripts/run-test.sh`, with the output saved verbatim.

## Narration and credits

- The narration is written by Claude (Liam voice, Kokoro `am_onyx`). It explains the technique in its own words and does not reuse Tharun's tutorial prose.
- The narration is recorded in SOURCES as AI-written. Tharun reviews it before audio is generated and watches the final export.
- A human-play capture is optional. If Tharun records himself playing one scenario, the film can show it labelled "human play".

## Tharun's decisions (2026-12-12)

1. **show-tell:** build Explain on the ai-explainer chassis now. SOURCES will note that show-tell was missing from the checkout.
2. **Commercial examples:** Claude searches for talks or postmortems and brings back only sources it could open. Tharun picks which ones the film cites.
3. **Narration:** Claude drafts it, recorded in SOURCES as AI-written. Tharun reviews it before any audio is made.
4. **Where:** this session, beat by beat, with Tharun's approval.
