# Content Schema v2 & Legacy Adapter Authoring Guide (G03)

**Status:** Implemented & Tested (Phase 3 / G03)  
**Core Models:** [`lib/data/models/story_schema_v2.dart`](../lib/data/models/story_schema_v2.dart), [`lib/data/models/case_models.dart`](../lib/data/models/case_models.dart)  
**Chapter 1 v2 Fixture:** [`assets/cases/v2/ch01_rice_stall_v2.json`](../assets/cases/v2/ch01_rice_stall_v2.json)

---

## 1. Schema Version & Unified Boundary

- **Schema Version:** `schemaVersion: 2`
- **Unified Model Boundary:**
  - Every `CaseNode` loaded through `CaseRepository` provides `node.toChapterDefinition(act: caseFile.act)`.
  - Legacy v1 nodes (`act1_night_market.json` through `act4_wat_molilok.json`) are automatically adapted via `ChapterDefinition.fromCaseNode(node)`, wrapping `introText`/`introTextSk` into `openingBeats` and `outroText`/`outroTextSk` into `closingBeats`.
  - Schema v2 chapters (either standalone JSON files loaded via `CaseRepository.loadChapterDefinition(...)` / `CaseRepository.loadFromString(...)` or v2-enriched node objects inside `nodes: [...]`) parse full `openingBeats`, `dialogueBeats`, `closingBeats`, `choices`, `evidenceOutputs`, `learningObjectives`, `unlockConditions`, and `completionEffects`.

---

## 2. Closed Declarative Condition & Effect Vocabulary

JSON content is strictly declarative and **never executes arbitrary Dart code**. Unknown condition or effect types throw `StorySchemaException` during strict parsing (`strict: true`) and are rejected by `CaseContentValidator`.

### 2.1 Supported `StoryConditionType` Values
| Type | Target / Parameters | Evaluation Rule |
|---|---|---|
| `flagEquals` | `targetId` (`flag`), `value` | `storyState.flagValue(targetId) == value` |
| `flagExists` | `targetId` (`flag`) | `storyState.hasFlag(targetId)` |
| `evidenceStatus` | `targetId` (`evidenceId`), `value` (`reliability`) | `storyState.evidence[targetId]?.reliability.name == value` |
| `relationshipAtLeast` | `targetId` (`characterId`), `threshold` (`min`) | `storyState.relationshipWith(targetId) >= threshold` |
| `heatAtMost` | `threshold` (`max`) | `storyState.syndicateHeat <= threshold` |
| `chapterCompleted` | `targetId` (`chapterId`) | `storyState.completedChapterIds.contains(targetId)` |
| `clueSolved` | `targetId` (`clueId`) | `storyState.solvedClueIds.contains(targetId)` |

### 2.2 Supported `StoryEffectType` Values
| Type | Target / Parameters | Mutation Rule |
|---|---|---|
| `setFlag` | `targetId` (`flag`), `value` | Sets `storyFlags[targetId] = value` |
| `addEvidence` | `targetId` (`evidenceId`), optional `evidence` object | Adds or merges `EvidenceRecord` into `storyState.evidence` |
| `updateEvidenceStatus` | `targetId` (`evidenceId`), `value` (`reliability`) | Updates `reliability` of `evidenceId` |
| `adjustRelationship` | `targetId` (`characterId`), `amount` | Adds `amount` to `relationshipScores[targetId]`, clamped to `-10..10` |
| `adjustHeat` | `amount` | Adds `amount` to `syndicateHeat`, clamped to `0..100` |
| `unlockChapter` | `targetId` (`chapterId`) | Adds `targetId` to `unlockedChapterIds` |
| `completeChapter` | `targetId` (`chapterId`) | Adds `targetId` to `completedChapterIds` |

---

## 3. Localization & Thai Quality Rules

- Use `LocalizedText` (`{ "en": "...", "sk": "..." }`) for titles, beat text, speaker labels, choice prompts, option labels, and staged hints.
- Keep Thai source strings (`thaiText`, `rawContinuousThai`, `corruptedFontText`, `rawSlangPair`) distinct from localized EN/SK strings.
- Mark unreviewed Thai linguistic content with `"contentReview": { "status": "needsThaiReview" }`. Never fabricate phonetic or syllable analyses to satisfy optional fields.
