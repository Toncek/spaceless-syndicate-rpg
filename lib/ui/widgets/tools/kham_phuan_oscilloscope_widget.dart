import 'package:flutter/material.dart';
import '../../theme/syndicate_theme.dart';

class KhamPhuanOscilloscopeWidget extends StatefulWidget {
  final String rawSlangPair;
  final String decodedPair;
  final String? explanationEn;
  final ValueChanged<bool>? onSolved;

  const KhamPhuanOscilloscopeWidget({
    super.key,
    required this.rawSlangPair,
    required this.decodedPair,
    this.explanationEn,
    this.onSolved,
  });

  @override
  State<KhamPhuanOscilloscopeWidget> createState() => _KhamPhuanOscilloscopeWidgetState();
}

class _KhamPhuanOscilloscopeWidgetState extends State<KhamPhuanOscilloscopeWidget> {
  bool _isSwapped = false;

  void _toggleSwap() {
    setState(() {
      _isSwapped = !_isSwapped;
      if (_isSwapped) {
        widget.onSolved?.call(true);
      }
    });
  }

  // Parses 2 syllables from "นาช้ำ"
  // Core 1: น, Mantle 1: า
  // Core 2: ช, Mantle 2: ้ำ
  String get _core1 => widget.rawSlangPair.isNotEmpty ? widget.rawSlangPair[0] : '';
  String get _mantle1 => widget.rawSlangPair.length > 1 ? widget.rawSlangPair[1] : '';
  String get _core2 => widget.rawSlangPair.length > 2 ? widget.rawSlangPair[2] : '';
  String get _mantle2 => widget.rawSlangPair.length > 3 ? widget.rawSlangPair.substring(3) : '';

  @override
  Widget build(BuildContext context) {
    final activeMantle1 = _isSwapped ? _mantle2 : _mantle1;
    final activeMantle2 = _isSwapped ? _mantle1 : _mantle2;
    final currentText = _isSwapped ? widget.decodedPair : widget.rawSlangPair;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SyndicateColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isSwapped ? SyndicateColors.successEmerald : SyndicateColors.neonCyan,
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'KHAM PHUAN OSCILLOSCOPE',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: SyndicateColors.neonCyan,
                      letterSpacing: 1.2,
                    ),
              ),
              if (_isSwapped)
                const Chip(
                  avatar: Icon(Icons.radio, color: SyndicateColors.successEmerald, size: 18),
                  label: Text('SLANG DECODED', style: TextStyle(color: SyndicateColors.successEmerald, fontWeight: FontWeight.bold)),
                  backgroundColor: Color(0xFF064E3B),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Phonetic Analyst Tool: Swap floating vowel mantles between anchored consonant cores to invert Thai rhyming spoonerisms.',
            style: TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),

          // Oscilloscope Waveform Display Box
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: SyndicateColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SyndicateColors.surfaceBorder),
            ),
            child: Column(
              children: [
                // Oscilloscope Frequency Visual Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    16,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 4,
                      height: (index % 4 == 0 ? 28 : (index % 2 == 0 ? 18 : 10)).toDouble(),
                      color: _isSwapped
                          ? SyndicateColors.successEmerald.withValues(alpha: 0.8)
                          : SyndicateColors.neonCyan.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Syllable 1 & Syllable 2 Core / Mantle Blocks
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Syllable 1
                    _buildSyllableUnit(
                      unitIndex: 1,
                      core: _core1,
                      mantle: activeMantle1,
                      isSwapped: _isSwapped,
                    ),
                    const SizedBox(width: 24),
                    // Swap Icon Button
                    IconButton(
                      key: const ValueKey('swap_mantles_button'),
                      icon: Icon(
                        Icons.swap_horiz_rounded,
                        color: _isSwapped ? SyndicateColors.successEmerald : SyndicateColors.neonAmber,
                        size: 36,
                      ),
                      onPressed: _toggleSwap,
                      tooltip: 'Swap Vowel Mantles',
                    ),
                    const SizedBox(width: 24),
                    // Syllable 2
                    _buildSyllableUnit(
                      unitIndex: 2,
                      core: _core2,
                      mantle: activeMantle2,
                      isSwapped: _isSwapped,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'CURRENT FREQUENCY: $currentText',
                  style: TextStyle(
                    color: _isSwapped ? SyndicateColors.successEmerald : SyndicateColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          if (_isSwapped && widget.explanationEn != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F291E),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SyndicateColors.successEmerald),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: SyndicateColors.successEmerald),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.explanationEn!,
                      style: const TextStyle(color: SyndicateColors.textPrimary, fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSyllableUnit({
    required int unitIndex,
    required String core,
    required String mantle,
    required bool isSwapped,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: SyndicateColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: SyndicateColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Text(
            'SYLLABLE $unitIndex',
            style: const TextStyle(color: SyndicateColors.textMuted, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Anchored Consonant Core (Traiyang low class warm amber)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: SyndicateColors.aksonTam.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: SyndicateColors.aksonTam),
                ),
                child: Text(
                  core,
                  style: SyndicateTheme.thaiStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: SyndicateColors.aksonTam,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Floating Vowel Mantle
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isSwapped ? SyndicateColors.successEmerald : SyndicateColors.syllableVowel).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: isSwapped ? SyndicateColors.successEmerald : SyndicateColors.syllableVowel,
                  ),
                ),
                child: Text(
                  mantle,
                  style: SyndicateTheme.thaiStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isSwapped ? SyndicateColors.successEmerald : SyndicateColors.syllableVowel,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
