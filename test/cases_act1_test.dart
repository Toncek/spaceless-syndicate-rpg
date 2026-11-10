import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/models/case_models.dart';

void main() {
  group('Act 1 Night Market Case JSON Test', () {
    late CaseFile act1Case;

    setUpAll(() {
      final file = File('assets/cases/act1_full_chapters.json');
      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      act1Case = CaseFile.fromJson(jsonMap);
    });

    test('CaseFile parses correctly with 5 nodes', () {
      expect(act1Case.caseId, 'case_01_night_market');
      expect(act1Case.act, 1);
      expect(act1Case.district, 'NIGHT_FOOD_MARKET');
      expect(act1Case.obecStage, 1);
      expect(act1Case.title, 'The Vanishing Rice Ledger');
      expect(act1Case.titleSk, 'Zmiznutý záznam o ryži');
      expect(act1Case.nodes.length, 5);
    });

    test('Nodes contain story enrichment fields', () {
      final file = File('assets/cases/act1_full_chapters.json');
      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      final nodes = jsonMap['nodes'] as List<dynamic>;

      for (var node in nodes) {
        expect(node['storyIntroEn'] ?? node['storyIntro'] ?? node['introductionEn'] ?? node['introText'], isNotNull);
      }
    });

    test('Node 1 (Chapter 1) correctly parsed', () {
      final node = act1Case.nodes[0];
      expect(node.title, "Chapter 1: The Vanishing Rice Ledger");
      
      final fi = node.hotspots.firstWhere((h) => h.type == 'FONT_INSPECTOR_PUZZLE');
      expect(fi.corruptedFontText, 'ป้านข้าว');
      expect(fi.schoolFontReference, 'ร้านข้าว');
      expect(fi.lookAlikeGroup, ['ร', 'ป', 'บ']);
      expect(fi.forgedCharIndex, 0);

      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'ฉันกินข้าวเมื่อวาน');
    });

    test('Node 2 (Chapter 2) correctly parsed', () {
      final node = act1Case.nodes[1];
      expect(node.title, "Chapter 2: The Chauffeur's Confession");
      
      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'ตาดีดูรถโต');
    });

    test('Node 3 (Chapter 3) correctly parsed', () {
      final node = act1Case.nodes[2];
      expect(node.title, "Chapter 3: The Banquet of 24 Badges");
      
      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'ตำรวจปิดปากพยาน');
    });

    test('Node 4 (Chapter 4) correctly parsed', () {
      final node = act1Case.nodes[3];
      expect(node.title, "Chapter 4: The Khlong Server Recovery");

      final kp = node.hotspots.firstWhere((h) => h.type == 'KHAM_PHUAN_PUZZLE');
      expect(kp.rawSlangPair, 'นาช้ำ');
      expect(kp.decodedPair, 'น้ำชา');
      
      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'บอสจ่ายค่าน้ำชาวันนี้');
    });

    test('Node 5 (Chapter 5) correctly parsed', () {
      final node = act1Case.nodes[4];
      expect(node.title, "Chapter 5: The Smuggler's LINE Terminal");

      final sd = node.hotspots.firstWhere((h) => h.type == 'SPACELESS_DIALOGUE');
      expect(sd.rawContinuousThai, 'อู่บางกอกซ่อมรถเมื่อวาน');
      expect(sd.validCutIndices, [9, 13, 15]);
      expect(sd.tokens.length, 4);

      final tokenStr = sd.tokens.map((t) => t.th).join('');
      expect(tokenStr, sd.rawContinuousThai);
      expect(sd.tokens[0].en, 'Bangkok Garage');
      expect(sd.tokens[0].sk, 'Garáž Bangkok');
      expect(sd.tokens[3].en, 'yesterday');
      expect(sd.tokens[3].sk, 'včera');
    });
  });
}
