import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/safehouse_stash_inventory_widget.dart';

void main() {
  group('SafehouseStashInventoryWidget Tests', () {
    final testItems = [
      const StashItem(
        id: '1',
        name: 'Encrypted Drive',
        category: 'Crypto',
        rarity: 'Common',
        quantity: 2,
        isEquipped: false,
        iconPath: 'assets/icons/crypto_drive.png',
      ),
      const StashItem(
        id: '2',
        name: 'Bug Sweeper',
        category: 'Surveillance',
        rarity: 'Rare',
        quantity: 1,
        isEquipped: true,
        iconPath: 'assets/icons/bug_sweeper.png',
      ),
      const StashItem(
        id: '3',
        name: 'Kinetic Pistol',
        category: 'Weapons',
        rarity: 'Epic',
        quantity: 1,
        isEquipped: false,
        iconPath: 'assets/icons/pistol.png',
      ),
      const StashItem(
        id: '4',
        name: 'VIP Badge',
        category: 'Disguises',
        rarity: 'Legendary',
        quantity: 5,
        isEquipped: false,
        iconPath: 'assets/icons/badge.png',
      ),
    ];

    Widget createWidgetUnderTest({
      List<StashItem>? items,
      int maxCapacity = 30,
      ValueChanged<StashItem>? onToggleEquip,
      ValueChanged<StashItem>? onDropItem,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: SafehouseStashInventoryWidget(
            items: items ?? testItems,
            maxCapacity: maxCapacity,
            onToggleEquip: onToggleEquip ?? (_) {},
            onDropItem: onDropItem ?? (_) {},
          ),
        ),
      );
    }

    testWidgets('renders capacity ratio correctly', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Total quantity = 2 + 1 + 1 + 5 = 9
      expect(find.text('9 / 30 Slots'), findsOneWidget);
    });

    testWidgets('renders items for "All" category by default', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Encrypted Drive'), findsOneWidget);
      expect(find.text('Bug Sweeper'), findsOneWidget);
      expect(find.text('Kinetic Pistol'), findsOneWidget);
      expect(find.text('VIP Badge'), findsOneWidget);
    });

    testWidgets('filters items when switching tabs', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Tap 'Crypto' filter
      await tester.tap(find.text('Crypto'));
      await tester.pumpAndSettle();

      expect(find.text('Encrypted Drive'), findsOneWidget);
      expect(find.text('Bug Sweeper'), findsNothing);
      expect(find.text('Kinetic Pistol'), findsNothing);
      expect(find.text('VIP Badge'), findsNothing);

      // Tap 'Weapons' filter
      await tester.tap(find.text('Weapons'));
      await tester.pumpAndSettle();

      expect(find.text('Kinetic Pistol'), findsOneWidget);
      expect(find.text('Encrypted Drive'), findsNothing);
    });

    testWidgets('taps an item and triggers action callbacks', (WidgetTester tester) async {
      StashItem? toggledItem;
      StashItem? droppedItem;

      await tester.pumpWidget(createWidgetUnderTest(
        onToggleEquip: (item) {
          toggledItem = item;
        },
        onDropItem: (item) {
          droppedItem = item;
        },
      ));

      // Tap an item to open action panel
      await tester.tap(find.text('Kinetic Pistol'));
      await tester.pumpAndSettle();

      // Action panel should be visible
      expect(find.text('Equip'), findsOneWidget);
      expect(find.text('Inspect'), findsOneWidget);
      expect(find.text('Drop'), findsOneWidget);

      // Tap Equip
      await tester.tap(find.text('Equip'));
      await tester.pumpAndSettle();
      expect(toggledItem?.id, '3');

      // Tap Drop
      await tester.tap(find.text('Drop'));
      await tester.pumpAndSettle();
      expect(droppedItem?.id, '3');
    });

    testWidgets('shows unequip for equipped item', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Tap an equipped item
      await tester.tap(find.text('Bug Sweeper'));
      await tester.pumpAndSettle();

      expect(find.text('Unequip'), findsOneWidget);
    });
  });
}
