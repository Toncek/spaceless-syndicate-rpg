# Gemini Execution Backlog

**Purpose:** Ready-to-paste prompts for Gemini / Antigravity to upgrade the game in small, ordered steps.  
**Primary source of truth:** `AGENTS.md`, `docs/GAME_MASTER_SPEC.md`, `docs/story/STORY_BIBLE.md`, and `docs/IMPLEMENTATION_PLAN.md`.

## How to use this backlog

- Run one task at a time in the existing repository workspace.
- Start each task by reading `AGENTS.md` and the relevant design documents.
- Do not ask Gemini to “finish the whole backlog” in one run.
- Do not let Gemini and Codex edit the same working tree concurrently.
- Keep the task scope narrow. Stop when its acceptance criteria are met and report results.
- Update the status table and task handoff before moving to the next task.
- Suggested statuses: `NOT STARTED`, `IN PROGRESS`, `BLOCKED`, `DONE`.

## Status board

| ID | Task | Phase | Suggested owner | Status |
|---|---|---:|---|---|
| G00 | Canon and content audit | 0 | Gemini | NOT STARTED |
| G01 | Active content inventory and validation design | 1 | Gemini | NOT STARTED |
| G02 | Story-state and save-migration design | 2 | Gemini | NOT STARTED |
| G03 | Implement story-state models and migration | 2 | Gemini; Codex review | NOT STARTED |
| G04 | Design and implement content schema v2 adapter | 3 | Gemini | NOT STARTED |
| G05 | Implement deterministic story engine | 4 | Gemini; Codex tests/review | NOT STARTED |
| G06 | Build reusable dialogue and choice UI | 5 | Gemini; Codex verification | NOT STARTED |
| G07 | Deliver Act I Chapter 1 vertical slice | 6 | Gemini | NOT STARTED |
| G08 | Upgrade Act I Chapters 2–5 | 7 | Gemini | NOT STARTED |
| G09 | Upgrade Act II Chapters 6–10 | 8 | Gemini | NOT STARTED |
| G10 | Upgrade Act III Chapters 11–15 | 8 | Gemini | NOT STARTED |
| G11 | Upgrade Act IV and ending variations | 9 | Gemini | NOT STARTED |
| G12 | Thai-learning/content QA and release audit | 10 | Gemini; human Thai reviewer | NOT STARTED |

---

## G00 — Canon and content audit

**Phase:** 0 · Documentation only · Do not edit application code.

### Prompt

```text
You are the narrative and repository architect for The Spaceless Syndicate: Echoes of Bangkok.

First read:
- AGENTS.md
- docs/GAME_MASTER_SPEC.md
- docs/story/STORY_BIBLE.md
- docs/IMPLEMENTATION_PLAN.md

Inspect the actual repository data, not only the documents. Compare all eight JSON files in assets/cases/, including the four active files loaded by CaseRepository and the four *_full_chapters.json alternatives. Inspect the relevant model/parser and specialist profile/prologue code where needed.

Your task is to create docs/story/CANON_DECISIONS.md and a concise updated continuity matrix for all twenty chapters.

You must resolve or explicitly present options for:
1. Captain Siwakorn's death: timeline, cause, place, what the player knows at each stage.
2. The Vanishing Rice Ledger: what it physically is, where it appears, and why the title is accurate (or propose a renamed campaign title).
3. The Golden Bull: codename, company, person, or faction.
4. The 2549 murder/assassination chain and the relation between Banyin, the Kraiwat network, Captain Siwakorn, MP Kobkul, and Uncle Nuam.
5. Vorakarn's exact role and relationship to the Kraiwat family.
6. Chalong's role in the broadcast confession.
7. Judge Panida's role and the hostage's relation to the case.
8. The LINE messages: authors, timestamps, source provenance, and story meaning.
9. Specialist naming conflict: specialist_profile.dart uses Chai / Noi / Dr. Vanya but fallback prologue uses Dao / Krit / Korn.
10. Potential resemblance to real people/institutions and legal references, including Article 157. Recommend fictionalization or review where needed.

For each decision, provide: current conflicting evidence, recommended canon, alternatives, and downstream files/content affected. Mark assumptions as assumptions. Do not invent Thai linguistic facts. Do not write polished chapter dialogue yet.

Do not modify Dart code or case JSON. You may add only docs/story/CANON_DECISIONS.md and, if needed, a small update to STORY_BIBLE.md after clearly listing the changes. Do not delete duplicate files.

Acceptance criteria:
- All twenty chapters appear in a continuity matrix.
- No unresolved contradiction is hidden.
- Specialist identity is consistent or explicitly blocked pending user decision.
- All four active-vs-alternative JSON comparisons are summarized.
- End with a short list of the next exact implementation decisions.
```

