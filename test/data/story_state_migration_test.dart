import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spaceless_syndicate_rpg/data/models/specialist_profile.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_state_models.dart';
import 'package:spaceless_syndicate_rpg/models/cloud_backup_model.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';
import 'package:spaceless_syndicate_rpg/services/story_progress_repository.dart';

void main() {
  group('G02 — StoryState & CloudBackupModel Schema v1 -> v2 Migration', () {
    test('Loads existing schema-version-1 backup and preserves all v1 fields', () {
      final now = DateTime.utc(2026, 11, 11, 12, 0, 0);
      final v1Json = <String, dynamic>{
        'unlockedActs': [1, 2],
        'solvedHotspotIds': ['neon_sign_forgery', 'witness_somchai_dialogue'],
        'activeSpecialist': 'STREET_FIXER',
        'casebookEntries': [
          {
            'wordId': 'w_act1_01',
            'th': 'ฉัน',
            'confirmedEn': 'I / me',
            'playerHypothesis': 'I',
            'inkOpacity': 0.9,
            'srsInterval': 4,
            'easeFactor': 2.5,
            'repetitions': 2,
            'peekedDuringInterrogation': false,
            'lastReviewedAt': now.toIso8601String(),
          }
        ],
        'appLanguage': 'sk',
        'hasSeenTutorialV1': true,
        'timestamp': now.toIso8601String(),
        'schemaVersion': 1,
      };

      final v1Backup = CloudBackupModel.fromJson(v1Json);
      expect(v1Backup.schemaVersion, 1);
      expect(v1Backup.unlockedActs, {1, 2});
      expect(
        v1Backup.solvedHotspotIds,
        {'neon_sign_forgery', 'witness_somchai_dialogue'},
      );
      expect(v1Backup.activeSpecialist, SpecialistType.STREET_FIXER);
      expect(v1Backup.casebookEntries.length, 1);
      expect(v1Backup.casebookEntries.first.wordId, 'w_act1_01');
      expect(v1Backup.appLanguage, 'sk');
      expect(v1Backup.hasSeenTutorialV1, isTrue);
      expect(v1Backup.storyState, isNull);

      // Derived effectiveStoryState initializes safely from v1 fields
      final derived = v1Backup.effectiveStoryState;
      expect(derived.schemaVersion, 2);
      expect(derived.currentAct, 2);
      expect(derived.currentChapterId, 'act2_station_concourse');
      expect(
        derived.unlockedChapterIds,
        containsAll(['act1_market_stall_01', 'act2_station_concourse']),
      );
      expect(
        derived.solvedClueIds,
        {'neon_sign_forgery', 'witness_somchai_dialogue'},
      );
      expect(derived.syndicateHeat, 0);
      expect(derived.storyFlags, isEmpty);
      expect(derived.evidence, isEmpty);
      expect(derived.choiceHistory, isEmpty);
    });

    test('Migrates schema-version-1 backup to version-2 preserving every v1 field', () {
      final now = DateTime.utc(2026, 11, 11, 12, 0, 0);
      final entry = CasebookWordEntry(
        wordId: 'w_act1_03',
        th: 'ข้าว',
        confirmedEn: 'rice',
        inkOpacity: 1.0,
        srsInterval: 6,
      );
      final v1Model = CloudBackupModel(
        unlockedActs: {1, 2, 3},
        solvedHotspotIds: {'hs_a', 'hs_b'},
        activeSpecialist: SpecialistType.PHONETIC_ANALYST,
        casebookEntries: [entry],
        appLanguage: 'en',
        hasSeenTutorialV1: true,
        timestamp: now,
        schemaVersion: 1,
      );

      final v2Model = v1Model.migrateToV2();
      expect(v2Model.schemaVersion, 2);
      expect(v2Model.unlockedActs, {1, 2, 3});
      expect(v2Model.solvedHotspotIds, {'hs_a', 'hs_b'});
      expect(v2Model.activeSpecialist, SpecialistType.PHONETIC_ANALYST);
      expect(v2Model.casebookEntries.length, 1);
      expect(v2Model.casebookEntries.first.th, 'ข้าว');
      expect(v2Model.appLanguage, 'en');
      expect(v2Model.hasSeenTutorialV1, isTrue);
      expect(v2Model.storyState, isNotNull);
      expect(v2Model.storyState!.currentAct, 3);
      expect(
        v2Model.storyState!.unlockedChapterIds,
        containsAll([
          'act1_market_stall_01',
          'act2_station_concourse',
          'act3_relay_antenna_11',
        ]),
      );
      expect(v2Model.storyState!.solvedClueIds, {'hs_a', 'hs_b'});
    });

    test('Version-2 round-trip preserves storyFlags, evidence, relationships, heat, and choices', () {
      final now = DateTime.utc(2026, 11, 11, 13, 30, 0);
      final evidence = const EvidenceRecord(
        evidenceId: 'ev_market_sign_forgery',
        sourceSceneId: 'act1_market_stall_01',
        sourceHotspotId: 'neon_sign_forgery',
        titleEn: 'Forged Market Sign',
        titleSk: 'Sfalšovaný nápis na trhu',
        summaryEn: 'Headless font swapped ร with ป.',
        summarySk: 'Bezhlavé písmo zamenilo ร za ป.',
        reliability: EvidenceReliability.corroborated,
        category: EvidenceEpistemicCategory.known,
        relatedCharacters: ['somchai', 'vorakarn'],
        relatedEvidenceIds: ['ev_somchai_statement'],
        interpretedCorrectly: true,
      );
      final choice = ChoiceRecord(
        choiceId: 'somchai_interview_approach',
        optionId: 'patient',
        chapterId: 'act1_market_stall_01',
        committedAt: now,
      );
      final storyState = StoryState(
        campaignId: 'echoes_of_bangkok_s1',
        currentAct: 1,
        currentChapterId: 'act1_garage_gate_02',
        unlockedChapterIds: {'act1_market_stall_01', 'act1_garage_gate_02'},
        completedChapterIds: {'act1_market_stall_01'},
        solvedClueIds: {'neon_sign_forgery', 'witness_somchai_dialogue'},
        storyFlags: const {
          'somchai_testimony_secured': true,
          'interrogation_attempts': 2,
          'lead_source': 'night_market',
        },
        evidence: {'ev_market_sign_forgery': evidence},
        relationshipScores: const {'somchai': 3, 'chai': 2},
        syndicateHeat: 25,
        choiceHistory: [choice],
        lastUpdatedAt: now,
      );

      final v2Backup = CloudBackupModel(
        unlockedActs: {1},
        solvedHotspotIds: {'neon_sign_forgery', 'witness_somchai_dialogue'},
        activeSpecialist: SpecialistType.CRYPTOGRAPHER,
        casebookEntries: const [],
        appLanguage: 'sk',
        hasSeenTutorialV1: true,
        timestamp: now,
        storyState: storyState,
      );

      expect(v2Backup.schemaVersion, 2);
      final serialized = v2Backup.toJson();
      final restored = CloudBackupModel.fromJson(serialized);

      expect(restored.schemaVersion, 2);
      expect(restored.storyState, isNotNull);
      final rs = restored.storyState!;
      expect(rs.campaignId, 'echoes_of_bangkok_s1');
      expect(rs.currentAct, 1);
      expect(rs.currentChapterId, 'act1_garage_gate_02');
      expect(
        rs.unlockedChapterIds,
        {'act1_market_stall_01', 'act1_garage_gate_02'},
      );
      expect(rs.completedChapterIds, {'act1_market_stall_01'});
      expect(rs.flagValue('somchai_testimony_secured'), isTrue);
      expect(rs.flagValue('interrogation_attempts'), 2);
      expect(rs.flagValue('lead_source'), 'night_market');
      expect(rs.relationshipWith('somchai'), 3);
      expect(rs.syndicateHeat, 25);
      expect(rs.isChoiceCommitted('somchai_interview_approach'), isTrue);
      expect(rs.selectedOptionFor('somchai_interview_approach'), 'patient');

      final restoredEv = rs.evidence['ev_market_sign_forgery']!;
      expect(restoredEv.reliability, EvidenceReliability.corroborated);
      expect(restoredEv.category, EvidenceEpistemicCategory.known);
      expect(restoredEv.titleFor('sk'), 'Sfalšovaný nápis na trhu');
      expect(restoredEv.relatedCharacters, ['somchai', 'vorakarn']);
    });

    test('Handles missing/unknown optional fields and clamps bounded heat/relationship values', () {
      final minimalJson = <String, dynamic>{
        'schemaVersion': 2,
        'storyState': <String, dynamic>{
          'syndicateHeat': 999,
          'relationshipScores': {
            'somchai': 50,
            'banyin': -99,
          },
          'evidence': [
            {
              'id': 'ev_partial',
              'reliability': 'UNKNOWN_FUTURE_STATUS',
              'category': 'UNKNOWN_FUTURE_CATEGORY',
            }
          ],
          'unknownFutureField': {'nested': true},
        },
        'unknownTopLevelKey': 42,
      };

      final model = CloudBackupModel.fromJson(minimalJson);
      expect(model.schemaVersion, 2);
      expect(model.unlockedActs, {1});
      expect(model.activeSpecialist, SpecialistType.CRYPTOGRAPHER);
      expect(model.appLanguage, 'en');
      expect(model.hasSeenTutorialV1, isFalse);

      final st = model.storyState!;
      expect(st.syndicateHeat, 100);
      expect(st.relationshipWith('somchai'), 10);
      expect(st.relationshipWith('banyin'), -10);
      expect(st.unlockedChapterIds, {'act1_market_stall_01'});
      expect(
        st.evidence['ev_partial']?.reliability,
        EvidenceReliability.unverified,
      );
      expect(
        st.evidence['ev_partial']?.category,
        EvidenceEpistemicCategory.uncertain,
      );
    });

    test('Corrupt input handling does not wipe valid local StoryProgressRepository data', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = StoryProgressRepository();

      final validState = StoryState.initial().copyWith(
        currentAct: 2,
        currentChapterId: 'act2_station_concourse',
        storyFlags: const {'somchai_testimony_secured': true},
        syndicateHeat: 15,
      );
      await repo.save(validState);

      // Attempt to import corrupt JSON strings
      expect(await repo.importRawJsonSafely('{corrupt_json'), isFalse);
      expect(await repo.importRawJsonSafely('["not", "a", "map"]'), isFalse);
      expect(CloudBackupModel.tryParseJson('<<<not json>>>'), isNull);

      // Verify previously saved valid state is untouched
      final loaded = await repo.load();
      expect(loaded.currentAct, 2);
      expect(loaded.currentChapterId, 'act2_station_concourse');
      expect(loaded.flagValue('somchai_testimony_secured'), isTrue);
      expect(loaded.syndicateHeat, 15);
    });
  });
}
