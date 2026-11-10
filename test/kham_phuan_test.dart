import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spaceless_syndicate_rpg/widgets/kham_phuan_oscilloscope_widget.dart';

void main() {
  testWidgets('Kham Phuan Oscilloscope decomposes syllables and swaps mantles', (WidgetTester tester) async {
    bool solved = false;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: KhamPhuanOscilloscopeWidget(
              rawSlangPair: 'ไปไหน', 
              decodedPair: 'ใบไหน', 
              onSolved: (val) {
                solved = val;
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('ไปไหน'), findsNothing);
    expect(find.text('CURRENT FREQUENCY: ไปไหน'), findsOneWidget);

    final swapButton = find.byKey(const ValueKey('swap_mantles_button'));
    expect(swapButton, findsOneWidget);

    await tester.tap(swapButton);
    await tester.pumpAndSettle();

    expect(solved, true);
    
    expect(find.text('CURRENT FREQUENCY: ใบไหน'), findsOneWidget);
  });
}