### Completion report required

- Files created/modified.
- Canon decisions made and open decisions remaining.
- The canonical case JSON filename for each act, with evidence.
- No code or case JSON changes confirmed.

---

## G01 — Active content inventory and validation design

**Phase:** 1 · Content/tooling scope.

### Prompt

```text
Read AGENTS.md and all project design documents first. Read docs/story/CANON_DECISIONS.md from G00.

Audit the four JSON files currently loaded by CaseRepository. Produce a machine-checkable content inventory and a validator plan. Prefer a Dart test/tool consistent with this Flutter repository; do not add a new dependency without justification.

The validator must check:
- Unique case, scene, hotspot, token, choice, and evidence IDs within their defined scopes.
- Every connected scene/chapter edge resolves.
- Every background asset exists and every required image/audio asset path is valid.
- Required fields for each hotspot type.
- Specialist/type names are valid.
- Hotspot positions are normalized and in range.
- validCutIndices and forbiddenVowelFrameCuts are in range for the actual Unicode string representation.
- Token order/concatenation matches the intended Thai source string where the data contract says it should.
- Required EN/SK fields and learning metadata completeness.
- No duplicate/obsolete file is silently treated as active.

Important: do not claim that structural validation proves Thai correctness. Separate `machine_valid` from `needs_thai_review`.

First provide a proposed file plan and identify any risk to existing tests. Then implement only the approved validator and tests. Do not rewrite story content or normalize every case file yet.

Acceptance:
- Validator output is deterministic and actionable.
- Existing case repository tests still pass.
- Missing metadata is reported, not filled with fabricated transliteration or syllable analyses.
- Documentation explains how to run the validator.
```

---

## G02 — Story-state and save-migration design

**Phase:** 2 · Design only first.

### Prompt

```text
Read AGENTS.md, GAME_MASTER_SPEC.md, STORY_BIBLE.md, IMPLEMENTATION_PLAN.md, and CANON_DECISIONS.md.

Design the smallest persistent story-state model that supports:
- Current act/chapter, unlocked and completed chapter IDs.
- Solved clue IDs.
- Named story flags.
- Evidence records and reliability status.
- Character relationship scores.
- Syndicate heat (bounded 0..100).
- Choice history.

Keep story progression separate from the SRS vocabulary model. Preserve current InvestigationViewModel behavior until a later phase explicitly integrates the systems.

Inspect CloudBackupModel schemaVersion 1 and current backup/restore flow. Specify a backwards-compatible version-2 migration that preserves every existing field and safely initializes new fields.

Deliver a short design note before implementation. Include Dart type sketches, serialization shape, migration rules, edge cases, testing matrix, and exact files to change. Do not implement until the design is internally consistent.
```

### Implementation prompt (run only after design is approved)

```text
Implement the approved story-state model and schema-version-2 save migration from the design note.

Scope only domain models, local persistence abstraction, CloudBackupModel serialization/migration, and relevant unit tests. Do not build story UI or rewrite the case JSON. Do not remove or rename existing save fields.

Tests must cover:
- Loading an existing schema-version-1 backup.
- Version-1 -> version-2 migration.
- Version-2 round trip.
- Missing/unknown optional fields.
- Existing unlockedActs, solvedHotspotIds, activeSpecialist, casebookEntries, appLanguage, and tutorial state preservation.
- Corrupt input handling without wiping valid local data.

Run flutter analyze and relevant tests. Report exact commands/results. Stop after this slice.
```

---

## G03 — Content schema v2 and legacy adapter

**Phase:** 3.

### Prompt

```text
Read AGENTS.md and all design documents including the approved canon decisions.

Design a versioned, data-driven story schema that adds narrative beats, dialogue lines, choices/options, conditions, effects, evidence outputs, learning objectives, unlock requirements, and localization for EN/SK while retaining current hotspot puzzle payloads.

The schema must be declarative. Never allow JSON to execute arbitrary Dart code. Define a small closed set of supported condition/effect types and reject unknown values safely.

Implement a legacy adapter so all existing active case JSON files can still load through the repository API. Add one v2 fixture for Act I Chapter 1 only. Do not migrate all twenty chapters.

Acceptance:
- Existing legacy case tests continue to pass.
- New v2 fixture loads with all required fields.
- One legacy chapter and one v2 chapter can be rendered through the agreed model boundary.
- Invalid condition/effect/type values fail validation predictably.
- Schema version and authoring guidance are documented.
```

---

## G04 — Deterministic story engine

**Phase:** 4.

### Prompt

