# Gemini Goal Progress — Autonomous Story-Driven Upgrade (G00–G12)

## 1. Repository Baseline
- **Repository Root:** `/home/toncek/work/projects/spaceless-syndicate-rpg`
- **Branch:** `main` (`fc8e454`)
- **Initial Working-Tree Status:** Clean (`git status --short` empty prior to goal execution; legacy `jules-orchestrator` hook disabled per user request).
- **Flutter / Dart Versions:**
  - `Flutter 3.44.0-0.2.pre • channel beta` (revision `8dc49c65cc`)
  - `Dart SDK version: 3.12.0-327.3.beta (beta) on "linux_x64"`
- **Baseline Verification:**
  - `flutter analyze`: `No issues found! (ran in 1.8s)`
  - `flutter test`: `128 tests passed!`

---

## 2. G00–G12 Status Board

| ID | Task | Phase | Status | Key Output | Verification |
|---|---|---:|---|---|---|
| G00 | Canon and content audit | 0 | **DONE** | `docs/story/CANON_DECISIONS.md`, 20-chapter continuity matrix | Documentation-only audit verified against all 8 case JSONs & model files |
| G01 | Active content inventory and validator | 1 | **DONE** | `lib/data/validation/case_content_validator.dart`, `docs/CONTENT_INVENTORY.md`, `test/data/case_content_validator_test.dart` | `flutter analyze` (0 issues), `flutter test test/data/case_content_validator_test.dart test/data/case_repository_test.dart test/cases_act1_test.dart` (12 passed) |
| G02 | Story state and save migration | 2 | **DONE** | `docs/STORY_STATE_DESIGN.md`, `lib/data/models/story_state_models.dart`, `lib/services/story_progress_repository.dart`, `lib/models/cloud_backup_model.dart`, `test/data/story_state_migration_test.dart` | `flutter analyze` (0 issues), `flutter test test/data/story_state_migration_test.dart test/services/cloud_backup_service_test.dart` (6 passed) |
| G03 | Content schema v2 and legacy adapter | 3 | **DONE** | `lib/data/models/story_schema_v2.dart`, `assets/cases/v2/ch01_rice_stall_v2.json`, `docs/STORY_SCHEMA_V2.md`, `test/data/story_schema_v2_test.dart` | `flutter analyze` (0 issues), `flutter test` (19 passed) |
| G04 | Deterministic story engine | 4 | **DONE** | `lib/services/story_engine.dart`, `test/services/story_engine_test.dart` | `flutter analyze` (0 issues), `flutter test test/services/story_engine_test.dart` (4 passed) |
| G05 | Dialogue and choice presentation | 5 | **DONE** | `lib/ui/widgets/narrative/narrative_presentation_widgets.dart`, `test/ui/narrative_presentation_widgets_test.dart` | `flutter analyze` (0 issues), `flutter test test/ui/narrative_presentation_widgets_test.dart` (3 passed) |
| G06 | Act I Chapter 1 vertical slice | 6 | **DONE** | `lib/ui/view_models/investigation_view_model.dart`, `lib/ui/screens/scene_viewport_screen.dart`, `assets/cases/act1_night_market.json`, `test/ui/ch01_vertical_slice_test.dart` | `flutter analyze` (0 issues), `flutter test` (17 passed) |
| G07 | Complete Act I, Chapters 2–5 | 7 | **DONE** | `assets/cases/act1_night_market.json`, `assets/cases/act1_full_chapters.json`, `test/data/act1_story_arc_test.dart` | `flutter analyze` (0 issues), `flutter test` (14 passed) |
| G08 | Act II, Chapters 6–10 | 8 | **DONE** | `assets/cases/act2_neon_transit.json`, `assets/cases/act2_full_chapters.json`, `test/data/act2_story_arc_test.dart` | `flutter analyze` (0 issues), `flutter test` (7 passed) |
| G09 | Act III, Chapters 11–15 | 8 | **DONE** | `assets/cases/act3_broadcast_tower.json`, `assets/cases/act3_full_chapters.json`, `test/data/act3_story_arc_test.dart` | `flutter analyze` (0 issues), `flutter test` (9 passed) |
| G10 | Act IV and ending variations | 9 | **DONE** | `assets/cases/act4_wat_molilok.json`, `assets/cases/act4_full_chapters.json`, `lib/services/story_engine.dart`, `test/data/act4_and_endings_test.dart` | `flutter analyze` (0 issues), `flutter test` (7 passed) |
| G11 | Thai-language content audit and SRS | 10 | **DONE** | `docs/THAI_CONTENT_AUDIT.md`, `lib/services/srs_casebook_service.dart`, `test/srs_casebook_test.dart` | `flutter analyze` (0 issues), `flutter test` (8 passed) |
| G12 | Release audit | 10 | **DONE** | `docs/RELEASE_AUDIT.md`, full analyzer & 159-test suite | `flutter analyze` (0 issues), `flutter test` (159 passed) |

