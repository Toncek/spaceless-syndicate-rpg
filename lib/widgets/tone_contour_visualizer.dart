import 'package:flutter/material.dart';

class ToneContourVisualizer extends StatefulWidget {
  final String targetTone;
  final String currentTone;

  const ToneContourVisualizer({
    super.key,
    required this.targetTone,
    required this.currentTone,
  });

  @override
  State<ToneContourVisualizer> createState() => _ToneContourVisualizerState();
}

class _ToneContourVisualizerState extends State<ToneContourVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(double.infinity, 200),
          painter: ToneContourPainter(
            targetTone: widget.targetTone,
            currentTone: widget.currentTone,
            animationValue: _animation.value,
          ),
        );
      },
    );
  }
}

class ToneContourPainter extends CustomPainter {
  final String targetTone;
  final String currentTone;
  final double animationValue;

  ToneContourPainter({
    required this.targetTone,
    required this.currentTone,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    double mapHzToY(double hz) {
      const minHz = 100.0;
      const maxHz = 350.0;
      final normalized = (hz - minHz) / (maxHz - minHz);
      return height - (normalized * height);
    }

    double mapTimeToX(double t) {
      return t * width;
    }

    Path getPathForTone(String tone) {
      final path = Path();
      switch (tone.toLowerCase()) {
        case 'mid':
          path.moveTo(mapTimeToX(0.0), mapHzToY(250));
          path.lineTo(mapTimeToX(1.0), mapHzToY(250));
          break;
        case 'low':
          path.moveTo(mapTimeToX(0.0), mapHzToY(190));
          path.lineTo(mapTimeToX(0.5), mapHzToY(180));
          path.lineTo(mapTimeToX(1.0), mapHzToY(175));
          break;
        case 'falling':
          path.moveTo(mapTimeToX(0.0), mapHzToY(260));
          path.quadraticBezierTo(
              mapTimeToX(0.3), mapHzToY(320), mapTimeToX(0.4), mapHzToY(320));
          path.quadraticBezierTo(
              mapTimeToX(0.7), mapHzToY(150), mapTimeToX(1.0), mapHzToY(150));
          break;
        case 'high':
          path.moveTo(mapTimeToX(0.0), mapHzToY(280));
          path.lineTo(mapTimeToX(0.7), mapHzToY(300));
          path.lineTo(mapTimeToX(1.0), mapHzToY(310));
          break;
        case 'rising':
          path.moveTo(mapTimeToX(0.0), mapHzToY(200));
          path.quadraticBezierTo(
              mapTimeToX(0.3), mapHzToY(160), mapTimeToX(0.5), mapHzToY(160));
          path.quadraticBezierTo(
              mapTimeToX(0.8), mapHzToY(310), mapTimeToX(1.0), mapHzToY(310));
          break;
        default:
          path.moveTo(mapTimeToX(0.0), mapHzToY(250));
          path.lineTo(mapTimeToX(1.0), mapHzToY(250));
      }
      return path;
    }

    final targetPath = getPathForTone(targetTone);

    // Draw error band around target path
    final bandPaint = Paint()
      ..color = Colors.blue.withAlpha((255 * 0.2 * animationValue).toInt())
      ..strokeWidth = 20.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(targetPath, bandPaint);

    // Draw target path
    final targetPaint = Paint()
      ..color = Colors.blue.withAlpha((255 * 0.5).toInt())
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(targetPath, targetPaint);

    // Draw current path
    final currentPath = getPathForTone(currentTone);
    final isMatch = targetTone.toLowerCase() == currentTone.toLowerCase();
    final currentPaint = Paint()
      ..color = isMatch ? Colors.green : Colors.red
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(currentPath, currentPaint);
  }

  @override
  bool shouldRepaint(covariant ToneContourPainter oldDelegate) {
    return oldDelegate.targetTone != targetTone ||
        oldDelegate.currentTone != currentTone ||
        oldDelegate.animationValue != animationValue;
  }
}
