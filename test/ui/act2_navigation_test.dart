import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';
import 'package:spaceless_syndicate_rpg/services/tts_service.dart';
import 'package:spaceless_syndicate_rpg/ui/view_models/investigation_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CaseRepository caseRepository;
  late SrsCasebookService casebookService;
  late TtsService ttsService;
  late InvestigationViewModel viewModel;

  setUp(() {
    caseRepository = CaseRepository();
    casebookService = SrsCasebookService();
    ttsService = TtsService();
    viewModel = InvestigationViewModel(
      caseRepository: caseRepository,
      casebookService: casebookService,
      ttsService: ttsService,
    );
  });

  group('Act Navigation and Unlock Logic', () {
    test('Initial state: only Act 1 is unlocked', () {
      expect(viewModel.unlockedActs, contains(1));
      expect(viewModel.unlockedActs, isNot(contains(2)));
      expect(viewModel.isActUnlocked(1), isTrue);
      expect(viewModel.isActUnlocked(2), isFalse);
    });

    test('Loading locked Act 2 does not load case', () async {
      await viewModel.loadAct(2);
      expect(viewModel.currentCase, isNull);
    });

    test('Unlocking Act 2 allows loading it and registers vocabulary', () async {
      viewModel.unlockAct(2);
      expect(viewModel.isActUnlocked(2), isTrue);

      await viewModel.loadAct(2);

      expect(viewModel.currentCase, isNotNull);
      expect(viewModel.currentCase!.caseId, 'case_02_phantom_cargo');
      expect(viewModel.currentNode, isNotNull);

      // Verify some words are registered in the casebook service
      final allWords = casebookService.allWords.map((w) => w.wordId).toSet();
      expect(allWords.contains('w_act2_01'), isTrue);
      expect(allWords.contains('w_act2_02'), isTrue);
    });

    test('Solving all hotspots in Act 1 automatically unlocks Act 2', () async {
      // First load act 1
      await viewModel.loadAct(1);
      expect(viewModel.currentCase, isNotNull);
      expect(viewModel.currentCase!.caseId, 'case_01_vanishing_ledger');
      
      // Before solving, Act 2 should be locked
      expect(viewModel.isActUnlocked(2), isFalse);

      // Mark first two hotspots solved
      viewModel.markHotspotSolved('neon_sign_forgery');
      viewModel.markHotspotSolved('witness_somchai_dialogue');
      expect(viewModel.isActUnlocked(2), isFalse);

      // Mark the rest of the hotspots solved
      viewModel.markHotspotSolved('radio_kham_phuan_code');
      viewModel.markHotspotSolved('line_terminal_leak');

      // Now Act 2 should be unlocked automatically
      expect(viewModel.isActUnlocked(2), isTrue);
    });
  });
}
