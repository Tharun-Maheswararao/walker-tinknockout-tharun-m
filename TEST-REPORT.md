# TEST-REPORT — Tin Knockout asset slice

- **Source revision tested:** `64c037a` (game code frozen here for the film)
- **Engine:** Godot 4.7.2.stable.official.ed1daf0bf, GL Compatibility, macOS 15.6 (Darwin 24.6.0), Apple M4
- **Date:** 2026-10-06

## 1. Startup and controls (fresh copy)

| Check | Result |
|---|---|
| Fresh clone from GitHub at `f155d18` → import → tests | ✅ 2026-10-06 ~20:15: `git clone` into an empty folder, `godot --headless --path godot --import`, then `test_slice.gd` **25/25** and `check_seam.py` **2/2**. All 22 fighter sprites (11 Bolt + 11 Rivet), 6 SFX, the music, the background and 5 props are present. *Re-run on the final submitted commit before the Canvas upload.* |
| Enter → "ROUND 1" → bell → FIGHT | ✅ automated: `fresh()` in every test; screenshot `evidence/screens/02-round-intro.png` |
| A/D move, J jab, K cutlass, L pop-gun, I block, S rewind, Esc pause, M/N mute, R rematch, F1 hitboxes | ✅ automated input path for move, jab, cutlass, pop, rewind and pause (section 7). Block, mute keys, F1 and rematch are exercised by `godot/tools/shots.gd` and the capture driver. |
| Every state reachable by input | ✅ `evidence/screens/` (some shots **posed**: fighters placed, then a real key press; see `godot/tools/shots.gd`) |

## 2. Character against the sheet

**Sheet vs. in-engine poses:** `design/character/pose-targets.png` (spec) vs. `design/character/generated-poses.png` (the shipped sprites at game scale with the hurtbox drawn on).

| Rule (CHARACTER-SHEET) | Result |
|---|---|
| 1. Helmet ≈ 40 % of height | ✅ All 11 poses come from inits drawn at the spec proportions. Strength 0.6 keeps that layout. Visually ~38–42 %. |
| 2. One window, two eyes | ✅ after an edit: SDXL-Turbo lost the eyes at strength 0.6, so they are **painted on every pose** (logged). |
| 3. Key on the back | ⚠️ **Changed.** The generated art has a black nozzle where the key should be, so the key is now a separate prop (`PROP-KEY`) attached at the back anchor and spun by code during rewind. |
| 4. Outline weight | ✅ consistent within the s43 set |
| 5. Brass helmet, red riveted tin suit | ✅ |
| 6. Mitten gloves, no fingers | ✅ |
| 7. Profile facing right; left = runtime flip | ✅ automated: `walking left flips Bolt's sprite`; screenshot `state-walk-left-flipped.png` |

**Collision:**
- `evidence/screens/03b-jab-hit-boxes.png` and `state-cutlass-boxes.png` show the F1 overlay: green = 50×106 hurtbox, red = active hitbox.
- **Bug found and fixed here:** `evidence/screens/before-fix/03b-jab-hit-boxes-sprite-offset-bug.png` shows the sprites drawn about 80 px up and left of their hurtboxes. `Sprite2D` was centred *and* offset by the feet anchor. Fixed with `sprite.centered = false` (commit `d9c248d`).
- **Art beyond the box:** the antennae (about 12 px above), the extended jab glove and the cutlass reach past the hurtbox, as the sheet says. The KO pose's hurtbox is irrelevant because no hit registers during KO.

**Silhouette re-test with generated art:**
- `design/character/silhouette-generated-in-game.png`: the helmet, antennae and boots read at 112 px.
- ⚠️ **Facing is weaker than in the v1 silhouette.** Because the key is now a separate sprite, the solid-black shape only shows facing through the small back nozzle and the helmet bulge. The key prop restores the cue in play.

## 3. Storyboard against the slice

| Panel | Slice equivalent | Match / difference |
|---|---|---|
| 01 Closing time (wide, high angle, design) | `01-title.png` | **Different.** The slice title is a dimmed overlay on the arena at eye level, not a high-angle shot of the counter. ENV-TITLE was a stretch goal and wasn't made. |
| 02 Round start (gameplay) | `02-round-intro.png`, `02b-fight-idle.png` | ✅ ROUND 1 → FIGHT!, bell, full bars and dials. **Difference:** the arena is inside the bowl on the counter seen from outside, not the bowl's interior (see ASSET-LOG ENV-BOWL v2). |
| 03 Jab lands (gameplay) | `03-jab-hit.png`, `03b-jab-hit-boxes.png` | ✅ jab pose, spark, Rivet hurt, Rivet's bar drops, Bolt's dial ticks down |
| 04 Rewind close-up (design, low angle) | `04-rewind.png` | Gameplay shows it at medium distance (the gameplay camera never zooms). The key-spin is visible as the key narrowing and widening. |
| 05 Spring runs dry (gameplay, Dutch roll) | `05-spring-empty.png`, `05b-knockdown-hurt.png` | ✅ EMPTY! label, slump pose, knockdown. The camera roll (5°) happens on a knockdown. |
| 06 Back off and rewind (gameplay) | capture `fight-4k` + `06b-popgun-cork.png` | ✅ |
| 07 Knockout (design, low angle) | `07-knockout-win.png`, `07b-knockout-lose.png` | ✅ K.O., winner text, R to rematch, music stops. Shot at eye level, not low angle. |

## 4. Sound events: exactly one sound per occurrence (automated, `godot/tests/test_slice.gd`)

| Event | Check | Result |
|---|---|---|
| SFX-JAB | 8 presses in range → 8 hits, 8 sounds | ✅ |
| SFX-JAB, held | J held 1.5 s → 1 attack, 1 sound | ✅ |
| SFX-CUTLASS | 5 swings → 5 hits, 5 sounds | ✅ |
| SFX-POP | L held 1 s → 1 cork, 1 sound | ✅ |
| SFX-REWIND | held 2.0 s from 40 wind → exactly 6 clicks (one per 10 wind); no clicks after full | ✅ |
| SFX-EMPTY | once on entering EMPTY, not repeated while stalled | ✅ |
| SFX-BELL | once at round start, once at KO, not repeated on the KO screen | ✅ |

**Captured real play:** `evidence/film/fight-inputs.jsonl`. A 24.4 s scripted round produced bell 2, jab 13, cutlass 3, pop 1, rewind 26, empty 1.

## 5. Music

| Check | Result |
|---|---|
| Seam (automated, `tools/edit/check_seam.py`) | ✅ seam sample jump 0.0057 < 99th percentile of normal steps 0.1176; level change +0.77 dB |
| Loop flag on, playing during fight | ✅ automated |
| Spring < 25 % → slows (pitch 0.85) | ✅ automated |
| Pause → low-pass + −10 dB; unpause restores it | ✅ automated (bus effect state) |
| KO → stops | ✅ automated |
| **Human: loop over repeated plays** | ✅ Tharun: "music alone is fine" (section 8). He did not report a click; he didn't count repetitions explicitly. |

## 6. Muted play

- ✅ automated: **sound never decides state.** The same scripted fight run muted and unmuted ends in the identical state `[62.5, 83.0, 30.7, 23.0, 191.69, 287.03, 2]` (hp, wind, x positions, round state).
- Visual cues that replace sound:
  - HUD spring dials (they turn red below 25 %)
  - EMPTY! / rewinding / FULL / block labels above the fighters
  - a distinct pose for every state
  - hit sparks, hitstop and screen shake
  - K.O. text
- ✅ human muted playtest: "the muted also works good" (section 8)

## 7. Automated checks

**Command:**
```bash
godot --headless --path godot --script res://tests/test_slice.gd
```

**Result at `64c037a`: 25 checks, 0 failed.**
- The first run had **8 failures**: `evidence/tests/run-01-setup-bug.txt`.
- **Cause, from a frame trace:** the test froze Rivet's brain 3 frames *after* the round started. In those frames Rivet fired a cork that interfered with every test.
- **Fixed in the test** (freeze before the round). I also added a gameplay change: a 1.5 s pop-gun cooldown at round start, because a cork on frame 1 felt cheap.
- No assertion or expected value was changed between the two runs.

**Seam check:** `python tools/edit/check_seam.py` → 2/2 PASS.

## 8. Human playtest (Tharun) — sound on, then muted

**Session 1, 2026-10-06 ~20:00, revision `64c037a`, sound on.** Tharun's own words, as given:

> "I have played the game but it is very simple the characters are so simple and music too when the music plays it's like full of metal sounds"

- **Characters "so simple":** this matches a known trade-off. The pose pass chose consistency (img2img strength 0.6, flatter look) over the richer paint of the reference (strength 0.75+ drifted between poses; FRICTIONAL, CHAR-* v3). Not fixed in this slice. Next step: a stronger model or a pose-conditioning method that keeps identity at higher detail.
- **Music "full of metal sounds":** asked to listen with effects muted (N), Tharun reported **"music alone is fine"**. So the metallic wall comes from the **sound-effect layer**, not the music: rewind clicks fire 4 per second while held (26 in the 24 s captured round), plus the tin clangs.
  - Warmer music candidates (MUS-WALTZ v2) had been started as a precaution; they were stopped unused.
  - **Not fixed** in this slice: the game source is frozen at `64c037a` for the film.
  - **Next step:** a quieter, lower-pitched rewind click (or one click per half-turn) and the SFX bus at about −6 dB under the music.
- **Muted session** (M + N): Tharun reported **"the muted also works good"**. The fight stayed readable without sound.
- **Overall:** "very simple". Recorded as a limitation (section 11).

## 9. Inspect → revise cycles (driven by observations)

| Observation | Evidence | Revision |
|---|---|---|
| Text-only prompts couldn't hold Bolt's identity (photoreal, porthole framing, colour bleed) | `design/rejected/CHAR-REF-v1…v4.jpg` | Switched to img2img from the spec sketch (v5–v7) |
| **F1 confirmed:** pose drift with plain sketch inits | `design/rejected/CHAR-JAB.jpg` | Inits copy the accepted reference's features; one seed for all poses (v2) |
| Sprite drawn off its hurtbox | `before-fix/…offset-bug.png` → `03b-jab-hit-boxes.png` | `sprite.centered = false` |
| SFX v1 trims started on noise; multi-hit clips | `evidence/sfx-scores.txt` → `sfx-scores-v2.txt` | Trim from the loudest transient |
| No generated EMPTY candidate falls in pitch | `sfx-scores-v2.txt` pitch_drop ≈ 1.0 | Pitch-fall edit, pitch_drop 1.18 |
| **Stun-lock:** EMPTY fired 6× in one dry-run round; a 0-wind fighter could be chain-stalled to KO | capture dry runs (FRICTIONAL) | HURT → IDLE always; 0-wind fighters can't walk; dry run → 1 EMPTY |
| **F4 partly refuted:** Rivet suit 2.35:1 vs real background (predicted 1.07:1) — but Bolt's yellow helmet vs the pink castle behind his start position is 1.02:1 luminance | `evidence/contrast-F4-recheck.txt` | **Not fixed.** Bolt stays readable by hue and the dark outline. Next step: move the start positions off the castle, or darken the castle |

## 10. Predicted failures (CHANGE-BRIEF section 4): outcomes

| # | Prediction | Outcome |
|---|---|---|
| F1 | Pose drift | **Confirmed**, then mitigated (ref-matched inits, one seed, painted eyes) |
| F2 | Hit sound fires twice | **Refuted** by test (the `has_hit` flag works) |
| F3 | Music loop clicks | **Refuted:** the automated seam check passes, and the human found the music alone fine |
| F4 | Rivet vanishes on the background | **Partly refuted** (2.35:1); a new low-contrast spot was found for Bolt |
| F5 | Rewind clicks every frame | **Refuted** by test |
| F6 | Unreadable muted | **Refuted:** state identical muted (automated), and the human muted session "works good" |
| F7 | Weapons don't sit in the hand | **Partly.** Cutlass and pop-gun attach at the computed hand anchor; the grip offsets were set by eye from one screenshot each, not measured per pose |

## 11. Honest limitations

1. **Sound effects and music were picked by Claude's signal analysis, not by listening,** because Tharun asked Claude to choose. The human listening check is section 8.
2. The background shows the bowl from outside; the concept said "inside the bowl".
3. Rivet is a deterministic pattern, not AI.
4. The eyes are hand-painted on every pose, and the win pose uses seed 42 rather than 43.
5. The 4K capture take differs from the 720p dry run, because `--fixed-fps 30` changes physics stepping. Both are genuine runs.
6. Low luminance contrast between Bolt's helmet and the pink castle (section 9).
7. **Playtester verdict: "very simple"** characters and game. The effects mix is dense with metal sounds (section 8).
8. Only one human playtester, and that is me, the developer.

---

# Assignment 3 — 3D props (castle, windkey, toybox)

*Blender 5.2.2 LTS · Godot 4.7.2.stable.official.ed1daf0bf · macOS 15.6 (Apple M4) · MCP for Blender package 2.1.9 / add-on 1.8 · 2026-10-15*

**Route per asset:** `castle` and `windkey` were built **through the Blender MCP**, in a separate Claude Code session driving my open Blender (code in `tools/blender/build_castle.py` and `build_windkey.py`). `toybox` was built by the **script route** (`tools/blender/build_toybox.py`, headless Blender). The first windkey was also script-route (`build_windkey_script_route.py`, kept for comparison); it was rebuilt through the MCP on 2026-10-16 and gave identical numbers. All three were exported by `tools/blender/export_glb.py` (glTF Binary, +Y Up on).

## A3-1. Interface notes
Six parts in BLENDER-NOTES.md, with my own screenshots `evidence/blender/01-mcp-connected-port-9876.webp` and `02-interface.webp`. The descriptions are Claude-drafted and labelled as such; the "What I noticed" lines are my observations.

## A3-2. Size: brief vs Blender vs Godot (metres, W × D × H; Godot reports X × Y × Z, so its Y is height)

| Asset | Brief | Blender (saved .blend, `dimensions`) | Godot AABB (headless) | Result |
|---|---|---|---|---|
| castle | 1.80 × 0.82 × 2.30 | 1.80 × 0.82 × 2.30 | 1.80 × 2.30 × 0.82 | match |
| windkey | 0.60 × 0.14 × 0.70 | 0.60 × 0.14 × 0.70 | 0.60 × 0.70 × 0.14 | match |
| toybox | 1.26 × 0.76 × 0.75 | 1.26 × 0.76 × 0.75 | 1.26 × 0.75 × 0.76 | match |

The Blender numbers were read by a headless script from the saved `.blend` files (`ob.dimensions`), and for castle and windkey also by the MCP's `get_scene_info` in my live session. **Sidebar screenshots:** only the toy box has one (`evidence/blender/05-toybox-after.webp`, Item tab: 1.26 × 0.76 × 0.75 m, scale 1.000). The key also has one: `evidence/blender/06-windkey-sidebar.webp`, my own screenshot. It shows the Item tab at 0.6 × 0.14 × 0.7 m, Scale 1.000, and Statistics *Triangles 192 / 192*. The castle has one too: `evidence/blender/07-castle-sidebar.webp`, my own screenshot. It shows the Item tab at 1.8 × 0.82 × 2.3 m, rotation 0°, Scale 1.000. The Statistics overlay was off in that shot, so the castle's 156 tris come from the script and the MCP `get_scene_info`, not Blender's overlay. The MCP `look` views are in `evidence/blender/03-castle-mcp-look.png`.

## A3-3. Upright and scale
Godot check: every scene and mesh node has scale (1, 1, 1) and rotation 0, and the castle and key are tallest along Y. The castle's door surface and the toy box's latch surface sit at +Z (0.40 and 0.365), so the **front faces a +Z camera**. Prediction A3-F2 did not happen.

## A3-4. Origin
The AABB min Y is 0.0000 for all three, alone and in `prop_room.tscn` (world x ranges −3.10..−1.30, −0.30..0.30, 1.37..2.63). Each prop placed at y = 0 sits on the floor. The render `evidence/godot/prop_room.png` shows the bases on the floor, with shadows touching. Prediction A3-F3 did not happen.

