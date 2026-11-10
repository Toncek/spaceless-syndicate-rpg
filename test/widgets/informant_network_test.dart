import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/informant_network_widget.dart';

void main() {
  const informant1 = InformantContact(
    id: 'info_1',
    alias: 'Ghost',
    district: 'Khlong Toei',
    trustPercent: 0.5,
    bribeCostCredits: 100,
    isUnlocked: false,
    intelSnippet: 'Intel 1',
  );

  const informant2 = InformantContact(
    id: 'info_2',
    alias: 'Shadow',
    district: 'Chinatown',
    trustPercent: 1.0,
    bribeCostCredits: 200,
    isUnlocked: true,
    intelSnippet: 'Intel 2',
  );

  Widget createTestWidget({
    required List<InformantContact> informants,
    int playerCredits = 150,
    ValueChanged<InformantContact>? onBribeInformant,
    ValueChanged<InformantContact>? onRequestIntel,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: InformantNetworkWidget(
          informants: informants,
          playerCredits: playerCredits,
          onBribeInformant: onBribeInformant ?? (_) {},
          onRequestIntel: onRequestIntel ?? (_) {},
        ),
      ),
    );
  }

  testWidgets('renders cards for informants', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget(informants: [informant1, informant2]));

    expect(find.text('Ghost'), findsOneWidget);
    expect(find.text('Khlong Toei'), findsOneWidget);
    expect(find.text('Shadow'), findsOneWidget);
    expect(find.text('Chinatown'), findsOneWidget);
  });

  testWidgets('disables bribe button when not enough credits', (WidgetTester tester) async {
    // Player has 50 credits, informant1 costs 100
    await tester.pumpWidget(createTestWidget(
      informants: [informant1],
      playerCredits: 50,
    ));

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.enabled, isFalse);
  });

  testWidgets('enables bribe button when enough credits', (WidgetTester tester) async {
    // Player has 150 credits, informant1 costs 100
    await tester.pumpWidget(createTestWidget(
      informants: [informant1],
      playerCredits: 150,
    ));

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.enabled, isTrue);
  });

  testWidgets('calls onBribeInformant when Bribe button is tapped', (WidgetTester tester) async {
    InformantContact? bribedContact;

    await tester.pumpWidget(createTestWidget(
      informants: [informant1],
      playerCredits: 150,
      onBribeInformant: (contact) => bribedContact = contact,
    ));

    await tester.tap(find.text('Bribe (100 CR)'));
    await tester.pump();

    expect(bribedContact, informant1);
  });

  testWidgets('calls onRequestIntel when Request Intel button is tapped', (WidgetTester tester) async {
    InformantContact? intelContact;

    await tester.pumpWidget(createTestWidget(
      informants: [informant2],
      onRequestIntel: (contact) => intelContact = contact,
    ));

    await tester.tap(find.text('Request Intel'));
    await tester.pump();

    expect(intelContact, informant2);
  });
}
