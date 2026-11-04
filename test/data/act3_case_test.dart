import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/models/case_models.dart';

void main() {
  group('Act 3 Broadcast Tower Case JSON Test', () {
    late CaseFile act3Case;

    setUpAll(() {
      final file = File('assets/cases/act3_broadcast_tower.json');
      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      act3Case = CaseFile.fromJson(jsonMap);
    });

    test('CaseFile parses correctly with 5 nodes', () {
      expect(act3Case.caseId, 'case_03_broadcast_tower');
      expect(act3Case.act, 3);
      expect(act3Case.district, 'BROADCAST_TOWER');
      expect(act3Case.obecStage, 3);
      expect(act3Case.title, 'The Broadcast Tower Cover-Up');
      expect(act3Case.titleSk, 'Kamufláž vo Vysielacej veži');
      expect(act3Case.nodes.length, 5);
    });

    test('Nodes contain story enrichment fields', () {
      final file = File('assets/cases/act3_broadcast_tower.json');
      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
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

    test('Node 1 (Chapter 11: Bullets in the Cement) correctly parsed', () {
      final node = act3Case.nodes[0];
      expect(node.sceneId, 'act3_relay_antenna_11');
      expect(node.title, 'Chapter 11: Bullets in the Cement');
      expect(node.titleSk, 'Kapitola 11: Zbrane v cemente');
      expect(node.connectedNodes, contains('act3_live_studio_12'));
      
      final kp = node.hotspots.firstWhere((h) => h.type == 'KHAM_PHUAN_PUZZLE');
      expect(kp.rawSlangPair, 'ปูในป่าน');
      expect(kp.decodedPair, 'ปืนในปูน');
      expect(kp.explanationEn, 'Rifles hidden inside cement trucks');
      expect(kp.explanationSk, 'Pušky ukryté v cisternách s cementom');

      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'ทหารบกถือปืนแบกปูนไปโบกตึก');
      expect(sd.validCutIndices, [6, 12, 18]);
      expect(sd.forbiddenVowelFrameCuts, [13, 19, 21]);
      expect(sd.tokens.length, 4);

      final tokenStr = sd.tokens.map((t) => t.th).join('');
      expect(tokenStr, sd.rawContinuousThai);
      expect(sd.tokens[0].en, 'army soldier');
      expect(sd.tokens[0].sk, 'pozemný vojak');
      expect(sd.tokens[3].en, 'to plaster the building');
      expect(sd.tokens[3].sk, 'omietnuť budovu');
    });

    test('Node 2 (Chapter 12: Live On Air Confession) correctly parsed', () {
      final node = act3Case.nodes[1];
      expect(node.sceneId, 'act3_live_studio_12');
      expect(node.title, 'Chapter 12: Live On Air Confession');
      expect(node.titleSk, 'Kapitola 12: Priznanie v priamom prenose');
      expect(node.connectedNodes, contains('act3_forensic_lab_13'));

      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'อดีตสส.ยิงตำรวจตาย');
      expect(sd.validCutIndices, [7, 10, 15]);
      expect(sd.tokens.length, 4);

      final tokenStr = sd.tokens.map((t) => t.th).join('');
      expect(tokenStr, sd.rawContinuousThai);
      expect(sd.tokens[0].en, 'former MP');
      expect(sd.tokens[0].sk, 'bývalý poslanec');
      expect(sd.tokens[3].en, 'dead');
      expect(sd.tokens[3].sk, 'na smrť');

      final kp = node.hotspots.firstWhere((h) => h.type == 'KHAM_PHUAN_PUZZLE');
      expect(kp.rawSlangPair, 'เสือใส่เสื้อ');
      expect(kp.decodedPair, 'เสื้อใต้เสื่อ');
      expect(kp.explanationEn, 'Tone minimal triad: เสือ (tiger, rising), เสื่อ (mat, low), เสื้อ (vest, falling)');
      expect(kp.explanationSk, 'Tónová trojica: เสือ (tiger), เสื่อ (rohož), เสื้อ (vesta)');
    });

    test('Node 3 (Chapter 13: The Expired Cocaine Sample) correctly parsed', () {
      final node = act3Case.nodes[2];
      expect(node.sceneId, 'act3_forensic_lab_13');
      expect(node.title, 'Chapter 13: The Expired Cocaine Sample');
      expect(node.titleSk, 'Kapitola 13: Premlčaná vzorka');
      expect(node.connectedNodes, contains('act3_interpol_desk_14'));

      final fi = node.hotspots.firstWhere((h) => h.type == 'FONT_INSPECTOR_PUZZLE');
      expect(fi.corruptedFontText, 'ยาบิด');
      expect(fi.schoolFontReference, 'ยาพิษ');
      expect(fi.lookAlikeGroup, ['บ', 'ป', 'ษ']);
      expect(fi.forgedCharIndex, 2);

      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'หมอซ่อนผลตรวจเลือดสีขาว');
      expect(sd.validCutIndices, [3, 7, 18]);
      expect(sd.forbiddenVowelFrameCuts, [15]);
      expect(sd.tokens.length, 4);

      final tokenStr = sd.tokens.map((t) => t.th).join('');
      expect(tokenStr, sd.rawContinuousThai);
      expect(sd.tokens[0].en, 'doctor');
      expect(sd.tokens[0].sk, 'lekár');
      expect(sd.tokens[3].en, 'white powder');
      expect(sd.tokens[3].sk, 'biela farba');
    });

    test('Node 4 (Chapter 14: The Vanishing Red Notice) correctly parsed', () {
      final node = act3Case.nodes[3];
      expect(node.sceneId, 'act3_interpol_desk_14');
      expect(node.title, 'Chapter 14: The Vanishing Red Notice');
      expect(node.titleSk, 'Kapitola 14: Miznúci obežník Interpolu');
      expect(node.connectedNodes, contains('act3_prosecutor_office_15'));

      final kp = node.hotspots.firstWhere((h) => h.type == 'KHAM_PHUAN_PUZZLE');
      expect(kp.rawSlangPair, 'บินไห');
      expect(kp.decodedPair, 'ใบหนี');

      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'ผู้ใหญ่สั่งให้ลบหมายจับไปไกล');
      expect(sd.validCutIndices, [7, 14, 23]);
      expect(sd.forbiddenVowelFrameCuts, [4, 12, 24, 26]);
      expect(sd.tokens.length, 4);

      final tokenStr = sd.tokens.map((t) => t.th).join('');
      expect(tokenStr, sd.rawContinuousThai);
      expect(sd.tokens[0].en, 'VIP official');
      expect(sd.tokens[0].sk, 'vysoký funkcionár');
      expect(sd.tokens[3].en, 'flee far away');
      expect(sd.tokens[3].sk, 'utiecť ďaleko');
    });

    test("Node 5 (Chapter 15: The Prosecutor's Drop Order) correctly parsed", () {
      final node = act3Case.nodes[4];
      expect(node.sceneId, 'act3_prosecutor_office_15');
      expect(node.title, "Chapter 15: The Prosecutor's Drop Order");
      expect(node.titleSk, 'Kapitola 15: Zrušenie obžaloby');
      expect(node.connectedNodes.isEmpty, true);

      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'หยุดคดีหรือพี่ชายตาย');
      expect(sd.validCutIndices, [4, 7, 11, 17]);
      expect(sd.tokens.length, 5);

      final tokenStr = sd.tokens.map((t) => t.th).join('');
      expect(tokenStr, sd.rawContinuousThai);
      expect(sd.tokens[0].en, 'stop');
      expect(sd.tokens[0].sk, 'zastav');
      expect(sd.tokens[4].en, 'dies');
      expect(sd.tokens[4].sk, 'zomrie');
    });
  });
}
