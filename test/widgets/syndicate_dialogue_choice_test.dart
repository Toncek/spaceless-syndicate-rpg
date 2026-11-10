import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spaceless_syndicate_rpg/widgets/syndicate_dialogue_choice_widget.dart';
import 'package:spaceless_syndicate_rpg/services/language_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget createTestWidget({
    required List<DialogueChoiceItem> choices,
    Duration? duration,
    VoidCallback? onTimeout,
    required ValueChanged<DialogueChoiceItem> onChoiceSelected,
  }) {
    return ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: SyndicateDialogueChoiceWidget(
            choices: choices,
            duration: duration,
            onTimeout: onTimeout,
            onChoiceSelected: onChoiceSelected,
          ),
        ),
      ),
    );
  }

  testWidgets('renders choices and hints correctly in default (en) language', (WidgetTester tester) async {
    final choices = [
      const DialogueChoiceItem(
        id: '1',
        textEn: 'Hello',
        textSk: 'Ahoj',
        hint: 'Friendly',
      ),
      const DialogueChoiceItem(
        id: '2',
        textEn: 'Goodbye',
        textSk: 'Dovidenia',
      ),
    ];

    await tester.pumpWidget(createTestWidget(
      choices: choices,
      onChoiceSelected: (_) {},
    ));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Friendly'), findsOneWidget);
    expect(find.text('Goodbye'), findsOneWidget);
    expect(find.text('Ahoj'), findsNothing);
    expect(find.text('Dovidenia'), findsNothing);
  });

  testWidgets('invokes onChoiceSelected with correct choice', (WidgetTester tester) async {
    DialogueChoiceItem? selectedChoice;
    final choices = [
      const DialogueChoiceItem(id: '1', textEn: 'Yes', textSk: 'Ano'),
      const DialogueChoiceItem(id: '2', textEn: 'No', textSk: 'Nie'),
    ];

    await tester.pumpWidget(createTestWidget(
      choices: choices,
      onChoiceSelected: (choice) => selectedChoice = choice,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yes'));
    expect(selectedChoice?.id, '1');

    await tester.tap(find.text('No'));
    expect(selectedChoice?.id, '2');
  });

  testWidgets('displays countdown timer and invokes onTimeout', (WidgetTester tester) async {
    bool timeoutCalled = false;
    final choices = [
      const DialogueChoiceItem(id: '1', textEn: 'Run', textSk: 'Utekaj'),
    ];

    await tester.pumpWidget(createTestWidget(
      choices: choices,
      duration: const Duration(milliseconds: 500),
      onTimeout: () => timeoutCalled = true,
      onChoiceSelected: (_) {},
    ));

    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle(const Duration(milliseconds: 600));

    expect(timeoutCalled, true);
  });

  testWidgets('localizes choices based on appLanguageProvider', (WidgetTester tester) async {
    final choices = [
      const DialogueChoiceItem(id: '1', textEn: 'Left', textSk: 'Vlavo'),
    ];
    
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: SyndicateDialogueChoiceWidget(
              choices: choices,
              onChoiceSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Left'), findsOneWidget);
    expect(find.text('Vlavo'), findsNothing);

    // Switch language to Slovak
    await container.read(appLanguageProvider.notifier).setLanguage('sk');
    await tester.pumpAndSettle();

    expect(find.text('Vlavo'), findsOneWidget);
    expect(find.text('Left'), findsNothing);
  });
}
