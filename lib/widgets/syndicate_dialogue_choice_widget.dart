import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ui/theme/syndicate_theme.dart';
import '../services/language_service.dart';

class DialogueChoiceItem {
  final String id;
  final String textEn;
  final String textSk;
  final String? hint;
  final bool isCorrect;

  const DialogueChoiceItem({
    required this.id,
    required this.textEn,
    required this.textSk,
    this.hint,
    this.isCorrect = false,
  });
}

class SyndicateDialogueChoiceWidget extends ConsumerStatefulWidget {
  final List<DialogueChoiceItem> choices;
  final Duration? duration;
  final VoidCallback? onTimeout;
  final ValueChanged<DialogueChoiceItem> onChoiceSelected;

  const SyndicateDialogueChoiceWidget({
    super.key,
    required this.choices,
    required this.onChoiceSelected,
    this.duration,
    this.onTimeout,
  });

  @override
  ConsumerState<SyndicateDialogueChoiceWidget> createState() => _SyndicateDialogueChoiceWidgetState();
}

class _SyndicateDialogueChoiceWidgetState extends ConsumerState<SyndicateDialogueChoiceWidget>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  
  @override
  void initState() {
    super.initState();
    if (widget.duration != null) {
      _controller = AnimationController(
        vsync: this,
        duration: widget.duration,
      );
      
      _controller!.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onTimeout?.call();
        }
      });
      
      _controller!.forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(appLanguageProvider);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_controller != null) ...[
          AnimatedBuilder(
            animation: _controller!,
            builder: (context, child) {
              return LinearProgressIndicator(
                value: 1.0 - _controller!.value,
                backgroundColor: SyndicateColors.surfaceBorder,
                color: SyndicateColors.alertCrimson,
                minHeight: 4.0,
              );
            },
          ),
          const SizedBox(height: 16.0),
        ],
        ...widget.choices.map((choice) {
          final text = lang == 'sk' ? choice.textSk : choice.textEn;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: InkWell(
              onTap: () => widget.onChoiceSelected(choice),
              borderRadius: BorderRadius.circular(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: SyndicateColors.surface,
                  border: Border.all(color: SyndicateColors.neonCyan, width: 1.0),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      style: SyndicateTheme.thaiStyle(
                        color: SyndicateColors.textPrimary,
                        fontSize: 16.0,
                      ),
                    ),
                    if (choice.hint != null) ...[
                      const SizedBox(height: 4.0),
                      Text(
                        choice.hint!,
                        style: SyndicateTheme.thaiStyle(
                          color: SyndicateColors.neonAmber,
                          fontSize: 12.0,
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
