import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';

void main() {
  group('SrsCasebookService Tests', () {
    late SrsCasebookService service;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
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

    test('Casebook entries are persisted and loaded via SharedPreferences', () async {
      service.registerWord(
        wordId: 'w_test_save',
        th: 'บันทึก',
        confirmedEn: 'save',
        initialOpacity: 1.0,
      );
      service.updateHypothesis('w_test_save', 'to store');
      service.recordRecallWithoutPeeking('w_test_save');

      await service.saveToPrefs();

      final newService = SrsCasebookService();
      await newService.loadFromPrefs();

      final loadedEntry = newService.getEntry('w_test_save');
      expect(loadedEntry, isNotNull);
      expect(loadedEntry!.th, 'บันทึก');
      expect(loadedEntry.confirmedEn, 'save');
      expect(loadedEntry.playerHypothesis, 'to store');
      expect(loadedEntry.inkOpacity, 1.0); // clamped to 1.0
      expect(loadedEntry.srsInterval, 2);
      expect(loadedEntry.repetitions, 1);
    });

    test('G11 non-destructive consultation preserves learned mastery and tracks consultationCount', () {
      service.registerWord(
        wordId: 'w_act4_karant',
        th: 'บริสุทธิ์',
        confirmedEn: 'innocent',
        initialOpacity: 0.5,
      );

      service.recordRecallWithoutPeeking('w_act4_karant');
      service.recordRecallWithoutPeeking('w_act4_karant');
      final beforeLookup = service.getEntry('w_act4_karant')!;
      final learnedOpacity = beforeLookup.inkOpacity;
      final learnedReps = beforeLookup.repetitions;
      final learnedEase = beforeLookup.easeFactor;
      expect(learnedReps, 2);
      expect(learnedOpacity, 1.0);

      // Non-destructive helpful lookup outside interrogation
      service.recordHelpfulLookup('w_act4_karant', schedulePractice: false);
      expect(beforeLookup.consultationCount, 1);
      expect(beforeLookup.inkOpacity, learnedOpacity);
      expect(beforeLookup.repetitions, learnedReps);
      expect(beforeLookup.easeFactor, learnedEase);
      expect(service.hasPendingStreetInterception, isFalse);

      // Even an interrogation peek schedules near-term review (srsInterval = 1)
      // without wiping out repetitions, easeFactor, or inkOpacity
      service.recordCasebookPeek('w_act4_karant', isInterrogationActive: true);
      expect(beforeLookup.consultationCount, 2);
      expect(beforeLookup.srsInterval, 1);
      expect(beforeLookup.inkOpacity, learnedOpacity);
      expect(beforeLookup.repetitions, learnedReps);
      expect(beforeLookup.easeFactor, learnedEase);
      expect(service.hasPendingStreetInterception, isTrue);
    });
  });
}