---

## 3. Decision Log & Provisional Canon Decisions

1. **Active vs. Alternative Case JSONs:** `CaseRepository` loads `act1_night_market.json`, `act2_neon_transit.json`, `act3_broadcast_tower.json`, and `act4_wat_molilok.json`. Acts 2–4 active and `*_full_chapters.json` files are byte-for-byte identical; Act 1 differs in `caseId`, Ch. 1–4 Slovak titles, and Ch. 5's `line_terminal_leak` sentence. Both sets are preserved until tests are unified safely.
2. **Specialist Identity:** Standardized on runtime `specialist_profile.dart` codenames: **Chai "The Crowbar"** (`STREET_FIXER`), **Noi "Echo"** (`PHONETIC_ANALYST`), and **Dr. Vanya** (`CRYPTOGRAPHER`). Fallback prologue in `case_models.dart` (`Dao`/`Krit`/`Korn`) will be aligned during schema/vertical-slice work.
3. **Captain Siwakorn & The Vanishing Rice Ledger:** Siwakorn attended the VIP banquet (Ch. 3), fled with notes in Somchai's stall delivery ledger, hid his waterproofed phone by the canal (Ch. 5), and was struck down at midnight by Vorakarn Kraiwat's "Golden Bull" supercar outside Somchai's open rice stall (Ch. 1).
4. **2549 Conspiracy Chain:** Links MP Banyin (political fixer), Vorakarn Kraiwat (commercial heir/driver), MP Kobkul's 2549 assassination via cement-truck rifles (Ch. 11/18), silenced taxi witness Uncle Nuam at the Vibhavadi footbridge (Ch. 10), Judge Panida, and her abducted archivist brother (Ch. 15/17/18).
5. **Legal & Real-Person Sensitivity (`NEEDS_LEGAL_CULTURAL_REVIEW`):** Frame the campaign explicitly as cyber-noir fiction, omit real-world nickname `"Kamnan Nok"` from new v2 narrative beats, keep existing tested Thai tokens intact, and flag all real-case parallels and Thai linguistic metadata lacking human verification as `NEEDS_THAI_REVIEW` / `NEEDS_LEGAL_CULTURAL_REVIEW`.

---

## 4. Chronological Task Checkpoints

### Checkpoint G00 — Canon and Content Audit
- **Task:** G00 — Canon and content audit (`DONE`)
- **Objective:** Reconcile all 10 canon conflicts, compare all 8 JSON files in `assets/cases/`, and establish a 20-chapter continuity matrix in `docs/story/CANON_DECISIONS.md`.
- **Source Documents:** `AGENTS.md`, `docs/GAME_MASTER_SPEC.md`, `docs/story/STORY_BIBLE.md`, `docs/IMPLEMENTATION_PLAN.md`.
- **Decisions Made:** Documented in `docs/story/CANON_DECISIONS.md` (Sections 1–4).
- **Files Changed:** `docs/story/CANON_DECISIONS.md`, `docs/GEMINI_GOAL_PROGRESS.md`, `docs/GEMINI_EXECUTION_BACKLOG.md` (plus synced `docs/GAME_MASTER_SPEC.md`, `docs/story/STORY_BIBLE.md`, `docs/IMPLEMENTATION_PLAN.md`). No Dart code or case JSON modified.
- **Verification:** Read-only inspection and `diff` across all 8 `assets/cases/*.json` files; no code changes made in G00.
- **Remaining Issues:** Missing `backgroundAsset` in Act 1 Ch. 2–3 and missing `syllables` metadata in Act 1 Ch. 2–4, Act 3, and Act 4 to be inventoried and machine-validated in G01.
- **Next Task:** G01 — Active content inventory and validation design.

