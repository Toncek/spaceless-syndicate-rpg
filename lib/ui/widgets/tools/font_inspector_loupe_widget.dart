import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/app_strings.dart';
import '../../../services/language_service.dart';
import '../../theme/syndicate_theme.dart';
import '../../view_models/investigation_view_model.dart';

class FontInspectorLoupeWidget extends ConsumerStatefulWidget {
  final String corruptedFontText;
  final String schoolFontReference;
  final List<String> lookAlikeGroup;
  final int forgedCharIndex;
  final String explanationEn;
  final ValueChanged<bool>? onSolved;

  const FontInspectorLoupeWidget({
    super.key,
    required this.corruptedFontText,
    required this.schoolFontReference,
    required this.lookAlikeGroup,
    required this.forgedCharIndex,
    required this.explanationEn,
    this.onSolved,
  });

  @override
  ConsumerState<FontInspectorLoupeWidget> createState() => _FontInspectorLoupeWidgetState();
}

class _FontInspectorLoupeWidgetState extends ConsumerState<FontInspectorLoupeWidget> {
  int? _inspectedIndex;
  bool _isForgeryRevealed = false;

  void _inspectChar(int index) {
    setState(() {
      _inspectedIndex = index;
      if (index == widget.forgedCharIndex) {
        _isForgeryRevealed = true;
        widget.onSolved?.call(true);
      }
    });
  }

  void _undoInspection() {
    if (_isForgeryRevealed) return;
    setState(() {
      _inspectedIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final corruptedChars = widget.corruptedFontText.characters.toList();
    final referenceChars = widget.schoolFontReference.characters.toList();

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SyndicateColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isForgeryRevealed ? SyndicateColors.successEmerald : SyndicateColors.neonAmber,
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
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.get('tool_font_inspector', ref.watch(appLanguageProvider)),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: SyndicateColors.neonAmber,
                              letterSpacing: 1.2,
                            ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.help_outline, color: SyndicateColors.neonCyan),
                      tooltip: 'Street Fixer Forensic Tool: Compare headless commercial neon script with looped school standards. Tap the forged glyph.',
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: 4,
                children: [
                  IconButton(
                    key: const ValueKey('tts_play_button'),
                    icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan, size: 20),
                    tooltip: 'Play Thai Audio',
                    onPressed: () {
                      ref.read(ttsServiceProvider).playNormal(widget.schoolFontReference);
                    },
                  ),
                  IconButton(
                    key: const ValueKey('undo_inspect_button'),
                    icon: const Icon(Icons.undo, color: SyndicateColors.neonAmber, size: 20),
                    tooltip: 'Undo last inspection',
                    onPressed: _inspectedIndex == null ? null : _undoInspection,
                  ),
                  if (_isForgeryRevealed)
                    const Chip(
                      avatar: Icon(Icons.verified, color: SyndicateColors.successEmerald, size: 18),
                      label: Text('EXPOSED', style: TextStyle(color: SyndicateColors.successEmerald, fontWeight: FontWeight.bold)),
                      backgroundColor: Color(0xFF064E3B),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Street Fixer Forensic Tool: Compare headless commercial neon script with looped school standards. Tap the forged glyph.',
            style: TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),

          // Side-by-Side Comparator Panels (Papers, Please aesthetic)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Suspect Headless Neon Text Panel
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SyndicateColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: SyndicateColors.neonAmber.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'SUSPECT NEON SCRIPT',
                        style: TextStyle(color: SyndicateColors.neonAmber, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (int i = 0; i < corruptedChars.length; i++)
                            GestureDetector(
                              key: ValueKey('corrupted_char_$i'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _inspectChar(i),
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _inspectedIndex == i
                                      ? (i == widget.forgedCharIndex
                                          ? SyndicateColors.alertCrimson.withValues(alpha: 0.4)
                                          : SyndicateColors.surfaceBorder)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: _inspectedIndex == i
                                        ? (i == widget.forgedCharIndex
                                            ? SyndicateColors.alertCrimson
                                            : SyndicateColors.textMuted)
                                        : Colors.transparent,
                                  ),
                                ),
                                child: Text(
                                  corruptedChars[i],
                                  style: SyndicateTheme.thaiStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: i == widget.forgedCharIndex && _isForgeryRevealed
                                        ? SyndicateColors.alertCrimson
                                        : SyndicateColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Reference Traditional Looped Script Panel
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SyndicateColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: SyndicateColors.neonCyan.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'OBEC REFERENCE SCRIPT',
                        style: TextStyle(color: SyndicateColors.neonCyan, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (int i = 0; i < referenceChars.length; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                              child: Text(
                                referenceChars[i],
                                style: SyndicateTheme.thaiStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.normal,
                                  color: SyndicateColors.successEmerald,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Forgery Structural Explanation
          if (_isForgeryRevealed) ...[
            const SizedBox(height: 16),
            Container(
              key: const ValueKey('forgery_explanation_box'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F291E),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SyndicateColors.successEmerald),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.search, color: SyndicateColors.successEmerald, size: 20),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'STRUCTURAL ANOMALY DETECTED:',
                          style: TextStyle(color: SyndicateColors.successEmerald, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.explanationEn,
                    style: const TextStyle(color: SyndicateColors.textPrimary, fontSize: 13, height: 1.4),
                  ),
                  if (widget.lookAlikeGroup.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Look-alike confusion group: ${widget.lookAlikeGroup.join(" ↔ ")}',
                      style: const TextStyle(color: SyndicateColors.neonAmber, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ],
              ),
            ),
          ] else if (_inspectedIndex != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: SyndicateColors.surfaceVariant,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Character matches reference geometry. Inspect another glyph.',
                style: TextStyle(color: SyndicateColors.textSecondary, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    ));
  }
}
