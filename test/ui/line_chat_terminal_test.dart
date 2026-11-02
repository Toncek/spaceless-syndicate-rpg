import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/line_chat_terminal_widget.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/syntactic_laser_cutter_widget.dart';
import 'package:spaceless_syndicate_rpg/data/models/case_models.dart';

void main() {
  group('LineChatTerminalWidget', () {
    final List<ThaiToken> testTokens = [
      ThaiToken(id: 'w1', th: 'เขา', en: 'he', enph: 'khao', posTag: 'SUBJECT', syllables: []),
      ThaiToken(id: 'w2', th: 'ส่ง', en: 'send', enph: 'song', posTag: 'VERB', syllables: []),
      ThaiToken(id: 'w3', th: 'ของ', en: 'things', enph: 'khong', posTag: 'OBJECT', syllables: []),
      ThaiToken(id: 'w4', th: 'คืนนี้', en: 'tonight', enph: 'khuen ni', posTag: 'TIME_PARTICLE', syllables: []),
    ];

    testWidgets('renders terminal header correctly', (WidgetTester tester) async {
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: LineChatTerminalWidget(
              contactName: 'Ghost-Broker',
              status: 'Offline',
              rawContinuousThai: 'เขาส่งของคืนนี้',
              validCutIndices: const [3, 6, 9], // Example cuts
              forbiddenVowelFrameCuts: const [],
              tokens: testTokens,
            ),
          ),
        ),
      ));

      expect(find.text('Ghost-Broker'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);
      expect(find.text('เขาส่งของคืนนี้'), findsOneWidget);
      expect(find.byType(SyntacticLaserCutterWidget), findsNothing);
    });

    testWidgets('tapping message reveals decryptor', (WidgetTester tester) async {
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: LineChatTerminalWidget(
              contactName: 'K-9 Courier',
              rawContinuousThai: 'เขาส่งของคืนนี้',
              validCutIndices: const [3, 6, 9],
              forbiddenVowelFrameCuts: const [],
              tokens: testTokens,
            ),
          ),
        ),
      ));

      expect(find.byType(SyntacticLaserCutterWidget), findsNothing);

      await tester.tap(find.text('เขาส่งของคืนนี้'));
      await tester.pumpAndSettle();

      expect(find.byType(SyntacticLaserCutterWidget), findsOneWidget);
    });

    testWidgets('resolving decryptor shows secured badge and calls onSolved', (WidgetTester tester) async {
      bool isSolved = false;

      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: LineChatTerminalWidget(
              contactName: 'K-9 Courier',
              rawContinuousThai: 'เขาส่งของคืนนี้',
              validCutIndices: const [3, 6, 9],
              forbiddenVowelFrameCuts: const [],
              tokens: testTokens,
              onSolved: (val) {
                isSolved = val;
              },
            ),
          ),
        ),
      ));

      await tester.tap(find.text('เขาส่งของคืนนี้'));
      await tester.pumpAndSettle();

      // Trigger the internal solve logic of SyntacticLaserCutterWidget, 
      // but since we are just unit testing LineChatTerminalWidget, we can extract the widget and call onSolved directly or simulate it via a test specific interaction.
      // Here we will use the widget's internal callback by interacting with the SyntacticLaserCutterWidget if possible.
      // Actually, we can just find the SyntacticLaserCutterWidget and call its onSolved directly.

      final SyntacticLaserCutterWidget cutter = tester.widget(find.byType(SyntacticLaserCutterWidget));
      
      // We need to call the callback that was passed to it
      cutter.onSolved?.call(true);
      await tester.pumpAndSettle();

      expect(isSolved, isTrue);
      expect(find.text('DECRYPTED / EVIDENCE SECURED'), findsOneWidget);
      
      // The laser cutter should hide after resolving
      expect(find.byType(SyntacticLaserCutterWidget), findsNothing);
    });
  });
}
