import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';

void main() {
  group('SrsCasebookService Tests', () {
    late SrsCasebookService service;

    setUp(() {
      service = SrsCasebookService();
    });

    test('Initial word registration and hypothesis tracking', () {
      service.registerWord(
        wordId: 'w_act1_01',
        th: 'ฉัน',
        confirmedEn: 'I / me',
        initialOpacity: 0.4,
      );

      final entry = service.getEntry('w_act1_01');
      expect(entry, isNotNull);
      expect(entry!.th, 'ฉัน');
      expect(entry.confirmedEn, 'I / me');
      expect(entry.inkOpacity, 0.4);
      expect(entry.srsInterval, 1);
      expect(service.hasPendingStreetInterception, false);

      service.updateHypothesis('w_act1_01', 'personal pronoun');
      expect(service.getEntry('w_act1_01')!.playerHypothesis, 'personal pronoun');
    });

    test('Recall without peeking strengthens ink and doubles interval', () {
      service.registerWord(
        wordId: 'w_act1_02',
        th: 'กิน',
        confirmedEn: 'eat',
        initialOpacity: 0.4,
      );

      service.recordRecallWithoutPeeking('w_act1_02');
      final entry = service.getEntry('w_act1_02')!;
      expect(entry.inkOpacity, 0.65);
      expect(entry.srsInterval, 2);

      service.recordRecallWithoutPeeking('w_act1_02');
      expect(entry.inkOpacity, 0.90);
      expect(entry.srsInterval, 4);
    });

    test('Casebook peek mid-interrogation triggers street interception and resets interval', () {
      service.registerWord(
        wordId: 'w_act1_03',
        th: 'ข้าว',
        confirmedEn: 'rice',
        initialOpacity: 0.8,
      );

      // Advance interval first
      service.recordRecallWithoutPeeking('w_act1_03');
      expect(service.getEntry('w_act1_03')!.srsInterval, 2);

      // Now peek mid-interrogation
      service.recordCasebookPeek('w_act1_03', isInterrogationActive: true);
      final entry = service.getEntry('w_act1_03')!;

      expect(entry.srsInterval, 1);
      expect(entry.peekedDuringInterrogation, true);
      expect(service.hasPendingStreetInterception, true);

      // Clear interception after encounter
      service.clearStreetInterception();
      expect(service.hasPendingStreetInterception, false);
      expect(entry.peekedDuringInterrogation, false);
    });
  });
}