### Checkpoint G01 — Active Content Inventory and Validator
- **Task:** G01 — Active content inventory and validation design (`DONE`)
- **Objective:** Audit the 4 active JSON files loaded by `CaseRepository`, create a deterministic content validator separating `machineValid` from `needsThaiReview`, fix missing Act 1 Ch. 2–3 background asset references, and document the inventory.
- **Decisions Made:**
  - Implemented `CaseContentValidator` (`lib/data/validation/case_content_validator.dart`) checking unique IDs, `connectedNodes` resolution, asset existence, hotspot positions/fields, cut index bounds, token concatenation, EN/SK localizations, inactive duplicate detection, and schema v2 condition/effect types.
  - Added missing `backgroundAsset` fields to `act1_garage_gate_02` (`assets/scenes/act1_garage_gate_02.webp`) and `act1_vip_banquet_03` (`assets/scenes/act1_vip_banquet_03.webp`) in `act1_night_market.json` and `act1_full_chapters.json`.
  - Reported 54 tokens across Act 1 (Ch. 2–4), Act 3, and Act 4 lacking `syllables`/`enph`/`skph`/`posTag` as `ValidationSeverity.needsThaiReview` without fabricating linguistic analyses.
- **Files Changed:** `lib/data/validation/case_content_validator.dart`, `test/data/case_content_validator_test.dart`, `docs/CONTENT_INVENTORY.md`, `assets/cases/act1_night_market.json`, `assets/cases/act1_full_chapters.json`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/data/case_content_validator_test.dart test/data/case_repository_test.dart test/cases_act1_test.dart` (`12 tests passed!`).
- **Remaining Issues:** Incomplete linguistic metadata on 54 tokens remains flagged `NEEDS_THAI_REVIEW` for G11.
- **Next Task:** G02 — Story-state and save-migration design & implementation.

### Checkpoint G02 — Story-State and Save-Migration Design & Implementation
- **Task:** G02 — Story state and save migration (`DONE`)
- **Objective:** Design and implement `StoryState`, `EvidenceRecord`, `ChoiceRecord`, `StoryProgressRepository`, and `CloudBackupModel` schema-version-2 migration preserving all v1 fields and handling corrupt input safely.
- **Decisions Made:**
  - Documented design in `docs/STORY_STATE_DESIGN.md`.
  - Created immutable `StoryState`, `EvidenceRecord`, `ChoiceRecord`, `EvidenceReliability`, and `EvidenceEpistemicCategory` in `lib/data/models/story_state_models.dart`.
  - Created `StoryProgressRepository` in `lib/services/story_progress_repository.dart` with corrupt-input protection (`importRawJsonSafely`, `tryParseStoryStateJson`).
  - Extended `CloudBackupModel` (`lib/models/cloud_backup_model.dart`) with `storyState`, `effectiveStoryState`, `migrateToV2()`, and `tryParseJson()` while keeping v1 constructor/serialization defaults backwards-compatible.
- **Files Changed:** `docs/STORY_STATE_DESIGN.md`, `lib/data/models/story_state_models.dart`, `lib/services/story_progress_repository.dart`, `lib/models/cloud_backup_model.dart`, `test/data/story_state_migration_test.dart`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/data/story_state_migration_test.dart test/services/cloud_backup_service_test.dart` (`6 tests passed!`).
- **Remaining Issues:** None.
- **Next Task:** G03 — Content schema v2 and legacy adapter.

### Checkpoint G03 — Content Schema v2 and Legacy Adapter
- **Task:** G03 — Content schema v2 and legacy adapter (`DONE`)
- **Objective:** Design and implement declarative schema v2 (`ChapterDefinition`, `StoryBeat`, `StoryChoice`, `ChoiceOption`, `StoryCondition`, `StoryEffect`), a legacy v1 adapter on `CaseNode`/`CaseRepository`, and the Act I Chapter 1 v2 fixture.
- **Decisions Made:**
  - Created `lib/data/models/story_schema_v2.dart` with closed `StoryConditionType` and `StoryEffectType` enums that throw `StorySchemaException` on unknown values.
  - Extended `CaseNode` and `CaseRepository` to adapt legacy v1 nodes seamlessly via `toChapterDefinition()` and load v2 fixtures via `loadChapterDefinitionFromString()` / `loadFromString()`.
  - Updated fallback prologue in `lib/data/models/case_models.dart` to use canonical specialist names (`Dr. Vanya`, `Chai "The Crowbar"`, `Noi "Echo"`).
  - Authored `assets/cases/v2/ch01_rice_stall_v2.json` and documented schema v2 in `docs/STORY_SCHEMA_V2.md`.
