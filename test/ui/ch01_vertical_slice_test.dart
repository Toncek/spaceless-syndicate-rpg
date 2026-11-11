import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_state_models.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';
import 'package:spaceless_syndicate_rpg/models/cloud_backup_model.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';
import 'package:spaceless_syndicate_rpg/services/story_progress_repository.dart';
import 'package:spaceless_syndicate_rpg/services/tts_service.dart';
import 'package:spaceless_syndicate_rpg/ui/screens/scene_viewport_screen.dart';
import 'package:spaceless_syndicate_rpg/ui/view_models/investigation_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('G06 — Act I Chapter 1 Vertical Slice', () {
    late String act1RawJson;

    setUpAll(() {
      act1RawJson = File('assets/cases/act1_night_market.json').readAsStringSync();
    });

    test(
      'Path A (patient_reassure): puzzle mistake fail-forward, choice callback, evidence corroboration, chapter completion, and save/restore',
      () async {
        SharedPreferences.setMockInitialValues({});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act1RawJson);
        final progressRepo = StoryProgressRepository();
        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: SrsCasebookService(),
          ttsService: TtsService(),
          storyProgressRepository: progressRepo,
        );
        vm.setCase(caseFile);

        expect(vm.currentNode?.sceneId, 'act1_market_stall_01');
        expect(vm.currentChapterDefinition?.choices.length, 1);

        // 1. Fail-forward mistake on puzzle increments heat without locking out completion
        final mistakeRes = vm.recordPuzzleMistake(heatPenalty: 3);
        expect(mistakeRes.stateChanged, isTrue);
        expect(vm.storyState.syndicateHeat, 3);

        // 2. Solve first clue (neon_sign_forgery) -> acquires ev_ch01_sign_forgery
        vm.markHotspotSolved('neon_sign_forgery');
        expect(vm.isHotspotSolved('neon_sign_forgery'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch01_sign_forgery']?.reliability,
          EvidenceReliability.corroborated,
        );

        // 3. Solve second clue (witness_somchai_dialogue) -> acquires ev_ch01_somchai_statement (initially unverified)
        vm.markHotspotSolved('witness_somchai_dialogue');
        expect(
          vm.storyState.evidence['ev_ch01_somchai_statement']?.reliability,
          EvidenceReliability.unverified,
        );
        expect(
          vm.storyState.completedChapterIds.contains('act1_market_stall_01'),
          isTrue,
        );
        expect(
          vm.storyState.unlockedChapterIds.contains('act1_garage_gate_02'),
          isTrue,
        );

        // 4. Commit patient_reassure choice -> corroborates Somchai statement and unlocks callback beat
        final choiceRes = vm.selectStoryChoice(
          'somchai_interview_approach',
          'patient_reassure',
        );
        expect(choiceRes.stateChanged, isTrue);
        expect(vm.storyState.hasFlag('somchai_testimony_secured'), isTrue);
        expect(vm.storyState.relationshipWith('somchai'), 2);
        expect(
          vm.storyState.evidence['ev_ch01_somchai_statement']?.reliability,
          EvidenceReliability.corroborated,
        );

        final visibleBeats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          visibleBeats.any((b) => b.id == 'ch01_callback_patient'),
          isTrue,
        );
        expect(
          visibleBeats.any((b) => b.id == 'ch01_callback_pressed'),
          isFalse,
        );

        // 5. Persist and restore via StoryProgressRepository and CloudBackupModel
        final loadedState = await progressRepo.load();
        expect(loadedState.hasFlag('somchai_testimony_secured'), isTrue);
        expect(
          loadedState.completedChapterIds.contains('act1_market_stall_01'),
          isTrue,
        );

        final backup = CloudBackupModel(
          unlockedActs: vm.unlockedActs,
          solvedHotspotIds: vm.solvedHotspotIds,
          activeSpecialist: vm.activeSpecialist,
          casebookEntries: const [],
          appLanguage: 'en',
          hasSeenTutorialV1: true,
          timestamp: DateTime.utc(2026, 11, 11),
          storyState: vm.storyState,
        );
        final restoredBackup = CloudBackupModel.tryParseJson(
          jsonEncode(backup.toJson()),
        );
        expect(restoredBackup, isNotNull);
        expect(
          restoredBackup!.effectiveStoryState.hasFlag('somchai_testimony_secured'),
          isTrue,
        );
      },
    );

    test(
      'Path B (press_with_forgery): sets somchai_feels_exposed, increases heat by 10, and renders pressed callback beat',
      () {
        SharedPreferences.setMockInitialValues({});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act1RawJson);
        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: SrsCasebookService(),
          ttsService: TtsService(),
        );
        vm.setCase(caseFile);

        final res = vm.selectStoryChoice(
          'somchai_interview_approach',
          'press_with_forgery',
        );
        expect(res.stateChanged, isTrue);
        expect(vm.storyState.hasFlag('somchai_feels_exposed'), isTrue);
        expect(vm.storyState.relationshipWith('somchai'), -1);
        expect(vm.storyState.syndicateHeat, 10);

        final visibleBeats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          visibleBeats.any((b) => b.id == 'ch01_callback_pressed'),
          isTrue,
        );
        expect(
          visibleBeats.any((b) => b.id == 'ch01_callback_patient'),
          isFalse,
        );
      },
    );

    testWidgets(
      'SceneViewportScreen renders Chapter 1 v2 dialogue, commits choice in UI, and displays evidence and aftermath when solved',
      (tester) async {
        SharedPreferences.setMockInitialValues({'has_seen_tutorial_v1': true});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act1RawJson);
        final srsService = SrsCasebookService();
        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: srsService,
          ttsService: TtsService(),
        );
        vm.setCase(caseFile);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              investigationViewModelProvider.overrideWith((ref) => vm),
              srsCasebookServiceProvider.overrideWith((ref) => srsService),
            ],
            child: const MaterialApp(
              home: SceneViewportScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('INVESTIGATIVE DIALOGUE'), findsOneWidget);
        expect(
          find.text(
            'How do you question Uncle Somchai about the crash outside his stall?',
          ),
          findsOneWidget,
        );

        final optionKey = const ValueKey(
          'choice_option_somchai_interview_approach_patient_reassure',
        );
        await tester.ensureVisible(find.byKey(optionKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(optionKey));
        await tester.pumpAndSettle();

        expect(vm.storyState.hasFlag('somchai_testimony_secured'), isTrue);
        expect(find.text('INVESTIGATIVE DECISION LOGGED'), findsOneWidget);

        // Solve both clues and verify EvidenceAndAftermathPanel appears
        vm.markHotspotSolved('neon_sign_forgery');
        vm.markHotspotSolved('witness_somchai_dialogue');
        await tester.pumpAndSettle();

        expect(find.text('FORENSIC EVIDENCE & AFTERMATH'), findsOneWidget);
        expect(find.text('Doctored Market Neon Sign Photo'), findsOneWidget);
        expect(
          find.text("Uncle Somchai's Timeline & Stall Ledger Lead"),
          findsOneWidget,
        );
        expect(find.text('CHAPTER AFTERMATH'), findsOneWidget);
      },
    );
  });
}
