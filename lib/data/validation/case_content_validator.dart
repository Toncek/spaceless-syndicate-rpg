import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

enum ValidationSeverity {
  error,
  warning,
  needsThaiReview,
}

@immutable
class ValidationIssue {
  final ValidationSeverity severity;
  final String code;
  final String filePath;
  final String scopeId;
  final String message;

  const ValidationIssue({
    required this.severity,
    required this.code,
    required this.filePath,
    required this.scopeId,
    required this.message,
  });

  Map<String, dynamic> toJson() => {
        'severity': severity.name,
        'code': code,
        'filePath': filePath,
        'scopeId': scopeId,
        'message': message,
      };

  @override
  String toString() =>
      '[${severity.name.toUpperCase()}] ($code) $filePath :: $scopeId — $message';
}

@immutable
class CaseInventoryItem {
  final String filePath;
  final String caseId;
  final int act;
  final int nodeCount;
  final int hotspotCount;
  final int tokenCount;
  final int choiceCount;
  final int evidenceCount;
  final List<String> sceneIds;

  const CaseInventoryItem({
    required this.filePath,
    required this.caseId,
    required this.act,
    required this.nodeCount,
    required this.hotspotCount,
    required this.tokenCount,
    required this.choiceCount,
    required this.evidenceCount,
    required this.sceneIds,
  });

  Map<String, dynamic> toJson() => {
        'filePath': filePath,
        'caseId': caseId,
        'act': act,
        'nodeCount': nodeCount,
        'hotspotCount': hotspotCount,
        'tokenCount': tokenCount,
        'choiceCount': choiceCount,
        'evidenceCount': evidenceCount,
        'sceneIds': sceneIds,
      };
}

@immutable
class ContentValidationReport {
  final List<CaseInventoryItem> activeInventory;
  final List<String> inactiveDuplicateFiles;
  final List<ValidationIssue> issues;

  const ContentValidationReport({
    required this.activeInventory,
    required this.inactiveDuplicateFiles,
    required this.issues,
  });

  List<ValidationIssue> get errors =>
      issues.where((i) => i.severity == ValidationSeverity.error).toList();

  List<ValidationIssue> get warnings =>
      issues.where((i) => i.severity == ValidationSeverity.warning).toList();

  List<ValidationIssue> get needsThaiReview => issues
      .where((i) => i.severity == ValidationSeverity.needsThaiReview)
      .toList();

  /// True when all structural checks pass (0 errors).
  /// Note: `machineValid` does NOT certify native-speaker Thai accuracy;
  /// inspect `needsThaiReview` for linguistic review items.
  bool get machineValid => errors.isEmpty;

  int get totalScenes =>
      activeInventory.fold(0, (sum, item) => sum + item.nodeCount);

  int get totalHotspots =>
      activeInventory.fold(0, (sum, item) => sum + item.hotspotCount);

  int get totalTokens =>
      activeInventory.fold(0, (sum, item) => sum + item.tokenCount);

  Map<String, dynamic> toJson() => {
        'machineValid': machineValid,
        'errorCount': errors.length,
        'warningCount': warnings.length,
        'needsThaiReviewCount': needsThaiReview.length,
        'totalCases': activeInventory.length,
        'totalScenes': totalScenes,
        'totalHotspots': totalHotspots,
        'totalTokens': totalTokens,
        'activeInventory': activeInventory.map((e) => e.toJson()).toList(),
        'inactiveDuplicateFiles': inactiveDuplicateFiles,
        'issues': issues.map((e) => e.toJson()).toList(),
      };
}

class CaseContentValidator {
  static const List<String> canonicalActiveCaseFiles = [
    'assets/cases/act1_night_market.json',
    'assets/cases/act2_neon_transit.json',
    'assets/cases/act3_broadcast_tower.json',
    'assets/cases/act4_wat_molilok.json',
  ];

  static const Set<String> validHotspotTypes = {
    'FONT_INSPECTOR_PUZZLE',
    'SPACELESS_DIALOGUE',
    'KHAM_PHUAN_PUZZLE',
    'LINE_TERMINAL',
  };

  static const Set<String> validSpecialistTypes = {
    'STREET_FIXER',
    'PHONETIC_ANALYST',
    'CRYPTOGRAPHER',
  };

  static const Set<String> validConditionTypes = {
    'flagEquals',
    'flagExists',
    'evidenceStatus',
    'relationshipAtLeast',
    'heatAtMost',
    'chapterCompleted',
    'clueSolved',
  };

  static const Set<String> validEffectTypes = {
    'setFlag',
    'addEvidence',
    'updateEvidenceStatus',
    'adjustRelationship',
    'adjustHeat',
    'unlockChapter',
    'completeChapter',
  };

  final String repoRoot;
  final bool Function(String relativeAssetPath)? assetExistsOverrides;

