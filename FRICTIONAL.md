# FRICTIONAL — design log, Tin Knockout

Dated entries, written as the work happened. "Human" = Tharun (me). "Claude" = Claude Code (Opus 5.5): plans, prompts, code, code-drawn sketches. "Model" = the generative model named in the entry.

## 2026-10-05 — choosing the game

- **Wanted:** a game for the whole semester, not just this assignment, that is fun to play and where the art, sound and music all come from one idea.
- **Explored:** Claude proposed several directions (a tin wind-up toy, a hermit crab, a lantern moth). I asked about something like a friend's Spider-Man project. Claude pointed out that copyrighted characters are banned by the assignment, so I kept only the swinging *mechanic* as an option (a jumping spider). I then asked for fighting-game ideas, then car ideas, before choosing.
- **Decided:** **Tin Knockout**, a tin wind-up toy fighting game, because the spring-as-stamina idea gives every attack a cost and ties the mechanic to the sound (ratchet, clang) and the music (a music box that winds down). I added **swords, guns and other weapons**; we agreed they must be *tin toy* weapons (cutlass, cork pop-gun) to keep the world coherent, and that weapons are separate sprites so the pose count doesn't multiply.
- **Rejected:** reusing SPROCKET, my code-drawn character from Assignment 1. Claude suggested it for semester continuity; I wanted a more creative, new character. From four new options I chose **Bolt**, a tin deep-sea diver with a porthole face. Claude's argument that a round helmet is easier for an image model to repeat consistently was part of why.
- **Scope decision:** the assignment is due 2026-10-06 23:59, one day away. The slice is cut to Bolt vs a recoloured Rivet, three weapons, one arena. Real AI, more weapons and pickups are next steps.
- **Human / Claude / model:** decisions above are mine; options, trade-offs and the CONCEPT draft are Claude's, approved by me. No generative model used yet.

## 2026-10-05 — design docs before generation

- **Wanted:** a written spec that the generated images and sounds can be judged against.
- **Did:** CONCEPT, STORYBOARD (7 panels), CHARACTER-SHEET (12 poses), CHANGE-BRIEF. Sketches are **code-drawn by Claude** (`design/draw_design.py`), not hand-drawn and not generated; they define proportions, poses, the collision boxes and the palette.
- **Found before generating:** the contrast check (`design/character/contrast-table.md`) shows Rivet's verdigris suit at **1.07:1** against the planned gravel colour, so it would vanish. Bolt's outline and boots are weak (1.5–2.0:1) against the dark bowl. This became predicted failure F4 and a prompt requirement (a lighter background band and rim light).
- **Still unresolved:** whether SDXL-Turbo can hold Bolt's proportions across 11 poses (F1). I expect it won't on plain text prompts, so the plan is one reference image, then img2img or a pose sheet.

## 2026-10-06 — Bolt's reference image (ASSET-LOG CHAR-REF v1–v7)

- **Wanted:** one image of Bolt that passes the sheet's consistency rules (brass helmet ≈ 40 %, one window with two eyes, key on the back, mitten gloves) and reads as a flat illustrated tin toy, not a photo.
- **Asked / got:** SDXL-Turbo, txt2img, 4 steps, cfg 0.
  - **v1:** a long prompt gave **photos of real toys**. The prompt was over CLIP's 77-token limit, so "plain light grey background" was silently dropped. One seed came out solid black (an fp16 NaN on the Mac GPU).
  - **v2:** a shorter prompt with the style words first gave the right cartoon style, but **red helmets and no eyes**.
  - **v3:** adding "porthole" put the **whole picture inside a porthole frame**.
  - **v4:** "face window" made **the whole suit gold**.
  - **v5–v7:** I switched to **img2img from Claude's code-drawn spec sketch**. v5 strengths 0.5/0.6/0.7 gave identical images, because turbo runs int(steps × strength) = 2 steps for all three (a setting mistake, caught by comparing the outputs).
- **Decided:** Claude put up 4 finalists against the rules. **I chose s40 (v6, strength 0.75):** it passes 5 of 6 rules, fails only the eyes, and adds two antennae. Edit: eyes painted on the glass (`tools/edit/paint_eyes.py`). The "key" in the generated art reads as a black nozzle, so the key became a separate prop that code spins during rewind (pillar 1).
- **Human / Claude / model:** the choice was mine; the prompts, finalists and edit script were Claude's; the pixels came from SDXL-Turbo.
- **Still unresolved:** the reference has richer paint than the poses that came after it (next entry).

## 2026-10-06 — deriving 11 poses (CHAR-* v1, v2, v3)

- **Wanted:** the same Bolt in 11 poses (sheet P02–P12) at the same scale, so they line up with one hurtbox.
- **Got:** v1, with the plain sketch as init, made **a different diver for every seed**. This is predicted failure **F1, confirmed** (`design/rejected/CHAR-JAB.jpg`).
- **Changed:** the inits now copy the accepted reference's features (antennae, yellow gloves, grey glass), use 8 steps, and run at strengths 0.6 and 0.7.
  - v2 at 0.6 held the identity, but looked flatter.
  - v3 (0.75 and 0.85) brought back the rich paint *and* the drift.
- **Decided (Claude, by the sheet's rules; I didn't review each pose):**
  - **Consistency over detail:** 0.6 with seed 43 for every pose, because detail is lost at 112 px and drift is not.
  - The win pose at s43 had no raised fist, so I used s42.
  - The eyes were lost at 0.6, so they are painted on every pose, at a position computed from the sketch geometry.
- **Human / Claude / model:** the selection rule and code were Claude's; the outputs were SDXL-Turbo's. I did not review the pose picks one by one.
- **Still unresolved:** the poses are flatter than the reference image, and only 4 seeds were tried per pose.

## 2026-10-06 — sounds and music (SFX-*, MUS-WALTZ)

- **Wanted:** six one-shots that match "Tin you can hear" (clang, shing, pop, one click, wind-down, ding) and a waltz loop without a click.
- **Got:** AudioLDM 2 needed a compatibility patch to run with transformers 5. It filled every clip with several seed-shaped hits. Claude checked the patch didn't break prompt conditioning (two prompts on the same seed: correlation 0.21).
- **Decided:** I was asked to listen and pick, and **I asked Claude to pick for me.** Claude cannot hear, so it scored each candidate on attack, decay, number of hits, tonality and pitch drop (`tools/edit/score_sfx.py`, `evidence/sfx-scores*.txt`).
  - It re-trimmed every clip from the loudest hit, because v1 trims started on noise.
  - **It overrode its own scorer twice:**
    - cutlass `v2_s5` was a 13 ms tick, not a shing, so it took `s2`;
    - the bell's 25 "hits" were its shimmer, so it took `v2_s13`.
  - No EMPTY candidate fell in pitch, so it applied a pitch-fall edit.
  - Music: s2 had the cleanest 8-bar seam.
- **Human / Claude / model:** **the sound choices are Claude's analysis, not my ears.** I say this plainly here and in SOURCES. The outputs were AudioLDM 2 and MusicGen.
- **Still unresolved:** whether they *sound* right. That's my listening check in TEST-REPORT section 8.

## 2026-10-06 — building and testing the slice

- **Sprite / hurtbox:** the first screenshots showed the sprites about 80 px off their hurtboxes (`evidence/screens/before-fix/`). Cause: a centred sprite *plus* a feet offset. Fixed with `sprite.centered = false`.
- **Tests:** the first run had **8 of 24 failing** (`evidence/tests/run-01-setup-bug.txt`).
  - A frame trace showed the cause: my test froze Rivet's brain 3 frames after the round started, and Rivet shot a cork in that window.
  - Fixed the test order. No expected value changed. I also added a 1.5 s pop-gun cooldown at round start.
  - Now 25/25.
