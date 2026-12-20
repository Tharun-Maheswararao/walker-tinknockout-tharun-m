# SUBMISSION — Assignment 10

*(Earlier submission notes are preserved at their tags: `a9`, `a7`, `a6`, `a5`, `a3`, `a2`. Assignment 8, the pitch, did not change this file.)*

*Drafted by Claude on 2026-12-17; every slot filled on 2026-12-20 from Tharun's checks, films, decisions and approvals. The tag's commit SHA goes in the Canvas copy (line 11).*

- **Assignment:** Assignment 10 - Final Project: From Brief to Export
- **Student:** Tharun Maheswararao (maheswararao.t@northeastern.edu)
- **Project name:** Tin Knockout (`walker-tinknockout-tharun-m`)
- **GitHub repository URL:** https://github.com/Tharun-Maheswararao/walker-tinknockout-tharun-m
- **Tag a10 commit SHA:** given in the Canvas copy of this note, because a commit cannot contain its own hash.
- **Game-source revision shown in both films:** `2c48f55`, confirmed: no human check changed the game, and `git diff 2c48f55 HEAD -- godot teach scripts` was empty on 2026-12-20 (to recheck against the tag). Later commits add only documents, evidence and film records; `git diff 2c48f55 a10 -- godot teach scripts` must be empty.
- **Godot version, renderer, and operating system:** Godot 4.7.2.stable.official.ed1daf0bf · Forward+ on Vulkan (MoltenVK) · macOS 15.6.1, Apple M4. The `teach/` projects use Compatibility.
- **Renderer changed for export (yes/no; if yes, from what):** no. Forward+ since A5. Export needed one texture-import setting (ETC2/ASTC), not a renderer change.
- **Game-AI or systems element (from Assignment 9, or changed and why), in one sentence:** the A9 utility AI for Rivet, unchanged in technique, now running in every real fight. After my audits it resets its retreat and opening guard every round, and it punishes a defenceless Bolt in reach (rule R6).
- **Persisted data and save rules (one line):** Bolt's fastest win in `user://tin_knockout_save.json` (`{"version": 1, "best_win_s": …}`). Version is read first; the whole file is validated before live state changes; newer or unreadable files are never overwritten; it warns and stays playable on any failure; it writes a `.tmp` then renames; the save path is empty in test mode.
- **State claimed (source-ready or export-ready) and its evidence:** export-ready on this Mac only. Release export built with the official 4.7.2 templates (`evidence/a10/export/export-release-final.log`), universal app, headless run exit 0. I played it on 2026-12-20: full rounds, best 21.38 s kept after a relaunch, median 120 FPS over an 851-second session (V-Sync on; plateaus at 120 and about 145; 14 one-second dips below 60) (TEST-REPORT.md A10-10).
- **Export target; templates installed (yes/no):** macOS (preset `macOS`); yes.
- **Export package filename and SHA-256 (if built):** `TinKnockout.zip`, `f60de182f51fd13a9f852b282596525abe459f19d5623afa2b8b56b29bcf9ed0` (66,655,976 bytes, from `2c48f55`); not in GitHub not uploaded; the package stays out of GitHub (course rule on export packages), and its SHA-256 is above.
- **Pitch ledger (delivered / changed / dropped counts):** 1 / 1 / 3.
- **License for my contributions:** MIT (`LICENSE`). `teach/` has its own licence: MIT code, CC BY 4.0 text. The generated assets keep their models' non-commercial terms.
- **Walkthrough film URL, filename, SHA-256:** https://drive.google.com/file/d/1K1lyn0HwkzYGtnBkGJ48hImQwPb9THAX/view?usp=sharing · `claude-liam-walker-tinknockout-tharun-m-a10-walkthrough.mp4`, 6:43, 3840×2160, 30 fps · SHA-256 `f5712bf9cf53229deb5d5a9afa3964ff1268f2a1613331c1d14b62f68e4d169b`
- **GDD film URL, filename, SHA-256:** https://drive.google.com/file/d/1FqwbUM1HxFLheBYfhezOkF93sgve97YZ/view?usp=sharing · `claude-liam-walker-tinknockout-tharun-m-a10-gdd.mp4`, 12:24, 3840×2160, 30 fps · SHA-256 `abb76fc417c3d3f5e68fcfd923b9683aac5e24345996e8c5b20b4f0b8a9f8698`
- **Summary of my work:** For A10 I turned Tin Knockout into a finished, exported game rather than adding new features. I made the project's decisions: macOS as the export target; Bolt's fastest win as the one value the game saves; from the unbuilt pitch items, only the F3 frame-data overlay; a small 3D prop room reached from the title menu; and keeping Forward+, so the A5 shaders and A6 particles weren't put at risk. I had Rivet's A9 AI audited before any change. From the results, I decided that every new round resets his retreat while keeping his combo, and that he punishes a defenceless Bolt only when Bolt is within reach (rule R6). Later I confirmed the brief's revisions and chose not to build a step-in behavior. Claude Code drafted the brief, which I approved, and wrote the code, tests and documents. I reviewed each run. I played the exported build myself: full rounds, my best time of 21.38 s kept after a relaunch, about 120 FPS on my M4. I also wrote my FRICTIONAL reflections and approved both films' narration. *(Drafted by Claude from SOURCES.md "Who did what (A10)"; approved by me as is on 2026-12-20.)*
- **Known limitations:**
  - The export was checked on one Mac only: not on an Intel Mac, not as a quarantined download, and not notarized.
  - Headless tests draw nothing. Feel, look and readability rest on my human checks (TEST-REPORT.md A10).
  - A low-wind Rivet does not step in toward a defenceless Bolt just out of reach; I decided to keep that behavior for A10 (brief revision 4).
  - One opponent, one round format. Two pitch items, and the input buffer, were dropped.
  - No screen reader was tried; the menu buttons carry accessible names.
  - The save holds one number.
- **Changed games since Assignment 2:** no.
