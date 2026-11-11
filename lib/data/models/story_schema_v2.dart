import 'package:flutter/foundation.dart';
import 'case_models.dart';
import 'story_state_models.dart';

class StorySchemaException implements Exception {
  final String message;
  const StorySchemaException(this.message);

  @override
  String toString() => 'StorySchemaException: $message';
}

/// Closed set of declarative story condition types.
/// Never allows arbitrary expressions or code execution from JSON.
enum StoryConditionType {
  flagEquals,
  flagExists,
  evidenceStatus,
  relationshipAtLeast,
  heatAtMost,
  chapterCompleted,
  clueSolved;

  static StoryConditionType parseStrict(String raw) {
    final trimmed = raw.trim();
    for (final value in StoryConditionType.values) {
      if (value.name == trimmed) {
        return value;
      }
    }
    throw StorySchemaException(
      'Unsupported StoryConditionType "$raw". Allowed: ${StoryConditionType.values.map((e) => e.name).join(", ")}',
    );
  }

  static StoryConditionType? tryParse(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    for (final value in StoryConditionType.values) {
      if (value.name == trimmed) {
        return value;
      }
    }
    return null;
  }
}

/// Closed set of declarative story effect types.
/// Never allows arbitrary expressions or code execution from JSON.
enum StoryEffectType {
  setFlag,
  addEvidence,
  updateEvidenceStatus,
  adjustRelationship,
  adjustHeat,
  unlockChapter,
  completeChapter;

  static StoryEffectType parseStrict(String raw) {
    final trimmed = raw.trim();
    for (final value in StoryEffectType.values) {
      if (value.name == trimmed) {
        return value;
      }
    }
    throw StorySchemaException(
      'Unsupported StoryEffectType "$raw". Allowed: ${StoryEffectType.values.map((e) => e.name).join(", ")}',
    );
  }

  static StoryEffectType? tryParse(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    for (final value in StoryEffectType.values) {
      if (value.name == trimmed) {
        return value;
      }
    }
    return null;
  }
}

enum ContentReviewStatus {
  machineValidated,
  needsThaiReview,
  needsLegalCulturalReview,
  humanReviewed;

  static ContentReviewStatus fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'humanreviewed':
      case 'human_reviewed':
        return ContentReviewStatus.humanReviewed;
      case 'needslegalculturalreview':
      case 'needs_legal_cultural_review':
        return ContentReviewStatus.needsLegalCulturalReview;
      case 'machinevalidated':
      case 'machine_validated':
        return ContentReviewStatus.machineValidated;
      case 'needsthaireview':
      case 'needs_thai_review':
      default:
        return ContentReviewStatus.needsThaiReview;
    }
  }
}

@immutable
class LocalizedText {
  final String en;
  final String sk;

  const LocalizedText({
    required this.en,
    this.sk = '',
  });

  String forLang(String lang) {
    if (lang == 'sk' && sk.trim().isNotEmpty) {
      return sk;
    }
    if (en.trim().isNotEmpty) {
      return en;
    }
    return sk;
  }

  bool get isEmpty => en.trim().isEmpty && sk.trim().isEmpty;
  bool get isNotEmpty => !isEmpty;

  Map<String, dynamic> toJson() => {
        'en': en,
        'sk': sk,
      };

  factory LocalizedText.fromDynamic(
    dynamic raw, {
    String fallbackSk = '',
  }) {
    if (raw is Map<String, dynamic>) {
      return LocalizedText(
        en: (raw['en'] ?? '').toString(),
        sk: (raw['sk'] ?? fallbackSk).toString(),
      );
    }
    if (raw is String) {
      return LocalizedText(
        en: raw,
        sk: fallbackSk,
      );
    }
    return LocalizedText(en: '', sk: fallbackSk);
  }
}

@immutable
class StoryCondition {
  final StoryConditionType type;
  final String targetId;
  final Object? expectedValue;
  final int threshold;

