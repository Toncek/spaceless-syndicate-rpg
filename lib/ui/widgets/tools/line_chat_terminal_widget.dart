import 'package:flutter/material.dart';
import '../../theme/syndicate_theme.dart';
import '../../../data/models/case_models.dart';
import 'syntactic_laser_cutter_widget.dart';

class LineChatTerminalWidget extends StatefulWidget {
  final String contactName;
  final String status;
  final String rawContinuousThai;
  final List<int> validCutIndices;
  final List<int> forbiddenVowelFrameCuts;
  final List<ThaiToken> tokens;
  final ValueChanged<bool>? onSolved;

  const LineChatTerminalWidget({
    super.key,
    required this.contactName,
    this.status = 'Online',
    required this.rawContinuousThai,
    required this.validCutIndices,
    required this.forbiddenVowelFrameCuts,
    required this.tokens,
    this.onSolved,
  }) ;

  @override
  State<LineChatTerminalWidget> createState() => _LineChatTerminalWidgetState();
}

class _LineChatTerminalWidgetState extends State<LineChatTerminalWidget> {
  bool _isDecrypted = false;
  bool _showLaserCutter = false;

  void _handleSolved(bool solved) {
    if (solved) {
      setState(() {
        _isDecrypted = true;
      });
      widget.onSolved?.call(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SyndicateColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SyndicateColors.surfaceBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: SyndicateColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              border: Border(bottom: BorderSide(color: SyndicateColors.surfaceBorder)),
            ),
            child: Row(
              children: [
                const Icon(Icons.account_circle, color: SyndicateColors.neonCyan, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.contactName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: SyndicateColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: SyndicateColors.successEmerald,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.status,
                            style: const TextStyle(
                              color: SyndicateColors.successEmerald,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.more_vert, color: SyndicateColors.textSecondary),
              ],
            ),
          ),
          
          // Chat Log
          Expanded(
            child: Container(
              color: SyndicateColors.background,
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Incoming message (the suspicious one)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () {
                          if (!_isDecrypted) {
                            setState(() {
                              _showLaserCutter = true;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: _isDecrypted
                                ? SyndicateColors.surfaceVariant
                                : SyndicateColors.surfaceVariant.withValues(alpha: 0.8),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                              bottomLeft: Radius.circular(0),
                            ),
                            border: Border.all(
                              color: _isDecrypted 
                                  ? SyndicateColors.successEmerald 
                                  : SyndicateColors.alertCrimson,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.rawContinuousThai,
                                style: SyndicateTheme.thaiStyle(
                                  fontSize: 18,
                                  color: SyndicateColors.textPrimary,
                                ),
                              ),
                              if (_isDecrypted) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: SyndicateColors.successEmerald.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: SyndicateColors.successEmerald),
                                  ),
                                  child: const Text(
                                    'DECRYPTED / EVIDENCE SECURED',
                                    style: TextStyle(
                                      color: SyndicateColors.successEmerald,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Laser Cutter integration
                    if (_showLaserCutter && !_isDecrypted)
                      SyntacticLaserCutterWidget(
                        rawContinuousThai: widget.rawContinuousThai,
                        validCutIndices: widget.validCutIndices,
                        forbiddenVowelFrameCuts: widget.forbiddenVowelFrameCuts,
                        tokens: widget.tokens,
                        onSolved: _handleSolved,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
