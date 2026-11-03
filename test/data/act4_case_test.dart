import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';

void main() {
  group('Act 4 Case JSON Tests', () {
    late String jsonContent;
    late CaseRepository repository;

    setUp(() {
      repository = CaseRepository();
      final file = File('assets/cases/act4_wat_molilok.json');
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
      expect(caseFile.nodes.length, 5);

      // Node 1: Chapter 16
      final node1 = caseFile.nodes[0];
      expect(node1.sceneId, 'act4_temple_gate_16');
      expect(node1.title, 'Chapter 16: The Temple Donor Stele');
      expect(node1.titleSk, 'Kapitola 16: Stéla darcov chrámu');
      expect(node1.hotspots.length, 1);
      final h1 = node1.hotspots[0];
      expect(h1.type, 'SPACELESS_DIALOGUE');
      expect(h1.rawContinuousThai, 'นักการเมืองบริจาคเงินที่วัดโมฬีโลก');
      expect(h1.validCutIndices, [11, 17, 21]);

      // Node 2: Chapter 17
      final node2 = caseFile.nodes[1];
      expect(node2.sceneId, 'act4_abbot_vault_17');
      expect(node2.title, 'Chapter 17: The Silent Karant Ledger');
      expect(node2.titleSk, 'Kapitola 17: Kniha tichých znakov');
      expect(node2.hotspots.length, 1);
      final h2 = node2.hotspots[0];
      expect(h2.type, 'SPACELESS_DIALOGUE');
      expect(h2.rawContinuousThai, 'คนบริสุทธิ์ส่งหลักฐานทางโทรศัพท์');
      expect(h2.validCutIndices, [11, 14, 21]);

      // Node 3: Chapter 18
      final node3 = caseFile.nodes[2];
      expect(node3.sceneId, 'act4_bell_tower_cell_18');
      expect(node3.title, 'Chapter 18: The Hostage Beneath the Bell');
      expect(node3.titleSk, 'Kapitola 18: Rukojemník pod zvonicou');
      expect(node3.hotspots.length, 2);
      final h3_1 = node3.hotspots[0];
      expect(h3_1.type, 'KHAM_PHUAN_PUZZLE');
      expect(h3_1.rawSlangPair, 'ขานพยัง');
      expect(h3_1.decodedPair, 'ขังพยาน');
      final h3_2 = node3.hotspots[1];
      expect(h3_2.type, 'SPACELESS_DIALOGUE');
      expect(h3_2.rawContinuousThai, 'สส.บรรยินสั่งฆ่าสส.กอบกุลเมื่อปี๒๕๔๙');
      expect(h3_2.validCutIndices, [9, 16, 25]);

      // Node 4: Chapter 19
      final node4 = caseFile.nodes[3];
      expect(node4.sceneId, 'act4_river_pier_19');
      expect(node4.title, 'Chapter 19: Article 157 Showdown');
      expect(node4.titleSk, 'Kapitola 19: Konfrontácia podľa § 157');
      expect(node4.hotspots.length, 3);
      final h4_1 = node4.hotspots[0];
      expect(h4_1.type, 'FONT_INSPECTOR_PUZZLE');
      expect(h4_1.corruptedFontText, 'บระเทศไทย');
      expect(h4_1.schoolFontReference, 'ประเทศไทย');
      final h4_2 = node4.hotspots[1];
      expect(h4_2.type, 'KHAM_PHUAN_PUZZLE');
      expect(h4_2.rawSlangPair, 'นาช้ำ');
      expect(h4_2.decodedPair, 'น้ำชา');
      final h4_3 = node4.hotspots[2];
      expect(h4_3.type, 'SPACELESS_DIALOGUE');
      expect(h4_3.rawContinuousThai, 'เจ้าหน้าที่รัฐปฏิบัติหน้าที่โดยมิชอบตามมาตรา๑๕๗');
      expect(h4_3.validCutIndices, [14, 28, 36]);

      // Node 5: Chapter 20
      final node5 = caseFile.nodes[4];
      expect(node5.sceneId, 'act4_criminal_court_20');
      expect(node5.title, 'Chapter 20: The Final Verdict');
      expect(node5.titleSk, 'Kapitola 20: Záverečný rozsudok');
      expect(node5.hotspots.length, 1);
      final h5 = node5.hotspots[0];
      expect(h5.type, 'SPACELESS_DIALOGUE');
      expect(h5.rawContinuousThai, 'ความจริงเปิดเผยคนร้ายรับโทษประหารชีวิต');
      expect(h5.validCutIndices, [8, 15, 21]);
    });

    test('Verify token concatenation matches rawContinuousThai', () {
      final caseFile = repository.loadFromString(jsonContent);

      for (var node in caseFile.nodes) {
        for (var hotspot in node.hotspots) {
          if (hotspot.type == 'SPACELESS_DIALOGUE') {
            final concatenated = hotspot.tokens.map((t) => t.th).join('');
            expect(concatenated, hotspot.rawContinuousThai);
            
            // Check that tokens split at validCutIndices
            var currentLength = 0;
            var indices = <int>[];
            for (var i = 0; i < hotspot.tokens.length - 1; i++) {
              currentLength += hotspot.tokens[i].th.length;
              indices.add(currentLength);
            }
            expect(indices, hotspot.validCutIndices);
          }
        }
      }
    });

    test('Verify EN and SK translations are present', () {
      final caseFile = repository.loadFromString(jsonContent);

      for (var node in caseFile.nodes) {
        expect(node.title, isNotEmpty);
        expect(node.titleSk, isNotEmpty);
        for (var hotspot in node.hotspots) {
          if (hotspot.type == 'SPACELESS_DIALOGUE') {
            for (var token in hotspot.tokens) {
              expect(token.en, isNotEmpty);
              expect(token.sk, isNotEmpty);
            }
          }
        }
      }
    });

    test('Nodes contain story enrichment fields', () {
      
      final Map<String, dynamic> jsonMap = jsonDecode(jsonContent);
      final nodes = jsonMap['nodes'] as List<dynamic>;

      for (var node in nodes) {
        expect(node['introductionEn'], isNotEmpty);
        expect(node['introductionSk'], isNotEmpty);
        expect(node['fieldNotesEn'], isNotEmpty);
        expect(node['fieldNotesSk'], isNotEmpty);
        expect(node['cliffhangerEn'], isNotEmpty);
        expect(node['cliffhangerSk'], isNotEmpty);
      }
    });
  });
}
