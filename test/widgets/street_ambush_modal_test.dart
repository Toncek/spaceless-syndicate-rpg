import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spaceless_syndicate_rpg/widgets/street_ambush_modal.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';

void main() {
  testWidgets('StreetAmbushModal resolves correctly when quick-solve correct option is selected', (WidgetTester tester) async {
    bool? resolvedSuccess;
    
    final targetWord = CasebookWordEntry(
      wordId: 'rice_1',
      th: 'ข้าว',
      confirmedEn: 'rice',
      playerHypothesis: '',
      inkOpacity: 1.0,
      srsInterval: 1,
      repetitions: 1,
      easeFactor: 2.0,
      peekedDuringInterrogation: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: StreetAmbushModal(
              targetWord: targetWord,
              onEncounterResolved: (success) {
                resolvedSuccess = success;
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('ข้าว'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('interception_opt_rice')));
    await tester.pumpAndSettle();

    expect(resolvedSuccess, isTrue);
  });

  testWidgets('StreetAmbushModal resolves correctly when bribe is selected', (WidgetTester tester) async {
    bool? resolvedSuccess;
    
    final targetWord = CasebookWordEntry(
      wordId: 'rice_1',
      th: 'ข้าว',
      confirmedEn: 'rice',
      playerHypothesis: '',
      inkOpacity: 1.0,
      srsInterval: 1,
      repetitions: 1,
      easeFactor: 2.0,
      peekedDuringInterrogation: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: StreetAmbushModal(
              targetWord: targetWord,
              onEncounterResolved: (success) {
                resolvedSuccess = success;
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('btn_bribe')));
    await tester.tap(find.byKey(const ValueKey('btn_bribe')));
    await tester.pumpAndSettle();

    expect(resolvedSuccess, isTrue);
  });

  testWidgets('StreetAmbushModal resolves correctly when escape is selected', (WidgetTester tester) async {
    bool? resolvedSuccess;
    
    final targetWord = CasebookWordEntry(
      wordId: 'rice_1',
      th: 'ข้าว',
      confirmedEn: 'rice',
      playerHypothesis: '',
      inkOpacity: 1.0,
      srsInterval: 1,
      repetitions: 1,
      easeFactor: 2.0,
      peekedDuringInterrogation: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: StreetAmbushModal(
              targetWord: targetWord,
              onEncounterResolved: (success) {
                resolvedSuccess = success;
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('btn_escape')));
    await tester.tap(find.byKey(const ValueKey('btn_escape')));
    await tester.pumpAndSettle();

    expect(resolvedSuccess, isFalse);
  });
}
