# Gemini Execution Backlog — Autonomous Story-Driven Upgrade Goal

**Purpose:** This is the single execution file for upgrading *The Spaceless Syndicate: Echoes of Bangkok* into a complete, story-driven Thai-learning detective RPG. It contains the full G00–G12 task prompts plus the orchestration rules for running them as one long-running Antigravity `/goal`.

**Primary execution agent:** Gemini in Google Antigravity.  
**Project:** Existing Flutter repository; upgrade in place, no big-bang rewrite.  
**Source of truth:** `AGENTS.md`, `docs/GAME_MASTER_SPEC.md`, `docs/story/STORY_BIBLE.md`, and `docs/IMPLEMENTATION_PLAN.md`. This file is the ordered execution checklist and task prompt source.

---

## Start the entire goal once

Open the project root in **Google Antigravity** and submit this single command:

```text
/goal Read the complete docs/GEMINI_EXECUTION_BACKLOG.md and execute the full story-driven game upgrade described there, from G00 through G12, in strict dependency order. Treat this as one autonomous long-running goal, not as a request to merely produce another plan. Follow the orchestration rules, task prompts, acceptance criteria, safety rules, and verification gates in that file. Work on the repository directly, update the persistent progress file after every task, and continue to the next task whenever its dependencies are satisfied. Do not stop after G00 or after reporting a plan. Finish only when every task is implemented and verified, or when a genuine external blocker prevents safe completion; in that case complete all independent work and provide exact blocker evidence.
```

The file assumes Antigravity's `/goal` mode. Google's current Antigravity documentation describes `/goal` as a long-running objective mode. Do not assume the same slash command exists in Gemini CLI; use Antigravity for this invocation.

## Goal-level execution contract

The instruction to execute all tasks in one `/goal` does **not** mean performing a big-bang rewrite. It means executing the thirteen small tasks below **sequentially in the same goal**. Treat each task as a separate phase with its own scope, tests, and gate.

1. Read `AGENTS.md`, `GEMINI.md`, `docs/GAME_MASTER_SPEC.md`, `docs/story/STORY_BIBLE.md`, `docs/IMPLEMENTATION_PLAN.md`, and this entire file before editing code. Resolve any contradictory instructions in favor of repository safety and backward compatibility. The `/goal` request explicitly authorizes the full sequential G00–G12 workflow; it does not authorize destructive Git operations, commits, data loss, fabricated Thai analysis, or bypassing normal permissions.
2. At the beginning, inspect `git status --short`, repository root, active branch, Flutter/Dart versions, and current test/analyzer state. Do not overwrite or discard pre-existing user changes. Record the baseline in `docs/GEMINI_GOAL_PROGRESS.md`.
3. Execute exactly one G-task at a time, in numerical order. Before each task, read its complete prompt below and identify dependencies, exact file scope, and acceptance criteria. Do not begin a dependent task until its gate passes. When a task prompt says `stop`, `stop and report`, or `stop after this slice`, it means end that G-task only: checkpoint it and continue the active `/goal` with the next task when its gate passes.
4. Do not ask the user to paste the next task, approve routine reversible implementation decisions, or confirm each phase. Make evidence-based, minimal, reversible decisions within the approved specification. When several solutions are possible, choose the smallest change that preserves existing behavior and document the alternatives.
5. If a genuine owner-only decision is required, do not invent an answer or perform a destructive action. Record the decision, options, recommendation, affected work, and why it cannot safely be inferred. Continue any independent work. Do not let a non-critical open question block unrelated tasks.
6. Preserve all existing game mechanics unless a task explicitly changes them: Flutter app, current case repository, twenty scenes, specialist roles, puzzle tools, Thai TTS, casebook/SRS, localization, and cloud backup.
7. Keep story prose and branch logic data-driven. Do not hard-code chapter dialogue or story rules into widgets. Use only a closed, documented set of declarative condition/effect types; never execute code from JSON.
8. Thai language correctness is a hard quality boundary. Never fabricate word segmentation, transliteration, pronunciation, syllable structure, consonant class, vowel length, tone, live/dead status, or grammar. Mark uncertain material `NEEDS_THAI_REVIEW`. Separate machine validation from native-speaker validation in every report.
9. Preserve existing saves and SRS history. Add migrations; do not delete or reinterpret user data to make a schema fit. Every ordinary wrong answer or non-optimal choice must fail forward and must not softlock the campaign.
10. Run `flutter analyze` after every implementation task and relevant `flutter test` targets. Run the full `flutter test` suite at the milestones specified below and at G12. Run the documented content validator when it exists. When a command cannot run, report the exact reason; never claim it passed.
11. Follow every Git safety instruction in `AGENTS.md`. Never run `git reset --hard`, `git stash`, `git checkout -- .`, `git restore .`, or `git clean -fd`. Do not commit or push. Do not run two agents against the same working tree concurrently.
12. Do not start optional refactors, dependency upgrades, large asset-generation efforts, monetization, ads, analytics, or unrelated features. Dependencies require a concrete need and a documented justification.
13. Keep this backlog's task prompts intact. Update only the status table and short execution notes as work progresses. Put detailed persistent state in `docs/GEMINI_GOAL_PROGRESS.md` so context compaction or a long run can resume safely.
14. After every task, update its status (`DONE`, `BLOCKED`, or `PARTIAL`) in the status table and append a concise checkpoint to `docs/GEMINI_GOAL_PROGRESS.md`: decisions, changed files, commands and results, unresolved issues, and exact next task. Do not mark a task `DONE` until its acceptance criteria are evidenced.
15. Before attempting to finish the `/goal`, re-read this file and the progress file, map every G00–G12 deliverable to file/test evidence, verify the final repository state, and report what remains for human Thai/legal/cultural review.

