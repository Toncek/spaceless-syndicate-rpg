import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/validation/case_content_validator.dart';

void main() {
  group('CaseContentValidator — Active Repository & Structural Rules', () {
    test('Active 4 case files pass structural validation and report NEEDS_THAI_REVIEW accurately', () {
      const validator = CaseContentValidator();
      final report = validator.validateActiveRepository();

      // Structural validity (0 errors)
      expect(
        report.errors,
        isEmpty,
        reason: 'Expected 0 structural errors, found: ${report.errors.join("\n")}',
      );
      expect(report.machineValid, isTrue);

      // Inventory totals across 4 acts
      expect(report.activeInventory.length, 4);
      expect(report.totalScenes, 20);
      expect(report.totalHotspots, 35);
      expect(report.totalTokens, 83);

      // Duplicate / inactive files detected and not silently treated as active
      expect(
        report.inactiveDuplicateFiles,
        containsAll([
          'assets/cases/act1_full_chapters.json',
          'assets/cases/act2_full_chapters.json',
          'assets/cases/act3_full_chapters.json',
          'assets/cases/act4_full_chapters.json',
        ]),
      );

      // Missing Thai metadata (phonetics/syllables/posTag) is reported as NEEDS_THAI_REVIEW, never fabricated
      expect(report.needsThaiReview, isNotEmpty);
      expect(
        report.needsThaiReview.any((i) => i.code == 'MISSING_TOKEN_SYLLABLE_BREAKDOWN'),
        isTrue,
      );
      expect(
        report.needsThaiReview.any((i) => i.code == 'MISSING_TOKEN_PHONETICS'),
        isTrue,
      );
    });

    test('Catches duplicate IDs, broken connectedNodes, missing assets, and invalid cut/token bounds', () {
      final validator = CaseContentValidator(
        assetExistsOverrides: (path) => path == 'assets/scenes/valid.webp',
      );

      final invalidCases = <String, Map<String, dynamic>>{
        'assets/cases/test_bad.json': {
          'caseId': 'case_bad',
          'act': 1,
          'title': 'Bad Case',
          'titleSk': 'Zlý prípad',
          'nodes': [
            {
              'sceneId': 'scene_1',
              'title': 'Scene 1',
              'titleSk': 'Scéna 1',
              'introText': 'Intro EN',
              'introTextSk': 'Intro SK',
              'outroText': 'Outro EN',
              'outroTextSk': 'Outro SK',
              'backgroundAsset': 'assets/scenes/missing.webp',
              'connectedNodes': ['non_existent_scene'],
              'hotspots': [
                {
                  'id': 'hs_1',
                  'type': 'SPACELESS_DIALOGUE',
                  'requiredSpecialist': 'INVALID_ROLE',
                  'position': {'x': 1.5, 'y': -0.2},
                  'rawContinuousThai': 'ตาดี',
                  'validCutIndices': [10],
                  'forbiddenVowelFrameCuts': [99],
                  'tokens': [
                    {
                      'id': 't1',
                      'th': 'ตา',
                      'en': 'grandpa',
                      'sk': 'dedo',
                    },
                    {
                      'id': 't1',
                      'th': 'ร้าย',
                      'en': 'bad',
                      'sk': 'zlý',
                    },
                  ],
                },
                {
                  'id': 'hs_1',
                  'type': 'UNKNOWN_PUZZLE',
                  'requiredSpecialist': 'CRYPTOGRAPHER',
                  'position': {'x': 0.5, 'y': 0.5},
                },
              ],
            },
            {
              'sceneId': 'scene_1',
              'title': 'Duplicate Scene',
              'titleSk': 'Duplicitná scéna',
              'introText': 'Intro EN',
              'introTextSk': 'Intro SK',
              'outroText': 'Outro EN',
              'outroTextSk': 'Outro SK',
              'backgroundAsset': 'assets/scenes/valid.webp',
              'connectedNodes': [],
              'hotspots': [
                {
                  'id': 'hs_font',
                  'type': 'FONT_INSPECTOR_PUZZLE',
                  'requiredSpecialist': 'STREET_FIXER',
                  'position': {'x': 0.5, 'y': 0.5},
                  'corruptedFontText': 'ป้าน',
                  'schoolFontReference': 'ร้าน',
                  'lookAlikeGroup': ['ร'],
                  'forgedCharIndex': 9,
                  'explanationEn': '',
                  'explanationSk': '',
                },
              ],
            },
          ],
        },
      };

      final report = validator.validateCaseMaps(invalidCases);
      expect(report.machineValid, isFalse);

      final errorCodes = report.errors.map((e) => e.code).toSet();
      expect(
        errorCodes,
        containsAll([
          'MISSING_BACKGROUND_ASSET_FILE',
          'UNRESOLVED_CONNECTED_NODE',
          'INVALID_SPECIALIST_TYPE',
          'HOTSPOT_POSITION_OUT_OF_RANGE',
          'VALID_CUT_OUT_OF_RANGE',
          'FORBIDDEN_CUT_OUT_OF_RANGE',
          'DUPLICATE_TOKEN_ID_IN_HOTSPOT',
          'TOKEN_CONCATENATION_MISMATCH',
          'DUPLICATE_HOTSPOT_ID',
          'INVALID_HOTSPOT_TYPE',
          'DUPLICATE_SCENE_ID',
          'FONT_PUZZLE_INVALID_GROUP',
          'FONT_PUZZLE_INDEX_OUT_OF_RANGE',
          'FONT_PUZZLE_MISSING_EXPLANATION',
        ]),
      );
    });

    test('Validates schema v2 choices, conditions, effects, and evidence IDs', () {
      final validator = CaseContentValidator(
        assetExistsOverrides: (_) => true,
      );

      final v2Map = <String, Map<String, dynamic>>{
        'assets/cases/v2_test.json': {
          'caseId': 'case_v2',
          'act': 1,
          'title': 'V2 Case',
          'titleSk': 'V2 Prípad',
          'nodes': [
            {
              'sceneId': 'ch01',
              'title': {'en': 'Chapter 1', 'sk': 'Kapitola 1'},
              'openingBeats': [
                {
                  'id': 'beat_1',
                  'speakerId': 'narrator',
                  'text': {'en': 'Hello', 'sk': 'Ahoj'},
                }
              ],
              'closingBeats': [
                {
                  'id': 'beat_2',
                  'speakerId': 'narrator',
                  'text': {'en': 'Bye', 'sk': 'Dovidenia'},
                }
              ],
              'backgroundAsset': 'assets/scenes/market_rice_stall.webp',
              'connectedNodes': [],
              'choices': [
                {
                  'id': 'choice_1',
                  'options': [
                    {
                      'id': 'opt_a',
                      'conditions': [
                        {'type': 'unknownCondition'}
                      ],
                      'effects': [
                        {'type': 'executeArbitraryCode'}
                      ],
                    }
                  ],
                }
              ],
              'evidenceOutputs': [
                {'evidenceId': 'ev_1'},
                {'evidenceId': 'ev_1'},
              ],
              'hotspots': [
                {
                  'id': 'hs_1',
                  'type': 'KHAM_PHUAN_PUZZLE',
                  'requiredSpecialist': 'PHONETIC_ANALYST',
                  'position': {'x': 0.5, 'y': 0.5},
                  'rawSlangPair': 'นาช้ำ',
                  'decodedPair': 'น้ำชา',
                  'explanationEn': 'Tea',
                  'explanationSk': 'Čaj',
                }
              ],
            }
          ],
        }
      };

      final report = validator.validateCaseMaps(v2Map);
      expect(report.machineValid, isFalse);
      final codes = report.errors.map((e) => e.code).toSet();
      expect(
        codes,
        containsAll([
          'INVALID_CONDITION_TYPE',
          'INVALID_EFFECT_TYPE',
          'DUPLICATE_EVIDENCE_ID',
        ]),
      );
    });
  });
}
