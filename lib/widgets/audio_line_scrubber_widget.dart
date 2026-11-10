


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../ui/theme/syndicate_theme.dart';

enum _DragTarget { none, playhead, loopStart, loopEnd }

class AudioLineScrubberWidget extends StatefulWidget {
  final Duration duration;
  final Duration position;
  final Duration loopStart;
  final Duration loopEnd;
  final ValueChanged<Duration> onSeek;
  final void Function(Duration start, Duration end) onLoopRangeChanged;

  const AudioLineScrubberWidget({
    super.key,
    required this.duration,
    required this.position,
    required this.loopStart,
    required this.loopEnd,
    required this.onSeek,
    required this.onLoopRangeChanged,
  });

  @override
  State<AudioLineScrubberWidget> createState() =>
      _AudioLineScrubberWidgetState();
}

class _AudioLineScrubberWidgetState extends State<AudioLineScrubberWidget> {
  _DragTarget _currentDrag = _DragTarget.none;
  final double _markerTouchRadius = 24.0;
  
  // Track continuous dragging values to avoid jumpy UI before sending to parent
  Duration? _dragLoopStart;
  Duration? _dragLoopEnd;

  Duration get _effectiveLoopStart => _dragLoopStart ?? widget.loopStart;
  Duration get _effectiveLoopEnd => _dragLoopEnd ?? widget.loopEnd;

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    final ms = (d.inMilliseconds.remainder(1000) ~/ 10)
        .toString()
        .padLeft(2, '0');
    return '$minutes:$seconds.$ms';
  }

  void _handlePanDown(DragDownDetails details, BoxConstraints constraints) {
    if (widget.duration.inMilliseconds == 0) return;

    final width = constraints.maxWidth;
    final dx = details.localPosition.dx;
    final ratio = (dx / width).clamp(0.0, 1.0);
    final touchDuration =
        Duration(milliseconds: (ratio * widget.duration.inMilliseconds).toInt());

    final posMs = widget.position.inMilliseconds;
    final startMs = _effectiveLoopStart.inMilliseconds;
    final endMs = _effectiveLoopEnd.inMilliseconds;
    final totalMs = widget.duration.inMilliseconds;
    
    // Pixel positions
    final posPx = (posMs / totalMs) * width;
    final startPx = (startMs / totalMs) * width;
    final endPx = (endMs / totalMs) * width;

    // Check hit targets in priority
    if ((dx - startPx).abs() <= _markerTouchRadius) {
      _currentDrag = _DragTarget.loopStart;
      _dragLoopStart = widget.loopStart;
      _dragLoopEnd = widget.loopEnd;
    } else if ((dx - endPx).abs() <= _markerTouchRadius) {
      _currentDrag = _DragTarget.loopEnd;
      _dragLoopStart = widget.loopStart;
      _dragLoopEnd = widget.loopEnd;
    } else if ((dx - posPx).abs() <= _markerTouchRadius) {
      _currentDrag = _DragTarget.playhead;
    } else {
      _currentDrag = _DragTarget.playhead;
      widget.onSeek(touchDuration);
    }
  }

  void _handlePanUpdate(DragUpdateDetails details, BoxConstraints constraints) {
    if (_currentDrag == _DragTarget.none || widget.duration.inMilliseconds == 0) {
      return;
    }

    final width = constraints.maxWidth;
    final dx = details.localPosition.dx;
    final ratio = (dx / width).clamp(0.0, 1.0);
    final ms = (ratio * widget.duration.inMilliseconds).toInt();
    final newDuration = Duration(milliseconds: ms);

    if (_currentDrag == _DragTarget.playhead) {
      widget.onSeek(newDuration);
    } else if (_currentDrag == _DragTarget.loopStart) {
      final endMs = _effectiveLoopEnd.inMilliseconds;
      final clampedMs = ms.clamp(0, endMs);
      setState(() {
         _dragLoopStart = Duration(milliseconds: clampedMs);
      });
      widget.onLoopRangeChanged(_dragLoopStart!, _effectiveLoopEnd);
    } else if (_currentDrag == _DragTarget.loopEnd) {
      final startMs = _effectiveLoopStart.inMilliseconds;
      final clampedMs = ms.clamp(startMs, widget.duration.inMilliseconds);
      setState(() {
         _dragLoopEnd = Duration(milliseconds: clampedMs);
      });
      widget.onLoopRangeChanged(_effectiveLoopStart, _dragLoopEnd!);
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    _currentDrag = _DragTarget.none;
    setState(() {
      _dragLoopStart = null;
      _dragLoopEnd = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_formatDuration(_effectiveLoopStart)} / ${_formatDuration(_effectiveLoopEnd)}',
              style: GoogleFonts.orbitron(
                color: SyndicateColors.neonAmber,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              _formatDuration(widget.position),
              style: GoogleFonts.orbitron(
                color: SyndicateColors.neonCyan,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanDown: (details) => _handlePanDown(details, constraints),
              onPanUpdate: (details) => _handlePanUpdate(details, constraints),
              onPanEnd: _handlePanEnd,
              onPanCancel: () => _handlePanEnd(DragEndDetails()),
              child: CustomPaint(
                size: Size(constraints.maxWidth, 60),
                painter: _ScrubberPainter(
                  duration: widget.duration,
                  position: widget.position,
                  loopStart: _effectiveLoopStart,
                  loopEnd: _effectiveLoopEnd,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ScrubberPainter extends CustomPainter {
  final Duration duration;
  final Duration position;
  final Duration loopStart;
  final Duration loopEnd;

  _ScrubberPainter({
    required this.duration,
    required this.position,
    required this.loopStart,
    required this.loopEnd,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double totalMs = duration.inMilliseconds.toDouble();
    if (totalMs <= 0) return;

    final double width = size.width;
    final double height = size.height;
    final double centerY = height / 2;

    // Draw base line
    final Paint baseLinePaint = Paint()
      ..color = SyndicateColors.surfaceBorder
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, centerY), Offset(width, centerY), baseLinePaint);

    // Draw loop region
    final double startX = (loopStart.inMilliseconds / totalMs) * width;
    final double endX = (loopEnd.inMilliseconds / totalMs) * width;
    
    final Paint loopRegionPaint = Paint()
      ..color = SyndicateColors.neonAmber.withAlpha((255 * 0.2).toInt())
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTRB(startX, centerY - 15, endX, centerY + 15),
      loopRegionPaint,
    );

    // Draw loop markers
    final Paint markerPaint = Paint()
      ..color = SyndicateColors.neonAmber
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    // Start Marker
    canvas.drawLine(Offset(startX, centerY - 20), Offset(startX, centerY + 20), markerPaint);
    canvas.drawPath(
      Path()
        ..moveTo(startX, centerY - 20)
        ..lineTo(startX + 6, centerY - 20)
        ..lineTo(startX + 6, centerY - 14)
        ..moveTo(startX, centerY + 20)
        ..lineTo(startX + 6, centerY + 20)
        ..lineTo(startX + 6, centerY + 14),
      markerPaint,
    );
    
    // End Marker
    canvas.drawLine(Offset(endX, centerY - 20), Offset(endX, centerY + 20), markerPaint);
    canvas.drawPath(
      Path()
        ..moveTo(endX, centerY - 20)
        ..lineTo(endX - 6, centerY - 20)
        ..lineTo(endX - 6, centerY - 14)
        ..moveTo(endX, centerY + 20)
        ..lineTo(endX - 6, centerY + 20)
        ..lineTo(endX - 6, centerY + 14),
      markerPaint,
    );

    // Draw current position line (Playhead)
    final double posX = (position.inMilliseconds / totalMs) * width;
    final Paint playheadPaint = Paint()
      ..color = SyndicateColors.neonCyan
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(Offset(posX, centerY - 25), Offset(posX, centerY + 25), playheadPaint);
    
    // Playhead head
    final Paint playheadHeadPaint = Paint()
      ..color = SyndicateColors.neonCyan
      ..style = PaintingStyle.fill;
    
    canvas.drawPath(
      Path()
        ..moveTo(posX, centerY - 25)
        ..lineTo(posX - 6, centerY - 31)
        ..lineTo(posX + 6, centerY - 31)
        ..close(),
      playheadHeadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScrubberPainter oldDelegate) {
    return duration != oldDelegate.duration ||
        position != oldDelegate.position ||
        loopStart != oldDelegate.loopStart ||
        loopEnd != oldDelegate.loopEnd;
  }
}