```text
Read AGENTS.md and the approved story/schema documents.

Implement the story engine as a domain-level, deterministic, testable component. It must:
- Evaluate only the documented condition types.
- Apply only the documented effect types.
- Record choice selections once and prevent accidental double application.
- Add/update evidence records with source/provenance and reliability status.
- Apply bounded relationship and syndicateHeat changes.
- Unlock/complete chapters according to declarative conditions.
- Support fail-forward routes; no ordinary wrong answer can create an unwinnable campaign state.

Do not put rules in SceneViewportScreen or widget callbacks. The engine must return a transition/result object that the view model can apply and persist.

Tests: each condition/effect, missing referenced ID, unknown effect, boundary values, repeated choice submit, save/restore, alternative path, and chapter unlock.

Do not create dialogue UI in this task. Run flutter analyze and tests; stop and report.
```

---

## G05 — Dialogue and choice presentation

**Phase:** 5.

### Prompt

```text
Read AGENTS.md and all design documents. Inspect the current SceneViewportScreen and existing theme/widgets before editing.

Build reusable presentation components for:
1. Narrative beats / dialogue sequences with speaker identity and localization.
2. Thai line display with optional TTS, no forced hover translation, and optional staged hint.
3. Conditional choice options with stable IDs and a clear selected/committed state.
4. Evidence-acquired and chapter-aftermath feedback.

Keep narrative content out of widget source. Widgets should receive typed data and callbacks; the view model/engine owns decisions and persistence. Keep existing hotspot tools and specialist switcher functional.

Test English and Slovak, conditional options, repeat taps, empty/missing localization, Thai tone-mark rendering, and 320x640 portrait layout. Do not rewrite any full act's story JSON.

Run flutter analyze and relevant widget tests. Stop after reusable UI exists.
```

---

## G06 — Act I Chapter 1 vertical slice

**Phase:** 6.

### Prompt

```text
Read AGENTS.md, GAME_MASTER_SPEC.md, STORY_BIBLE.md, IMPLEMENTATION_PLAN.md, and the approved CANON_DECISIONS.md. Inspect the live Chapter 1 JSON and current puzzle widgets.

Deliver a complete story-driven Chapter 1 vertical slice at Uncle Somchai's Rice Stall.

Required:
- A focused opening beat that introduces the player's role and the immediate story question.
- Somchai has a coherent motivation and response.
- At least two meaningful interview choices with distinct persistent effects and a later callback within the chapter.
- Existing FONT_INSPECTOR_PUZZLE and SPACELESS_DIALOGUE tools still work.
- Solving clues adds evidence records with source and reliability status.
- At least one evidence/choice state changes a later line or chapter aftermath.
- Chapter completion and next-chapter unlocking are driven by the story engine.
- Save/restart/restore retains choices and evidence.
- Thai learning objective, token metadata, and hint progression are clearly defined; unknown Thai analysis must be marked for human review.

Keep all content data-driven. Avoid rewriting Chapters 2–20. Add unit/widget tests for both choices, puzzle completion, incorrect answer retry, consequence callback, persistence, and no-softlock behavior.

Before coding, list exact files and a compact implementation sequence. Then implement. Run flutter analyze and relevant tests. Do not commit. Report any unresolved content-review dependency.
```

---

## G07 — Complete Act I (Chapters 2–5)

**Phase:** 7.

### Prompt

```text
Read all design documents and inspect the completed Chapter 1 vertical slice. Do not redesign its architecture unless a concrete defect is demonstrated.

Upgrade only Act I Chapters 2–5. Preserve the current scenes and language-tool families, but rewrite the narrative beats, evidence outcomes, and selected choices so the act becomes one connected opening mystery.

Must cover:
- Grandpa Dii's confession and whether he is cleared/protected.
- The banquet and the silencing of witnesses.
- The recovered server and Kham Phuan bribe clue.
- The LINE phone, forged receipt, and 2549 reference.
- Later dialogue callbacks to Chapter 1 choices.

For each chapter, produce a state/choice/evidence table before writing JSON. Keep branches convergent. Do not invent Thai analysis; run content validator and mark language review items.

Add tests for major state paths through the act and unlock to Act II. Keep all existing Act I tests green. Update the backlog.
```

---

## G08 — Act II (Chapters 6–10)

**Phase:** 8.

### Prompt

```text
Read all design documents and inspect the completed Act I system/content. Upgrade only Act II Chapters 6–10.

Make the five chapters one causal arc: altered radar data -> planted witness -> payment -> threatened witness/ambush -> connection to the 2549 cold case.

Use existing FONT_INSPECTOR, SPACELESS_DIALOGUE, and KHAM_PHUAN tools. Design a choice consequence for Jaruchart that returns in Chapter 9 or 10. Treat evidence as sourced and graded; do not let an unverified translation alone prove an allegation.

Create a chapter matrix first, including learning objectives, required evidence, choices, effects, later callbacks, and fallback route. Author content only after the matrix is coherent.

Run structural validation and add path tests. Preserve the Act I save state and all earlier tests. Flag all Thai slang/linguistic content for native review where not already verified.
```

