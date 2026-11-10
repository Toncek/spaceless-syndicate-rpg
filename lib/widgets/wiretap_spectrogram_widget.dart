import 'dart:math';

import 'package:flutter/material.dart';
import '../ui/theme/syndicate_theme.dart';

class WiretapSpectrogramWidget extends StatefulWidget {
  final double targetMinHz;
  final double targetMaxHz;
  final void Function(double minHz, double maxHz) onFrequenciesFiltered;
  final VoidCallback onSuccess;

  const WiretapSpectrogramWidget({
    super.key,
    required this.targetMinHz,
    required this.targetMaxHz,
    required this.onFrequenciesFiltered,
    required this.onSuccess,
  });

  @override
  State<WiretapSpectrogramWidget> createState() => _WiretapSpectrogramWidgetState();
}

class _WiretapSpectrogramWidgetState extends State<WiretapSpectrogramWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  double _lowCutoff = 0;
  double _highCutoff = 20000;
  bool _successTriggered = false;

  final double _minHz = 0;
  final double _maxHz = 20000;
  final double _tolerance = 500;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onRangeChanged(RangeValues values) {
    setState(() {
      _lowCutoff = values.start;
      _highCutoff = values.end;
    });

    widget.onFrequenciesFiltered(_lowCutoff, _highCutoff);

    if (!_successTriggered) {
      bool minMatch = (_lowCutoff - widget.targetMinHz).abs() <= _tolerance;
      bool maxMatch = (_highCutoff - widget.targetMaxHz).abs() <= _tolerance;

      if (minMatch && maxMatch) {
        _successTriggered = true;
        widget.onSuccess();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 150,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return CustomPaint(
                painter: SpectrogramPainter(
                  animationValue: _animationController.value,
                  lowCutoff: _lowCutoff,
                  highCutoff: _highCutoff,
                  minHz: _minHz,
                  maxHz: _maxHz,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        RangeSlider(
          values: RangeValues(_lowCutoff, _highCutoff),
          min: _minHz,
          max: _maxHz,
          onChanged: _onRangeChanged,
          activeColor: SyndicateColors.neonCyan,
          inactiveColor: SyndicateColors.surfaceBorder,
        ),
        Text(
          'Low: ${_lowCutoff.toStringAsFixed(0)} Hz | High: ${_highCutoff.toStringAsFixed(0)} Hz',
          style: SyndicateTheme.thaiStyle(
            fontSize: 14,
            color: SyndicateColors.textPrimary,
          ),
        )
      ],
    );
  }
}

class SpectrogramPainter extends CustomPainter {
  final double animationValue;
  final double lowCutoff;
  final double highCutoff;
  final double minHz;
  final double maxHz;

  SpectrogramPainter({
    required this.animationValue,
    required this.lowCutoff,
    required this.highCutoff,
    required this.minHz,
    required this.maxHz,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final int barCount = 50;
    final double barWidth = size.width / barCount;

    final Paint activePaint = Paint()
      ..color = SyndicateColors.neonCyan
      ..style = PaintingStyle.fill;

    final Paint inactivePaint = Paint()
      ..color = SyndicateColors.surfaceBorder
      ..style = PaintingStyle.fill;

    for (int i = 0; i < barCount; i++) {
      // Calculate the frequency represented by this bar
      final double hzRange = maxHz - minHz;
      final double hzPerBar = hzRange / barCount;
      final double barHz = minHz + (i * hzPerBar);

      // Determine if the bar is within the cutoff range
      final bool isActive = barHz >= lowCutoff && barHz <= highCutoff;

      // Calculate bar height with some pseudo-randomness based on animation
      final double phase = (i / barCount) * 2 * pi;
      final double wave1 = sin(phase + animationValue * 2 * pi);
      final double wave2 = cos(phase * 3 - animationValue * 4 * pi);
      final double normalizedHeight = (wave1 + wave2 + 2) / 4; // 0 to 1

      // add static noise for inactive bars
      double noise = 0;
      if (!isActive) {
        noise = (sin(i * 10.0 + animationValue * 100.0) + 1) * 0.1;
      }
      
      final double finalHeight = size.height * (normalizedHeight * 0.8 + 0.2 + noise).clamp(0.0, 1.0);

      final double left = i * barWidth;
      final double top = size.height - finalHeight;
      final double right = left + barWidth - 2; // -2 for spacing
      final double bottom = size.height;

      final Rect rect = Rect.fromLTRB(left, top, right, bottom);

      canvas.drawRect(rect, isActive ? activePaint : inactivePaint);
    }
  }

  @override
  bool shouldRepaint(covariant SpectrogramPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.lowCutoff != lowCutoff ||
        oldDelegate.highCutoff != highCutoff;
  }
}
