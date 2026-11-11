import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_schema_v2.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_state_models.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';

void main() {
  group('G03 — Content Schema v2 & Legacy Adapter Tests', () {
    late CaseRepository repository;

    setUp(() {
      repository = CaseRepository();
    });

    test('Loads Act I Chapter 1 v2 fixture with all required narrative, choice, evidence, and puzzle fields', () {
      final rawV2 = File('assets/cases/v2/ch01_rice_stall_v2.json').readAsStringSync();
      final chapterDef = repository.loadChapterDefinitionFromString(rawV2);

      expect(chapterDef.schemaVersion, 2);
      expect(chapterDef.campaignId, 'echoes_of_bangkok_s1');
      expect(chapterDef.act, 1);
      expect(chapterDef.chapterId, 'act1_market_stall_01');
      expect(chapterDef.sceneId, 'act1_market_stall_01');
      expect(
        chapterDef.title.forLang('en'),
        "Chapter 1: Uncle Somchai's Rice Stall",
      );
      expect(
        chapterDef.title.forLang('sk'),
        'Kapitola 1: Stánok s ryžou strýka Somchaia',
      );
      expect(chapterDef.learningObjectives.length, 2);
      expect(chapterDef.openingBeats.length, 2);
      expect(chapterDef.dialogueBeats.length, 3);
      expect(chapterDef.closingBeats.length, 1);

      // Choices and declarative effects
      expect(chapterDef.choices.length, 1);
      final choice = chapterDef.choices.first;
      expect(choice.id, 'somchai_interview_approach');
      expect(choice.options.length, 2);
      expect(choice.options[0].id, 'patient_reassure');
      expect(
        choice.options[0].effects.map((e) => e.type),
        containsAll([
          StoryEffectType.adjustRelationship,
          StoryEffectType.setFlag,
          StoryEffectType.updateEvidenceStatus,
        ]),
      );

      // Evidence outputs
      expect(chapterDef.evidenceOutputs.length, 2);
      expect(
        chapterDef.evidenceOutputs.first.evidenceId,
        'ev_ch01_sign_forgery',
      );
      expect(
        chapterDef.evidenceOutputs.first.reliability,
        EvidenceReliability.corroborated,
      );

      // Hotspots retained
      expect(chapterDef.hotspots.length, 2);
      expect(chapterDef.hotspots[0].id, 'neon_sign_forgery');
      expect(chapterDef.hotspots[1].id, 'witness_somchai_dialogue');
      expect(chapterDef.hotspotCarryoverEffects['neon_sign_forgery'], isNotEmpty);
    });

    test('Legacy chapter and v2 chapter both render through unified CaseNode / ChapterDefinition boundary', () {
      const legacyV1Json = '''
{
  "caseId": "legacy_v1_fixture",
  "act": 1,
  "district": "NIGHT_MARKET",
  "obecStage": 1,
  "title": "Legacy Act 1",
  "titleSk": "Staršie Dejstvo 1",
  "nodes": [
    {
      "sceneId": "legacy_node_01",
      "title": "Legacy Chapter",
      "titleSk": "Staršia Kapitola",
      "backgroundAsset": "assets/scenes/act1_market_stall_01.webp",
      "connectedNodes": [],
      "introductionEn": "Legacy intro EN.",
      "introductionSk": "Starší úvod SK.",
      "cliffhangerEn": "Legacy outro EN.",
      "cliffhangerSk": "Starší záver SK.",
      "hotspots": [
        {
          "id": "h1",
          "type": "FONT_INSPECTOR_PUZZLE",
          "requiredSpecialist": "STREET_FIXER",
          "position": {"x": 0.5, "y": 0.5},
          "corruptedFontText": "ร้านบิด",
          "schoolFontReference": "ร้านปิด",
          "lookAlikeGroup": ["บ", "ป", "ษ"],
          "forgedCharIndex": 4
        }
      ]
    }
  ]
}
''';
      final legacyCase = repository.loadFromString(legacyV1Json);
      final legacyNode = legacyCase.nodes.first;
      final adaptedLegacyChapter =
          legacyNode.toChapterDefinition(act: legacyCase.act);

      final v2Ch1Raw =
          File('assets/cases/v2/ch01_rice_stall_v2.json').readAsStringSync();
      final v2Case = repository.loadFromString(v2Ch1Raw);
      final v2Node1 = v2Case.nodes.first;
      final v2Chapter1 = v2Node1.toChapterDefinition(act: v2Case.act);

      // Both expose non-empty localized titles, opening beats, closing beats, and hotspots
      for (final chapter in [adaptedLegacyChapter, v2Chapter1]) {
        expect(chapter.title.forLang('en'), isNotEmpty);
        expect(chapter.title.forLang('sk'), isNotEmpty);
        expect(chapter.openingBeats, isNotEmpty);
        expect(chapter.closingBeats, isNotEmpty);
        expect(chapter.hotspots, isNotEmpty);
      }

      expect(adaptedLegacyChapter.schemaVersion, 1);
      expect(v2Chapter1.schemaVersion, 2);
      expect(v2Node1.introFor('en'), contains('Monsoon rain washes over'));
      expect(v2Node1.outroFor('sk'), contains('Sfalšovaný neónový nápis'));
    });

    test('Invalid condition and effect types fail validation predictably', () {
      expect(
        () => StoryCondition.fromJson({
          'type': 'evalArbitraryDartCode',
          'targetId': 'x',
        }),
        throwsA(isA<StorySchemaException>()),
      );

      expect(
        () => StoryEffect.fromJson({
          'type': 'deleteUserSaveDatabase',
          'targetId': 'y',
        }),
        throwsA(isA<StorySchemaException>()),
      );

      expect(
        () => StoryChoice.fromJson({
          'id': 'bad_choice',
          'prompt': {'en': 'Prompt', 'sk': 'Výzva'},
          'options': [],
        }),
        throwsA(isA<StorySchemaException>()),
      );
    });
  });
}
