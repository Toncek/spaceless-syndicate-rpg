import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/safehouse_rest_terminal_widget.dart';

void main() {
  group('SafehouseRestTerminalWidget', () {
    testWidgets('renders player heat meter correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SafehouseRestTerminalWidget(
              playerHeat: 80,
              reports: const [],
              onRestRecover: () {},
              onAccessBlackMarket: () {},
            ),
          ),
        ),
      );

      expect(find.text('Player Heat: 80%'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('renders district security reports', (WidgetTester tester) async {
      final reports = [
        const DistrictSecurityReport(
          districtName: 'Night Food Market',
          heatPercent: 30,
          policePresenceLevel: 1,
          isBlackoutActive: false,
        ),
        const DistrictSecurityReport(
          districtName: 'Neon Transit Hub',
          heatPercent: 85,
          policePresenceLevel: 3,
          isBlackoutActive: true,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SafehouseRestTerminalWidget(
              playerHeat: 50,
              reports: reports,
              onRestRecover: () {},
              onAccessBlackMarket: () {},
            ),
          ),
        ),
      );

      expect(find.text('Night Food Market'), findsOneWidget);
      expect(find.text('Heat: 30% | Police Presence: Level 1'), findsOneWidget);
      
      expect(find.text('Neon Transit Hub'), findsOneWidget);
      expect(find.text('Heat: 85% | Police Presence: Level 3'), findsOneWidget);

      expect(find.byIcon(Icons.flash_off), findsOneWidget);
    });

    testWidgets('triggers callbacks on button press', (WidgetTester tester) async {
      bool restRecoverTapped = false;
      bool blackMarketTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SafehouseRestTerminalWidget(
              playerHeat: 20,
              reports: const [],
              onRestRecover: () {
                restRecoverTapped = true;
              },
              onAccessBlackMarket: () {
                blackMarketTapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Rest & Recover'));
      await tester.pumpAndSettle();
      expect(restRecoverTapped, isTrue);

      await tester.tap(find.text('Black Market'));
      await tester.pumpAndSettle();
      expect(blackMarketTapped, isTrue);
    });
  });
}