- **Files Changed:** `lib/data/models/story_schema_v2.dart`, `lib/data/models/case_models.dart`, `lib/data/repositories/case_repository.dart`, `assets/cases/v2/ch01_rice_stall_v2.json`, `docs/STORY_SCHEMA_V2.md`, `test/data/story_schema_v2_test.dart`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/data/story_schema_v2_test.dart test/data/case_repository_test.dart test/cases_act1_test.dart test/cases_act2_test.dart test/cases_act3_test.dart test/cases_act4_test.dart` (`19 tests passed!`).
- **Remaining Issues:** None.
- **Next Task:** G04 — Deterministic story engine.

### Checkpoint G04 — Deterministic Story Engine
- **Task:** G04 — Deterministic story engine (`DONE`)
- **Objective:** Implement a pure, deterministic `StoryEngine` (`lib/services/story_engine.dart`) evaluating the 7 closed condition types, applying the 7 closed effect types, preventing duplicate choice submission, linking solved clues to evidence outputs, and enforcing fail-forward progression.
- **Decisions Made:**
  - Created `StoryEngine` and `StoryTransitionResult` in `lib/services/story_engine.dart`.
  - Enforced idempotency on `selectChoiceOption` (`wasDuplicateIgnored: true`) and bounded clamping on `relationshipScores` (`-10..10`) and `syndicateHeat` (`0..100`).
  - Added fail-forward fallback on `visibleOptions` and `recordIncorrectAttempt`.
- **Files Changed:** `lib/services/story_engine.dart`, `test/services/story_engine_test.dart`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/services/story_engine_test.dart` (`4 tests passed!`).
- **Remaining Issues:** None.
- **Next Task:** G05 — Dialogue and choice presentation.

### Checkpoint G05 — Dialogue and Choice Presentation
- **Task:** G05 — Dialogue and choice presentation (`DONE`)
- **Objective:** Implement reusable, data-driven UI components for narrative beats (`NarrativeBeatPanel`), conditional choices (`ConditionalChoicePanel`), and forensic evidence/aftermath (`EvidenceAndAftermathPanel`) with EN/SK localization, `GoogleFonts.sarabun(height: 1.8)` Thai typography, progressive staged hints, and zero forced hover translations.
- **Decisions Made:**
  - Created `lib/ui/widgets/narrative/narrative_presentation_widgets.dart` with `NarrativeBeatPanel`, `ConditionalChoicePanel`, and `EvidenceAndAftermathPanel`.
  - Added widget tests in `test/ui/narrative_presentation_widgets_test.dart` verifying EN/SK localization, Thai typography height `1.8`, progressive staged hints without `Tooltip`, choice commitment idempotency, and `320x640` narrow portrait rendering without overflow.
- **Files Changed:** `lib/ui/widgets/narrative/narrative_presentation_widgets.dart`, `test/ui/narrative_presentation_widgets_test.dart`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/ui/narrative_presentation_widgets_test.dart` (`3 tests passed!`).
- **Remaining Issues:** None.
- **Next Task:** G06 — Act I Chapter 1 vertical slice.

### Checkpoint G06 — Act I Chapter 1 Vertical Slice
- **Task:** G06 — Act I Chapter 1 vertical slice (`DONE`)
- **Objective:** Wire `StoryState`, `StoryEngine`, and `StoryProgressRepository` into `InvestigationViewModel`, `CloudBackupDialog`, and `SceneViewportScreen`, and upgrade Act I Chapter 1 (`act1_market_stall_01`) into a full playable v2 vertical slice.
- **Decisions Made:**
  - Integrated `StoryState`, `StoryEngine`, `StoryProgressRepository`, `selectStoryChoice()`, and `recordPuzzleMistake()` into `InvestigationViewModel` while preserving all existing public v1 fields and methods.
  - Integrated `NarrativeBeatPanel`, `ConditionalChoicePanel`, and `EvidenceAndAftermathPanel` into `SceneViewportScreen` when a node contains v2 beats, choices, or evidence outputs.
  - Upgraded Chapter 1 (`act1_market_stall_01`) in `assets/cases/act1_night_market.json` and `assets/cases/act1_full_chapters.json` with v2 narrative beats, `somchai_interview_approach` choice (`patient_reassure` vs. `press_with_forgery`), callback beats, `evidenceOutputs` (`ev_ch01_sign_forgery`, `ev_ch01_somchai_statement`), and `completionEffects`.
  - Fixed a race condition in `AppLanguageNotifier` (`lib/services/language_service.dart`) so explicit `setLanguage()` calls are never clobbered by initial `_loadLanguage()`.
- **Files Changed:** `lib/ui/view_models/investigation_view_model.dart`, `lib/ui/widgets/tools/cloud_backup_dialog.dart`, `lib/ui/screens/scene_viewport_screen.dart`, `lib/services/language_service.dart`, `assets/cases/act1_night_market.json`, `assets/cases/act1_full_chapters.json`, `test/ui/ch01_vertical_slice_test.dart`, `docs/GEMINI_GOAL_PROGRESS.md`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/ui/ch01_vertical_slice_test.dart test/ui/investigation_flow_test.dart test/cases_act1_test.dart test/data/case_repository_test.dart test/data/case_content_validator_test.dart` (`17 tests passed!`).
- **Remaining Issues:** None.
- **Next Task:** G07 — Complete Act I, Chapters 2–5.

