import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/tone_contour_oscilloscope_widget.dart';

void main() {
  Widget createWidgetUnderTest({
    required String targetSyllable,
    required String targetTone,
    ValueChanged<bool>? onSolved,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: ToneContourOscilloscopeWidget(
          targetSyllable: targetSyllable,
          targetTone: targetTone,
          onSolved: onSolved,
        ),
      ),
    );
  }

  group('ToneContourOscilloscopeWidget Tests', () {
    testWidgets('renders target syllable correctly', (WidgetTester tester) async {
      const targetSyllable = 'ข้าว';
      
      await tester.pumpWidget(createWidgetUnderTest(
        targetSyllable: targetSyllable,
        targetTone: 'Falling',
      ));

      expect(find.text(targetSyllable), findsOneWidget);
    });

    testWidgets('selecting incorrect tone does not trigger onSolved or show success message', (WidgetTester tester) async {
      bool solved = false;
      
      await tester.pumpWidget(createWidgetUnderTest(
        targetSyllable: 'ข้าว',
        targetTone: 'Falling',
        onSolved: (val) => solved = val,
      ));

      // Select an incorrect tone
      await tester.tap(find.widgetWithText(ChoiceChip, 'Mid'));
      await tester.pump();

      expect(solved, isFalse);
      expect(find.text('FREQUENCY CONTOUR LOCKED'), findsNothing);
    });

    testWidgets('selecting correct tone triggers onSolved and shows success message', (WidgetTester tester) async {
      bool solved = false;
      
      await tester.pumpWidget(createWidgetUnderTest(
        targetSyllable: 'ข้าว',
        targetTone: 'Falling',
        onSolved: (val) => solved = val,
      ));

      // Select the correct tone
      await tester.tap(find.widgetWithText(ChoiceChip, 'Falling'));
      await tester.pump();

      expect(solved, isTrue);
      expect(find.text('FREQUENCY CONTOUR LOCKED'), findsOneWidget);
    });
  });
}