## A3-5. Triangle count
castle 156 / 200 · windkey 192 / 250 · toybox 48 / 100. These were counted by the Blender script (n-gons fan-triangulated) and agree with the Godot check's surface index counts and the MCP's `get_scene_info` tri counts. Blender's Statistics overlay shows *Triangles 192 / 192* for the key in my screenshot `06-windkey-sidebar.webp`.

## A3-6. Imports and appears
`godot --headless --path godot --import` gave no errors. The check `timeout 120 godot --headless --path godot --script res://tests/check_props3d.gd --fixed-fps 60` gives **RESULT: PASS (0 failing)**, exit 0. Full output: `evidence/check_props3d.txt`. The render `evidence/godot/prop_room.png` shows all three side by side: floor, one DirectionalLight3D, one camera.

**What the check does NOT show:** whether the props look right, read as what they are, or suit Tin Knockout's style or lighting. **Also:** Godot exited 0 even when the check script failed to parse, so a 0 exit code alone is not proof. Read the `RESULT:` line.

## A3-7. HUMAN CHECK: look
**My check (2026-10-16, after the hand edit):** I opened `prop_room.tscn` in the Godot editor, walked the camera around the three props, and ran the scene with F6. My verdict: **"everything works fine"**: they read as what they are, with no problems I noticed. I did not take a screenshot.

**Claude's renders, for evidence (not my screenshots):** `godot/tools/shot_prop_views.gd` rendered the scene from six angles into `evidence/godot/views/` (`contact_sheet.png`: front, behind, below, and a close-up of each prop). Claude's observations:
- Front: the door and latch face the camera; the green band shows.
- Behind: no holes; the back of the castle is plain (the door is front only).
- Below, through the one-sided floor: every base is closed; no missing faces.
- The **cream lid (`#E8DCC0`) reads as near-white** under this light. Next step: a darker cream, or less sun energy.
- The key is small beside the castle, which is correct for the brief's sizes.
- In the key close-up the castle looks tilted. That is wide-angle perspective at close range, not geometry; the castle close-up shows it upright.

The first run of this render script hit the same `Node not inside tree` mistake as the check (`look_at` before the room was in the tree), so its first view used the wrong camera. It was fixed (`look_at_from_position` after one frame) and re-rendered with no errors.

## A3-8. What Claude got wrong
**Claude's first Godot check passed when it should not have.** It called `global_transform` on nodes not yet inside the scene tree. Godot logged `Condition "!is_inside_tree()" is true. Returning: Transform3D()` and returned the identity, so "toybox sits on the floor in the room" was computed as if every prop stood at the origin, and printed PASS without testing placement. This is the same kind of error as the Module 3 floor check. **Fix:** compute transforms from local transforms up to the root (`to_root()`). The rerun reports real world positions (castle x −3.10..−1.30) and no engine errors. The second attempt also hit a GDScript parse error, and Godot still exited 0; see A3-6.

## A3-9. Inspect → revise
1. **Check revised from an observation** (A3-8): the engine ERROR lines showed the room check proved nothing. The transform maths was rewritten and the check rerun.
2. **Hand edit in Blender (mine):** I recoloured the toy box band from navy `#23395B` to green `#2E7D32`, in the Material tab → Base Color in Material Preview (`evidence/blender/04-toybox-before.webp`, `05-toybox-after.webp`). The Item tab still showed 1.26 × 0.76 × 0.75 m at scale 1.000. Re-exported; the Godot check reads albedo `#2E7D32` and still passes. The material slot is still *named* `toybox_navy`. **What it taught me (my words):** "Editing the hand taught me that Blender’s interface relies on coordinating specific Properties tabs, color pickers, and viewport shading modes just to see surface changes take effect in real time."

## A3-10. Predicted failures A3-F1 … F7: outcomes
| # | Outcome |
|---|---|
| F1 wrong size ×2/×10 | Did not happen. All three match within ±0.01 m in Blender and Godot. The castle code avoided the 2 m default cube by using `size=1.0` and scale, then applying. |
| F2 lying on side / backwards | Did not happen (A3-3). |
| F3 floats/sinks | Did not happen (A3-4). |
| F4 unapplied scale/rotation | Did not happen. Node scale (1,1,1), rotation 0. The key's lobes are rotated 90° per part and applied before joining. |
| F5 too detailed | Did not happen. Segment counts are as specified, and all three are under budget. |
| F6 colour lost | Not lost: Godot albedo hex values equal the Blender values (e.g. castle `#D98BA0`, `#3E8E86`, `#3A2A20`; band `#2E7D32` after my edit). But the cream lid *reads* near-white under the sun light (A3-7), so a colour can survive export and still not look right. |
| F7 MCP breaks | Partly. Setup needed three fixes (FRICTIONAL.md). The first `get_scene_info` returned `Could not connect to Blender`; it worked 4 minutes later. Then the MCP built the castle and, on 2026-10-16, the key (after the auto-mode safety check blocked a scene-clearing call and I approved it). The toy box stayed script-route. |

---

# Assignment 5 — shaders, materials and the Godot shading language

*Drafted by Claude from the committed logs and captures. Every row says who checked it. Rows marked **Tharun's check** are human checks: Tharun's own words, which Claude does not write.*

- **Source revision:** the game source is as of `2e6946d` (the F9 capture key). Later commits add only evidence and docs; the final `a5` SHA goes in SUBMISSION.md.
- **Engine:** Godot 4.7.2.stable.official.ed1daf0bf.
- **Renderer:** Forward+ on Vulkan (MoltenVK) (`godot/project.godot:15, 31`).
- **Machine:** macOS 15.6, Apple M4.
- **Tests:** all run through `scripts/run-test.sh`, the handout's exact wrapper (`23a0363`).

## A5-1. Baseline (before and after)

| Suite | Before A5 (`23a0363`, 60 fps) | After A5 (60 fps) |
|---|---|---|
| `test_slice.gd` | 25 checks, 0 failed | 25 checks, 0 failed |
| `check_props3d.gd` | 23 PASS, RESULT PASS | RESULT PASS (0 failing). It now prints `albedo=#000000` for `toybox_fresh` (finding M9). |

## A5-2. Shaders parse

| Shader | Author | Evidence |
|---|---|---|
| `rewind_tint.gdshader` | Tharun (colour line suggested by Claude, recorded) | `6ffb7ce`. Import with no SHADER ERROR; uniform list `rewind_amount` (3), `tint_color` (20), `tint_strength` (3); asserted by `test_rewind_tint.gd`. |
| `painted_tin.gdshader` | Tharun (structure and skeleton suggested by Claude, recorded) | `72c4bc1`. Spatial; 3 samplers and 5 uniforms in groups paint and metal; asserted by `test_materials.gd`. |
| `hint_experiment.gdshader` | Tharun | `fab8a41`. Spatial, unshaded; 2 samplers and 1 bool; asserted by `test_materials.gd`. |
| `standard_generated.gdshader` | Godot editor (converted by Tharun) | `c65be67`. Imports with no SHADER ERROR. |

**Mutations** (Tharun edited, Claude ran the test; `evidence/a5/mutations/`):

| Mutation | Test | Result |
|---|---|---|
| m1: semicolon deleted (`rewind_tint` line 3) | `test_rewind_tint.gd 60` | SHADER ERROR "Expected a ';'"; uniform list `[]`; 5 of 50 failed; **exit 1** |
| m2: `rewind_amount` → `rewind_amt` in the shader only (lines 3 and 8) | `test_rewind_tint.gd 60` | No SHADER ERROR; 2 of 50 failed (uniform type and source checks); **exit 2** (the exit code is the failure count, as in `test_slice.gd`; non-zero = fail) |
| m2, first attempt (line 8 only) | same | A parse failure ("Unknown identifier 'rewind_amt'"), not the intended rename. Kept as an attempt. |
| m3: `source_color` deleted from `metal_albedo` (`painted_tin` line 3) | `test_materials.gd 60` | No SHADER ERROR; 1 of 55 failed ("colour sampler metal_albedo has source_color"); **exit 1** |

**What the mutations showed:** in m1 and m2, 45 and 48 driver checks still passed. A material readback proves nothing about the shader; only the uniform-list and source-text assertions catch these.

## A5-3. Driver: sampled every frame at 30, 60 and 144 fps through real input

`test_rewind_tint.gd` (agent, `3196f5c`; two test bugs fixed by Claude in `7115992`) gives **50 checks, 0 failed** at each of 30, 60 and 144.
- **Input:** rewind is held with `Input.action_press`, and pause is a parsed input event.
- **Rivet:** acts only through `brain.think`.
- **Sampling:** at `process_priority` 1000.

| Rule | 30 fps | 60 fps | 144 fps | Tolerance |
|---|---|---|---|---|
| R2 fade-in 0→1 (0.15 s) | 0.1667 s | pass | 0.1528 s | ± one frame |
| R2 fade-out 1→0 (0.30 s) | 0.3000 s | pass | 0.3056 s | ± one frame |
| R3 retrigger, extend (from v, (1−v)×0.15 s) | 0.1333 s vs 0.1000 (at the edge of one 1/30 s frame) | pass | 0.0833 s vs 0.0833 | ± one frame |
| R5 release mid fade-in (v×0.30 s) | 0.2667 vs 0.2667 | pass | 0.1736 vs 0.1667 | ± one frame |
| R5 hit mid fade-in (REWIND → HURT) | 0.2667 vs 0.2667 | pass | 0.2014 vs 0.1944 | ± one frame |
| R4a `time_scale` 0.5 (game time 0.15 s, real time 0.30 s) | 9 frames = 0.300 s | 18 frames | 44 frames = 0.306 s | ± one frame |
| R4b tree pause / R4c game pause: value held, resumes from the same value | pass | pass | pass | exact |
| R6 Rivet's value stays 0 while Bolt rewinds, and the reverse | pass | pass | pass | exact |
| Fade start delay after the press (reported, not asserted) | 0.067 s | 0.033 s | 0.021 s | — |

**Why the start delay exists:** REWIND changes on the 60 Hz physics tick (`evidence/a5/headless-facts.txt:12, 23`), so at 144 fps the fade starts up to 1/60 s after the key press. R2 times the fade itself.

## A5-4. Controlled values: HUMAN CHECK

**Evidence (Claude).** Scripted-input windowed run (`tools/a5_capture_run.gd`: confirm, hold rewind, F9):
- in-engine captures `evidence/a5/captures/bolt_rewind_amount_*.png` (1280×720 = 2× game space);
- pixel samples in `evidence/a5/captures/pixel-samples.txt`.

| `rewind_amount` | A (chest): predicted → captured | B (helmet): predicted → captured |
|---|---|---|
| 0.0 | (217, 87, 64) → (217, 87, 64) | (251, 188, 34) → (251, 188, 34) |
| 0.5 | (185, 105, 112) → (185, 105, 112) | (211, 181, 89) → (211, 181, 89) |
| 1.0 | (154, 124, 160) → (153, 123, 159) | (171, 174, 145) → (171, 174, 144) |
| 2.0 (set from code) | → (90, 160, 255) | → (90, 160, 255) |

**Differences:** at 1.0 the only differences are −1, in exactly the five channels whose predicted value was x.5 before rounding (CHANGE-BRIEF A5.3 note).

**`hint_range`:** at 2.0 both pixels are the pure tint, so the shader received 2.0 × 0.5 = 1.0. **`hint_range(0.0, 1.0)` does not clamp a value set from code.** That matches the prediction in A5.7 Q7. A material readback alone could not show this (`headless-facts.txt:9`).

**OS screenshot vs capture** (`evidence/a5/captures/os-screenshot/comparison.txt`):
- The OS screenshot is full-screen Retina (4.725×) and tagged with the "Display" ICC profile.
- Averaged static-background patches differ from the capture by up to (−8, +2, −1), shifted most in red.
- So the capture is the one trusted for predictions.

**Tharun's check (in Tharun's words):** The predictions match the actual pixel values closely. The small off-by-1 difference at rewind_amount = 1.0 is caused by floating-point rounding when mixing color channels. I trust programmatic image capture over OS screenshots because OS grabs include display color profiles, OS compositing, and potential downscaling, whereas direct buffer captures give the exact raw pixel data.

## A5-5. In play: HUMAN CHECK

**Evidence:** OS screenshot during play (`os_screenshot_rewinding.png`) shows Bolt and Rivet both rewinding and both tinted blue.
**Tharun's playtest (2026-11-01, windowed run, `godot --path godot`), in Tharun's words:**
- **Scope:** About 6 minutes, 4 rounds, rewound about 20 times including taps, quick holds, and getting hit.
- **Visual read:** The blue tint reads clearly as an "open, punish now" window on both Bolt and Rivet, making the rewind state immediately distinct during combat.
- **Fade timing:** The fade feels well-tuned and responsive, snapping on quickly to register the action, then easing off at a slower, more readable pace.
- **Exclusions:** The key and weapon correctly remain entirely untinted, keeping props distinct from the character color shifts.
- **Pause check (R4c):** The playtest run paused with P. *(Whether the tint visibly froze is not stated; R4c's hold is covered by the headless test, A5-3.)*
- **Gameplay side-effects:** No unintended changes occurred; movement speed, hit detection, and game timing remained completely consistent throughout long holds, quick taps, hits, and pauses (P).

## A5-6. Hint experiment: HUMAN CHECK

**Evidence (Claude):** `evidence/a5/captures/hint_quads.png` (windowed, Forward+). Band centres sampled in `hint-samples.txt`.

| Band (file) | Quad S (`source_color`): predicted → measured | Quad D (data): predicted → measured |
|---|---|---|
| 64 | 64 → 64 | 137 → 137 |
| 128 | 128 → 128 | 188 → 188 |
| 192 | 192 → 192 | 225 → 225 |

**Tharun's check (in Tharun's words):** The top quad (Quad_S) keeps the values 64, 128, and 192 completely unchanged because the sRGB texture decode and the output screen encode cancel each other out. The bottom quad (Quad_D) appears lighter because the raw data is treated as linear values and encoded once on output, brightening the midtones.

## A5-7. Interface sweep: HUMAN CHECK

**Evidence (Claude):** `evidence/a5/captures/toybox/sweep_contact_sheet.png`.
- Each `painted_tin` uniform is set at runtime on the fresh material only, to its minimum, the shader default and its maximum; nothing is saved.
- The worn box stays unchanged in every row.
- Lighting: the prop room as A3 left it (Sun energy 1.0 with shadows, ambient 0.6, Linear tonemap; SSAO, SSIL, SDFGI, glow and fog off).

**Tharun's check (in Tharun's words; revised after comparing the first draft with the contact sheet):**
- `paint_color`: Sweeps from black (min) to bright red (default) to pure white (max), changing overall brightness and tint rather than shifting through a range of red hues.
- `paint_roughness`: No noticeable visual difference between min, default, and max at this camera distance (connecting to finding M5, as the lack of metallic variation makes roughness changes subtle).
- `wear_amount`: Cleanly reveals the underlying metal through the worn paint mask, with max showing the entire box covered in dark bare metal.
- `normal_depth`: Controls the intensity of the surface dents; max increases the depth and contrast of the indentations cleanly without causing normal stretching on UV seams.
- `uv_scale`: At min (0.5), the texture pattern creates large, smeared dents that break the realistic scale; at max (8.0), the pattern becomes very fine and almost disappears into a smooth surface.

## A5-8. One shader, two materials: HUMAN CHECK

**Evidence (Claude, measured)** from `evidence/a5/captures/toybox/edit_checks/README.txt`:
- **Side by side:** `toyboxes_side_by_side.png`.
- **Shader edit** (Tharun: `uv_scale` default 2.5 → 6.0): both boxes changed (fresh 88 px, worn 1622 px; castle 0).
- **Material edit** (Tharun: worn `wear_amount` 0.55 → 0.2): only the worn box changed (6698 px; the fresh box unchanged except the worn box's edge at x 885–888).
- Both edits were restored.

**Tharun's check (in Tharun's words):** Editing the parameter directly in the .gdshader file updated both toy boxes simultaneously because they share the same shader definition, whereas editing a value in a specific .tres material file only updated that individual toy box instance, confirming parameter inheritance and instance separation work correctly.

