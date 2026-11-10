import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/alibi_confrontation_modal.dart';

void main() {
  group('AlibiConfrontationModal Tests', () {
    final statements = [
      const SuspectStatement(
        id: 's1',
        text: 'I was at the noodle shop all night.',
        contradictoryEvidenceId: 'e2',
      ),
      const SuspectStatement(
        id: 's2',
        text: 'I never met the victim.',
        contradictoryEvidenceId: 'e1',
      ),
    ];

    final evidence = [
      const EvidenceChoice(
        id: 'e1',
        name: 'CCTV Footage',
        description: 'Shows the suspect and victim talking.',
      ),
      const EvidenceChoice(
        id: 'e2',
        name: 'Receipt',
        description: 'Restaurant receipt far from noodle shop.',
      ),
    ];

    testWidgets('renders modal with statements and evidence',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AlibiConfrontationModal(
              suspectName: 'Somchai',
              statements: statements,
              availableEvidence: evidence,
              onConfrontationResult: (isSuccess, statementId, evidenceId) {},
            ),
          ),
        ),
      );

      expect(find.text('Confronting Somchai'), findsOneWidget);
      expect(find.text('I was at the noodle shop all night.'), findsOneWidget);
      expect(find.text('I never met the victim.'), findsOneWidget);
      expect(find.text('CCTV Footage'), findsOneWidget);
      expect(find.text('Receipt'), findsOneWidget);
      
      final buttonFinder = find.widgetWithText(ElevatedButton, 'Present Contradiction');
      expect(buttonFinder, findsOneWidget);
      final button = tester.widget<ElevatedButton>(buttonFinder);
      expect(button.onPressed, isNull, reason: 'Button should be disabled initially');
    });

    testWidgets('successful contradiction calls callback with true',
        (WidgetTester tester) async {
      bool? isSuccessResult;
      String? statementIdResult;
      String? evidenceIdResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AlibiConfrontationModal(
              suspectName: 'Somchai',
              statements: statements,
              availableEvidence: evidence,
              onConfrontationResult: (isSuccess, statementId, evidenceId) {
                isSuccessResult = isSuccess;
                statementIdResult = statementId;
                evidenceIdResult = evidenceId;
              },
            ),
          ),
        ),
      );

      // Select matching pair: s1 and e2
      await tester.ensureVisible(find.text('I was at the noodle shop all night.'));
      await tester.tap(find.text('I was at the noodle shop all night.'));
      await tester.pump();
      
      await tester.ensureVisible(find.text('Receipt'));
      await tester.tap(find.text('Receipt'));
      await tester.pump();

      // Button should now be enabled
      final buttonFinder = find.widgetWithText(ElevatedButton, 'Present Contradiction');
      final button = tester.widget<ElevatedButton>(buttonFinder);
      expect(button.onPressed, isNotNull);

      // Tap button
      await tester.ensureVisible(buttonFinder);
      await tester.tap(buttonFinder);
      await tester.pump();

      expect(isSuccessResult, isTrue);
      expect(statementIdResult, 's1');
      expect(evidenceIdResult, 'e2');
    });

    testWidgets('mismatched contradiction calls callback with false',
        (WidgetTester tester) async {
      bool? isSuccessResult;
      String? statementIdResult;
      String? evidenceIdResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AlibiConfrontationModal(
              suspectName: 'Somchai',
              statements: statements,
              availableEvidence: evidence,
              onConfrontationResult: (isSuccess, statementId, evidenceId) {
                isSuccessResult = isSuccess;
                statementIdResult = statementId;
                evidenceIdResult = evidenceId;
              },
            ),
          ),
        ),
      );

      // Select mismatching pair: s1 and e1
      await tester.ensureVisible(find.text('I was at the noodle shop all night.'));
      await tester.tap(find.text('I was at the noodle shop all night.'));
      await tester.pump();
      
      await tester.ensureVisible(find.text('CCTV Footage'));
      await tester.tap(find.text('CCTV Footage'));
      await tester.pump();

      // Tap button
      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Present Contradiction'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Present Contradiction'));
      await tester.pump();

      expect(isSuccessResult, isFalse);
      expect(statementIdResult, 's1');
      expect(evidenceIdResult, 'e1');
    });
  });
}
