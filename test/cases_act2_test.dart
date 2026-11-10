import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/models/specialist_profile.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';

void main() {
  group('Act 2 Case JSON Tests', () {
    late String jsonContent;
    late CaseRepository repository;

    setUp(() {
      repository = CaseRepository();
      final file = File('assets/cases/act2_full_chapters.json');
      jsonContent = file.readAsStringSync();
    });

    test('Loads Act 2 Neon Transit with 5 connected nodes', () {
      final caseFile = repository.loadFromString(jsonContent);

      expect(caseFile.caseId, 'case_02_phantom_cargo');
      expect(caseFile.act, 2);
      expect(caseFile.district, 'NEON_TRANSIT_HUB');
      expect(caseFile.obecStage, 2);
      expect(caseFile.title, 'The Neon Transit Hub Conspiracy');
      expect(caseFile.titleSk, 'Konšpirácia v Neónovom dopravnom uzle');
      // Verify raw JSON directly for unmapped fields (storyIntro, storyOutro, linguisticTip)
      final rawMap = jsonDecode(jsonContent) as Map<String, dynamic>;
      expect(rawMap.containsKey('storyIntro'), isTrue);
      expect(rawMap.containsKey('storyOutro'), isTrue);
      expect(rawMap.containsKey('linguisticTip'), isTrue);
      expect(rawMap['storyIntro'], isNotEmpty);
      expect(rawMap['storyOutro'], isNotEmpty);
      expect(rawMap['linguisticTip'], isNotEmpty);

      expect(caseFile.nodes.length, 5);

      // Node 1: Chapter 6
      final node1 = caseFile.nodes[0];
      expect(node1.sceneId, 'act2_station_concourse');
      expect(node1.title, 'Chapter 6: The 79 km/h Miracle');
      expect(node1.titleSk, 'Kapitola 6: Zázrak 79 km/h');
      expect(node1.hotspots.length, 2);
      
      final fontHotspot1 = node1.hotspots[0];
      expect(fontHotspot1.type, 'FONT_INSPECTOR_PUZZLE');
      expect(fontHotspot1.requiredSpecialist, SpecialistType.STREET_FIXER);
      expect(fontHotspot1.lookAlikeGroup, ['ด', 'ค', 'ต']);
      expect(fontHotspot1.corruptedFontText, 'ดวามเร็ว');
      expect(fontHotspot1.schoolFontReference, 'ความเร็ว');

      final dialogueHotspot1 = node1.hotspots[1];
      expect(dialogueHotspot1.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot1.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot1.rawContinuousThai, 'เขาขับรถเร็วมากเมื่อคืน');
      expect(dialogueHotspot1.validCutIndices, [3, 6, 8, 15]);
      expect(dialogueHotspot1.tokens[0].id, 'w_act2_01');
      expect(dialogueHotspot1.tokens[1].id, 'w_act2_02');

      // Node 2: Chapter 7
      final node2 = caseFile.nodes[1];
      expect(node2.sceneId, 'act2_bus_depot_07');
      expect(node2.title, 'Chapter 7: The Witness Who Saw 60 km/h');
      
      final fontHotspot2 = node2.hotspots[0];
      expect(fontHotspot2.type, 'FONT_INSPECTOR_PUZZLE');
      expect(fontHotspot2.requiredSpecialist, SpecialistType.STREET_FIXER);
      expect(fontHotspot2.lookAlikeGroup, ['ข', 'ช', 'ซ']);
      expect(fontHotspot2.corruptedFontText, 'ซื่อตั๋วเชียงใหม่');
      expect(fontHotspot2.schoolFontReference, 'ซื้อตั๋วเชียงใหม่');

      final dialogueHotspot2 = node2.hotspots[1];
      expect(dialogueHotspot2.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot2.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot2.rawContinuousThai, 'พยานโกหกตำรวจ');
      expect(dialogueHotspot2.validCutIndices, [4, 8]);

      // Node 3: Chapter 8
      final node3 = caseFile.nodes[2];
      expect(node3.sceneId, 'act2_bts_cafe_08');
      expect(node3.title, 'Chapter 8: The LINE Bank Slip Forgery');
      
      final fontHotspot3 = node3.hotspots[0];
      expect(fontHotspot3.type, 'FONT_INSPECTOR_PUZZLE');
      expect(fontHotspot3.requiredSpecialist, SpecialistType.STREET_FIXER);
      expect(fontHotspot3.lookAlikeGroup, ['พ', 'ฟ', 'ผ', 'ฝ']);
      expect(fontHotspot3.corruptedFontText, 'ฟากเงิน');
      expect(fontHotspot3.schoolFontReference, 'ฝากเงิน');

      final dialogueHotspot3 = node3.hotspots[1];
      expect(dialogueHotspot3.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot3.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot3.rawContinuousThai, 'พี่ชายฝากเงินเข้าบัญชี');
      expect(dialogueHotspot3.validCutIndices, [6, 9, 13]);

      // Node 4: Chapter 9
      final node4 = caseFile.nodes[3];
      expect(node4.sceneId, 'act2_highway_ambush_09');
      expect(node4.title, 'Chapter 9: The Midnight Motorcycle Crash');
      
      final phuanHotspot = node4.hotspots[0];
      expect(phuanHotspot.type, 'KHAM_PHUAN_PUZZLE');
      expect(phuanHotspot.requiredSpecialist, SpecialistType.PHONETIC_ANALYST);
      expect(phuanHotspot.rawSlangPair, 'ซอนมื้อถือ');
      expect(phuanHotspot.decodedPair, 'ซ่อนมือถือ');

      final dialogueHotspot4 = node4.hotspots[1];
      expect(dialogueHotspot4.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot4.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot4.rawContinuousThai, 'คนร้ายตามฆ่าฉันที่ถนน');
      expect(dialogueHotspot4.validCutIndices, [6, 12, 15]);

      // Node 5: Chapter 10
      final node5 = caseFile.nodes[4];
      expect(node5.sceneId, 'act2_vibhavadi_footbridge_10');
      expect(node5.title, 'Chapter 10: The Footbridge Ghost of 2549');
      
      final fontHotspot5 = node5.hotspots[0];
      expect(fontHotspot5.type, 'FONT_INSPECTOR_PUZZLE');
      expect(fontHotspot5.requiredSpecialist, SpecialistType.STREET_FIXER);
      expect(fontHotspot5.lookAlikeGroup, ['ด', 'ต', 'ค']);
      expect(fontHotspot5.corruptedFontText, 'ดวามจริง');
      expect(fontHotspot5.schoolFontReference, 'ความจริง');

      final dialogueHotspot5 = node5.hotspots[1];
      expect(dialogueHotspot5.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot5.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot5.rawContinuousThai, 'ลุงขับแท็กซี่ชนรถถัง');
      expect(dialogueHotspot5.validCutIndices, [3, 6, 13, 15]);
    });

    test('Verify accurate consonantToneClass mapping for words across 5 nodes', () {
      final caseFile = repository.loadFromString(jsonContent);
      
      // Node 1: เขาขับ
      final tokens1 = caseFile.nodes[0].hotspots[1].tokens;
      expect(tokens1[0].syllables[0].consonantToneClass, 'high'); // เขา (ข)
      expect(tokens1[1].syllables[0].consonantToneClass, 'high'); // ขับ (ข)
      
      // Node 2: พยาน
      final tokens2 = caseFile.nodes[1].hotspots[1].tokens;
      expect(tokens2[0].syllables[0].consonantToneClass, 'low'); // พยาน (พ)
      expect(tokens2[0].syllables[1].consonantToneClass, 'low'); // พยาน (ย)

      // Node 3: ฝาก
      final tokens3 = caseFile.nodes[2].hotspots[1].tokens;
      expect(tokens3[1].syllables[0].consonantToneClass, 'high'); // ฝาก (ฝ)

      // Node 4: คนร้าย
      final tokens4 = caseFile.nodes[3].hotspots[1].tokens;
      expect(tokens4[0].syllables[0].consonantToneClass, 'low'); // คน (ค)
      expect(tokens4[0].syllables[1].consonantToneClass, 'low'); // ร้าย (ร)

      // Node 5: ลุง
      final tokens5 = caseFile.nodes[4].hotspots[1].tokens;
      expect(tokens5[0].syllables[0].consonantToneClass, 'low'); // ลุง (ล)
    });
  });
}