  const StoryCondition({
    required this.type,
    this.targetId = '',
    this.expectedValue,
    this.threshold = 0,
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        if (targetId.isNotEmpty) 'targetId': targetId,
        if (expectedValue != null) 'value': expectedValue,
        if (threshold != 0) 'threshold': threshold,
      };

  factory StoryCondition.fromJson(
    Map<String, dynamic> json, {
    bool strict = true,
  }) {
    final rawType = (json['type'] ?? '').toString();
    final parsedType = strict
        ? StoryConditionType.parseStrict(rawType)
        : (StoryConditionType.tryParse(rawType) ??
            (throw StorySchemaException('Invalid condition type: $rawType')));

    final targetId = (json['targetId'] ??
            json['flag'] ??
            json['evidenceId'] ??
            json['characterId'] ??
            json['chapterId'] ??
            json['clueId'] ??
            '')
        .toString()
        .trim();

    final rawValue = json['value'] ?? json['status'] ?? json['expectedValue'];
    final rawThreshold =
        (json['threshold'] ?? json['min'] ?? json['max'] ?? json['amount']);
    final threshold = rawThreshold is num ? rawThreshold.toInt() : 0;

    return StoryCondition(
      type: parsedType,
      targetId: targetId,
      expectedValue: rawValue,
      threshold: threshold,
    );
  }
}

@immutable
class StoryEffect {
  final StoryEffectType type;
  final String targetId;
  final Object? value;
  final int amount;
  final EvidenceRecord? evidenceRecord;

  const StoryEffect({
    required this.type,
    this.targetId = '',
    this.value,
    this.amount = 0,
    this.evidenceRecord,
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        if (targetId.isNotEmpty) 'targetId': targetId,
        if (value != null) 'value': value,
        if (amount != 0) 'amount': amount,
        if (evidenceRecord != null) 'evidence': evidenceRecord!.toJson(),
      };

  factory StoryEffect.fromJson(
    Map<String, dynamic> json, {
    bool strict = true,
  }) {
    final rawType = (json['type'] ?? '').toString();
    final parsedType = strict
        ? StoryEffectType.parseStrict(rawType)
        : (StoryEffectType.tryParse(rawType) ??
            (throw StorySchemaException('Invalid effect type: $rawType')));

    final targetId = (json['targetId'] ??
            json['flag'] ??
            json['evidenceId'] ??
            json['characterId'] ??
            json['chapterId'] ??
            '')
        .toString()
        .trim();

    final rawVal = json['value'] ?? json['status'] ?? json['reliability'];
    final rawAmt = json['amount'] ?? json['delta'];
    final amount = rawAmt is num ? rawAmt.toInt() : 0;

    EvidenceRecord? parsedEvidence;
    if (json['evidence'] is Map<String, dynamic>) {
      parsedEvidence =
          EvidenceRecord.fromJson(json['evidence'] as Map<String, dynamic>);
    } else if (parsedType == StoryEffectType.addEvidence &&
        targetId.isNotEmpty) {
      parsedEvidence = EvidenceRecord(
        evidenceId: targetId,
        sourceSceneId: (json['sourceSceneId'] ?? '').toString(),
        sourceHotspotId: (json['sourceHotspotId'] ?? '').toString(),
        titleEn: LocalizedText.fromDynamic(json['title']).en,
        titleSk: LocalizedText.fromDynamic(
          json['title'],
          fallbackSk: (json['titleSk'] ?? '').toString(),
        ).sk,
        summaryEn: LocalizedText.fromDynamic(json['summary']).en,
        summarySk: LocalizedText.fromDynamic(
          json['summary'],
          fallbackSk: (json['summarySk'] ?? '').toString(),
        ).sk,
        reliability: EvidenceReliability.fromString(
          (json['reliability'] ?? 'unverified').toString(),
        ),
        category: EvidenceEpistemicCategory.fromString(
          (json['category'] ?? 'uncertain').toString(),
        ),
      );
    }

    return StoryEffect(
      type: parsedType,
      targetId: targetId,
      value: rawVal,
      amount: amount,
      evidenceRecord: parsedEvidence,
    );
  }
}

@immutable
class StoryBeat {
  final String id;
  final String speakerId;
  final LocalizedText speakerLabel;
  final LocalizedText text;
  final String thaiText;
  final String thaiTransliteration;
  final List<LocalizedText> stagedHints;
  final List<StoryCondition> conditions;
  final List<StoryEffect> effects;