### Checkpoint G07 — Complete Act I, Chapters 2–5
- **Task:** G07 — Complete Act I, Chapters 2–5 (`DONE`)
- **Objective:** Upgrade Chapters 2–5 (`act1_garage_gate_02`, `act1_vip_banquet_03`, `act1_alley_radio_box`, `act1_canal_dock_05`) in `assets/cases/act1_night_market.json` and `assets/cases/act1_full_chapters.json` with v2 narrative beats, choices, cross-chapter callbacks, evidence records, and Act II handoff.
- **Decisions Made:**
  - Added `dii_interrogation_method` choice in Ch. 2 (`verify_audio_quietly` vs. `challenge_arrest_publicly`) and `ev_ch02_dii_audio`.
  - Added Ch. 1 testimony callbacks (`ch03_callback_somchai_ledger` vs. `ch03_callback_somchai_guarded`) and `ev_ch03_banquet_cleanup` in Ch. 3.
  - Added `tea_money_handling` choice in Ch. 4 (`log_chain_of_custody` vs. `street_leverage_leak`) and `ev_ch04_tea_money_radio` / `ev_ch04_server_payout`.
  - Added Ch. 4 callbacks (`ch05_callback_clean_custody` vs. `ch05_callback_street_leak`), `ev_ch05_line_terminal`, `ev_ch05_garage_receipt_forgery`, and `unlockChapter(act2_station_concourse)` in Ch. 5.
  - Enriched Act I root `storyIntro`/`storyIntroSk` and `storyOutro`/`storyOutroSk`.
- **Files Changed:** `assets/cases/act1_night_market.json`, `assets/cases/act1_full_chapters.json`, `test/data/act1_story_arc_test.dart`, `docs/GEMINI_GOAL_PROGRESS.md`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/data/act1_story_arc_test.dart test/cases_act1_test.dart test/data/case_repository_test.dart test/data/case_content_validator_test.dart` (`14 tests passed!`).
- **Remaining Issues:** None.
- **Next Task:** G08 — Act II, Chapters 6–10.

### Checkpoint G08 — Act II, Chapters 6–10
- **Task:** G08 — Act II, Chapters 6–10 (`DONE`)
- **Objective:** Upgrade Act II (`assets/cases/act2_neon_transit.json` and `assets/cases/act2_full_chapters.json`) across Chapters 6–10 (`act2_station_concourse` through `act2_vibhavadi_footbridge_10`) with v2 narrative beats, choices, cross-chapter callbacks, evidence outputs, and Act III handoff.
- **Decisions Made:**
  - Added 177 km/h vs. 79 km/h radar tampering beats and `ev_ch06_radar_font` / `ev_ch06_radar_tampering` in Ch. 6.
  - Added `jaruchart_witness_handling` choice (`protect_jaruchart` vs. `expose_jaruchart_lie`) and `ev_ch07_chiang_mai_ticket` / `ev_ch07_perjury_admission` in Ch. 7.
  - Added Ch. 4 `tea_money_chain_logged` callback and `ev_ch08_bank_slip_forgery` / `ev_ch08_account_transfer` in Ch. 8.
  - Added `highway_ambush_priority` choice (`extract_jaruchart_first` vs. `secure_sim_card_first`), Ch. 7 witness callbacks, and `ev_ch09_ambush_sim` / `ev_ch09_highway_distress` in Ch. 9.
  - Added 2549 Uncle Nuam Vibhavadi footbridge dossier (`ev_ch10_forged_suicide_note`, `ev_ch10_nuam_2549_crash`), Ch. 9 callbacks, and `unlockChapter(act3_relay_antenna_11)` in Ch. 10.
- **Files Changed:** `assets/cases/act2_neon_transit.json`, `assets/cases/act2_full_chapters.json`, `test/data/act2_story_arc_test.dart`, `docs/GEMINI_GOAL_PROGRESS.md`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/data/act2_story_arc_test.dart test/cases_act2_test.dart test/data/case_content_validator_test.dart` (`7 tests passed!`).
- **Remaining Issues:** None.
- **Next Task:** G09 — Act III, Chapters 11–15.

