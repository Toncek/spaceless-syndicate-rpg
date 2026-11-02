import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/srs_casebook_drawer.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/tools/street_interception_modal.dart';

void main() {
  testWidgets('SrsCasebookDrawer hides verified meaning and reveals on tap', (tester) async {
    final service = SrsCasebookService();
    service.registerWord(
      wordId: 'w_test_01',
      th: 'ข้าว',
      confirmedEn: 'rice',
      initialOpacity: 0.5,
    );

    // Open drawer with isInterrogationActive = true
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SrsCasebookDrawer(
              casebookService: service,
              isInterrogationActive: true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('SRS Casebook'), findsOneWidget);
    expect(find.byKey(const ValueKey('interrogation_peek_warning')), findsOneWidget);
    expect(find.text('ข้าว'), findsOneWidget);
    
    // Meaning should be hidden initially
    expect(find.text('Meaning: rice'), findsNothing);

    // The reveal button should be present
    final revealButton = find.byKey(const ValueKey('reveal_button_w_test_01'));
    expect(revealButton, findsOneWidget);

    // Tap the reveal button
    await tester.tap(revealButton);
    await tester.pumpAndSettle();

    // Now meaning should be visible
    expect(find.text('Meaning: rice'), findsOneWidget);

    // Service should flag street interception
    expect(service.hasPendingStreetInterception, true);

    // Test editing hypothesis
    final hypothesisField = find.byKey(const ValueKey('hypothesis_field_w_test_01'));
    expect(hypothesisField, findsOneWidget);
    await tester.enterText(hypothesisField, 'food staple');
    await tester.pump();

    expect(service.getEntry('w_test_01')!.playerHypothesis, 'food staple');
  });

  testWidgets('StreetInterceptionModal resolves true when correct answer is tapped', (tester) async {
    bool? resolved;
    final entry = CasebookWordEntry(
      wordId: 'w_test_02',
      th: 'น้ำชา',
      confirmedEn: 'tea / bribe money',
      inkOpacity: 0.3,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: StreetInterceptionModal(
              targetWord: entry,
              initialSeconds: 10,
              distractorOptions: const ['rice stall', 'station', 'tomorrow'],
              onEncounterResolved: (val) => resolved = val,
            ),
          ),
        ),
      ),
    );

    expect(find.text('น้ำชา'), findsOneWidget);
    expect(find.text('SYNDICATE ENFORCER INTERCEPTION!'), findsOneWidget);
    expect(find.textContaining('00:10s'), findsOneWidget);

    // Tap correct choice
    final correctButton = find.byKey(const ValueKey('interception_opt_tea / bribe money'));
    expect(correctButton, findsOneWidget);
    await tester.tap(correctButton);
    await tester.pump();

    expect(resolved, true);
  });

  testWidgets('StreetInterceptionModal resolves false when wrong answer is tapped', (tester) async {
    bool? resolved;
    final entry = CasebookWordEntry(
      wordId: 'w_test_02',
      th: 'น้ำชา',
      confirmedEn: 'tea / bribe money',
      inkOpacity: 0.3,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: StreetInterceptionModal(
              targetWord: entry,
              initialSeconds: 10,
              distractorOptions: const ['rice stall', 'station', 'tomorrow'],
              onEncounterResolved: (val) => resolved = val,
            ),
          ),
        ),
      ),
    );

    // Tap wrong choice
    final wrongButton = find.byKey(const ValueKey('interception_opt_station'));
    expect(wrongButton, findsOneWidget);
    await tester.tap(wrongButton);
    await tester.pump();

    expect(resolved, false);
  });
}
