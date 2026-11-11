import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_state_models.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';
import 'package:spaceless_syndicate_rpg/services/tts_service.dart';
import 'package:spaceless_syndicate_rpg/ui/view_models/investigation_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('G08 — Act II (Chapters 6–10) Story Arc', () {
    late String act2RawJson;

    setUpAll(() {
      act2RawJson = File('assets/cases/act2_neon_transit.json').readAsStringSync();
    });

    test(
      'Protective / Corroborated Path through Chapters 6–10 unlocks Act III and triggers witness callbacks',
      () {
        SharedPreferences.setMockInitialValues({});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act2RawJson);
        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: SrsCasebookService(),
          ttsService: TtsService(),
          initialStoryState: StoryState(
            currentAct: 2,
            currentChapterId: 'act2_station_concourse',
            unlockedChapterIds: const {'act1_market_stall_01', 'act2_station_concourse'},
            storyFlags: const {'tea_money_chain_logged': true},
          ),
        );
        vm.setCase(caseFile);

        // Chapter 6: The 79 km/h Miracle
        expect(vm.currentNode?.sceneId, 'act2_station_concourse');
        vm.markHotspotSolved('confused_transit_sign_06');
        vm.markHotspotSolved('dialogue_06');
        expect(
          vm.storyState.evidence['ev_ch06_radar_tampering']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 7: The Witness Who Saw 60 km/h
        vm.navigateToNode('act2_bus_depot_07');
        vm.markHotspotSolved('font_puzzle_07');
        vm.markHotspotSolved('dialogue_07');
        vm.selectStoryChoice('jaruchart_witness_handling', 'protect_jaruchart');
        expect(vm.storyState.hasFlag('jaruchart_protected'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch07_perjury_admission']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 8: The LINE Bank Slip Forgery (verifies Ch. 4 tea_money callback)
        vm.navigateToNode('act2_bts_cafe_08');
        final ch8Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch8Beats.any((b) => b.id == 'ch08_callback_tea_money'),
          isTrue,
        );
        vm.markHotspotSolved('font_puzzle_08');
        vm.markHotspotSolved('dialogue_08');

        // Chapter 9: The Midnight Motorcycle Crash (verifies Ch. 7 protective callback)
        vm.navigateToNode('act2_highway_ambush_09');
        final ch9Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch9Beats.any((b) => b.id == 'ch09_callback_jaruchart_trusts'),
          isTrue,
        );
        vm.markHotspotSolved('kham_phuan_09');
        vm.markHotspotSolved('dialogue_09');
        vm.selectStoryChoice('highway_ambush_priority', 'secure_sim_card_first');
        expect(vm.storyState.hasFlag('sim_evidence_secured'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch09_ambush_sim']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 10: The Footbridge Ghost of 2549 (verifies Ch. 9 SIM callback & Act III unlock)
        vm.navigateToNode('act2_vibhavadi_footbridge_10');
        final ch10Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch10Beats.any((b) => b.id == 'ch10_callback_sim_decrypted'),
          isTrue,
        );
        vm.markHotspotSolved('font_puzzle_10');
        vm.markHotspotSolved('dialogue_10');

        expect(vm.storyState.hasFlag('act2_completed'), isTrue);
        expect(
          vm.storyState.unlockedChapterIds.contains('act3_relay_antenna_11'),
          isTrue,
        );
        expect(vm.isActUnlocked(3), isTrue);
        expect(vm.storyState.evidence.length, 10);
      },
    );

    test(
      'Public Exposure / Witness Extraction Path through Chapters 6–10 completes Act II without softlock',
      () {
        SharedPreferences.setMockInitialValues({});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act2RawJson);
        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: SrsCasebookService(),
          ttsService: TtsService(),
        );
        vm.unlockAct(2);
        vm.setCase(caseFile);

        vm.markHotspotSolved('confused_transit_sign_06');
        vm.markHotspotSolved('dialogue_06');

        vm.navigateToNode('act2_bus_depot_07');
        vm.selectStoryChoice(
          'jaruchart_witness_handling',
          'expose_jaruchart_lie',
        );
        vm.markHotspotSolved('font_puzzle_07');
        vm.markHotspotSolved('dialogue_07');

        vm.navigateToNode('act2_bts_cafe_08');
        vm.markHotspotSolved('font_puzzle_08');
        vm.markHotspotSolved('dialogue_08');

        vm.navigateToNode('act2_highway_ambush_09');
        final ch9Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch9Beats.any((b) => b.id == 'ch09_callback_jaruchart_panics'),
          isTrue,
        );
        vm.selectStoryChoice(
          'highway_ambush_priority',
          'extract_jaruchart_first',
        );
        vm.markHotspotSolved('kham_phuan_09');
        vm.markHotspotSolved('dialogue_09');

        vm.navigateToNode('act2_vibhavadi_footbridge_10');
        final ch10Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch10Beats.any((b) => b.id == 'ch10_callback_jaruchart_safe'),
          isTrue,
        );
        vm.markHotspotSolved('font_puzzle_10');
        vm.markHotspotSolved('dialogue_10');

        expect(vm.isActUnlocked(3), isTrue);
      },
    );
  });
}
