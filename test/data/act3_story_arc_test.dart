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

  group('G09 — Act III (Chapters 11–15) Story Arc', () {
    late String act3RawJson;

    setUpAll(() {
      act3RawJson =
          File('assets/cases/act3_broadcast_tower.json').readAsStringSync();
    });

    test(
      'Corroborated / Protected Whistleblower Path through Chapters 11–15 unlocks Act IV and triggers callbacks',
      () {
        SharedPreferences.setMockInitialValues({});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act3RawJson);
        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: SrsCasebookService(),
          ttsService: TtsService(),
          initialStoryState: StoryState(
            currentAct: 3,
            currentChapterId: 'act3_relay_antenna_11',
            unlockedChapterIds: const {
              'act1_market_stall_01',
              'act2_station_concourse',
              'act3_relay_antenna_11',
            },
          ),
        );
        vm.setCase(caseFile);

        // Chapter 11: Bullets in the Cement
        expect(vm.currentNode?.sceneId, 'act3_relay_antenna_11');
        vm.markHotspotSolved('kp_11');
        vm.markHotspotSolved('sd_11');
        expect(
          vm.storyState.evidence['ev_ch11_cement_weapons_relay']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 12: Live On Air Confession -> Corroborate vest clue first
        vm.navigateToNode('act3_live_studio_12');
        vm.markHotspotSolved('sd_12');
        vm.markHotspotSolved('kp_12');
        vm.selectStoryChoice(
          'chalong_broadcast_response',
          'corroborate_vest_clue_first',
        );
        expect(vm.storyState.hasFlag('broadcast_corroborated'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch12_chalong_broadcast']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 13: The Expired Cocaine Sample -> reflects quiet entry callback
        vm.navigateToNode('act3_forensic_lab_13');
        final ch13Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch13Beats.any((b) => b.id == 'ch13_callback_quiet_entry'),
          isTrue,
        );
        expect(
          ch13Beats.any((b) => b.id == 'ch13_callback_high_alert'),
          isFalse,
        );
        vm.markHotspotSolved('fi_13');
        vm.markHotspotSolved('sd_13');

        // Chapter 14: The Vanishing Red Notice -> Protect whistleblower officer
        vm.navigateToNode('act3_interpol_desk_14');
        vm.markHotspotSolved('kp_14');
        vm.markHotspotSolved('sd_14');
        vm.selectStoryChoice(
          'red_notice_source_choice',
          'protect_whistleblower_officer',
        );
        expect(vm.storyState.hasFlag('officer_protected'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch14_red_notice']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 15: The Prosecutor's Drop Order -> reflects whistleblower ally & unlocks Act IV
        vm.navigateToNode('act3_prosecutor_office_15');
        final ch15Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch15Beats.any((b) => b.id == 'ch15_callback_whistleblower_ally'),
          isTrue,
        );
        vm.markHotspotSolved('sd_15');

        expect(vm.storyState.hasFlag('act3_completed'), isTrue);
        expect(
          vm.storyState.unlockedChapterIds.contains('act4_temple_gate_16'),
          isTrue,
        );
        expect(vm.isActUnlocked(4), isTrue);
        expect(vm.storyState.evidence.length, 9);
      },
    );

    test(
      'Raw Broadcast / Seize Notice Path through Chapters 11–15 raises heat, triggers alternate beats, and converges to Act IV',
      () {
        SharedPreferences.setMockInitialValues({});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act3RawJson);
        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: SrsCasebookService(),
          ttsService: TtsService(),
        );
        vm.unlockAct(3);
        vm.setCase(caseFile);

        vm.markHotspotSolved('kp_11');
        vm.markHotspotSolved('sd_11');

        vm.navigateToNode('act3_live_studio_12');
        vm.selectStoryChoice(
          'chalong_broadcast_response',
          'publish_raw_stream_immediately',
        );
        vm.markHotspotSolved('sd_12');
        vm.markHotspotSolved('kp_12');
        expect(vm.storyState.hasFlag('broadcast_published_raw'), isTrue);

        vm.navigateToNode('act3_forensic_lab_13');
        final ch13Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch13Beats.any((b) => b.id == 'ch13_callback_high_alert'),
          isTrue,
        );
        vm.markHotspotSolved('fi_13');
        vm.markHotspotSolved('sd_13');

        vm.navigateToNode('act3_interpol_desk_14');
        vm.selectStoryChoice(
          'red_notice_source_choice',
          'seize_notice_copy_aggressively',
        );
        vm.markHotspotSolved('kp_14');
        vm.markHotspotSolved('sd_14');
        expect(vm.storyState.hasFlag('red_notice_preserved'), isTrue);

        vm.navigateToNode('act3_prosecutor_office_15');
        final ch15Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch15Beats.any((b) => b.id == 'ch15_callback_raw_pressure'),
          isTrue,
        );
        vm.markHotspotSolved('sd_15');

        expect(vm.isActUnlocked(4), isTrue);
        expect(vm.storyState.syndicateHeat, greaterThanOrEqualTo(25));
      },
    );
  });
}
