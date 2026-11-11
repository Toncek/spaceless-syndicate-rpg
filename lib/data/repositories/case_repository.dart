import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/case_models.dart';
import '../models/story_schema_v2.dart';

class CaseRepository {
  final AssetBundle? bundle;

  CaseRepository({this.bundle});

  /// Loads a CaseFile from JSON string directly (useful for tests or custom loaders).
  /// Supports both multi-chapter CaseFile JSON (v1 or v2) and standalone v2 ChapterDefinition JSON.
  CaseFile loadFromString(String jsonString) {
    final Map<String, dynamic> data = json.decode(jsonString) as Map<String, dynamic>;
    return CaseFile.fromJson(data);
  }

  /// Loads a ChapterDefinition (v2 or adapted v1 node) from JSON string.
  ChapterDefinition loadChapterDefinitionFromString(
    String jsonString, {
    bool strict = true,
  }) {
    final Map<String, dynamic> data =
        json.decode(jsonString) as Map<String, dynamic>;
    if (data['nodes'] is List && (data['nodes'] as List).isNotEmpty) {
      final firstNode = CaseNode.fromJson(
        (data['nodes'] as List).first as Map<String, dynamic>,
        defaultAct: (data['act'] as num?)?.toInt() ?? 1,
        strictV2: strict,
      );
      return firstNode.toChapterDefinition(
        act: (data['act'] as num?)?.toInt() ?? 1,
      );
    }
    return ChapterDefinition.fromJson(data, strict: strict);
  }

  /// Loads a CaseFile from assets.
  Future<CaseFile> loadCase(String assetPath) async {
    final activeBundle = bundle ?? rootBundle;
    final jsonString = await activeBundle.loadString(assetPath);
    return loadFromString(jsonString);
  }

  /// Loads a ChapterDefinition from assets.
  Future<ChapterDefinition> loadChapterDefinition(
    String assetPath, {
    bool strict = true,
  }) async {
    final activeBundle = bundle ?? rootBundle;
    final jsonString = await activeBundle.loadString(assetPath);
    return loadChapterDefinitionFromString(jsonString, strict: strict);
  }

  /// Helper to load Act 1 Night Market default case.
  Future<CaseFile> loadAct1NightMarket() async {
    return loadCase('assets/cases/act1_night_market.json');
  }

  /// Helper to load Act 2 Neon Transit case.
  Future<CaseFile> loadAct2NeonTransit() async {
    return loadCase('assets/cases/act2_neon_transit.json');
  }

  /// Helper to load Act 3 Broadcast Tower case.
  Future<CaseFile> loadAct3BroadcastTower() async {
    return loadCase('assets/cases/act3_broadcast_tower.json');
  }

  /// Helper to load Act 4 Wat Molilok case.
  Future<CaseFile> loadAct4WatMolilok() async {
    return loadCase('assets/cases/act4_wat_molilok.json');
  }
}
