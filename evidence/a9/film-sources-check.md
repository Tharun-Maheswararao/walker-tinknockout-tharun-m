# A9 film: sources checked for the Explain segment (Claude, 2026-12-12)

The handout says that a claim about how a commercial game uses the technique needs a talk, postmortem or interview, or must be labelled as our own reading. Claude opened every source below on 2026-12-12 and read the passage cited:
- **PDFs:** text extracted locally with macOS PDFKit.
- **GDC Vault pages:** the public overview text. The videos are behind a login and were not watched.

Quotes are kept short; each is the sentence the film's claim rests on.

## Shipped games, with a primary source

| # | Game | What the source says | Source | Opened |
|---|---|---|---|---|
| S1 | **The Sims** (Maxis/EA, 2000) | Objects carry "advertisements" of which Sim needs they satisfy. Sims not under player control pick the behaviour that "maximizes their current happiness". On PDF p. 7, each advertisement's "Motives" settings say how strongly it appeals to each need (energy, comfort, hunger and so on). | Kenneth D. Forbus (Northwestern) and Will Wright (Maxis/EA), *Some notes on programming objects in The Sims*, 2001 class notes, PDF p. 3: https://qrg.northwestern.edu/papers/Files/Programming_Objects_in_The_Sims.pdf | yes, 16 pp. |
| S2 | **Guild Wars 2: Heart of Thorns** (ArenaNet, 2015) | "The Heart of Thorns AI implementation is modeled on the Infinite Axis Utility System". NPC decisions are broken into considerations scored with response curves. | Mike Lewis, "Choosing Effective Utility-Based Considerations", *Game AI Pro 3*, ch. 13, §13.1–13.2 (CRC Press, 2017; free chapter): http://www.gameaipro.com/GameAIPro3/GameAIPro3_Chapter13_Choosing_Effective_Utility-Based_Considerations.pdf | yes, 12 pp. |

## Technique sources, not about one game

| # | What it supports | Source | Opened |
|---|---|---|---|
| T1 | Scores normalized to 0–1 and combined; response curves; picking the highest score or a weighted pick among the top ones. Also says The Sims uses hand-tuned piecewise-linear curves (e.g. hunger) and that a pure best-action pick can feel "robotic". | David "Rez" Graham, "An Introduction to Utility Theory", *Game AI Pro*, ch. 9, §9.5–9.6 (CRC Press, 2013; free chapter): http://www.gameaipro.com/GameAIPro/GameAIPro_Chapter09_An_Introduction_to_Utility_Theory.pdf | yes, 14 pp. |
| T2 | Why games use it: if/then switches give harsh behaviour, and utility theory with response curves models decisions more smoothly. | Kevin Dill and Dave Mark, "Improving AI Decision Modeling Through Utility Theory", GDC 2010 AI Summit, GDC Vault overview: https://www.gdcvault.com/play/1012410 | overview only |
| T3 | The "infinite axis" utility system, which S2 says Heart of Thorns is modelled on. | Dave Mark, part of "Architecture Tricks: Managing Behaviors in Time, Space, and Depth" (with Luke Dicken and Dino Dini), GDC 2013 AI Summit, GDC Vault overview: https://www.gdcvault.com/play/1018040/Architecture-Tricks-Managing-Behaviors | overview only |
| T4 | ArenaNet's own talk on the same work: "combines a modular, utility-based AI system and a powerful influence map engine". The overview does not name Guild Wars 2; S2 cites this talk for Heart of Thorns. | Mike Lewis (ArenaNet) and Dave Mark (Intrinsic Algorithm), "Building a Better Centaur: AI at Massive Scale", GDC 2015 AI Summit, GDC Vault overview: https://gdcvault.com/play/1021848/Building-a-Better-Centaur-AI (URL taken from S2's reference list) | overview only |

## Not used

- **Claims about any other game** (for example, shooters' weapon choice) were not checked, so the film does not make them.

## What the film can say, per source

- **S1:** "In The Sims, each object advertises which needs it satisfies, and a Sim picks the action that best raises its happiness."
- **S2:** "Guild Wars 2: Heart of Thorns built its NPC decisions on a utility system with response-curve considerations."
- **T1 and T2:** the concept and the if/then comparison, credited on screen.
- **Our own reading:** anything that compares these games with Rivet's brain is labelled "our own reading".

Tharun picks which sources the film cites; Claude adds the chosen ones to SOURCES.md.

## Tharun's choice (2026-12-12)

The film cites all six: S1, S2, T1, T2, T3 and T4. The three GDC talks are credited as "overview", because their videos were not watched.
