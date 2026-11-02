# AGENTS.md — Jules-First Multi-Agent Architecture & Engineering Rules

## 1. Project Identity
- **Name**: The Spaceless Syndicate: Echoes of Bangkok (`com.spacelesssyndicate.rpg`)
- **Target Language**: English UI (`en`) teaching real Thai script, phonetics (`enph`), and syntax (`th`).
- **Genre**: 2D Point-and-Click / Node-Based Linguistic Detective RPG (inspired by *Chants of Sennaar*, *Pentiment*, and *Papers, Please*).

---

## 2. CORE MANDATE: JULES-FIRST DELEGATION PHILOSOPHY (ZERO-APPROVAL PARALLEL MODE)
This repository uses **Google Jules autonomous coding agents** for all implementation work to conserve local assistant tokens:

1. **Role Separation (Local Orchestrator vs. Remote Jules Worker):**
   - **If you are the Local Assistant / Orchestrator (Antigravity):** You are strictly the planner, orchestrator, and verifier. **NEVER** write or edit application/test source files locally. Immediately decompose requests into parallel non-overlapping tasks and dispatch them to Google Jules via `python3 "/home/toncek/work projects/.agents/skills/jules-delegate/scripts/julesctl.py" batch` (or `quick-dispatch`). **You do NOT need any user approval to dispatch tasks or communicate with Jules** (`watch`, `approve-plan`, `reply`, `pull`).
   - **If you are the Remote Google Jules Worker (running in the cloud VM):** You are the designated implementation agent executing a bounded task. Implement the requested code/JSON/tests directly within your assigned `scope`, run `flutter analyze && flutter test`, and commit your work.
2. **Strict Non-Overlapping File Scopes for Parallel Jules Tasks:**
   - Because Jules agents run in isolated cloud sandboxes scoped to branches/PRs, two parallel Jules sessions must **NEVER** modify the same file concurrently.
   - Partition tasks cleanly across boundaries:
     - **Jules Subagent A (Data & Case JSONs):** `assets/cases/`, `lib/data/models/`, `lib/data/repositories/`, `lib/services/`
     - **Jules Subagent B (Node Map & Viewport UI):** `lib/ui/screens/`, `lib/ui/view_models/`, `lib/ui/theme/`
     - **Jules Subagent C (Forensic Linguistic Tools):** `lib/ui/widgets/tools/`
     - **Jules Subagent D (Tests & QA):** `test/`
3. **100% Data-Driven JSON Architecture:**
   - Keep UI widgets strictly separated from story/linguistic content. All scenes, hotspots, continuous Thai sentences, and syllable breakdowns MUST live in `assets/cases/*.json` so content and UI can be delegated to separate Jules tasks without merge conflicts.

---

## 3. CRITICAL: GIT CHECKPOINTING & ANTI-DATA-LOSS PROTOCOL
Every Jules agent and subagent MUST obey these safety guardrails without exception:

1. **Mandatory Atomic Git Commits After Every Phase / Step:**
   - Whenever a task contains multiple steps or phases (`Phase 1`, `Phase 2`, `Phase 3`), you **MUST** run `flutter analyze` and commit your changes immediately after each phase before starting the next phase:
     - `flutter analyze`
     - `git add -A`
     - `git commit -m "feat(phase-X): concise summary of completed work"`
   - Never accumulate changes across multiple phases without committing.
2. **Strictly Forbidden Destructive Git Commands:**
   - **NEVER** run `git reset --hard`, `git stash`, `git checkout -- .`, `git restore .`, or `git clean -fd` to recover from a lint or compiler error. Doing so wipes out work from earlier phases!
   - Fix compiler and import errors surgically in place.
3. **Zero Temporary `patch_*.dart` Scripts:**
   - Edit files directly. Never commit temporary `patch_*.dart` scripts to the repository root or `tools/`. If a helper script is used momentarily, delete it (`rm -f patch_*.dart`) before running `flutter analyze`.
4. **Python Environment Rule (When Running Case Generators):**
   - Always invoke pytest via `PYTHONPATH=. python3 -m pytest` (never bare `pytest`) and verify `pythainlp` is active via `python3 -c "import pythainlp; print(pythainlp.__version__)"`.

---

## 4. LINGUISTIC & GAMEPLAY ENGINE RULES

1. **Spaceless Thai & Syntactic Laser Cutter (`SyntacticLaserCutterWidget`):**
   - Dialogue strings (`rawContinuousThai`) have no spaces between words.
   - Players place laser cuts between tokens (`Subject` + `Verb` + `Object` + `Time Particle`).
   - Cutting inside a bound spatial vowel frame (e.g., separating prefix vowels `เ-`, `แ-`, `โ-`, `ใ-`, `ไ-` from their consonant core) triggers a **Vowel Frame Rupture** alert explaining the 4-zone compass rule.
2. **SRS Decay Casebook (`SrsCasebookService` — Anti-External-Notebook Syndrome):**
   - Never display automatic hover translation tooltips over Thai words in active dialogues.
   - Correct usage without opening the Casebook increases word ink opacity (`0.2` -> `1.0`) and extends the SRS interval.
   - Opening the Casebook to peek at a word during an interrogation resets its SRS interval and queues a timed **Street Interception** node on the city map.
3. **3 Asymmetric Specialists & Forensic Tools:**
   - **`STREET_FIXER`**: Unlocks `FontInspectorLoupeWidget` (comparing headless modern neon/corporate fonts with traditional looped *Anubaan* script for lookalike groups: `['บ', 'ป', 'ษ']`, `['ด', 'ค', 'ต']`, `['ข', 'ช', 'ซ']`, `['พ', 'ฟ', 'ผ', 'ฝ']`) & LINE chat inspection.
   - **`PHONETIC_ANALYST`**: Unlocks `KhamPhuanOscilloscopeWidget` (swapping floating vowel/final/tone mantles on *Traiyang*-colored initial consonant cores, e.g., `นาช้ำ` -> `น้ำชา`, plus Live *Kham Pen* vs. Dead *Kham Taai* syllable detection).
   - **`CRYPTOGRAPHER`**: Unlocks `SyllableXrayCompassWidget` (rendering `rawSyllable` in valid Thai Unicode order—never concatenating broken strings like `มไ`—and highlighting Initial Consonant [Blue], Vowel Pattern [Orange], Final Consonant [Green], and Tone/Silent Karant `์` [Purple]).
4. **Persistent Traiyang Class Color Coding:**
   - **Mid Class (*Akson Klaang*)**: Emerald Green (`Color(0xFF2E8B57)`)
   - **High Class (*Akson Suung*)**: Cerulean Blue (`Color(0xFF0288D1)`)
   - **Low Class (*Akson Tam*)**: Warm Amber (`Color(0xFFF57C00)`)
5. **UI, Ergonomics & Typography:**
   - Render all Thai script with `GoogleFonts.sarabun(height: 1.8)` to prevent upper vowels and tone marks from clipping.
   - Use Point-and-Click Node Graph navigation (`HitTestBehavior.opaque` hotspots, no nested `Scrollable` vs. `GestureDetector` arena conflicts).
   - Use dark-mode cyber-noir theme tokens (`context.themeBackground`, `context.themeSurface`); never hardcode raw `Colors.white` backgrounds.