  const StoryBeat({
    required this.id,
    required this.speakerId,
    this.speakerLabel = const LocalizedText(en: ''),
    required this.text,
    this.thaiText = '',
    this.thaiTransliteration = '',
    this.stagedHints = const [],
    this.conditions = const [],
    this.effects = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'speakerId': speakerId,
        if (speakerLabel.isNotEmpty) 'speakerLabel': speakerLabel.toJson(),
        'text': text.toJson(),
        if (thaiText.isNotEmpty) 'thaiText': thaiText,
        if (thaiTransliteration.isNotEmpty)
          'thaiTransliteration': thaiTransliteration,
        if (stagedHints.isNotEmpty)
          'stagedHints': stagedHints.map((h) => h.toJson()).toList(),
        if (conditions.isNotEmpty)
          'conditions': conditions.map((c) => c.toJson()).toList(),
        if (effects.isNotEmpty)
          'effects': effects.map((e) => e.toJson()).toList(),
      };

  factory StoryBeat.fromJson(
    Map<String, dynamic> json, {
    bool strict = true,
  }) {
    final id = (json['id'] ?? '').toString().trim();
    if (strict && id.isEmpty) {
      throw const StorySchemaException('StoryBeat id must be non-empty.');
    }
    final speakerId = (json['speakerId'] ?? 'narrator').toString().trim();
    final speakerLabel = LocalizedText.fromDynamic(
      json['speakerLabel'],
      fallbackSk: (json['speakerLabelSk'] ?? '').toString(),
    );
    final text = LocalizedText.fromDynamic(
      json['text'],
      fallbackSk: (json['textSk'] ?? '').toString(),
    );

    final hintsRaw = json['stagedHints'];
    final hints = <LocalizedText>[];
    if (hintsRaw is List) {
      for (final h in hintsRaw) {
        hints.add(LocalizedText.fromDynamic(h));
      }
    }

    final conds = _parseConditions(json['conditions'], strict: strict);
    final effs = _parseEffects(json['effects'], strict: strict);

    return StoryBeat(
      id: id,
      speakerId: speakerId,
      speakerLabel: speakerLabel,
      text: text,
      thaiText: (json['thaiText'] ?? '').toString(),
      thaiTransliteration: (json['thaiTransliteration'] ?? '').toString(),
      stagedHints: hints,
      conditions: conds,
      effects: effs,
    );
  }
}

@immutable
class ChoiceOption {
  final String id;
  final LocalizedText label;
  final LocalizedText responseText;
  final String responseBeatId;
  final List<StoryCondition> conditions;
  final List<StoryEffect> effects;

  const ChoiceOption({
    required this.id,
    required this.label,
    this.responseText = const LocalizedText(en: ''),
    this.responseBeatId = '',
    this.conditions = const [],
    this.effects = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label.toJson(),
        if (responseText.isNotEmpty) 'responseText': responseText.toJson(),
        if (responseBeatId.isNotEmpty) 'responseBeatId': responseBeatId,
        if (conditions.isNotEmpty)
          'conditions': conditions.map((c) => c.toJson()).toList(),
        if (effects.isNotEmpty)
          'effects': effects.map((e) => e.toJson()).toList(),
      };

  factory ChoiceOption.fromJson(
    Map<String, dynamic> json, {
    bool strict = true,
  }) {
    final id = (json['id'] ?? '').toString().trim();
    if (strict && id.isEmpty) {
      throw const StorySchemaException('ChoiceOption id must be non-empty.');
    }
    return ChoiceOption(
      id: id,
      label: LocalizedText.fromDynamic(
        json['label'],
        fallbackSk: (json['labelSk'] ?? '').toString(),
      ),
      responseText: LocalizedText.fromDynamic(
        json['responseText'],
        fallbackSk: (json['responseTextSk'] ?? '').toString(),
      ),
      responseBeatId: (json['responseBeatId'] ?? '').toString().trim(),
      conditions: _parseConditions(json['conditions'], strict: strict),
      effects: _parseEffects(json['effects'], strict: strict),
    );
  }
}

@immutable
class StoryChoice {
  final String id;
  final LocalizedText prompt;
  final List<StoryCondition> conditions;
  final List<ChoiceOption> options;