  const CaseContentValidator({
    this.repoRoot = '.',
    this.assetExistsOverrides,
  });

  bool _assetExists(String assetPath) {
    if (assetPath.trim().isEmpty) return false;
    if (assetExistsOverrides != null) {
      return assetExistsOverrides!(assetPath);
    }
    final file = File('$repoRoot/$assetPath');
    return file.existsSync();
  }

  /// Validates the active repository case files on disk and detects inactive duplicates.
  ContentValidationReport validateActiveRepository({
    List<String> activeFiles = canonicalActiveCaseFiles,
    String casesDirectoryPath = 'assets/cases',
  }) {
    final Map<String, Map<String, dynamic>> parsedCases = {};
    final List<ValidationIssue> preIssues = [];

    for (final relPath in activeFiles) {
      final file = File('$repoRoot/$relPath');
      if (!file.existsSync()) {
        preIssues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'MISSING_CASE_FILE',
            filePath: relPath,
            scopeId: relPath,
            message: 'Active case JSON file does not exist on disk.',
          ),
        );
        continue;
      }
      try {
        final raw = file.readAsStringSync();
        final decoded = json.decode(raw);
        if (decoded is! Map<String, dynamic>) {
          preIssues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'INVALID_JSON_ROOT',
              filePath: relPath,
              scopeId: relPath,
              message: 'Root JSON value must be an object.',
            ),
          );
          continue;
        }
        parsedCases[relPath] = decoded;
      } catch (e) {
        preIssues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'JSON_PARSE_ERROR',
            filePath: relPath,
            scopeId: relPath,
            message: 'Failed to parse JSON: $e',
          ),
        );
      }
    }

    final List<String> inactiveDuplicates = [];
    final casesDir = Directory('$repoRoot/$casesDirectoryPath');
    if (casesDir.existsSync()) {
      final activeSet = activeFiles.toSet();
      final allJsonFiles = casesDir
          .listSync()
          .whereType<File>()
          .map((f) => '$casesDirectoryPath/${f.uri.pathSegments.last}')
          .where((p) => p.endsWith('.json'))
          .toList()
        ..sort();
      for (final candidate in allJsonFiles) {
        if (!activeSet.contains(candidate)) {
          inactiveDuplicates.add(candidate);
          preIssues.add(
            ValidationIssue(
              severity: ValidationSeverity.warning,
              code: 'INACTIVE_DUPLICATE_CASE_FILE',
              filePath: candidate,
              scopeId: candidate,
              message:
                  'File is present in $casesDirectoryPath/ but not loaded by CaseRepository active file list.',
            ),
          );
        }
      }
    }

    final report = validateCaseMaps(
      parsedCases,
      inactiveDuplicateFiles: inactiveDuplicates,
      initialIssues: preIssues,
    );
    return report;
  }

  /// Validates an in-memory map of `filePath -> decodedJsonMap`.
  ContentValidationReport validateCaseMaps(
    Map<String, Map<String, dynamic>> casesByFile, {
    List<String> inactiveDuplicateFiles = const [],
    List<ValidationIssue> initialIssues = const [],
  }) {
    final List<ValidationIssue> issues = [...initialIssues];
    final List<CaseInventoryItem> inventory = [];

    final Set<String> seenCaseIds = {};
    final Set<String> seenSceneIdsGlobal = {};
    final Map<String, String> globalTokenTextById = {};
    final Set<String> seenChoiceIdsGlobal = {};
    final Set<String> seenEvidenceIdsGlobal = {};

    // First pass: collect all scene IDs across all active cases for cross-node validation.
    final Map<String, Set<String>> caseSceneIdsByFile = {};
    for (final entry in casesByFile.entries) {
      final filePath = entry.key;
      final data = entry.value;
      final nodes = data['nodes'];
      final sceneSet = <String>{};
      if (nodes is List) {
        for (final node in nodes) {
          if (node is Map<String, dynamic>) {
            final sceneId = (node['sceneId'] ?? '').toString().trim();
            if (sceneId.isNotEmpty) {
              sceneSet.add(sceneId);
            }
          }
        }
      }
      caseSceneIdsByFile[filePath] = sceneSet;
    }

    for (final entry in casesByFile.entries) {
      final filePath = entry.key;
      final data = entry.value;

      final caseId = (data['caseId'] ?? '').toString().trim();
      final act = (data['act'] as num?)?.toInt() ?? -1;
      final title = (data['title'] ?? '').toString().trim();
      final titleSk = (data['titleSk'] ?? '').toString().trim();

      if (caseId.isEmpty) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'EMPTY_CASE_ID',
            filePath: filePath,
            scopeId: filePath,
            message: 'caseId must be non-empty.',
          ),
        );
      } else if (!seenCaseIds.add(caseId)) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'DUPLICATE_CASE_ID',
            filePath: filePath,
            scopeId: caseId,
            message: 'Duplicate caseId "$caseId" across active case files.',
          ),
        );
      }

      if (title.isEmpty || titleSk.isEmpty) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'MISSING_CASE_LOCALIZATION',
            filePath: filePath,
            scopeId: caseId.isEmpty ? filePath : caseId,
            message: 'Case root requires both title (EN) and titleSk (SK).',
          ),
        );
      }

      final nodesRaw = data['nodes'];
      if (nodesRaw is! List || nodesRaw.isEmpty) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'EMPTY_CASE_NODES',
            filePath: filePath,
            scopeId: caseId,
            message: 'Case must contain a non-empty nodes list.',
          ),
        );
        continue;
      }

      final sceneIdsInCase = caseSceneIdsByFile[filePath] ?? <String>{};
      final List<String> orderedSceneIds = [];
      int caseHotspotCount = 0;
      int caseTokenCount = 0;
      int caseChoiceCount = 0;
      int caseEvidenceCount = 0;

      for (var i = 0; i < nodesRaw.length; i++) {
        final nodeObj = nodesRaw[i];
        if (nodeObj is! Map<String, dynamic>) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'INVALID_NODE_OBJECT',
              filePath: filePath,
              scopeId: '$caseId#node[$i]',
              message: 'Node at index $i is not a JSON object.',
            ),
          );
          continue;
        }

        final sceneId = (nodeObj['sceneId'] ?? '').toString().trim();
        final scopeScene = sceneId.isEmpty ? '$caseId#node[$i]' : sceneId;
        if (sceneId.isEmpty) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'EMPTY_SCENE_ID',
              filePath: filePath,
              scopeId: scopeScene,
              message: 'Node sceneId must be non-empty.',
            ),
          );
        } else {
          orderedSceneIds.add(sceneId);
          if (!seenSceneIdsGlobal.add(sceneId)) {
            issues.add(
              ValidationIssue(
                severity: ValidationSeverity.error,
                code: 'DUPLICATE_SCENE_ID',
                filePath: filePath,
                scopeId: sceneId,
                message: 'Duplicate sceneId "$sceneId" found.',
              ),
            );
          }
        }

        // Check scene title EN/SK (supports v1 string or v2 localized map)
        final hasTitleEn = _hasLocalizedText(nodeObj, 'title', 'en');
        final hasTitleSk = _hasLocalizedText(nodeObj, 'title', 'sk', legacySkKey: 'titleSk');
        if (!hasTitleEn || !hasTitleSk) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'MISSING_SCENE_TITLE_LOCALIZATION',
              filePath: filePath,
              scopeId: scopeScene,
              message: 'Scene is missing EN or SK title localization.',
            ),
          );
        }

        // Check narrative intro/outro EN/SK
        final introEn = (nodeObj['storyIntroEn'] ??
                nodeObj['storyIntro'] ??
                nodeObj['introductionEn'] ??
                nodeObj['introText'] ??
                '')
            .toString()
            .trim();
        final introSk = (nodeObj['storyIntroSk'] ??
                nodeObj['introductionSk'] ??
                nodeObj['introTextSk'] ??
                '')
            .toString()
            .trim();
        final hasOpeningBeats = nodeObj['openingBeats'] is List &&
            (nodeObj['openingBeats'] as List).isNotEmpty;
        if ((introEn.isEmpty || introSk.isEmpty) && !hasOpeningBeats) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'MISSING_SCENE_INTRO_LOCALIZATION',
              filePath: filePath,
              scopeId: scopeScene,
              message:
                  'Scene requires EN and SK intro narrative text (or v2 openingBeats).',
            ),
          );
        }

        final outroEn = (nodeObj['storyOutroEn'] ??
                nodeObj['storyOutro'] ??
                nodeObj['cliffhangerEn'] ??
                nodeObj['outroText'] ??
                '')
            .toString()
            .trim();
        final outroSk = (nodeObj['storyOutroSk'] ??
                nodeObj['cliffhangerSk'] ??
                nodeObj['outroTextSk'] ??
                '')
            .toString()
            .trim();
        final hasClosingBeats = nodeObj['closingBeats'] is List &&
            (nodeObj['closingBeats'] as List).isNotEmpty;
        if ((outroEn.isEmpty || outroSk.isEmpty) && !hasClosingBeats) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'MISSING_SCENE_OUTRO_LOCALIZATION',
              filePath: filePath,
              scopeId: scopeScene,
              message:
                  'Scene requires EN and SK outro/cliffhanger text (or v2 closingBeats).',
            ),
          );
        }

        // Check backgroundAsset
        final bgAsset = (nodeObj['backgroundAsset'] ?? '').toString().trim();
        if (bgAsset.isEmpty) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'MISSING_BACKGROUND_ASSET_FIELD',
              filePath: filePath,
              scopeId: scopeScene,
              message: 'Scene is missing backgroundAsset field.',
            ),
          );
        } else if (!_assetExists(bgAsset)) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'MISSING_BACKGROUND_ASSET_FILE',
              filePath: filePath,
              scopeId: scopeScene,
              message: 'backgroundAsset "$bgAsset" does not exist on disk.',
            ),
          );
        }

        // Check connectedNodes
        final connectedRaw = nodeObj['connectedNodes'];
        if (connectedRaw is List) {
          for (final target in connectedRaw) {
            final targetId = target.toString().trim();
            if (targetId.isEmpty || !sceneIdsInCase.contains(targetId)) {
              issues.add(
                ValidationIssue(
                  severity: ValidationSeverity.error,
                  code: 'UNRESOLVED_CONNECTED_NODE',
                  filePath: filePath,
                  scopeId: scopeScene,
                  message:
                      'connectedNodes edge "$targetId" does not resolve to any sceneId in $caseId.',
                ),
              );
            }
          }
        }

        // Validate optional v2 story beats, choices, evidenceOutputs, unlockConditions
        _validateV2NodeExtensions(
          nodeObj: nodeObj,
          filePath: filePath,
          scopeScene: scopeScene,
          seenChoiceIdsGlobal: seenChoiceIdsGlobal,
          seenEvidenceIdsGlobal: seenEvidenceIdsGlobal,
          issues: issues,
          onChoiceCounted: () => caseChoiceCount++,
          onEvidenceCounted: () => caseEvidenceCount++,
        );

        // Validate hotspots
        final hotspotsRaw = nodeObj['hotspots'];
        if (hotspotsRaw is! List || hotspotsRaw.isEmpty) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'EMPTY_SCENE_HOTSPOTS',
              filePath: filePath,
              scopeId: scopeScene,
              message: 'Scene must define at least one hotspot.',
            ),
          );
          continue;
        }

        final Set<String> seenHotspotIdsInScene = {};
        for (var hIdx = 0; hIdx < hotspotsRaw.length; hIdx++) {
          final hsObj = hotspotsRaw[hIdx];
          if (hsObj is! Map<String, dynamic>) {
            issues.add(
              ValidationIssue(
                severity: ValidationSeverity.error,
                code: 'INVALID_HOTSPOT_OBJECT',
                filePath: filePath,
                scopeId: '$scopeScene#hotspot[$hIdx]',
                message: 'Hotspot at index $hIdx is not a JSON object.',
              ),
            );
            continue;
          }
          caseHotspotCount++;
          final hsId = (hsObj['id'] ?? '').toString().trim();
          final scopeHs = hsId.isEmpty
              ? '$scopeScene#hotspot[$hIdx]'
              : '$scopeScene::$hsId';

          if (hsId.isEmpty) {
            issues.add(
              ValidationIssue(
                severity: ValidationSeverity.error,
                code: 'EMPTY_HOTSPOT_ID',
                filePath: filePath,
                scopeId: scopeHs,
                message: 'Hotspot id must be non-empty.',
              ),
            );
          } else if (!seenHotspotIdsInScene.add(hsId)) {
            issues.add(
              ValidationIssue(
                severity: ValidationSeverity.error,
                code: 'DUPLICATE_HOTSPOT_ID',
                filePath: filePath,
                scopeId: scopeHs,
                message: 'Duplicate hotspot id "$hsId" within scene $scopeScene.',
              ),
            );
          }

          final hsType = (hsObj['type'] ?? '').toString().trim();
          if (!validHotspotTypes.contains(hsType)) {
            issues.add(
              ValidationIssue(
                severity: ValidationSeverity.error,
                code: 'INVALID_HOTSPOT_TYPE',
                filePath: filePath,
                scopeId: scopeHs,
                message:
                    'Unsupported hotspot type "$hsType". Allowed: ${validHotspotTypes.join(", ")}.',
              ),
            );
          }

          final specialist =
              (hsObj['requiredSpecialist'] ?? '').toString().trim();
          if (!validSpecialistTypes.contains(specialist)) {
            issues.add(
              ValidationIssue(
                severity: ValidationSeverity.error,
                code: 'INVALID_SPECIALIST_TYPE',
                filePath: filePath,
                scopeId: scopeHs,
                message:
                    'Unsupported requiredSpecialist "$specialist". Allowed: ${validSpecialistTypes.join(", ")}.',
              ),
            );
          }

          // Validate position normalized in [0.0, 1.0]
          final posObj = hsObj['position'];
          if (posObj is! Map<String, dynamic> ||
              posObj['x'] is! num ||
              posObj['y'] is! num) {
            issues.add(
              ValidationIssue(
                severity: ValidationSeverity.error,
                code: 'MISSING_HOTSPOT_POSITION',
                filePath: filePath,
                scopeId: scopeHs,
                message: 'Hotspot requires numeric position {x, y}.',
              ),
            );
          } else {
            final x = (posObj['x'] as num).toDouble();
            final y = (posObj['y'] as num).toDouble();
            if (x < 0.0 || x > 1.0 || y < 0.0 || y > 1.0) {
              issues.add(
                ValidationIssue(
                  severity: ValidationSeverity.error,
                  code: 'HOTSPOT_POSITION_OUT_OF_RANGE',
                  filePath: filePath,
                  scopeId: scopeHs,
                  message:
                      'Hotspot position ($x, $y) must be normalized within [0.0, 1.0].',
                ),
              );
            }
          }

          // Type-specific validation
          if (hsType == 'FONT_INSPECTOR_PUZZLE') {
            _validateFontInspectorHotspot(hsObj, filePath, scopeHs, issues);
          } else if (hsType == 'KHAM_PHUAN_PUZZLE') {
            _validateKhamPhuanHotspot(hsObj, filePath, scopeHs, issues);
          } else if (hsType == 'SPACELESS_DIALOGUE' ||
              hsType == 'LINE_TERMINAL') {
            final tokenCount = _validateSpacelessHotspot(
              hsObj: hsObj,
              filePath: filePath,
              scopeHs: scopeHs,
              globalTokenTextById: globalTokenTextById,
              issues: issues,
            );
            caseTokenCount += tokenCount;
          }
        }
      }

      inventory.add(
        CaseInventoryItem(
          filePath: filePath,
          caseId: caseId,
          act: act,
          nodeCount: orderedSceneIds.length,
          hotspotCount: caseHotspotCount,
          tokenCount: caseTokenCount,
          choiceCount: caseChoiceCount,
          evidenceCount: caseEvidenceCount,
          sceneIds: orderedSceneIds,
        ),
      );
    }

    return ContentValidationReport(
      activeInventory: inventory,
      inactiveDuplicateFiles: inactiveDuplicateFiles,
      issues: issues,
    );
  }

  static bool _hasLocalizedText(
    Map<String, dynamic> obj,
    String key,
    String lang, {
    String? legacySkKey,
  }) {
    final val = obj[key];
    if (val is Map<String, dynamic>) {
      final t = (val[lang] ?? '').toString().trim();
      if (t.isNotEmpty) return true;
    }
    if (lang == 'en' && val is String && val.trim().isNotEmpty) {
      return true;
    }
    if (lang == 'sk' && legacySkKey != null) {
      final skVal = (obj[legacySkKey] ?? '').toString().trim();
      if (skVal.isNotEmpty) return true;
    }
    return false;
  }

  void _validateFontInspectorHotspot(
    Map<String, dynamic> hsObj,
    String filePath,
    String scopeHs,
    List<ValidationIssue> issues,
  ) {
    final corrupted = (hsObj['corruptedFontText'] ?? '').toString();
    final reference = (hsObj['schoolFontReference'] ?? '').toString();
    final group = hsObj['lookAlikeGroup'];
    final forgedIdx = (hsObj['forgedCharIndex'] as num?)?.toInt() ?? -1;
    final expEn = (hsObj['explanationEn'] ?? '').toString().trim();
    final expSk = (hsObj['explanationSk'] ?? '').toString().trim();

    if (corrupted.isEmpty || reference.isEmpty) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'FONT_PUZZLE_EMPTY_TEXT',
          filePath: filePath,
          scopeId: scopeHs,
          message:
              'FONT_INSPECTOR_PUZZLE requires non-empty corruptedFontText and schoolFontReference.',
        ),
      );
    }
    if (group is! List || group.length < 2) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'FONT_PUZZLE_INVALID_GROUP',
          filePath: filePath,
          scopeId: scopeHs,
          message:
              'FONT_INSPECTOR_PUZZLE requires lookAlikeGroup with at least 2 characters.',
        ),
      );
    }
    if (corrupted.isNotEmpty &&
        (forgedIdx < 0 || forgedIdx >= corrupted.length)) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'FONT_PUZZLE_INDEX_OUT_OF_RANGE',
          filePath: filePath,
          scopeId: scopeHs,
          message:
              'forgedCharIndex ($forgedIdx) is out of bounds for corruptedFontText "$corrupted" (length ${corrupted.length}).',
        ),
      );
    }
    if (expEn.isEmpty || expSk.isEmpty) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'FONT_PUZZLE_MISSING_EXPLANATION',
          filePath: filePath,
          scopeId: scopeHs,
          message:
              'FONT_INSPECTOR_PUZZLE requires both explanationEn and explanationSk.',
        ),
      );
    }
  }

  void _validateKhamPhuanHotspot(
    Map<String, dynamic> hsObj,
    String filePath,
    String scopeHs,
    List<ValidationIssue> issues,
  ) {
    final rawPair = (hsObj['rawSlangPair'] ?? '').toString().trim();
    final decodedPair = (hsObj['decodedPair'] ?? '').toString().trim();
    final expEn = (hsObj['explanationEn'] ?? '').toString().trim();
    final expSk = (hsObj['explanationSk'] ?? '').toString().trim();

    if (rawPair.isEmpty || decodedPair.isEmpty) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'KHAM_PHUAN_EMPTY_PAIR',
          filePath: filePath,
          scopeId: scopeHs,
          message:
              'KHAM_PHUAN_PUZZLE requires non-empty rawSlangPair and decodedPair.',
        ),
      );
    }
    if (expEn.isEmpty || expSk.isEmpty) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'KHAM_PHUAN_MISSING_EXPLANATION',
          filePath: filePath,
          scopeId: scopeHs,
          message:
              'KHAM_PHUAN_PUZZLE requires both explanationEn and explanationSk.',
        ),
      );
    }
  }

  int _validateSpacelessHotspot({
    required Map<String, dynamic> hsObj,
    required String filePath,
    required String scopeHs,
    required Map<String, String> globalTokenTextById,
    required List<ValidationIssue> issues,
  }) {
    final rawThai = (hsObj['rawContinuousThai'] ?? '').toString();
    if (rawThai.isEmpty) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'SPACELESS_EMPTY_THAI',
          filePath: filePath,
          scopeId: scopeHs,
          message: 'rawContinuousThai must be non-empty.',
        ),
      );
      return 0;
    }

    final validCutsRaw = hsObj['validCutIndices'];
    final List<int> validCuts = [];
    if (validCutsRaw is! List || validCutsRaw.isEmpty) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'SPACELESS_EMPTY_VALID_CUTS',
          filePath: filePath,
          scopeId: scopeHs,
          message: 'validCutIndices must be a non-empty list of integers.',
        ),
      );
    } else {
      int prev = 0;
      for (final c in validCutsRaw) {
        if (c is! num) continue;
        final idx = c.toInt();
        validCuts.add(idx);
        if (idx <= 0 || idx >= rawThai.length) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'VALID_CUT_OUT_OF_RANGE',
              filePath: filePath,
              scopeId: scopeHs,
              message:
                  'validCutIndex $idx is out of range for "$rawThai" (length ${rawThai.length}).',
            ),
          );
        }
        if (idx <= prev) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'VALID_CUTS_NOT_STRICTLY_INCREASING',
              filePath: filePath,
              scopeId: scopeHs,
              message:
                  'validCutIndices $validCutsRaw must be strictly increasing.',
            ),
          );
        }
        prev = idx;
      }
    }

    final forbiddenRaw = hsObj['forbiddenVowelFrameCuts'];
    if (forbiddenRaw is List) {
      for (final f in forbiddenRaw) {
        if (f is! num) continue;
        final idx = f.toInt();
        if (idx < 0 || idx >= rawThai.length) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'FORBIDDEN_CUT_OUT_OF_RANGE',
              filePath: filePath,
              scopeId: scopeHs,
              message:
                  'forbiddenVowelFrameCut $idx is out of range for "$rawThai" (length ${rawThai.length}).',
            ),
          );
        }
      }
    }

    final tokensRaw = hsObj['tokens'];
    if (tokensRaw is! List || tokensRaw.isEmpty) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'SPACELESS_EMPTY_TOKENS',
          filePath: filePath,
          scopeId: scopeHs,
          message: 'tokens list must be non-empty.',
        ),
      );
      return 0;
    }

    final Set<String> seenTokenIdsInHotspot = {};
    final StringBuffer concatBuf = StringBuffer();
    final List<int> expectedCutIndices = [];
    int runningLen = 0;

    for (var tIdx = 0; tIdx < tokensRaw.length; tIdx++) {
      final tok = tokensRaw[tIdx];
      if (tok is! Map<String, dynamic>) continue;
      final tokId = (tok['id'] ?? '').toString().trim();
      final th = (tok['th'] ?? '').toString();
      final en = (tok['en'] ?? '').toString().trim();
      final sk = (tok['sk'] ?? '').toString().trim();
      final enph = (tok['enph'] ?? '').toString().trim();
      final skph = (tok['skph'] ?? '').toString().trim();
      final posTag = (tok['posTag'] ?? tok['pos_tag'] ?? '').toString().trim();
      final syllables = tok['syllables'];
      final scopeTok = '$scopeHs::${tokId.isEmpty ? "token[$tIdx]" : tokId}';

      if (tokId.isEmpty) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'EMPTY_TOKEN_ID',
            filePath: filePath,
            scopeId: scopeTok,
            message: 'Token id must be non-empty.',
          ),
        );
      } else {
        if (!seenTokenIdsInHotspot.add(tokId)) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'DUPLICATE_TOKEN_ID_IN_HOTSPOT',
              filePath: filePath,
              scopeId: scopeTok,
              message: 'Duplicate token id "$tokId" inside hotspot $scopeHs.',
            ),
          );
        }
        final existingTh = globalTokenTextById[tokId];
        if (existingTh != null && existingTh != th) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.needsThaiReview,
              code: 'NON_UNIQUE_GLOBAL_TOKEN_ID',
              filePath: filePath,
              scopeId: scopeTok,
              message:
                  'Token ID "$tokId" is reused across hotspots for different Thai words ("$existingTh" vs "$th"). Recommend scene-prefixed token IDs when migrating to schema v2.',
            ),
          );
        } else {
          globalTokenTextById[tokId] = th;
        }
      }

      if (th.isEmpty || en.isEmpty || sk.isEmpty) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'MISSING_TOKEN_CORE_TEXT',
            filePath: filePath,
            scopeId: scopeTok,
            message:
                'Token requires non-empty th, en, and sk strings (found th="$th", en="$en", sk="$sk").',
          ),
        );
      }

      if (enph.isEmpty || skph.isEmpty) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.needsThaiReview,
            code: 'MISSING_TOKEN_PHONETICS',
            filePath: filePath,
            scopeId: scopeTok,
            message:
                'NEEDS_THAI_REVIEW: Token "$th" is missing phonetic transcription (enph="$enph", skph="$skph"). Do not fabricate.',
          ),
        );
      }

      if (posTag.isEmpty) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.needsThaiReview,
            code: 'MISSING_TOKEN_POS_TAG',
            filePath: filePath,
            scopeId: scopeTok,
            message:
                'NEEDS_THAI_REVIEW: Token "$th" is missing posTag.',
          ),
        );
      }

      if (syllables is! List || syllables.isEmpty) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.needsThaiReview,
            code: 'MISSING_TOKEN_SYLLABLE_BREAKDOWN',
            filePath: filePath,
            scopeId: scopeTok,
            message:
                'NEEDS_THAI_REVIEW: Token "$th" has no syllables breakdown array. Do not fabricate linguistic analysis.',
          ),
        );
      } else {
        final sylConcat = syllables
            .whereType<Map<String, dynamic>>()
            .map((s) => (s['raw_syllable'] ?? s['rawSyllable'] ?? '').toString())
            .join();
        if (sylConcat != th) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.needsThaiReview,
              code: 'SYLLABLE_CONCAT_MISMATCH',
              filePath: filePath,
              scopeId: scopeTok,
              message:
                  'NEEDS_THAI_REVIEW: Syllable concatenation "$sylConcat" differs from token "$th".',
            ),
          );
        }
      }

      concatBuf.write(th);
      runningLen += th.length;
      if (tIdx < tokensRaw.length - 1) {
        expectedCutIndices.add(runningLen);
      }
    }

    final concatenated = concatBuf.toString();
    if (concatenated != rawThai) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'TOKEN_CONCATENATION_MISMATCH',
          filePath: filePath,
          scopeId: scopeHs,
          message:
              'Concatenated tokens "$concatenated" do not match rawContinuousThai "$rawThai".',
        ),
      );
    } else if (!listEquals(validCuts, expectedCutIndices)) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'VALID_CUT_TOKEN_BOUNDARY_MISMATCH',
          filePath: filePath,
          scopeId: scopeHs,
          message:
              'validCutIndices $validCuts do not match token cumulative boundaries $expectedCutIndices for "$rawThai".',
        ),
      );
    }

    return tokensRaw.length;
  }

  void _validateV2NodeExtensions({
    required Map<String, dynamic> nodeObj,
    required String filePath,
    required String scopeScene,
    required Set<String> seenChoiceIdsGlobal,
    required Set<String> seenEvidenceIdsGlobal,
    required List<ValidationIssue> issues,
    required VoidCallback onChoiceCounted,
    required VoidCallback onEvidenceCounted,
  }) {
    // Validate choices if present
    final choicesRaw = nodeObj['choices'];
    if (choicesRaw is List) {
      for (var cIdx = 0; cIdx < choicesRaw.length; cIdx++) {
        final choiceObj = choicesRaw[cIdx];
        if (choiceObj is! Map<String, dynamic>) continue;
        onChoiceCounted();
        final choiceId = (choiceObj['id'] ?? '').toString().trim();
        final scopeChoice =
            choiceId.isEmpty ? '$scopeScene#choice[$cIdx]' : '$scopeScene::$choiceId';
        if (choiceId.isEmpty) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'EMPTY_CHOICE_ID',
              filePath: filePath,
              scopeId: scopeChoice,
              message: 'Choice id must be non-empty.',
            ),
          );
        } else if (!seenChoiceIdsGlobal.add(choiceId)) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'DUPLICATE_CHOICE_ID',
              filePath: filePath,
              scopeId: scopeChoice,
              message: 'Duplicate choice id "$choiceId".',
            ),
          );
        }

        _validateConditionsList(
          choiceObj['conditions'],
          filePath,
          scopeChoice,
          issues,
        );

        final optionsRaw = choiceObj['options'];
        if (optionsRaw is! List || optionsRaw.isEmpty) {
          issues.add(
            ValidationIssue(
              severity: ValidationSeverity.error,
              code: 'EMPTY_CHOICE_OPTIONS',
              filePath: filePath,
              scopeId: scopeChoice,
              message: 'Choice must define at least one option.',
            ),
          );
        } else {
          final Set<String> seenOptionIds = {};
          for (final opt in optionsRaw) {
            if (opt is! Map<String, dynamic>) continue;
            final optId = (opt['id'] ?? '').toString().trim();
            if (optId.isEmpty || !seenOptionIds.add(optId)) {
              issues.add(
                ValidationIssue(
                  severity: ValidationSeverity.error,
                  code: 'INVALID_OR_DUPLICATE_OPTION_ID',
                  filePath: filePath,
                  scopeId: scopeChoice,
                  message: 'Choice option id "$optId" is empty or duplicate.',
                ),
              );
            }
            _validateConditionsList(
              opt['conditions'],
              filePath,
              '$scopeChoice::$optId',
              issues,
            );
            _validateEffectsList(
              opt['effects'],
              filePath,
              '$scopeChoice::$optId',
              issues,
            );
          }
        }
      }
    }

    // Validate evidenceOutputs if present
    final evidenceRaw = nodeObj['evidenceOutputs'];
    if (evidenceRaw is List) {
      for (var eIdx = 0; eIdx < evidenceRaw.length; eIdx++) {
        final ev = evidenceRaw[eIdx];
        onEvidenceCounted();
        if (ev is Map<String, dynamic>) {
          final evId =
              (ev['evidenceId'] ?? ev['id'] ?? '').toString().trim();
          if (evId.isEmpty) {
            issues.add(
              ValidationIssue(
                severity: ValidationSeverity.error,
                code: 'EMPTY_EVIDENCE_ID',
                filePath: filePath,
                scopeId: '$scopeScene#evidence[$eIdx]',
                message: 'Evidence output requires a non-empty evidenceId/id.',
              ),
            );
          } else if (!seenEvidenceIdsGlobal.add(evId)) {
            issues.add(
              ValidationIssue(
                severity: ValidationSeverity.error,
                code: 'DUPLICATE_EVIDENCE_ID',
                filePath: filePath,
                scopeId: '$scopeScene::$evId',
                message: 'Duplicate evidence id "$evId".',
              ),
            );
          }
        }
      }
    }

    // Validate unlockConditions & completionEffects if present
    _validateConditionsList(
      nodeObj['unlockConditions'],
      filePath,
      scopeScene,
      issues,
    );
    _validateEffectsList(
      nodeObj['completionEffects'],
      filePath,
      scopeScene,
      issues,
    );
  }

  void _validateConditionsList(
    dynamic conditionsRaw,
    String filePath,
    String scopeId,
    List<ValidationIssue> issues,
  ) {
    if (conditionsRaw == null) return;
    if (conditionsRaw is! List) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'INVALID_CONDITIONS_LIST',
          filePath: filePath,
          scopeId: scopeId,
          message: 'conditions must be a list.',
        ),
      );
      return;
    }
    for (final c in conditionsRaw) {
      if (c is! Map<String, dynamic>) continue;
      final type = (c['type'] ?? '').toString().trim();
      if (!validConditionTypes.contains(type)) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'INVALID_CONDITION_TYPE',
            filePath: filePath,
            scopeId: scopeId,
            message:
                'Unsupported condition type "$type". Allowed: ${validConditionTypes.join(", ")}.',
          ),
        );
      }
    }
  }

  void _validateEffectsList(
    dynamic effectsRaw,
    String filePath,
    String scopeId,
    List<ValidationIssue> issues,
  ) {
    if (effectsRaw == null) return;
    if (effectsRaw is! List) {
      issues.add(
        ValidationIssue(
          severity: ValidationSeverity.error,
          code: 'INVALID_EFFECTS_LIST',
          filePath: filePath,
          scopeId: scopeId,
          message: 'effects must be a list.',
        ),
      );
      return;
    }
    for (final e in effectsRaw) {
      if (e is! Map<String, dynamic>) continue;
      final type = (e['type'] ?? '').toString().trim();
      if (!validEffectTypes.contains(type)) {
        issues.add(
          ValidationIssue(
            severity: ValidationSeverity.error,
            code: 'INVALID_EFFECT_TYPE',
            filePath: filePath,
            scopeId: scopeId,
            message:
                'Unsupported effect type "$type". Allowed: ${validEffectTypes.join(", ")}.',
          ),
        );
      }
    }
  }
}
