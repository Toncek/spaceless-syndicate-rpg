import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_state_models.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';
import 'package:spaceless_syndicate_rpg/services/story_engine.dart';
import 'package:spaceless_syndicate_rpg/services/story_progress_repository.dart';
import 'package:spaceless_syndicate_rpg/services/tts_service.dart';
import 'package:spaceless_syndicate_rpg/ui/view_models/investigation_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('G10 — Act IV (Chapters 16–20) & Campaign Endings', () {
    late String act4RawJson;

    setUpAll(() {
      act4RawJson =
          File('assets/cases/act4_wat_molilok.json').readAsStringSync();
    });

    test(
      'Strong Evidence Path (hostage unharmed + lawful Article 157 arrest) resolves to EndingTier.strongEvidence and survives save/restore',
      () async {
        SharedPreferences.setMockInitialValues({});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act4RawJson);
        final progressRepo = StoryProgressRepository();

        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: SrsCasebookService(),
          ttsService: TtsService(),
          storyProgressRepository: progressRepo,
          initialStoryState: StoryState(
            currentAct: 4,
            currentChapterId: 'act4_temple_gate_16',
            unlockedChapterIds: const {
              'act1_market_stall_01',
              'act2_station_concourse',
              'act3_relay_antenna_11',
              'act4_temple_gate_16',
            },
            storyFlags: const {
              'somchai_trusted': true,
              'jaruchart_protected': true,
              'officer_protected': true,
            },
          ),
        );
        vm.setCase(caseFile);

        // Chapter 16: The Temple Donor Stele (verifies Ch. 14 Lt. Somsak callback)
        expect(vm.currentNode?.sceneId, 'act4_temple_gate_16');
        final ch16Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch16Beats.any((b) => b.id == 'ch16_callback_somsak_ping'),
          isTrue,
        );
        vm.markHotspotSolved('stele_dialogue');

        // Chapter 17: The Silent Karant Ledger (verifies Ch. 1 Somchai ledger callback)
        vm.navigateToNode('act4_abbot_vault_17');
        final ch17Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch17Beats.any((b) => b.id == 'ch17_callback_somchai_ledger'),
          isTrue,
        );
        vm.markHotspotSolved('ledger_dialogue');

        // Chapter 18: The Hostage Beneath the Bell -> breach immediately
        vm.navigateToNode('act4_bell_tower_cell_18');
        vm.markHotspotSolved('hostage_phuan');
        vm.markHotspotSolved('hostage_dialogue');
        vm.selectStoryChoice(
          'bell_tower_rescue_tactic',
          'breach_for_hostage_immediately',
        );
        expect(vm.storyState.hasFlag('hostage_unharmed'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch18_hostage_testimony']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 19: Article 157 Showdown -> detain with corroborated dossier
        vm.navigateToNode('act4_river_pier_19');
        vm.markHotspotSolved('pier_font');
        vm.markHotspotSolved('pier_phuan');
        vm.markHotspotSolved('pier_dialogue');
        vm.selectStoryChoice(
          'pier_showdown_resolution',
          'detain_with_corroborated_dossier',
        );
        expect(vm.storyState.hasFlag('lawful_pier_arrest'), isTrue);
        expect(
          vm.storyState.evidence['ev_ch19_article157_charge']?.reliability,
          EvidenceReliability.corroborated,
        );

        // Chapter 20: The Final Verdict
        vm.navigateToNode('act4_criminal_court_20');
        final ch20Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch20Beats.any((b) => b.id == 'ch20_ending_strong_evidence'),
          isTrue,
        );
        vm.markHotspotSolved('verdict_dialogue');

        expect(vm.storyState.hasFlag('campaign_completed'), isTrue);
        final ending = vm.campaignEndingSummary;
        expect(ending, isNotNull);
        expect(ending!.tier, EndingTier.strongEvidence);
        expect(ending.endingId, 'ending_strong_evidence');
        expect(ending.hostageSaved, isTrue);
        expect(ending.hostageUnharmed, isTrue);
        expect(ending.title.forLang('en'), contains('Unbroken Chain'));
        expect(ending.title.forLang('sk'), contains('Neprerušená reťaz'));

        // Verify save/restore round-trip at Chapter 20
        await progressRepo.save(vm.storyState);
        final loadedState = await progressRepo.load();
        final restoredEnding =
            vm.storyEngine.evaluateCampaignEnding(loadedState);
        expect(restoredEnding.tier, EndingTier.strongEvidence);
        expect(
          restoredEnding.corroboratedEvidenceCount,
          ending.corroboratedEvidenceCount,
        );
      },
    );

    test(
      'Compromised Justice Path (delayed hostage extraction + lawful pier warrant) resolves to EndingTier.compromisedJustice',
      () {
        SharedPreferences.setMockInitialValues({});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act4RawJson);
        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: SrsCasebookService(),
          ttsService: TtsService(),
        );
        vm.unlockAct(4);
        vm.setCase(caseFile);

        vm.markHotspotSolved('stele_dialogue');

        vm.navigateToNode('act4_abbot_vault_17');
        vm.markHotspotSolved('ledger_dialogue');

        vm.navigateToNode('act4_bell_tower_cell_18');
        vm.markHotspotSolved('hostage_phuan');
        vm.markHotspotSolved('hostage_dialogue');
        vm.selectStoryChoice(
          'bell_tower_rescue_tactic',
          'secure_ledger_and_radio_first',
        );
        expect(vm.storyState.hasFlag('hostage_injured_in_delay'), isTrue);

        vm.navigateToNode('act4_river_pier_19');
        vm.markHotspotSolved('pier_font');
        vm.markHotspotSolved('pier_phuan');
        vm.markHotspotSolved('pier_dialogue');
        vm.selectStoryChoice(
          'pier_showdown_resolution',
          'detain_with_corroborated_dossier',
        );

        vm.navigateToNode('act4_criminal_court_20');
        final ch20Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch20Beats.any((b) => b.id == 'ch20_ending_compromised_justice'),
          isTrue,
        );
        vm.markHotspotSolved('verdict_dialogue');

        final ending = vm.campaignEndingSummary!;
        expect(ending.tier, EndingTier.compromisedJustice);
        expect(ending.hostageSaved, isTrue);
        expect(ending.hostageUnharmed, isFalse);
      },
    );

    test(
      'High-Heat Tactical Seizure Path resolves to EndingTier.exposedPartialAccountability without softlock',
      () {
        SharedPreferences.setMockInitialValues({});
        final repo = CaseRepository();
        final caseFile = repo.loadFromString(act4RawJson);
        final vm = InvestigationViewModel(
          caseRepository: repo,
          casebookService: SrsCasebookService(),
          ttsService: TtsService(),
          initialStoryState: StoryState(
            currentAct: 4,
            currentChapterId: 'act4_temple_gate_16',
            unlockedChapterIds: const {'act4_temple_gate_16'},
            syndicateHeat: 65,
          ),
        );
        vm.setCase(caseFile);

        vm.markHotspotSolved('stele_dialogue');

        vm.navigateToNode('act4_abbot_vault_17');
        vm.markHotspotSolved('ledger_dialogue');

        vm.navigateToNode('act4_bell_tower_cell_18');
        vm.markHotspotSolved('hostage_phuan');
        vm.markHotspotSolved('hostage_dialogue');
        vm.selectStoryChoice(
          'bell_tower_rescue_tactic',
          'secure_ledger_and_radio_first',
        );

        vm.navigateToNode('act4_river_pier_19');
        vm.markHotspotSolved('pier_font');
        vm.markHotspotSolved('pier_phuan');
        vm.markHotspotSolved('pier_dialogue');
        vm.selectStoryChoice(
          'pier_showdown_resolution',
          'immediate_tactical_arrest',
        );

        vm.navigateToNode('act4_criminal_court_20');
        final ch20Beats = vm.storyEngine.visibleBeats(
          vm.currentChapterDefinition!.dialogueBeats,
          vm.storyState,
        );
        expect(
          ch20Beats.any((b) => b.id == 'ch20_ending_partial_accountability'),
          isTrue,
        );
        vm.markHotspotSolved('verdict_dialogue');

        final ending = vm.campaignEndingSummary!;
        expect(ending.tier, EndingTier.exposedPartialAccountability);
        expect(ending.syndicateHeat, greaterThan(75));
      },
    );
  });
}
