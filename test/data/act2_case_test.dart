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
      final file = File('assets/cases/act2_neon_transit.json');
      jsonContent = file.readAsStringSync();
    });

    test('Loads Act 2 Neon Transit with 3 connected nodes', () {
      final caseFile = repository.loadFromString(jsonContent);

      expect(caseFile.caseId, 'case_02_phantom_cargo');
      expect(caseFile.act, 2);
      expect(caseFile.district, 'NEON_TRANSIT_HUB');
      expect(caseFile.obecStage, 2);
      expect(caseFile.title, 'The Phantom Cargo of Bang Sue');
      expect(caseFile.nodes.length, 3);

      // Node 1: Bang Sue Station Concourse
      final node1 = caseFile.nodes[0];
      expect(node1.sceneId, 'act2_station_concourse');
      expect(node1.title, 'Bang Sue Station Concourse');
      expect(node1.hotspots.length, 1);
      
      final fontHotspot = node1.hotspots[0];
      expect(fontHotspot.type, 'FONT_INSPECTOR_PUZZLE');
      expect(fontHotspot.requiredSpecialist, SpecialistType.STREET_FIXER);
      expect(fontHotspot.lookAlikeGroup, ['ต', 'ด', 'ค']);
      expect(fontHotspot.corruptedFontText, 'คลาด');
      expect(fontHotspot.schoolFontReference, 'ตลาด');

      // Node 2: Platform 9 Cargo Bay
      final node2 = caseFile.nodes[1];
      expect(node2.sceneId, 'act2_cargo_platform');
      expect(node2.hotspots.length, 1);
      
      final dialogueHotspot = node2.hotspots[0];
      expect(dialogueHotspot.type, 'SPACELESS_DIALOGUE');
      expect(dialogueHotspot.requiredSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(dialogueHotspot.rawContinuousThai, 'ตำรวจตรวจกล่องหนัก');
      expect(dialogueHotspot.validCutIndices, [6, 11, 16]);
      expect(dialogueHotspot.tokens.length, 4);

      // Node 3: Signal Dispatch Tower
      final node3 = caseFile.nodes[2];
      expect(node3.sceneId, 'act2_signal_tower');
      expect(node3.hotspots.length, 1);
      
      final phuanHotspot = node3.hotspots[0];
      expect(phuanHotspot.type, 'KHAM_PHUAN_PUZZLE');
      expect(phuanHotspot.requiredSpecialist, SpecialistType.PHONETIC_ANALYST);
      expect(phuanHotspot.rawSlangPair, 'ตามี');
      expect(phuanHotspot.decodedPair, 'ตีมา');
    });

    test('Verify accurate consonantToneClass mapping for words like ตำรวจ, ตรวจ, กล่อง, หนัก', () {
      final caseFile = repository.loadFromString(jsonContent);
      final dialogueHotspot = caseFile.nodes[1].hotspots[0];
      final tokens = dialogueHotspot.tokens;

      // 1. ตำรวจ (tam-ruat)
      final tamSyllable = tokens[0].syllables[0];
      expect(tamSyllable.rawSyllable, 'ตำ');
      expect(tamSyllable.consonantToneClass, 'mid'); // ต (mid class)
      
      final ruatSyllable = tokens[0].syllables[1];
      expect(ruatSyllable.rawSyllable, 'รวจ');
      expect(ruatSyllable.consonantToneClass, 'low'); // ร (low class)

      // 2. ตรวจ (truat)
      final truatSyllable = tokens[1].syllables[0];
      expect(truatSyllable.rawSyllable, 'ตรวจ');
      expect(truatSyllable.consonantToneClass, 'mid'); // ต (mid class)
      
      // 3. กล่อง (klong)
      final klongSyllable = tokens[2].syllables[0];
      expect(klongSyllable.rawSyllable, 'กล่อง');
      expect(klongSyllable.consonantToneClass, 'mid'); // ก (mid class)
      
      // 4. หนัก (nak)
      final nakSyllable = tokens[3].syllables[0];
      expect(nakSyllable.rawSyllable, 'หนัก');
      expect(nakSyllable.consonantToneClass, 'high'); // ห (high class)
    });
  });
}
