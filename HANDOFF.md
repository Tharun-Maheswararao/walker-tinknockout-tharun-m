# HANDOFF — A10 runs

Each run rewrites the "Latest run" section and adds one line to the log at the bottom. The next run starts by reading this file and rerunning every command listed under "Tests to rerun".

## Latest run: Run 6, the export (2026-12-17)

- **Who:** Claude (Opus 5.5), interactive desktop session. Tharun approved the template download in chat.
- **Commits:** `92c2bba` (the preset, the pack listing and the failed export without templates), then this one.
- **Files changed:** `godot/project.godot` (`import_etc2_astc=true`, brief revision 2), the four `godot/assets/textures/metal_plate/*.import` files (re-imported), `CHANGE-BRIEF.md` (revision 2), `evidence/a10/export/*`, `evidence/a10/run6/SUMMARY.txt`.
- **Templates:** `Godot_v4.7.2-stable_export_templates.tpz`, 1,281,349,702 bytes. Its SHA-512 `ca4d71c4…cb84079` matches Godot's `SHA512-SUMS.txt`. Installed to `~/Library/Application Support/Godot/export_templates/4.7.2.stable/` (1.9 GB; `version.txt` reads `4.7.2.stable`).

### Commands

```bash
mkdir -p build/macos build/pack
godot --headless --path godot --export-pack "macOS" ../build/pack/game.zip
godot --headless --path godot --export-release "macOS" ../build/macos/TinKnockout.zip
shasum -a 256 build/macos/TinKnockout.zip
./scripts/run-all-checks.sh
```

### Real results

- **Pack** (no templates needed): exit 0; 169 files, 6.2 MB. Nothing from `tests/`, `tools/`, `previews/` or `audit/`. Everything the game loads is present (`pack-listing.txt`). Shipped but inert: `game/debug_capture.gd` and `debug_vsync.gd`, which only load when `OS.is_debug_build()`, false in a release build.
- **Release without templates:** exit 1, "No export template found at the expected path …/4.7.2.stable/macos.zip"; no app written. This was predicted (`export-release-no-templates.log`).
- **Release with templates, v1:** exit 1, because the ETC2/ASTC import setting is required for universal/arm64. This was not predicted.
- **Release with templates, v2:** exit 0. `build/macos/TinKnockout.zip`, 66,655,720 bytes, SHA-256 `953b842d104937d416bc6fe9c95557c72f6ad947d57fe5cf4279d724facdc676`. It contains `walker-tinknockout.app`, a universal binary (x86_64 and arm64), ad-hoc signed with the hardened runtime, not notarized.
- **The exported binary run headless** (`--headless --quit-after 300`, scratch HOME): exit 0; no SCRIPT ERROR; only the exit-time leak notice.
- run-all-checks after the setting change: 34 runs, 0 unexpected.

### The next run may rely on

- `export_presets.cfg` has one preset, `macOS`, which excludes `tests/*`, `tools/*`, `previews/*`, `audit/*` and `*.md`. `build/` is gitignored.

### Unverified (Tharun)

- Play the exported app in a window for a full session: menus, a fight, pause, the prop room, quit, relaunch, and the best time kept. Measure its frame rate with `--print-fps`, which is pitch item 4.
- The toy boxes' look in the exported prop room after the ETC2/ASTC re-import.
- It is not known whether the app runs on another Mac, an Intel Mac, or after a download (Gatekeeper quarantine on an ad-hoc signature).

---

## Log

- Run 0 (2026-12-17): baseline, 31 runs green; CLAUDE.md updated for A10.
- Run 1 (2026-12-17): two audits; carry-over across rounds confirmed; low-wind Rivet ignores a defenceless Bolt for 97 ticks.
- Run 2 (2026-12-17): SaveStore + main/HUD hookup; save 42/0, isolation 4/0 and 5/0; JSON float round-trip bug found and fixed.
- Run 3 (2026-12-17): title + pause menus; test_menus 30/0; Enter-on-Quit bug found and fixed; audit 1 rerun through the real menu.
- Runs 4-5 (2026-12-17): prop room 3D interaction (15/0, mutation caught) and F3 frame-data overlay (6/0).
- Run 6 (2026-12-17): macOS export-ready on this Mac (zip 953b842d...); ETC2/ASTC setting needed (revision 2).
