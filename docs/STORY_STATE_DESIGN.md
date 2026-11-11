# Story-State Domain Model & Schema v2 Save-Migration Design (G02)

**Status:** Approved for Implementation (Phase 2 / G02)  
**Scope:** `lib/data/models/story_state_models.dart`, `lib/services/story_progress_repository.dart`, `lib/models/cloud_backup_model.dart`, `test/data/story_state_migration_test.dart`.

---

## 1. Design Goals & Non-Goals

1. **Authoritative Narrative State:** Persist campaign progress (`currentAct`, `currentChapterId`, `unlockedChapterIds`, `completedChapterIds`, `solvedClueIds`, `storyFlags`, `evidence`, `relationshipScores`, `syndicateHeat`, `choiceHistory`) independently from UI widget state and independently from `SrsCasebookService`.
2. **Strict Backward Compatibility:**
   - Existing `CloudBackupModel` v1 JSON payloads (`schemaVersion: 1`) must load without loss of `unlockedActs`, `solvedHotspotIds`, `activeSpecialist`, `casebookEntries`, `appLanguage`, or `hasSeenTutorialV1`.
   - `CloudBackupModel.migrateToV2()` upgrades a v1 backup to `schemaVersion: 2` by deriving initial `StoryState` from `unlockedActs` and `solvedHotspotIds` while retaining all v1 fields intact.
3. **Corrupt Input Safety:** Local persistence (`StoryProgressRepository`) and `CloudBackupModel.tryParseJson` never overwrite valid existing local state when handed malformed JSON or out-of-range values.

---

## 2. Dart Type Sketches (`lib/data/models/story_state_models.dart`)

```dart
enum EvidenceReliability {
  unverified,
  corroborated,
  disputed,
  invalidated;
}

enum EvidenceEpistemicCategory {
  known,
  inferred,
  uncertain;
}

@immutable
class EvidenceRecord {
  final String evidenceId;
  final String sourceSceneId;
  final String sourceHotspotId;
  final String titleEn;
  final String titleSk;
  final String summaryEn;
  final String summarySk;
  final EvidenceReliability reliability;
  final EvidenceEpistemicCategory category;
  final List<String> relatedCharacters;
  final List<String> relatedEvidenceIds;
  final bool interpretedCorrectly;
}

@immutable
class ChoiceRecord {
  final String choiceId;
  final String optionId;
  final String chapterId;
  final DateTime committedAt;
}

@immutable
class StoryState {
  static const int currentSchemaVersion = 2;
  static const int minHeat = 0;
  static const int maxHeat = 100;
  static const int minRelationship = -10;
  static const int maxRelationship = 10;

  final int schemaVersion;
  final String campaignId;
  final int currentAct;
  final String currentChapterId;
  final Set<String> unlockedChapterIds;
  final Set<String> completedChapterIds;
  final Set<String> solvedClueIds;
  final Map<String, Object> storyFlags; // bool, int, double, String
  final Map<String, EvidenceRecord> evidence;
  final Map<String, int> relationshipScores;
  final int syndicateHeat; // clamped 0..100
  final List<ChoiceRecord> choiceHistory;
  final DateTime lastUpdatedAt;
}
```

---

## 3. Serialization Shape & Schema v1 -> v2 Migration Rules

### 3.1 `CloudBackupModel` v2 JSON Shape
```json
{
  "schemaVersion": 2,
  "unlockedActs": [1, 2],
  "solvedHotspotIds": ["neon_sign_forgery", "witness_somchai_dialogue"],
  "activeSpecialist": "CRYPTOGRAPHER",
  "casebookEntries": [],
  "appLanguage": "en",
  "hasSeenTutorialV1": true,
  "timestamp": "2026-11-11T12:00:00.000Z",
  "storyState": {
    "schemaVersion": 2,
    "campaignId": "echoes_of_bangkok_s1",
    "currentAct": 1,
    "currentChapterId": "act1_market_stall_01",
    "unlockedChapterIds": ["act1_market_stall_01"],
    "completedChapterIds": [],
    "solvedClueIds": ["neon_sign_forgery", "witness_somchai_dialogue"],
    "storyFlags": {},
    "evidence": {},
    "relationshipScores": {},
    "syndicateHeat": 0,
    "choiceHistory": [],
    "lastUpdatedAt": "2026-11-11T12:00:00.000Z"
  }
}
```

### 3.2 Migration Rules (`StoryState.fromLegacyV1` & `CloudBackupModel.migrateToV2`)
1. **Act-to-Entry-Chapter Mapping:**
   - Act 1 -> `act1_market_stall_01`
   - Act 2 -> `act2_station_concourse`
   - Act 3 -> `act3_relay_antenna_11`
   - Act 4 -> `act4_temple_gate_16`
2. When migrating a v1 backup (`schemaVersion == 1` or `storyState == null`):
   - `unlockedActs` is preserved. If empty, defaults to `{1}`.
   - `currentAct` is set to the highest unlocked act in `1..4` (default `1`).
   - `unlockedChapterIds` always contains `'act1_market_stall_01'` plus the entry chapter ID of every unlocked act in `unlockedActs`.
   - `solvedClueIds` is initialized with all IDs from `solvedHotspotIds`.
   - `storyFlags`, `evidence`, `relationshipScores`, and `choiceHistory` initialize empty; `syndicateHeat` initializes to `0`.
   - Every existing v1 field (`unlockedActs`, `solvedHotspotIds`, `activeSpecialist`, `casebookEntries`, `appLanguage`, `hasSeenTutorialV1`, `timestamp`) is preserved verbatim.

### 3.3 Edge Cases & Corrupt Input Handling
- **Out-of-bounds values:** `syndicateHeat` is clamped to `0..100`; `relationshipScores` values are clamped to `-10..10`.
- **Missing/unknown optional fields:** Unknown JSON keys are ignored; missing optional collections default to empty immutable collections; unknown `EvidenceReliability` values fallback to `EvidenceReliability.unverified`.
- **Corrupt JSON / non-map payload in `StoryProgressRepository`:** If a load or import encounters corrupt JSON, `StoryProgressRepository` returns the previously persisted valid `StoryState` (or `StoryState.initial()` if none exists) and never overwrites the valid stored state in `SharedPreferences`.

---

## 4. Testing Matrix (`test/data/story_state_migration_test.dart`)

| Test Case | Expected Outcome |
|---|---|
| Load existing schema v1 `CloudBackupModel` | Preserves `schemaVersion: 1` and all v1 fields; `effectiveStoryState` derives valid v2 `StoryState`. |
| `migrateToV2()` on v1 backup | Produces `schemaVersion: 2` with populated `storyState`, preserving `unlockedActs`, `solvedHotspotIds`, `activeSpecialist`, `casebookEntries`, `appLanguage`, `hasSeenTutorialV1`. |
| Schema v2 round-trip (`toJson` -> `fromJson`) | Preserves all flags, evidence reliability/provenance, bounded relationships, bounded heat, choice history, and v1 fields. |
| Missing/unknown optional fields | Safely defaults missing collections, ignores unknown keys, falls back unknown enum strings to `unverified`. |
| Corrupt input handling in `StoryProgressRepository` | Rejects malformed JSON/corrupt payloads without wiping valid previously saved local `StoryState`. |