### Checkpoint G09 — Act III, Chapters 11–15
- **Task:** G09 — Act III, Chapters 11–15 (`DONE`)
- **Objective:** Upgrade Act III (`assets/cases/act3_broadcast_tower.json` and `assets/cases/act3_full_chapters.json`) across Chapters 11–15 (`act3_relay_antenna_11` through `act3_prosecutor_office_15`) with v2 narrative beats, choices, cross-chapter callbacks, evidence outputs, and Act IV handoff.
- **Decisions Made:**
  - Added 2549 cement-truck rifle smuggling relay beats (`ev_ch11_cement_weapons_relay`, `ev_ch11_cement_convoy_dispatch`) in Ch. 11.
  - Added `chalong_broadcast_response` choice (`corroborate_vest_clue_first` vs. `publish_raw_stream_immediately`) and `ev_ch12_chalong_broadcast` / `ev_ch12_hidden_vest_clue` in Ch. 12.
  - Added Ch. 12 broadcast callbacks (`ch13_callback_quiet_entry` vs. `ch13_callback_high_alert`) and `ev_ch13_toxicology_forgery` / `ev_ch13_toxicology_chain` in Ch. 13.
  - Added `red_notice_source_choice` (`protect_whistleblower_officer` vs. `seize_notice_copy_aggressively`) and `ev_ch14_red_notice` / `ev_ch14_deletion_order` in Ch. 14.
  - Added hostage crisis ultimatum (`ev_ch15_drop_order_threat`), Ch. 12/14 callbacks, and `unlockChapter(act4_temple_gate_16)` in Ch. 15.
- **Files Changed:** `assets/cases/act3_broadcast_tower.json`, `assets/cases/act3_full_chapters.json`, `test/data/act3_story_arc_test.dart`, `docs/GEMINI_GOAL_PROGRESS.md`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/data/act3_story_arc_test.dart test/cases_act3_test.dart test/data/case_content_validator_test.dart` (`9 tests passed!`).
- **Remaining Issues:** None.
- **Next Task:** G10 — Act IV and ending variations.

### Checkpoint G10 — Act IV and Ending Variations
- **Task:** G10 — Act IV and ending variations (`DONE`)
- **Objective:** Upgrade Act IV (`assets/cases/act4_wat_molilok.json` and `assets/cases/act4_full_chapters.json`) across Chapters 16–20 (`act4_temple_gate_16` through `act4_criminal_court_20`), implement deterministic multi-tier ending evaluation (`EndingTier`, `CampaignEndingSummary`, `StoryEngine.evaluateCampaignEnding`), and verify save/restore at Chapter 20.
- **Decisions Made:**
  - Added Wat Molilok 2549 Donor Stele beats (`ev_ch16_donor_stele`) and Ch. 14 Lt. Somsak callback in Ch. 16.
  - Added Abbot's Silent Karant Ledger (`ev_ch17_karant_ledger`) and Ch. 1 Somchai carbon-paper callback in Ch. 17.
  - Added `bell_tower_rescue_tactic` choice (`breach_for_hostage_immediately` vs. `secure_ledger_and_radio_first`) and `ev_ch18_guard_phuan_code` / `ev_ch18_hostage_testimony` in Ch. 18.
  - Added `pier_showdown_resolution` choice (`detain_with_corroborated_dossier` vs. `immediate_tactical_arrest`) and `ev_ch19_forged_passport` / `ev_ch19_pier_tea_money` / `ev_ch19_article157_charge` in Ch. 19.
  - Added Chapter 20 Final Verdict (`ev_ch20_final_verdict`), conditional ending beats, and deterministic `evaluateCampaignEnding` resolving to `EndingTier.strongEvidence`, `EndingTier.compromisedJustice`, or `EndingTier.exposedPartialAccountability`.
  - Fixed async save serialization ordering in `StoryProgressRepository.save` so rapid sequential updates always persist the latest `_cachedState`.
- **Files Changed:** `assets/cases/act4_wat_molilok.json`, `assets/cases/act4_full_chapters.json`, `lib/services/story_engine.dart`, `lib/ui/view_models/investigation_view_model.dart`, `lib/services/story_progress_repository.dart`, `test/data/act4_and_endings_test.dart`, `docs/GEMINI_GOAL_PROGRESS.md`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/data/act4_and_endings_test.dart test/cases_act4_test.dart test/data/case_content_validator_test.dart` (`7 tests passed!`).
- **Remaining Issues:** None.
- **Next Task:** G11 — Thai-language content audit and SRS.

