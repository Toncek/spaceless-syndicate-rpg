import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/syndicate_theme.dart';
import '../../view_models/investigation_view_model.dart';

class ThaiLanguageDrillWidget extends ConsumerStatefulWidget {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final ValueChanged<bool>? onSolved;

  const ThaiLanguageDrillWidget({
    super.key,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.onSolved,
  });

  @override
  ConsumerState<ThaiLanguageDrillWidget> createState() => _ThaiLanguageDrillWidgetState();
}

class _ThaiLanguageDrillWidgetState extends ConsumerState<ThaiLanguageDrillWidget> {
  int? _selectedIndex;
  bool _isCorrect = false;

  void _checkAnswer() {
    if (_selectedIndex == null) return;
    
    setState(() {
      _isCorrect = _selectedIndex == widget.correctIndex;
      if (_isCorrect) {
        widget.onSolved?.call(true);
      }
    });
  }

  void _playPrompt() {
    ref.read(ttsServiceProvider).playNormal(widget.prompt);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SyndicateColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isCorrect ? SyndicateColors.successEmerald : SyndicateColors.surfaceBorder,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('drill_play_tts'),
                icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan),
                onPressed: _playPrompt,
              ),
              Expanded(
                child: Text(
                  widget.prompt,
                  style: SyndicateTheme.thaiStyle(fontSize: 24, color: SyndicateColors.textPrimary),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...List.generate(widget.options.length, (index) {
            final isSelected = _selectedIndex == index;
            Color btnColor = SyndicateColors.surfaceVariant;
            if (isSelected) {
              btnColor = _isCorrect ? SyndicateColors.successEmerald : SyndicateColors.alertCrimson;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ElevatedButton(
                key: ValueKey('drill_option_$index'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: btnColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _isCorrect ? null : () {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                child: Text(
                  widget.options[index],
                  style: SyndicateTheme.thaiStyle(fontSize: 18, color: SyndicateColors.textPrimary),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          ElevatedButton(
            key: const ValueKey('drill_check_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: SyndicateColors.neonCyan,
              foregroundColor: SyndicateColors.background,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: _isCorrect || _selectedIndex == null ? null : _checkAnswer,
            child: Text(_isCorrect ? 'CORRECT!' : 'CHECK'),
          ),
        ],
      ),
    );
  }
}
