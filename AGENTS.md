# AGENTS.md — The Spaceless Syndicate: Echoes of Bangkok (`com.spacelesssyndicate.rpg`)

## Shared operating rules: Antigravity + Codex

`AGENTS.md` is the shared source of truth. Use Antigravity (`agy`) with the signed-in Google AI Pro account and Codex (`codex`) with the signed-in ChatGPT Plus account. Actively use both subscriptions for suitable work; neither is a permanent emergency-only fallback. Use official subscription authentication, never API keys, gateways, unofficial OAuth bridges, or paid API billing for normal work.

### Task ownership and provider allocation
- Select one owner per task. Antigravity/Gemini is preferred for broad analysis, specifications, architecture, feature decomposition, cross-cutting design, and complex reasoning. For Unity, prefer it for gameplay/system design, Burst/Jobs architecture, visual direction, and large feature planning.
- Codex is preferred for focused implementation, C#/Kotlin edits, refactoring, Editor/build tooling, tests, compile/debug loops, review, and verification. Codex can own complete features when appropriate. These are defaults, not strict restrictions or quality rankings.
- Use the other agent for independent review only when the task warrants spending the second plan's allowance. Do not start extra agents by default.

### Model preferences and quota
- User preferences, only when available in the current account selector: Antigravity Gemini 4 Argon (High) for complex work; Gemini 3.8 Flash for routine tasks. Codex GPT-6.1 Sol at medium/high reasoning for serious implementation/review; GPT-6 Luna for routine high-volume work; GPT-6 Astra sparingly for unusually hard work only if visible and available in Plus.
- Model names and access change. Check the live selector and account availability; never hard-code model IDs into scripts or assume access.
- Before long Antigravity jobs, check `/usage` (or `/quota` if supported) for both the five-hour refresh window and separate weekly limit. Keep AI Credit Overages at **Never**, and CLI `useG1Credits` false, unless the user explicitly authorizes spending.
- For Codex, check `/status` and the ChatGPT Codex usage dashboard for the model-dependent allowance and reset times; weekly limits may apply. Do not assume the same five-hour schedule as Antigravity.
- When a plan is low, give the next suitable new task to the other agent. Do not treat provider quota percentages as equivalent. Never restart a task on the other provider while the first may have modified files.

### Handoffs, safety, and verification
- Check `git status` before work and preserve unrelated user changes. Before switching agents, update `TASK_HANDOFF.md` or a structured task note with objective, source documents, decisions, modified files, current diff/state, tests/results, and remaining work.
- Never let two agents modify the same working tree concurrently. Independent parallel work requires separate Git worktrees and deliberate review/merge.
- Keep normal sandbox and approval protections. Do not default to unrestricted/yolo/bypass permissions. Always commit (staging only task-related files while preserving unrelated user changes) and push to the active remote branch when you finish work, after required verification passes (unless the user explicitly asks to keep changes uncommitted or a repository has no configured remote).
- Preserve project architecture, domain constraints, documentation hierarchy, build/test commands, and deprecated-design warnings. Run appropriate project checks and report exactly what ran and what did not. Do not run app builds for documentation-only changes without a project-specific reason.
- Read targeted sections and use `rg` for discovery. Keep responses concise; do not dump code or diffs unless requested.

## 1. Git Checkpointing & Safety
1. **Phase Verification**: Run `flutter analyze` after each implementation phase. Always commit (staging only task-related files while preserving unrelated user changes) and push to the active remote branch when you finish work, after required verification passes (unless the user explicitly asks to keep changes uncommitted or a repository has no configured remote).
2. **Forbidden Git Commands**: NEVER run `git reset --hard`, `git stash`, `git checkout -- .`, `git restore .`, or `git clean -fd`. Fix errors surgically in place.
3. **No Temp Scripts**: Edit files directly; delete any `patch_*.dart` before `flutter analyze`.
4. **Python Env**: Always run `PYTHONPATH=. python3 -m pytest` (verify `pythainlp` via `python3 -c "import pythainlp"`).

