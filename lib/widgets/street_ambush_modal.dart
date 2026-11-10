import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ui/theme/syndicate_theme.dart';
import '../services/srs_casebook_service.dart';
import '../services/language_service.dart';

class StreetAmbushModal extends ConsumerStatefulWidget {
  final CasebookWordEntry targetWord;
  final ValueChanged<bool> onEncounterResolved;
  final List<String> distractorOptions;
  final int initialSeconds;

  const StreetAmbushModal({
    super.key,
    required this.targetWord,
    required this.onEncounterResolved,
    this.distractorOptions = const ['rice stall', 'underworld tea money', 'transit pass', 'radio frequency'],
    this.initialSeconds = 10,
  });

  @override
  ConsumerState<StreetAmbushModal> createState() => _StreetAmbushModalState();
}

class _StreetAmbushModalState extends ConsumerState<StreetAmbushModal> {
  late int _remainingSeconds;
  Timer? _timer;
  bool _resolved = false;
  late List<String> _options;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.initialSeconds;

    final Set<String> opts = {widget.targetWord.confirmedEn};
    for (final d in widget.distractorOptions) {
      if (d.toLowerCase() != widget.targetWord.confirmedEn.toLowerCase()) {
        opts.add(d);
      }
      if (opts.length >= 4) break;
    }
    _options = opts.toList()..shuffle();

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_remainingSeconds > 1) {
          _remainingSeconds--;
        } else {
          _remainingSeconds = 0;
          _handleTimeout();
        }
      });
    });
  }

  void _handleTimeout() {
    if (_resolved) return;
    _resolved = true;
    _timer?.cancel();
    widget.onEncounterResolved(false);
  }

  void _selectOption(String option) {
    if (_resolved) return;
    _resolved = true;
    _timer?.cancel();

    final isCorrect = option.toLowerCase() == widget.targetWord.confirmedEn.toLowerCase();
    widget.onEncounterResolved(isCorrect);
  }

  void _escapeAttempt() {
    if (_resolved) return;
    _resolved = true;
    _timer?.cancel();
    // Escape attempt resolves false to simulate a forfeit/penalty
    widget.onEncounterResolved(false);
  }

  void _bribeEnforcer() {
    if (_resolved) return;
    _resolved = true;
    _timer?.cancel();
    // Bribe successfully avoids the penalty
    widget.onEncounterResolved(true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _remainingSeconds / widget.initialSeconds;
    final lang = ref.watch(appLanguageProvider);

    return Dialog(
      backgroundColor: SyndicateColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: SyndicateColors.alertCrimson, width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: SyndicateColors.alertCrimson, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == 'sk' 
                              ? 'STREET AMBUSH INTERCEPTION!' 
                              : 'STREET AMBUSH INTERCEPTION!',
                          style: const TextStyle(
                            color: SyndicateColors.alertCrimson,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          lang == 'sk' 
                              ? 'Vyberte akciu: 00:${_remainingSeconds.toString().padLeft(2, '0')}s'
                              : 'Choose action: 00:${_remainingSeconds.toString().padLeft(2, '0')}s',
                          style: const TextStyle(color: SyndicateColors.neonAmber, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: SyndicateColors.background,
                  color: _remainingSeconds <= 3 ? SyndicateColors.alertCrimson : SyndicateColors.neonAmber,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: SyndicateColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: SyndicateColors.surfaceBorder),
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.targetWord.th,
                  style: SyndicateTheme.thaiStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: SyndicateColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                lang == 'sk' 
                    ? 'Quick-Solve:'
                    : 'Quick-Solve:',
                style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              for (final option in _options) ...[
                ElevatedButton(
                  key: ValueKey('interception_opt_$option'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SyndicateColors.surfaceVariant,
                    foregroundColor: SyndicateColors.textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: SyndicateColors.surfaceBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () => _selectOption(option),
                  child: Text(
                    option,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                key: const ValueKey('btn_bribe'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.aksonKlaang, // Mid Class (Emerald Green)
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: SyndicateColors.surfaceBorder),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _bribeEnforcer,
                child: Text(
                  lang == 'sk' ? 'Bribe' : 'Bribe Enforcer',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                key: const ValueKey('btn_escape'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.alertCrimson,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: SyndicateColors.surfaceBorder),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _escapeAttempt,
                child: Text(
                  lang == 'sk' ? 'Escape' : 'Attempt Escape',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