## A5-9. Material wiring and texture data

- `test_materials.gd 60`: **55 checks, 0 failed**. After deleting `godot/.godot` and reimporting, still **55/55** (`97be9e1`, `logs/test_materials_60fps_fresh_cache.log`).
- m3 (`source_color` removed) makes it exit 1 (A5-2).
- **Curl ratio** (stride 4; calibration `logs/calibrate_normal_map_60fps.log`):
  - `nor_gl` (bound): GL 0.0658, DX 1.9342;
  - `nor_dx`: GL 1.9342, DX 0.0658.
  - The sign convention is not reversed; the threshold is < 0.5.
- **Import settings:** the editor rewrote no `.import` file. `git status` after Tharun's first editor session (the StandardMaterial3D conversion) showed only the new shader. The fresh-cache reimport rewrote nothing either.
- **Audit:** `godot/MATERIALS.md` (agent `cc28ecd`; Tharun's review and correction `b5f35c2`).

## A5-10. Agent mistakes caught

| Mistake | Who caught it, and how |
|---|---|
| The CLAUDE.md draft cited `README.md:8` for the engine. That README line says Forward+ applies "from Assignment 6 on", which is stale. It also left the engine version unconfirmed. | Claude's reference check; Tharun's review (`e5d77af`). |
| The driver test read `--fixed-fps` from `OS.get_cmdline_args()`, which the engine consumes, so the period was always 1/60. | The 30 and 144 fps runs failed. Fixed in `7115992`. |
| The test's R4c lookup returned −1 at 30 fps, and `samples[-1]` silently read the last sample. | The 30 fps failure; fixed in `7115992` (now asserts that the sample was found). |
| Claude's first fix for the period used `root.get_process_delta_time()` too early (it read 1/24 at 30 fps). | A rerun still failed; fixed in the same commit. |
| MATERIALS.md cited `prop_room.tscn:30-32` for the Sun's energy, but that is the engine default and is not in the file. | Tharun's review (`b5f35c2`); Claude spotted it while recording the review. |
| The headless ResourceSaver wrote `= null` for unset uniforms. | Claude's inspection of the `.tres` (`ceaece8`, finding M4). |

## A5-11. Inspect → revise cycles

1. The test failed at 30 and 144 fps. Inspecting the log showed "(60 fps)" printed at every rate, so the bug was in the test, not the driver. The period was then measured from the delta: the first attempt was wrong, the second right (`7115992`).
2. The second mutation's first attempt failed for the wrong reason, a parse error instead of a rename. Inspecting the SHADER ERROR line ("Unknown identifier") showed line 3 was unchanged. Tharun renamed both lines, and it then failed the uniform-list check as intended.

## A5-12. Predicted failures (CHANGE-BRIEF A5.6): outcomes

| # | Outcome |
|---|---|
| A5-F1: Bolt and Rivet sharing one material | Did not happen. R6 assertions pass at all three rates: separate material objects, and Rivet stays 0 while Bolt rewinds and the reverse. The OS screenshot shows both tinted independently. |
| A5-F2: the duration depends on frame rate | Did not happen. The driver uses `delta`; durations are within one frame at 30, 60 and 144. |
| A5-F3: retrigger restarts from 0 | Did not happen. R3 "no frame-to-frame drop" passes at all three rates. |

## A5-13. What no headless run shows

Nothing headless says how anything looks (`evidence/a5/headless-facts.txt:3`). The look checks are A5-4 to A5-8, from windowed captures and Tharun's own eyes.

## A5-14. Limitations

- `claude -p` hit the account's spend limit mid-session (until 2026-12-01). The audit, test fixes and captures therefore ran in the interactive desktop session; see SOURCES.md.
- The captures are scripted-input runs, labelled as such. Tharun's playtest is the unscripted check.
- `painted_tin` writes no `METALLIC` (M5), so the worn bare metal is shaded as a non-metal.
- A dummy-renderer teardown ERROR appears in headless logs that free a ShaderMaterial mesh (M1). It prints after the result line, and the wrapper ignores it.
- The A5 film was built by a Claude film session; Tharun watched it before uploading. File `claude-liam-walker-tinknockout-tharun-m-a5-shaders.mp4`, SHA-256 `6568f966a28b65ffad73d3aac36430b4f222d5f065af60dfd930946d141b2ed8` (SUBMISSION.md).

---

# Assignment 6 — particle effects

*Sections drafted by Claude from the logs named in each row; Tharun's own observations are marked "(Tharun)".*

**Environment for every A6 result:** Godot 4.7.2.stable.official.ed1daf0bf; Forward+ on Vulkan 1.2.334 (MoltenVK); GPU Apple M4; macOS 15.6. Window 1280×720, viewport 640×360. Source revisions: each section names its commit; the Use It table below names the revision it was checked at.

## A6-1. Config test: mutations (Step 2)

`godot/tests/test_impact_effect_config.gd` reads every setting the brief names (A.3a–A.3c) back from the loaded scenes. Unmutated: `135 checks, 0 failed`, exit 0 (`logs/test_impact_effect_config_60fps.log`, rerun after each restore). Each mutation was made by hand in `godot/effects/impact_effect.tscn`, run once, then undone with `git checkout`.

| # | Mutation | Test result | Log |
|---|---|---|---|
| M1 | Godot 3 name: Shards line 25 `initial_velocity_min = 60.0` → `initial_velocity = 60.0` | `FAIL  Shards initial_velocity 60 / 90 (got 0.0 / 90.0)`; `135 checks, 1 failed`; exit 1 | `evidence/a6/mutations/m1-godot3-name.log` |
| M2 | Value drift: Shards line 81 `amount = 16` → `amount = 12`, brief unchanged | `FAIL  Shards amount 16 (got 12)`; `135 checks, 1 failed`; exit 1 | `evidence/a6/mutations/m2-value-drift.log` |

**M1, what else showed it: nothing.** Godot loaded the scene without a warning; the M1 log has no line containing "warn", "error", "unknown" or "invalid". The unknown float line was dropped and `initial_velocity_min` stayed at its default 0.0, as probed earlier (`design/a6/BRIEF-FACTS.md` §5). This is CHANGE-BRIEF prediction F4, confirmed: the read-back is the only check that caught it.

**M1, does the effect still fire?** Yes. With the mutated file, the windowed preview (`impact_preview.tscn -- --loop`, real time, about 120 fps) fired and finished both bursts on every one of 16 loops ("burst 1 fired at frame 10 … finished at frame 31–48"), with no error printed.

**M1, how it looked (Tharun):** Watching the run with min speed dropped to zero, I saw most shards still fly outward near their usual distance, but a noticeable cluster fell short and pooled closer to the center origin.
_(From the single M1 preview run above, written down after the restore and after Claude had stated the expected result: speed random in 0–90 instead of 60–90, so about half the shards keep roughly their normal reach.)_

**M2:** a wrong number in the scene is caught even though it is a valid Godot 4 name; the test's expected values are the brief's, so the test catches drift between brief and scene.

## A6-2. Effect A wired: state test (Step 3)

Plan: `evidence/a6/step3a-plan.md`, approved step by step. Wiring: `godot/game/main.gd` passes `blocked` to `_on_impact`, which keeps the star, shake and roll and calls `_spawn_impact`: a fresh instance of the normal or blocked scene per impact, a child of Main at `p`, `restart()` after `add_child`, freed when both emitters emit `finished`.

`godot/tests/test_impact_effect_state.gd`, through the wrapper at a fixed 60 fps (it does not wait on audio): **44 checks, 0 failed**, exit 0 (`logs/test_impact_effect_state_60fps.log`). Bolt is driven through the real Input path; Rivet's block and pop come from a stand-in brain that sets his `intent` (SETUP, like test_slice's `FrozenBrain`), because the game has no keys for Rivet. The test never calls the spawn code; bursts are counted as they enter Main's tree.

| Scenario | Result | Rule |
|---|---|---|
| Scene load, round to FIGHT | 0 bursts | A-R1 |
| 6 landed jabs | 6 `impact_effect.tscn` bursts, each at the attack-box centre (339, 227), under Main | A-R1, A-R2, A-R4, A-R5 |
| Whiffed jabs and cutlass, walking, rewinding | 0 bursts | A-R1 |
| Bolt's cork hits Rivet | 1 burst at the cork's position; the cork frees itself; the burst is still under Main afterwards and frees itself 15 frames later | A-R2, A-R4 |
| Bolt's and Rivet's corks land 5 frames apart | 2 distinct bursts alive at once, each at its own cork's position | A-R3 |
| Rivet blocks a jab | `impact_effect_blocked.tscn` at the attack-box centre | A-R5 |
| Pause (real event) right after a hit | the burst still processes and frees itself while paused (13 frames) | A-R7 |
| End of every scenario | live bursts back to 0 | F2 |

All existing tests unchanged after the wiring: `test_slice` 60 25/0; `check_props3d` 60 PASS; `test_rewind_tint` 30/60/144 50/0 each; `test_materials` 60 55/0; `test_impact_effect_config` 60 135/0. `git diff scripts/run-test.sh godot/shaders` empty.

**Does the state test catch failures?** (logs in `evidence/a6/mutations/`)

| Run | What changed | Result |
|---|---|---|
| First run | none; a bug in the test: it compared two bursts after both were freed, and freed objects cannot be told apart | `44 checks, 1 failed` (`state-run1-test-bug.log`); fixed by recording each burst's instance id at spawn |
| M3 | main.gd temporarily set `emitting = true` before `add_child` instead of `restart()` after it | `44 checks, 0 failed` (`state-m3-emitting-before-tree.log`): **not caught, because the predicted failure did not happen**: `finished` still fired and every burst freed itself |
| M4 | main.gd temporarily never freed the burst | `44 checks, 5 failed`: the four F2 checks and the A-R7 free check (`state-m4-no-queue-free.log`) |

main.gd was restored byte for byte after M3 and M4.