## 2. Core Linguistic & UI Rules
1. **100% Data-Driven JSON**: All scenes, hotspots, continuous Thai (`rawContinuousThai`), and syllable breakdowns live in `assets/cases/*.json`.
2. **Syntactic Laser Cutter (`SyntacticLaserCutterWidget`)**: Players cut spaceless Thai into `Subject` + `Verb` + `Object` + `Time Particle`. Cutting inside bound vowel frames (`เ-`, `แ-`, `โ-`, `ใ-`, `ไ-`) triggers a **Vowel Frame Rupture** alert.
3. **SRS Decay Casebook (`SrsCasebookService`)**: No hover translation tooltips in active dialogues. Correct use raises ink opacity (`0.2` -> `1.0`); peeking resets interval and queues a **Street Interception** node.
4. **Asymmetric Specialists**:
   - `STREET_FIXER`: `FontInspectorLoupeWidget` (headless neon vs. looped *Anubaan* for `['บ','ป','ษ']`, `['ด','ค','ต']`, `['ข','ช','ซ']`, `['พ','ฟ','ผ','ฝ']`) & LINE chat inspection.
   - `PHONETIC_ANALYST`: `KhamPhuanOscilloscopeWidget` (swapping vowel/final/tone mantles on *Traiyang*-colored cores, e.g., `นาช้ำ` -> `น้ำชา`, + *Kham Pen* / *Kham Taai* detection).
   - `CRYPTOGRAPHER`: `SyllableXrayCompassWidget` (valid Thai Unicode order—never broken `มไ`—highlighting Initial [Blue], Vowel [Orange], Final [Green], Tone/Karant `์` [Purple]).
5. **Traiyang Colors & UI**: Mid=`Color(0xFF2E8B57)`, High=`Color(0xFF0288D1)`, Low=`Color(0xFFF57C00)`. Use `GoogleFonts.sarabun(height: 1.8)`, `HitTestBehavior.opaque` hotspots, and dark cyber-noir tokens (`context.themeBackground`, `context.themeSurface`; never `Colors.white`).

## File scope boundaries
- Use these boundaries when planning independent work in separate worktrees:
  - **Scope A (Data/Cases)**: `assets/cases/`, `lib/data/models/`, `lib/data/repositories/`, `lib/services/`
  - **Scope B (Screens/Theme)**: `lib/ui/screens/`, `lib/ui/view_models/`, `lib/ui/theme/`
  - **Scope C (Forensic Tools)**: `lib/ui/widgets/tools/`
  - **Scope D (Tests)**: `test/`

## Additional project guidance consolidated from editor rules

## 1. Project Identity
- **Name**: The Spaceless Syndicate: Echoes of Bangkok (`com.spacelesssyndicate.rpg`)
- **Target Language**: English UI (`en`) teaching real Thai script, phonetics (`enph`), and syntax (`th`).
- **Genre**: 2D Point-and-Click / Node-Based Linguistic Detective RPG (inspired by *Chants of Sennaar*, *Pentiment*, and *Papers, Please*).

---

## Additional safety and verification rules
- Verify each phase with `flutter analyze`. Always commit (staging only task-related files while preserving unrelated user changes) and push to the active remote branch when you finish work, after required verification passes (unless the user explicitly asks to keep changes uncommitted or a repository has no configured remote).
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

## Verification commands
- Run `flutter analyze` and `flutter test` for relevant implementation work.

## Local Image Generation (`vega64_generate_image` / `vega64-img`)
- Generate 2D cyber-noir Bangkok case backdrops, character portraits, and forensic item sprites locally via the `vega64_generate_image` MCP tool or `~/.local/bin/vega64-img` (SDXL Lightning 4-step with `--vae-tiling`; auto-pauses/restarts `vega64-llm.service`).
- Keep prompts aligned with the dark cyber-noir Bangkok palette (matching `context.themeBackground` / `context.themeSurface`, never stark white backgrounds), register new files in `assets/` + `pubspec.yaml`, and verify `flutter_gen` / `flutter analyze` asset checks.
