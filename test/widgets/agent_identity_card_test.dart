import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/agent_identity_card.dart';

void main() {
  testWidgets('AgentIdentityCard renders front details correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: AgentIdentityCard(
              codename: 'Cipher',
              rankTier: 'Tier 1 - Novice',
              avatarAsset: 'assets/avatar.png',
              factionAffiliation: 'Spaceless Syndicate',
              signature: 'ลายเซ็น',
              streakBadge: 5,
              stats: {'Missions': '12', 'Accuracy': '98%'},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Cipher'), findsOneWidget);
    expect(find.text('TIER 1 - NOVICE'), findsOneWidget);
    expect(find.text('SPACELESS SYNDICATE'), findsOneWidget);
    expect(find.text('ลายเซ็น'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    
    // Test that the back stats are not initially visible
    expect(find.text('AGENT STATS'), findsNothing);
  });

  testWidgets('AgentIdentityCard flips to reveal stats on tap', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: AgentIdentityCard(
              codename: 'Cipher',
              rankTier: 'Tier 1 - Novice',
              avatarAsset: 'assets/avatar.png',
              factionAffiliation: 'Spaceless Syndicate',
              signature: 'ลายเซ็น',
              streakBadge: 5,
              stats: {'Missions': '12', 'Accuracy': '98%'},
            ),
          ),
        ),
      ),
    );

    // Initial state: front is visible
    expect(find.text('Cipher'), findsOneWidget);
    expect(find.text('AGENT STATS'), findsNothing);

    // Tap to flip
    await tester.tap(find.byType(AgentIdentityCard));
    await tester.pumpAndSettle();

    // After flip, back is visible
    expect(find.text('AGENT STATS'), findsOneWidget);
    expect(find.text('Missions'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Accuracy'), findsOneWidget);
    expect(find.text('98%'), findsOneWidget);
    
    // Front details are not visible
    expect(find.text('Cipher'), findsNothing);
  });
}
