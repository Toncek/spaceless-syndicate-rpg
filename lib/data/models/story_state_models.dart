import 'package:flutter/foundation.dart';

enum EvidenceReliability {
  unverified,
  corroborated,
  disputed,
  invalidated;

  static EvidenceReliability fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final val in EvidenceReliability.values) {
      if (val.name.toLowerCase() == normalized) {
        return val;
      }
    }
    return EvidenceReliability.unverified;
  }
}

enum EvidenceEpistemicCategory {
  known,
  inferred,
  uncertain;

  static EvidenceEpistemicCategory fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final val in EvidenceEpistemicCategory.values) {
      if (val.name.toLowerCase() == normalized) {
        return val;
      }
    }
    return EvidenceEpistemicCategory.uncertain;
  }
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

  const EvidenceRecord({
    required this.evidenceId,
    required this.sourceSceneId,
    this.sourceHotspotId = '',
    this.titleEn = '',
    this.titleSk = '',
    this.summaryEn = '',
    this.summarySk = '',
    this.reliability = EvidenceReliability.unverified,
    this.category = EvidenceEpistemicCategory.uncertain,
    this.relatedCharacters = const [],
    this.relatedEvidenceIds = const [],
    this.interpretedCorrectly = true,
  });

  String titleFor(String lang) {
    if (lang == 'sk' && titleSk.isNotEmpty) return titleSk;
    return titleEn;
  }

  String summaryFor(String lang) {
    if (lang == 'sk' && summarySk.isNotEmpty) return summarySk;
    return summaryEn;
  }

  EvidenceRecord copyWith({
    String? sourceSceneId,
    String? sourceHotspotId,
    String? titleEn,
    String? titleSk,
    String? summaryEn,
    String? summarySk,
    EvidenceReliability? reliability,
    EvidenceEpistemicCategory? category,
    List<String>? relatedCharacters,
    List<String>? relatedEvidenceIds,
    bool? interpretedCorrectly,
  }) {
    return EvidenceRecord(
      evidenceId: evidenceId,
      sourceSceneId: sourceSceneId ?? this.sourceSceneId,
      sourceHotspotId: sourceHotspotId ?? this.sourceHotspotId,
      titleEn: titleEn ?? this.titleEn,
      titleSk: titleSk ?? this.titleSk,
      summaryEn: summaryEn ?? this.summaryEn,
      summarySk: summarySk ?? this.summarySk,
      reliability: reliability ?? this.reliability,
      category: category ?? this.category,
      relatedCharacters: relatedCharacters ?? this.relatedCharacters,
      relatedEvidenceIds: relatedEvidenceIds ?? this.relatedEvidenceIds,
      interpretedCorrectly: interpretedCorrectly ?? this.interpretedCorrectly,
    );
  }

  Map<String, dynamic> toJson() => {
        'evidenceId': evidenceId,
        'sourceSceneId': sourceSceneId,
        'sourceHotspotId': sourceHotspotId,
        'titleEn': titleEn,
        'titleSk': titleSk,
        'summaryEn': summaryEn,
        'summarySk': summarySk,
        'reliability': reliability.name,
        'category': category.name,
        'relatedCharacters': relatedCharacters,
        'relatedEvidenceIds': relatedEvidenceIds,
        'interpretedCorrectly': interpretedCorrectly,
      };

  factory EvidenceRecord.fromJson(Map<String, dynamic> json) {
    final titleObj = json['title'];
    final summaryObj = json['summary'];
    final titleEn = titleObj is Map<String, dynamic>
        ? (titleObj['en'] ?? '').toString()
        : (json['titleEn'] ?? json['title'] ?? '').toString();
    final titleSk = titleObj is Map<String, dynamic>
        ? (titleObj['sk'] ?? '').toString()
        : (json['titleSk'] ?? '').toString();
    final summaryEn = summaryObj is Map<String, dynamic>
        ? (summaryObj['en'] ?? '').toString()
        : (json['summaryEn'] ?? json['summary'] ?? '').toString();
    final summarySk = summaryObj is Map<String, dynamic>
        ? (summaryObj['sk'] ?? '').toString()
        : (json['summarySk'] ?? '').toString();

    return EvidenceRecord(
      evidenceId: (json['evidenceId'] ?? json['id'] ?? '').toString(),
      sourceSceneId: (json['sourceSceneId'] ?? '').toString(),
      sourceHotspotId: (json['sourceHotspotId'] ?? '').toString(),
      titleEn: titleEn,
      titleSk: titleSk,
      summaryEn: summaryEn,
      summarySk: summarySk,
      reliability:
          EvidenceReliability.fromString(json['reliability']?.toString()),
      category:
          EvidenceEpistemicCategory.fromString(json['category']?.toString()),
      relatedCharacters: (json['relatedCharacters'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      relatedEvidenceIds: (json['relatedEvidenceIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      interpretedCorrectly: json['interpretedCorrectly'] as bool? ?? true,
    );
  }
}

@immutable
class ChoiceRecord {
  final String choiceId;
  final String optionId;
  final String chapterId;
  final DateTime committedAt;

  const ChoiceRecord({
    required this.choiceId,
    required this.optionId,
    required this.chapterId,
    required this.committedAt,
  });

  Map<String, dynamic> toJson() => {
        'choiceId': choiceId,
        'optionId': optionId,
        'chapterId': chapterId,
        'committedAt': committedAt.toIso8601String(),
      };

  factory ChoiceRecord.fromJson(Map<String, dynamic> json) {
    final tsRaw = json['committedAt']?.toString();
    final parsedTs =
        (tsRaw != null ? DateTime.tryParse(tsRaw) : null) ?? DateTime.utc(2026);
    return ChoiceRecord(
      choiceId: (json['choiceId'] ?? '').toString(),
      optionId: (json['optionId'] ?? '').toString(),
      chapterId: (json['chapterId'] ?? '').toString(),
      committedAt: parsedTs,
    );
  }
}

@immutable
class StoryState {
  static const int currentSchemaVersion = 2;
  static const String defaultCampaignId = 'echoes_of_bangkok_s1';
  static const String defaultEntryChapterId = 'act1_market_stall_01';
  static const int minHeat = 0;
  static const int maxHeat = 100;
  static const int minRelationship = -10;
  static const int maxRelationship = 10;

  static const Map<int, String> actEntryChapterMap = {
    1: 'act1_market_stall_01',
    2: 'act2_station_concourse',
    3: 'act3_relay_antenna_11',
    4: 'act4_temple_gate_16',
  };

  final int schemaVersion;
  final String campaignId;
  final int currentAct;
  final String currentChapterId;
  final Set<String> unlockedChapterIds;
  final Set<String> completedChapterIds;
  final Set<String> solvedClueIds;
  final Map<String, Object> storyFlags;
  final Map<String, EvidenceRecord> evidence;
  final Map<String, int> relationshipScores;
  final int syndicateHeat;
  final List<ChoiceRecord> choiceHistory;
  final DateTime lastUpdatedAt;

  StoryState({
    this.schemaVersion = currentSchemaVersion,
    this.campaignId = defaultCampaignId,
    this.currentAct = 1,
    this.currentChapterId = defaultEntryChapterId,
    Set<String>? unlockedChapterIds,
    Set<String>? completedChapterIds,
    Set<String>? solvedClueIds,
    Map<String, Object>? storyFlags,
    Map<String, EvidenceRecord>? evidence,
    Map<String, int>? relationshipScores,
    int syndicateHeat = 0,
    List<ChoiceRecord>? choiceHistory,
    DateTime? lastUpdatedAt,
  })  : unlockedChapterIds = Set.unmodifiable(
          (unlockedChapterIds == null || unlockedChapterIds.isEmpty)
              ? const <String>{defaultEntryChapterId}
              : unlockedChapterIds,
        ),
        completedChapterIds =
            Set.unmodifiable(completedChapterIds ?? const <String>{}),
        solvedClueIds = Set.unmodifiable(solvedClueIds ?? const <String>{}),
        storyFlags = Map.unmodifiable(_sanitizeFlags(storyFlags)),
        evidence = Map.unmodifiable(evidence ?? const <String, EvidenceRecord>{}),
        relationshipScores =
            Map.unmodifiable(_sanitizeRelationships(relationshipScores)),
        syndicateHeat = syndicateHeat.clamp(minHeat, maxHeat),
        choiceHistory = List.unmodifiable(choiceHistory ?? const <ChoiceRecord>[]),
        lastUpdatedAt = lastUpdatedAt ?? DateTime.now();

  factory StoryState.initial({DateTime? now}) {
    return StoryState(
      lastUpdatedAt: now ?? DateTime.now(),
    );
  }

  /// Migrates legacy schema-version-1 progression fields into a valid v2 `StoryState`.
  factory StoryState.fromLegacyV1({
    required Set<int> unlockedActs,
    required Set<String> solvedHotspotIds,
    DateTime? timestamp,
  }) {
    final safeActs = unlockedActs
        .where((a) => a >= 1 && a <= 4)
        .toSet();
    if (safeActs.isEmpty) {
      safeActs.add(1);
    }
    final highestAct =
        safeActs.reduce((value, element) => value > element ? value : element);
    final unlockedChapters = <String>{defaultEntryChapterId};
    for (final act in safeActs) {
      final entryChapter = actEntryChapterMap[act];
      if (entryChapter != null) {
        unlockedChapters.add(entryChapter);
      }
    }
    final currentChapter =
        actEntryChapterMap[highestAct] ?? defaultEntryChapterId;

    return StoryState(
      schemaVersion: currentSchemaVersion,
      campaignId: defaultCampaignId,
      currentAct: highestAct,
      currentChapterId: currentChapter,
      unlockedChapterIds: unlockedChapters,
      completedChapterIds: const <String>{},
      solvedClueIds: Set<String>.from(solvedHotspotIds),
      lastUpdatedAt: timestamp ?? DateTime.now(),
    );
  }

  static Map<String, Object> _sanitizeFlags(Map<String, Object?>? raw) {
    if (raw == null || raw.isEmpty) return const <String, Object>{};
    final result = <String, Object>{};
    for (final entry in raw.entries) {
      final k = entry.key.trim();
      final v = entry.value;
      if (k.isEmpty || v == null) continue;
      if (v is bool || v is int || v is double || v is String) {
        result[k] = v;
      } else {
        result[k] = v.toString();
      }
    }
    return result;
  }

  static Map<String, int> _sanitizeRelationships(Map<String, int>? raw) {
    if (raw == null || raw.isEmpty) return const <String, int>{};
    final result = <String, int>{};
    for (final entry in raw.entries) {
      final k = entry.key.trim();
      if (k.isEmpty) continue;
      result[k] = entry.value.clamp(minRelationship, maxRelationship);
    }
    return result;
  }

  bool hasFlag(String key) => storyFlags.containsKey(key);

  Object? flagValue(String key) => storyFlags[key];

  int relationshipWith(String characterId) =>
      relationshipScores[characterId] ?? 0;

  bool isChoiceCommitted(String choiceId) =>
      choiceHistory.any((c) => c.choiceId == choiceId);

  String? selectedOptionFor(String choiceId) {
    for (final record in choiceHistory) {
      if (record.choiceId == choiceId) {
        return record.optionId;
      }
    }
    return null;
  }

  /// Derives the set of unlocked act numbers (1..4) compatible with `InvestigationViewModel`.
  Set<int> get derivedUnlockedActs {
    final acts = <int>{1, currentAct.clamp(1, 4)};
    for (final entry in actEntryChapterMap.entries) {
      if (unlockedChapterIds.contains(entry.value) ||
          completedChapterIds.contains(entry.value)) {
        acts.add(entry.key);
      }
    }
    return acts;
  }

  StoryState copyWith({
    int? schemaVersion,
    String? campaignId,
    int? currentAct,
    String? currentChapterId,
    Set<String>? unlockedChapterIds,
    Set<String>? completedChapterIds,
    Set<String>? solvedClueIds,
    Map<String, Object>? storyFlags,
    Map<String, EvidenceRecord>? evidence,
    Map<String, int>? relationshipScores,
    int? syndicateHeat,
    List<ChoiceRecord>? choiceHistory,
    DateTime? lastUpdatedAt,
  }) {
    return StoryState(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      campaignId: campaignId ?? this.campaignId,
      currentAct: (currentAct ?? this.currentAct).clamp(1, 4),
      currentChapterId: currentChapterId ?? this.currentChapterId,
      unlockedChapterIds: unlockedChapterIds ?? this.unlockedChapterIds,
      completedChapterIds: completedChapterIds ?? this.completedChapterIds,
      solvedClueIds: solvedClueIds ?? this.solvedClueIds,
      storyFlags: storyFlags ?? this.storyFlags,
      evidence: evidence ?? this.evidence,
      relationshipScores: relationshipScores ?? this.relationshipScores,
      syndicateHeat: syndicateHeat ?? this.syndicateHeat,
      choiceHistory: choiceHistory ?? this.choiceHistory,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'campaignId': campaignId,
        'currentAct': currentAct,
        'currentChapterId': currentChapterId,
        'unlockedChapterIds': unlockedChapterIds.toList(),
        'completedChapterIds': completedChapterIds.toList(),
        'solvedClueIds': solvedClueIds.toList(),
        'storyFlags': storyFlags,
        'evidence':
            evidence.map((key, value) => MapEntry(key, value.toJson())),
        'relationshipScores': relationshipScores,
        'syndicateHeat': syndicateHeat,
        'choiceHistory': choiceHistory.map((c) => c.toJson()).toList(),
        'lastUpdatedAt': lastUpdatedAt.toIso8601String(),
      };

  factory StoryState.fromJson(Map<String, dynamic> json) {
    final rawFlags = json['storyFlags'];
    final parsedFlags = <String, Object>{};
    if (rawFlags is Map) {
      for (final entry in rawFlags.entries) {
        final key = entry.key.toString().trim();
        final val = entry.value;
        if (key.isEmpty || val == null) continue;
        if (val is bool || val is int || val is double || val is String) {
          parsedFlags[key] = val;
        } else if (val is num) {
          parsedFlags[key] = val.toDouble();
        } else {
          parsedFlags[key] = val.toString();
        }
      }
    }

    final rawEvidence = json['evidence'];
    final parsedEvidence = <String, EvidenceRecord>{};
    if (rawEvidence is Map) {
      for (final entry in rawEvidence.entries) {
        if (entry.value is Map<String, dynamic>) {
          final rec =
              EvidenceRecord.fromJson(entry.value as Map<String, dynamic>);
          final id = rec.evidenceId.isNotEmpty
              ? rec.evidenceId
              : entry.key.toString();
          parsedEvidence[id] = rec;
        }
      }
    } else if (rawEvidence is List) {
      for (final item in rawEvidence) {
        if (item is Map<String, dynamic>) {
          final rec = EvidenceRecord.fromJson(item);
          if (rec.evidenceId.isNotEmpty) {
            parsedEvidence[rec.evidenceId] = rec;
          }
        }
      }
    }

    final rawRel = json['relationshipScores'];
    final parsedRel = <String, int>{};
    if (rawRel is Map) {
      for (final entry in rawRel.entries) {
        final key = entry.key.toString().trim();
        final val = entry.value;
        if (key.isNotEmpty && val is num) {
          parsedRel[key] = val.toInt().clamp(minRelationship, maxRelationship);
        }
      }
    }

    final rawChoices = json['choiceHistory'];
    final parsedChoices = <ChoiceRecord>[];
    if (rawChoices is List) {
      for (final item in rawChoices) {
        if (item is Map<String, dynamic>) {
          final rec = ChoiceRecord.fromJson(item);
          if (rec.choiceId.isNotEmpty && rec.optionId.isNotEmpty) {
            parsedChoices.add(rec);
          }
        }
      }
    }

    final rawUnlocked = (json['unlockedChapterIds'] as List<dynamic>?)
            ?.map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toSet() ??
        <String>{defaultEntryChapterId};

    final rawCompleted = (json['completedChapterIds'] as List<dynamic>?)
            ?.map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toSet() ??
        <String>{};

    final rawClues = (json['solvedClueIds'] as List<dynamic>?)
            ?.map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toSet() ??
        <String>{};

    final tsStr = json['lastUpdatedAt']?.toString();
    final parsedTs =
        (tsStr != null ? DateTime.tryParse(tsStr) : null) ?? DateTime.now();

    final actVal = ((json['currentAct'] as num?)?.toInt() ?? 1).clamp(1, 4);
    final chapterVal = (json['currentChapterId'] ?? '').toString().trim();
    final campaignVal = (json['campaignId'] ?? '').toString().trim();

    return StoryState(
      schemaVersion:
          (json['schemaVersion'] as num?)?.toInt() ?? currentSchemaVersion,
      campaignId: campaignVal.isEmpty ? defaultCampaignId : campaignVal,
      currentAct: actVal,
      currentChapterId:
          chapterVal.isEmpty ? defaultEntryChapterId : chapterVal,
      unlockedChapterIds: rawUnlocked,
      completedChapterIds: rawCompleted,
      solvedClueIds: rawClues,
      storyFlags: parsedFlags,
      evidence: parsedEvidence,
      relationshipScores: parsedRel,
      syndicateHeat: ((json['syndicateHeat'] as num?)?.toInt() ?? 0)
          .clamp(minHeat, maxHeat),
      choiceHistory: parsedChoices,
      lastUpdatedAt: parsedTs,
    );
  }
}
