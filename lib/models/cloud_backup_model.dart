import 'dart:convert';
import '../data/models/specialist_profile.dart';
import '../data/models/story_state_models.dart';
import '../services/srs_casebook_service.dart';

class CloudBackupModel {
  static const int currentSchemaVersion = 2;

  final Set<int> unlockedActs;
  final Set<String> solvedHotspotIds;
  final SpecialistType activeSpecialist;
  final List<CasebookWordEntry> casebookEntries;
  final String appLanguage;
  final bool hasSeenTutorialV1;
  final DateTime timestamp;
  final int schemaVersion;
  final StoryState? storyState;

  CloudBackupModel({
    required this.unlockedActs,
    required this.solvedHotspotIds,
    required this.activeSpecialist,
    required this.casebookEntries,
    required this.appLanguage,
    required this.hasSeenTutorialV1,
    required this.timestamp,
    int? schemaVersion,
    this.storyState,
  }) : schemaVersion = schemaVersion ?? (storyState != null ? currentSchemaVersion : 1);

  /// Returns the explicit v2 `storyState` if present, or derives a migrated
  /// `StoryState` from the v1 fields (`unlockedActs`, `solvedHotspotIds`).
  StoryState get effectiveStoryState {
    if (storyState != null) {
      return storyState!;
    }
    return StoryState.fromLegacyV1(
      unlockedActs: unlockedActs,
      solvedHotspotIds: solvedHotspotIds,
      timestamp: timestamp,
    );
  }

  /// Backwards-compatible migration from schema v1 -> v2 that preserves every
  /// existing v1 field and safely initializes `storyState`.
  CloudBackupModel migrateToV2() {
    if (schemaVersion >= currentSchemaVersion && storyState != null) {
      return this;
    }
    return CloudBackupModel(
      unlockedActs: Set<int>.from(unlockedActs),
      solvedHotspotIds: Set<String>.from(solvedHotspotIds),
      activeSpecialist: activeSpecialist,
      casebookEntries: List<CasebookWordEntry>.from(casebookEntries),
      appLanguage: appLanguage,
      hasSeenTutorialV1: hasSeenTutorialV1,
      timestamp: timestamp,
      schemaVersion: currentSchemaVersion,
      storyState: effectiveStoryState,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'unlockedActs': unlockedActs.toList(),
      'solvedHotspotIds': solvedHotspotIds.toList(),
      'activeSpecialist': activeSpecialist.name,
      'casebookEntries': casebookEntries.map((e) => e.toJson()).toList(),
      'appLanguage': appLanguage,
      'hasSeenTutorialV1': hasSeenTutorialV1,
      'timestamp': timestamp.toIso8601String(),
      'schemaVersion': schemaVersion,
    };
    if (storyState != null) {
      map['storyState'] = storyState!.toJson();
    } else if (schemaVersion >= currentSchemaVersion) {
      map['storyState'] = effectiveStoryState.toJson();
    }
    return map;
  }

  factory CloudBackupModel.fromJson(Map<String, dynamic> json) {
    final rawActs = json['unlockedActs'];
    final parsedActs = <int>{};
    if (rawActs is List) {
      for (final item in rawActs) {
        if (item is num) {
          parsedActs.add(item.toInt());
        } else if (item != null) {
          final parsed = int.tryParse(item.toString());
          if (parsed != null) parsedActs.add(parsed);
        }
      }
    }
    if (parsedActs.isEmpty) {
      parsedActs.add(1);
    }

    final rawHotspots = json['solvedHotspotIds'];
    final parsedHotspots = <String>{};
    if (rawHotspots is List) {
      for (final item in rawHotspots) {
        if (item != null && item.toString().trim().isNotEmpty) {
          parsedHotspots.add(item.toString());
        }
      }
    }

    final rawEntries = json['casebookEntries'];
    final parsedEntries = <CasebookWordEntry>[];
    if (rawEntries is List) {
      for (final item in rawEntries) {
        if (item is Map<String, dynamic>) {
          parsedEntries.add(CasebookWordEntry.fromJson(item));
        }
      }
    }

    final tsRaw = json['timestamp']?.toString();
    final parsedTimestamp =
        (tsRaw != null ? DateTime.tryParse(tsRaw) : null) ?? DateTime.now();

    final parsedSchemaVersion = (json['schemaVersion'] as num?)?.toInt() ?? 1;

    StoryState? parsedStoryState;
    final rawStoryState = json['storyState'];
    if (rawStoryState is Map<String, dynamic>) {
      parsedStoryState = StoryState.fromJson(rawStoryState);
    } else if (parsedSchemaVersion >= currentSchemaVersion) {
      parsedStoryState = StoryState.fromLegacyV1(
        unlockedActs: parsedActs,
        solvedHotspotIds: parsedHotspots,
        timestamp: parsedTimestamp,
      );
    }

    return CloudBackupModel(
      unlockedActs: parsedActs,
      solvedHotspotIds: parsedHotspots,
      activeSpecialist: SpecialistType.values.firstWhere(
        (e) => e.name == json['activeSpecialist'],
        orElse: () => SpecialistType.CRYPTOGRAPHER,
      ),
      casebookEntries: parsedEntries,
      appLanguage: json['appLanguage'] as String? ?? 'en',
      hasSeenTutorialV1: json['hasSeenTutorialV1'] as bool? ?? false,
      timestamp: parsedTimestamp,
      schemaVersion: parsedSchemaVersion,
      storyState: parsedStoryState,
    );
  }

  /// Safely parses a JSON string into a `CloudBackupModel`, returning `null`
  /// on corrupt input instead of throwing or wiping existing local state.
  static CloudBackupModel? tryParseJson(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return null;
      return CloudBackupModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }
}