---

## G09 — Act III (Chapters 11–15)

**Phase:** 8.

### Prompt

```text
Read all design documents and inspect the completed Acts I–II. Upgrade only Act III Chapters 11–15.

Build the arc: illegal weapons logistics -> interrupted public confession -> altered forensic evidence -> deleted Red Notice -> prosecutor drop order and hostage threat.

Ensure Chalong's broadcast has a clear credibility problem, the forensic sample has a proper chain-of-custody story, and the Red Notice clue is not treated as self-authenticating. Include a consequential choice about publishing/corroborating the broadcast and another around preserving/protecting the source of the notice.

Use current language puzzle tools in context. Define all story conditions/effects before authoring chapter data. Branches must reconverge at the hostage crisis.

Add tests for both principal routes, evidence status, chapter unlock, and save restoration. Run validator, flutter analyze, and relevant tests. Flag legal/cultural/Thai review dependencies.
```

---

## G10 — Act IV and endings (Chapters 16–20)

**Phase:** 9.

### Prompt

```text
Read all design documents, canon decisions, and completed campaign content. Upgrade only Act IV Chapters 16–20 and the ending selection logic.

Pay off the full conspiracy through the temple donor record, hidden ledger, hostage rescue, river-pier confrontation, and courtroom verdict.

Ending variations should depend on a small, documented set of meaningful state facts: evidence integrity/corroboration, witness safety, hostage outcome, public trust, and prior key choices. Every valid campaign state must reach a complete ending. Do not produce a perfect ending checklist that punishes learning mistakes.

The ending must accurately summarize what this player did and what the evidence actually proves. Keep legal penalty details fictionalized or reviewed. Add automated tests that cover all supported ending classes and restore-at-finale behavior.

Run the entire test suite, content validator, and flutter analyze. Report any state combinations not covered.
```

---

## G11 — Thai-language content audit and SRS redesign

**Phase:** 10.

### Prompt

```text
Read AGENTS.md and the language-learning section of GAME_MASTER_SPEC.md. Audit all Thai-learning content in the twenty active chapters and shared vocabulary/casebook code.

Create a complete content coverage report by token and puzzle: Thai source, verified word segmentation, EN/SK meaning, phonetic/transliteration fields, syllable breakdown, initial consonant class, vowel pattern/length, final consonant, tone, live/dead type, audio need, and human review status.

Do not invent missing syllable, tone, or pronunciation analysis. Use `NEEDS_THAI_REVIEW` where uncertain.

Propose and implement a non-destructive SRS/hint model: opening the Casebook or requesting assistance must not reset repetitions/ease factor or erase review history. A hint may create a local narrative consequence only when the scene explicitly defines one. Preserve a useful learning history and test migrations from current entries.

Run language/model tests and add tests for peek/help/review behavior. The final report must clearly separate machine-validated content from content reviewed by a qualified Thai speaker.
```

---

## G12 — Release audit

**Phase:** 10.

### Prompt

```text
Perform a release-readiness audit of The Spaceless Syndicate using AGENTS.md and all design documents as acceptance criteria.

Audit:
- Twenty-chapter narrative coherence, canon/character continuity, all choice callbacks, ending-state coverage, and no softlocks.
- Story save/restore and schema-version migrations.
- Chapter graph/asset paths/IDs/JSON validation.
- All Thai language fields and the human-review status of every phrase.
- English and Slovak localization completeness.
- Thai text clipping, TTS availability/fallback, narrow portrait layout.
- Existing puzzle regressions and casebook SRS behavior.
- Offline behavior and Google Drive backup restore.

Run `flutter analyze`, `flutter test`, and the documented content validator. Do not modify code while doing the initial audit. Produce a prioritized defect list with severity, reproduction, affected files, and recommended narrow tasks. Fix only a defect if the user has explicitly asked you to do the remediation as a separate task.
```

---

## Handoff note template

Use this template after each task and before switching agents:

```text
# TASK_HANDOFF.md

## Task
- ID / title:
- Status:

## Objective
- Expected behavior:

## Source documents
- AGENTS.md:
- GAME_MASTER_SPEC.md:
- STORY_BIBLE.md:
- IMPLEMENTATION_PLAN.md:

## Decisions made
- 

## Files changed
- 

## Verification
- Command:
- Result:
- Not run / unavailable:

## Remaining issues
- 

## Next task
- ID:
- Exact next action:
```
