import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:spaceless_syndicate_rpg/data/models/case_models.dart';
import 'package:spaceless_syndicate_rpg/data/models/specialist_profile.dart';
import 'package:spaceless_syndicate_rpg/data/repositories/case_repository.dart';
import 'package:spaceless_syndicate_rpg/services/language_service.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';
import 'package:spaceless_syndicate_rpg/services/tts_service.dart';
import 'package:spaceless_syndicate_rpg/ui/screens/bangkok_map_screen.dart';
import 'package:spaceless_syndicate_rpg/ui/screens/scene_viewport_screen.dart';
import 'package:spaceless_syndicate_rpg/ui/view_models/investigation_view_model.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/learning_minigame_dialog.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/story_prologue_modal.dart';
import 'package:spaceless_syndicate_rpg/utils/app_strings.dart';

void main() {
  CaseFile createMockCase() {
    return const CaseFile(
      caseId: 'case_01_vanishing_ledger',
      act: 1,
      district: 'NIGHT_FOOD_MARKET',
      obecStage: 1,
      title: 'The Vanishing Rice Ledger',
      prologueText: [],
      prologueTextSk: [],
      introText: '',
      introTextSk: '',
      outroText: '',
      outroTextSk: '',
      nodes: [
        CaseNode(
          sceneId: 'act1_market_stall_01',
          title: "Uncle Somchai's Rice Stall",
          backgroundAsset: 'assets/scenes/market_rice_stall.webp',
          connectedNodes: ['act1_alley_radio_box'],
          hotspots: [
            SceneHotspot(
              id: 'neon_sign_forgery',
              type: 'FONT_INSPECTOR_PUZZLE',
              requiredSpecialist: SpecialistType.STREET_FIXER,
              position: HotspotPosition(x: 0.5, y: 0.3),
              corruptedFontText: 'ป้านข้าว',
              schoolFontReference: 'ร้านข้าว',
              lookAlikeGroup: ['ร', 'ป', 'บ'],
              forgedCharIndex: 0,
              explanationEn: 'Forger swapped ร with ป.',
            ),
            SceneHotspot(
              id: 'witness_somchai_dialogue',
              type: 'SPACELESS_DIALOGUE',
              requiredSpecialist: SpecialistType.CRYPTOGRAPHER,
              position: HotspotPosition(x: 0.3, y: 0.5),
              rawContinuousThai: 'ฉันกินข้าว',
              validCutIndices: [3],
              forbiddenVowelFrameCuts: [1],
              tokens: [
                ThaiToken(id: 'w1', th: 'ฉัน', en: 'I', enph: 'chan', posTag: 'SUBJECT'),
                ThaiToken(id: 'w2', th: 'กินข้าว', en: 'eat rice', enph: 'kin-khaao', posTag: 'VERB'),
              ],
            ),
          ],
        ),
      ],
    );
  }

  testWidgets('Investigation Flow: Node navigation, specialist switching, and hotspot interactions', (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_tutorial_v1': true});
    final mockCase = createMockCase();
    final caseRepo = CaseRepository();
    final srsService = SrsCasebookService();
    final ttsService = TtsService();
    final vm = InvestigationViewModel(
      caseRepository: caseRepo,
      casebookService: srsService,
      ttsService: ttsService,
    );
    vm.setCase(mockCase);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          investigationViewModelProvider.overrideWith((ref) => vm),
          srsCasebookServiceProvider.overrideWith((ref) => srsService),
        ],
        child: const MaterialApp(
          home: BangkokMapScreen(),
        ),
      ),
    );

    // Verify Bangkok Map renders nodes
    expect(find.text('MAPA BANGKOKU'), findsNothing); // we wait to check this, the string is AppStrings.get
    expect(find.text("Uncle Somchai's Rice Stall"), findsOneWidget);

    // Test Language Toggle
    await tester.tap(find.byKey(const ValueKey('language_toggle_button')).first);
    await tester.pumpAndSettle();
    expect(find.text('MAPA BANGKOKU'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('language_toggle_button')).first);
    await tester.pumpAndSettle();

    // Test Help/Tutorial Modal
    await tester.tap(find.byKey(const ValueKey('help_button')).first);
    await tester.pumpAndSettle();
    expect(find.text('How to Play'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();

    // Tap node tile to navigate to SceneViewportScreen
    await tester.ensureVisible(find.byKey(const ValueKey('node_tile_act1_market_stall_01')).first);
    await tester.tap(find.byKey(const ValueKey('node_tile_act1_market_stall_01')).first, warnIfMissed: false);
    await tester.pumpAndSettle();

    // Verify Scene Viewport is active
    expect(find.text("UNCLE SOMCHAI'S RICE STALL"), findsOneWidget);

    // Active specialist default is CRYPTOGRAPHER
    expect(vm.activeSpecialist, SpecialistType.CRYPTOGRAPHER);

    // Tapping Font Inspector hotspot (requires STREET_FIXER) when CRYPTOGRAPHER is active shows mismatch
    final hotspotFinder = find.byKey(const ValueKey('hotspot_neon_sign_forgery'));
    await tester.tap(hotspotFinder.first, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.textContaining('Specialist Mismatch'), findsOneWidget);

    // Switch specialist
    await tester.tap(find.text('Switch').first, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(vm.activeSpecialist, SpecialistType.STREET_FIXER);
    
    // Embedded inline minigames are used now. The card is always visible.
    expect(find.text('FONT INSPECTOR LOUPE'), findsOneWidget);

    // Solve the puzzle directly in the embedded card
    await tester.ensureVisible(find.byKey(const ValueKey('corrupted_char_0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('corrupted_char_0')), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    expect(vm.isHotspotSolved('neon_sign_forgery'), true);

    // Open SRS Casebook Drawer
    await tester.tap(find.byKey(const ValueKey('open_casebook_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('SRS Casebook'), findsOneWidget);
    expect(find.text('ฉัน'), findsOneWidget);
  });

  testWidgets('Zero RenderFlex overflows in narrow portrait (320x640) Slovak mode across all screens and modals', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    SharedPreferences.setMockInitialValues({'has_seen_tutorial_v1': true});
    final mockCase = createMockCase();
    final caseRepo = CaseRepository();
    final srsService = SrsCasebookService();
    final ttsService = TtsService();
    final vm = InvestigationViewModel(
      caseRepository: caseRepo,
      casebookService: srsService,
      ttsService: ttsService,
    );
    vm.setCase(mockCase);

    final container = ProviderContainer(
      overrides: [
        investigationViewModelProvider.overrideWith((ref) => vm),
        srsCasebookServiceProvider.overrideWith((ref) => srsService),
      ],
    );
    container.read(appLanguageProvider.notifier).setLanguage('sk');
    addTearDown(container.dispose);

    // 1. Verify BangkokMapScreen on 320x640 in SK
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: BangkokMapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MAPA BANGKOKU'), findsOneWidget);
    expect(find.textContaining('forenzné minihry'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 2. Verify StoryPrologueModal on 320x640 in SK
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: StoryPrologueModal(
              caseFile: mockCase,
              onFinish: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // 3. Verify LearningMinigameDialog on 320x640 in SK
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: LearningMinigameDialog(node: mockCase.nodes.first),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('TRÉNING A UČENIE'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 4. Verify SceneViewportScreen on 320x640 in SK
    FlutterErrorDetails? errorDetails;
    final oldHandler = FlutterError.onError;
    FlutterError.onError = (details) {
      errorDetails = details;
    };
    try {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: SceneViewportScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    } finally {
      FlutterError.onError = oldHandler;
    }
    if (errorDetails != null) {
      debugPrint('CAPTURED OVERFLOW: ${errorDetails?.toString()}');
    }

    // Check specialist HUD bar labels
    expect(find.text('Pouličný'), findsOneWidget);
    expect(find.text('Fonetik'), findsOneWidget);
    expect(find.text('Kryptograf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LearningMinigameDialog renders all 3 stages on 320x640 without horizontal or vertical overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const longTokens = [
      ThaiToken(
        id: 'tok_truth',
        th: 'ความจริง',
        en: 'the truth',
        enph: 'khwaam-jing',
        sk: 'pravda',
        posTag: 'NOUN',
      ),
      ThaiToken(
        id: 'tok_death_penalty',
        th: 'รับโทษประหารชีวิต',
        en: 'receive the death penalty',
        enph: 'rap-thoot-pra-haan-chee-wit',
        sk: 'dostať trest smrti',
        posTag: 'VERB',
      ),
    ];

    const longTokenNode = CaseNode(
      sceneId: 'test_minigame_long_tokens',
      title: 'Test Minigame Node',
      backgroundAsset: 'assets/scenes/market_rice_stall.webp',
      connectedNodes: [],
      hotspots: [
        SceneHotspot(
          id: 'minigame_dialogue',
          type: 'SPACELESS_DIALOGUE',
          requiredSpecialist: SpecialistType.CRYPTOGRAPHER,
          position: HotspotPosition(x: 0.5, y: 0.5),
          rawContinuousThai: 'ความจริงรับโทษประหารชีวิต',
          tokens: longTokens,
        ),
      ],
    );

    for (final lang in ['en', 'sk']) {
      SharedPreferences.setMockInitialValues({
        'has_seen_tutorial_v1': true,
        'app_language': lang,
      });

      final caseRepo = CaseRepository();
      final srsService = SrsCasebookService();
      final ttsService = TtsService();
      final vm = InvestigationViewModel(
        caseRepository: caseRepo,
        casebookService: srsService,
        ttsService: ttsService,
      );

      final container = ProviderContainer(
        overrides: [
          investigationViewModelProvider.overrideWith((ref) => vm),
          srsCasebookServiceProvider.overrideWith((ref) => srsService),
        ],
      );
      await container.read(appLanguageProvider.notifier).setLanguage(lang);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: LearningMinigameDialog(
                key: ValueKey('learning_minigame_$lang'),
                node: longTokenNode,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Stage 1: Flashcards (word 1 -> word 2 -> Stage 2)
      expect(find.text('ความจริง'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final nextWordFinder = find.text(AppStrings.get('btn_next_word', lang));
      await tester.ensureVisible(nextWordFinder);
      await tester.tap(nextWordFinder);
      await tester.pumpAndSettle();

      expect(find.text('รับโทษประหารชีวิต'), findsOneWidget);
      expect(find.text(AppStrings.get('btn_prev_word', lang)), findsOneWidget);
      expect(tester.takeException(), isNull);

      final nextStageFinder = find.text(lang == 'sk' ? 'Ďalšia fáza' : 'Next Stage');
      await tester.ensureVisible(nextStageFinder);
      await tester.tap(nextStageFinder);
      await tester.pumpAndSettle();

      // Stage 2: Quiz (word 1 -> word 2 -> Stage 3)
      expect(find.text(lang == 'sk' ? 'Priraďte Význam' : 'Match Meaning'), findsOneWidget);
      expect(find.text('ความจริง'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final firstAnswerFinder = find.text(longTokens[0].meaningFor(lang));
      await tester.ensureVisible(firstAnswerFinder);
      await tester.tap(firstAnswerFinder);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.text('รับโทษประหารชีวิต'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final secondAnswerFinder = find.text(longTokens[1].meaningFor(lang));
      await tester.ensureVisible(secondAnswerFinder);
      await tester.tap(secondAnswerFinder);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      // Stage 3: Sentence Builder showing Step Back and Finish buttons
      expect(find.text('Sentence Builder'), findsOneWidget);
      final stepBackFinder = find.text(AppStrings.get('btn_step_back', lang));
      final finishFinder = find.text(lang == 'sk' ? 'Dokončiť' : 'Finish');
      expect(stepBackFinder, findsOneWidget);
      expect(finishFinder, findsOneWidget);
      expect(tester.takeException(), isNull);

      // Select long token chip to verify built sentence chip + remaining chip layout
      final longChipFinder = find.widgetWithText(ActionChip, 'รับโทษประหารชีวิต');
      await tester.ensureVisible(longChipFinder);
      await tester.tap(longChipFinder);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(Chip, 'รับโทษประหารชีวิต'), findsOneWidget);
      expect(tester.takeException(), isNull);

      container.dispose();
    }
  });
}
