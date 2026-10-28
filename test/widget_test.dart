import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/main.dart';

void main() {
  testWidgets('SpacelessSyndicateApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SpacelessSyndicateApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('BANGKOK DISTRICT MAP'), findsOneWidget);
    expect(find.text('ACT 1: NIGHT FOOD MARKET'), findsOneWidget);
  });
}
