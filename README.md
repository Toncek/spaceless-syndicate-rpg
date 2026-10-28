# The Spaceless Syndicate: Echoes of Bangkok

**A 2D Point-and-Click / Node-Based Linguistic Detective RPG** teaching English speakers real Thai script, phonetics, and spaceless syntax through forensic investigation in cyber-noir Bangkok.

---

## Core Game Concept
*The Spaceless Syndicate* merges two deep ludic language-learning architectures:

1. **The Spaceless Chronicles (Active Decipherment & SRS Decay):**
   - All Thai text in the game world is written authentically **without spaces between words** (spaces mark the end of clauses).
   - **Syntactic Laser Cutter:** Players slice continuous Thai strings into valid word tokens (`Subject` + `Verb` + `Object` + `Time Particle`) while avoiding cuts inside multi-part spatial vowel frames (`เ-`, `แ-`, `โ-`, `ใ-`, `ไ-`).
   - **SRS Decay Casebook (No External Notebook Syndrome):** The game never shows automatic hover translations in dialogues. Correct recall without opening the Casebook strengthens word ink; peeking in the Casebook during an interrogation resets the SRS interval and triggers a timed **Street Interception** encounter.

2. **The Interpreters' Syndicate (Asymmetric 3-Specialist Party):**
   - **Street Fixer (*Bribery & Leverage*):** Uses the **Font Inspector Loupe** (*Papers, Please* style) to compare headless modern corporate/neon fonts against traditional looped *Anubaan* script (`บ` vs `ป`, `ด` vs `ค`, `ข` vs `ช`) and decodes **LINE** chats and forged bank slips.
   - **Phonetic Analyst (*Empathetic Lie Detection*):** Uses the **Acoustic Oscilloscope & Kham Phuan Decoder** to analyze *Traiyang* consonant classes, live (*Kham Pen*) vs. dead (*Kham Taai*) syllables, tone contours, minimal pairs (`ปืน` gun vs `ปูน` cement), and syllable-inversion slang (*Kham Phuan*: `นาช้ำ` -> `น้ำชา`).
   - **Cryptographer & Historian (*Professionalism*):** Uses the **Syllable X-Ray & Vowel Compass Forge** (*Jaek Look Sakot Kham*) to inspect 4-zone spatial vowel frames, Pali/Sanskrit loanwords, and silent *Karant* (`์`) markers.

---

## 4 Bangkok Districts = 4 OBEC Cognitive Load Stages
| Act / District | OBEC Pedagogical Stage | Linguistic Focus |
| :--- | :--- | :--- |
| **Act 1: Night Food Market** | Stage 1: Core Anchors | 9 Mid-Class Consonants (`ก จ ด ต ฎ ฏ บ ป อ`), long open vowels, core food/market nouns. |
| **Act 2: Neon Transit Hub** | Stage 2: Acoustic & Visual Contrast | High-Class (11) & Low-Class (24) consonants, *Traiyang* color badges, lookalike neon font forgeries (`บ/ป`, `ด/ค`). |
| **Act 3: Broadcast Tower** | Stage 3: Spatial & Tonal Synthesis | 4-zone Vowel Compass, Live (*Kham Pen*) vs. Dead (*Kham Taai*) syllables, 4 tone marks (`-่ -้ -๊ -๋`), *Kham Phuan* radio codes. |
| **Act 4: Wat Molilok Sanctuary** | Stage 4: Contextual Fluency | Long spaceless clauses, Pali/Sanskrit loanwords, irregular finals, silent *Karant* (`์`). |

---

## AI-First Development via Google Jules Agents
This repository is architected specifically for **autonomous development via Google Jules agents**.
- Read **`AGENTS.md`** before making any changes.
- Lead orchestrators MUST decompose features into small, isolated, non-overlapping file scopes and **delegate maximum implementation work to Jules subagents**.

## Quick Commands
- Fetch dependencies: `flutter pub get`
- Static analysis: `flutter analyze`
- Run tests: `flutter test`
- Run Python case generators: `PYTHONPATH=. python3 -m pytest`
