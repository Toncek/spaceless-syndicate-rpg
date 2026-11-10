import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/phoneme_soundboard_widget.dart';

void main() {
  final testItems = [
    const PhonemeItem(
      symbol: 'ก',
      ipa: 'k',
      romanization: 'k',
      audioAssetPath: 'assets/audio/phonemes/k_unaspirated.mp3',
      classGroup: ConsonantClass.mid,
    ),
    const PhonemeItem(
      symbol: 'ข',
      ipa: 'kʰ',
      romanization: 'kh',
      audioAssetPath: 'assets/audio/phonemes/kh_aspirated_high.mp3',
      classGroup: ConsonantClass.high,
    ),
    const PhonemeItem(
      symbol: 'ค',
      ipa: 'kʰ',
      romanization: 'kh',
      audioAssetPath: 'assets/audio/phonemes/kh_aspirated_low.mp3',
      classGroup: ConsonantClass.low,
    ),
  ];

  Widget createWidgetUnderTest({ValueChanged<PhonemeItem>? onPlayPhoneme}) {
    return MaterialApp(
      home: Scaffold(
        body: PhonemeSoundboardWidget(
          items: testItems,
          onPlayPhoneme: onPlayPhoneme ?? (_) {},
        ),
      ),
    );
  }

  group('PhonemeSoundboardWidget Tests', () {
    testWidgets('Renders all phoneme items initially', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('ก'), findsOneWidget);
      expect(find.text('ข'), findsOneWidget);
      expect(find.text('ค'), findsOneWidget);
      expect(find.text('/k/'), findsOneWidget);
      expect(find.text('/kʰ/'), findsNWidgets(2));
    });

    testWidgets('Filters items by High class', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      final highFilterFinder = find.widgetWithText(ActionChip, 'High');
      await tester.ensureVisible(highFilterFinder);
      await tester.tap(highFilterFinder);
      await tester.pumpAndSettle();

      expect(find.text('ข'), findsOneWidget);
      expect(find.text('ก'), findsNothing);
      expect(find.text('ค'), findsNothing);
    });

    testWidgets('Filters items by Mid class', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      final midFilterFinder = find.widgetWithText(ActionChip, 'Mid');
      await tester.ensureVisible(midFilterFinder);
      await tester.tap(midFilterFinder);
      await tester.pumpAndSettle();

      expect(find.text('ก'), findsOneWidget);
      expect(find.text('ข'), findsNothing);
      expect(find.text('ค'), findsNothing);
    });

    testWidgets('Filters items by Low class', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      final lowFilterFinder = find.widgetWithText(ActionChip, 'Low');
      await tester.ensureVisible(lowFilterFinder);
      await tester.tap(lowFilterFinder);
      await tester.pumpAndSettle();

      expect(find.text('ค'), findsOneWidget);
      expect(find.text('ก'), findsNothing);
      expect(find.text('ข'), findsNothing);
    });

    testWidgets('Tapping item triggers callback and animation', (WidgetTester tester) async {
      PhonemeItem? playedItem;
      await tester.pumpWidget(createWidgetUnderTest(
        onPlayPhoneme: (item) => playedItem = item,
      ));

      final itemFinder = find.text('ก');
      await tester.ensureVisible(itemFinder);
      await tester.tap(itemFinder);
      await tester.pump(); // Start animation

      expect(playedItem, isNotNull);
      expect(playedItem?.symbol, 'ก');
      
      // Let the glow animation finish reversing
      await tester.pumpAndSettle();
    });
  });
}
