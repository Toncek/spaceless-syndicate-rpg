import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/models/specialist_profile.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';

void main() {
  group('Act 4 Case JSON Tests', () {
    late String jsonContent;
    late CaseRepository repository;

    setUp(() {
      repository = CaseRepository();
      final file = File('assets/cases/act4_full_chapters.json');
      jsonContent = file.readAsStringSync();
    });

    test('Loads Act 4 Wat Molilok with 5 connected nodes', () {
      final caseFile = repository.loadFromString(jsonContent);

      expect(caseFile.caseId, 'case_04_wat_molilok');
      expect(caseFile.act, 4);
      expect(caseFile.district, 'WAT_MOLILOK_SANCTUARY');
      expect(caseFile.obecStage, 4);
      expect(caseFile.title, 'The Sanctuary of Silent Marks');
      expect(caseFile.titleSk, 'Svätyňa tichých znakov Wat Molilok');
      // Verify raw JSON directly for unmapped fields (storyIntro, storyOutro, linguisticTip)
      final rawMap = jsonDecode(jsonContent) as Map<String, dynamic>;
      expect(rawMap.containsKey('storyIntro'), isTrue);
      expect(rawMap.containsKey('storyOutro'), isTrue);
      expect(rawMap.containsKey('linguisticTip'), isTrue);
      expect(rawMap['storyIntro'], isNotEmpty);
      expect(rawMap['storyOutro'], isNotEmpty);
      expect(rawMap['linguisticTip'], isNotEmpty);

      expect(caseFile.nodes.length, 5);

      // Node 1: Chapter 16
      final node1 = caseFile.nodes[0];
      expect(node1.sceneId, 'act4_temple_gate_16');
      expect(node1.title, 'Chapter 16: The Temple Donor Stele');
      expect(node1.titleSk, 'Kapitola 16: Stéla darcov chrámu');
      expect(node1.hotspots.length, 1);
      
      final dialogueHotspot1 = node1.hotspots[0];
      expect(dialogueHotspot1.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot1.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot1.rawContinuousThai, 'นักการเมืองบริจาคเงินที่วัดโมฬีโลก');
      expect(dialogueHotspot1.validCutIndices, [11, 17, 21]);
      expect(dialogueHotspot1.tokens[0].id, 't1');
      expect(dialogueHotspot1.tokens[1].id, 't2');

      // Node 2: Chapter 17
      final node2 = caseFile.nodes[1];
      expect(node2.sceneId, 'act4_abbot_vault_17');
      expect(node2.title, 'Chapter 17: The Silent Karant Ledger');
      expect(node2.hotspots.length, 1);

      final dialogueHotspot2 = node2.hotspots[0];
      expect(dialogueHotspot2.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot2.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot2.rawContinuousThai, 'คนบริสุทธิ์ส่งหลักฐานทางโทรศัพท์');
      expect(dialogueHotspot2.validCutIndices, [11, 14, 21]);

      // Node 3: Chapter 18
      final node3 = caseFile.nodes[2];
      expect(node3.sceneId, 'act4_bell_tower_cell_18');
      expect(node3.title, 'Chapter 18: The Hostage Beneath the Bell');
      expect(node3.hotspots.length, 2);
      
      final phuanHotspot1 = node3.hotspots[0];
      expect(phuanHotspot1.type, 'KHAM_PHUAN_PUZZLE');
      expect(phuanHotspot1.requiredSpecialist, SpecialistType.PHONETIC_ANALYST);
      expect(phuanHotspot1.rawSlangPair, 'ขานพยัง');
      expect(phuanHotspot1.decodedPair, 'ขังพยาน');

      final dialogueHotspot3 = node3.hotspots[1];
      expect(dialogueHotspot3.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot3.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot3.rawContinuousThai, 'สส.บรรยินสั่งฆ่าสส.กอบกุลเมื่อปี๒๕๔๙');
      expect(dialogueHotspot3.validCutIndices, [9, 16, 25]);

      // Node 4: Chapter 19
      final node4 = caseFile.nodes[3];
      expect(node4.sceneId, 'act4_river_pier_19');
      expect(node4.title, 'Chapter 19: Article 157 Showdown');
      expect(node4.hotspots.length, 3);
      
      final fontHotspot1 = node4.hotspots[0];
      expect(fontHotspot1.type, 'FONT_INSPECTOR_PUZZLE');
      expect(fontHotspot1.requiredSpecialist, SpecialistType.STREET_FIXER);
      expect(fontHotspot1.lookAlikeGroup, ['บ', 'ป', 'ษ']);
      expect(fontHotspot1.corruptedFontText, 'บระเทศไทย');
      expect(fontHotspot1.schoolFontReference, 'ประเทศไทย');
      
      final phuanHotspot2 = node4.hotspots[1];
      expect(phuanHotspot2.type, 'KHAM_PHUAN_PUZZLE');
      expect(phuanHotspot2.requiredSpecialist, SpecialistType.PHONETIC_ANALYST);
      expect(phuanHotspot2.rawSlangPair, 'นาช้ำ');
      expect(phuanHotspot2.decodedPair, 'น้ำชา');

      final dialogueHotspot4 = node4.hotspots[2];
      expect(dialogueHotspot4.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot4.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot4.rawContinuousThai, 'เจ้าหน้าที่รัฐปฏิบัติหน้าที่โดยมิชอบตามมาตรา๑๕๗');
      expect(dialogueHotspot4.validCutIndices, [14, 28, 36]);

      // Node 5: Chapter 20
      final node5 = caseFile.nodes[4];
      expect(node5.sceneId, 'act4_criminal_court_20');
      expect(node5.title, 'Chapter 20: The Final Verdict');
      expect(node5.hotspots.length, 1);
      
      final dialogueHotspot5 = node5.hotspots[0];
      expect(dialogueHotspot5.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot5.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot5.rawContinuousThai, 'ความจริงเปิดเผยคนร้ายรับโทษประหารชีวิต');
      expect(dialogueHotspot5.validCutIndices, [8, 15, 21]);
    });

  });
}
