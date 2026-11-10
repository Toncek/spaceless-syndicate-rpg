import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/cipher_wheel_widget.dart';

void main() {
  testWidgets('CipherWheelWidget rotates and triggers onDecoded', (
    WidgetTester tester,
  ) async {
    bool isDecoded = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 400,
              child: CipherWheelWidget(
                rawSlangPair: 'นาช้ำ',
                decodedPair: 'น้ำชา',
                onDecoded: (val) {
                  isDecoded = val;
                },
              ),
            ),
          ),
        ),
      ),
    );

    final center = tester.getCenter(find.byType(CipherWheelWidget));

    TestGesture gesture = await tester.startGesture(
      center + const Offset(100, 0),
    );
    await tester.pump();

    for (int i = 0; i <= 180; i += 5) {
      double rad = i * pi / 180;
      await gesture.moveTo(center + Offset(100 * cos(rad), 100 * sin(rad)));
      await tester.pump(
        const Duration(milliseconds: 10),
      ); // Provide some time delta
    }

    await gesture.up();
    await tester.pumpAndSettle();

    expect(isDecoded, isTrue);
  });
}
