import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/models/specialist_profile.dart';
import 'package:spaceless_syndicate_rpg/data/models/syllable_breakdown.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';

void main() {
  group('CaseRepository & Model Tests', () {
    late String jsonContent;
    late CaseRepository repository;

    setUp(() {
      repository = CaseRepository();
      final file = File('assets/cases/act1_night_market.json');
      jsonContent = file.readAsStringSync();
    });

    test('Loads Act 1 Night Market with 5 connected nodes', () {
      final caseFile = repository.loadFromString(jsonContent);

      expect(caseFile.caseId, 'case_01_vanishing_ledger');
      expect(caseFile.act, 1);
      expect(caseFile.nodes.length, 5);
      expect(caseFile.titleSk, 'Zmiznutý záznam o ryži');
      // Verify raw JSON directly for unmapped fields (storyIntro, storyOutro, linguisticTip)
      final rawMap = jsonDecode(jsonContent) as Map<String, dynamic>;
      expect(rawMap.containsKey('storyIntro'), isTrue);
      expect(rawMap.containsKey('storyOutro'), isTrue);
      expect(rawMap.containsKey('linguisticTip'), isTrue);
      expect(rawMap['storyIntro'], isNotEmpty);
      expect(rawMap['storyOutro'], isNotEmpty);
      expect(rawMap['linguisticTip'], isNotEmpty);


      final node1 = caseFile.nodes[0];
      expect(node1.sceneId, 'act1_market_stall_01');
      expect(node1.title, contains("Chapter 1: Uncle Somchai's Rice Stall"));
      expect(node1.titleSk, "Kapitola 1: Stánok s ryžou strýka Somchaia");
      expect(node1.hotspots.length, 2);

      // Verify Font Inspector hotspot
      final fontHotspot = node1.hotspots[0];
      expect(fontHotspot.type, 'FONT_INSPECTOR_PUZZLE');
      expect(fontHotspot.requiredSpecialist, SpecialistType.STREET_FIXER);
      expect(fontHotspot.corruptedFontText, 'ป้านข้าว');
      expect(fontHotspot.schoolFontReference, 'ร้านข้าว');
      expect(fontHotspot.explanationSk, contains("V tomto bezhlavom neónovom písme"));

      // Verify Spaceless Dialogue hotspot
      final dialogueHotspot = node1.hotspots[1];
      expect(dialogueHotspot.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot.rawContinuousThai, 'ฉันกินข้าวเมื่อวาน');
      expect(dialogueHotspot.validCutIndices, [3, 6, 10]);
      expect(dialogueHotspot.forbiddenVowelFrameCuts, [1, 7, 11, 12]);
      expect(dialogueHotspot.tokens.length, 4);

      // Verify SK translations in Tokens and Syllables
      final token1 = dialogueHotspot.tokens[0];
      expect(token1.sk, 'Ja / mňa');
      expect(token1.skph, 'čan');
      expect(token1.syllables[0].transcribedSyllableSk, 'čan');

      // Node 4 (previously Node 2): Alleyway Radio Box
      final node4 = caseFile.nodes[3];
      expect(node4.sceneId, 'act1_alley_radio_box');
      expect(node4.hotspots.first.type, 'KHAM_PHUAN_PUZZLE');
      expect(node4.hotspots.first.rawSlangPair, 'นาช้ำ');
      expect(node4.hotspots.first.decodedPair, 'น้ำชา');

      // Node 5 (previously Node 3): Smuggler Terminal
      final node5 = caseFile.nodes[4];
      expect(node5.sceneId, 'act1_canal_dock_05');
      expect(node5.titleFor('sk'), 'Kapitola 5: Terminál pašerákov a spis 2549');
      expect(node5.hotspots.first.rawContinuousThai, 'เขาส่งของคืนนี้');
      final dockFontHotspot = node5.hotspots.last;
      expect(dockFontHotspot.explanationFor('sk'), contains('V tomto bezhlavom neónovom písme'));
      expect(dockFontHotspot.explanationFor('en'), contains('In this headless neon font'));
    });

    test('SyllableBreakdown linguistic helpers', () {
      // 1. Mid class consonant (ก)
      final midSyllable = SyllableBreakdown(
        rawSyllable: 'กิน',
        initialConsonant: 'ก (k - mid class)',
        vowelPattern: 'ิ (short i)',
        finalConsonant: 'น (n - live sonorant)',
      );
      expect(midSyllable.consonantToneClass, 'mid');
      expect(midSyllable.isLiveSyllable, true);
      expect(midSyllable.vowelSpatialZone, 'top');

      // 2. High class consonant (ข) with mai tho
      final highSyllable = SyllableBreakdown(
        rawSyllable: 'ข้าว',
        initialConsonant: 'ข (kh - high class)',
        vowelPattern: 'า (long aa)',
        finalConsonant: 'ว (w - live sonorant)',
        toneMark: '้',
      );
      expect(highSyllable.consonantToneClass, 'high');
      expect(highSyllable.isLiveSyllable, true);
      expect(highSyllable.vowelSpatialZone, 'right');

      // 3. Low class consonant (ม) with compound vowel
      final lowCompound = SyllableBreakdown(
        rawSyllable: 'เมื่อ',
        initialConsonant: 'ม (m - low class)',
        vowelPattern: 'เ-ือ (uea compound)',
      );
      expect(lowCompound.consonantToneClass, 'low');
      expect(lowCompound.vowelSpatialZone, 'compound');

      // 4. Dead syllable (Kham Taai) ending with stop 'ก'
      final deadSyllable = SyllableBreakdown(
        rawSyllable: 'ผัก',
        initialConsonant: 'ผ (ph - high class)',
        vowelPattern: 'ั (short a)',
        finalConsonant: 'ก (k - stop)',
      );
      expect(deadSyllable.isLiveSyllable, false);

      // 5. Inherent vowel zone
      final inherentSyllable = SyllableBreakdown(
        rawSyllable: 'ส่ง',
        initialConsonant: 'ส (s - high class)',
        vowelPattern: 'Short o (inherent)',
        finalConsonant: 'ง (ng - live)',
      );
      expect(inherentSyllable.vowelSpatialZone, 'inherent');

      // 6. Fallback initial consonant from rawSyllable when initialConsonant descriptor is empty
      final fallbackSyllable = SyllableBreakdown(
        rawSyllable: 'กิ',
        initialConsonant: '',
        vowelPattern: 'ิ (short i)',
      );
      expect(fallbackSyllable.initialConsonantChar, 'ก');
      expect(fallbackSyllable.consonantToneClass, 'mid');

      // 7. Empty syllable returns unknown tone class
      const emptySyllable = SyllableBreakdown(
        rawSyllable: '',
        initialConsonant: '',
        vowelPattern: '',
      );
      expect(emptySyllable.consonantToneClass, 'unknown');
    });
  });
}
