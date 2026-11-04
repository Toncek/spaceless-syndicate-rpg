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
  final String explanationSk;
  final ValueChanged<bool>? onSolved;

  const FontInspectorLoupeWidget({
    super.key,
    required this.corruptedFontText,
    required this.schoolFontReference,
    required this.lookAlikeGroup,
    required this.forgedCharIndex,
    required this.explanationEn,
    this.explanationSk = '',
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
    final lang = ref.watch(appLanguageProvider);
    final corruptedChars = widget.corruptedFontText.characters.toList();
    final referenceChars = widget.schoolFontReference.characters.toList();
    final explanation = (lang == 'sk' && widget.explanationSk.isNotEmpty)
        ? widget.explanationSk
        : widget.explanationEn;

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
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.get('tool_font_inspector', lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: SyndicateColors.neonAmber,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_isForgeryRevealed)
                      Chip(
                        avatar: const Icon(Icons.verified, color: SyndicateColors.successEmerald, size: 18),
                        label: Text(
                          lang == 'sk' ? 'ODHALENÉ' : 'EXPOSED',
                          style: const TextStyle(color: SyndicateColors.successEmerald, fontWeight: FontWeight.bold, fontSize: 10),
                        ),
                        backgroundColor: const Color(0xFF064E3B),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.help_outline, color: SyndicateColors.neonCyan),
                      tooltip: AppStrings.get('font_inspector_instruction', lang),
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
                            ref.read(ttsServiceProvider).playNormal(widget.schoolFontReference);
                          },
                        ),
                        IconButton(
                          key: const ValueKey('undo_inspect_button'),
                          icon: const Icon(Icons.undo, color: SyndicateColors.neonAmber, size: 20),
                          tooltip: 'Undo last inspection',
                          onPressed: _inspectedIndex == null ? null : _undoInspection,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.get('font_inspector_instruction', lang),
              style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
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
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppStrings.get('label_suspect_neon_script', lang),
                            maxLines: 1,
                            style: const TextStyle(color: SyndicateColors.neonAmber, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (int i = 0; i < corruptedChars.length; i++)
                                GestureDetector(
                                  key: ValueKey('corrupted_char_$i'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _inspectChar(i),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 2),
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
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
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppStrings.get('label_obec_reference_script', lang),
                            maxLines: 1,
                            style: const TextStyle(color: SyndicateColors.neonCyan, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (int i = 0; i < referenceChars.length; i++)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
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
                      children: [
                        const Icon(Icons.search, color: SyndicateColors.successEmerald, size: 20),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            AppStrings.get('label_structural_anomaly_detected', lang),
                            style: const TextStyle(color: SyndicateColors.successEmerald, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      explanation,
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
                child: Text(
                  lang == 'sk'
                      ? 'Znak zodpovedá referenčnej geometrii. Preskúmajte iný glyf.'
                      : 'Character matches reference geometry. Inspect another glyph.',
                  style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
