# Story-Driven Upgrade
## Implementation Plan

**Status:** Proposed execution plan  
**Primary planning / narrative agent:** Gemini in Antigravity  
**Focused implementation, test, and review support:** Codex where useful  
**Rule:** Execute one task at a time. Do not begin a later phase until its gate is met.

---

## 1. Strategy

Upgrade the existing Flutter application in place. Keep the 20 existing chapter scenes, case repository, specialist roles, puzzle widgets, Thai TTS, casebook, and backup capability. Add a small narrative domain layer and a better content schema around them.

The work should be **vertical-slice driven**:

1. Lock story canon and audit current content.
2. Design and test a backward-compatible story data/state model.
3. Implement a minimal narrative engine.
4. Implement one polished story-driven chapter with a choice and persistent evidence.
5. Validate the loop with real players/learners.
6. Expand Act I, then Acts II–IV.
7. Polish Thai learning, localization, backup migration, and release quality.

Do not generate all revised dialogue or refactor all screens before the vertical slice proves the architecture.

## 2. Work ownership

### Gemini / Antigravity — primary owner

Use Gemini primarily for:
- Repository and content audits.
- Canon/continuity reconciliation and narrative design.
- Data schema and architecture proposals.
- JSON/content authoring and validation design.
- Breaking large changes into small file scopes.
- Narrative UI/UX design and cross-cutting integration where suitable.
- Reviewing whether implementation matches the Game Master Specification and Story Bible.

### Codex — focused support

Use Codex where a task is a contained engineering loop:
- Dart model/service implementation with precise file scope.
- Tests, static analysis fixes, and regression debugging.
- Focused review of Gemini-authored code.
- Repetitive migrations after schema and migration rules are approved.

Do not ask two agents to edit the same working tree concurrently. When handing off, write the objective, changed files, exact test state, and next action in `TASK_HANDOFF.md` or the task note. The repository's `AGENTS.md` remains the shared engineering authority.

## 3. Non-negotiable implementation rules

1. **No big-bang rewrite.** Retain existing case loading and puzzle widgets while adding new capability.
2. **Backward compatibility.** Existing Act JSON and schema-version-1 cloud backups must still load after each early phase.
3. **Domain logic out of widgets.** Conditions, state effects, evidence validation, and chapter unlock rules live in testable Dart classes.
4. **Data-driven content.** Chapter-specific story prose and branching logic must not be hard-coded in screen widgets.
5. **Stable IDs.** Chapter, scene, clue, choice, option, evidence, character, and vocabulary IDs do not change casually once saves can reference them.
6. **Declarative effects only.** JSON must never execute arbitrary Dart code or scripts.
7. **Fail forward.** No wrong answer or non-optimal choice can permanently block the main campaign.
8. **Preserve learning progress.** Narrative help/punishment must not reset SRS data.
9. **Thai quality gate.** Gemini must label uncertain Thai content as needing native-speaker review; never invent linguistic analysis to fill required fields.
10. **Verify every code phase.** Run `flutter analyze` and relevant `flutter test` tests. Run the full test suite at integration milestones.
11. **Do not commit unless asked.** Follow `AGENTS.md` for Git safety and user changes.
12. **Report limitations honestly.** Do not claim a build/test passed unless the command ran successfully.

## 4. Phase plan and gates

### Phase 0 — Repository baseline and story canon lock

**Goal:** Establish what is authoritative before code and narrative expansion.

**Gemini tasks:**
- Read `AGENTS.md`, this plan, `GAME_MASTER_SPEC.md`, and `story/STORY_BIBLE.md`.
- Audit all four active case files and the four `*_full_chapters.json` alternatives.
- Identify the canonical file for each act. Compare by node IDs, hotspot IDs, narrative text, Thai content, and schema. Do not delete duplicate files yet.
- Resolve the listed canon questions: Siwakorn's death, the missing rice ledger, Golden Bull, the 2549 chain, Vorakarn, Chalong, Uncle Nuam, Panida, real-person/legal risks, and specialist naming.
- Produce a concise `docs/story/CANON_DECISIONS.md` and revised chapter-by-chapter continuity outline.

**Files expected:** documentation only; optionally `docs/story/CANON_DECISIONS.md`.

**Gate:** Every unresolved decision is either explicitly decided or marked as a blocker with options and trade-offs. No code edits.

### Phase 1 — Content inventory and validation baseline

**Goal:** Make the current content measurable before migrating it.

**Gemini tasks:**
- Create an inventory report for active case files: node counts, unique IDs, hotspot types, specialist requirements, asset paths, Thai strings, token fields, cut indices, localizations, and missing data.
- Define a validator for the current schema. It should detect duplicate IDs, broken `connectedNodes`, missing assets, invalid specialist/type values, malformed positions, cut indices outside the Thai string bounds, and token concatenation mismatch.
- Decide which duplicate JSON files are stale. Remove/archive only after tests prove that current `CaseRepository` loads the canonical source and no references depend on the alternative files.
- Normalize root and node field names for new content. Keep the old aliases readable through a legacy adapter.
- Correct missing Act I background references using existing, matching assets.