  const StoryChoice({
    required this.id,
    required this.prompt,
    this.conditions = const [],
    required this.options,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'prompt': prompt.toJson(),
        if (conditions.isNotEmpty)
          'conditions': conditions.map((c) => c.toJson()).toList(),
        'options': options.map((o) => o.toJson()).toList(),
      };

  factory StoryChoice.fromJson(
    Map<String, dynamic> json, {
    bool strict = true,
  }) {
    final id = (json['id'] ?? '').toString().trim();
    if (strict && id.isEmpty) {
      throw const StorySchemaException('StoryChoice id must be non-empty.');
    }
    final rawOptions = json['options'];
    if (strict && (rawOptions is! List || rawOptions.isEmpty)) {
      throw StorySchemaException(
        'StoryChoice "$id" must contain a non-empty options list.',
      );
    }
    final options = <ChoiceOption>[];
    if (rawOptions is List) {
      for (final opt in rawOptions) {
        if (opt is Map<String, dynamic>) {
          options.add(ChoiceOption.fromJson(opt, strict: strict));
        }
      }
    }
    return StoryChoice(
      id: id,
      prompt: LocalizedText.fromDynamic(
        json['prompt'],
        fallbackSk: (json['promptSk'] ?? '').toString(),
      ),
      conditions: _parseConditions(json['conditions'], strict: strict),
      options: options,
    );
  }
}

@immutable
class ChapterDefinition {
  static const int currentSchemaVersion = 2;

  final int schemaVersion;
  final String campaignId;
  final int act;
  final String chapterId;
  final String sceneId;
  final LocalizedText title;
  final String backgroundAsset;
  final List<String> connectedNodes;
  final List<String> learningObjectives;
  final List<String> prerequisites;
  final LocalizedText linguisticTip;
  final List<StoryBeat> openingBeats;
  final List<StoryBeat> dialogueBeats;
  final List<StoryBeat> closingBeats;
  final List<StoryChoice> choices;
  final List<SceneHotspot> hotspots;
  final List<EvidenceRecord> evidenceOutputs;
  final Map<String, List<StoryEffect>> hotspotCarryoverEffects;
  final List<StoryCondition> unlockConditions;
  final List<StoryEffect> completionEffects;
  final ContentReviewStatus reviewStatus;

  const ChapterDefinition({
    this.schemaVersion = currentSchemaVersion,
    this.campaignId = StoryState.defaultCampaignId,
    required this.act,
    required this.chapterId,
    required this.sceneId,
    required this.title,
    required this.backgroundAsset,
    this.connectedNodes = const [],
    this.learningObjectives = const [],
    this.prerequisites = const [],
    this.linguisticTip = const LocalizedText(en: ''),
    this.openingBeats = const [],
    this.dialogueBeats = const [],
    this.closingBeats = const [],
    this.choices = const [],
    this.hotspots = const [],
    this.evidenceOutputs = const [],
    this.hotspotCarryoverEffects = const {},
    this.unlockConditions = const [],
    this.completionEffects = const [],
    this.reviewStatus = ContentReviewStatus.needsThaiReview,
  });

