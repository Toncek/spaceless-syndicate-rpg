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

  group('G07 — Complete Act I (Chapters 1–5) Story Arc', () {
    late String act1RawJson;

    setUpAll(() {
      act1RawJson = File('assets/cases/act1_night_market.json').readAsStringSync();
    });

    test(
      'Corroborated Forensic Path through Chapters 1–5 unlocks Act II and preserves cross-chapter callbacks',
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

        // Chapter 1: Uncle Somchai's Rice Stall
        expect(vm.currentNode?.sceneId, 'act1_market_stall_01');
        vm.markHotspotSolved('neon_sign_forgery');
        vm.markHotspotSolved('witness_somchai_dialogue');
        vm.selectStoryChoice('somchai_interview_approach', 'patient_reassure');
        expect(vm.storyState.hasFlag('somchai_testimony_secured'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch01_somchai_statement']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 2: The Chauffeur's Confession
        vm.navigateToNode('act1_garage_gate_02');
        expect(vm.currentNode?.sceneId, 'act1_garage_gate_02');
        vm.markHotspotSolved('chauffeur_dialogue');
        vm.selectStoryChoice(
          'dii_interrogation_method',
          'verify_audio_quietly',
        );
        expect(vm.storyState.hasFlag('grandpa_dii_cleared'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch02_dii_audio']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 3: The Banquet of 24 Badges (verifies Ch. 1 callback beat)
        vm.navigateToNode('act1_vip_banquet_03');
        final ch3Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch3Beats.any((b) => b.id == 'ch03_callback_somchai_ledger'),
          isTrue,
        );
        expect(
          ch3Beats.any((b) => b.id == 'ch03_callback_somchai_guarded'),
          isFalse,
        );
        vm.markHotspotSolved('banquet_dialogue');
        expect(
          vm.storyState.evidence['ev_ch03_banquet_cleanup']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 4: The Khlong Server Recovery
        vm.navigateToNode('act1_alley_radio_box');
        vm.markHotspotSolved('radio_kham_phuan_code');
        vm.markHotspotSolved('server_dialogue');
        vm.selectStoryChoice('tea_money_handling', 'log_chain_of_custody');
        expect(vm.storyState.hasFlag('tea_money_chain_logged'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch04_tea_money_radio']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 5: The Smuggler's LINE Terminal (verifies Ch. 4 callback and Act II unlock)
        vm.navigateToNode('act1_canal_dock_05');
        final ch5Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch5Beats.any((b) => b.id == 'ch05_callback_clean_custody'),
          isTrue,
        );
        vm.markHotspotSolved('line_terminal_leak');
        vm.markHotspotSolved('dock_font_puzzle');

        expect(vm.storyState.hasFlag('act1_completed'), isTrue);
        expect(
          vm.storyState.unlockedChapterIds.contains('act2_station_concourse'),
          isTrue,
        );
        expect(vm.isActUnlocked(2), isTrue);
        expect(vm.storyState.evidence.length, 8);
      },
    );

    test(
      'Aggressive / High-Heat Path through Chapters 1–5 still completes Act I without softlock',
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

        // Ch 1: Press Somchai
        vm.selectStoryChoice('somchai_interview_approach', 'press_with_forgery');
        vm.markHotspotSolved('neon_sign_forgery');
        vm.markHotspotSolved('witness_somchai_dialogue');

        // Ch 2: Challenge arrest publicly
        vm.navigateToNode('act1_garage_gate_02');
        vm.selectStoryChoice(
          'dii_interrogation_method',
          'challenge_arrest_publicly',
        );
        vm.markHotspotSolved('chauffeur_dialogue');

        // Ch 3: Check guarded callback
        vm.navigateToNode('act1_vip_banquet_03');
        final ch3Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch3Beats.any((b) => b.id == 'ch03_callback_somchai_guarded'),
          isTrue,
        );
        vm.markHotspotSolved('banquet_dialogue');

        // Ch 4: Street leverage leak
        vm.navigateToNode('act1_alley_radio_box');
        vm.selectStoryChoice('tea_money_handling', 'street_leverage_leak');
        vm.markHotspotSolved('radio_kham_phuan_code');
        vm.markHotspotSolved('server_dialogue');

        // Ch 5: Check street leak callback and Act II unlock
        vm.navigateToNode('act1_canal_dock_05');
        final ch5Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch5Beats.any((b) => b.id == 'ch05_callback_street_leak'),
          isTrue,
        );
        vm.markHotspotSolved('line_terminal_leak');
        vm.markHotspotSolved('dock_font_puzzle');

        expect(vm.storyState.syndicateHeat, 30);
        expect(vm.isActUnlocked(2), isTrue);
      },
    );
  });
}