- **Stun-lock (found by the film dry run):** EMPTY fired 6 times in one round. A hit at 0 wind went HURT → EMPTY → hit again, until KO. That's a real design bug, not a test artefact. **Rule change:** HURT always returns to IDLE, and a 0-wind toy can't walk, only rewind. Now 1 EMPTY per round.
- **F4 re-check on the real background:** Rivet's suit is 2.35:1 (better than predicted). But Bolt's yellow helmet against the pink castle at his start position is 1.02:1 luminance. **Not fixed**; recorded as a limitation and a next step.
- **Human / Claude:** all code and tests were Claude's. These observations come from Claude's screenshots and test runs.

## 2026-10-06 — scope and time (retrospective note)

The Claude app was closed overnight for longer than either of us realised. Work resumed at about 15:50 with 8 hours left. To fit the deadline, the film was handed to a separate Claude agent working from a written brief, while the docs were written in parallel. My own playtest and listening check happened (or didn't) as recorded in TEST-REPORT section 8.

## 2026-10-06 ~20:00 — my playtest

- **Played** a sound-on round, then a muted round (M + N).
- **What I found:** the game and the characters feel **very simple**, and with sound on it was "full of metal sounds". With effects off (N) **the music alone is fine**, so the problem is the dense tin effects, mostly the rewind clicks (4 per second while held), not the music. **Muted, it still works**: I could follow the fight.
- **Decided:** not to change the game tonight, because the film is built on the frozen revision `64c037a`. Claude had started warmer music candidates before I narrowed it down; we stopped them once I said the music was fine.
- **Next:** a quieter, lower rewind click (or one per half-turn), effects about 6 dB under the music, and richer character art. The simplicity is the cost of choosing consistency over detail in the pose pass.
- **Human / Claude:** the observations are mine; Claude recorded them and proposed the next steps.

---

# Assignment 3 — 3D assets with Claude, the Blender MCP and Blender

## 2026-10-14 — tool setup (run by Claude at my request; I approved each install)

- **Installed:** `brew install uv coreutils` → uv 0.13.1, coreutils (gives `timeout` on PATH). `brew install --cask blender` → **Blender 5.2.2 LTS**, not the chapter's 5.1.2. Godot was already 4.7.2.stable.official.ed1daf0bf.
- **MCP package:** `uvx` resolved `mcp-for-blender` **2.1.9**, the version the assignment describes.
- **Registering the server failed as the chapter wrote it.** `claude mcp add -e DISABLE_TELEMETRY=true blender -- uvx mcp-for-blender` gave: `Invalid environment variable format: blender, environment variables should be added as: -e KEY1=value1 -e KEY2=value2`. Claude Code 2.1.295 reads `-e` as taking several values, so it swallowed the server name. **Fix:** put the name first: `claude mcp add blender -e DISABLE_TELEMETRY=true -- uvx mcp-for-blender`. `claude mcp get blender` then showed local scope (this project only), `DISABLE_TELEMETRY=true`, Status ✔ Connected. That status only means the server process starts; it does not show the add-on in Blender is reachable.
- **`claude` was not on PATH.** This machine runs Claude Code inside the desktop app, so Claude called the app's bundled CLI by its full path.
- **`uvx mcp-for-blender install-addon` failed:** `Could not find a Blender user addons directory. Set BLENDERMCP_ADDONS_DIR to your Blender scripts/addons path, or install addon.py manually from the repo.` Likely cause: Blender had just been installed and never opened, so its user folder did not exist yet. Next: open Blender once, then retry.
- **Retry after I opened Blender once:** `install-addon` succeeded and wrote `~/Library/Application Support/Blender/5.2/scripts/addons/blender_mcp.py`. So the first failure was the missing user folder, as guessed.
- **Claude read the add-on before I enabled it** (6,441 lines). It binds `localhost:9876`. `auto_start_server` defaults to **True**, which confirms the assignment's warning: the socket opens every time Blender starts while the add-on is enabled. Poly Haven, Hyper3D, Hunyuan3D, Sketchfab, Tripo, Poly Pizza and telemetry consent all default to **False**. The add-on's own `bl_info` version is **1.8**, not the package's 2.1.9, so SOURCES should give both.
- **Enabling it in the Blender that was already open failed.** I ticked *Interface: MCP for Blender* and got `Add-on not loaded: "blender_mcp", cause: No module named 'blender_mcp'`. Preferences still listed it (version 1.8, Legacy (User)). **Diagnosis, by Claude:** that Blender started before `scripts/addons` existed, so the folder was not on its Python `sys.path`. A fresh headless Blender (`blender -b --python-expr …`) had the folder on `sys.path`, enabled the add-on without error (`ENABLED True (1, 8)`), and reported port 9876 with auto-start on. **Fix:** quit Blender completely and reopen it, then enable. The install-addon message's "or restart Blender" was the step that mattered; disable/enable alone was not enough.
- **After I quit (⌘Q) and reopened Blender, it worked.** The add-on enabled with no error. My screenshot (`evidence/blender/01-mcp-connected-port-9876.webp`, 21:54) shows the N-panel tab *MCP for Blender*: "Connected on port 9876", a **Disconnect** button, and "Addon 1.8 · up to date". Poly Haven, Sketchfab, Poly Pizza, Hyper3D Rodin and Tencent Hunyuan 3D are all unticked. The panel is a fourth wording: the README's *Start MCP Server* / *Connect to Claude* and the code's *Connect to MCP server* were all claims, and since it auto-started I never saw a start button. **Claude's independent check:** `lsof` shows Blender (pid 11697) listening on **127.0.0.1:9876 only**, not on all interfaces. This proves the socket is up on localhost; it does not yet prove Claude Code can drive Blender. That needs a real `get_scene_info` call from a new session.

## 2026-10-14 ~22:50 — learning the window, and choosing the assets

- **My session:** I looked around Blender, opened the N sidebar's Item tab, and took `evidence/blender/02-interface.webp` (22:47). Claude pointed out the default cube reads Scale 1.000 but Dimensions 2 m. That feeds my "wrong size" prediction.
- **BLENDER-NOTES.md:** I asked Claude to write the six descriptions. Claude drafted them and labelled them as its own, because the assignment asks for my own words. The "What I noticed" lines are left for me to fill in.
- **Assets (my decision):** I first picked four: sunken-castle ornament, winding key pickup, cork harpoon ammo, toy-box crate. The assignment allows three, so **I dropped the cork**, Claude's suggestion. At one or two shapes it would show the least about the workflow. The three are the **sunken-castle ornament** (environment), the **winding key pickup** (collectible) and the **toy-box crate** (prop).
- **Scale (my decision):** character scale, **Bolt = 1.8 m**, so normal Godot camera and physics ranges apply. I chose it over real toy scale (~0.2 m).

## 2026-10-15 — building the castle through the MCP (separate Claude Code session)

- **What the record shows:** the build session committed `tools/blender/build_castle.py` (8 `execute_blender_code` bodies, calls 0–7) and `.gitignore` `*.blend1` (`bec93b5`), then `assets/blender/castle.blend` (`c9b71fa`). *(Corrected 2026-10-16 from the session transcript: I did not save it by hand. I typed "save the blend", and Claude saved it through the MCP to `assets/blender/` at 23:11, choosing that folder over `blender/` so Godot would not auto-import the .blend.)*
- **Claude's independent check (this session):** re-running `build_castle.py` headless rebuilt the castle at 1.80 × 0.82 × 2.30 m, 156 tris. Opening the saved `castle.blend` headless showed the same numbers, origin (0,0,0), scale 1, and the three brief colours. So the saved file is the MCP-built asset and matches the brief.
- **From the session transcript** (added 2026-10-16; Claude read the saved transcript of session "Castle asset build (Assignment 3)" because I had not written these down):
  - **`get_scene_info` did not work first time.** At 21:40 both `get_addon_status` and `get_scene_info` returned `Could not connect to Blender. Make sure the Blender addon is running.` About 4 minutes later I wrote "Blender is open and the MCP server is connected. Call get_scene_info again". At 21:45 it worked: add-on 1.8, protocol 13 of 13, scene "1 camera, 1 light, 1 mesh | active Cube | (unsaved)".
  - **I did not change or reject anything.** I replied "Approved. Build the castle as proposed … Don't save or export." The build session later admitted that **its step-by-step proposal never actually appeared in the chat**, so I approved a plan I had not seen. The calls did follow the brief (8 calls, 21:45–21:46), and the code is in `build_castle.py`. Lesson: check that the proposal is on screen before saying "approved".
  - **Nothing else went wrong in the build.** Each part's `get_scene_info` showed rotation 0 and scale 1. The join gave 1.80 × 0.82 × 2.30 m and 156 tris. The `look` tool's four views are saved as `evidence/blender/03-castle-mcp-look.png`. Blender 5.2 printed a deprecation warning: `Material.use_nodes` goes away in 6.0.

## 2026-10-15 ~23:15 — deadline: windkey and toybox by script route

- **Decision (mine):** with ~40 minutes left, I asked Claude to finish. Claude built `windkey` and `toybox` by the **script route** (headless Blender) in this session, because this session cannot see the MCP tools. This is a time decision, not an MCP failure; the castle shows the MCP route worked. I accept that this earns less than "MCP for at least two assets".
- **Results:** windkey 0.60 × 0.14 × 0.70 m, 192 tris; toybox 1.26 × 0.76 × 0.75 m, 48 tris. Both have origin at the base and scale 1. All three exported with `export_glb.py` (+Y Up).
- **Claude's own check was wrong at first:** the first `check_props3d.gd` printed PASS for "sits on the floor in the room" while Godot logged `!is_inside_tree()` errors. `global_transform` returned the identity, so placement was never tested. Claude rewrote the transform maths; the rerun shows real positions. A second edit hit a GDScript parse error, **and Godot still exited 0**. Lesson: read the RESULT line, not the exit code. Output: `evidence/check_props3d.txt`.

## 2026-10-15 ~23:20 — what was not done, and why

- I asked Claude to "do everything", including the hand edit and the checks. Claude did the build, export, Godot and docs work, but declined three items that the assignment defines as mine: **the hand edit in Blender's window** (a scripted edit would not be a hand edit), **the HUMAN CHECK: look**, and **my account of the MCP build session**. At submission all three are **not done / not recorded**. Nothing here is written as if they happened.
- The planned hand edit (CHANGE-BRIEF A3.4, recolour the toy box band) is therefore not in this submission.

## 2026-10-16 00:05–00:25 — the deadline moved: hand edit and look check

- **Decision (mine):** submit a day late (10 % penalty) so the film and my own parts can be done. Claude stopped the film agent, which had started from the old `a3` (navy band, "no hand edit"), so the film will be made from the final source. The two "not done" entries above are now superseded for the hand edit and the look check.
- **Hand edit (mine, in Blender's window):** I opened `toybox.blend` and switched the viewport to Material Preview (third shading sphere; I first mistook the X/Y/Z gizmo for it). In the Material tab I chose slot `toybox_navy` and changed Base Color to `#2E7D32` green, then saved at 00:11. Claude checked the saved file headless: size, origin, scale and 48 tris were unchanged. It re-exported the .glb, and the check passed with albedo `#2E7D32` (`08f96cd`). The slot name still says "navy".
- **Look check (mine):** I opened `prop_room.tscn` in the Godot editor, orbited the props and ran it with F6. Everything looked fine to me. I forgot to take a screenshot, so Claude rendered six angles (`evidence/godot/views/`) and noted the near-white lid; that observation is Claude's.

## 2026-10-16 15:50–16:15 — windkey rebuilt through the MCP

- **Why:** the rubric's full MCP credit needs at least two assets. Claude (this session) asked the castle session, which has the MCP tools, to rebuild `windkey` per the brief. The script-route version was renamed `build_windkey_script_route.py` and kept for comparison.
- **What went wrong:** Claude Code's auto-mode safety check **denied call 0** ("Irreversible Local Destruction"). That call deletes every object in the open Blender (which had my `toybox.blend` open) and saves over `windkey.blend`. Before stopping, the session checked that `toybox.blend` had no unsaved changes (`is_dirty False`). **I approved call 0 myself** in that session at 16:09 ("Yes, I approve call 0 …").
- **Result:** 4 parts, rotation 0 and scale 1 on every `get_scene_info` row. Joined `windkey` is 0.60 × 0.14 × 0.70 m, Z 0..0.70, 192 tris, 0 non-manifold edges. Claude reopened the saved `.blend` headless and got the same numbers. Exported; the Godot check passes. These are identical to the script-route numbers, so the route changed and the asset did not.
- **Screenshot attempt:** Claude tried to capture my Blender window with `screencapture`. It got only the desktop wallpaper, because the app lacks macOS Screen Recording permission, and Claude did not change that setting. The sidebar screenshot is mine to take.
- **Not supplied by me:** what the hand edit taught me about the interface, beyond the facts above (I first confused the X/Y/Z gizmo with the shading buttons, and the colour change only showed in Material Preview). I also took no sidebar screenshot of the key or the castle. Claude did not invent either.
- **Update, 2026-10-16 (supersedes the line above):** I wrote my lesson from the hand edit: "Editing the hand taught me that Blender’s interface relies on coordinating specific Properties tabs, color pickers, and viewport shading modes just to see surface changes take effect in real time." My first draft talked about modelling with G/R/S/E hotkeys. Claude pointed out that my edit used none of those, so I rewrote it to match what I actually did. I also took the key's sidebar screenshot (`evidence/blender/06-windkey-sidebar.webp`). The castle still has no sidebar screenshot.
- **Castle sidebar screenshot** taken too (`evidence/blender/07-castle-sidebar.webp`): 1.8 × 0.82 × 2.3 m, scale 1.000. I left the Statistics overlay off in that one.

## 2026-10-17 — the film

- The first film agent was stopped (it showed the old source). The second, built from `1d93dcb`, was cut off by a network error (`ENOTFOUND`) and then sat idle from 19:34 to 23:33 until Claude noticed and restarted it. It rendered the 4K master at 00:15, and all gates passed (godot-gamedev --check, GATE T, GATE V). During its own review it fixed clipped code views and a 720p orbit capture.
- I confirmed the narration's "he" is right for me, asked what "Merhaba" was (Brutalist's rotating world-language hello; Turkish), watched the film, and uploaded it to Google Drive. Claude checked that the link opens without signing in. SHA-256 `007d0d984c9a34eb36d3d741db9ebbe062b661158db73b57ffa9557b87630b5e`.
- **Human / Claude:** Claude (a film agent) wrote the beat sheet, script and visuals; Liam's voice is Kokoro TTS. I approved the film after watching it.

---

# Assignment 5 — shaders and materials (2026-11-01)

*Written at the end of the day, not as the work happened. Claude organised the facts below from the commit log, the session transcripts and the logs, citing each commit. Every "In my words" line is mine. Claude did not write them.*

## ~10:20 — starting late, with the wrapper and the brief

- **What happened:**
  - **Due date:** I thought A5 was due tonight. My earlier copy of the handout said "Due Thursday" (2026-10-29), and Claude asked me to check Canvas.
  - **Wrapper:** Claude swapped in the handout's exact `run-test.sh` (`23a0363`). Baseline at 60 fps: test_slice 25/0, check_props3d 23/0.
  - **Brief, Claude's part:** proposed the design decisions (REWIND, blue tint, 0.15 s / 0.30 s, extend, freeze on pause, one material per fighter) and the material plan. I accepted them all.
  - **Colour line:** I got stuck on it and asked Claude for a suggestion. I typed it and recorded it as Claude's (SOURCES.md).
  - **Predictions, mine:** the 18 pixel predictions by hand on paper (photo `design/a5/predictions-pixelA-0.5-handwritten.jpg`), the contrast ratios, the six hint-experiment values, the failure cases and the short answers.
  - **Corrections:** Claude pointed out that my F1–F3 checks cited the wrong rules, and corrected one phrase in short answer 4. I accepted both (`24e4d1d`).
- **In my words (expected / hard / learned):** Nothing major surprised me here, but it emphasized the importance of aligning every technical claim with explicit test evidence early on.

## ~11:40 — CLAUDE.md through `claude -p`

- **What happened:**
  - **Logging in:** the `claude` CLI wasn't on my PATH. Claude found the copy bundled with the desktop app, and I logged it in.
  - **Session 1:** 15 of 40 turns, one permission denial (python3); it wrote only CLAUDE.md. Committed unedited (`da75c35`).
  - **My review:** I chose Claude's four proposed edits (`e5d77af`). They add a "Headless facts" block measured on this machine (`evidence/a5/headless-facts.txt`), confirm the engine version, add a wrapper rule, and keep the file under 120 lines.
  - **Two surprises:** a headless run still *reports* vulkan/forward_plus, and `set_shader_parameter(2.0)` reads back 2.0 whatever the hint.
- **In my words:** Setting up the environment configuration helped keep the assistant aligned with course expectations. Managing context took some care, but having explicit guidelines saved time on iterative corrections.

## ~11:50 — writing `rewind_tint.gdshader`

- **What happened:** I typed the shader from my A5.2 table and colour line. The first time, I pasted it into the chat but hadn't saved the file. It parsed with no SHADER ERROR on the first save (`6ffb7ce`).
- **In my words:** Writing the 2D rewind shader went smoothly once initialized, parsing on the first save without syntax errors. The main collaborative step involved integrating the colour-mixing logic and uniform definitions based on [Claude's] initial suggestions.

## ~12:00 — the driver session, and the spend limit

- **What happened:**
  - **Plan:** the session read my shader ("matches the spec character for character") and proposed a 13-assertion test. I approved Claude's draft of the implement prompt.
  - **Spend limit:** the implement run stopped after 11 turns: "You've hit your individual spend limit". It had written the driver, 4 lines in `main.gd` and the test, but never ran a test (`3196f5c`).
  - **First run (Claude):** 50/50 at 60 fps, but 2 failures at 30 and 1 at 144.
  - **Two test bugs:** the test read `--fixed-fps` from the command line, which the engine consumes, and a `find()` returned −1, which read the last sample by accident. Claude's first fix for the frame period was also wrong (it read 1/24 at 30 fps). The second fix worked: 50/50 at 30, 60 and 144 (`7115992`).
- **In my words:** Hitting account spend limits blocked automated CLI runs and required shifting to an interactive desktop session. While the agent ran the test suites and audit scripts, I reviewed the resulting logs and verified the output data against course requirements.

## ~16:45 — mutations

- **What happened:**
  - **m1:** deleting a semicolon gave a SHADER ERROR and exit 1.
  - **m2:** my first try renamed only line 8, which made a *parse* error ("Unknown identifier"), not the rename the handout wants. Renaming lines 3 and 8 gave 2 of 50 failed and exit 2.
  - **Readbacks:** in both mutations the other driver checks still passed. Only the uniform-list check caught the change.
  - **m3** (later): deleting `source_color` gave 1 of 55 failed and exit 1 (`e23498b`, `97be9e1`).
- **In my words:** Managing mutations involved minor adjustments, such as correcting an initial parse error on an early shader line edit, which was resolved by reverting or refining the code.

## ~16:55–17:10 — the textured shader, the hint shader and the audit

- **What happened:**
  - **`painted_tin`:** I typed it part by part, using Claude's skeleton with blanks (recorded in SOURCES). The first save held only `fragment()`; I added Parts 1–3 and it parsed (`72c4bc1`).
  - **`hint_experiment`:** I typed it from the handout spec (`fab8a41`).
  - **Claude's part:** built the materials, the Use External wiring, the second toy box and the hint scene (`ceaece8`, `8b8bdb8`). It also ran the audit in the desktop session, since the CLI was blocked (`cc28ecd`, 55/55).
  - **Fresh cache:** still 55/55.
  - **My audit review** (`b5f35c2`): I checked the enums, the formats and three numbers. Claude noticed that the Sun-energy citation I had checked pointed at a scene line that doesn't contain it, and I approved the fix.
- **In my words:** Implementing painted_tin and hint_experiment while reviewing the agent's audit findings bridged theory and practice nicely. Checking texture compression enums and sRGB decoding helped demystify how Godot handles raw data versus color assets.

## ~17:35–18:05 — the editor, the captures and the human checks

- **What happened:**
  - **Step 4:** I converted a StandardMaterial3D in the editor and saved the generated shader (`c65be67`). The editor rewrote no `.import` file.
  - **Annotations:** my first annotated copy changed `vec3 uv2_offset` to `vec2`. Claude caught it, so I added comments in place instead (`e4c188f`).
  - **Captures:** pixels A and B matched my predictions exactly at 0 and 0.5, and were −1 only in the five x.5 channels at 1.0. At 2.0 both became the pure tint, so `hint_range` doesn't clamp. The hint quads matched all six predictions (`2e6946d`).
  - **Edit checks:** the shader edit changed both boxes; the material edit changed only the worn one. My OS screenshot read up to 8 levels lower in red than the capture (`b2b8780`).
  - **Sweep verdicts:** my first draft didn't match the contact sheet in four rows. I rewrote it from the images (`b771e96`).
  - **LANGUAGE-NOTES:** Claude's reference check found TEXTURE cited where it isn't used, the wrong file cited for the 2.0 test, and no line reference in Q8. I revised all three (`93aedd9`).
- **In my words:** Running headless verification scripts highlighted the sharp boundary between headless data and actual human visual checks. It reinforced why automated tests can't replace a real playtest or contact sheet sweep.

## 18:35–23:00 — the film

- **What happened:**
  - **Decision:** I chose to try the required film with a hard cut-off, after Claude estimated 3–3½ hours from my A3 film's timestamps.
  - **Build:** Claude started a separate film session (Brutalist `godot-gamedev`, walker modifier, Liam narration) briefed with my evidence and the rule to state contributions exactly as in SOURCES.md. It finished at 19:22, much faster than estimated: 4K 3840×2160, 7:02, workflow gates passed (`youtube/claude-liam-walker-tinknockout-tharun-m-a5-shaders/CHECKS-REPORT.md`).
  - **Checks:** Claude checked the file with ffprobe and SHA-256 (`6568f966…`) and confirmed it is kept out of git.
  - **Upload:** I watched the whole film, then uploaded it to Google Drive at about 23:00. Claude checked that the link opens without signing in.
- **In my words:** *(none written before the deadline)*

# Assignment 6 — particle effects (2026-11-07 to 11-09)

*Written at the end, not as the work happened. Claude organised the facts below from the commit log, the plans and the logs, citing each commit. Every "In my words" line is mine; Claude left them blank.*

## 11-07 — restarting after A5

- **What happened:** Claude restored the handout's `run-test.sh` (`8731c5c`). Baseline:
  - test_slice 25/0 at 60;
  - check_props3d PASS at 60;
  - test_rewind_tint 50/0 at 30, 60 and 144;
  - test_materials 55/0 at 60.

  It refreshed the facts sheet, noting that F9 is A5's key, so the vsync key had to be F10–F12 (`3c8e9da`). On 11-08 I confirmed that the Visual Profiler shows GPU time under Vulkan (`8541d4e`).
- **In my words:** It took a little time to re-orient back into the code structure, and seeing the Visual Profiler trace performance metrics right away was a surprisingly smooth way to jump back in.

## 11-08 ~17:00–18:15 — the brief and CLAUDE.md

- **What happened:**
  - **Effects:** I chose an impact burst on every hit and wind steam as a feedback loop.
  - **Drafting:** I drafted with Claude 3.5 Sonnet, and Claude Code's reviews caught errors. An ADD layer can't draw a dark edge. A `Curve` clamps points above 1.0. `gravity` is a Vector3. The default 64×64 gradient was too big. A 0.25 s lifetime still needs a retrigger rule.
  - **Commits:** brief `ae0bfc3`. `claude -p` hit the spend limit on the first prompt, so CLAUDE.md was drafted in the interactive session (`ebc2e8a`). My review added the Headless-facts lines (`820e54b`). Claude's `main.gd:200` slip was fixed by a brief revision (`75f9194`, `762992e`).
- **In my words:** Drafting the brief helped structure the changes clearly, and learning that ADD blend mode cannot draw dark pixels and how curve clamping works were huge takeaways.

## 11-08 ~18:15–20:35 — Effect A built, looked at, mutated

- **What happened:**
  - **Build:** Claude built Effect A unedited, config test 135/0 (`5120eeb`), and added loop viewing (`0e50fa0`).
  - **First look:** I wrote it before Claude read anything (`9166122`): the cyan core reads, the shards are hard to make out.
  - **Strip:** r0 captured (`ccccc5e`).
  - **Mutation 1, the Godot 3 name:** failed 1 check. Godot gave no warning, and the effect still fired.
  - **Mutation 2, value drift:** failed 1 check (`e20acd7`).
  - **My first M1 observation** said the shards all dropped. Claude pointed out that the maximum speed was unchanged and that the preview hadn't been rerun. The recorded line is the one I gave after that.
- **In my words:** I didn't expect the Godot 3 name mutation to silently drop a value without an error rather than breaking execution, which taught me to double-check asset and property string references immediately.

## 11-08 ~20:35–21:10 — Effect A wired and tuned

- **What happened:**
  - **Wiring:** a fresh burst per impact, `restart()` after `add_child`, freed on `finished`. State test 44/0 (`7dded73`).
  - **Two corks:** two impacts inside one lifetime needed two corks, because Bolt alone can't land two hits in 0.25 s.
  - **F2:** the brief's F2 ("finished never fires") did not reproduce in main.gd's setup. The leak check still caught a burst that is never freed.
  - **In-game check:** my first answers explained by settings, and one claimed checks the terminal showed no run for. Claude asked for plain answers. My first run saw only the landed jab; a second run covered the cork, the block and the pause.
  - **Tuning:** the shards were faint because their alpha faded linearly. Claude predicted that holding them opaque to 0.7 would raise frame 15's darkening from 41 to 90 or more. r1 measured 106, though frames 10 and 12 matched less well. My verdict: keep (`45e986f`).
- **In my words:** The initial prediction matched the general spark behavior closely, though managing two impacts within a single particle lifetime took more precise timing calibration than expected.

## 11-08 ~21:10–22:25 — Effect B

- **What happened:**
  - **Build:** config test 33/0 (`d3f20d6`).
  - **Two capture problems:**
    - The first watch loop ran about 4× too fast (it counted display frames), so Claude fixed it before my first look.
    - The first r0 had frames that were copies of earlier ones. Movie Maker writes duplicates while its window isn't being drawn. `--disable-vsync --always-on-top` fixed it.
  - **Wiring:** state test 34/0 (`dc6a980`).
  - **In game I saw two things:**
    - Rivet barely steams. A probe showed his brain rewinds at the same 25 threshold.
    - The steam "cut out" on rewind. A rewind fixture and strip (brief D.3) showed the cause: the key's spin squash narrowed the whole plume.
  - **Fix:** I chose a holder, `SteamMount`, over `local_coords = false`, which would likely have made the puffs 3× bigger. r1 differed from r0 only at frame 34, as predicted. My verdict: keep (`f254728`).
- **In my words:** The rewind squash changing how the active puffs were drawn rather than their emission was the biggest surprise, making it clear how node-level scaling affects live particle rendering.

## 11-08 ~22:25–23:20 — the process shader, the price, the vsync key

- **What happened:**
  - **Shader:** I converted Effect B's material in the editor. It first saved as a `.tres`; I then saved the shader on its own (`490095f`). Claude checked my line references: one wrong number (331 for 315) and incomplete rows, which I fixed (`1892d4f`).
  - **Cost script:** both effects within the spread of the game without them. Two engine monitors read 0, so only the wall clock was used (`a2b7a67`).
  - **GPU price:** the F10 key and the GPU-price fixture were added (`f825d97`).
- **In my words:** Searching through the generated shader lines was tedious but gave a clear view of how particle parameters map to underlying GPU code, while the empty-scene control usefully isolated the measuring script's own overhead during headless runs.

# Assignment 7 — animation (2026-11-19 to 11-22)

*Written at the end, not as the work happened. Claude organised the facts below from the commit log, the plans and the logs, citing each commit. Every "In my words" line is mine; Claude left them blank.*

## 11-19 — facts, wrapper, baseline, brief

- **What happened:**
  - **Facts:** Claude's facts sheet and a probe of the real jab (`ba0c012`): 5 / 6 / 10 ticks, IDLE on tick 21, a landed hit 5 ticks longer. At 30 fps the boundaries fall on half frames, which is why the phase table is at 60.
  - **Wrapper and baseline:** I swapped in the A7 wrapper (`3c43c9a`); every earlier suite kept its count through it (`a00d26e`).
  - **Brief:** four review rounds before the commit (`18a3d78`). Claude's reviews found, among others: two writers on `KeyMount.position`; the key left behind when the body lunges; facing not handled; a one-tick clip offset on entry; three existing assertions the hierarchy would break.
- **In my words:** Putting the phase table at 60 fps and going through four brief review rounds before writing clips caught subtle bugs like two writers on `KeyMount.position`, the key getting left behind on lunges, and an entry tick offset before any test broke. It surprised me how much cleaner the A7 wrapper swap went once the baseline counts were locked in first.

## 11-19 — CLAUDE.md and the pins

- **What happened:**
  - **CLAUDE.md:** drafted by Claude (`e6e89f5`). My review added the Headless-facts lines after a probe confirmed them on this Mac; the reloaded 0.35 key reads 0.3499999940 (`cd13984`).
  - **Pins:** written before any clip (`a7e1ff7`), 49/0 at 60 and 30. Claude's first expectations were wrong twice (Rivet's hitstop, EMPTY's 97 ticks). The first version failed at 30 because input there only arrives on a frame's first tick.
- **In my words:** Writing the pins before the clips forced us to confront real engine behavior early, like Rivet's hitstop timing, EMPTY's 97 ticks, and how 30 fps only reads input on a frame's first tick. Probing headless `.tres` 32-bit float reload precision on my machine (`0.3499999940` for `0.35`) also taught me to record verified local probe facts directly in `CLAUDE.md` instead of assuming exact decimals.

## 11-19 to 11-20 — the clips, the wiring, edges and mutations

- **What happened:**
  - **Clips:** sprite clip and sheets (`1aee23f`, read-back 26/0); rig clip (`840a849`, 58/0).
  - **Wiring:** I approved the Step 5 plan with four decisions (`bbb233a`). `test_slice:187` did not fail as the brief predicted; it became vacuous. The four planned pin updates went in their own commit (`b3750b0`).
  - **Edges and mutations:** 70/0 at 60. M1–M3 failed their tests from worktrees; M4 passed, because nothing is imported (`603d87c`). M1 was silent in the game; M3 printed an engine `ERROR` that the wrapper ignores.
- **In my words:** Wiring the clips showed where predictions and reality diverge—`test_slice:187` became vacuous instead of failing as expected, so isolating the four pin updates into their own commit kept the diff clear. Running mutations in worktrees also highlighted real runtime blind spots: while M4 passed as expected since nothing is imported, M1 stayed silent in the game and M3 printed an engine `ERROR` that the wrapper ignores.

## 11-22 — the strip, two revisions

- **What happened:**
  - **First look:** my first version described things the game doesn't draw (the key spinning during the jab, a separate arm thrust). Claude pointed that out, and I rewatched and rewrote it before Claude read the strip (`ba980e9`).
  - **Revision 1** (Claude's reading of r0): the recovery stalled, then snapped. A linear recovery matched its prediction exactly; my verdict: keep (`8a9dbed`, `247d64c`). My verdict was first pasted into CHANGE-BRIEF.md by mistake and moved.
  - **Revision 2** (my observation in play): the retraction pop up close. The frame-11 pose cut it from −23 to −7.7 px; Claude's step prediction was 10 % high; my verdict: keep (`a1d6072`).
- **In my words:** Writing my first look before reading the strip taught me how easy it is to project motion that isn't actually drawn, like thinking the key spun or the arm extended separately. In live play, revision 1 fixed the late recovery stall, while testing up close against Rivet exposed the sharper frame-21 retraction pop that drove revision 2 and cut the jump from −23 to −7.7 px.

## 11-22 — Use It, and the seam bug

- **What happened:**
  - **The bug:** the key-cycle preview's first log showed 7 → 1 → 0 at every wrap after the first. The cause was a backward seek in Claude's `_sync_clips`; the suite had missed it. I approved the fix and a six-turn regression test, which failed before and passes after (`b4046b1`).
  - **My checks:** seam, registration, backgrounds, the jab in play.
  - **Two clocks:** clip vs `state_t` 0 s; display 129 fps against 60 ticks/s.
- **In my words:** Using the preview actually caught a real seam bug (`7 → 1 → 0` on wraps from a backward seek in `_sync_clips`) that our existing test suite had missed, so adding a six-turn regression test locked the fix in. Checking the two clocks also gave concrete proof that clip timing matches gameplay `state_t` with 0 s drift at 60 ticks/s even while the Mac display renders at 129 fps.

# Assignment 9 — utility AI for Rivet (2026-12-10 to 12-12)

*Written at the end, not as the work happened. Claude organised the facts below from the commit log, the plans and the logs, citing each commit. The "In my words" lines are Tharun's; Claude left them blank.*

## 12-10 — facts, wrapper, baseline, brief, CLAUDE.md

- **What happened:**
  - **Facts:** Claude's facts sheet, from `ed3c096` only (`542709b`). Three of its `fighter.gd` line references were wrong, found while verifying the CLAUDE.md draft and fixed in `9482d37`.
  - **Wrapper and baseline:** I swapped in the A9 wrapper with `GODOT_PROJECT` (`e6c7750`). The baseline was 18 runs, all green (`f6ee31b`).
  - **Brief:** v1.3 after Claude's audits (`76d21f6`). One audit caught jab damage cited as `fighter.gd:39`; it is `:42`.
  - **CLAUDE.md:** drafted by Claude (`87d8d3f`); my review made no changes (`feaa742`).
- **In my words:** Locking in a clean 18-run baseline up front gave us a solid ground truth before touching the brain, and catching line-number slips early kept the brief and `CLAUDE.md` anchored to the actual code.

## 12-10 to 12-11 — the pin, the rule tests, the swap

- **What happened:**
  - **The pin, before any brain change** (`c7fd378`, 26/0):
    - Run 0 died on a SCRIPT ERROR: Claude named an inner class `Logger`, which is a native class in Godot 4.7.
    - The pin found that the old brain's block flickered on every tick of a startup, so the first jab landed. I chose to pin the flicker as it was.
  - **Rule tests, written before the swap** (`ce488bd`): 31 checks, 12 failed on the old brain. Every failure was predicted.
  - **The open question:** the brief covered only the first 5 of the cutlass's 9 startup ticks, and the old brain let the cutlass land on tick 11. I chose "Hold the block"; my revision line is in `240e604`.
  - **The swap** (`4b084b0`):
    - The first run died on a `:=` type-inference parse error, which buried the real error under about 7 MB of follow-on errors.
    - The R5 tie never happened in the mixed fight. Claude did not retune the curves; it built a tie scenario with wind held at 45.
    - The old pin hung at P5 after the new brain's KO.
  - **The re-pin:** only P1w, P2 and P5 changed, and `run_ticks` got a frame cap (`cb184e5`, 27/0).
- **In my words:** Pinning the old brain first—including its startup block flicker—and writing the rule tests before the swap made every change after `4b084b0` clear to read, even when parse errors, missing natural ties, or KO timeouts got in the way.

## 12-11 — the debug view, the price, the human check

- **What happened:**
  - **The overlay:** F2, named scenarios and the `main.gd` hookup (`6b5d76b`). The first run failed B2 because the test read the node after freeing its scene.
  - **The price:** 0.0054 ms per agent per frame against a budget under 0.10 (`289e007`). The first cost script used `TIME_PHYSICS_PROCESS`, which reads 0.0000 headless, as in A6.
  - **My human check:** the overlay in `close_startup_threat` (`7752384`). My first notes had a leftover placeholder and said F2 "changed" the fight. Claude asked, and I corrected them.
- **In my words:** Seeing `0.0054 ms` per frame against a `0.10 ms` budget confirmed the utility brain is light enough for real-time play, and checking the `F2` overlay in play reminded me to stick strictly to what I actually saw rather than over-interpreting state.

## 12-11 — the teaching projects and the licence

- **What happened:**
  - **The projects:** starter and solution, three checks (`d9aba57`). All pass on the solution, and all fail on the starter on assertions, with no SCRIPT ERROR.
  - **Weak checks:** run 1 showed two weak checks on the starter. One passed only because the overlay never showed, and one blamed the RNG when no tie had happened. Both were made conditional.
  - **Mutations:** five planted mutations, each caught by exactly one assertion.
  - **Licence:** I chose MIT for the code and CC BY 4.0 for the text (`b013bd1`).
- **In my words:** Keeping the starter and solution isolated across standalone scenes—and guarding against weak checks that pass without exercising the right path—made the exercises much cleaner to verify, while MIT and CC BY 4.0 fit the code and docs cleanly.

## 12-11 to 12-12 — the tutorial and the debugging guide

- **What happened:**
  - **The tutorial** (`bc1b850`):
    - Four drafts. The pastes lost their Markdown, which Claude restored without changing a word.
    - Claude's wording, "the version before the swap (`ce488bd`)", led me to write "prior to `ce488bd`". I fixed it to "Up to `ce488bd`".
    - Claude measured the challenge's "wind = 36" in the solution: 434 action changes in 900 ticks.
  - **DEBUGGING.md** (`d4794c7`):
    - I wrote it from Claude's list of real failures (`evidence/a9/step4/real-failures.md`).
    - Claude checked every quoted output against its log. One heading wrongly said `class_name Logger`; it was an inner class.
- **In my words:** Turning real failure logs and concrete `[0.0, 1.0]` / cooldown / tie-break mechanics into a structured walkthrough and debugging guide made the teaching material practical, and catching small wording slips kept the history accurate.

## 12-12 — the follow-through, my editor check, the fixes

- **What happened:**
  - **The follow-through:** Claude followed the tutorial from a fresh clone (`a75439f`). The commands and exercises worked as written. The challenge broke in three places, F1–F3:
    - the `+0.04` bonus failed the Ex2 tie check;
    - it had no measurable target;
    - it didn't say how to write the test.
  - **My rewrite:**
    - The first revised section placed the bonus "in `agent.gd`" without saying which branch, and targeted wind past 50.
    - Claude measured both. After the mode branch, the bonus still broke Ex2. No bonus up to +0.30 got wind past 50.
    - I rewrote it again: the bonus goes in the scorer path, with a target under 40 changes. The recheck gave FAIL at 399 and PASS at 37 (`26690ec`).
  - **My F6 check in the editor:**
    - The scene ran.
    - The Debugger showed 11 warnings that headless logs never print: 10 stub parameters and an integer division. Claude had reported "0 warnings" at Step 3.
    - The labels overlapped, and opening the project left `.uid` files and a rewritten `project.godot`.
  - **The fixes:** all in `1561260`; everything reran green.
- **In my words:** Walking through the challenge revealed why a score bonus belongs in the scorer branch with a concrete change-count target rather than breaking Ex2 or promising wind recovery alone, and opening the project in the editor caught warnings, label overlap, and file diffs that headless runs missed.

## 12-12 — the report, the scenarios, the test report

- **What happened:**
  - **No tryout:** I chose the handout's fallback. `teach/REPORT.md` and `teach/DEBUGGING.md` say so, and every effectiveness claim is labelled predicted (`9cd2e2a`, `b81b16f`).
  - **REPORT.md** (`9cd2e2a`): written from Claude's facts sheet (`e7f5c39`). After Claude's check I corrected four sentences:
    - IDLE_FLOOR;
    - where the original challenge put the bonus;
    - the fighters' labels, not the overlay's;
    - Bolt's cutlass on tick 11, not "the old brain's".
  - **The other three scenarios in play** (`bf0ed05`): Claude asked about two of my notes; I had moved Bolt.
  - **TEST-REPORT:** drafted by Claude, with my notes quoted (`e5a59e9`).
- **In my words:** Being upfront about skipping the live tryout and marking effectiveness claims as predicted kept the report honest, while checking the three scenarios in play confirmed that movement, cooldowns, and the `F2` overlay matched up without altering the fight.

# Assignment 10 — the final project (2026-12-17 to 12-20)

*Claude organised the facts below from the commits, `HANDOFF.md` and the logs in `evidence/a10/`, citing each one. The "In my words" lines and the five capacities are Tharun's own; Claude left them blank. These facts were written on 2026-12-17, the same day as the work.*

## 12-17 — the decisions and the brief

- **What happened:**
  - **My decisions, in chat:** export to macOS with templates downloaded; save Bolt's fastest win; Claude drafts the brief; of the unbuilt pitch items, build only the frame-data overlay; a small 3D interaction in the prop room, linked from the title.
  - **The brief:** Claude drafted it from those answers and the repository at `a9`. I approved it unedited ("commit it as is under my name"), and it was committed under my name before any agent run (`ba996e7`). Its save rules were written before any save code.
  - **Baseline:** green (`e305253`). Claude logged it as 31 runs; the file holds 27. Claude caught the miscount while writing TEST-REPORT A10-1.
- **In my words:** My priority was to turn Tin Knockout into a complete, playable game rather than keep adding features. Defining the scope, save behavior, export target and testing boundaries before implementation helped keep the final assignment focused.

## 12-17 — Run 1: the audits, before any game change

- **What happened** (`1c59e47`, `evidence/a10/audit/SUMMARY.md`):
  - **Audit 1** (restart carry-over) confirmed the brief's prediction. A rematched or restarted Rivet kept `retreating` and `combo`, and rewound at full wind on tick 0.
  - **Audit 2** (a defenceless Bolt) found Rivet retreating and rewinding through Bolt's whole 97-tick EMPTY window at 20 wind.
  - **Claude's instrument was wrong twice before either result was usable.** Audit 1's Spy hid `pop_cd` and `reseed`, so it read a reset that never happened. Audit 2 tapped a key on tick 0, which arrives held during INTRO.
  - **My decisions after reading the summary:** reset the retreat only and keep the combo carry-over; punish a defenceless Bolt if he is in reach. Recorded in revision 1 (`1abb64c`).
- **In my words:** Auditing the existing AI before changing it helped separate actual behavioral problems from assumptions. I wanted each round to begin fairly while preserving Rivet's intended attack variation, and I wanted him to punish vulnerable opponents only when the opportunity was realistic.

## 12-17 — Runs 2–5: save, menus, prop room, overlay

- **What happened:**
  - **Save** (`4461933`): 42 checks on round trip, missing, corrupt, newer and unwritable files; the isolation test with the real HOME and with the scratch HOME.
    - **A real bug from a probe:** Godot 4.7.2's JSON parse loses one unit in the last place for 18,393 of 215,999 tick times, so equalling a stored best after a relaunch counted as a new best. Fix: full precision plus a 1e-6 s tolerance (revision 1D, Claude's proposal; mine to confirm).
  - **Menus** (`217da20`): `test_menus.gd` failed "Enter on Quit" with 0 calls. A Button fires on the key's release, but the A2 "Enter starts the round" fallback acted on the press, so Enter on Quit started a fight. The fallback is now gated on no button having focus (`evidence/a10/run3/quit-fallback-bug.md`). The predicted failure (a focused button eating Bolt's arrows) did not happen.
  - **Prop room and overlay** (`1b1dcc7`): the key rests on the lid at −0.0014 m clearance. With the toy box's collider removed it falls 0.75 m and 3 checks fail, while a centre-over-lid check alone would still pass. The overlay leaves a 360-tick fight identical.
- **In my words:** These features showed me why testing individual components is not enough. Persistence, keyboard focus, physics and debugging tools must work together without interfering with the original gameplay.

## 12-17 — Run 6: the export

- **What happened** (`92c2bba`, `734b59d`, `evidence/a10/export/`):
  - **Predicted, and it happened:** `--export-pack` works without templates (169 files, no tests, tools or audits); `--export-release` without templates fails with "No export template found".
  - **Templates:** I approved the 1.3 GB download. Its SHA-512 matched the release's sums file.
  - **Not predicted:** the release export refused universal/arm64 until ETC2/ASTC texture import was on. One `project.godot` line changed, and the four toy-box texture imports were redone (revision 2, mine to confirm). Every suite was rerun green.
  - **Result:** a universal, ad-hoc-signed app that runs headless.
- **In my words:** I learned that a working editor project does not automatically guarantee a successful export. Enabling the required texture format while preserving the existing renderer was a better solution than changing the rendering pipeline.

## 12-17 — Run 7: the brain changes, and a correction

- **What happened** (`2c48f55`):
  - **`new_round()`:** a rematch, a restart and a menu restart now match a fresh launch until tick 111, where the combo carry-over gives cutlass instead of jab.
  - **R6:** cornered at 20 wind, Rivet now jabs on tick 35 and hits on tick 40; the a9 brain never hit.
  - **The correction:** building the test showed audit 2's original 20-wind case was at least 144 px apart, out of reach. So R6 does not change it, and Run 1's "in front of him" overstated it (revision 3).
  - **An open question for me:** should a low-wind Rivet step in toward a defenceless Bolt who is just out of reach?
  - **Test quality:** `test_a10_round_rules` v1 let the a9 brain pass by jabbing after the window had closed. v2 bounds the check to the window, and fails 4 checks on the a9 brain.
  - **Cost:** 0.0057 ms per think, against 0.0054 at a9 (PERFORMANCE.md).
- **In my words:** The distinction between a vulnerable opponent and a reachable opponent matters. I prefer a predictable AI rule that respects combat distance rather than forcing aggressive behavior whenever Bolt runs out of wind.

## 12-17 — the clean-clone rehearsal and the documents

- **What happened:**
  - **Rehearsal:** a local clone at `2c48f55` imported clean, with `git status` empty, and ran 34 checks with 0 unexpected (`evidence/a10/clean-clone-rehearsal/`).
  - **My prediction about generated files was half wrong:** no `teach/*/.godot` appeared, since it is already ignored, and the tracked logs were not modified. The current wrapper writes new, untracked `godot_*` / `solution_*` / `starter_*` logs instead.
  - **Documents:** README, GDD v2.0 status labels, TEST-REPORT A10, PERFORMANCE, LICENSE, and the SOURCES A10 section, all drafted by Claude.
- **In my words:** A reproducible project is as important as a working local copy. The clean-clone rehearsal helped establish that the project could be reconstructed without relying on generated files or hidden local dependencies.

## The pitch ledger: changed and dropped items

Facts by Claude, from the brief §6 and the commits. The reasons in "In my words" are mine.

1. **`Fighter.tscn` without `main.gd`, and the training room: dropped.**
   - A9's utility AI and its teaching projects took the time planned for it (A9, `76d21f6` to `2b00ea2`). Fighter is still built in code by `main.gd`.
   - Building it now would rewrite the file that 196 pinned checks run through, in the last week.
   - **In my words:** I prioritized finishing and stabilizing the existing game over restructuring the fighter architecture. Introducing a major refactor at this stage would have created unnecessary regression risk.
2. **Animated cutlass, block and hurt: dropped.**
   - Only the jab has a body clip (A7, `a0c95cc`). Each new clip would need its own edge suite and tuning entry, as A7's did.
   - **In my words:** Additional animations would improve presentation, but each would also require timing validation. I preferred preserving reliable combat behavior over introducing partially tested animations.
3. **The input buffer and the frame-data overlay: changed.**
   - The overlay is delivered (F3, `1b1dcc7`, `test_frame_overlay.gd`). The buffer is dropped: it changes when a press counts, which `test_a7_pins.gd` P5 and `test_a7_edges.gd` E1 pin as "lost".
   - **In my words:** I chose the frame-data overlay because it makes combat behavior easier to understand without changing how the game processes inputs. An input buffer would have changed established timing rules and required broader regression testing.
4. **The macOS export: delivered.** The frame rate on the M4 is not measured yet; that is my `--print-fps` run.
5. **The `AnimationTree` comparison: dropped.** It needed item 2's cutlass clip.
   - **In my words:** Without the additional cutlass animation, the comparison would not have provided meaningful evidence. I would rather defer the experiment than claim a result from an incomplete implementation.

## The five Supervisory Capacities (Tharun's)

*For each capacity, write one concrete moment in your own words, with its tag or commit, in more detail than the film gives. Below each are candidates Claude found in the history, with citations. Choose one, use another, or replace them. Nothing here is claimed as yours until you write it.*

- **PA — Plausibility Auditing** (a wrong note you caught that seemed fine until you played it):
  - Candidates:
    - A9: your F6 run in the editor found hidden warnings and overlapping labels that every headless check had passed (`1561260`).
    - A7: the key-cycle preview showed 7 → 1 → 0 at each wrap, which the suite had missed (`b4046b1`).
    - A6: the rewind squash, fixed after your check in play (TUNING.md, Effect B revision 1).
  - **Mine:** During Assignment 9, I ran the teaching project directly in the Godot editor using F6. Although the automated tests had passed, I found overlapping labels and 11 debugger warnings that the headless logs had missed. The fixes in `1561260` showed me that successful automated checks do not guarantee a usable visual experience.
- **PF — Problem Formulation** (a task you defined before the agent saw it):
  - Candidates:
    - A9: rules R1–R5 and the budget, in the brief before any brain code (`76d21f6`).
    - A10: the save rules (missing, corrupt, newer, unwritable) before any save code (`ba996e7`).
  - **Mine:** Before implementing persistence in Assignment 10, I established that the game should save Bolt's fastest win and handle missing, corrupt, newer-version and unwritable files safely. Recording these requirements in `ba996e7` gave the implementation clear boundaries and measurable acceptance criteria.
- **TO — Tool Orchestration** (an order of tasks, and the context each run got):
  - Candidates:
    - A10: Runs 0–7 in the brief's order, audits before any game change, each run starting from HANDOFF.md (`e305253` … `2c48f55`).
    - A9: the pin before the swap (`c7fd378`, then `4b084b0`).
  - **Mine:** For Assignment 10, I organized the work into dependent runs, starting with a baseline and AI audits before implementing persistence, menus, physics, debugging tools and export. Using `HANDOFF.md` between runs helped maintain context and preserve earlier functionality (`e305253` through `2c48f55`).
- **IJ — Interpretive Judgment** (meaning you supplied that no check could detect):
  - Candidates:
    - A10: deciding that a rematched Rivet should forget his retreat but keep his combo, and that punishing a defenceless Bolt is only fair "in reach" (`1abb64c`).
    - A5: the controlled-values verdict.
    - A7: keeping jab revision 1 after play (`247d64c`).
  - **Mine:** After reviewing the AI audits, I decided that Rivet should reset his retreat behavior between rounds while retaining his combo variation. I also limited the new punishment rule to opponents within striking distance. These decisions in `1abb64c` reflect my intended balance between fairness, consistency and challenge.
- **EI — Executive Integration** (how you held the semester's layers toward one game):
  - Candidates:
    - A10: keeping Forward+ and rejecting Web, because Compatibility would put the A5 shaders and A6 particles at risk (brief §5).
    - A10: cutting the pitch to the overlay alone, so that every earlier test stayed pinned (brief §6).
  - **Mine:** In Assignment 10, I prioritized integrating the semester's existing assets, shaders, particles, animations and AI into one finished game. Keeping Forward+ and limiting the remaining pitch work to the frame-data overlay reduced the risk of breaking earlier assignments. The final implementation at `2c48f55` reflects that scope.
