# AGENTS.md — The Spaceless Syndicate: Echoes of Bangkok (`com.spacelesssyndicate.rpg`)

## 0. Low-Credit & Jules-First Mandate (Codex / Claude / Antigravity)
- **Local Agent (Codex / Claude Code / Antigravity)**: Act strictly as low-credit planner/verifier.
  1. **Delegate 100% of coding/JSON/tests to Google Jules** (free cloud VM) in 1 command: `python3 "/home/toncek/work projects/.agents/skills/jules-delegate/scripts/julesctl.py" batch` (or `quick-dispatch`). **Zero user approval needed** for dispatch, `watch`, `approve-plan`, `reply`, or `pull`.
  2. **Save Credits**: Never spawn local `Task`/`Explore` subagents. Never read whole files (`rg -n` + `sed -n` ≤ 60 lines max). Chain shell commands with `&&` in 1 tool call. Keep chat replies ≤ 5 terse bullets (no code dumps).
- **Remote Jules Worker (or Explicit Direct Mode)**: Implement strictly within assigned `scope`, run `flutter analyze && flutter test`, and commit per phase.
- **Parallel Non-Overlapping Scopes**:
  - **Scope A (Data/Cases)**: `assets/cases/`, `lib/data/models/`, `lib/data/repositories/`, `lib/services/`
  - **Scope B (Screens/Theme)**: `lib/ui/screens/`, `lib/ui/view_models/`, `lib/ui/theme/`
  - **Scope C (Forensic Tools)**: `lib/ui/widgets/tools/`
  - **Scope D (Tests)**: `test/`

## 1. Git Checkpointing & Safety
1. **Atomic Commits Per Phase**: After each phase, run `flutter analyze && git add -A && git commit -m "feat(phase-X): summary"`.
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
