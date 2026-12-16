# The Spaceless Syndicate: Echoes of Bangkok

[![CI Tests & Static Analysis](https://github.com/Toncek/spaceless-syndicate-rpg/actions/workflows/ci.yml/badge.svg)](https://github.com/Toncek/spaceless-syndicate-rpg/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-Dart%203.11%2B-02569B?logo=flutter)](https://flutter.dev)

**A 2D Point-and-Click / Node-Based Linguistic Detective RPG** teaching English speakers real Thai script, phonetics, and spaceless syntax through forensic investigation in cyber-noir Bangkok.

> **Try the Live Interactive Demo:** Play the standalone **Syntactic Laser-Cutter** mini-game online at **[toncek.github.io/anton_skapik_cv/apps/](https://toncek.github.io/anton_skapik_cv/apps/)**.

---

## Engineering & Architecture Highlights
- **Custom Canvas UI (`CustomPainter`):** Bespoke cyber-noir forensic instruments including an acoustic tone-contour oscilloscope (`_ToneContourPainter`), wiretap spectrogram (`SpectrogramPainter`), and interactive audio line scrubber (`_ScrubberPainter`).
- **Deterministic Story & SRS State Machine:** Riverpod-backed `StoryEngine`, `SrsCasebookService`, and `StoryProgressRepository` drive branching chapter state, save migration, and spaced-repetition word decay without non-deterministic side effects.
- **Schema & Content Validation:** Strict `StorySchemaV2` models and `CaseContentValidator` verify case JSON assets across all 4 acts for structural integrity, token alignment, and linguistic metadata.
- **Automated Verification Suite:** 46 Dart test files (`flutter test`) covering story progression, act arcs, SRS decay, schema validation, services, and custom UI widgets.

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

## Verification & Local Setup
Ensure you have the Flutter SDK (Dart 3.11+) installed, then run:
- Fetch dependencies: `flutter pub get`
- Run static analysis: `flutter analyze`
- Run the automated test suite: `flutter test`

## Contributing & Security
- Contributions are welcome via pull requests targeting `main`. Please ensure `flutter analyze` reports zero issues and `flutter test` passes before opening a PR.
- Security issues should be reported privately as described in [SECURITY.md](SECURITY.md).
- Released under the [MIT License](LICENSE).
