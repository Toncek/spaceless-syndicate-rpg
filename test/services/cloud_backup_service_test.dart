import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/models/cloud_backup_model.dart';
import 'package:spaceless_syndicate_rpg/data/models/specialist_profile.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';

void main() {
  group('CloudBackupModel Serialization', () {
    test('toJson and fromJson work correctly', () {
      final now = DateTime.now();
      
      final entry = CasebookWordEntry(
        wordId: 'test_word',
        th: 'ทดสอบ',
        confirmedEn: 'test',
        playerHypothesis: 'try',
        inkOpacity: 0.8,
        srsInterval: 2,
        peekedDuringInterrogation: true,
        lastReviewedAt: now,
      );

      final originalModel = CloudBackupModel(
        unlockedActs: {1, 2},
        solvedHotspotIds: {'hotspot_1', 'hotspot_2'},
        activeSpecialist: SpecialistType.STREET_FIXER,
        casebookEntries: [entry],
        appLanguage: 'sk',
        hasSeenTutorialV1: true,
        timestamp: now,
        schemaVersion: 1,
      );

      final jsonMap = originalModel.toJson();
      final restoredModel = CloudBackupModel.fromJson(jsonMap);

      expect(restoredModel.unlockedActs, {1, 2});
      expect(restoredModel.solvedHotspotIds, {'hotspot_1', 'hotspot_2'});
      expect(restoredModel.activeSpecialist, SpecialistType.STREET_FIXER);
      expect(restoredModel.appLanguage, 'sk');
      expect(restoredModel.hasSeenTutorialV1, true);
      expect(restoredModel.schemaVersion, 1);
      // DateTime parsing might lose some precision depending on format, 
      // but ISO8601 string parsing should retain most of it.
      expect(restoredModel.timestamp.difference(now).inMilliseconds.abs() < 1000, isTrue);

      expect(restoredModel.casebookEntries.length, 1);
      final restoredEntry = restoredModel.casebookEntries.first;
      
      expect(restoredEntry.wordId, 'test_word');
      expect(restoredEntry.th, 'ทดสอบ');
      expect(restoredEntry.confirmedEn, 'test');
      expect(restoredEntry.playerHypothesis, 'try');
      expect(restoredEntry.inkOpacity, 0.8);
      expect(restoredEntry.srsInterval, 2);
      expect(restoredEntry.peekedDuringInterrogation, true);
      expect(restoredEntry.lastReviewedAt?.difference(now).inMilliseconds.abs() ?? 1000, lessThan(1000));
    });
  });
}
