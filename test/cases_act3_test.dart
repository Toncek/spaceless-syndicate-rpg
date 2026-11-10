import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/models/case_models.dart';

void main() {
  group('Act 3 Broadcast Tower Case JSON Test', () {
    late CaseFile act3Case;

    setUpAll(() {
      final file = File('assets/cases/act3_full_chapters.json');
      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      act3Case = CaseFile.fromJson(jsonMap);
    });

    test('CaseFile parses correctly with 5 nodes', () {
      expect(act3Case.caseId, 'case_03_broadcast_tower');
      expect(act3Case.act, 3);
      expect(act3Case.district, 'BROADCAST_TOWER');
      expect(act3Case.obecStage, 3);
      expect(act3Case.nodes.length, 5);
    });

    test('Nodes contain story enrichment fields', () {
      final file = File('assets/cases/act3_full_chapters.json');
      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      
      final nodes = jsonMap['nodes'] as List<dynamic>;
      expect(nodes.length, 5);
      
      for (var node in nodes) {
        expect(node['introductionEn'], isNotNull);
        expect(node['introductionSk'], isNotNull);
        expect(node['fieldNotesEn'], isNotNull);
        expect(node['fieldNotesSk'], isNotNull);
        expect(node['cliffhangerEn'], isNotNull);
        expect(node['cliffhangerSk'], isNotNull);
      }
    });

    test('Spaceless Dialogue validation', () {
      for (var node in act3Case.nodes) {
        for (var hotspot in node.hotspots) {
          if (hotspot.type == 'SPACELESS_DIALOGUE') {
            expect(hotspot.rawContinuousThai, isNotEmpty);
            expect(hotspot.tokens, isNotEmpty);
            
            // Check that combined token th matches raw text length or contents
            String combinedTh = hotspot.tokens!.map((t) => t.th).join();
            expect(combinedTh, hotspot.rawContinuousThai);
            
            expect(hotspot.validCutIndices, isNotEmpty);
          }
        }
      }
    });

    test('Kham Phuan and Font Inspector validation', () {
      final file = File('assets/cases/act3_full_chapters.json');
      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      final nodes = jsonMap['nodes'] as List<dynamic>;
      
      for (var node in nodes) {
        final hotspots = node['hotspots'] as List<dynamic>? ?? [];
        for (var hotspotMap in hotspots) {
          final type = hotspotMap['type'] as String?;
          if (type == 'KHAM_PHUAN_PUZZLE') {
            expect(hotspotMap['rawSlangPair'], isNotEmpty);
            expect(hotspotMap['decodedPair'], isNotEmpty);
            expect(hotspotMap['explanationEn'], isNotEmpty);
            expect(hotspotMap['explanationSk'], isNotEmpty);
          } else if (type == 'FONT_INSPECTOR_PUZZLE') {
            expect(hotspotMap['corruptedFontText'], isNotEmpty);
            expect(hotspotMap['schoolFontReference'], isNotEmpty);
            expect(hotspotMap['lookAlikeGroup'], isNotEmpty);
            expect(hotspotMap['explanationEn'], isNotEmpty);
            expect(hotspotMap['explanationSk'], isNotEmpty);
          }
        }
      }
    });
  });
}
