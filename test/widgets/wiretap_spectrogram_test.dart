import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/widgets/wiretap_spectrogram_widget.dart';

void main() {
  Widget createWidgetUnderTest({
    double targetMinHz = 3000,
    double targetMaxHz = 7000,
    Function(double, double)? onFrequenciesFiltered,
    VoidCallback? onSuccess,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: WiretapSpectrogramWidget(
          targetMinHz: targetMinHz,
          targetMaxHz: targetMaxHz,
          onFrequenciesFiltered: onFrequenciesFiltered ?? (min, max) {},
          onSuccess: onSuccess ?? () {},
        ),
      ),
    );
  }

  testWidgets('renders WiretapSpectrogramWidget with initial values', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    // Verify initial values in text
    expect(find.text('Low: 0 Hz | High: 20000 Hz'), findsOneWidget);
    
    // Verify RangeSlider is rendered
    expect(find.byType(RangeSlider), findsOneWidget);

    // Verify CustomPaint for Spectrogram is rendered
    expect(
        find.descendant(
          of: find.byType(WiretapSpectrogramWidget),
          matching: find.byType(CustomPaint),
        ),
        findsWidgets);
  });

  testWidgets('sliding RangeSlider calls onFrequenciesFiltered', (WidgetTester tester) async {
    double filteredMin = 0;
    double filteredMax = 0;

    await tester.pumpWidget(createWidgetUnderTest(
      onFrequenciesFiltered: (min, max) {
        filteredMin = min;
        filteredMax = max;
      },
    ));

    final sliderFinder = find.byType(RangeSlider);
    final RangeSlider slider = tester.widget<RangeSlider>(sliderFinder);

    // Initial state check
    expect(filteredMin, 0);
    expect(filteredMax, 0);

    // Simulate slider onChanged since dragging in test can be flaky due to layout
    slider.onChanged!(const RangeValues(1000, 20000));
    await tester.pump();

    expect(filteredMin, 1000);
    expect(filteredMax, 20000);
  });
  
  testWidgets('direct call onChanged works for matching target', (WidgetTester tester) async {
      bool successTriggered = false;

      await tester.pumpWidget(createWidgetUnderTest(
        targetMinHz: 5000,
        targetMaxHz: 15000,
        onSuccess: () {
          successTriggered = true;
        },
      ));

      final sliderFinder = find.byType(RangeSlider);
      final RangeSlider slider = tester.widget<RangeSlider>(sliderFinder);
      
      // Simulate slider onChanged
      slider.onChanged!(const RangeValues(5000, 15000));
      await tester.pump();
      
      expect(successTriggered, true);
  });
}