**Likely files:** `assets/cases/*.json`, `lib/data/repositories/case_repository.dart`, `lib/data/models/case_models.dart`, tests, and a content-validation tool or test.

**Gate:** Validator runs deterministically; all active chapters are represented; duplicate/stale-file disposition is documented; all missing content is reported rather than silently guessed. Existing case tests pass.

### Phase 2 — Story state and save migration

**Goal:** Persist the narrative independently from language-review state.

**Gemini design / implementation tasks:**
- Define immutable domain models for `StoryState`, `EvidenceRecord`, `ChoiceRecord`, and supported flags/metrics.
- Define a small declarative condition/effect vocabulary.
- Add a `StoryProgressRepository` abstraction with local persistence.
- Extend `CloudBackupModel` with new story data and schema version 2.
- Implement migration from version 1 to version 2: preserve unlocked acts, solved hotspots, specialist, casebook, language, and tutorial state; initialize story flags/evidence/history safely.
- Keep old backup JSON readable and add round-trip/migration tests.

**Likely files:** `lib/models/`, `lib/data/models/`, `lib/services/` or a new `lib/story/` domain folder, `lib/models/cloud_backup_model.dart`, backup UI/service, tests.

**Gate:** Unit tests cover defaults, serialization, migration from version 1, restore, and round-trip. Existing save data is never discarded. No story UI yet.

### Phase 3 — Content schema v2 and legacy adapter

**Goal:** Support narrative beats and branching with a stable content contract.

**Gemini tasks:**
- Define `ChapterDefinition`, `StoryBeat`, `DialogueLine`, `StoryChoice`, `ChoiceOption`, `StoryCondition`, `StoryEffect`, and `EvidenceOutput` (or equivalent lean types).
- Draft a JSON Schema or equivalent Dart validator.
- Define localization rules for `en` and `sk` with Thai source text kept distinct.
- Add a legacy adapter that converts existing `CaseFile` / `CaseNode` content into the new presentation contract.
- Migrate only the Act I Chapter 1 fixture initially. Do not convert the entire campaign yet.

**Likely files:** `lib/data/models/`, `lib/data/repositories/`, `assets/cases/`, tests, docs.

**Gate:** New Chapter 1 content and at least one legacy chapter can be loaded through the same public repository API. Invalid conditions/effects are rejected by tests. Existing widgets still receive their current model inputs.

### Phase 4 — Narrative engine and chapter progression

**Goal:** Evaluate conditions, apply effects, record decisions, and unlock content outside UI code.

**Gemini tasks:**
- Implement a pure/testable `StoryEngine` (name may vary) that evaluates known conditions and applies known effects.
- Ensure applying the same choice twice is idempotent or safely prevented.
- Implement chapter completion/unlock rules.
- Add a deterministic chapter transition result describing new flags, evidence, relationship changes, heat, and unlocked chapters.
- Keep the map's existing act unlock fields synchronized during transition for backward compatibility while chapter-level progression moves to story state.

**Gate:** Unit tests prove conditions, effects, persistence, idempotency, conditional dialogue/choice visibility, chapter unlocks, and fail-forward behavior. No UI-specific state mutation inside the engine.

### Phase 5 — Narrative presentation components

**Goal:** Build reusable UI without rewriting existing puzzle screens.

**Gemini tasks:**
- Implement a `DialogueSequence` / narrative beat panel with stable speaker IDs, line IDs, optional Thai line, audio action, and localization.
- Implement a `ChoicePanel` for conditional options and clear selection feedback.
- Implement an `EvidenceAcquired` / chapter aftermath panel.
- Keep existing `SceneViewportScreen` layout readable on 320px portrait width.
- Add semantics/keys for widget testing and prevent text overflow with Thai script.

**Likely files:** `lib/ui/widgets/`, `lib/ui/screens/scene_viewport_screen.dart`, theme, widget tests.

**Gate:** Widget tests cover dialogue rendering, localized choices, conditional choices, selected response, and narrow-screen layout. Existing hotspot widgets remain operational.

### Phase 6 — Vertical slice: Act I, Chapter 1

**Goal:** Prove the entire story-driven loop in one chapter.

**Slice requirements:**
- A stronger opening scene with protagonist/team introduction.
- Somchai dialogue with at least two choices and a visible consequence.
- Existing font-forgery puzzle and spaceless Thai puzzle remain playable.
- Solved clues generate at least one evidence record with source and reliability.
- Choice and clue outcome alter a later response/beat.
- Chapter completion updates map availability.
- Story state survives process restart and backup/restore.
- Language learning target, Thai metadata, and hints are validated.

**Gemini tasks:**
- Author the Chapter 1 narrative beats and choice state matrix.
- Implement the slice in a contained scope or delegate focused Dart work to Codex.
- Add tests for happy path, alternate choice, wrong-answer retry, restore, and fail-forward.