**F2, outcome:** the brief predicts that a burst started with `emitting = true` before its first frame never emits `finished` (from Claude's earlier probe). In main.gd's setup, headless, that did not reproduce (M3). The leak itself is caught when it happens (M4). The brief's A.4 note and the CLAUDE.md line state the probe more broadly than this result supports.

**What the state test cannot show:** how the burst looks, its draw order on screen beyond the `z_index` value, and its contrast against the castle; a headless run draws nothing.

### HUMAN CHECK: in the running game (Tharun, 2026-11-08)

Windowed run, `godot --path godot`, 1280×720; closed with no `ERROR` or `SCRIPT ERROR` in the terminal.

| Check | What I saw |
|---|---|
| Landed jab | The bright cyan core flash and dark charcoal shards burst right over the yellow star, and they were distinct enough to tell apart from the background flash. |
| Blocked hit | Didn't catch Rivet in a block state during this run, so I didn't see the blocked variant. |
| Cork hit | Didn't see a cork actually connect with Rivet, so I can't confirm the world-space anchor by eye. |
| Pause | Didn't pause at the exact frame of impact, so I didn't verify the unpaused continuation visually. |

**Second run, same day** (`godot --path …/godot`, windowed; closed with no `ERROR` or `SCRIPT ERROR`), aimed at the three checks missed above:

| Check | What I saw |
|---|---|
| Cork hit | Yes, a cork connected squarely against the target. Because of the world-space anchoring (local_coords = false), the impact burst appeared right at the precise point of contact and stayed cleanly pinned in space, holding its position even after the cork projectile itself vanished. |
| Blocked jab | Rivet successfully threw up his guard for a block. That hit looked distinct—instantly reading as a scaled-down, muted grey spark rather than the bright cyan and charcoal flash of a normal, unblocked hit, providing immediate visual feedback of the deflection. |
| Pause right after a hit | Pressing pause right on the frame of impact felt smooth and deliberate. While the rest of the game paused instantly, the impact effect didn't freeze mid-air; it continued its animation sequence naturally and finished its lifecycle cleanly. |

## A6-3. Effect B built and wired: config and state tests (Step 5)

Build (`d3f20d6`): `godot/tools/generate_steam_texture.gd` writes `steam_32.png`; `godot/effects/wind_steam.tscn` holds one emitter with the B.3 values, dormant (`amount_ratio` 0, `emitting` true). `godot/tests/test_wind_steam_config.gd` at 60: **33 checks, 0 failed**, including `amount_ratio`, continuous emission, `local_coords` and the unclamped scale point 3.0 (F1).

Wiring (plan `evidence/a6/step3b-plan.md`, approved step by step): `godot/game/main.gd` adds one steam instance under each fighter's `key_sprite` and connects `wind_changed` to `amount_ratio = steam_ratio(wind)` = clamp((25 − wind) / 25, 0, 1). Nothing else is set from code.

`godot/tests/test_wind_steam_state.gd`, through the wrapper at a fixed 60 fps: **34 checks, 0 failed**, exit 0 (`logs/test_wind_steam_state_60fps.log`). Bolt's wind moves only through real jabs and real rewinding; Rivet is frozen by a stand-in brain (SETUP).

| Real input | Wind | Result | Rule |
|---|---|---|---|
| Load, round start | 100 | both ratios 0, `emitting` on, `amount` 25 | B-R6 |
| 6 jabs | 28 | ratio 0 | B-R1 |
| 7th jab | 16 | ratio 0.36, `amount` 25 | B-R1, B-R3 |
| 8th jab | 4 | ratio 0.84, `amount` 25; Rivet's ratio still 0 | B-R3, one per fighter |
| Pause, then keys pressed | 4 | wind, ratio, `emitting`, `speed_scale` unchanged; the steam still processes | B-R4 |
| Rewind, 2 clicks | 24 | ratio 0.04: `amount × amount_ratio` = 1.00 | F5 |
| Rewind, 1 more click | 34 | ratio 0, `emitting` still true | B-R2 |
| Jab at Rivet on 5 hp | | Rivet KO; his key and steam hidden; Bolt's visible | B-R5 |
| Rematch event | 100 | both ratios 0; no extra steam nodes | B-R6 |

**Does it catch failures?** M5: main.gd temporarily set `amount` instead of `amount_ratio` → **34 checks, 11 failed** (`evidence/a6/mutations/steam-m5-sets-amount.log`). main.gd was restored byte for byte.

All tests after the wiring, through the wrapper: both Effect B tests and both Effect A tests at 60 (34/0, 33/0, 44/0, 136/0); `test_slice` 60 25/0; `check_props3d` 60 PASS; `test_rewind_tint` 30/60/144 50/0 each; `test_materials` 60 55/0. No SCRIPT or SHADER ERROR; `git diff scripts/run-test.sh godot/shaders godot/fighter` empty.

**What the state test cannot show:** how the steam looks and whether it fades smoothly when the ratio drops (B-R2's look); whether a hidden emitter keeps simulating and what shows when the key reappears (B-R5); that it draws behind the body and squashes while rewinding; and the frame on which the first puff becomes visible (F5's eyes half).

### HUMAN CHECK: in the running game (Tharun, 2026-11-08)

Two windowed runs, `godot --path godot`, 1280×720; both closed with no `ERROR` or `SCRIPT ERROR`. (Claude's first key list said R for rewind; rewind is S. The second run used S.)

| Check | What I saw |
|---|---|
| Low wind (7–8 whiffed jabs) | Yes, steam vented directly from Bolt's back key as his wind depleted. It rendered as a semi-translucent, rising white plume puffing upward from the key housing. |
| Rewind (hold S) | The steam emission stopped abruptly and cut out immediately upon triggering the rewind state, rather than tapering off with a smooth fade. |
| Rivet | No steam appeared on Rivet when his wind dropped. |

**Claude's notes on the last two rows** (facts from the code and a probe, not observations):
- *Rivet.* The wiring gives Rivet his own steam (the state test finds it under his key). Tharun's answer also said the effect "is anchored specifically to Bolt's key mechanism"; that explanation is not what the code does, so it is left out of the row above. A headless probe of the real game with Rivet's real brain for 30 s (`evidence/a6/probes/probe_rivet_steam.gd`, output `probe_rivet_steam.txt`): Rivet's steam was on for 7.0 s and visible the whole time, but his wind never went below 17.7, so the ratio peaked at 0.29 and was usually 0.01–0.04, at most 1 puff at a time. Rivet's brain backs off and rewinds as soon as his wind falls below 25 (`rivet_brain.gd:26-27`), the same threshold where the steam starts. Seeing almost no steam on him is consistent with that. This affects B.1's stated purpose (reading Rivet's wind).
- *Rewind.* Pressing S does not change the ratio at once: from wind 4 the first click comes after 0.25 s (ratio 0.84 → 0.44), the second at 0.5 s (0.04) and the third at 0.75 s (0). Setting the ratio to 0 does not delete live puffs either: in the fixture capture they keep drawing for 13 frames (0.43 s) after the ratio drops to 0 at frame 50. What does change the moment REWIND starts is the key itself: `key_sprite.scale.x` swings between full width and 15 % as the key spins (`fighter.gd:272-273`), and the steam, a child in local coordinates, is squashed with it (predicted in B.3, "parent and flip"). That squash is a likely cause of the abrupt look; it has not been checked frame by frame.

### A6-3 follow-up: rewind squash fixed (TUNING.md Effect B revision 1)

The in-game "cut out on rewind" was the key's spin squash narrowing every live puff (rewind strip r0, frame 34). The steam now rides `godot/effects/steam_mount.gd` (`SteamMount`), which follows the key's position, facing and visibility but not its squash. `main.gd` and both fixtures use it; `wind_steam.tscn` is unchanged.

- `test_wind_steam_state.gd` at 60: **37 checks, 0 failed**. The three new checks: while rewinding, the key reached |scale.x| 0.050, the steam stayed at 0.333, and the steam stayed on the key (0.000 px).
- M6: the mount temporarily copying the key's squashed scale → 1 failed (`evidence/a6/mutations/steam-m6-mount-copies-squash.log`).
- All other tests are unchanged: Effect B config 33/0; Effect A 44/0 and 136/0; `test_slice` 25/0; `check_props3d` PASS; `test_rewind_tint` 30/60/144 50/0; `test_materials` 55/0.
- D.2 strip unchanged: pixel-identical to `captures/wind_steam/r0`.
- Rewind strip r1: differs from r0 only at frame 34, as predicted.
- In game (Tharun): it tapered off smoothly on rewind and stayed anchored to the key. Keep.

**Capture note:** Movie Maker can write copies of an earlier frame while its window is not being drawn. The summary then reports fewer frames than requested. That is what spoiled the first Effect B r0 and the first rewind r0. Every strip since was captured with `--disable-vsync --always-on-top`, reported the full frame count, and was checked frame by frame against a clean trial.

## The process shader

File: godot/shaders/particles_generated.gdshader (Effect B's ParticleProcessMaterial, converted in the editor, commit 490095f).

| What | Line(s) |
|---|---|
| shader_type | 3 |
| start() | 219 |
| process() | 269 |
| initial velocity set from its min and max | 10, 11, 139 |
| gravity changes velocity | 43 (declaration), 302 (force = gravity;), and 315 (USERDATA1.xyz += force * DELTA; where velocity is actually updated) |
| colour over life sampled | 44 (declaration), 161 (sampled in process_display_param) |
| scale over life applied | 45 (declaration), 160 (sampled) and 351–353 (applied to particle transform from process() at line 336) |
| a line tied to a brief setting (name the setting and its value) | 7 (uniform float spread; declaration) and 258 (used with get_random_direction_from_spread), matching the brief setting B.3 spread = 30.0. Note that this numeric value lives on the particle material resource, not directly hardcoded inside this shader file. |

Which of my brief's settings live in this shader, and which belong to the draw step instead:
Shader vs. Draw/Node Step Allocation (B.3 Table Sort)
Lives in the Process Shader (particles_generated.gdshader):

Lifetime & Velocity Dynamics: lifetime, initial velocity (initial_linear_velocity_min/max), gravity, radial/tangential forces, and acceleration curves.

Particle Lifecycle Ramps: color_ramp and scale_curve calculations over normalized lifetime.

Spread & Randomness: spread and lifetime_randomness logic.

Lives in the Material (Draw Step / Material Property):

Texture Asset & Blend Mode: The source particle sprite texture and blend modes (e.g., MIX or ADD) are handled by the material configuration wrapping the draw pass, not the process shader math.

Lives on the GPUParticles2D Node:

Emission & Bounds: amount (particle count cap), local_coords (world vs. local space anchoring), and visibility_rect (culling bounds) are node-level operational configurations.

## A6-4. Headless price (Step 7)

`godot/tests/cost_effects.gd`, through the wrapper: `./scripts/run-test.sh cost_effects.gd 60 300`, exit 0 (log `logs/cost_effects_60fps.log`, copy in `evidence/a6/cost/`). Example 09's script was not available on this machine, so the script was written from the handout's description. Each case runs in a fresh scene: 60 warm-up frames, then 600 measured frames.

| Case | What runs | Wall time per frame, mean ± sd (median, p95) |
|---|---|---|
| empty (**control**) | a bare `Node2D` | 0.0028 ± 0.0014 ms (0.003, 0.003) |
| game_off | `main.tscn` in FIGHT, Rivet frozen, no input; steam emitters freed, no bursts | 0.0230 ± 0.0066 ms (0.021, 0.029) |
| a_peak | game_off + 4 fresh impact bursts every 15 ticks (mean 4.26 alive per frame; 8 for a frame at each refresh, while the old four free themselves) | 0.0289 ± 0.0157 ms (0.024, 0.080) |
| b_heavy | game_off but both steam emitters kept at `amount_ratio` 1.0 | 0.0223 ± 0.0022 ms (0.022, 0.024) |

**Read against the control:**
- **The wall clock works.** game_off − empty = +0.0202 ms, about 3× the larger spread, so the script can see real per-frame work and is not only measuring itself.
- **Neither effect is distinguishable from the game without it:**
  - a_peak − game_off = +0.0059 ms, inside a spread of 0.0157;
  - b_heavy − game_off = −0.0007 ms, inside a spread of 0.0066.

  This matches CHANGE-BRIEF F's prediction, "near zero … within the empty-scene control's spread". It does so by construction: the dummy renderer neither simulates nor draws GPU particles, so all that is left is node work (instancing and freeing bursts, and steam nodes that do nothing).
- **Two clocks are dead here.** `Performance.TIME_PROCESS` and `TIME_PHYSICS_PROCESS` read 0.0000 in every case, including game_off, whose logic clearly costs 0.02 ms on the wall clock. The script prints them so this is visible, and its own comparison flags them as "WITHIN the spread: these two cases read the same". They are not used for any conclusion.
- **What this does not show:** any GPU cost. The budgets in CHANGE-BRIEF F are GPU budgets (A < 0.55 ms for 4 bursts, B < 0.20 ms for both streams, against the 0.97 ms Render Viewport baseline), and are measured windowed in the Visual Profiler (Use It).

## A6-5. Use It: checklist

Checked at revision `f825d97` (plus the docs commit after it). Godot 4.7.2.stable, Forward+, Vulkan, Apple M4.

| Check | Status | Where |
|---|---|---|
| Baseline, before and after | **done**: test_slice 60 25/0; check_props3d 60 PASS; test_rewind_tint 30/60/144 50/0; test_materials 60 55/0, before (`8731c5c`) and after every A6 change | A6-2, A6-3 |
| Configuration | **done**: Effect A 136/0, Effect B 33/0; both Effect A mutations exit 1 | A6-1, A6-3 |
| State | **done**: Effect A 44/0 at 60, including two impacts inside one lifetime; Effect B 37/0 at 60 | A6-2, A6-3 |
| Frame strips (fixture) | **done**: `captures/impact_effect/r0`, `r1`; `captures/wind_steam/r0`; `captures/wind_steam_rewind/r0`, `r1` | TUNING.md |
| In play (HUMAN CHECK) | **partly**: landed jab, block, cork and pause for A; low wind and rewind for B; boundaries held | A6-2, A6-3 |
| Against the background (HUMAN CHECK) | **done**: both effects over both extremes; Effect A's shards weak over the dark stretch | A6-5a |
| Edge of screen (HUMAN CHECK) | **done**: at the arena walls (the nearest the effects get to the edge), no popping or clipping | A6-5b |
| Scene load (HUMAN CHECK) | **done**: no steam through the title and intro | A6-5b |
| Claude against you | **done**: six readings compared; disagreements on the steam's size and the shards' apparent size | A6-5c |
| Headless CPU price | **done**: both effects within the spread of game_off; empty-scene control included | A6-4 |
| GPU price (HUMAN CHECK) | **not measured**: Tharun chose to skip it (2026-11-09). The CHANGE-BRIEF F GPU budgets (A < 0.55 ms, B < 0.20 ms) are therefore unchecked, and no GPU number is claimed for either effect. The only reading is one unlabelled screenshot (Render Viewport 0.33 ms, Update GPU particles 0.02 ms, case unknown), which cannot be compared with anything. The fixture is in place for a later measurement | fixture `godot/previews/gpu_price.tscn` |
| Process shader | **done**: line references checked by Claude | "The process shader" |
| No agent session changed `godot/shaders/` | **done**: the only A6 file there, `particles_generated.gdshader`, was saved by Tharun from the editor (`490095f`) | |
| Every texture credited | **done**: `godot/effects/textures/ATTRIBUTION.md` | |

### A6-5a. HUMAN CHECK: against the background (Tharun, 2026-11-09)

Fixture captures, watched windowed at 1280×720 with `-- --loop --random`. Same real level art (`bowl.png`) and camera as the game. New switches `--dark` (impact preview) and `--light` (steam preview) move the effect to the other extreme stretch (design/a6/BRIEF-FACTS.md §4: lightest x 192–223, mean luminance 160; darkest x 256–287, mean 98).

| Effect, stretch | What I saw |
|---|---|
| A, light castle (x 209) | Shards clear, core stands out against the bright stone background. |
| A, dark stretch (x 271) | Core stands out brightly, but the charcoal shards are much fainter and harder to make out against the dark background. |
| B, dark stretch (key x 271) | Steam clearly visible as bright rising plumes against the darker backdrop. |
| B, light stretch (key x 207) | Steam slightly softer against the bright castle walls, but still easily readable from the key. |

**Measurement (Claude), Effect A at frame 15:** the median shard darkening is 105 luminance levels over the castle (background 174 under the shards), but **42 over the dark stretch** (background 102). Trial capture with the `--dark` switch. This agrees with the corrected row above. Tharun's first answer for this row said the flecks "pop cleanly"; after Claude's measurement, Tharun corrected it.

**Finding:** Effect A's dark shards lose most of their contrast over the dark stretch; there, the core carries the hit. This is a candidate for a further tuning revision (a lighter shard rim or interior on dark backgrounds), not done in A6.

### A6-5b. HUMAN CHECK: scene load and edge of screen (Tharun, 2026-11-09)

Windowed run of the game, `godot --path godot`, 1280×720; closed with no `ERROR` or `SCRIPT ERROR`.

| Check | What I saw |
|---|---|
| Scene load (Effect B) | None. Both fighters' keys remained completely still and free of steam throughout the title screen and the "ROUND 1" intro sequence until wind was actually consumed. |
| Edge: steam at the left arena wall, low wind | The steam rising at the left arena wall faded out smoothly over its lifespan without popping, clipping, or cutting off early at the boundary. |
| Edge: impact bursts near the walls | The jab impact bursts landed cleanly near the arena walls with no sudden vanishing or clipped edges. |

**Context (Claude):** the arena walls are at x 132 and 500 of the 640-px view (`main.gd` `ARENA`), so neither effect can reach the screen edge itself. The wall is the nearest test there is. The steam's `visibility_rect` is ±150 local units, ±50 px on screen around the key, against a plume that rises about 30 px. The bursts use the default ±100 rect against a spread of about 20 px. Headless, scene load gives ratio 0 for both fighters (B-R6, `test_wind_steam_state.gd`).

### A6-5c. Claude against me

Each of Claude's strip readings beside my verdict. The left two columns quote TUNING.md and this report. Claude laid out the table; the last line is mine.

| Strip / check | Claude's reading | My verdict | Agree? |
|---|---|---|---|
| Effect A r0 | The shards are faint at frame 15 (median darkening 41): a linear alpha fade leaves about ⅓ alpha | First look, before Claude read it: "a bit hard to make out" | Agree |
| Effect A r1 (ramp opaque to 0.7) | Frame 15 median darkening 106: solid flecks; **scale unchanged** (0.8–1.2) | "easier to make out … solid dark flecks"; "**they also looked bigger on screen, even though the scale is unchanged**" | **Partly:** I saw them as bigger; Claude's settings and pixel counts say only their opacity changed (the darker-pixel count rose 16 %, because faint edge pixels now pass the threshold) |
| Effect B r0 (D.2) | Not read for size before my first look. Measured afterwards at frame 40: the plume is 18 × 27 view px, **about ¼ of Bolt's 112 px height** | First look: "the entire steam rise is tall, **roughly half of Bolt's height**" | **Disagree** on size, by about 2× |
| Effect B rewind r0 | The "cut" is the key's spin squash narrowing the whole plume (frame 34) | In game: "cut out immediately upon triggering the rewind state" | Agree (same event, explained) |
| Effect B rewind r1 (SteamMount) | Differs from r0 only at frame 34, as predicted | In game: "tapered off smoothly … stayed correctly anchored" | Agree |
| Background, Effect A dark stretch | Shard darkening 42 here, against 105 on the castle | First: "flecks pop cleanly"; corrected: "charcoal shards are much fainter and harder to make out" | Disagreed at first; my answer was corrected after Claude's measurement |

**My statement on where we disagreed:** On the steam size and shard scale disagreements, I accept the objective pixel measurements—the plume is a quarter of Bolt's height, and the shard scale remained unchanged at 0.8–1.2. However, I keep my visual observation for gameplay evaluation: in active motion, the extended opacity timing makes the effects feel larger and more readable to the player on screen. That live perceptual impact is what matters most for feel and feedback.

# Assignment 7 — animation: wind_key_cycle and jab_action

*Drafted by Claude from the logs and commits named in each section. Tharun's own observations are marked "(Tharun)" and quoted as he wrote them.*

**Environment for every A7 result:** Godot 4.7.2.stable.official.ed1daf0bf; Forward+ on Vulkan 1.2.334 (MoltenVK); Apple M4; macOS 15.6. Window 1280×720, viewport 640×360; physics 60 ticks/s. Tests always through `scripts/run-test.sh` (A7 wrapper, `3c43c9a`). Checked at revision `b4046b1`.

**The two clips** (`CHANGE-BRIEF.md` §1):

| Clip | Route | Node | Authority | Loops / commits |
|---|---|---|---|---|
| `wind_key_cycle` (`godot/animations/wind_key_cycle.tres`) | Sprite2D + AnimationPlayer frame track | `Fighter/FacingPivot/BodyPivot/KeyMount/KeyBob/key_sprite` (`hframes` 8) | `KeyAnimPlayer` (`frame`) | loops (`LOOP_LINEAR`, 8 keys at 8 fps) |
| `jab_action` (`godot/animations/jab_action.tres`) | cutout rig keyed as resource text | `BodyPivot` (`position:x`, `rotation`), `KeyBob` (`position:y`) | `FighterAnimPlayer` | commits (`LOOP_NONE`, 21 frames at 60 fps, `step` 1/60) |

## A7-1. Baseline, before and after

| Suite | Before A7 (`a00d26e`, A7 wrapper) | After A7 (`b4046b1`) |
|---|---|---|
| `test_slice` 60 | 25/0 | 25/0 (two assertions updated as planned, A7-3) |
| `check_props3d` 60 | PASS | PASS |
| `test_rewind_tint` 30 / 60 / 144 | 50/0 each | 50/0 each |
| `test_materials` 60 | 55/0 | 55/0 |
| `test_impact_effect_config` 60 | 136/0 | 136/0 |
| `test_impact_effect_state` 60 | 44/0 | 44/0 |
| `test_wind_steam_config` 60 | 33/0 | 33/0 |
| `test_wind_steam_state` 60 | 37/0 | 37/0 (two assertions updated as planned, A7-3) |
| `cost_effects` 60 | exit 0 | exit 0 |

No log, before or after, contains `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource`. Logs: `evidence/a7/baseline/`, `evidence/a7/seam/after-fix-all/`.

## A7-2. Pins (Step 2): before and after

`godot/tests/test_a7_pins.gd`, written by Claude, committed before any clip (`a7e1ff7`). It drives the real game loop, with Bolt through `Input.parse_input_event`. It pins:
- one scripted run's ten transitions in order;
- the jab's 5 / 6 / 10 ticks (IDLE on e+21);
- the cutlass's 9 / 7 / 18 ticks;
- a landed jab hitting on e+5 with hitstop freezing `state_t` on e+6..e+10 (IDLE on e+26);
- a second jab press lost on e+4..e+21 and accepted on e+22;
- a hit in startup, active and recovery (JAB → HURT; KO at 5 hp);
- pause;
- rewind clicks every 15 ticks;
- EMPTY's length.

| | 60 fps | 30 fps |
|---|---|---|
| Before the change (`evidence/a7/pins/before_*.log`) | 49/0 | 49/0 |
| After the wiring (`evidence/a7/pins/after_*.log`) | 49/0, every check line and the whole 151-tick P1 log identical to before | the same |

The brief predicted no change to these pins, and none happened.

**What writing the pins found (Claude's expectations, corrected from the runs):**
- **The defender's hitstop starts a tick earlier than the attacker's.** Rivet is HURT until e+29, not e+30, because Bolt steps before Rivet (`main.gd:181-182`).
- **EMPTY lasts 97 ticks, not 96:** 96 × 1/60 accumulates to just under 1.60.
- **At `--fixed-fps 30`, parsed input reaches the game only on the first tick of a drawn frame.** A press meant for e+5, e+11 or e+21 lands on e+4, e+10 or e+20. So the pins anchor on the tick an action actually started, and the edge tests run at 60.

## A7-3. The four planned pin updates (`CHANGE-BRIEF.md` §7)

Committed on their own, with the reason, after the wiring (`b3750b0`):

| Assertion | Predicted | Observed after the wiring | Update |
|---|---|---|---|
| `test_wind_steam_state.gd:149`, the key squashed while rewinding | fails | failed | now: the key turns (`hframes` 8, `wind_key_cycle` playing, frames 0–6 seen) |
| `test_wind_steam_state.gd:159`, `key_sprite.visible` false on KO | fails | failed | now `is_visible_in_tree()` |
| `test_slice.gd:182`, walking left flips `sprite.scale.x` | fails | failed | now `FacingPivot.scale.x` |
| `test_slice.gd:187`, walking right, `sprite.scale.x > 0` | fails | **did not fail: it became vacuous** (`sprite.scale.x` is always positive now) | now `FacingPivot.scale.x` |

**Finding, left as is (Tharun's choice, 2026-11-22):** `test_wind_steam_state.gd:161`, "Bolt's key and steam still visible", reads `key_sprite.visible`, which is now always true. It passes, but its key half can no longer fail. The brief did not name it, so it was not changed.

## A7-4. Read-backs

| Test | Count | What it asserts |
|---|---|---|
| `test_wind_key_cycle_readback.gd` 60 | 26/0 | `LOOP_LINEAR`; `step` 1/8; `length` 1.0; one **value** track keying `…/key_sprite:frame` with **discrete** updates (update mode asked only of value tracks); 8 keys at k/8 s **within half a frame**; values 0–7, all `< hframes × vframes` = 8; seam: last key + 1/8 = `length`, no key at `length`, no duplicate across the wrap; no Godot 3 names in the `.tres`; both sheets 672×60 = 8 × 1 cells, the 90°/270° cells ≥ 0.15 × 84 px; `track_problems` empty; five turns played |
| `test_jab_action_readback.gd` 60 | 58/0 | `LOOP_NONE`; `step` 1/60; `length` 21/60; three value tracks, continuous, linear; keys at frames 0, 3, 5, 10, 11, 21 (every phase boundary) within half a frame, with the brief's values and transitions (revisions 1 and 2); `track_problems` empty (branching on track type); poses when played; the hold through 5–10; the linear recovery; rest after the end; facing ±1 |

Both read-backs resolve tracks on a fixture built to the brief's hierarchy; `test_a7_structure.gd` repeats `track_problems` on the **real** Bolt and Rivet (A7-6).

## A7-5. Mutations, each in its own git worktree (`../a7-mutate` at `b3750b0`)

| # | Mutation | Test, exit | Caught by |
|---|---|---|---|
| M1 | a jab track's property renamed (`BodyPivot:rotation` → `rotatoin`) | read-back **8**; structure **2** | `track_problems`: "BodyPivot has no property rotatoin", on the fixture and on the real rig |
| M2 | the cycle's `loop_mode` 1 → 0 | key read-back **2** | the loop-mode check; played headless it stopped after 8 frames |
| M3 | a frame key set to 8 (= `hframes × vframes`) | key read-back **5** | the frame-range check |
| M4 | `godot/.godot` deleted, `--import`, read-backs run | **0, 0, 0** (passed) | **did not fail, as expected for this route:** both clips are hand-written `.tres` resources, not imported, so `loop_mode` lives in the committed text and an empty cache cannot drop it. It shows the project rebuilds from an empty cache |

**What the engine itself said:**
- **M1:** nothing. The track was silently inert.
- **M3:** a plain `ERROR: Index p_frame = 8 is out of bounds`, which the wrapper does not fail on. Only the read-back caught it.

Details: `evidence/a7/mutations/README.md`.

## A7-6. State machine: structure and state test

`godot/tests/test_a7_structure.gd`: **57/0 at 60 and at 30.**
- **Structure:** every named node, its parentage and class; both players MANUAL with `root_node` at the fighter; each player holds exactly the clip the code requests, loaded from its resource; `track_problems` empty on the real rig; the key shows its skin's sheet sliced 8 × 1; no AnimationTree and no AnimatedSprite2D.
- **One authority, from the source:** every assignment to a rig node in every script, grouped by function. After setup, only `_apply_pose` writes `FacingPivot.scale` and `KeyMount.position`/`visible`; nothing in code writes `BodyPivot`, `KeyBob` or `key_sprite.frame`.
- **State, through `Input.parse_input_event`**, reading the current clip with `current_animation`:
  - `jab_action` plays only in JAB, with its position equal to `state_t` on every tick, and the pose equal to the clip's own value at `state_t` (largest gap 0.00000);
  - the clip freezes through hitstop and pause;
  - a hit in each phase snaps the rig to rest on the hit tick;
  - the key cycle follows `state_t` in REWIND, holds at full wind, and returns to frame 0 on release;
  - REWIND entered at full wind never turns the key;
  - six turns with wind held low run 0..7 in order at every wrap (B7, A7-9);
  - facing lives on `FacingPivot`; Rivet's jab goes −14 px.
- **It cannot show:** whether either motion reads, the seam by eye, registration, the backgrounds.

## A7-7. Edges (Step 6)

`godot/tests/test_a7_edges.gd`: **70/0 at 60.** It runs at 60 only, because at 30 a press cannot land on odd ticks (A7-2); it checks that each press landed where intended.

| Boundary | Jab press on (before / on / after) | Outcome | Hit landing on | Outcome |
|---|---|---|---|---|
| startup → active (5) | e+4 / e+5 / e+6 | lost; one JAB; clip −1 px, then +14, +14 | e+4 / e+5 / e+6 | JAB → HURT that tick; rig at rest, no clip, through the hitstop |
| active → recovery (11) | e+10 / e+11 / e+12 | lost; clip holds +14, then +12, then steps back | e+10 / e+11 / e+12 | the same |
| recovery → IDLE (21) | e+20 / e+21 / e+22 | lost / **lost** (`_neutral` does not run on e+21) / a new JAB starts on e+22 with the clip from 0 | e+20 / e+21 / e+22 | e+20: JAB → HURT; **e+21: JAB → IDLE, then IDLE → HURT, on the same tick** (Bolt steps before Rivet); e+22: IDLE → HURT |

Also:
- move, block and rewind inputs during startup, active and recovery are ignored;
- a pause landing on e+5, e+11 or e+21 freezes the clip with `state_t`, and the active pose still opens at `state_t` 5/60.

## A7-8. Frame strips (fixture captures) and the two revisions

Fixture `godot/previews/jab_preview.tscn`: the real Fighter at x 207 over the light stretch, scripted jab on frame 10, `--fixed-fps 60 --disable-vsync --always-on-top --quit-after 35`, run by Tharun. Each of r0, r1 and r2 is 35 frames with a per-frame log. The read frames are kept: `captures/jab_action/r0`, `r1`, `r2`, with contact sheets.

| Revision | Driven by | Change | Prediction vs result | Verdict (Tharun) |
|---|---|---|---|---|
| 1 | Claude's reading of r0: the recovery nearly still on 27–30, then the idle image snaps back on 31 | key 4 transition 0.5 → 1.0 | frames 22–30 even at 0.8 px, other read frames byte-identical: **matched** | Keep |
| 2 | **Tharun's play observation:** "the retraction pop is still noticeable—especially up close" | frame-11 pose +8 / 0.05 / −1.0 → +12 / 0.10 / −1.75 | frame-21 helmet step −23 → −7.7 window px (predicted −8): **matched**; recovery steps 3.9 px (predicted 4.3): **partly** | Keep |

Full record (first look, readings, predictions, comparisons, verdicts): `TUNING.md`, "A7 jab_action".

## A7-9. Use It: checklist

| Check | Status | Where |
|---|---|---|
| Baseline | **done**: every earlier suite at its count before and after | A7-1 |
| Pins | **done**: 49/0 before and after at 60 and 30, logs identical; the four planned updates in their own commit | A7-2, A7-3 |
| Read-back | **done**: 26/0 and 58/0 | A7-4 |
| Mutations | **done**: M1–M3 fail their tests from worktrees; M4 passes, explained | A7-5 |
| Fresh cache | **done**: M4, from an empty `godot/.godot`, all three tests pass | A7-5 |
| State machine | **done**: 57/0 at 60 and 30 | A7-6 |
| Edges | **done**: 70/0 at 60 | A7-7 |
| Frame strips (fixture) | **done**: r0, r1, r2 | A7-8 |
| The cycle seam (HUMAN CHECK) | **done** after a fix (below) | A7-9a |
| The action in play (HUMAN CHECK) | **done** | A7-9b |
| Registration (HUMAN CHECK) | **done** | A7-9c |
| Against the background (HUMAN CHECK) | **done** | A7-9d |
| Two clocks | **done**, measured | A7-9e |
| Claude against you | **done** | A7-9f |

### A7-9a. The cycle seam

**Found first by a fixture log, then fixed (Claude, fix approved by Tharun, `b4046b1`):**
- **What it showed:** the first run of `godot/previews/key_cycle_preview.tscn`, which holds REWIND with wind kept low so the key turns non-stop, logged **7 → 1 → 0** at every wrap after the first.
- **Cause:** `_sync_clips` sought the clip **backwards** across the wrap (float rounding put `state_t` at 1.99999…), and a backward seek on a discrete track shows the next key.
- **Why the suite was green:** the structure test stopped at 1.5 turns, and the read-back used `advance()`.
- **The fix:** advance forward.
- **The regression:** structure test B7, six turns, failed 3 before the fix and passes after.
- Details: `evidence/a7/seam/README.md`.

**HUMAN CHECK (Tharun), after the fix:** "Over five or more turns in preview and while holding `S` at low wind in game, the key rotation stays continuous across the wrap without a visible jump at the seam."

### A7-9b. The action in play

**HUMAN CHECK (Tharun):** "Startup, hold, and return read as distinct moments including when getting hit mid-jab cuts cleanly into the hit/reaction state rather than feeling stuck, and when close-range jabbing, rewinding, or KO transitions occur."

### A7-9c. Registration

**HUMAN CHECK (Tharun),** `key_cycle_preview -- --zoom`: "Zoomed in on the key within its spot, the pivot/anchor stays locked in place with no noticeable drift or wandering relative to its mount."

Measured (Claude, `evidence/a7/sheets/`): every cell is centred at x 41.5 or 42.0 of 84, a half-pixel difference for the odd-width cells, 0.17 view px at the key's 1/3 scale.

### A7-9d. Against the background

**HUMAN CHECK (Tharun):** "Both clips remain readable over both light and dark backgrounds, with clear enough contrast to follow the motion without losing the silhouette."

Runs: `jab_preview` at x 207 (lightest stretch, 192–223) and with `--dark` at x 271 (darkest, 256–287); `key_cycle_preview` the same.

### A7-9e. Two clocks (measured)

| Clock | Rate | Source |
|---|---|---|
| Gameplay (`state_t`, hitbox, transitions) | physics tick, 60/s | `fighter.gd` `step`, `main._physics_process` |
| Both clips | the same physics tick: `callback_mode_process` MANUAL, put at `state_t` at the end of `step` | `fighter.gd` `_sync_clips` |
| The drawn picture | about 129 fps on this display | measured |

Measured windowed by Tharun, `jab_preview -- --loop --clocks` (600 ticks, no `--fixed-fps`):

> `CLOCKS: display 129 fps, physics 60 ticks/s; drawn frames per tick { 0: 11, 1: 12, 2: 440, 3: 136, 4: 2 }; clip vs state_t on 279 JAB ticks: largest gap 0.000000 s`

- **Clip vs gameplay:** the largest disagreement is **0 s**.
- **Picture vs gameplay:** each drawn frame shows the last completed tick, so the picture trails gameplay by less than one tick (**under 1/60 s**). Most poses are drawn 2–3 times; 11 of 601 ticks were never drawn.
- Method tracks are not used.

### A7-9f. Claude against me 

| Claude's reading | Tharun in play | Agreed? |
|---|---|---|
| r0: the problem is the recovery nearly stopping on frames 27–30, then the snap to idle | revision 1 helped; the **retraction pop on frame 21**, which Claude's r0 reading did not flag, was still noticeable up close | **disagreed:** Tharun's observation found the larger problem and drove revision 2 |
| r2: helmet steps about 4.3 px per frame | (measured 3.9) | Claude's prediction partly wrong |
| r1 and r2 fixed what they targeted | Keep, Keep | agreed |

## A7-10. Predicted failures (`CHANGE-BRIEF.md` §10): outcomes

| # | Prediction | Outcome |
|---|---|---|
| 1 | four existing assertions change | three failed as predicted; `test_slice:187` became vacuous instead of failing; also found `test_wind_steam_state:161` vacuous (A7-3) |
| 2 | one-tick early clip on JAB entry | did not happen: the clip is put at `state_t` after `_enter`; position 0 on the entry tick (A7-6) |
| 3 | double authority or double facing flip | did not happen: source scan and facing checks (A7-6) |
| 4 | clip advancing during pause or hitstop | did not happen (A7-6, A7-7) |
| 5 | seam stall from a duplicated wrap frame | the clip has no duplicate (A7-4), but a **different seam fault** appeared: 7 → 1 → 0 from a backward seek, found by the preview log and fixed (A7-9a) |

## A7-11. Agent mistakes caught

- **Claude's expectations in the pins were wrong twice** (defender hitstop e+29, EMPTY 97 ticks). Corrected from the runs, with the reasons in the test.
- **The pins first hard-coded the scheduled ticks** and failed at 30 fps. They were rewritten to anchor on the actual start tick.
- **The structure test's first draft:**
  - flagged a *read* of `key_sprite.texture` as a write;
  - counted one-time `.name` setup lines as authority writes;
  - expected the key to hide on the KO tick itself, when `_apply_pose` hides it after the hitstop: 6 ticks later, as before A7.
- **The edge test expected the row before a hit on e+21 to be IDLE.** The jab ends and the hit lands on the same tick.
- **Claude's `_sync_clips` seeked backwards across the wrap:** the seam bug in A7-9a. The read-back and the 1.5-turn state test did not catch it; a fixture log did.
- **Claude's revision 2 prediction overestimated the helmet steps by about 10 %.**

## A7-12. Findings and limitations

- **The jab picture appears before the active window.** `_apply_pose` swaps in the jab image on the first JAB tick, so the arm is out 5 frames before the hitbox; the image swaps back on the IDLE tick. This was there before A7 and is outside the clip. Fixing it needs a startup image (drawing) or a code change the brief does not allow.
- **Mashing J shows the idle image for one frame between jabs** (the jab ends on tick 21; the next starts on tick 22).
- **Rivet is drawn facing right on the title and intro** until the first FIGHT tick (`reset()` does not redraw the pose). This was there before A7, checked at `840a849`.
- **In the game a single rewind reaches full wind** after at most ten clicks (2.5 turns) and the key then holds, as the brief says. So five wraps were watched in the fixture, plus repeated low-wind rewinds in the game.
- **`claude -p` was spend-limited until 2026-12-01.** Every agent prompt ran in the interactive Claude Code session; the prompts are in `prompts/a7/`.

# Assignment 9 — utility AI for Rivet

*Drafted by Claude from the logs and commits named in each section. Tharun's own observations are marked "(Tharun)" and quoted as he wrote them.*

**Environment for every A9 result:**
- **Engine:** Godot 4.7.2.stable.official.ed1daf0bf.
- **The game:** Forward+ on Vulkan 1.2.334; Apple M4; macOS 15.6.1; physics 60 ticks/s.
- **The teaching projects:** Compatibility renderer (`teach/*/project.godot`).
- **Tests:** always through `scripts/run-test.sh` (A9 wrapper, `e6c7750`), headless with `--fixed-fps`.
- **Revision:** the full rerun was at `1561260`. No code under `godot/` or `teach/` has changed since (`git diff 1561260..bf0ed05`, non-Markdown files), so those results stand for `bf0ed05`.

**The change** (`CHANGE-BRIEF.md` v1.3):
- **The brain:** Rivet's 59-line priority chain (up to `ce488bd`) became a utility AI, `godot/fighter/rivet_brain.gd` (swap `4b084b0`). It scores 7 actions in [0, 1], breaks ties within 0.02 with an RNG seeded 4242, and has a commitment flag that holds retreat or rewind until wind 90.
- **The debug view:** F2 (`debug_ai`) toggles a read-only overlay.
- **Scenarios:** four named ones (`godot/ai/scenarios.gd`).
- **Teaching:** standalone starter and solution projects with three checks.

## A9-1. Baseline, before and after

| Suite | Before A9 (`e6c7750`) | After A9 (`1561260`) |
|---|---|---|
| `test_slice` 60 | 25/0 | 25/0 |
| `check_props3d` 60 | PASS (0 failing) | PASS (0 failing) |
| `test_rewind_tint` 30 / 60 / 144 | 50/0 each | 50/0 each |
| `test_materials` 60 | 55/0 | 55/0 |
| `test_impact_effect_config` 60 | 136/0 | 136/0 |
| `test_impact_effect_state` 60 | 44/0 | 44/0 |
| `test_wind_steam_config` 60 | 33/0 | 33/0 |
| `test_wind_steam_state` 60 | 37/0 | 37/0 |
| `test_a7_pins` 60 / 30 | 49/0 each | 49/0 each |
| `test_a7_structure` 60 / 30 | 57/0 each | 57/0 each |
| `test_a7_edges` 60 | 70/0 | 70/0 |
| `test_jab_action_readback` 60 | 58/0 | 58/0 |
| `test_wind_key_cycle_readback` 60 | 26/0 | 26/0 |
| `cost_effects` 60 | exit 0, 0 setup problems | exit 0, 0 setup problems |

- **All 18 runs:** exit 0 and 0 error lines, before and after. No expectation in an earlier suite changed.
- **Logs:**
  - before: `evidence/a9/baseline/SUMMARY.txt`;
  - after the swap and after the overlay: `evidence/a9/step2/after_swap/`, `after_overlay/`;
  - after the warning fixes: `evidence/a9/step4/warnings-fix/game_runs.txt`.
- **`test_slice`'s muted/unmuted replay** is the one earlier test that runs the real brain. It stays 25/0, so the new brain replays identically from a fresh `main.tscn`.

## A9-2. The legacy pin: before and after the swap

`godot/tests/test_rivet_legacy_pin.gd`, written by Claude, was committed before the brain changed (`c7fd378`). It drives the real loop, with a spy around the brain and Bolt through `Input.parse_input_event`.

| | Result | Log |
|---|---|---|
| The old brain | 26/0 | `evidence/a9/step2/legacy_pin_run2_pass.log` |
| The new brain, pin unchanged | P1w and P2 fail as predicted; the run hangs at P5 (exit 124) | `evidence/a9/step2/legacy_pin_new_brain.log` |
| The new brain, re-pinned (`cb184e5`) | 27/0 | `evidence/a9/step2/repin_run2.log` |

**What the re-pin changed:**
- **P1w:** the rewind now starts at x ≥ 488 (12 px from the wall); the old brain waited for 496.
- **P2:** a steady block, with both jabs blocked. The old brain's block flickered on every tick of a startup, so the first jab landed.
- **P5:** a finishing jab on tick 35 that KOs a 5 hp Bolt, instead of a retreat.

**The hang:** the new brain KOs Bolt, a KO stops the brain, and `run_ticks` had no frame cap. The re-pin caps it at n + 200 frames.

## A9-3. Technique behaviour: the observable rules

`godot/tests/test_a9_utility_rules.gd`:
- **How it runs:** headless at `--fixed-fps 60`, through `main.tscn`'s real loop, with a spy around the brain and Bolt's keys through `Input.parse_input_event`. It never calls the decision function directly.
- **The old brain** gave 31 checks, 12 failed, every failure predicted before the run (`evidence/a9/step2/rules_old_brain.log`).
- **The new brain** gives **40/0** (`logs/godot_test_a9_utility_rules_60fps.log`, rerun at `1561260`).

| Rule | Checks | Key assertions (quoted from the log) |
|---|---|---|
| R1 retreat, rewind, finisher | 6/0 | "tick 36: intent.move = 1 (away from Bolt)"; "Rewind starts on the first tick that sees gap >= 170 or the wall within 12 px"; "Rewind on the first tick that sees x >= 488"; "finisher: Jab by tick 36 ... got jab 35, retreat -1"; "the jab KOs Bolt" |
| R2 block | 10/0 | "jab on tick 2: block on ticks 3..7 ... [true, true, true, true, true]"; "both jabs blocked"; "cutlass on tick 2: block held on all 9 startup ticks 3..11"; "the cutlass hit is blocked"; "facing away from Bolt's jab (tick 2): no block" |
| R3 pop across a pause | 4/0 | "no think during 90 paused frames"; "first pop on tick 89 +/- 1"; "second pop 168 +/- 1 unpaused ticks after the first, with the pause in between" |
| R4 advance, strike | 4/0 | "Advance ... on every tick before the first attack, all with gap > 64"; "combo jab, jab, cutlass"; "attacks at least 45 ticks apart (0.75 s)" |
| R5 determinism, tie-break | 5/0 | "same seed, same fight: identical intent on all 600 ticks"; with wind held at 45, "4 ties, ties_broken 4"; "same seed: the same tie choices" |
| D1 scores | 2/0 | "every think leaves scores for all 7 actions, each in [0, 1]"; "choice matches the intent it wrote on every tick (0 mismatches)" |
| B1 boundary | 1/0 | "no fighter hp/wind/position/state/facing changed during think (0 ticks did)" |
| B2 debug view | 3/0 | "the debug_ai input action exists"; "hidden by default, shown after F2"; "the fight ends identically with the overlay on" |
| S1 scenarios | 5/0 | each of the four scenarios does its first thing, and an unknown name is refused |

## A9-4. Price

`./scripts/run-test.sh cost_ai.gd 60 300`, 3 fresh processes. The method is the brief's: an empty-scene control, 60 warm-up frames, 300 timed frames, overlay off. 1 agent (`evidence/a9/cost/SUMMARY.md`).

| | |
|---|---|
| Budget (`CHANGE-BRIEF.md` §4, predicted) | under 0.10 ms per agent per frame at 60 fps |
| `think`, mean of 3 runs | **0.0054 ms** (runs 0.0054, 0.0053, 0.0055); about 18 times under budget |
| Highest single think (900) | 0.011 ms |
| The instrument (a do-nothing brain) | 0.0001 ms |
| Rerun at `1561260` | 0.0055 ms (`warnings-fix/game_runs.txt`) |
| Frame wall, game with AI minus frozen | +0.0115 to +0.0145 ms, inside the spread |

`Performance.TIME_PHYSICS_PROCESS` read 0.0000 headless in every case (`evidence/a9/cost/cost_ai_v1_run*.log`), so the final script times `think` directly.

## A9-5. Exercise checks

Each project runs its checks with `GODOT_PROJECT=teach/<project> ./scripts/run-test.sh <check>.gd 60`. Logs at `1561260` are in `evidence/a9/step4/warnings-fix/`; the first runs (Step 3, `d9aba57`) are in `evidence/a9/step3/`.

| Check | Starter | Solution |
|---|---|---|
| `test_ex1_considerations` | **FAIL**, 7 checks, 6 failed, exit 1 | **PASS**, 7/0, exit 0 |
| `test_ex2_selection` | **FAIL**, 7 checks, 5 failed, exit 1 | **PASS**, 7/0, exit 0 |
| `test_ex3_debug_boundary` | **FAIL**, 5 checks, 3 failed, exit 1 | **PASS**, 5/0, exit 0 |

- **No SCRIPT ERROR in any of the six:** every starter failure is an assertion.
- **The starter's PASS/FAIL lines are identical** at Step 3 and at `1561260`.
- **`tests/*.gd` are identical** in both projects.
- **The brief's three failure messages print word for word** on the starter, for example `FAIL EX1: expected retreat score at wind=10 (foe_hp=80) to exceed wind=90, got 0.00 vs 0.00 — clamp and normalize wind into [0.0, 1.0] in UtilityScorer.score_retreat_need().`

**Mutations:** the brief's predicted mistakes, planted in scratch copies of the solution. Each is caught by exactly one assertion, with exit 1 and no SCRIPT ERROR (`evidence/a9/step3/mutation_*.log`, replanted at `1561260` in `warnings-fix/mutation_*.log`).

| Mutation | Caught by |
|---|---|
| m1 unclamped `1 - wind/50` | EX1 range: `retreat_need=-2.00 in out_of_range` |
| m2 inverted `linear(wind)` | EX1 ordering: `got 0.20 vs 1.00` |
| m3 global `randf()` | EX2: `the same choices from the same seed (4242) ... differed` |
| m4 `Time.get_ticks_msec()` cooldown | EX2: `got pops on ticks [0]` |
| m5 overlay writes a fighter's wind | EX3: `toggling the overlay changed the fight` |

**GDScript warnings:** headless runs print no analyzer warnings, so they were checked by raising every default-on warning to an error in a scratch copy (`warnings-fix/SUMMARY.md`):
- the solution: 13 of 13 scripts clean;
- the starter: only the 10 intended stub parameters, which the stubs' comments now explain;
- the game's A9 scripts: all clean.

## A9-6. Use It: checklist

| Check | Status | Where |
|---|---|---|
| Baseline | **done**: all 18 runs at their counts, before and after | A9-1 |
| Technique behaviour | **done**: rules 40/0 at 60 fps headless; pin 26/0 before, 27/0 re-pinned | A9-2, A9-3 |
| Price | **done**: 0.0054 ms per agent per frame, budget under 0.10 | A9-4 |
| Exercise checks | **done**: starter FAIL on assertions, solution PASS, both logs | A9-5 |
| Debug visualization (HUMAN CHECK) | **done** (Tharun) | A9-6a |
| In play (HUMAN CHECK) | **done** (Tharun): all four scenarios | A9-6b |
| Fresh-clone walkthrough (HUMAN CHECK) | **done**: four breaks found, each changed and rechecked | A9-6c |
| Tryout (HUMAN CHECK) | **not done**: no learner tryout took place; stated in `teach/REPORT.md` and `teach/DEBUGGING.md` | A9-6d |
| Inspect-and-revise cycle | **done**: three, each driven by an observation | A9-6e |

### A9-6a. Debug visualization (Tharun, 2026-12-11)

- **Setup:** `godot --path godot -- --scenario=close_startup_threat` at `240e604`. He pressed Enter, then F2, then J/K in close range (`evidence/a9/human-check-overlay.md`).
- **Tharun's notes, verbatim:**
  > * Panel readability & placement: The F2 AI debug panel was readable and sat clear of the HP bars and round text.
  > * Gold choice vs. Rivet's action: When I pressed J/K in close range while Rivet faced me, the gold selection matched  Rivet entering and holding Block through the strike window.
  > * Effect of F2: Toggling F2  does not changed the fight state, timers, wind, HP, or movement.
- **Matching tests:** "B2 the fight ends identically with the overlay on", and "R2 cutlass ... block held on all 9 startup ticks".

### A9-6b. In play, every scenario (Tharun, 2026-12-11 and 12-12)

- **`close_startup_threat`:** as A9-6a.
- **The other three:** run at `b81b16f` with F2 on (`evidence/a9/human-check-scenarios.md`). Tharun's notes, verbatim:
  > `low_wind_retreat`
  > * Rivet backed away from Bolt and then rewound—holding position while winding up—until his wind recovered.
  > * The gold highlight in the `F2` overlay matched his behavior, showing `RETREAT` while backing off and `REWIND` while winding up.
  > * Toggling `F2` on and off did not alter the fight at all—position, wind, HP, and timing stayed unaffected.
  >
  > `long_range_pop`
  > * Rivet fired the pop-gun at Bolt from range and waited through a roughly `2.8 s` cooldown pause before firing again.
  > * The gold overlay selection showed `POP` when he took the shot.
  > * Toggling `F2` did not change anything in the fight.
  >
  > `low_hp_finisher`
  > * With his own wind low and Bolt's HP low, Rivet moved in with a jab to finish Bolt rather than backing away.
  > * The gold overlay choice showed `JAB` at that moment.
  > * Toggling `F2` did not change anything in the fight.
- **Bolt was moved:** asked about two of these notes, Tharun confirmed he moved Bolt in `long_range_pop` and `low_hp_finisher`. That accounts for the second pop and for Rivet stepping in. The headless tests cover the idle-Bolt case only.

### A9-6c. Fresh-clone walkthrough

Claude followed `teach/TUTORIAL.md` exactly as written from a fresh clone of `d4794c7` (`evidence/a9/step4/follow-through.md`). Claude built the solution, so this was not a naive learner.

**Worked as written:**
- the six check commands, on a cold first run with no import cache;
- the cited starter logs, which match line for line;
- a learner version written from the tutorial's text alone, which passed 7/0, 7/0, 5/0.

**Where it broke, and what changed:**

| # | Break | Change | Rechecked |
|---|---|---|---|
| F1 | The challenge's `+0.04` bonus, put in `choose_action()`, failed the Ex2 tie check (`got jab 301, cutlass 0`) | Tharun rewrote the challenge: the bonus goes in `agent.gd`'s scorer path (`26690ec`) | The learner test passes with Ex1–Ex3 still green (`follow-through/challenge_v2_check.md`) |
| F2 | No measurable target; `+0.04` left the stall at about wind 36 | The rewrite targets under 40 changes in 900 ticks | 399 changes with no bonus (FAIL), 37 with +0.08 (PASS) |
| F3 | No instructions for writing or running the challenge's test | The rewrite names the scene, `open()`, `agent.history` and the command | Followed as written |
| F4 | F6 by hand needed the editor | Tharun ran it: the scene works, but 11 Debugger warnings, overlapping labels and leftover `.uid`/`project.godot` changes | Fixed in `1561260`; everything rerun green |

### A9-6d. Tryout

None. Tharun chose the handout's fallback on 2026-12-12. `teach/REPORT.md` states it and labels every effectiveness claim as predicted.

### A9-6e. Inspect-and-revise cycles

Each is set out in `teach/REPORT.md` §4.
1. **The challenge (F1–F3):**
   - **Seen:** the walkthrough's failing Ex2 tie check.
   - **Revised:** Tharun rewrote the challenge.
   - **Rechecked:** the learner test fails at 399 and passes at 37 changes.
2. **The editor check (F4):**
   - **Seen:** Tharun's F6 run.
   - **Revised:** the warning, label and `.uid` fixes.
   - **Rechecked:** all suites rerun; warning scan clean apart from the stubs.
3. **Holding the block:**
   - **Seen:** on the old brain, Bolt's cutlass landed unblocked on tick 11 (`rules_old_brain.log:32`).
   - **Revised:** Tharun's R2 revision, "Hold the block" (`CHANGE-BRIEF.md`, A9 revisions).
   - **Rechecked:** "block held on all 9 startup ticks"; "the cutlass hit is blocked"; and Tharun's in-play note.

## A9-7. Predicted implementation failures (`CHANGE-BRIEF.md` §6): outcomes

| # | Prediction | Outcome |
|---|---|---|
| 1 | Non-deterministic tie-break | Did not happen. The first R5 run found the mixed fight never ties (`FAIL R5 ... ties_broken > 0 (got 0)`), so R5 gained a held-wind-45 tie scenario: 4 ties, same seed, same choices. |
| 2 | The brain writes hp or position | Did not happen. B1: 0 ticks changed any fighter during `think`. |
| 3 | A wall-clock cooldown across a pause | Did not happen. R3's second pop is 168 ± 1 unpaused ticks after the first, across a 90-frame pause. Planted m4 shows the teaching check catches it. |
| 4 | A missing `debug_ai` or a broken toggle | Did not happen. B2 passes 3/0, and Tharun checked F2 in play. |

## A9-8. Agent mistakes caught

- **Inner class `Logger`** clashed with a Godot 4.7 native class: `SCRIPT ERROR: Parse Error: Class "Logger" hides a native class.` Renamed `TickLog` before the pin's commit.
- **`:=` on a Dictionary value** (`still_live`) could not infer a type. Typed explicitly (`4b084b0`).
- **R5 assumed the mixed fight would tie;** it never did (0 ties). A dedicated scenario was added instead of retuning the curves.
- **The overlay test read a node after freeing its scene** (B2 `got false / true`). It now records a bool first.
- **The pin's `run_ticks` had no frame cap,** so it hung after a KO (exit 124). Capped in `cb184e5`.
- **The first cost script used `TIME_PHYSICS_PROCESS`,** which reads 0.0000 headless. Dropped.
- **Two Step 3 checks were weak on the starter:** one passed only because the overlay never showed, and one blamed the RNG when no tie had happened. Both now say "cannot test ... yet".
- **Claude's Step 3 report of "0 warnings" covered only what headless logs print.** Tharun's F6 run showed 11, which led to the warning scan and the fixes (`1561260`).
- **Document mistakes:**
  - three wrong `fighter.gd` line references in `design/a9/BRIEF-FACTS.md` (fixed in `9482d37`);
  - jab damage cited as `:39`, not `:42`;
  - a plan claim that the old brain blocks facing away;
  - wording that led to "prior to `ce488bd`" in the tutorial draft.

  All are listed in `evidence/a9/step4/real-failures.md`.

## A9-9. Findings and limitations

- **One agent:** only one exists and was measured, as the brief specifies.
- **The teaching solution dithers** in `low_wind_retreat` around wind 36 and gap 160–170: 434 action changes in 900 ticks (`evidence/a9/step4/probe_jitter.log`). The game's Rivet does not, because of its commitment flag. In the tutorial this is the challenge.
- **Exercise 1 checks range and ordering, not magnitudes,** so a consideration that is too weak but points the right way passes.
- **Headless runs draw nothing and print no GDScript analyzer warnings.** The overlay's look, F6 in the editor and the warnings needed a person at the editor.
- **The cost** was measured headless with the editor binary, not an exported build.
- **Leak messages at exit:** many game test logs end with "ObjectDB instances were leaked at exit" and "resources still in use at exit". This was already so before A9 (for example, the baseline `test_slice` log reports 30 leaked and 10 in use, and now 28 and 10). The wrapper does not count these lines, and no result depends on them.
- **`godot/audio/sfx.gd:16`** (pre-A9) names a variable `log`, which shadows a built-in. It is outside this change.
- **No tryout**, so nothing here shows whether the teaching works for a learner (A9-6d).
- **Agent prompts:** the CLAUDE.md prompt is in `prompts/a9/step1-claude-md.txt`. The rest of A9's agent work ran in the interactive Claude Code session, with each step's plan and results in `evidence/a9/`.

---

# Assignment 10 — the final project: from brief to export

*Drafted by Claude from the logs and commits named in each section. Every HUMAN CHECK below is Tharun's. They were done on 2026-12-20 in the exported app; each one quotes Tharun's notes as he gave them in chat, and Claude added only the machine evidence beside them (logs, the save file, test reruns), labelled as such.*

**Environment for every A10 result:**
- **Revision:** game source `2c48f55` (the last commit that changes `godot/`, `teach/` or `scripts/`). Later commits change documents and evidence only.
- **Engine:** Godot 4.7.2.stable.official.ed1daf0bf, headless, `--fixed-fps`, through `scripts/run-test.sh` (unchanged) and `scripts/run-all-checks.sh`.
- **Renderer:** Forward+ on Vulkan (MoltenVK), unchanged from A5 to A10. The teaching projects use Compatibility.
- **OS and machine:** macOS 15.6.1, Apple M4, 16 GB. **Date:** 2026-12-17.
- **User data:** every run uses `HOME=../scratch-home`, except the one run of `test_save_isolation.gd` that checks the real folder on purpose.

**The change** (`CHANGE-BRIEF.md`, committed first as `ba996e7`, plus revisions 1–3): the A9 utility AI audited in the finished game and given two rules; a saved best time; title and pause menus; a 3D key drop in the prop room; the F3 frame-data overlay; a macOS export. The run commits, in order: `e305253` baseline, `1c59e47` audits, `1abb64c` brief revision 1, `4461933` save, `217da20` menus, `1b1dcc7` prop room and overlay, `92c2bba` and `734b59d` export, `2c48f55` brain changes.

## A10-1. Baseline, before and after

| | Revision | Runs | Unexpected | Evidence |
|---|---|---|---|---|
| Before any A10 change | `ba996e7` | 27 | 0 | `evidence/a10/baseline/SUMMARY.txt` |
| After every A10 change | `2c48f55` | 34: the 27, plus 6 new A10 checks, plus the real-HOME isolation run | 0 | `evidence/a10/run7/SUMMARY.txt` |

*Correction:* CLAUDE.md and HANDOFF.md said "31 runs" for the baseline until this report; the summary file holds 27. Claude miscounted, and found it while writing this section.

Every count from A2 to A9 is unchanged: test_slice 25, rewind_tint 50 at 30, 60 and 144, materials 55, impact config 136 and state 44, steam config 33 and state 37, a7_pins 49 at 60 and 30, a7_structure 57 at 60 and 30, a7_edges 70, the read-backs 58 and 26, legacy_pin 27, a9_rules 40. No existing test or expected value was changed. The only `ERROR:` lines are the two known ones (CLAUDE.md): "N resources still in use at exit", and `Parameter "material" is null` from the dummy renderer after `check_props3d.gd` and `test_materials.gd`.

## A10-2. Clean clone (rehearsal on the local repository)

**Done on 2026-12-17 from a local clone, before the tag exists.** The required check, `git clone --branch a10 <GitHub URL> ../a10-check`, can only run after the tag is pushed. It is still owed, and its result goes here.

Steps (`evidence/a10/clean-clone-rehearsal/`):

```bash
git clone --no-hardlinks walker-tinknockout-tharun-m a10-rehearsal && cd a10-rehearsal && git checkout 2c48f55
godot --version                                   # 4.7.2.stable.official.ed1daf0bf
godot --headless --path godot --import            # exit 0, 2.7 s, no ERROR or WARNING lines
git status --short                                # empty
./scripts/run-all-checks.sh                       # 34 runs, unexpected results: 0
timeout 120 godot --headless --path godot --quit-after 120   # exit 0
```

| Check | Result | File |
|---|---|---|
| Import | exit 0 | `import.log` |
| `git status --short` after import | **empty**: every `.uid` and `.import` file is committed | `status-after-import.txt` |
| Every documented check | 34 runs, 0 unexpected; the same counts as A10-1 | `run-all-checks.txt` |
| Short main-scene run | exit 0; only the exit-time leak notice | `quit-after.log` |
| `git status --short` after the checks | 33 new log files, all untracked: 27 `logs/godot_*`, 3 `logs/solution_*`, 3 `logs/starter_*` | `status-after-checks.txt` |

**Against the brief's prediction (§7):** the import created nothing that shows in `git status`, as predicted. After the checks, I predicted that `teach/*/.godot/` would appear and that the 32 tracked logs would show as modified. Both were wrong. `teach/*/.gitignore` already ignores `.godot/`, and the current wrapper names its logs `<project>_<test>_<n>fps.log`. Those names differ from the 32 tracked logs (`test_*`, from the A5–A7 wrapper), so the runs add new untracked logs and leave the tracked ones alone.

## A10-3. Teaching package (A9's `teach/`)

In the rehearsal clone, and in every A10 run: `test_ex1_considerations.gd` 7/0, `test_ex2_selection.gd` 7/0 and `test_ex3_debug_boundary.gd` 5/0 pass on `teach/solution`. On `teach/starter` they fail on assertions (6, 5 and 3 failed, exit 1), with no `SCRIPT ERROR` (`ERROR lines 0`). Nothing under `teach/` changed in A10.

## A10-4. Renderer

- **Shipped on:** Forward+ (Vulkan/MoltenVK), the same as A5–A9. No renderer switch, so the A5 and A6 look checks keep their verdicts.
- **One change the export forced:** `textures/vram_compression/import_etc2_astc=true` in `godot/project.godot` (brief revision 2). Without it, `--export-release` refused a universal/arm64 build (`evidence/a10/export/export-release-v1-etc2-astc-off.log`). Re-importing changed the four Poly Haven metal-plate `.import` files, the toy box's textures (`reimport-etc2-astc.log`).
- **After that change:** every suite was rerun, including `test_materials` 55/0 and `check_props3d` PASS (`evidence/a10/run6/SUMMARY.txt`).
- **HUMAN CHECK done (Tharun, 2026-12-20), in the exported build only:** "Both toy boxes (red-banded and dark-banded) and the castle read clearly in the room." Not done: the look in the editor, and a side-by-side comparison with A5's controlled-values verdict (A5-4).

## A10-5. The game-AI element in the finished game

**Tests, in their time mode** (every one is frame-counted, so all run at fixed 60; the A7 pins and structure also at 30, as in A7):

| Test | What it reads | Result |
|---|---|---|
| `test_a9_utility_rules.gd` 60 | R1–R5 through the real loop; the overlay leaves the fight unchanged (B2) | 40/0 |
| `test_rivet_legacy_pin.gd` 60 | the A9 re-pin | 27/0 |
| `test_a10_round_rules.gd` 60 (new) | N1: a KO rematch and a menu restart both start with `retreating` false and the 0.6 s guard; R6: cornered at wind 20 and at 10, Rivet jabs the EMPTY Bolt inside the EMPTY window; R6 out of reach: unchanged | 17/0 on the A10 brain; **4 failed on the a9 brain** (`evidence/a10/run7/test_a10_round_rules_on_a9_brain_v2.log`), so it can fail |
| `cost_ai.gd` 60 | think cost | 0.0056–0.0058 ms ([PERFORMANCE.md](PERFORMANCE.md)) |

The test contract (`CHANGE-BRIEF.md` §2): these read only `intent`, `state`, `state_t`, `wind`, `hp`, positions and the telemetry `scores`, `choice`, `ties_broken`. Bolt is moved only by `Input.parse_input_event` key events.

**My audits** (`godot/audit/`, written by Claude in Run 1 before any game change; full write-up in `evidence/a10/audit/SUMMARY.md`):

1. **`restart_carryover.gd`**: a new round compared with round 1.
   - **Before (a9 brain):** a KO rematch, a restart and a menu restart all kept `retreating` true and `combo` 1. Rivet rewound at full wind on tick 0, and attacked jab@68, cutlass@113, jab@158, against a fresh launch's jab@66, jab@111, cutlass@156.
   - **After (revision 1A, `new_round()`):** all three start with `retreating` false and cooldown 0.600. They match a fresh launch tick for tick until tick 111. There the combo carry-over, which A9 specified, gives cutlass instead of jab (`restart_carryover_v6_after_fix.log`).
2. **`helpless_in_sight.gd`**: Bolt EMPTY in front of Rivet.
   - **a9 brain:** at wind 100 or 40, Rivet stands idle for 11 ticks (the opening guard), then hits on tick 40. At wind 20 he retreats and rewinds for the whole 97-tick window, but Bolt is at least 144 px away the whole time, out of reach. Cornered at the wall, 44 px apart, at wind 20 and 10: he rewinds through all 97 ticks and never hits (`helpless_in_sight_v3_a9_brain.log`).
   - **A10 brain (revision 1B, R6):** cornered at wind 20, he jabs on tick 35 and hits on tick 40. At wind 10, he rewinds to at least 12, then hits on tick 42. The out-of-reach case is unchanged, by design (`helpless_in_sight_v4_after_fix.log`).
   - **Correction:** Run 1's write-up said Rivet ignored Bolt "in front of him". In fact Bolt was out of reach. This is recorded in brief revision 3 and in the audit's SUMMARY.

**HUMAN CHECK (Tharun): play against Rivet and try to break him.** What to try:
- go EMPTY next to him at low wind and see whether he punishes it;
- go EMPTY just out of his reach (the open question in brief revision 3);
- back off to rewind and see whether he chases;
- block at the edge of jab range;
- restart from the pause menu mid-retreat;
- win once, and say whether R6 feels fair.

**HUMAN CHECK done (Tharun, 2026-12-20).** *Tharun's notes, given in chat on 2026-12-20 after playing the exported app (`build/macos/TinKnockout.zip`, final, from `2c48f55`), quoted as he wrote them.*
- "Going EMPTY up close led to Rivet punishing Bolt; backing off to rewind drew pressure, and blocking near jab range held up."
- "Punishing an EMPTY fighter up close feels fair in R6 because it rewards managing wind rather than letting a player dump stamina for free."
- Rivet also won one round: the notes describe "the Rivet win screen" with F3 reading `t975`.
- **Not tried, by decision:** going EMPTY just out of his reach. Tharun decided to keep that behaviour for A10 (brief revision 4).
- **Not stated:** whether the restart was made mid-retreat (the restart itself is in A10-7).

## A10-6. Persistence

Save rules: `CHANGE-BRIEF.md` §3, written before any save code (`ba996e7`), plus revision 1 C and D. Code: `godot/game/save_store.gd`. Every test uses a temporary path under `OS.get_temp_dir()` or the scratch HOME.

| Group in `test_save_store.gd` (42/0) | What it shows |
|---|---|
| RT, round trip (8) | first win saved as `{"best_win_s": 42.5, "version": 1}`; no `.tmp` left; a second store (a relaunch) reads it; a slower win changes nothing; a faster one replaces it; unknown keys kept |
| MI, missing (3) | no warning; the first best creates the folder; an empty path saves nothing |
| CO, corrupt (13) | 11 bad files (garbage, an array, no version, a string, fraction or zero version, a string, negative, too-big or missing best, an empty file): each loads as corrupt with a warning and no best, and the load leaves the file untouched; a corrupt reload keeps the live best; a new best moves the bad bytes to `.corrupt` |
| NV, newer (5) | version 2: read-only, warned, best not taken from it; a win is still a best for the session; **the file is byte-for-byte unchanged**; version is read first (a v3 file with invalid v1 fields reads as newer, not corrupt) and is not overwritten either |
| UW, unwritable (3) | folder cannot be created, or the rename fails: best kept in memory, warned, `.tmp` removed |
| GM, in the game (10) | under `--script` the path is empty; HUD text "No best yet" and "Fastest win: 0.12 s"; a 7-tick win is 7/60 s; equalling the stored best after a relaunch is not a new best, one tick faster is; 90 paused frames add nothing; a Rivet win and a `--scenario` win write nothing |

**Isolation from the real save, on macOS** (`test_save_isolation.gd`):
- With the real HOME (4/0): the save path is empty under `--script`, and after a Bolt win the real file `~/Library/Application Support/Godot/app_userdata/walker-tinknockout/tin_knockout_save.json` is unchanged. It was absent before and after, so this compared absence with absence. **Rerun on 2026-12-20 after Tharun's first real win** (4/0, `evidence/a10/save/test_save_isolation_real_save_2026-12-20.log`): the real file now exists (55 bytes, his 21.38 s best), the test's Bolt win set a "new best" of 0.12 s in memory, and the real file's size, md5 and mtime were unchanged; its SHA-256 `c541ed21…` was the same before and after the run.
- With the scratch HOME (5/0): also checks that `user://` is not the real folder.
- `run-all-checks.sh` lists the scratch user folder after every full run: no save file was written by any suite, in any A10 run or the rehearsal.
- **How the HOME override was verified** (Run 0, macOS 15.6.1): with `HOME="$PWD/../scratch-home"`, `OS.get_user_data_dir()` printed the scratch path, and Godot's own `logs/godot.log` moved there too.

**A real bug found by a probe** (`evidence/a10/save/json-float-roundtrip.txt`): Godot 4.7.2's JSON number parse is one unit in the last place off for 18,393 of 215,999 tick times. Equalling the best after a relaunch therefore counted as a new best. Fix: write at full precision, and treat times within 1e-6 s as equal (revision 1D). The GM relaunch check pins it.

**HUMAN CHECK done (Tharun, 2026-12-20).** *Tharun's notes, given in chat on 2026-12-20 after playing the exported app (`build/macos/TinKnockout.zip`, final, from `2c48f55`), quoted as he wrote them.*
- "K.O. showed `NEW BEST! 21.38 s` (`BOLT WINS`, `R / Enter - rematch`, `Esc - title`), and the best carried over to the title screen."
- "The saved best persisted across relaunch, and a slower subsequent win did not overwrite it."
- On relaunch Tharun sent a screenshot of the title reading "Fastest win: 21.38 s".

**Machine evidence beside it (Claude):**
- The real save holds `{"best_win_s": 21.383333333333333, "version": 1}` (1,283 ticks), written at 16:03:52 (`evidence/a10/export/real-save-after-play-2026-12-20.txt`).
- Godot's logs show two launches of the exported app: an 851-second session in which the save was written, and a 34-second relaunch. The save file's mtime and hash were the same after both. So no later win overwrote it; the logs alone cannot say when the slower win happened.
- A first-launch observation in Tharun's notes matches: "No best yet" before the first win, when no save file existed.

## A10-7. The front door (menus)

`test_menus.gd` 30/0, driven only by key events:
- focus is on Start fight when the scene starts (set in code);
- all six buttons carry their `accessibility_name`;
- Up/Down move focus; Enter starts the round and releases focus;
- Esc pauses with Resume focused, and while paused, Left does not move Bolt;
- Resume releases focus, and Left then moves Bolt from x 200 to 163.3. **Predicted failure 1 did not happen;**
- Restart round resets the fighters and the fight clock; Quit to title returns focus to Start fight;
- Esc on the KO screen goes to the title;
- Enter on Quit asks main to quit, through a test hook, so the test process does not exit.

**Inspect → revise (found by this test):** "Enter on Quit asks main to quit" failed with 0 calls while focus was on QuitButton. A `Button` fires on key release, but the A2 fallback "Enter on the title starts the round" acted on the press, so the press started a fight before the release reached Quit. The fallback now acts only when no button has focus (`evidence/a10/run3/quit-fallback-bug.md`).

**Screen reader:** not tried.

**HUMAN CHECK done (Tharun, 2026-12-20).** *Tharun's notes, given in chat on 2026-12-20 after playing the exported app (`build/macos/TinKnockout.zip`, final, from `2c48f55`), quoted as he wrote them.*
- "Focus started on Start fight, and the menu showed "No best yet" prior to the first win."
- "`Esc` paused cleanly; `Resume` and `Restart round` both worked, and arrow-key movement for Bolt remained intact after resuming."
- Esc on the K.O. screen went to the title, which showed the best (A10-6).
- **Not stated:** choosing Quit to title from the pause menu, and choosing Quit on the title. The relaunch screenshot shows the game full screen (macOS Game Mode on), not in a window.
- **Seen in that screenshot (Claude):** the "Fastest win: 21.38 s" line overlaps the bottom of the Quit button. Both films recorded this too; it is a known limitation in the README.

## A10-8. The prop room (3D interaction)

`test_prop_room.gd` 15/0. The key is a `RigidBody3D` (0.3 kg, continuous collision) dropped from 1.6 m. It comes to rest on the toy box's lid. **Clearance** between its lowest box corner and the lid's top: **−0.0014 m** on both drops (within 0.02 m). Its centre is over the lid; it has stopped (speed 0.0001, spin 0.0002); it never sank more than 0.03 m. Esc returns to the title with focus on Prop room.
- **Mutation** (`evidence/a10/run45/mutation_no_toybox_collider.log`): with the toy box's collider removed, the key falls to the floor (clearance −0.7514 m) and 3 checks fail. A plain "on the lid" check on the centre's x alone would still have passed. That is why clearance is measured.
- **HUMAN CHECK done (Tharun, 2026-12-20), exported build:** "Dropping the key with Space landed it cleanly on the toy box and settled without jittering." The prompts "SPACE drop the key again" and "ESC back to the title" were visible.

## A10-9. The F3 frame-data overlay

`test_frame_overlay.gd` 6/0. Hidden by default; F3 shows it.
- The same 360-tick fight (7 hits, Rivet moving) is **identical** with the overlay on and off. **Predicted failure 6 did not happen.**
- Read through the overlay, a whiffed jab has 5/6/10 ticks of startup/active/recovery, and a cutlass 9/7/18. Both match `fighter.gd`.
- **HUMAN CHECK done (Tharun, 2026-12-20), exported build:** "`F3` showed the bottom-left frame-data readout (`t429 wind 10`, `RIVET ko t424 wind 90` on the Bolt win screen; `t975 wind 40`, `t975 wind 55` on the Rivet win screen), which stayed legible."
- **Also noted (Tharun), about F2:** "the `RIVET AI` panel overlaps the background bowl/castle slightly, and on the K.O. frames `choice` shows `ADVANCE` (`0.50`) on Bolt's win and `IDLE` (`0.00`, `atk 0.60`) on Rivet's win." The panel keeps the last scores it computed: the brain does not think once the round has ended (`main.gd`, KO state).

## A10-10. Export

| Step | Command | Result | Evidence |
|---|---|---|---|
| Pack, no templates | `godot --headless --path godot --export-pack "macOS" ../build/pack/game.zip` (at `92c2bba`) | exit 0; 169 files, 6,669,083 bytes | `export-pack.log`, `pack-listing.txt` |
| Release, no templates | `godot --headless --path godot --export-release "macOS" ../build/macos/TinKnockout.zip` | exit 1, "No export template found" for `4.7.2.stable/macos.zip`; no app written. **As predicted** (§7) | `export-release-no-templates.log` |
| Templates | `Godot_v4.7.2-stable_export_templates.tpz` from the 4.7.2 release page; 1,281,349,702 bytes; SHA-512 `ca4d71c4…cb84079` matches `SHA512-SUMS.txt`; installed to `~/Library/Application Support/Godot/export_templates/4.7.2.stable/` (Tharun approved the download) | — | |
| Release, first try with templates | same | refused: ETC2/ASTC must be enabled for universal/arm64. **Not predicted** (revision 2) | `export-release-v1-etc2-astc-off.log` |
| Release, final, from `2c48f55` | same | exit 0. `TinKnockout.zip`, 66,655,976 bytes, SHA-256 `f60de182f51fd13a9f852b282596525abe459f19d5623afa2b8b56b29bcf9ed0` | `export-release-final.log`, `TinKnockout-final.zip.sha256` |
| The app | `file`, `codesign -dv` | `walker-tinknockout.app`, universal (x86_64 + arm64), ad-hoc signed with the hardened runtime, not notarized | `app-inspection-final.txt` (final zip `f60de182…`; `app-inspection.txt` covers the earlier `734b59d` zip) |
| Exported binary, headless | `walker-tinknockout --headless --quit-after 300` | exit 0, no script errors | `exported-headless-run-final.log` |

**Pack listing, read file by file** (predicted failure 4):
- **Nothing ships from** `tests/`, `tools/`, `previews/` or `audit/`, and no `.md` file ships.
- **Ships but does nothing in a release build:** `game/debug_capture.gd` and `game/debug_vsync.gd`. `main.gd` adds them only when `OS.is_debug_build()`.
- **Ships on purpose:** `hint_experiment/` and its shader (an A5 layer), the prop room, every A7 clip, A6 effect scene and A5 shader, the fighters' 22 poses, 6 sounds, the music, and the metal-plate textures.
- **Listing date:** the pack was made before the ETC2/ASTC change and Run 7. The final release's contents were not listed separately.

**Served how:** not served. It is a native macOS app: unzip, then open `walker-tinknockout.app`.

**HUMAN CHECK (Tharun), which decides the claimed state:**
- unzip `build/macos/TinKnockout.zip`;
- open the app (right-click → Open, because it is not notarized);
- play a full round;
- win, quit, relaunch, and confirm the best time;
- run it once from Terminal with `--print-fps` and note the FPS (pitch item 4).

**HUMAN CHECK done (Tharun, 2026-12-20):** the final zip, unzipped with `ditto` into a scratch folder, launched from Terminal with `--print-fps`; a full session, wins and a loss, then a relaunch showing the saved best (A10-5, A10-6). Because this copy was built and unzipped on this Mac, it carries no quarantine flag, so the right-click → Open path for a downloaded copy was not exercised.

**Frame rate (`--print-fps`, one reading a second, V-Sync on, Apple M4):**

| Run | Seconds | Median FPS | Share at 118–122 | Share at 139–146 | Seconds below 60 | Lowest |
|---|---|---|---|---|---|---|
| Session 1 (play, wins, loss) | 851 | 120 | 43.6 % | 47.4 % | 14 | 4 |
| Relaunch (title) | 34 | 145 | 5.9 % | 61.8 % | 1 | 45 |

- Logs: `evidence/a10/export/exported-play-print-fps-2026-12-20.log`, `exported-relaunch-print-fps-2026-12-20.log`.
- The game ran at one of two V-Sync plateaus, 120 or about 145, with one-second dips. The log does not record which display, window mode or scene each second belongs to, so the dips are not attributed to a cause here.

The claim is now **export-ready on this Mac only, played by me**: the exported build launched, played full rounds and kept its save across a relaunch. It does not show that the build runs on another Mac, an Intel Mac or a downloaded (quarantined) copy.

## A10-11. Frame budget

Both cost scripts on the final build, against their a6 and a9 numbers: [PERFORMANCE.md](PERFORMANCE.md).
- Effects: within the noise, as in A6.
- AI: 0.0057 ms against 0.0054 ms per think, inside the timer's resolution, and about 17 times under the 0.10 ms budget.
- Frame rate in the exported build: median 120 FPS over an 851-second session (A10-10).

## A10-12. Pitch ledger

Five A8 "will exist" items: delivered 1 (the macOS export; frame rate measured on the M4 on 2026-12-20, median 120 FPS, A10-10), changed 1 (the overlay delivered, the input buffer dropped), dropped 3 (the Fighter scene and training room, the cutlass/block/hurt animations, the AnimationTree comparison). Details and evidence are in the [README](README.md#pitch-ledger-a8-pitchproject-briefmd-will-exist); FRICTIONAL.md has an entry for each change and drop.

## A10-13. The whole game, and my playtest

**HUMAN CHECK (Tharun): one full session from launch to end,** in a window, with sound. Record what you see of each layer:
- **A2:** the art, the sounds and the waltz;
- **A3:** the props in the prop room;
- **A5:** the rewind tint and the toy box's material;
- **A6:** the bursts and the steam;
- **A7:** the jab and key animations;
- **A9:** Rivet's AI, with F2;
- **A10:** the menus, the best time and F3.

Record anything that looked wrong, and anything other players said, in their actual words. A scripted route is not a playtest, and nothing here replaces this one.

**HUMAN CHECK done (Tharun, 2026-12-20), in the exported app.** *Tharun's notes, given in chat on 2026-12-20 after playing the exported app (`build/macos/TinKnockout.zip`, final, from `2c48f55`), quoted as he wrote them.*
- "Art, audio/waltz slowdown at low wind, A3 props, A5 rewind tint, A6 hit bursts/steam, A7 jab/key motion, A9/A10 menus/overlays/best time, and `F3` all worked smoothly."
- **Looked wrong, or worth noting:** the F2 panel overlapping the bowl and castle (A10-9), and the best-time line overlapping the Quit button in the relaunch screenshot (A10-7).
- **Other players:** none. This is one player's session, the developer's own, not a playtest with others.

## A10-14. Inspect → revise cycles (each driven by an observation)

1. **Audit 1 → round reset.** The trace showed a rematched Rivet rewinding at full wind on tick 0 (`restart_carryover_v2.log`). Tharun chose "reset the retreat only" (revision 1A), and `new_round()` was added.
2. **Audit 2 → R6, then a correction.** The trace showed Rivet rewinding through a 97-tick EMPTY window. Tharun chose "punish if in reach" (revision 1B). Building the test showed the original case was out of reach, so a cornered case was added, and the write-up was corrected (revision 3).
3. **`test_menus` → the Enter fallback.** Enter on Quit started a fight (A10-7).
4. **A probe → equal times.** The JSON round trip broke ties after a relaunch (A10-6).
5. **The export → ETC2/ASTC.** The release export refused until the setting was on (A10-4).

Each of my own instruments was also wrong at least once, and was fixed before its result was used. Audit 1's Spy hid `pop_cd` and later `new_round()`. Audit 2 tapped a key on tick 0. `test_a10_round_rules` v1 let the a9 brain pass by jabbing after the window. Details are in `evidence/a10/audit/SUMMARY.md`.

## A10-15. Predicted failures (`CHANGE-BRIEF.md` §8): outcomes

| # | Prediction | Outcome |
|---|---|---|
| 1 | A focused button eats Bolt's arrows after Resume | **Did not happen:** Left moves Bolt 36.7 px after Resume (`test_menus` P) |
| 2 | An older suite writes a best time | **Did not happen:** no save file under the scratch HOME after any full run; the real file is unchanged (`test_save_isolation` I2) |
| 3 | A newer-version file is overwritten | **Did not happen:** the version-2 file is byte-for-byte unchanged after a best (`test_save_store` NV) |
| 4 | The pack ships tests or misses a needed file | **Partly checked:** the listing ships no tests, tools, previews or audits; whether anything needed is missing waits on playing the export |
| 5 | The key falls through or into the toy box | **Did not happen:** clearance −0.0014 m; the mutation without a collider fails 3 checks |
| 6 | The overlay changes the fight | **Did not happen:** identical 360-tick trace on and off |

Two things went wrong that §8 did not predict: the Enter fallback (A10-7) and ETC2/ASTC (A10-4).

## A10-16. Honest limitations

- **No human check of A10 is done yet:** play against Rivet, quit and relaunch, keyboard-only menus, the prop room's look, the overlay's readability, the full session, playing the export and its FPS. Until they are, every A10 claim about feel, look or the export running in play is unverified.
- **The clean clone of the pushed tag** has not been run; only the local rehearsal has (A10-2).
- **Export:** one Mac, one macOS version. No Intel Mac, no other machine, no quarantined download, no notarization.
- **The isolation test** has so far compared absence with absence on the real save path.
- **Headless runs draw nothing,** so no test here judges a colour, a texture, an overlay's readability or whether the key looks at rest.
- **Screen reader:** not tried; accessible names are set, but announcing them is unverified.
- **The A10 brain** answers only what the audits found. A low-wind Rivet still does not step in toward a defenceless Bolt just out of reach; Tharun decided on 2026-12-20 to keep that for A10 (brief revision 4).
- **Leak notices at exit** ("ObjectDB instances leaked", "resources still in use") appear in most logs, as before A10; no result depends on them.
