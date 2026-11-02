import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/app_strings.dart';
import '../../../services/language_service.dart';
import '../../theme/syndicate_theme.dart';
import '../../../data/models/syllable_breakdown.dart';

class SyllableXrayCompassWidget extends ConsumerWidget {
  final SyllableBreakdown syllable;
  final double fontSize;
  final bool showCompass;
  final bool showLiveBadge;

  const SyllableXrayCompassWidget({
    super.key,
    required this.syllable,
    this.fontSize = 28.0,
    this.showCompass = true,
    this.showLiveBadge = true,
  });

  Color _getCharColor(String char, int index, int totalLength) {
    const toneAndKarant = {'่', '้', '๊', '๋', '์'};
    if (toneAndKarant.contains(char)) {
      return SyndicateColors.syllableTone;
    }

    final finalChar = syllable.finalConsonantChar;
    // If it's the final consonant (usually at or near the end)
    if (finalChar.isNotEmpty && char == finalChar && index >= totalLength - 2) {
      return SyndicateColors.syllableFinal;
    }

    const vowelChars = {
      'เ', 'แ', 'โ', 'ใ', 'ไ',
      'ะ', 'า', 'ำ',
      'ิ', 'ี', 'ึ', 'ื', 'ั', '็',
      'ุ', 'ู',
    };
    if (vowelChars.contains(char)) {
      return SyndicateColors.syllableVowel;
    }

    final initialChar = syllable.initialConsonantChar;
    if (char == initialChar) {
      return SyndicateColors.syllableInitial;
    }

    return SyndicateColors.textPrimary;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    final chars = syllable.rawSyllable.characters.toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SyndicateColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SyndicateColors.surfaceBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.get('tool_syllable_xray', lang),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: SyndicateColors.neonCyan),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.help_outline, color: SyndicateColors.neonAmber),
                tooltip: 'Analyze syllable structure, tone class, and vowel spatial zones.',
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Syllable rendered in strict natural Unicode order with color spans
          RichText(
            text: TextSpan(
              style: SyndicateTheme.thaiStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
              ),
              children: [
                for (int i = 0; i < chars.length; i++)
                  TextSpan(
                    text: chars[i],
                    style: TextStyle(
                      color: _getCharColor(chars[i], i, chars.length),
                    ),
                  ),
              ],
            ),
          ),
          if (syllable.transcribedSyllable.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '/${syllable.transcribedSyllable}/',
              style: const TextStyle(
                color: SyndicateColors.neonCyan,
                fontSize: 14,
                fontFamily: 'monospace',
              ),
            ),
          ],
          const SizedBox(height: 10),

          // Badges: Traiyang Class, Kham Pen/Taai, Spatial Zone
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildToneClassBadge(),
              if (showLiveBadge) _buildLiveDeadBadge(),
              if (showCompass) _buildSpatialZoneBadge(),
            ],
          ),

          if (showCompass) ...[
            const SizedBox(height: 12),
            _buildCompassRadar(syllable.vowelSpatialZone),
          ],
        ],
      ),
    );
  }

  Widget _buildToneClassBadge() {
    final toneClass = syllable.consonantToneClass;
    Color color;
    String label;

    switch (toneClass) {
      case 'mid':
        color = SyndicateColors.aksonKlaang;
        label = 'Mid Class (Klaang)';
        break;
      case 'high':
        color = SyndicateColors.aksonSuung;
        label = 'High Class (Suung)';
        break;
      case 'low':
      default:
        color = SyndicateColors.aksonTam;
        label = 'Low Class (Tam)';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildLiveDeadBadge() {
    final isLive = syllable.isLiveSyllable;
    final color = isLive ? SyndicateColors.successEmerald : SyndicateColors.alertCrimson;
    final label = isLive ? 'Live (Kham Pen)' : 'Dead (Kham Taai)';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isLive ? Icons.favorite : Icons.dangerous, color: color, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSpatialZoneBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: SyndicateColors.neonAmber.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: SyndicateColors.neonAmber, width: 1),
      ),
      child: Text(
        'Zone: ${syllable.vowelSpatialZone.toUpperCase()}',
        style: const TextStyle(color: SyndicateColors.neonAmber, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCompassRadar(String activeZone) {
    bool isLeft = activeZone == 'left' || activeZone == 'compound';
    bool isTop = activeZone == 'top' || activeZone == 'compound';
    bool isBottom = activeZone == 'bottom' || activeZone == 'compound';
    bool isRight = activeZone == 'right' || activeZone == 'compound';

    return Container(
      width: 100,
      height: 70,
      decoration: BoxDecoration(
        color: SyndicateColors.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: SyndicateColors.surfaceBorder),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Center Consonant Core
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: SyndicateColors.syllableInitial.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: const Text('C', style: TextStyle(color: SyndicateColors.syllableInitial, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          // Left Zone
          Positioned(
            left: 6,
            child: Text(
              'LEFT',
              style: TextStyle(
                color: isLeft ? SyndicateColors.neonCyan : SyndicateColors.textMuted,
                fontSize: 9,
                fontWeight: isLeft ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          // Top Zone
          Positioned(
            top: 4,
            child: Text(
              'TOP',
              style: TextStyle(
                color: isTop ? SyndicateColors.neonCyan : SyndicateColors.textMuted,
                fontSize: 9,
                fontWeight: isTop ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          // Right Zone
          Positioned(
            right: 6,
            child: Text(
              'RIGHT',
              style: TextStyle(
                color: isRight ? SyndicateColors.neonCyan : SyndicateColors.textMuted,
                fontSize: 9,
                fontWeight: isRight ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          // Bottom Zone
          Positioned(
            bottom: 4,
            child: Text(
              'BOTTOM',
              style: TextStyle(
                color: isBottom ? SyndicateColors.neonCyan : SyndicateColors.textMuted,
                fontSize: 9,
                fontWeight: isBottom ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
