import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/tone_contour_visualizer.dart';

void main() {
  group('ToneContourVisualizer', () {
    testWidgets('Renders properly for all 5 tones', (WidgetTester tester) async {
      final tones = ['mid', 'low', 'falling', 'high', 'rising'];

      for (final tone in tones) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ToneContourVisualizer(
                targetTone: tone,
                currentTone: tone,
              ),
            ),
          ),
        );

        expect(find.byType(ToneContourVisualizer), findsOneWidget);
        expect(find.descendant(of: find.byType(ToneContourVisualizer), matching: find.byType(CustomPaint)), findsOneWidget);
      }
    });

    test('ToneContourPainter shouldRepaint logic', () {
      final painter1 = ToneContourPainter(
        targetTone: 'mid',
        currentTone: 'mid',
        animationValue: 1.0,
      );

      final painter2 = ToneContourPainter(
        targetTone: 'mid',
        currentTone: 'low',
        animationValue: 1.0,
      );

      final painter3 = ToneContourPainter(
        targetTone: 'mid',
        currentTone: 'mid',
        animationValue: 1.1,
      );

      final painter4 = ToneContourPainter(
        targetTone: 'high',
        currentTone: 'mid',
        animationValue: 1.0,
      );
      
      final painter1Same = ToneContourPainter(
        targetTone: 'mid',
        currentTone: 'mid',
        animationValue: 1.0,
      );

      expect(painter1.shouldRepaint(painter2), isTrue);
      expect(painter1.shouldRepaint(painter3), isTrue);
      expect(painter1.shouldRepaint(painter4), isTrue);
      expect(painter1.shouldRepaint(painter1Same), isFalse);
    });
  });
}