## Persistent progress file contract

Create `docs/GEMINI_GOAL_PROGRESS.md` during G00 if it does not exist. It must contain:

- Baseline: branch, initial working-tree status, Flutter/Dart versions, baseline command results.
- A G00–G12 status table with task, status, key output, and verification.
- A short decision log, including provisional canon decisions and owner-only blockers.
- A chronological checkpoint after each completed/partial/blocked task.
- A final known-issues list, including every `NEEDS_THAI_REVIEW` item or a pointer to its generated inventory.
- The exact next action whenever the goal is interrupted or blocked.

Keep this file compact and factual. Do not paste entire source files, huge logs, or all chapter dialogue into it.

## Overall completion criteria

The goal is complete only when all of the following are true:

- G00–G12 have status `DONE`, or a specific externally blocked deliverable is clearly identified with evidence and all safe independent work is complete.
- Story canon and all twenty chapters have a coherent continuity record.
- Active content is machine-validated and legacy content/backups remain loadable.
- Persistent story state, schema versioning, migration, deterministic story engine, and reusable narrative UI are implemented and tested.
- Act I–IV have connected story arcs, meaningful persistent choices/evidence, callbacks, reconvergent fail-forward progression, and tested ending variations.
- Thai learning content is inventoried, unknown linguistic claims are flagged rather than invented, and SRS history is preserved.
- `flutter analyze`, relevant tests, full test suite, and content validator results are reported accurately.
- Remaining human Thai-speaker, legal, or cultural review is explicitly listed; do not claim such review occurred unless evidence exists.

## Status board

| ID | Task | Phase | Initial status |
|---|---|---:|---|
| G00 | Canon and content audit | 0 | NOT STARTED |
| G01 | Active content inventory and validator | 1 | NOT STARTED |
| G02 | Story state and save migration | 2 | NOT STARTED |
| G03 | Content schema v2 and legacy adapter | 3 | NOT STARTED |
| G04 | Deterministic story engine | 4 | NOT STARTED |
| G05 | Dialogue and choice presentation | 5 | NOT STARTED |
| G06 | Act I Chapter 1 vertical slice | 6 | NOT STARTED |
| G07 | Complete Act I, Chapters 2–5 | 7 | NOT STARTED |
| G08 | Act II, Chapters 6–10 | 8 | NOT STARTED |
| G09 | Act III, Chapters 11–15 | 8 | NOT STARTED |
| G10 | Act IV and ending variations | 9 | NOT STARTED |
| G11 | Thai-language content audit and SRS | 10 | NOT STARTED |
| G12 | Release audit | 10 | NOT STARTED |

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

Do not modify Dart code or case JSON. You may add docs/GEMINI_GOAL_PROGRESS.md, docs/story/CANON_DECISIONS.md and, if needed, a small update to STORY_BIBLE.md after clearly listing the changes. Do not delete duplicate files.

Acceptance criteria:
- All twenty chapters appear in a continuity matrix.
- No unresolved contradiction is hidden.
- Specialist identity has one recommended canon based on runtime evidence; uncertain choices are marked provisional with alternatives and downstream impact.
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

First write the proposed file plan and identify risks to existing tests. Self-review the plan against AGENTS.md and the acceptance criteria. If no owner-only decision or destructive migration is required, proceed with the validator and tests in this same task. If a decision genuinely requires the project owner, document the blocker, choose a non-destructive fallback where possible, and continue with independent later tasks. Do not rewrite story content or normalize every case file yet.

Acceptance:
- Validator output is deterministic and actionable.
- Existing case repository tests still pass.
- Missing metadata is reported, not filled with fabricated transliteration or syllable analyses.
- Documentation explains how to run the validator.
```

---

## G02 — Story-state and save-migration design

**Phase:** 2 · Design first, then implement the approved design within this task.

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

Deliver a short design note before implementation. Include Dart type sketches, serialization shape, migration rules, edge cases, testing matrix, and exact files to change. Review the design against the existing code and the acceptance criteria. Once internally consistent and backwards-compatible, implement the approved design in this same task; do not wait for a human approval round-trip. If a migration could destroy or reinterpret user data, do not perform that migration: preserve the old representation and document the blocker.
```

### Implementation substep (execute after the design self-review above)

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

Run flutter analyze and relevant tests. Report exact commands/results. End G02 after this slice; the enclosing /goal should continue with G03 once the gate passes.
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

Do not create dialogue UI in this task. Run flutter analyze and tests; finish G04, checkpoint the result, and let the enclosing /goal continue to G05 when the gate passes.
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

Run flutter analyze and relevant widget tests. Finish G05, checkpoint the reusable UI result, and let the enclosing /goal continue to G06 when the gate passes.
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

Use this template after each task as the checkpoint section in `docs/GEMINI_GOAL_PROGRESS.md` (and whenever ownership is handed to another agent):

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
