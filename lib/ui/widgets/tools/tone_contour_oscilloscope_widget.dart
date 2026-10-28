import 'package:flutter/material.dart';
import '../../theme/syndicate_theme.dart';

class ToneContourOscilloscopeWidget extends StatefulWidget {
  final String targetSyllable;
  final String targetTone;
  final ValueChanged<bool>? onSolved;

  const ToneContourOscilloscopeWidget({
    super.key,
    required this.targetSyllable,
    required this.targetTone,
    this.onSolved,
  });

  @override
  State<ToneContourOscilloscopeWidget> createState() => _ToneContourOscilloscopeWidgetState();
}

class _ToneContourOscilloscopeWidgetState extends State<ToneContourOscilloscopeWidget> {
  String? _selectedTone;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: SyndicateColors.background,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            widget.targetSyllable,
            style: SyndicateTheme.thaiStyle(fontSize: 28),
          ),
          const SizedBox(height: 24.0),
          // Oscilloscope Canvas
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: SyndicateColors.surface,
                border: Border.all(color: SyndicateColors.surfaceBorder),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: CustomPaint(
                  painter: _ToneContourPainter(
                    tone: _selectedTone,
                    color: _selectedTone == widget.targetTone
                        ? SyndicateColors.successEmerald
                        : SyndicateColors.neonCyan,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24.0),
          // Status Message
          if (_selectedTone == widget.targetTone)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                'FREQUENCY CONTOUR LOCKED',
                style: TextStyle(
                  color: SyndicateColors.successEmerald,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          // Tone Selection Chips
          Wrap(
            spacing: 8.0,
            children: ['Mid', 'Low', 'Falling', 'High', 'Rising'].map((tone) {
              return ChoiceChip(
                label: Text(tone),
                selected: _selectedTone == tone,
                selectedColor: (_selectedTone == tone && tone == widget.targetTone)
                    ? SyndicateColors.successEmerald.withAlpha((255 * 0.2).toInt())
                    : null,
                onSelected: (selected) {
                  setState(() {
                    _selectedTone = selected ? tone : null;
                    if (_selectedTone == widget.targetTone) {
                      widget.onSolved?.call(true);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ToneContourPainter extends CustomPainter {
  final String? tone;
  final Color color;

  _ToneContourPainter({required this.tone, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // Draw a subtle grid always
    final gridPaint = Paint()
      ..color = SyndicateColors.surfaceBorder.withAlpha((255 * 0.5).toInt())
      ..strokeWidth = 1.0;
      
    for (int i = 1; i < 5; i++) {
        final y = height * (i / 5.0);
        canvas.drawLine(Offset(0, y), Offset(width, y), gridPaint);
    }
    for (int i = 1; i < 5; i++) {
        final x = width * (i / 5.0);
        canvas.drawLine(Offset(x, 0), Offset(x, height), gridPaint);
    }

    if (tone == null) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    // Helper to map frequency (Hz) to Y-coordinate
    // We assume a frequency range of 100 Hz to 350 Hz for mapping
    double mapHzToY(double hz) {
      const minHz = 100.0;
      const maxHz = 350.0;
      final normalized = (hz - minHz) / (maxHz - minHz);
      // Invert Y because Y grows downwards in Canvas
      return height - (normalized * height);
    }

    // Normalized time x [0.0, 1.0] -> width
    double mapTimeToX(double t) {
      return t * width;
    }

    switch (tone) {
      case 'Mid': // Flat, mid-level ~250 Hz
        path.moveTo(mapTimeToX(0.0), mapHzToY(250));
        path.lineTo(mapTimeToX(1.0), mapHzToY(250));
        break;
      case 'Low': // Low level or slightly dipping ~180 Hz
        path.moveTo(mapTimeToX(0.0), mapHzToY(190));
        path.lineTo(mapTimeToX(0.5), mapHzToY(180));
        path.lineTo(mapTimeToX(1.0), mapHzToY(175));
        break;
      case 'Falling': // Rises to high peak (~320 Hz) then sharply drops (~150 Hz)
        path.moveTo(mapTimeToX(0.0), mapHzToY(260));
        path.quadraticBezierTo(
            mapTimeToX(0.3), mapHzToY(320), mapTimeToX(0.4), mapHzToY(320));
        path.quadraticBezierTo(
            mapTimeToX(0.7), mapHzToY(150), mapTimeToX(1.0), mapHzToY(150));
        break;
      case 'High': // High level with slight rise (~300 Hz)
        path.moveTo(mapTimeToX(0.0), mapHzToY(280));
        path.lineTo(mapTimeToX(0.7), mapHzToY(300));
        path.lineTo(mapTimeToX(1.0), mapHzToY(310));
        break;
      case 'Rising': // Dips low (~160 Hz) then sweeps sharply upward (~310 Hz)
        path.moveTo(mapTimeToX(0.0), mapHzToY(200));
        path.quadraticBezierTo(
            mapTimeToX(0.3), mapHzToY(160), mapTimeToX(0.5), mapHzToY(160));
        path.quadraticBezierTo(
            mapTimeToX(0.8), mapHzToY(310), mapTimeToX(1.0), mapHzToY(310));
        break;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ToneContourPainter oldDelegate) {
    return oldDelegate.tone != tone || oldDelegate.color != color;
  }
}