### Checkpoint G11 — Thai-Language Content Audit and SRS
- **Task:** G11 — Thai-language content audit and SRS (`DONE`)
- **Objective:** Audit all 35 Thai puzzles and 83 tokens across the 20 chapters without fabricating unverified linguistic data, and redesign `SrsCasebookService` so vocabulary consultation is non-destructive to learned mastery.
- **Decisions Made:**
  - Documented all 20 chapters, 35 puzzles, and 83 tokens in `docs/THAI_CONTENT_AUDIT.md`, clearly separating the 29 `MACHINE_VALIDATED` tokens from the 54 `NEEDS_THAI_REVIEW` tokens.
  - Updated `SrsCasebookService` (`lib/services/srs_casebook_service.dart`) with `consultationCount` and `recordHelpfulLookup()`, and made `recordCasebookPeek()` non-destructive to `repetitions`, `easeFactor`, and `inkOpacity` while still scheduling near-term review (`srsInterval = 1`).
- **Files Changed:** `docs/THAI_CONTENT_AUDIT.md`, `lib/services/srs_casebook_service.dart`, `test/srs_casebook_test.dart`, `docs/GEMINI_GOAL_PROGRESS.md`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test test/srs_casebook_test.dart test/ui/casebook_and_interception_test.dart` (`8 tests passed!`).
- **Remaining Issues:** 54 tokens remain flagged `NEEDS_THAI_REVIEW` for human native-speaker syllable/tone annotation.
- **Next Task:** G12 — Release audit.

### Checkpoint G12 — Release Audit
- **Task:** G12 — Release audit (`DONE`)
- **Objective:** Perform the eight-dimension release audit (`docs/RELEASE_AUDIT.md`), verify `flutter analyze` and the full `flutter test` suite across the entire repository, and finalize all `G00`–`G12` status tables.
- **Decisions Made:**
  - Authored `docs/RELEASE_AUDIT.md` covering narrative coherence & endings, v1->v2 migration & save/restore, chapter graph & `CaseContentValidator`, Thai review status (`docs/THAI_CONTENT_AUDIT.md`), EN/SK localization, UI/UX & `320x640` portrait ergonomics, puzzle & non-destructive SRS regression checks, and offline/backup behavior.
  - Updated `test/data/story_schema_v2_test.dart` so its legacy v1 comparison fixture uses an explicit v1 JSON fixture after `act1_night_market.json` was upgraded to v2.
- **Files Changed:** `docs/RELEASE_AUDIT.md`, `test/data/story_schema_v2_test.dart`, `docs/GEMINI_GOAL_PROGRESS.md`, `docs/GEMINI_EXECUTION_BACKLOG.md`, `spaceless-syndicate-gemini-goal.md`, `spaceless-syndicate-gemini-backlog.md`.
- **Verification:** `flutter analyze` (`No issues found!`) and full `flutter test` (`159 tests passed!`).
- **Remaining Issues (Human Sign-Off Only):**
  1. `NEEDS_THAI_REVIEW`: 54 tokens across Act I (Ch. 2–4), Act III (Ch. 11–15), and Act IV (Ch. 16–20) + 6 puzzle orthography/slang items documented in `docs/THAI_CONTENT_AUDIT.md`.
  2. `NEEDS_LEGAL_CULTURAL_REVIEW`: Real-case parallels in Chapters 1–20 documented in `docs/story/CANON_DECISIONS.md` and `docs/RELEASE_AUDIT.md`.
- **Next Action:** Goal G00–G12 complete (`<!-- GOAL_COMPLETE -->`).