  /// Converts a legacy v1 `CaseNode` (or a v2-enriched `CaseNode`) into the
  /// unified `ChapterDefinition` boundary.
  factory ChapterDefinition.fromCaseNode(
    CaseNode node, {
    int act = 1,
    String campaignId = StoryState.defaultCampaignId,
  }) {
    if (node.chapterDefinition != null) {
      return node.chapterDefinition!;
    }
    final opening = <StoryBeat>[
      if (node.introText.isNotEmpty || node.introTextSk.isNotEmpty)
        StoryBeat(
          id: '${node.sceneId}_legacy_intro',
          speakerId: 'narrator',
          text: LocalizedText(
            en: node.introFor('en'),
            sk: node.introFor('sk'),
          ),
        ),
    ];
    final closing = <StoryBeat>[
      if (node.outroText.isNotEmpty || node.outroTextSk.isNotEmpty)
        StoryBeat(
          id: '${node.sceneId}_legacy_outro',
          speakerId: 'narrator',
          text: LocalizedText(
            en: node.outroFor('en'),
            sk: node.outroFor('sk'),
          ),
        ),
    ];

    return ChapterDefinition(
      schemaVersion: 1,
      campaignId: campaignId,
      act: act,
      chapterId: node.sceneId,
      sceneId: node.sceneId,
      title: LocalizedText(
        en: node.titleFor('en'),
        sk: node.titleFor('sk'),
      ),
      backgroundAsset: node.backgroundAsset,
      connectedNodes: node.connectedNodes,
      linguisticTip: LocalizedText(
        en: node.tipFor('en'),
        sk: node.tipFor('sk'),
      ),
      openingBeats: opening,
      closingBeats: closing,
      hotspots: node.hotspots,
    );
  }

  /// Converts this `ChapterDefinition` into a `CaseNode` so all existing screens
  /// and puzzle widgets work through the standard `CaseFile` / `CaseNode` API.
  CaseNode toCaseNode() {
    final introEn = openingBeats.isNotEmpty
        ? openingBeats.map((b) => b.text.forLang('en')).join('\n\n')
        : '';
    final introSk = openingBeats.isNotEmpty
        ? openingBeats.map((b) => b.text.forLang('sk')).join('\n\n')
        : '';
    final outroEn = closingBeats.isNotEmpty
        ? closingBeats.map((b) => b.text.forLang('en')).join('\n\n')
        : '';
    final outroSk = closingBeats.isNotEmpty
        ? closingBeats.map((b) => b.text.forLang('sk')).join('\n\n')
        : '';

    return CaseNode(
      sceneId: sceneId,
      title: title.forLang('en'),
      titleSk: title.forLang('sk'),
      backgroundAsset: backgroundAsset,
      connectedNodes: connectedNodes,
      hotspots: hotspots,
      introText: introEn,
      introTextSk: introSk,
      outroText: outroEn,
      outroTextSk: outroSk,
      linguisticTip: linguisticTip.forLang('en'),
      linguisticTipSk: linguisticTip.forLang('sk'),
      chapterDefinition: this,
    );
  }

