import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_schema_v2.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_state_models.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';
import 'package:spaceless_syndicate_rpg/models/cloud_backup_model.dart';
import 'package:spaceless_syndicate_rpg/data/models/specialist_profile.dart';
import 'package:spaceless_syndicate_rpg/services/story_engine.dart';

void main() {
  group('G04 — Deterministic StoryEngine Unit Tests', () {
    const engine = StoryEngine();
    late ChapterDefinition ch01;

    setUp(() {
      final raw =
          File('assets/cases/v2/ch01_rice_stall_v2.json').readAsStringSync();
      ch01 = CaseRepository().loadChapterDefinitionFromString(raw);
    });

    test('Evaluates all 7 closed StoryConditionType variants accurately', () {
      final state = StoryState(
        completedChapterIds: {'act1_market_stall_01'},
        solvedClueIds: {'neon_sign_forgery'},
        storyFlags: const {'somchai_testimony_secured': true, 'count': 3},
        evidence: const {
          'ev_ch01_sign_forgery': EvidenceRecord(
            evidenceId: 'ev_ch01_sign_forgery',
            sourceSceneId: 'act1_market_stall_01',
            reliability: EvidenceReliability.corroborated,
          ),
        },
        relationshipScores: const {'somchai': 2},
        syndicateHeat: 20,
      );

      expect(
        engine.evaluateCondition(
          const StoryCondition(
            type: StoryConditionType.flagEquals,
            targetId: 'somchai_testimony_secured',
            expectedValue: true,
          ),
          state,
        ),
        isTrue,
      );
      expect(
        engine.evaluateCondition(
          const StoryCondition(
            type: StoryConditionType.flagExists,
            targetId: 'count',
          ),
          state,
        ),
        isTrue,
      );
      expect(
        engine.evaluateCondition(
          const StoryCondition(
            type: StoryConditionType.evidenceStatus,
            targetId: 'ev_ch01_sign_forgery',
            expectedValue: 'corroborated',
          ),
          state,
        ),
        isTrue,
      );
      expect(
        engine.evaluateCondition(
          const StoryCondition(
            type: StoryConditionType.relationshipAtLeast,
            targetId: 'somchai',
            threshold: 2,
          ),
          state,
        ),
        isTrue,
      );
      expect(
        engine.evaluateCondition(
          const StoryCondition(
            type: StoryConditionType.heatAtMost,
            threshold: 25,
          ),
          state,
        ),
        isTrue,
      );
      expect(
        engine.evaluateCondition(
          const StoryCondition(
            type: StoryConditionType.chapterCompleted,
            targetId: 'act1_market_stall_01',
          ),
          state,
        ),
        isTrue,
      );
      expect(
        engine.evaluateCondition(
          const StoryCondition(
            type: StoryConditionType.clueSolved,
            targetId: 'neon_sign_forgery',
          ),
          state,
        ),
        isTrue,
      );
    });

    test('Applies all 7 closed StoryEffectType variants and clamps relationship/heat bounds', () {
      final initial = StoryState.initial();
      final result = engine.applyEffects(
        state: initial,
        chapter: ch01,
        effects: const [
          StoryEffect(
            type: StoryEffectType.setFlag,
            targetId: 'somchai_testimony_secured',
            value: true,
          ),
          StoryEffect(
            type: StoryEffectType.addEvidence,
            targetId: 'ev_ch01_somchai_statement',
          ),
          StoryEffect(
            type: StoryEffectType.updateEvidenceStatus,
            targetId: 'ev_ch01_somchai_statement',
            value: 'corroborated',
          ),
          StoryEffect(
            type: StoryEffectType.adjustRelationship,
            targetId: 'somchai',
            amount: 50, // Clamped to +10
          ),
          StoryEffect(
            type: StoryEffectType.adjustHeat,
            amount: 250, // Clamped to 100
          ),
          StoryEffect(
            type: StoryEffectType.completeChapter,
            targetId: 'act1_market_stall_01',
          ),
          StoryEffect(
            type: StoryEffectType.unlockChapter,
            targetId: 'act2_station_concourse',
          ),
        ],
      );

      expect(result.stateChanged, isTrue);
      final next = result.nextState;
      expect(next.flagValue('somchai_testimony_secured'), isTrue);
      expect(
        next.evidence['ev_ch01_somchai_statement']?.reliability,
        EvidenceReliability.corroborated,
      );
      expect(next.relationshipWith('somchai'), 10);
      expect(next.syndicateHeat, 100);
      expect(next.completedChapterIds, contains('act1_market_stall_01'));
      expect(next.unlockedChapterIds, contains('act2_station_concourse'));
      expect(next.currentAct, 2);
    });

    test('Prevents double choice application and handles missing referenced IDs safely', () {
      final initial = StoryState.initial();

      // First choice submission succeeds
      final first = engine.selectChoiceOption(
        state: initial,
        chapter: ch01,
        choiceId: 'somchai_interview_approach',
        optionId: 'patient_reassure',
      );
      expect(first.stateChanged, isTrue);
      expect(first.wasDuplicateIgnored, isFalse);
      expect(first.nextState.relationshipWith('somchai'), 2);
      expect(first.nextState.flagValue('somchai_testimony_secured'), isTrue);
      expect(first.responseBeat?.id, 'ch01_callback_patient');

      // Second submission of the same choice is ignored idempotently
      final duplicate = engine.selectChoiceOption(
        state: first.nextState,
        chapter: ch01,
        choiceId: 'somchai_interview_approach',
        optionId: 'press_with_forgery',
      );
      expect(duplicate.stateChanged, isFalse);
      expect(duplicate.wasDuplicateIgnored, isTrue);
      expect(duplicate.nextState.relationshipWith('somchai'), 2);
      expect(duplicate.nextState.flagValue('somchai_feels_exposed'), isNull);

      // Missing choice or option ID returns safe no-op with warning
      final missingChoice = engine.selectChoiceOption(
        state: initial,
        chapter: ch01,
        choiceId: 'non_existent_choice',
        optionId: 'patient_reassure',
      );
      expect(missingChoice.stateChanged, isFalse);
      expect(missingChoice.warnings, isNotEmpty);
    });

    test('Supports alternative choice path, fail-forward wrong attempts, clue completion, and save/restore', () {
      var state = StoryState.initial();

      // Wrong puzzle attempts increase heat but never block solving or choices
      for (var i = 0; i < 3; i++) {
        state = engine.recordIncorrectAttempt(state: state, heatPenalty: 5).nextState;
      }
      expect(state.syndicateHeat, 15);

      // Take the confrontational ("press_with_forgery") route
      final choiceRes = engine.selectChoiceOption(
        state: state,
        chapter: ch01,
        choiceId: 'somchai_interview_approach',
        optionId: 'press_with_forgery',
      );
      state = choiceRes.nextState;
      expect(state.flagValue('somchai_feels_exposed'), isTrue);
      expect(state.relationshipWith('somchai'), -1);
      expect(state.syndicateHeat, 25);

      // Conditional dialogue beats reflect the pressed choice
      final visible = engine.visibleBeats(ch01.dialogueBeats, state);
      expect(visible.map((b) => b.id), contains('ch01_callback_pressed'));
      expect(visible.map((b) => b.id), isNot(contains('ch01_callback_patient')));

      // Solve both clues -> chapter completes and unlocks act1_garage_gate_02 even on confrontational route
      state = engine
          .recordClueSolved(
            state: state,
            chapter: ch01,
            clueId: 'neon_sign_forgery',
          )
          .nextState;
      expect(state.evidence.containsKey('ev_ch01_sign_forgery'), isTrue);
      expect(state.completedChapterIds, isEmpty);

      final finalClueRes = engine.recordClueSolved(
        state: state,
        chapter: ch01,
        clueId: 'witness_somchai_dialogue',
      );
      state = finalClueRes.nextState;
      expect(state.evidence.containsKey('ev_ch01_somchai_statement'), isTrue);
      expect(state.completedChapterIds, contains('act1_market_stall_01'));
      expect(state.unlockedChapterIds, contains('act1_garage_gate_02'));

      // Save & restore via CloudBackupModel v2 round-trip
      final backup = CloudBackupModel(
        unlockedActs: state.derivedUnlockedActs,
        solvedHotspotIds: state.solvedClueIds,
        activeSpecialist: SpecialistType.STREET_FIXER,
        casebookEntries: const [],
        appLanguage: 'en',
        hasSeenTutorialV1: true,
        timestamp: DateTime.utc(2026, 11, 11),
        storyState: state,
      );
      final restored = CloudBackupModel.fromJson(backup.toJson()).effectiveStoryState;
      expect(restored.completedChapterIds, contains('act1_market_stall_01'));
      expect(restored.unlockedChapterIds, contains('act1_garage_gate_02'));
      expect(restored.selectedOptionFor('somchai_interview_approach'), 'press_with_forgery');
    });
  });
}
