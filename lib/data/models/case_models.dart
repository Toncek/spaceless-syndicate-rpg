import 'package:flutter/foundation.dart';
import 'specialist_profile.dart';
import 'syllable_breakdown.dart';

@immutable
class CaseFile {
  final String caseId;
  final int act;
  final String district;
  final int obecStage;
  final String title;
  final String titleSk;
  final List<CaseNode> nodes;

  const CaseFile({
    required this.caseId,
    required this.act,
    required this.district,
    required this.obecStage,
    required this.title,
    this.titleSk = '',
    required this.nodes,
  });

  factory CaseFile.fromJson(Map<String, dynamic> json) {
    return CaseFile(
      caseId: (json['caseId'] ?? '').toString(),
      act: (json['act'] as num?)?.toInt() ?? 1,
      district: (json['district'] ?? '').toString(),
      obecStage: (json['obecStage'] as num?)?.toInt() ?? 1,
      title: (json['title'] ?? '').toString(),
      titleSk: (json['titleSk'] ?? '').toString(),
      nodes: (json['nodes'] as List<dynamic>?)
              ?.map((n) => CaseNode.fromJson(n as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'caseId': caseId,
      'act': act,
      'district': district,
      'obecStage': obecStage,
      'title': title,
      'titleSk': titleSk,
      'nodes': nodes.map((n) => n.toJson()).toList(),
    };
  }

  String titleFor(String lang) {
    if (lang == 'sk' && titleSk.isNotEmpty) {
      return titleSk;
    }
    return title;
  }
}

@immutable
class CaseNode {
  final String sceneId;
  final String title;
  final String titleSk;
  final String backgroundAsset;
  final List<String> connectedNodes;
  final List<SceneHotspot> hotspots;

  const CaseNode({
    required this.sceneId,
    required this.title,
    this.titleSk = '',
    required this.backgroundAsset,
    required this.connectedNodes,
    required this.hotspots,
  });

  factory CaseNode.fromJson(Map<String, dynamic> json) {
    return CaseNode(
      sceneId: (json['sceneId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      titleSk: (json['titleSk'] ?? '').toString(),
      backgroundAsset: (json['backgroundAsset'] ?? '').toString(),
      connectedNodes: (json['connectedNodes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      hotspots: (json['hotspots'] as List<dynamic>?)
              ?.map((h) => SceneHotspot.fromJson(h as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sceneId': sceneId,
      'title': title,
      'titleSk': titleSk,
      'backgroundAsset': backgroundAsset,
      'connectedNodes': connectedNodes,
      'hotspots': hotspots.map((h) => h.toJson()).toList(),
    };
  }

  String titleFor(String lang) {
    if (lang == 'sk' && titleSk.isNotEmpty) {
      return titleSk;
    }
    return title;
  }
}

@immutable
class HotspotPosition {
  final double x;
  final double y;

  const HotspotPosition({required this.x, required this.y});

  factory HotspotPosition.fromJson(Map<String, dynamic> json) {
    return HotspotPosition(
      x: (json['x'] as num?)?.toDouble() ?? 0.5,
      y: (json['y'] as num?)?.toDouble() ?? 0.5,
    );
  }

  Map<String, dynamic> toJson() => {'x': x, 'y': y};
}

@immutable
class SceneHotspot {
  final String id;
  final String type; // FONT_INSPECTOR_PUZZLE, SPACELESS_DIALOGUE, KHAM_PHUAN_PUZZLE, LINE_TERMINAL
  final SpecialistType requiredSpecialist;
  final HotspotPosition position;

  // Font Inspector Puzzle fields
  final String corruptedFontText;
  final String schoolFontReference;
  final List<String> lookAlikeGroup;
  final int forgedCharIndex;
  final String explanationEn;
  final String explanationSk;

  // Spaceless Dialogue / Laser Cutter fields
  final String rawContinuousThai;
  final List<int> validCutIndices;
  final List<int> forbiddenVowelFrameCuts;
  final List<ThaiToken> tokens;

  // Kham Phuan Oscilloscope fields
  final String rawSlangPair;
  final String decodedPair;

  const SceneHotspot({
    required this.id,
    required this.type,
    required this.requiredSpecialist,
    required this.position,
    this.corruptedFontText = '',
    this.schoolFontReference = '',
    this.lookAlikeGroup = const [],
    this.forgedCharIndex = -1,
    this.explanationEn = '',
    this.explanationSk = '',
    this.rawContinuousThai = '',
    this.validCutIndices = const [],
    this.forbiddenVowelFrameCuts = const [],
    this.tokens = const [],
    this.rawSlangPair = '',
    this.decodedPair = '',
  });

  factory SceneHotspot.fromJson(Map<String, dynamic> json) {
    return SceneHotspot(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      requiredSpecialist: SpecialistType.fromString(
        (json['requiredSpecialist'] ?? 'CRYPTOGRAPHER').toString(),
      ),
      position: json['position'] != null
          ? HotspotPosition.fromJson(json['position'] as Map<String, dynamic>)
          : const HotspotPosition(x: 0.5, y: 0.5),
      corruptedFontText: (json['corruptedFontText'] ?? '').toString(),
      schoolFontReference: (json['schoolFontReference'] ?? '').toString(),
      lookAlikeGroup: (json['lookAlikeGroup'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      forgedCharIndex: (json['forgedCharIndex'] as num?)?.toInt() ?? -1,
      explanationEn: (json['explanationEn'] ?? '').toString(),
      explanationSk: (json['explanationSk'] ?? '').toString(),
      rawContinuousThai: (json['rawContinuousThai'] ?? '').toString(),
      validCutIndices: (json['validCutIndices'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      forbiddenVowelFrameCuts: (json['forbiddenVowelFrameCuts'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      tokens: (json['tokens'] as List<dynamic>?)
              ?.map((t) => ThaiToken.fromJson(t as Map<String, dynamic>))
              .toList() ??
          const [],
      rawSlangPair: (json['rawSlangPair'] ?? '').toString(),
      decodedPair: (json['decodedPair'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'requiredSpecialist': requiredSpecialist.name,
      'position': position.toJson(),
      'corruptedFontText': corruptedFontText,
      'schoolFontReference': schoolFontReference,
      'lookAlikeGroup': lookAlikeGroup,
      'forgedCharIndex': forgedCharIndex,
      'explanationEn': explanationEn,
      'explanationSk': explanationSk,
      'rawContinuousThai': rawContinuousThai,
      'validCutIndices': validCutIndices,
      'forbiddenVowelFrameCuts': forbiddenVowelFrameCuts,
      'tokens': tokens.map((t) => t.toJson()).toList(),
      'rawSlangPair': rawSlangPair,
      'decodedPair': decodedPair,
    };
  }

  String explanationFor(String lang) {
    if (lang == 'sk' && explanationSk.isNotEmpty) {
      return explanationSk;
    }
    return explanationEn;
  }
}

@immutable
class ThaiToken {
  final String id;
  final String th;
  final String en;
  final String enph;
  final String sk;
  final String skph;
  final String posTag;
  final List<SyllableBreakdown> syllables;

  const ThaiToken({
    required this.id,
    required this.th,
    required this.en,
    required this.enph,
    this.sk = '',
    this.skph = '',
    this.posTag = '',
    this.syllables = const [],
  });

  factory ThaiToken.fromJson(Map<String, dynamic> json) {
    return ThaiToken(
      id: (json['id'] ?? '').toString(),
      th: (json['th'] ?? '').toString(),
      en: (json['en'] ?? '').toString(),
      enph: (json['enph'] ?? '').toString(),
      sk: (json['sk'] ?? '').toString(),
      skph: (json['skph'] ?? '').toString(),
      posTag: (json['posTag'] ?? json['pos_tag'] ?? '').toString(),
      syllables: (json['syllables'] as List<dynamic>?)
              ?.map((s) => SyllableBreakdown.fromJson(s as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'th': th,
      'en': en,
      'enph': enph,
      'sk': sk,
      'skph': skph,
      'posTag': posTag,
      'syllables': syllables.map((s) => s.toJson()).toList(),
    };
  }

  String meaningFor(String lang) {
    if (lang == 'sk' && sk.isNotEmpty) {
      return sk;
    }
    return en;
  }
}
