import 'dart:math';
import 'package:flutter/material.dart';

class CipherWheelWidget extends StatefulWidget {
  final String rawSlangPair;
  final String decodedPair;
  final ValueChanged<bool>? onDecoded;

  const CipherWheelWidget({
    super.key,
    required this.rawSlangPair,
    required this.decodedPair,
    this.onDecoded,
  });

  @override
  State<CipherWheelWidget> createState() => _CipherWheelWidgetState();
}

class _CipherWheelWidgetState extends State<CipherWheelWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _angle = 0;
  bool _isDecoded = false;
  double _lastDragAngle = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      lowerBound: double.negativeInfinity,
      upperBound: double.infinity,
      duration: const Duration(milliseconds: 300),
    );
    _controller.addListener(() {
      setState(() {
        _angle = _controller.value;
      });
      _checkDecoded();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static bool _isPrefixVowel(int code) {
    return code >= 0x0E40 && code <= 0x0E44;
  }

  static (String, String) _extractCoreAndMantle(String syllable) {
    if (syllable.isEmpty) return ('', '');
    for (int i = 0; i < syllable.length; i++) {
      final code = syllable.codeUnitAt(i);
      if (code >= 0x0E01 && code <= 0x0E2E) {
        final core = syllable[i];
        final mantle = syllable.substring(0, i) + syllable.substring(i + 1);
        return (core, mantle);
      }
    }
    return (syllable[0], syllable.length > 1 ? syllable.substring(1) : '');
  }

  (String, String, String, String) _getDecomposedSyllables() {
    final raw = widget.rawSlangPair.trim();
    if (raw.isEmpty) return ('', '', '', '');

    final parts = raw
        .split(RegExp(r'[\s\-]+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      final s1 = _extractCoreAndMantle(parts[0]);
      final s2 = _extractCoreAndMantle(parts[1]);
      return (s1.$1, s1.$2, s2.$1, s2.$2);
    }

    final consonants = <int>[];
    for (int i = 0; i < raw.length; i++) {
      final code = raw.codeUnitAt(i);
      if (code >= 0x0E01 && code <= 0x0E2E) {
        consonants.add(i);
      }
    }

    if (consonants.length >= 2) {
      int splitIdx = consonants[1];
      if (splitIdx > 0 && _isPrefixVowel(raw.codeUnitAt(splitIdx - 1))) {
        splitIdx--;
      }
      final syl1 = raw.substring(0, splitIdx);
      final syl2 = raw.substring(splitIdx);
      final s1 = _extractCoreAndMantle(syl1);
      final s2 = _extractCoreAndMantle(syl2);
      return (s1.$1, s1.$2, s2.$1, s2.$2);
    }

    final c1 = raw.isNotEmpty ? raw[0] : '';
    final m1 = raw.length > 1 ? raw[1] : '';
    final c2 = raw.length > 2 ? raw[2] : '';
    final m2 = raw.length > 3 ? raw.substring(3) : '';
    return (c1, m1, c2, m2);
  }

  double _getAngleFromPosition(Offset localPosition, double size) {
    final center = Offset(size / 2, size / 2);
    final delta = localPosition - center;
    return atan2(delta.dy, delta.dx);
  }

  void _onPanStart(DragStartDetails details, double size) {
    _controller.stop();
    _lastDragAngle = _getAngleFromPosition(details.localPosition, size);
  }

  void _onPanUpdate(DragUpdateDetails details, double size) {
    final currentAngle = _getAngleFromPosition(details.localPosition, size);

    var angleDelta = currentAngle - _lastDragAngle;
    if (angleDelta > pi) {
      angleDelta -= 2 * pi;
    } else if (angleDelta < -pi) {
      angleDelta += 2 * pi;
    }

    setState(() {
      _angle += angleDelta;
    });
    _lastDragAngle = currentAngle;
    _checkDecoded();
  }

  void _onPanEnd(DragEndDetails details) {
    final double sectorSize = pi;
    double targetAngle = (_angle / sectorSize).round() * sectorSize;

    _controller.value = _angle;
    _controller.animateTo(targetAngle, curve: Curves.easeOutCubic);
  }

  void _checkDecoded() {
    double normalized = _angle % (2 * pi);
    if (normalized < 0) {
      normalized += 2 * pi;
    }

    bool isNowDecoded = (normalized > (pi - 0.2) && normalized < (pi + 0.2));

    if (isNowDecoded != _isDecoded) {
      _isDecoded = isNowDecoded;
      widget.onDecoded?.call(_isDecoded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (core1, mantle1, core2, mantle2) = _getDecomposedSyllables();

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth.isInfinite
            ? 400
            : constraints.maxWidth;
        final double maxHeight = constraints.maxHeight.isInfinite
            ? 400
            : constraints.maxHeight;

        final double size = min(maxWidth, maxHeight) * 0.8;
        final double outerSize = size.clamp(200.0, 400.0);
        final double innerSize = outerSize * 0.65;

        return Center(
          child: GestureDetector(
            onPanStart: (details) => _onPanStart(details, outerSize),
            onPanUpdate: (details) => _onPanUpdate(details, outerSize),
            onPanEnd: _onPanEnd,
            child: Container(
              width: outerSize,
              height: outerSize,
              color: Colors.transparent, // Ensures gesture hits
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer Wheel (Cores)
                  Container(
                    width: outerSize,
                    height: outerSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade700, width: 4),
                      color: Colors.grey.shade900,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: 10,
                          child: Text(
                            core1,
                            style: const TextStyle(
                              fontSize: 32,
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 10,
                          child: Text(
                            core2,
                            style: const TextStyle(
                              fontSize: 32,
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Inner Wheel (Mantles)
                  Transform.rotate(
                    angle: _angle,
                    child: Container(
                      width: innerSize,
                      height: innerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _isDecoded ? Colors.green : Colors.orange,
                          width: 4,
                        ),
                        color: Colors.grey.shade800,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            top: 10,
                            child: Transform.rotate(
                              angle: -_angle,
                              child: Text(
                                mantle1,
                                style: TextStyle(
                                  fontSize: 28,
                                  color: _isDecoded
                                      ? Colors.green
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            child: Transform.rotate(
                              angle: -_angle,
                              child: Text(
                                mantle2,
                                style: TextStyle(
                                  fontSize: 28,
                                  color: _isDecoded
                                      ? Colors.green
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
