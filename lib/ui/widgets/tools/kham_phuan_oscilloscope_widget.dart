import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/app_strings.dart';
import '../../../services/language_service.dart';
import '../../theme/syndicate_theme.dart';

class KhamPhuanOscilloscopeWidget extends ConsumerStatefulWidget {
  final String rawSlangPair;
  final String decodedPair;
  final String? explanationEn;
  final ValueChanged<bool>? onSolved;
  final ValueChanged<String>? onPlayFrequency;

  const KhamPhuanOscilloscopeWidget({
    super.key,
    required this.rawSlangPair,
    required this.decodedPair,
    this.explanationEn,
    this.onSolved,
    this.onPlayFrequency,
  });

  @override
  ConsumerState<KhamPhuanOscilloscopeWidget> createState() => _KhamPhuanOscilloscopeWidgetState();
}

class _KhamPhuanOscilloscopeWidgetState extends ConsumerState<KhamPhuanOscilloscopeWidget> {
  bool _isSwapped = false;

  void _toggleSwap() {
    setState(() {
      _isSwapped = !_isSwapped;
      if (_isSwapped) {
        widget.onSolved?.call(true);
      }
    });
  }

  void _undoSwap() {
    if (!_isSwapped) return;
    setState(() {
      _isSwapped = false;
    });
  }

  (String, String, String, String) _getDecomposedSyllables() {
    final raw = widget.rawSlangPair.trim();
    if (raw.isEmpty) return ('', '', '', '');

    // 1. Check if space or hyphen separated
    final parts = raw.split(RegExp(r'[\s\-]+')).where((s) => s.isNotEmpty).toList();
    if (parts.length >= 2) {
      final s1 = _extractCoreAndMantle(parts[0]);
      final s2 = _extractCoreAndMantle(parts[1]);
      return (s1.$1, s1.$2, s2.$1, s2.$2);
    }

    // 2. Continuous Thai: identify consonant positions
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

    // Fallback safe slicing
    final c1 = raw.isNotEmpty ? raw[0] : '';
    final m1 = raw.length > 1 ? raw[1] : '';
    final c2 = raw.length > 2 ? raw[2] : '';
    final m2 = raw.length > 3 ? raw.substring(3) : '';
    return (c1, m1, c2, m2);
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

  @override
  Widget build(BuildContext context) {
    final (core1, mantle1, core2, mantle2) = _getDecomposedSyllables();
    final activeMantle1 = _isSwapped ? mantle2 : mantle1;
    final activeMantle2 = _isSwapped ? mantle1 : mantle2;
    final currentText = _isSwapped ? widget.decodedPair : widget.rawSlangPair;

    return SingleChildScrollView(
      child: Container(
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.get('tool_kham_phuan_decoder', ref.watch(appLanguageProvider)),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: SyndicateColors.neonCyan,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_isSwapped)
                    Chip(
                      avatar: const Icon(Icons.radio, color: SyndicateColors.successEmerald, size: 18),
                      label: Text(
                        ref.watch(appLanguageProvider) == 'sk' ? 'DEKÓDOVANÉ' : 'DECODED',
                        style: const TextStyle(color: SyndicateColors.successEmerald, fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: const Color(0xFF064E3B),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.help_outline, color: SyndicateColors.neonAmber),
                    tooltip: ref.watch(appLanguageProvider) == 'sk' 
                        ? 'Nástroj fonetického analytika: Vymeňte plávajúce samohláskové plášte medzi ukotvenými jadrami spoluhlások a invertujte thajské slangové rýmy.'
                        : 'Phonetic Analyst Tool: Swap floating vowel mantles between anchored consonant cores to invert Thai rhyming spoonerisms.',
                    onPressed: () {},
                  ),
                  Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        key: const ValueKey('tts_play_button'),
                        icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan, size: 20),
                        tooltip: 'Play Thai Audio',
                        onPressed: () {
                          if (widget.onPlayFrequency != null) {
                            widget.onPlayFrequency!(_isSwapped ? widget.decodedPair : widget.rawSlangPair);
                          }
                        },
                      ),
                      IconButton(
                        key: const ValueKey('undo_swap_button'),
                        icon: const Icon(Icons.undo, color: SyndicateColors.neonAmber, size: 20),
                        tooltip: 'Undo Mantle Swap',
                        onPressed: !_isSwapped ? null : _undoSwap,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ref.watch(appLanguageProvider) == 'sk' 
                ? 'Nástroj fonetického analytika: Vymeňte plávajúce samohláskové plášte medzi ukotvenými jadrami spoluhlások a invertujte thajské slangové rýmy.'
                : 'Phonetic Analyst Tool: Swap floating vowel mantles between anchored consonant cores to invert Thai rhyming spoonerisms.',
            style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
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
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 24,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Syllable 1
                    _buildSyllableUnit(
                      unitIndex: 1,
                      core: core1,
                      mantle: activeMantle1,
                      isSwapped: _isSwapped,
                    ),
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
                    // Syllable 2
                    _buildSyllableUnit(
                      unitIndex: 2,
                      core: core2,
                      mantle: activeMantle2,
                      isSwapped: _isSwapped,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'CURRENT FREQUENCY: $currentText',
                      style: TextStyle(
                        color: _isSwapped ? SyndicateColors.successEmerald : SyndicateColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (widget.onPlayFrequency != null) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        key: const ValueKey('play_frequency_audio_button'),
                        icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan, size: 20),
                        onPressed: () => widget.onPlayFrequency!(currentText),
                        tooltip: 'Listen to frequency',
                      ),
                    ],
                  ],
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
    ));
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
