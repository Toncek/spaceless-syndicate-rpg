import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/case_timeline_scrubber_widget.dart';
import 'package:spaceless_syndicate_rpg/ui/theme/syndicate_theme.dart';

void main() {
  group('CaseTimelineScrubberWidget Tests', () {
    final List<TimelineEventEntry> testEvents = [
      const TimelineEventEntry(
        id: 'ev1',
        title: 'Initial Report',
        timestampFormatted: '18:00',
        description: 'First call received.',
      ),
      const TimelineEventEntry(
        id: 'ev2',
        title: 'Suspect Interview',
        timestampFormatted: '19:30',
        description: 'Suspect claims to be at home.',
        isEvidenceDiscovered: true,
      ),
      const TimelineEventEntry(
        id: 'ev3',
        title: 'Wiretap Intercept',
        timestampFormatted: '19:35',
        description: 'Wiretap shows suspect was at the club.',
        isContradiction: true,
      ),
    ];

    Widget buildTestableWidget(int selectedIndex, ValueChanged<int> onSelect) {
      return MaterialApp(
        theme: SyndicateTheme.darkTheme,
        home: Scaffold(
          body: CaseTimelineScrubberWidget(
            events: testEvents,
            selectedIndex: selectedIndex,
            onSelectEvent: onSelect,
          ),
        ),
      );
    }

    testWidgets('renders all events in the timeline', (WidgetTester tester) async {
      int selectedIndex = 0;
      await tester.pumpWidget(buildTestableWidget(selectedIndex, (idx) => selectedIndex = idx));

      // Verify all timestamps are present in the list
      expect(find.text('18:00'), findsNWidgets(2)); // One in list, one in detail card
      expect(find.text('19:30'), findsOneWidget);
      expect(find.text('19:35'), findsOneWidget);

      // Verify detail card shows first event
      expect(find.text('Initial Report'), findsOneWidget);
      expect(find.text('First call received.'), findsOneWidget);
    });

    testWidgets('tapping an event node calls onSelectEvent', (WidgetTester tester) async {
      int selectedIndex = 0;
      int tappedIndex = -1;
      
      await tester.pumpWidget(buildTestableWidget(selectedIndex, (idx) {
        tappedIndex = idx;
      }));

      // Tap the second event
      await tester.tap(find.text('19:30'));
      await tester.pumpAndSettle();

      expect(tappedIndex, equals(1));
    });

    testWidgets('visually flags contradiction entries', (WidgetTester tester) async {
      int selectedIndex = 2; // Select the contradiction event
      await tester.pumpWidget(buildTestableWidget(selectedIndex, (idx) => selectedIndex = idx));

      // Check if CONTRADICTION DETECTED text is present
      expect(find.text('CONTRADICTION DETECTED'), findsOneWidget);
      expect(find.text('Wiretap Intercept'), findsOneWidget);
      expect(find.text('Wiretap shows suspect was at the club.'), findsOneWidget);

      // Ensure that there is an Icon in the contradiction entry
      expect(find.byIcon(Icons.warning), findsOneWidget);
    });
  });
}
