import 'dart:convert';
import '../../data/models/specialist_profile.dart';
import '../../services/srs_casebook_service.dart';

class CloudBackupModel {
  final Set<int> unlockedActs;
  final Set<String> solvedHotspotIds;
  final SpecialistType activeSpecialist;
  final List<CasebookWordEntry> casebookEntries;
  final String appLanguage;
  final bool hasSeenTutorialV1;
  final DateTime timestamp;
  final int schemaVersion;

  CloudBackupModel({
    required this.unlockedActs,
    required this.solvedHotspotIds,
    required this.activeSpecialist,
    required this.casebookEntries,
    required this.appLanguage,
    required this.hasSeenTutorialV1,
    required this.timestamp,
    this.schemaVersion = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'unlockedActs': unlockedActs.toList(),
      'solvedHotspotIds': solvedHotspotIds.toList(),
      'activeSpecialist': activeSpecialist.name,
      'casebookEntries': casebookEntries.map((e) => e.toJson()).toList(),
      'appLanguage': appLanguage,
      'hasSeenTutorialV1': hasSeenTutorialV1,
      'timestamp': timestamp.toIso8601String(),
      'schemaVersion': schemaVersion,
    };
  }

  factory CloudBackupModel.fromJson(Map<String, dynamic> json) {
    return CloudBackupModel(
      unlockedActs: (json['unlockedActs'] as List?)?.map((e) => e as int).toSet() ?? {1},
      solvedHotspotIds: (json['solvedHotspotIds'] as List?)?.map((e) => e.toString()).toSet() ?? {},
      activeSpecialist: SpecialistType.values.firstWhere(
        (e) => e.name == json['activeSpecialist'],
        orElse: () => SpecialistType.CRYPTOGRAPHER,
      ),
      casebookEntries: (json['casebookEntries'] as List?)
              ?.map((e) => CasebookWordEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      appLanguage: json['appLanguage'] as String? ?? 'en',
      hasSeenTutorialV1: json['hasSeenTutorialV1'] as bool? ?? false,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      schemaVersion: json['schemaVersion'] as int? ?? 1,
    );
  }
}
