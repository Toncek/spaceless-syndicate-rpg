import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/audio_line_scrubber_widget.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 400, // Fixed width for predictable touch coordinates
            child: child,
          ),
        ),
      ),
    );
  }

  testWidgets('AudioLineScrubberWidget renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        AudioLineScrubberWidget(
          duration: const Duration(seconds: 10),
          position: const Duration(seconds: 2),
          loopStart: const Duration(seconds: 1),
          loopEnd: const Duration(seconds: 5),
          onSeek: (_) {},
          onLoopRangeChanged: (start, end) {},
        ),
      ),
    );

    // Verify time text
    expect(find.text('00:01.00 / 00:05.00'), findsOneWidget);
    expect(find.text('00:02.00'), findsOneWidget);

    // Verify CustomPaint
    expect(
      find.descendant(
        of: find.byType(AudioLineScrubberWidget),
        matching: find.byType(CustomPaint),
      ),
      findsWidgets,
    );
  });

  testWidgets('AudioLineScrubberWidget seeks playhead on tap outside markers', (WidgetTester tester) async {
    Duration seekedPosition = Duration.zero;

    await tester.pumpWidget(
      buildTestableWidget(
        AudioLineScrubberWidget(
          duration: const Duration(seconds: 10),
          position: const Duration(seconds: 2),
          loopStart: const Duration(seconds: 1),
          loopEnd: const Duration(seconds: 5),
          onSeek: (position) => seekedPosition = position,
          onLoopRangeChanged: (start, end) {},
        ),
      ),
    );

    final scrubberFinder = find.descendant(
      of: find.byType(AudioLineScrubberWidget),
      matching: find.byType(CustomPaint),
    );

    // Tap at 80% width (8 seconds out of 10 seconds)
    // 400 pixels width -> 320 px
    final Offset tapOffset = tester.getTopLeft(scrubberFinder) + const Offset(320.0, 30.0);
    await tester.tapAt(tapOffset);
    await tester.pump();

    // 80% of 10 seconds = 8 seconds
    expect(seekedPosition.inMilliseconds, closeTo(8000, 100)); // allow small precision variance
  });

  testWidgets('AudioLineScrubberWidget drags loop end marker and clamps bounds', (WidgetTester tester) async {
    Duration newLoopEnd = Duration.zero;

    await tester.pumpWidget(
      buildTestableWidget(
        AudioLineScrubberWidget(
          duration: const Duration(seconds: 10),
          position: const Duration(seconds: 2),
          loopStart: const Duration(seconds: 1), // 10% -> 40px
          loopEnd: const Duration(seconds: 5),   // 50% -> 200px
          onSeek: (_) {},
          onLoopRangeChanged: (_, end) {
            newLoopEnd = end;
          },
        ),
      ),
    );

    final scrubberFinder = find.descendant(
      of: find.byType(AudioLineScrubberWidget),
      matching: find.byType(CustomPaint),
    );

    final topLeft = tester.getTopLeft(scrubberFinder);
    
    // Start drag at end marker (200px)
    final Offset startOffset = topLeft + const Offset(200.0, 30.0);
    final TestGesture gesture = await tester.startGesture(startOffset);

    // Move to right (e.g. 70% -> 280px -> 7 seconds)
    await gesture.moveTo(topLeft + const Offset(280.0, 30.0));
    await tester.pump();

    expect(newLoopEnd.inMilliseconds, closeTo(7000, 100));

    // Try moving before start marker (e.g. 5% -> 20px -> 0.5 seconds, should clamp to start marker at 1 sec)
    await gesture.moveTo(topLeft + const Offset(20.0, 30.0));
    await tester.pump();
    
    // Should be clamped to loopStart (1 second)
    expect(newLoopEnd.inMilliseconds, closeTo(1000, 100));

    await gesture.up();
  });
  
  testWidgets('AudioLineScrubberWidget drags loop start marker and clamps bounds', (WidgetTester tester) async {
    Duration newLoopStart = Duration.zero;

    await tester.pumpWidget(
      buildTestableWidget(
        AudioLineScrubberWidget(
          duration: const Duration(seconds: 10),
          position: const Duration(seconds: 2),
          loopStart: const Duration(seconds: 2), // 20% -> 80px
          loopEnd: const Duration(seconds: 5),   // 50% -> 200px
          onSeek: (_) {},
          onLoopRangeChanged: (start, _) {
            newLoopStart = start;
          },
        ),
      ),
    );

    final scrubberFinder = find.descendant(
      of: find.byType(AudioLineScrubberWidget),
      matching: find.byType(CustomPaint),
    );

    final topLeft = tester.getTopLeft(scrubberFinder);
    
    // Start drag at start marker (80px)
    final Offset startOffset = topLeft + const Offset(80.0, 30.0);
    final TestGesture gesture = await tester.startGesture(startOffset);

    // Move to left (e.g. 10% -> 40px -> 1 second)
    await gesture.moveTo(topLeft + const Offset(40.0, 30.0));
    await tester.pump();

    expect(newLoopStart.inMilliseconds, closeTo(1000, 100));

    // Try moving past end marker (e.g. 60% -> 240px -> 6 seconds, should clamp to end marker at 5 sec)
    await gesture.moveTo(topLeft + const Offset(240.0, 30.0));
    await tester.pump();
    
    // Should be clamped to loopEnd (5 seconds)
    expect(newLoopStart.inMilliseconds, closeTo(5000, 100));

    await gesture.up();
  });
}
