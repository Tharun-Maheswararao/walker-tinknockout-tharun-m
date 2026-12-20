# SOURCES — Tin Knockout

## What this project started from

- **An empty Godot 4.7 project.** No game code was copied from walker-jumpman or from my Assignment 1.
- **Patterns borrowed (not code):** from my Assignment 1, [walker-jumpman-tharun-m @ bb63748](https://github.com/Tharun-Maheswararao/walker-jumpman-tharun-m), itself an extension of [nikbearbrown/walker-jumpman @ 9387542](https://github.com/nikbearbrown/walker-jumpman):
  - the 640×360 viewport scaled to 1280×720 (×6 = 3840×2160 for film capture)
  - tests as `SceneTree` scripts that drive the game through the real `Input` path
  - capture scripts that never write gameplay state
- **Planned vs. actual:** the plan was to start from walker-jumpman/A1. Once the game became a fighting game, none of the platformer code applied, so I credit the empty project plus these patterns.

## Generative models (all run locally on an Apple M4, 16 GB, no paid services, no API keys)

| Model | Version (Hugging Face revision) | Used for | Where it ran | License / terms |
|---|---|---|---|---|
| **SDXL-Turbo**, `stabilityai/sdxl-turbo` | `71153311d3dbb46851df1931d3ca6e939de83304`, fp16 weights | All art: Bolt reference + 11 poses (Rivet is a recolour), environment, 4 props | local, PyTorch 2.14.1 MPS, diffusers 0.40.0 | **Stability AI Non-Commercial Research Community License** (`sai-nc-community`, [LICENSE.md](https://huggingface.co/stabilityai/sdxl-turbo/blob/main/LICENSE.md)). Non-commercial: acceptable for coursework, stated here. |
| **AudioLDM 2**, `cvssp/audioldm2` | `c8e7e189d324425c05c4c2f81214041ef4107983` | All 6 sound effects | local CPU, diffusers 0.40.0 `AudioLDM2Pipeline` (+ a small compatibility patch, see below) | **CC BY-NC-SA 4.0** (non-commercial, attribution, share-alike) |
| **MusicGen-small**, `facebook/musicgen-small` | `4c8334b02c6ec4e8664a91979669a501ec497792` | Music loop | local CPU, transformers 5.18.0 | **CC BY-NC 4.0** (non-commercial, attribution) |

**Attribution:** sound effects generated with AudioLDM 2 (Liu et al., CVSSP, University of Surrey). Music generated with MusicGen (Meta AI). Art generated with SDXL-Turbo (Stability AI).

**Compatibility patch:** transformers 5 removed `GenerationMixin` from `GPT2Model`, which AudioLDM 2 relies on. `tools/gen/gen_audio.py` binds that one helper back onto the model instance. I checked that this doesn't break prompt conditioning: two different prompts with the same seed give outputs with correlation 0.21, i.e. clearly different.

**No reference images, artist names, brands, copyrighted characters or existing recordings were used in any prompt.** Every prompt is in [ASSET-LOG.md](ASSET-LOG.md).

## Asset log

**[ASSET-LOG.md](ASSET-LOG.md)** has one row per generation batch (284 generations, 62 batches). Each row has the exact prompt, seeds, settings and init image, plus the outcome, the reason, and the edits applied. It is built from the machine-written `tools/gen/gen-log.jsonl`. Rejected outputs are in `design/rejected/` as contact sheets.

**To reproduce a row**, for example the accepted jab pose:

```bash
python tools/gen/make_inits.py --ref        # rebuild the init sketches
python tools/gen/gen_image.py --id CHAR-JAB --tag v2-st0.6 --init raw/inits-ref/jab.png --strength 0.6 --steps 8 --seeds 43 \
  --prompt "throwing a straight punch forward, 2d cartoon game sprite of a tin wind-up toy deep sea diver, polished brass helmet with two antennae, red enamel tin suit with rivets, yellow mitten gloves, steel boots, bold black outline, cel shaded, plain light grey background"
python tools/edit/process_sprites.py jab=raw/CHAR-JAB/CHAR-JAB_v2-st0.6_s43.png
```

Seeds use a CPU `torch.Generator`, so the latent noise is reproducible. On another GPU or another library version, pixels can differ slightly.

## Tools

| Tool | Version | License | Used for |
|---|---|---|---|
| Godot Engine | 4.7.2.stable.official.ed1daf0bf | MIT | the slice |
| rembg (u2net model) | 2.0.85 | MIT (u2net: Apache-2.0) | background removal |
| diffusers / transformers / PyTorch | 0.40.0 / 5.18.0 / 2.14.1 | Apache-2.0 / Apache-2.0 / BSD | running the models |
| Pillow, NumPy, soundfile (libsndfile) | — | HPND / BSD / BSD | sketches, edits, OGG Vorbis export |
| ffmpeg | Homebrew | LGPL/GPL | film assembly |
| Brutalist (course-provided) | course checkout `_brutalist/` | course terms | explainer film |

## Who did what

| | Human (Tharun) | Claude Code (Opus 5.5) | Generative models |
|---|---|---|---|
| **Concept** | Chose the game out of several directions (rejected Spider-Man, spider, cars); added weapons; rejected reusing A1's SPROCKET; picked Bolt from 4 options; approved CONCEPT | Proposed the options and trade-offs; wrote the CONCEPT / STORYBOARD / CHARACTER-SHEET / CHANGE-BRIEF drafts | — |
| **Design images** | Approved | Code-drawn storyboard thumbnails, pose targets, silhouette, collision, palette (`design/draw_design.py`) | — |
| **Prompts** | Approved direction | Wrote and revised every prompt (logged) | — |
| **Art** | **Chose the reference image** (s40 of 4 finalists) | Picked poses by the character-sheet rules (one seed for consistency; win pose s42); wrote all edit scripts | SDXL-Turbo produced every pixel of the character, environment and props, before edits |
| **Sound / music** | Asked Claude to pick (could not spend the time to listen); **listening check in the playtest** — see TEST-REPORT | Picked by **signal analysis, not listening** (`tools/edit/score_sfx.py`, `evidence/sfx-scores*.txt`); trim / pitch / loop edits | AudioLDM 2 (6 SFX), MusicGen (music) |
| **Code** | Playtested | Wrote all GDScript, tests, capture tools | — |
| **Verification** | Human playtest, sound on and muted | Automated tests, seam check, screenshots | — |
| **Film** | Watch-and-listen check of the export | Beat sheet, script, captures, assembly via Brutalist | Narration: local TTS voice (see film credits) |

---

## Assignment 3 — 3D props

| Tool | Version | Use |
|---|---|---|
| Blender | 5.2.2 LTS (Homebrew cask), macOS 15.6 Apple M4 | Modelling, .blend sources, glTF export |
| MCP for Blender ("mcp-for-blender", the community project the syllabus names) | package **2.1.9** via `uvx`; Blender add-on **1.8** | Claude Code driving my open Blender for the **castle** and **windkey**. Telemetry off (`DISABLE_TELEMETRY=true`; add-on consent off). Poly Haven, Sketchfab, Poly Pizza, Hyper3D, Hunyuan3D and Tripo left off; no `generate_3d`, `search_assets` or `import_asset` calls. |
| uv | 0.13.1 (Homebrew) | runs the MCP server |
| Godot | 4.7.2.stable.official.ed1daf0bf | glTF import, `prop_room.tscn`, headless check |
| Claude Code (Claude Opus 5.5) | 2.1.295, in the Claude desktop app | see below |

**Geometry:** all three props are built from Blender primitives by code in `tools/blender/`. No downloaded or AI-generated meshes. Colours are hex values chosen in CHANGE-BRIEF.md; there is no external colour source.

**Who did what (A3):**
- **Me:** chose the three assets (dropped the cork) and character scale; reviewed and accepted the brief; installed/approved tools; did the "Learn the window" session and screenshots; ran the MCP build session for the castle and saved `castle.blend`. Made the hand edit (toy box band → `#2E7D32`) and the Godot look check; approved the MCP calls, including the windkey's scene-clearing call 0 that auto mode had blocked.
- **Claude:** drafted CHANGE-BRIEF A3 (numbers, colours, failure cases), BLENDER-NOTES descriptions, and the "What I noticed" sentences from options I picked. Wrote all Blender code: castle and windkey via MCP in a separate session; toybox (and the first windkey) by script route. Wrote the export script, `prop_room.tscn`, `tests/check_props3d.gd` and `tools/shot_prop_room.gd`, and this session's docs. Found and fixed its own false-passing check.

---

## Assignment 5 — shaders and materials (in progress)

**Textures:** Poly Haven "Metal Plate" (https://polyhaven.com/a/metal_plate) by Rob Tuytel, CC0, four 1k PNGs downloaded 2026-11-01. The normal map used is `_nor_gl` (OpenGL); `_nor_dx` is kept only to calibrate the curl check. Full provenance and checksums: `godot/assets/textures/metal_plate/ATTRIBUTION.md`.

**Agent suggestions I adopted (typed in by me):**
- **Colour line:** `COLOR.rgb = mix(COLOR.rgb, tint_color.rgb, rewind_amount * tint_strength);`, suggested by Claude Code (Opus 5.5) on 2026-11-01 after I asked. It is in CHANGE-BRIEF A5.2 and will be the colour line of `godot/shaders/rewind_tint.gdshader`.
- **`painted_tin.gdshader` structure:** Claude suggested the file and sampler names, the order of parts, and a `fragment()` skeleton with blanks: the variable names `uv`, `metal`, `rough` and `wear`, and which built-in each line writes. I typed the whole file and filled every blank myself, including the wear edge `1.0 - wear_amount`, on 2026-11-01. The uniform lines come from my brief's A5.5 table.
- **Driver implement prompt:** `prompts/a5/prompt-2-implement.txt` was drafted by Claude Code (Opus 5.5) after I read the agent's plan in `evidence/a5/session-2-plan.jsonl`. I approved it unchanged on 2026-11-01.

**Tools (A5):**
- Godot 4.7.2.stable.official.ed1daf0bf (Forward+, Vulkan/MoltenVK), macOS 15.6, Apple M4.
- Claude Code (Claude Opus 5.5): the interactive desktop session, plus `claude -p` 2.1.308 (bundled with the desktop app) for sessions 1 and 2.
- The `claude -p` route hit the account's individual spend limit partway through session 2's implement run (overage rejected until 2026-12-01; `evidence/a5/session-2-implement.jsonl`). After that, the agent work ran in the interactive desktop session:
  - the first run of the tests;
  - two test-bug fixes;
  - the materials audit (`prompts/a5/prompt-3-audit.txt`);
  - the captures.
  Every such commit says so.
- Python 3 with Pillow, used for texel and pixel measurements.

**Who did what (A5):**
- **Me (Tharun):**
  - **Brief:** accepted Claude's proposed design decisions and material plan; computed the 18 pixel predictions by hand on paper, plus the contrast ratios and the six hint-experiment predictions; wrote the failure cases and short answers, accepting Claude's corrections to the F1–F3 check references and one phrase in short answer 4.
  - **Shaders:** typed all three, `rewind_tint`, `painted_tin` and `hint_experiment`, using the recorded suggestions above.
  - **Mutations:** ran all three, and restored the shaders each time.
  - **CLAUDE.md review:** chose Claude's four proposed edits.
  - **Audit review:** reviewed MATERIALS.md (enums, formats, three numbers traced; kept M5 open).
  - **Editor and checks:** converted the StandardMaterial3D in the editor; made the shader edit and the material edit for the one-shader-two-materials check; took the OS screenshot; playtested.
  - Annotations, LANGUAGE-NOTES, FRICTIONAL entries and the human-check verdicts: see those files.
- **Claude:**
  - **Brief support:** proposed the design decisions and material plan; measured the texels and the background, and wrote `design/a5/BRIEF-FACTS.md`; laid out the brief.
  - **Textures:** downloaded them, set their import settings and wrote the credits file.
  - **Agent sessions:** ran sessions 1 and 2 (CLAUDE.md draft; driver and test). Drafted the implement prompt, which I approved.
  - **Test fixes and checks:** fixed two test bugs; wrote the curl-check calibration, the headless probes, the hint PNG writer, the material and hint-scene builders, and the Use External wiring.
  - **Audit:** ran it (MATERIALS.md, `test_materials.gd`).
  - **Captures:** wrote the F9 capture key and the capture tools; made and measured every capture.
  - **Docs:** drafted TEST-REPORT, README and SUBMISSION.

## Assignment 6 — particle effects

**Textures:**
- Both are written by code; nothing is sourced or model-generated. See `godot/effects/textures/ATTRIBUTION.md`.
- Effect A's core uses an in-scene `GradientTexture2D`.

**Drafting help I asked for (also recorded in CHANGE-BRIEF.md's authorship block):**
- **2026-11-08, an external LLM, Claude 3.5 Sonnet:** used to draft initial bullet points for brief sections A.1–G. I reviewed and corrected them against Godot's particle behaviour, using Claude Code's review notes.
- Used Claude 3.5 Sonnet to draft the process-shader breakdown table, TUNING observations, and REFLECTION reflections, then reviewed and edited them for technical accuracy.
- **Suggested wording I adopted:** the D.3 brief revision (the rewind strip) uses wording Claude Code suggested.

**Tools (A6):**
- Godot 4.7.2.stable.official.ed1daf0bf (Forward+, Vulkan/MoltenVK), macOS 15.6, Apple M4; Movie Maker for the strips (`--disable-vsync --always-on-top`); the Visual Profiler for GPU time.
- Claude Code (Claude Opus 5.5) in the interactive desktop session. `claude -p` hit the individual spend limit on the Step 1 prompt (`evidence/a6/session-1-spend-limit.jsonl`, result event: 1 turn, $0), so every agent prompt ran in the interactive session. The handout's prompts are in `prompts/`, and Claude's plans are in `evidence/a6/step3a-plan.md` and `step3b-plan.md`.
- Python 3 with Pillow, for strip trimming and pixel measurements.
- Example 09's cost script from the chapter was not available on this machine, so `godot/tests/cost_effects.gd` was written from the handout's description.

**Who did what (A6):**
- **Me (Tharun):**
  - **Brief:** chose both effects and every value in CHANGE-BRIEF.md, with the drafting help above, and wrote every dated revision.
  - **Reviews and evidence:** reviewed CLAUDE.md and added the Headless-facts lines; took the Visual Profiler screenshot.
  - **Captures:** ran every Movie Maker capture.
  - **Mutations:** ran both Step 2 mutations.
  - **Approvals:** approved each wiring step and each tuning change, choosing the holder fix for Effect B.
  - **Verdicts:** gave the first-look notes and in-game verdicts in TUNING.md and TEST-REPORT.md.
  - **Process shader:** converted it in the editor and wrote its line references and the settings answer.
- **Claude Code:**
  - **Facts:** wrote `design/a6/BRIEF-FACTS.md` and the probes; reviewed the brief drafts; drafted CLAUDE.md.
  - **Build:** built both effect scenes, the texture scripts, the config and state tests, the preview fixtures, the wiring in `main.gd`, `SteamMount`, the cost script, the F10 key and the GPU-price fixture.
  - **Tuning:** read every strip, wrote the predictions and comparisons, and measured the frames.
  - **Docs:** drafted the TEST-REPORT, README, SOURCES and FRICTIONAL sections.

## Assignment 7 — animation

**Sprite sheet:**
- `godot/assets/props/key-bolt-sheet.png` and `key-rivet-sheet.png` are written by `godot/tools/generate_key_sheets.gd` (Claude) from the committed A2 key art: SDXL-Turbo, revision `71153311…`, prompt row PROP-KEY in `ASSET-LOG.md`; `key-rivet.png` is its recolour.
- Licence: Stability AI Non-Commercial Research Community License, as all of this project's SDXL-Turbo art.
- Each sheet is a derivative made by resizing and mirroring only.
- Credits: `godot/assets/props/ATTRIBUTION.md`.

**No new model, asset or third-party content** was used in A7.

**Drafting help for the brief:** Drafted and refined across four review rounds with Claude Code in the terminal, cross-checking the facts sheet and headless Godot probe outputs (`ba0c012`) against the codebase to catch conflicts like duplicate `KeyMount.position` writers, facing handling, and entry-tick offsets before committing (`18a3d78`).

**Tools (A7):**
- Godot 4.7.2.stable.official.ed1daf0bf (Forward+, Vulkan/MoltenVK), macOS 15.6, Apple M4; Movie Maker for the strips (`--fixed-fps 60 --disable-vsync --always-on-top`).
- Claude Code (Claude Opus 5.5) in the interactive desktop session. `claude -p` was still spend-limited until 2026-12-01, so every agent prompt ran there; the prompts are in `prompts/a7/`.
- Python 3 with Pillow, for contact sheets and pixel measurements of the strips.

**Who did what (A7):**
- **Me (Tharun):**
  - **Brief:** chose both clips, the routes, the 60 fps phase table and its poses and easing, the 8 fps cycle and its sheet recipe, the authority layout and the interrupt rules; wrote the two dated revisions.
  - **Wrapper:** replaced `scripts/run-test.sh` with the A7 wrapper (`3c43c9a`).
  - **Reviews and decisions:** reviewed CLAUDE.md and added the Headless-facts lines; approved the Step 5 plan with its four decisions and the seam fix; made the four planned pin updates' commit.
  - **Captures:** ran every Movie Maker capture (r0, r1, r2).
  - **Looks and verdicts:** wrote the first look before Claude read the strip, and both in-game verdicts; revision 2 came from my own play observation.
  - **Use It:** did the human checks (seam, registration, backgrounds, the action in play) and ran the two-clocks measurement.
- **Claude Code:**
  - **Facts:** wrote `design/a7/BRIEF-FACTS.md` and the probes; reviewed the brief drafts; drafted CLAUDE.md.
  - **Build:** wrote the sheet generator, both clip resources, the read-backs, the pins, the wiring in `fighter.gd` and `steam_mount.gd`, the structure, state and edge tests, and both previews.
  - **Verification:** ran the mutations in worktrees; found and fixed (with approval) the seam bug.
  - **Tuning:** read the strips, wrote the predictions and comparisons, and measured the frames.
  - **Docs:** drafted the TEST-REPORT, README, SOURCES and FRICTIONAL sections.

## Assignment 9 — utility AI

**No new model, asset or third-party content** was used in A9:
- **The game's new overlay** (`godot/ui/ai_debug_overlay.gd`) draws rectangles and text in code.
- **The teaching projects** (`teach/starter/`, `teach/solution/`) are greybox only: rectangles drawn in code, no images and no sounds.
- **Text** is drawn with Godot's built-in fallback font (`ThemeDB.fallback_font`), which ships with the engine.
- **The technique** is built from scratch in GDScript. Godot 4.7.2 has no utility-AI node; the code uses only the engine's own classes, such as `RandomNumberGenerator`, `Input.parse_input_event` and `CanvasLayer`.
- **Commercial games:** neither `teach/TUTORIAL.md` nor `teach/REPORT.md` claims how any commercial game uses utility AI. The film does, in its Explain part; its sources are under **A9 film** below.

**Licence for `teach/`:** MIT for the starter and solution code, CC BY 4.0 for the tutorial, debugging guide and report (`teach/LICENSE`, `b013bd1`). Tharun chose it; Claude wrote the file.

**Tools (A9):**
- **Godot:** 4.7.2.stable.official.ed1daf0bf. The game uses Forward+ on Vulkan (MoltenVK); the teaching projects use the Compatibility renderer; headless runs through `scripts/run-test.sh` (A9 wrapper, `e6c7750`). macOS 15.6.1, Apple M4.
- **Claude Code** (Claude Opus 5.5), in the interactive desktop session. The CLAUDE.md prompt is in `prompts/a9/step1-claude-md.txt`; every other step ran in the same session, with its plan and results in `evidence/a9/`.
- **Python 3 and the shell,** for mechanical edits, scratch copies (mutations, warning scans, the fresh clone) and log checks. These scratch scripts are not committed; their results are.

**Who did what (A9):**
- **Me (Tharun):**
  - **Brief:** chose the technique (utility AI for Rivet), the learner, the learning objectives, the observable rules R1–R5, the boundaries, the budget, the exercise plan and the predictions (`CHANGE-BRIEF.md` v1.3, `76d21f6`). Wrote the dated R2 revision, "Hold the block" (`240e604`).
  - **Wrapper:** added the handout's A9 wrapper (`e6c7750`).
  - **Decisions:**
    - approved the Step 2 plan (D1–D6) and the Step 3 plan;
    - chose to pin the old brain's block flicker as it was;
    - chose the `teach/` licence;
    - chose to run no tryout and to label the claims as predicted;
    - approved every commit.
  - **Writing,** in my own words:
    - `teach/TUTORIAL.md`, including the rewritten challenge;
    - `teach/DEBUGGING.md`;
    - `teach/REPORT.md`;
    - the "In my words" lines in FRICTIONAL.md.
  - **Human checks:**
    - the F2 overlay in `close_startup_threat` (`7752384`);
    - F6 on the starter in the editor, which found the hidden warnings and overlapping labels;
    - the other three scenarios in play (`bf0ed05`).
  - **Reviews:** read the CLAUDE.md draft (no changes, `feaa742`), and reviewed and corrected each draft Claude flagged.
- **Claude Code:**
  - **Facts and audits:**
    - wrote `design/a9/BRIEF-FACTS.md` and its correction (`542709b`, `9482d37`);
    - audited the brief drafts;
    - drafted CLAUDE.md (`87d8d3f`);
    - ran the baseline (`f6ee31b`).
  - **Build:**
    - the legacy pin and the rule tests, before the swap;
    - the utility brain, the curves, the overlay, the scenarios and the `main.gd` hookup;
    - the re-pin and the cost script;
    - the starter and solution projects with their three checks.
  - **Verification:**
    - the probes (block flicker, attack winds, dithering);
    - the five mutations;
    - the fresh-clone follow-through of the tutorial;
    - the measurements behind the challenge;
    - the warning scan and the fixes after Tharun's F6 check (`1561260`).
  - **Facts for Tharun's writing:** `evidence/a9/step4/real-failures.md`, `evidence/a9/report-facts.md`, and the facts in FRICTIONAL.md's A9 section.
  - **Docs:** drafted the TEST-REPORT and README A9 sections and this SOURCES section, and checked every number in Tharun's documents against its source.
  - **Formatting:** restored the Markdown lost when Tharun pasted his text, recorded below.

**A9 film** ([README](README.md), SHA-256 `2a5b7554…1196d`, 9:33, 4K). Reel: `youtube/claude-liam-walker-tinknockout-tharun-m-a9-utility-ai/`.

- **Narration:** written by Claude (`SCRIPT.md` v1, AI-written). Tharun approved it as is on 2026-12-12, so the four choices Claude drafted for him (marked ⟨TH⟩) stand unchanged.
- **Voice:** Kokoro-82M, voice `am_onyx`, run locally through `kokoro-onnx` 0.6.1 (Apache-2.0 per the model card; the toolkit folder holds no licence file). No human voice, and no paid or cloud service.
- **Picture:**
  - Gameplay: six Movie Maker captures of this game at 4K60 with scripted input, five at `1561260` and one at `ce488bd` (the old brain). Hashes are in the reel's `CAPTURE.md`.
  - Code and terminal panels: read from Git at the revision each one names, or from committed logs. Nothing was retyped.
  - Composites built by Claude with Pillow (`_tools/make_media.py`). The opening, writer, verdict, "your turn" and outro beats come from Brutalist's Remotion patterns.
- **Fonts:** EB Garamond, Inter and PT Mono (SIL OFL 1.1, licence files in `_brutalist/runtime/fonts/`). Lato is also SIL OFL 1.1, but the toolkit's Lato folder holds no licence file.
- **Workflow:** Brutalist `godot-waikthrough` in walker mode (course-provided). The handout's `show-tell` skill was missing from this checkout, so Explain uses the ai-explainer chassis instead (Tharun's decision, `evidence/a9/film-plan.md`).
- **Sources shown in the film:** checked by Claude in `evidence/a9/film-sources-check.md`; Tharun chose them.
  - **S1, The Sims:** Kenneth D. Forbus and Will Wright, *Some notes on programming objects in The Sims*, 2001 class notes, p. 3. Paraphrased.
  - **S2, Guild Wars 2: Heart of Thorns:** Mike Lewis, "Choosing Effective Utility-Based Considerations", *Game AI Pro 3*, ch. 13, §13.1. One short quote.
  - **T1:** David "Rez" Graham, "An Introduction to Utility Theory", *Game AI Pro*, ch. 9, §9.5–9.6. Concept credit on the curves beat.
  - **T2:** Kevin Dill and Dave Mark, "Improving AI Decision Modeling Through Utility Theory", GDC 2010 AI Summit. Overview page only; the talk was not watched.
  - **T3:** Dave Mark, "Architecture Tricks: Managing Behaviors in Time, Space, and Depth" (with Luke Dicken and Dino Dini), GDC 2013 AI Summit. Overview page only.
  - **T4:** Mike Lewis and Dave Mark, "Building a Better Centaur: AI at Massive Scale", GDC 2015 AI Summit. Tharun chose it, but it is not shown in the film; it stays in the sources check.
- **Tools:** Remotion 4.0.486, ffmpeg 9.0.2 (Homebrew), Pillow, Python 3.
- **Who did what (film):**
  - **Tharun:** made the film plan's four decisions (the ai-explainer chassis, how sources are found and picked, AI-drafted narration reviewed before audio, built in this session; `evidence/a9/film-plan.md`); chose the sources; chose to look for a natural tie rather than stage one; approved the narration; uploaded the film.
  - **Claude Code:** wrote the film plan and the sources check; wrote the capture driver and ran the captures; found the natural tie by a headless sweep; wrote the narration, the beat sheet and the composites; ran the render and every check (`_qc/`); `_qc/HUMAN-REVIEW.md` is Claude's review, not a human's.

**Claude's edits and suggestions adopted in `teach/TUTORIAL.md`** (the handout asks for every adopted Claude edit to be recorded here). The tutorial's explanations are Tharun's.

- **Formatting by Claude (2026-12-11), at Tharun's request ("Yes, restore and save"):**
  - What changed:
    - the `#`, `##` and `###` heading marks;
    - blank lines between paragraphs;
    - the `mermaid` tag on the diagram fence;
    - the `bash` tag on the command fences.
  - The paste had lost them in copying.
  - No words changed: the saved file and the paste have the same 1,294 words, compared after removing the added Markdown.
- **Suggestions from Claude's two reviews that Tharun took into his own text:**
  - **Commit references:** the old brain is "up to `ce488bd`", and the swap is `4b084b0`. Claude's first wording caused an error here.
  - **Running the commands:** from the repository root, with `godot` on the `PATH`.
  - **Response curves:** that the theory should cover response curves, and that multiplying means "all must hold" and `1 - x` means "unless x".
  - **The diagram's chain of files:** `ArenaSnapshot` → considerations (Ex1) → `action_scores()` (provided) → selector (Ex2) → intent, and the overlay (Ex3).
  - **The cooldown:** the agent sets `pop_cd = 2.8`.
  - **The overlay:** `_ready()` already hides it.
  - **Opening a scene by hand:** importing `teach/starter/project.godot` in the Project Manager.
  - **Where to add a test:** the challenge's test goes in `teach/starter/tests/`.
  - **The challenge's "wind = 36":** this was Claude's estimate from the formulas. Claude then measured it in the solution: the agent flips between advance, retreat and rewind at wind 35–37 and gap 160–170, with 434 action changes in 900 ticks (`evidence/a9/step4/probe_jitter.log`).

**`teach/DEBUGGING.md`** is Tharun's text. He wrote it from Claude's facts list, `evidence/a9/step4/real-failures.md`. Claude gathered that list from the committed logs. Every quoted output comes from it, and Claude checked each one against its log.

- **Formatting by Claude (2026-12-12):** restored the `#`, `##` and `###` heading marks, which the paste had lost. No words changed.
- **Suggestions from Claude's review that Tharun took into his second version:**
  - **`Logger`:** it was an inner class, `class Logger extends Node`, not a `class_name`.
  - **Stray periods:** removed the lone `.` after four code blocks.
  - **The tryout:** added a "From the tryout" section to fill in after the tryout.
  - **The intro:** it now says some entries come from building the game itself.

**`teach/TUTORIAL.md`, challenge section, rewritten by Tharun (2026-12-12).** The rewrite follows Claude's follow-through of the tutorial (`evidence/a9/step4/follow-through.md`, F1–F3) and Claude's check of a first revision (`evidence/a9/step4/follow-through/challenge_v2_check.md`).

- **Facts taken from Claude's measurements:**
  - **The bonus's place:** inside the scorer branch of `agent.gd`; elsewhere it breaks the Ex2 tie checks.
  - **The numbers:** 398, 88 and 37 changes, and the target of under 40.
  - **Commitment:** a bonus alone does not bring wind past 50.
  - **The test:** how to write and run it.
- **Formatting by Claude:** restored the `##` heading and tagged the command fence `bash`. No words changed.

**`teach/REPORT.md`** is Tharun's text, written from Claude's facts sheet (`evidence/a9/report-facts.md`, `e7f5c39`).

- **Formatting by Claude (2026-12-12):** restored the heading marks, bullet and numbered lists, the four tables (the paste had turned them into tab-separated lines) and the paragraph breaks. No words changed, and no code formatting was added.

---

## Assignment 10 — the final project

**No new model, asset or third-party content was added in A10:**
- **The menus, the best-time text and the F3 overlay** use Godot's `Button` and `CanvasLayer` nodes and the engine's built-in fallback font. No images.
- **The prop room's key drop** reuses the A3 props, unchanged: the castle, the winding key `.glb` and the toy box. The A5 toy-box material and the Poly Haven metal-plate textures (CC0) are also reused.
- **No addon** was used.

**Tools (A10):**

| Tool | Version | Licence | Used for |
|---|---|---|---|
| Godot Engine | 4.7.2.stable.official.ed1daf0bf | MIT | the game, headless tests, the export |
| Godot export templates | 4.7.2.stable, `Godot_v4.7.2-stable_export_templates.tpz`, SHA-512 checked against the release's `SHA512-SUMS.txt` | MIT | `--export-release` for macOS. Downloaded and installed with Tharun's approval (2026-12-17); not in the repository |
| Claude Code | desktop app, model Claude Opus 5.5 (`claude-opus-5-5`) | Anthropic terms, through Northeastern access | every agent run (below) |
| `codesign`, `file`, `shasum`, `unzip` | macOS 15.6.1 system tools | Apple | inspecting the export |
| Python 3, the shell | system | PSF / GPL | mechanical edits, scratch probes, log checks |

**How the agent runs were made:** one interactive Claude Code session, not `claude -p`. Each run followed `CHANGE-BRIEF.md` §9 and ended by rewriting `HANDOFF.md`, and Claude committed between runs on Tharun's instruction. The handout's suggested `claude -p` scoping was not used. So **no `session-N.jsonl` files exist**; the session's own transcript is the record.

**Who did what (A10):**
- **Tharun (me):**
  - **Decisions, in chat, 2026-12-17:**
    - the export target, macOS, and downloading the templates;
    - the persisted datum, Bolt's fastest win;
    - Claude drafts the brief, I edit it; then "commit it as is under my name";
    - of the unbuilt pitch items, build the frame-data overlay only;
    - build the small 3D interaction, and link it from the title;
    - after reading the audits: reset the retreat only, keeping the combo carry-over (revision 1A), and punish a defenceless Bolt in reach (revision 1B).
  - **Approved:** the brief, as drafted (`ba996e7`, under my name); the template download.
  - **Done 2026-12-20:** every A10 human check, in my notes given in chat and quoted in TEST-REPORT.md A10-4 to A10-13 (Claude added only the machine evidence beside them); revisions 1–3 confirmed and the step-in question answered (brief revision 4, my text); the FRICTIONAL "In my words" lines and the five capacities written (my text, given in chat and pasted by Claude); both films uploaded. Also still to do: any playtesters' names.
- **Claude Code (Opus 5.5):**
  - **Drafted:** `CHANGE-BRIEF.md` (approved as is) and its revisions 1–3 (recorded as Claude's, for me to confirm).
  - **Wrote:**
    - `scripts/run-all-checks.sh`;
    - both audits in `godot/audit/`;
    - `save_store.gd`, `menus.gd`, `frame_data_overlay.gd`, `prop_room_play.gd` and `.tscn`;
    - the changes in `main.gd`, `hud.gd`, `controls.gd` and `rivet_brain.gd`;
    - the six new tests;
    - `export_presets.cfg`;
    - the ETC2/ASTC setting.
  - **Ran:** every run, check, mutation and probe; the exports; the clean-clone rehearsal.
  - **Drafted the SUBMISSION.md summary of my work** from this "Who did what" record; I approved it as is on 2026-12-20 ("use it as it is").
  - **Drafted these documents:** HANDOFF.md (each run), the A10 sections of README, TEST-REPORT, this file and FRICTIONAL (facts only), PERFORMANCE.md, LICENSE, GDD.md v2.0's status labels, and SUBMISSION.md.
  - **Caught and fixed its own mistakes:** the audit instruments (three times), `test_a10_round_rules` v1, the "in front of him" wording, and the baseline run count. Each is listed in TEST-REPORT.md A10-14 and A10-1.
- **Playtesters and feedback:** none yet. Name anyone who plays it here, with what they said.

**Labor-separation disclosure (A10).** The syllabus's exact wording was not available in this checkout. Tharun should check this against the syllabus before submitting.

| Walker stage | Human (Tharun) | AI (Claude Code) | Stage reached in A10 |
|---|---|---|---|
| Game brief | made the decisions; approved the draft unedited | drafted the brief and revisions | done (`ba996e7`, revisions 1–3) |
| Build | chose what to build and the audit responses | wrote all code and tests | done (`2c48f55`) |
| Playtest | played the full session and against Rivet in the exported app (2026-12-20) | ran scripted routes only (not playtests); checked the save and logs against my notes | **done**, one player (me); no other playtesters |
| Inspect | chose the responses to the audits | ran audits, probes and mutations; found five revisions' causes | done; my look checks recorded 2026-12-20 |
| Revise | decided revisions 1A and 1B | implemented them; recorded 1C, 1D, 2, 3 | done; 1C, 1D, 2 and 3 confirmed by Tharun 2026-12-20 (brief revision 4) |
| Export | approved the template download | built and inspected the export | release built; played by me 2026-12-20 |

**The five Supervisory Capacities** are Tharun's to name in FRICTIONAL.md, with one moment each. Claude listed **candidate moments with their citations** there, for Tharun to choose from or replace. None is claimed as his until he writes it.