**Gate:** A tester can play the chapter from map to aftermath and explain what the clue taught, what the evidence proves, and what their choice changed. No hard-coded Chapter 1 text in generic UI widgets.

### Phase 7 — Complete Act I

**Goal:** Turn Chapters 1–5 into a connected opening arc.

**Tasks:**
- Rewrite Act I summary, chapter hooks, dialogue, clue interpretations, and transitions using the Story Bible.
- Add selected choices and callbacks for Somchai, Grandpa Dii, and evidence handling.
- Introduce evidence notebook sections: Known / Inferred / Uncertain.
- Add review/retrieval of Act I vocabulary in later scenes.
- Reconcile Chapter 5's LINE terminal and all evidence sources with the campaign state.

**Gate:** Chapters 1–5 are playable as a coherent act, all essential clues are sourced and understandable, and Act II unlocks through a documented story condition.

### Phase 8 — Acts II and III

**Goal:** Extend the same reusable systems to Chapters 6–15.

**Act II priorities:** radar tampering, Jaruchart's testimony/protection, payment evidence, ambush outcome, and the 2549 cold case.

**Act III priorities:** cement/weapons clue, Chalong's broadcast choice, forensic chain of custody, Red Notice preservation, and the hostage threat.

**Gemini tasks:**
- Produce a chapter state matrix before authoring the JSON.
- Ensure each choice has a later callback.
- Reuse existing language tools in new contexts rather than introducing a new mini-game for every scene.
- Validate all Thai-learning metadata and identify uncertain content for human review.

**Gate:** Each act has one clear narrative arc and one act-level choice consequence. All branches reconverge at planned boundaries and remain testable.

### Phase 9 — Act IV, finale, and ending variations

**Goal:** Pay off the mystery and make the player's actions visible in the finale.

**Tasks:**
- Implement temple donor evidence, Karant ledger, hostage rescue, final confrontation, and courtroom verdict.
- Use evidence integrity, witness outcomes, trust, and rescue state to select ending variations.
- Keep the core explanation available in every ending.
- Do not make the finale a checklist that assumes the player made every optimal choice.
- Review legal/cultural text and any real-person resemblance before release.

**Gate:** Every possible state from the campaign's supported choices reaches a valid ending. Automated tests cover the major ending branches and save restoration at the finale.

### Phase 10 — Learning, localization, accessibility, and release QA

**Goal:** Ensure the expanded story is also a reliable Thai-learning product.

**Tasks:**
- Audit every token and puzzle across twenty chapters for phonetic fields, syllable breakdowns, word segmentation, tone/consonant/vowel metadata, and EN/SK translation.
- Review Thai content with a qualified Thai speaker/teacher.
- Replace punitive Casebook-peek SRS behavior with non-destructive hint/heat rules.
- Verify TTS for all core Thai lines and provide text fallback.
- Validate all asset references, chapter edges, IDs, and effects.
- Test 320px portrait, tablet, Android, and web where supported.
- Test fresh install, existing v1 backup migration, cloud restore, and offline play.
- Run `flutter analyze` and `flutter test` and document results.

**Gate:** All Game Master Specification acceptance criteria pass; known limitations are documented; the full campaign can be completed without a softlock.

## 5. Suggested milestone order

| Milestone | Includes | Deliverable |
|---|---|---|
| M0 — Direction locked | Phase 0 | Approved canon and chapter treatment |
| M1 — Content safe | Phase 1 | Content inventory, validation, canonical assets |
| M2 — Story foundation | Phases 2–4 | Persistent story state, schema v2, narrative engine |
| M3 — Playable narrative slice | Phases 5–6 | Chapter 1 with choices, evidence, persistence, and language puzzle |
| M4 — Complete opening act | Phase 7 | Playable Act I, Chapters 1–5 |
| M5 — Middle campaign | Phase 8 | Playable Acts II–III, Chapters 6–15 |
| M6 — Campaign finale | Phase 9 | Act IV, Chapters 16–20, ending variations |
| M7 — Release candidate | Phase 10 | QA-approved story-driven learning game |

## 6. Definition of done for every task

A task is done only when:
- It has a clear scope and list of modified files.
- Acceptance criteria are met.
- Tests are added or updated for changed behavior.
- `flutter analyze` passes for code changes.
- Relevant tests pass; full suite runs at milestone gates.
- Content validation is run for changed JSON.
- The agent reports what it changed, what it tested, and what remains unresolved.
- The backlog is updated with status and any follow-up task.

For documentation-only work, do not claim Flutter verification. For a failed or unavailable command, state that explicitly.

## 7. First task to execute

Start with **Gemini Task G00 — Canon and content audit** in `GEMINI_EXECUTION_BACKLOG.md`. It is documentation-only and must not modify the application code. Do not start schema or Dart work until the canon decision report is ready.
