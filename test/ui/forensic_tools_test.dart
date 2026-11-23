import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spaceless_syndicate_rpg/data/models/case_models.dart';
import 'package:spaceless_syndicate_rpg/data/models/syllable_breakdown.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/font_inspector_loupe_widget.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/kham_phuan_oscilloscope_widget.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/syllable_xray_compass_widget.dart';
import 'package:spaceless_syndicate_rpg/services/language_service.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/syntactic_laser_cutter_widget.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/thai_language_drill_widget.dart';

void main() {
  testWidgets('SyntacticLaserCutterWidget triggers rupture on prefix vowel and solves on valid cuts', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    bool solved = false;
    final tokens = [
      const ThaiToken(id: '1', th: 'ฉัน', en: 'I', enph: 'chan', posTag: 'SUBJECT'),
      const ThaiToken(id: '2', th: 'กิน', en: 'eat', enph: 'kin', posTag: 'VERB'),
      const ThaiToken(id: '3', th: 'ข้าว', en: 'rice', enph: 'khaao', posTag: 'OBJECT'),
    ];

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(
        home: Scaffold(
          body: SyntacticLaserCutterWidget(
            rawContinuousThai: 'ฉันกินข้าว',
            validCutIndices: const [3, 6],
            forbiddenVowelFrameCuts: const [1, 7],
            tokens: tokens,
            onSolved: (val) => solved = val,
          ),
        ),
      ),
    ));

    // Initial state: No rupture alert
    expect(find.byKey(const ValueKey('vowel_rupture_alert')), findsNothing);

    // Tap forbidden cut slot (index 1)
    await tester.ensureVisible(find.byKey(const ValueKey('cut_slot_1')));
    await tester.tap(find.byKey(const ValueKey('cut_slot_1')));
    await tester.pump();

    // Verify Vowel Frame Ruptured Alert is displayed
    expect(find.byKey(const ValueKey('vowel_rupture_alert')), findsOneWidget);
    expect(find.textContaining('VOWEL FRAME RUPTURED'), findsOneWidget);

    // Tap valid cuts at index 3 and 6
    await tester.ensureVisible(find.byKey(const ValueKey('cut_slot_3')));
    await tester.tap(find.byKey(const ValueKey('cut_slot_3')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('cut_slot_6')));
    await tester.tap(find.byKey(const ValueKey('cut_slot_6')));
    await tester.pump();

    // Now roles are displayed
    expect(find.text('ASSIGN SYNTACTIC ROLES:'), findsOneWidget);

    // Assign SUBJECT to ฉัน, VERB to กิน, OBJECT to ข้าว
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'SUBJECT').first);
    await tester.tap(find.widgetWithText(ChoiceChip, 'SUBJECT').first);
    await tester.pump();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'VERB').at(1));
    await tester.tap(find.widgetWithText(ChoiceChip, 'VERB').at(1));
    await tester.pump();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'OBJECT').at(2));
    await tester.tap(find.widgetWithText(ChoiceChip, 'OBJECT').at(2));
    await tester.pump();

    expect(solved, true);
    expect(find.text('VERIFIED'), findsOneWidget);
  });

  testWidgets('SyllableXrayCompassWidget renders syllable in valid order and displays badges', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    const syllable = SyllableBreakdown(
      rawSyllable: 'ข้าว',
      initialConsonant: 'ข (kh - high class)',
      vowelPattern: 'า (long aa)',
      finalConsonant: 'ว (w - live sonorant)',
      toneMark: '้',
      transcribedSyllable: 'khaao',
    );

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(
        home: Scaffold(
          body: SyllableXrayCompassWidget(syllable: syllable),
        ),
      ),
    ));

    expect(find.text('/khaao/'), findsOneWidget);
    expect(find.text('High Class (Suung)'), findsOneWidget);
    expect(find.text('Live (Kham Pen)'), findsOneWidget);
    expect(find.text('Zone: RIGHT'), findsOneWidget);
  });

  testWidgets('FontInspectorLoupeWidget detects forgery at target index', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    bool solved = false;

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(
        home: Scaffold(
          body: FontInspectorLoupeWidget(
            corruptedFontText: 'ป้านข้าว',
            schoolFontReference: 'ร้านข้าว',
            lookAlikeGroup: const ['ร', 'ป', 'บ'],
            forgedCharIndex: 0,
            explanationEn: 'In this headless neon font, the forger swapped ร with ป.',
            onSolved: (val) => solved = val,
          ),
        ),
      ),
    ));

    expect(find.byKey(const ValueKey('forgery_explanation_box')), findsNothing);

    // Tap non-forged character index 1
    await tester.tap(find.byKey(const ValueKey('corrupted_char_1')));
    await tester.pump();
    expect(solved, false);
    expect(find.byKey(const ValueKey('forgery_explanation_box')), findsNothing);

    // Tap forged character index 0
    await tester.tap(find.byKey(const ValueKey('corrupted_char_0')));
    await tester.pump();

    expect(solved, true);
    expect(find.byKey(const ValueKey('forgery_explanation_box')), findsOneWidget);
    expect(find.textContaining('forger swapped ร with ป'), findsOneWidget);
  });

  testWidgets('FontInspectorLoupeWidget renders correctly in Slovak on narrow 320x640 screen without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    bool solved = false;

    final container = ProviderContainer();
    container.read(appLanguageProvider.notifier).setLanguage('sk');
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: FontInspectorLoupeWidget(
              corruptedFontText: 'ป้านข้าว',
              schoolFontReference: 'ร้านข้าว',
              lookAlikeGroup: const ['ร', 'ป', 'บ'],
              forgedCharIndex: 0,
              explanationEn: 'In this headless neon font, the forger swapped ร with ป.',
              explanationSk: 'V tomto bezhlavom neónovom fonte falšovateľ vymenil ร za ป.',
              onSolved: (val) => solved = val,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify localized Slovak labels
    expect(find.text('PODOZRIVÝ NEÓNOVÝ NÁPIS'), findsOneWidget);
    expect(find.text('REFERENČNÉ ŠKOLSKÉ PÍSMO'), findsOneWidget);
    expect(find.textContaining('Porovnajte komerčný neónový nápis'), findsOneWidget);

    // Tap forged character
    await tester.tap(find.byKey(const ValueKey('corrupted_char_0')));
    await tester.pumpAndSettle();

    expect(solved, true);
    expect(find.text('ZISTENÁ ŠTRUKTURÁLNA ANOMÁLIA:'), findsOneWidget);
    expect(find.textContaining('V tomto bezhlavom neónovom fonte'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('KhamPhuanOscilloscopeWidget swaps mantles and decodes slang', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    bool solved = false;

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(
        home: Scaffold(
          body: KhamPhuanOscilloscopeWidget(
            rawSlangPair: 'นาช้ำ',
            decodedPair: 'น้ำชา',
            explanationEn: 'Decoded to bribe tea money',
            onSolved: (val) => solved = val,
          ),
        ),
      ),
    ));

    expect(find.text('CURRENT FREQUENCY: นาช้ำ'), findsOneWidget);
    expect(find.text('SLANG DECODED'), findsNothing);

    // Tap swap mantles button
    await tester.ensureVisible(find.byKey(const ValueKey('swap_mantles_button')));
    await tester.tap(find.byKey(const ValueKey('swap_mantles_button')));
    await tester.pump();

    expect(solved, true);
    expect(find.text('CURRENT FREQUENCY: น้ำชา'), findsOneWidget);
    expect(find.text('DECODED'), findsOneWidget);
    expect(find.text('Decoded to bribe tea money'), findsOneWidget);
  });

  testWidgets('KhamPhuanOscilloscopeWidget supports audio playback and complex space-separated pairs', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    String? playedText;
    bool solved = false;

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(
        home: Scaffold(
          body: KhamPhuanOscilloscopeWidget(
            rawSlangPair: 'เท นา',
            decodedPair: 'ทา เน',
            onPlayFrequency: (freq) => playedText = freq,
            onSolved: (val) => solved = val,
          ),
        ),
      ),
    ));

    // Initial audio button test
    final audioBtn = find.byKey(const ValueKey('play_frequency_audio_button'));
    expect(audioBtn, findsOneWidget);
    await tester.ensureVisible(audioBtn);
    await tester.tap(audioBtn);
    await tester.pump();
    expect(playedText, 'เท นา');

    // Swap
    await tester.ensureVisible(find.byKey(const ValueKey('swap_mantles_button')));
    await tester.tap(find.byKey(const ValueKey('swap_mantles_button')));
    await tester.pump();
    expect(solved, true);

    // Audio button on swapped state
    await tester.ensureVisible(audioBtn);
    await tester.tap(audioBtn);
    await tester.pump();
    expect(playedText, 'ทา เน');
  });

  testWidgets('SyntacticLaserCutterWidget consult Casebook callback is triggered', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    bool consultTapped = false;
    final tokens = [
      const ThaiToken(id: '1', th: 'ฉัน', en: 'I', enph: 'chan', posTag: 'SUBJECT'),
    ];

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(
        home: Scaffold(
          body: SyntacticLaserCutterWidget(
            rawContinuousThai: 'ฉัน',
            validCutIndices: const [],
            forbiddenVowelFrameCuts: const [],
            tokens: tokens,
            onConsultCasebook: () => consultTapped = true,
          ),
        ),
      ),
    ));

    final consultBtn = find.byKey(const ValueKey('consult_casebook_cutter_button'));
    expect(consultBtn, findsOneWidget);
    await tester.tap(consultBtn);
    await tester.pump();

    expect(consultTapped, true);
  });

  testWidgets('ThaiLanguageDrillWidget plays TTS and verifies correct answer', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    bool solved = false;

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(
        home: Scaffold(
          body: ThaiLanguageDrillWidget(
            prompt: 'Translate: He sends goods tonight',
            options: const ['เขาส่งของพรุ่งนี้', 'เขาส่งของคืนนี้', 'เขาไปที่นั่น'],
            correctIndex: 1,
            onSolved: (val) => solved = val,
          ),
        ),
      ),
    ));

    expect(find.text('Translate: He sends goods tonight'), findsOneWidget);
    expect(find.text('เขาส่งของพรุ่งนี้'), findsOneWidget);
    expect(find.text('เขาส่งของคืนนี้'), findsOneWidget);
    expect(find.text('เขาไปที่นั่น'), findsOneWidget);

    // Tap play TTS button
    await tester.ensureVisible(find.byKey(const ValueKey('drill_play_tts')));
    await tester.tap(find.byKey(const ValueKey('drill_play_tts')));
    await tester.pump();

    // Select incorrect answer
    await tester.ensureVisible(find.byKey(const ValueKey('drill_option_0')));
    await tester.tap(find.byKey(const ValueKey('drill_option_0')));
    await tester.pump();
    
    // Check answer
    await tester.ensureVisible(find.byKey(const ValueKey('drill_check_button')));
    await tester.tap(find.byKey(const ValueKey('drill_check_button')));
    await tester.pump();

    expect(solved, false);
    
    // Select correct answer
    await tester.ensureVisible(find.byKey(const ValueKey('drill_option_1')));
    await tester.tap(find.byKey(const ValueKey('drill_option_1')));
    await tester.pump();
    
    // Check answer again
    await tester.ensureVisible(find.byKey(const ValueKey('drill_check_button')));
    await tester.tap(find.byKey(const ValueKey('drill_check_button')));
    await tester.pump();

    expect(solved, true);
    expect(find.text('CORRECT!'), findsOneWidget);
  });

  testWidgets('SyntacticLaserCutterWidget solves extended POS tags (MODIFIER, ADVERB, TIME, PREPOSITION, PLACE)', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    bool solved = false;
    final tokens = [
      const ThaiToken(id: '1', th: 'มาก', en: 'very', enph: 'maak', posTag: 'MODIFIER'),
      const ThaiToken(id: '2', th: 'ไว', en: 'fast', enph: 'wai', posTag: 'ADVERB'),
      const ThaiToken(id: '3', th: 'วาน', en: 'yesterday', enph: 'waan', posTag: 'TIME'),
      const ThaiToken(id: '4', th: 'ใน', en: 'in', enph: 'nai', posTag: 'PREPOSITION'),
      const ThaiToken(id: '5', th: 'ตลาด', en: 'market', enph: 'talaat', posTag: 'PLACE'),
    ];

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SyntacticLaserCutterWidget(
              rawContinuousThai: 'มากไววานในตลาด',
              validCutIndices: const [3, 5, 8, 10],
              forbiddenVowelFrameCuts: const [],
              tokens: tokens,
              onSolved: (val) => solved = val,
            ),
          ),
        ),
      ),
    );

    for (final slotIdx in [3, 5, 8, 10]) {
      final slot = find.byKey(ValueKey('cut_slot_$slotIdx'));
      await tester.ensureVisible(slot);
      await tester.tap(slot);
      await tester.pump();
    }

    expect(find.text('ASSIGN SYNTACTIC ROLES:'), findsOneWidget);
    expect(solved, false);

    final expectedChipLabels = ['MODIFIER', 'ADVERB', 'TIME_PARTICLE', 'PREPOSITION', 'PLACE'];
    for (int i = 0; i < expectedChipLabels.length; i++) {
      final chip = find.widgetWithText(ChoiceChip, expectedChipLabels[i]).at(i);
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pump();
    }

    expect(solved, true);
    expect(find.text('VERIFIED'), findsOneWidget);
  });

  testWidgets('SyntacticLaserCutterWidget auto-solves empty posTag tokens when all valid cuts are placed', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    bool solved = false;
    final tokens = [
      const ThaiToken(id: '1', th: 'มา', en: 'come', enph: 'maa', posTag: ''),
      const ThaiToken(id: '2', th: 'ไป', en: 'go', enph: 'pai', posTag: ''),
    ];

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SyntacticLaserCutterWidget(
              rawContinuousThai: 'มาไป',
              validCutIndices: const [2],
              forbiddenVowelFrameCuts: const [],
              tokens: tokens,
              onSolved: (val) => solved = val,
            ),
          ),
        ),
      ),
    );

    expect(solved, false);

    await tester.ensureVisible(find.byKey(const ValueKey('cut_slot_2')));
    await tester.tap(find.byKey(const ValueKey('cut_slot_2')));
    await tester.pump();

    expect(solved, true);
    expect(find.text('VERIFIED'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });
}
