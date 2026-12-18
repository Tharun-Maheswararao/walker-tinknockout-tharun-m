# GDD-COVERAGE.md — every top-level section of GDD.md v2.0

Document: `GDD.md` at HEAD `e29ac3c`, SHA-256 `a4636abe00e0f30d5d6c74d466459af936892c84765d9cb380fb811e9a4ecb64`, 651 lines, 12 `## ` sections. Coverage means the narration explains the section, not that its title is flashed.

| `## ` section | Beats | What the narration explains | Status labels shown |
|---|---|---|---|
| Contents | — | **Excluded:** a navigation list with no design content. The film follows the same order instead. | — |
| Status at A10 | B02, B03, B04, B09, B17, B25, B31, B32 | the four labels (B02); the 35 rows counted, and that the labels are Claude's draft, unreviewed (B03); the table against the stale header and body marks (B04); rows F08–F11, F17, F26, F27, F34 where their features come up | all four |
| 1. Name of the Game | B05 | "knocked out" as a wind-up toy running down | — |
| 2. Concept | B05, B06 | the hook (every action costs wind; one spring can't K.O.: arithmetic, not measurement); pillar 1 as a causal chain to `test_slice` | Tested (F04), arithmetic marked as such |
| 3. Game Flow | B07 | the dashed flow (proposed) vs the A10 front door (built and tested); why "restart round" matters to the AI | Tested (F01, F02), Proposed (F28, F29) |
| 4. Game Elements and Assets | B08 | the A3 props as the prop room; clearance measured instead of "not inside"; the mutation | Tested (F15), Human decision pending (F16) |
| 5. Main Characters | B09, B21–B25 | the tell; two fighters built, five proposed with untuned numbers; Rivet's utility AI, the audits and R6 | Tested (F08–F10), Proposed (F32), pending (F11, F34) |
| 6. Story | B10 | entirely proposed; why it is empty in the build (even P0 includes nights 1–3 with panels) | Proposed (F28) |
| 7. Gameplay | B11, B12, B13 | 7.1 goal is covered through B13's "a risk you choose" and B05's hook; 7.2 vulnerable states; 7.3–7.4 abilities, pickups, nights (one built); 7.5 "not a loss"; 7.6 player skills as an untested hypothesis | Tested (F04, F07), Proposed (F29–F31) |
| 8. Graphics and Styling | B14 | painted tin, the rejected batch, contrast measured before generating; look checks owed | Implemented (F20), pending (F16, F18) |
| 9. Music and Sound Effects | B15 | "sound never decides game state" and its muted/unmuted test; sounds picked by signal analysis, listening pass owed | Tested (F21) |
| 10. Technical Description | B16, B17, B26–B31 | the intent seam; testing (34 runs), performance (measured headless, fps not measured), risks (fair AI, no playtesters); the save design (B26–B29); targets and the export (B30–B31). Renderer: B04 and B30. Scope priorities: B10 (P0). | Tested (F13), Implemented (F26), pending (F14, F27) |

**Sub-parts not given their own beat, and why:**
- **§7.1 Goal** — its three goals (round, story, mastery) depend on bouts, nights and medals, all proposed; B13 and B12 carry them. No separate beat, because its only built part (empty the other health bar) needs no explanation.
- **§8 colour table and character art rules 1–5** — anchor colours for five proposed arenas; rule 6 (contrast) is the one with a measurement, so B14 uses it.
- **§9 music arrangements per night** — proposed with the nights (B12).
- **§10 project layout and asset pipeline tables** — file lists; the film shows the files themselves where they matter (B19, B21, B23, B24, B27, B28).

**Pitch ledger and brief:** not GDD sections, but required by the handout. B18–B20 (the A8 ledger, GDD line 82 as the excerpt), B21–B25 (the technique, brief revisions 1A, 1B, 3), B26–B29 (brief §3 and revision 1C/1D), B30–B31 (brief §5, revision 2).