  factory ChapterDefinition.fromJson(
    Map<String, dynamic> json, {
    int defaultAct = 1,
    String defaultCampaignId = StoryState.defaultCampaignId,
    bool strict = true,
  }) {
    final sceneId =
        (json['sceneId'] ?? json['chapterId'] ?? '').toString().trim();
    final chapterId = (json['chapterId'] ?? sceneId).toString().trim();
    if (strict && sceneId.isEmpty) {
      throw const StorySchemaException(
        'ChapterDefinition requires a non-empty sceneId or chapterId.',
      );
    }

    final title = LocalizedText.fromDynamic(
      json['title'],
      fallbackSk: (json['titleSk'] ?? '').toString(),
    );
    if (strict && title.isEmpty) {
      throw StorySchemaException(
        'ChapterDefinition "$sceneId" requires a non-empty title.',
      );
    }

    final tip = LocalizedText.fromDynamic(
      json['linguisticTip'] ??
          json['linguisticTipEn'] ??
          json['fieldNotesEn'] ??
          '',
      fallbackSk: (json['linguisticTipSk'] ?? json['fieldNotesSk'] ?? '')
          .toString(),
    );

    final openingBeats = _parseBeats(json['openingBeats'], strict: strict);
    final dialogueBeats = _parseBeats(
      json['dialogueBeats'] ?? json['dialogueSequences'],
      strict: strict,
    );
    final closingBeats = _parseBeats(json['closingBeats'], strict: strict);

    // Legacy fallback if openingBeats / closingBeats are omitted
    final legacyIntroEn = (json['storyIntroEn'] ??
            json['storyIntro'] ??
            json['introductionEn'] ??
            json['introText'] ??
            '')
        .toString();
    final legacyIntroSk = (json['storyIntroSk'] ??
            json['introductionSk'] ??
            json['introTextSk'] ??
            '')
        .toString();
    final effectiveOpening = openingBeats.isNotEmpty
        ? openingBeats
        : (legacyIntroEn.isNotEmpty || legacyIntroSk.isNotEmpty)
            ? [
                StoryBeat(
                  id: '${sceneId}_intro',
                  speakerId: 'narrator',
                  text: LocalizedText(en: legacyIntroEn, sk: legacyIntroSk),
                )
              ]
            : const <StoryBeat>[];

    final legacyOutroEn = (json['storyOutroEn'] ??
            json['storyOutro'] ??
            json['cliffhangerEn'] ??
            json['outroText'] ??
            '')
        .toString();
    final legacyOutroSk = (json['storyOutroSk'] ??
            json['cliffhangerSk'] ??
            json['outroTextSk'] ??
            '')
        .toString();
    final effectiveClosing = closingBeats.isNotEmpty
        ? closingBeats
        : (legacyOutroEn.isNotEmpty || legacyOutroSk.isNotEmpty)
            ? [
                StoryBeat(
                  id: '${sceneId}_outro',
                  speakerId: 'narrator',
                  text: LocalizedText(en: legacyOutroEn, sk: legacyOutroSk),
                )
              ]
            : const <StoryBeat>[];

    final choicesRaw = json['choices'];
    final choices = <StoryChoice>[];
    if (choicesRaw is List) {
      for (final c in choicesRaw) {
        if (c is Map<String, dynamic>) {
          choices.add(StoryChoice.fromJson(c, strict: strict));
        }
      }
    }

    final hotspotsRaw = json['hotspots'] ?? json['clues'];
    final hotspots = <SceneHotspot>[];
    final hotspotEffects = <String, List<StoryEffect>>{};
    if (hotspotsRaw is List) {
      for (final h in hotspotsRaw) {
        if (h is Map<String, dynamic>) {
          final hs = SceneHotspot.fromJson(h);
          hotspots.add(hs);
          if (h['onSolvedEffects'] is List) {
            hotspotEffects[hs.id] = _parseEffects(
              h['onSolvedEffects'],
              strict: strict,
            );
          }
        }
      }
    }

    final evidenceOutputs = <EvidenceRecord>[];
    final rawEvOutputs = json['evidenceOutputs'];
    if (rawEvOutputs is List) {
      for (final item in rawEvOutputs) {
        if (item is Map<String, dynamic>) {
          final rec = EvidenceRecord.fromJson({
            'sourceSceneId': sceneId,
            ...item,
          });
          if (strict && rec.evidenceId.isEmpty) {
            throw StorySchemaException(
              'EvidenceRecord in "$sceneId" requires non-empty evidenceId.',
            );
          }
          evidenceOutputs.add(rec);
        } else if (item is String && item.trim().isNotEmpty) {
          evidenceOutputs.add(
            EvidenceRecord(
              evidenceId: item.trim(),
              sourceSceneId: sceneId,
            ),
          );
        }
      }
    }

    final reviewRaw = json['contentReview'];
    ContentReviewStatus reviewStatus = ContentReviewStatus.needsThaiReview;
    if (reviewRaw is Map<String, dynamic>) {
      reviewStatus =
          ContentReviewStatus.fromString(reviewRaw['status']?.toString());
    } else if (reviewRaw is String) {
      reviewStatus = ContentReviewStatus.fromString(reviewRaw);
    }

    return ChapterDefinition(
      schemaVersion:
          (json['schemaVersion'] as num?)?.toInt() ?? currentSchemaVersion,
      campaignId: (json['campaignId'] ?? defaultCampaignId).toString(),
      act: (json['act'] as num?)?.toInt() ?? defaultAct,
      chapterId: chapterId,
      sceneId: sceneId,
      title: title,
      backgroundAsset: (json['backgroundAsset'] ?? '').toString(),
      connectedNodes: (json['connectedNodes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      learningObjectives: (json['learningObjectives'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      prerequisites: (json['prerequisites'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      linguisticTip: tip,
      openingBeats: effectiveOpening,
      dialogueBeats: dialogueBeats,
      closingBeats: effectiveClosing,
      choices: choices,
      hotspots: hotspots,
      evidenceOutputs: evidenceOutputs,
      hotspotCarryoverEffects: hotspotEffects,
      unlockConditions:
          _parseConditions(json['unlockConditions'], strict: strict),
      completionEffects:
          _parseEffects(json['completionEffects'], strict: strict),
      reviewStatus: reviewStatus,
    );
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'campaignId': campaignId,
        'act': act,
        'chapterId': chapterId,
        'sceneId': sceneId,
        'title': title.toJson(),
        'backgroundAsset': backgroundAsset,
        'connectedNodes': connectedNodes,
        'learningObjectives': learningObjectives,
        'prerequisites': prerequisites,
        'linguisticTip': linguisticTip.toJson(),
        'openingBeats': openingBeats.map((b) => b.toJson()).toList(),
        'dialogueBeats': dialogueBeats.map((b) => b.toJson()).toList(),
        'closingBeats': closingBeats.map((b) => b.toJson()).toList(),
        'choices': choices.map((c) => c.toJson()).toList(),
        'hotspots': hotspots.map((h) => h.toJson()).toList(),
        'evidenceOutputs': evidenceOutputs.map((e) => e.toJson()).toList(),
        'unlockConditions': unlockConditions.map((c) => c.toJson()).toList(),
        'completionEffects': completionEffects.map((e) => e.toJson()).toList(),
        'contentReview': {'status': reviewStatus.name},
      };
}

List<StoryBeat> _parseBeats(dynamic raw, {required bool strict}) {
  if (raw == null) return const [];
  if (raw is! List) {
    if (strict) {
      throw const StorySchemaException('Beats field must be a JSON list.');
    }
    return const [];
  }
  final result = <StoryBeat>[];
  for (final item in raw) {
    if (item is Map<String, dynamic>) {
      result.add(StoryBeat.fromJson(item, strict: strict));
    }
  }
  return result;
}

List<StoryCondition> _parseConditions(dynamic raw, {required bool strict}) {
  if (raw == null) return const [];
  if (raw is! List) {
    if (strict) {
      throw const StorySchemaException('Conditions field must be a JSON list.');
    }
    return const [];
  }
  final result = <StoryCondition>[];
  for (final item in raw) {
    if (item is Map<String, dynamic>) {
      result.add(StoryCondition.fromJson(item, strict: strict));
    }
  }
  return result;
}

List<StoryEffect> _parseEffects(dynamic raw, {required bool strict}) {
  if (raw == null) return const [];
  if (raw is! List) {
    if (strict) {
      throw const StorySchemaException('Effects field must be a JSON list.');
    }
    return const [];
  }
  final result = <StoryEffect>[];
  for (final item in raw) {
    if (item is Map<String, dynamic>) {
      result.add(StoryEffect.fromJson(item, strict: strict));
    }
  }
  return result;
}
