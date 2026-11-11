import 'package:flutter/foundation.dart';
import 'specialist_profile.dart';
import 'story_schema_v2.dart';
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
  final List<String> prologueText;
  final List<String> prologueTextSk;
  final String introText;
  final String introTextSk;
  final String outroText;
  final String outroTextSk;

  const CaseFile({
    required this.caseId,
    required this.act,
    required this.district,
    required this.obecStage,
    required this.title,
    this.titleSk = '',
    required this.nodes,
    this.prologueText = const [],
    this.prologueTextSk = const [],
    this.introText = '',
    this.introTextSk = '',
    this.outroText = '',
    this.outroTextSk = '',
  });

  factory CaseFile.fromJson(Map<String, dynamic> json) {
    // Support standalone v2 ChapterDefinition JSON wrapped as a single-node CaseFile
    if (json['nodes'] == null &&
        (json['chapterId'] != null || json['sceneId'] != null)) {
      final chapterDef = ChapterDefinition.fromJson(json, strict: true);
      final node = chapterDef.toCaseNode();
      return CaseFile(
        caseId: (json['caseId'] ?? chapterDef.campaignId).toString(),
        act: chapterDef.act,
        district: (json['district'] ?? 'NIGHT_FOOD_MARKET').toString(),
        obecStage: (json['obecStage'] as num?)?.toInt() ?? chapterDef.act,
        title: chapterDef.title.forLang('en'),
        titleSk: chapterDef.title.forLang('sk'),
        nodes: [node],
        introText: node.introText,
        introTextSk: node.introTextSk,
        outroText: node.outroText,
        outroTextSk: node.outroTextSk,
      );
    }

    final titleLoc = LocalizedText.fromDynamic(
      json['title'],
      fallbackSk: (json['titleSk'] ?? '').toString(),
    );
    final actNum = (json['act'] as num?)?.toInt() ?? 1;

    return CaseFile(
      caseId: (json['caseId'] ?? '').toString(),
      act: actNum,
      district: (json['district'] ?? '').toString(),
      obecStage: (json['obecStage'] as num?)?.toInt() ?? actNum,
      title: titleLoc.en,
      titleSk: titleLoc.sk,
      nodes: (json['nodes'] as List<dynamic>?)
              ?.map(
                (n) => CaseNode.fromJson(
                  n as Map<String, dynamic>,
                  defaultAct: actNum,
                ),
              )
              .toList() ??
          [],
      prologueText: (json['prologueText'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      prologueTextSk: (json['prologueTextSk'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      introText: (json['actIntroEn'] ?? json['storyIntro'] ?? json['introText'] ?? '').toString(),
      introTextSk: (json['actIntroSk'] ?? json['storyIntroSk'] ?? json['introTextSk'] ?? '').toString(),
      outroText: (json['actEpilogueEn'] ?? json['storyOutro'] ?? json['outroText'] ?? '').toString(),
      outroTextSk: (json['actEpilogueSk'] ?? json['storyOutroSk'] ?? json['outroTextSk'] ?? '').toString(),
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
      'prologueText': prologueText,
      'prologueTextSk': prologueTextSk,
      'introText': introText,
      'introTextSk': introTextSk,
      'outroText': outroText,
      'outroTextSk': outroTextSk,
    };
  }

  String titleFor(String lang) {
    if (lang == 'sk' && titleSk.isNotEmpty) {
      return titleSk;
    }
    return title;
  }

  String introFor(String lang) {
    if (lang == 'sk' && introTextSk.isNotEmpty) return introTextSk;
    if (introText.isNotEmpty) return introText;
    return lang == 'sk'
        ? 'Neónové svetlá Bangkoku sa odrážajú v daždivej noci roku 2549. Zavraždený kapitán Siwakorn po sebe zanechal účtovnú knihu bez jediného medzerníka – kľúč k syndikátu, ktorý ovláda mesto cez skryté jazykové šifry.'
        : 'Rain-slicked neon reflects across Bangkok in the shadow of the 2549 blackout. Murdered Captain Siwakorn left behind a waterlogged ledger with every word space surgically erased—the key to a syndicate ruling the city through linguistic ciphers.';
  }

  List<String> prologuePagesFor(String lang) {
    if (lang == 'sk' && prologueTextSk.isNotEmpty) return prologueTextSk;
    if (prologueText.isNotEmpty) return prologueText;
    if (lang == 'sk') {
      return const [
        'KAPITOLA 0: VÝPADOK V ROKU 2549\n\nDážď zmýva neónové uličky nočného trhu v Bangkoku. V zatopenej uličke za stánkami našli telo policajného kapitána Siwakorna. V ruke zvieral premočenú účtovnú knihu, z ktorej niekto chirurgicky vymazal každú jednu medzeru medzi slovami.',
        'BEZMEDZERNÍKOVÝ SYNDIKÁT (แก๊งไร้ช่องว่าง)\n\nPodsvetie Bangkoku komunikuje priamo pred očami polície: falšuje bezslučkové korporátne neónové nápisy, skrýva príkazy do súvislého thajského textu bez medzier a kóduje vysielačky cez prešmyčky Kham Phuan.',
        'TVOJ FORENZNÝ TÍM\n\n• Cryptographer (Dr. Vanya): Reže súvislé thajské vety laserom na syntaktické bloky bez prerezania viazaných samohlások.\n• Street Fixer (Chai "The Crowbar"): Odhaľuje falošné neónové znaky pomocou lupy a terminálu LINE.\n• Phonetic Analyst (Noi "Echo"): Dešifruje šatrovanie Kham Phuan a tónové kontúry.',
        'CESTA K CHRÁMU WAT MOLILOK\n\nKaždá kapitola je novou stranou temného príbehu. Prečítaj si spis miesta činu, natrénuj si nové thajské slová v tréningovej minihre, vyrieš forenzné stopy a odomkni dramatický epilóg každej kapitoly!'
      ];
    }
    return const [
      'PROLOGUE: THE 2549 BLACKOUT\n\nMonsoon rain washes through the neon alleys of Bangkok\'s Night Food Market. In a flooded service lane, Police Captain Siwakorn was found dead—clutching a waterlogged paper ledger where every single space between words had been surgically erased.',
      'THE SPACELESS SYNDICATE (แก๊งไร้ช่องว่าง)\n\nBangkok\'s shadow cartel hides its operations in plain sight: forging loop-less corporate neon signs, burying assassination orders inside continuous spaceless Thai script, and scrambling radio frequencies with Kham Phuan spoonerisms.',
      'YOUR FORENSIC SPECIALISTS\n\n• Cryptographer (Dr. Vanya): Slices continuous Thai streams with the Syntactic Laser Cutter without rupturing bound vowel frames.\n• Street Fixer (Chai "The Crowbar"): Exposes forged neon characters with the Font Inspector Loupe & LINE Terminal.\n• Phonetic Analyst (Noi "Echo"): Inverts Kham Phuan street argot and tonal contours.',
      'THE TRAIL TO WAT MOLILOK\n\nEvery chapter unfolds like an interactive cyber-noir thriller book. Read the crime scene narrative, master the chapter\'s Thai words in the training minigames, solve the forensic clues, and unlock each chapter\'s cliffhanger!'
    ];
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
  final String introText;
  final String introTextSk;
  final String outroText;
  final String outroTextSk;
  final String linguisticTip;
  final String linguisticTipSk;
  final ChapterDefinition? chapterDefinition;

  const CaseNode({
    required this.sceneId,
    required this.title,
    this.titleSk = '',
    required this.backgroundAsset,
    required this.connectedNodes,
    required this.hotspots,
    this.introText = '',
    this.introTextSk = '',
    this.outroText = '',
    this.outroTextSk = '',
    this.linguisticTip = '',
    this.linguisticTipSk = '',
    this.chapterDefinition,
  });

  ChapterDefinition toChapterDefinition({int act = 1}) {
    return chapterDefinition ?? ChapterDefinition.fromCaseNode(this, act: act);
  }

  factory CaseNode.fromJson(
    Map<String, dynamic> json, {
    int defaultAct = 1,
    bool strictV2 = true,
  }) {
    final hasV2Fields = json['schemaVersion'] == 2 ||
        json.containsKey('openingBeats') ||
        json.containsKey('dialogueBeats') ||
        json.containsKey('dialogueSequences') ||
        json.containsKey('closingBeats') ||
        json.containsKey('choices') ||
        json.containsKey('evidenceOutputs') ||
        json.containsKey('learningObjectives') ||
        json.containsKey('unlockConditions') ||
        json.containsKey('completionEffects');

    final ChapterDefinition? parsedChapterDef = hasV2Fields
        ? ChapterDefinition.fromJson(
            json,
            defaultAct: defaultAct,
            strict: strictV2,
          )
        : null;

    final titleLoc = LocalizedText.fromDynamic(
      json['title'],
      fallbackSk: (json['titleSk'] ?? '').toString(),
    );

    final rawIntroEn = (json['storyIntroEn'] ??
            json['storyIntro'] ??
            json['introductionEn'] ??
            json['introText'] ??
            '')
        .toString();
    final rawIntroSk = (json['storyIntroSk'] ??
            json['introductionSk'] ??
            json['introTextSk'] ??
            '')
        .toString();

    final rawOutroEn = (json['storyOutroEn'] ??
            json['storyOutro'] ??
            json['cliffhangerEn'] ??
            json['outroText'] ??
            '')
        .toString();
    final rawOutroSk = (json['storyOutroSk'] ??
            json['cliffhangerSk'] ??
            json['outroTextSk'] ??
            '')
        .toString();

    final effectiveIntroEn = rawIntroEn.isNotEmpty
        ? rawIntroEn
        : (parsedChapterDef?.openingBeats
                .map((b) => b.text.forLang('en'))
                .join('\n\n') ??
            '');
    final effectiveIntroSk = rawIntroSk.isNotEmpty
        ? rawIntroSk
        : (parsedChapterDef?.openingBeats
                .map((b) => b.text.forLang('sk'))
                .join('\n\n') ??
            '');

    final effectiveOutroEn = rawOutroEn.isNotEmpty
        ? rawOutroEn
        : (parsedChapterDef?.closingBeats
                .map((b) => b.text.forLang('en'))
                .join('\n\n') ??
            '');
    final effectiveOutroSk = rawOutroSk.isNotEmpty
        ? rawOutroSk
        : (parsedChapterDef?.closingBeats
                .map((b) => b.text.forLang('sk'))
                .join('\n\n') ??
            '');

    final tipLoc = LocalizedText.fromDynamic(
      json['linguisticTipEn'] ?? json['linguisticTip'] ?? json['fieldNotesEn'] ?? '',
      fallbackSk:
          (json['linguisticTipSk'] ?? json['fieldNotesSk'] ?? '').toString(),
    );

    final hotspotsJson = (json['hotspots'] ?? json['clues']) as List<dynamic>?;

    return CaseNode(
      sceneId: (json['sceneId'] ?? json['chapterId'] ?? '').toString(),
      title: titleLoc.en,
      titleSk: titleLoc.sk,
      backgroundAsset: (json['backgroundAsset'] ?? '').toString(),
      connectedNodes: (json['connectedNodes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      hotspots: hotspotsJson
              ?.map((h) => SceneHotspot.fromJson(h as Map<String, dynamic>))
              .toList() ??
          [],
      introText: effectiveIntroEn,
      introTextSk: effectiveIntroSk,
      outroText: effectiveOutroEn,
      outroTextSk: effectiveOutroSk,
      linguisticTip: tipLoc.en,
      linguisticTipSk: tipLoc.sk,
      chapterDefinition: parsedChapterDef,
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
      'storyIntroEn': introText,
      'storyIntroSk': introTextSk,
      'storyOutroEn': outroText,
      'storyOutroSk': outroTextSk,
      'linguisticTipEn': linguisticTip,
      'linguisticTipSk': linguisticTipSk,
    };
  }

  String titleFor(String lang) {
    if (lang == 'sk' && titleSk.isNotEmpty) {
      return titleSk;
    }
    return title;
  }

  String introFor(String lang) {
    if (lang == 'sk' && introTextSk.isNotEmpty) return introTextSk;
    if (introText.isNotEmpty) return introText;
    return lang == 'sk'
        ? 'Dážď bubnuje na neónové pútače, keď tvoj forenzný tím vstupuje na miesto činu (${titleFor('sk')}). Každý nápis a výpoveď svedka tu skrýva stopu k vražde kapitána Siwakorna – preskúmaj dôkazy nižšie a odhaľ pravdu.'
        : 'Rain drums against the neon signs as your forensic team steps onto the scene (${titleFor('en')}). Every inscription and witness statement here conceals a link to Captain Siwakorn\'s murder—decode the evidence below to uncover the truth.';
  }

  String outroFor(String lang) {
    if (lang == 'sk' && outroTextSk.isNotEmpty) return outroTextSk;
    if (outroText.isNotEmpty) return outroText;
    return lang == 'sk'
        ? 'Rozlúštené thajské stopy do seba zapadajú! Dôkaz z tejto kapitoly odhaľuje ďalšie spojenie v sieti Bezmedzerníkového syndikátu a posiela tím priamo na ďalšie miesto činu...'
        : 'The decoded Thai clues snap into place! Evidence from this chapter exposes another link in the Spaceless Syndicate network, pointing your team directly to the next crime scene...';
  }

  String tipFor(String lang) {
    if (lang == 'sk' && linguisticTipSk.isNotEmpty) return linguisticTipSk;
    if (linguisticTip.isNotEmpty) return linguisticTip;
    return lang == 'sk'
        ? 'Forenzná poznámka OBEC: Všímaj si triedu začiatočnej spoluhlásky (Traiyang), viazané samohláskové rámce pred spoluhláskou a živé/mŕtve zakončenie slabiky.'
        : 'OBEC Forensic Note: Watch the initial consonant class (Traiyang), bound leading vowel frames before the consonant core, and live vs. dead syllable endings.';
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
