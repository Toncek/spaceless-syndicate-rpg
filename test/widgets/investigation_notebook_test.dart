import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spaceless_syndicate_rpg/widgets/investigation_notebook_widget.dart';
import 'package:spaceless_syndicate_rpg/services/language_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
  });

  Widget createWidgetUnderTest() {
    return const ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: InvestigationNotebookWidget(),
        ),
      ),
    );
  }

  testWidgets('InvestigationNotebookWidget renders tabs and switches them', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Verify tabs exist
    expect(find.text('Clues'), findsOneWidget);
    expect(find.text('Suspects'), findsOneWidget);
    expect(find.text('Timeline'), findsOneWidget);

    // Default tab is Clues, verify clue exists
    expect(find.text('Neon Sign Anomaly'), findsOneWidget);

    // Tap Suspects tab
    await tester.tap(find.text('Suspects'));
    await tester.pumpAndSettle();
    expect(find.text('No suspects identified.'), findsOneWidget);

    // Tap Timeline tab
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    expect(find.text('No timeline events recorded.'), findsOneWidget);
  });

  testWidgets('InvestigationNotebookWidget clue inspection modal works', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Find Inspect button and tap it
    final inspectButton = find.text('Inspect');
    expect(inspectButton, findsOneWidget);
    await tester.tap(inspectButton);
    await tester.pumpAndSettle();

    // Verify modal is shown
    expect(find.text('Neon Sign Anomaly'), findsNWidgets(2)); // List tile + modal
    expect(find.text('Found a mismatched font style indicating a forged shop sign.'), findsNWidgets(2));
    
    // Close modal
    final closeButton = find.text('Close');
    expect(closeButton, findsOneWidget);
    await tester.tap(closeButton);
    await tester.pumpAndSettle();

    // Verify modal is closed
    expect(find.text('Close'), findsNothing);
  });

  testWidgets('InvestigationNotebookWidget changes language dynamically', (WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: InvestigationNotebookWidget(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Clues'), findsOneWidget);
    
    // Change language to Slovak
    await container.read(appLanguageProvider.notifier).setLanguage('sk');
    await tester.pumpAndSettle();

    expect(find.text('Stopy'), findsOneWidget);
    expect(find.text('Podozriví'), findsOneWidget);
    expect(find.text('Časová os'), findsOneWidget);
    expect(find.text('Anomália neónového nápisu'), findsOneWidget);
    
    // Tap Suspects
    await tester.tap(find.text('Podozriví'));
    await tester.pumpAndSettle();
    expect(find.text('Neboli identifikovaní žiadni podozriví.'), findsOneWidget);
  });
}
