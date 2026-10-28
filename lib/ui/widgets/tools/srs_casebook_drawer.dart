import 'package:flutter/material.dart';
import '../../theme/syndicate_theme.dart';
import '../../../data/models/case_models.dart';
import '../../../services/srs_casebook_service.dart';
import 'syllable_xray_compass_widget.dart';

class SrsCasebookDrawer extends StatefulWidget {
  final SrsCasebookService casebookService;
  final bool isInterrogationActive;
  final Map<String, ThaiToken> tokenDictionary;
  final VoidCallback? onClose;

  const SrsCasebookDrawer({
    super.key,
    required this.casebookService,
    this.isInterrogationActive = false,
    this.tokenDictionary = const {},
    this.onClose,
  });

  @override
  State<SrsCasebookDrawer> createState() => _SrsCasebookDrawerState();
}

class _SrsCasebookDrawerState extends State<SrsCasebookDrawer> {
  String? _expandedWordId;

  @override
  void initState() {
    super.initState();
    if (widget.isInterrogationActive) {
      // Record peek on active words post-frame to prevent markNeedsBuild collision
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final word in widget.casebookService.allWords) {
          widget.casebookService.recordCasebookPeek(word.wordId, isInterrogationActive: true);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.casebookService.allWords;

    return Drawer(
      backgroundColor: SyndicateColors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: SyndicateColors.background,
                border: Border(bottom: BorderSide(color: SyndicateColors.surfaceBorder)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.menu_book_rounded, color: SyndicateColors.neonCyan),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'SRS CASEBOOK LEXICON',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: SyndicateColors.neonCyan,
                            letterSpacing: 1.1,
                          ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('close_casebook_button'),
                    icon: const Icon(Icons.close, color: SyndicateColors.textSecondary),
                    onPressed: widget.onClose ?? () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),

            // Mid-Interrogation Warning Banner
            if (widget.isInterrogationActive)
              Container(
                key: const ValueKey('interrogation_peek_warning'),
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFF450A0A),
                  border: Border(bottom: BorderSide(color: SyndicateColors.alertCrimson)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: SyndicateColors.alertCrimson, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'WARNING: Consulting notes mid-interrogation resets SRS interval and alerts syndicate patrols!',
                        style: TextStyle(color: Color(0xFFFCA5A5), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

            // Word list with ink opacity decay
            Expanded(
              child: words.isEmpty
                  ? const Center(
                      child: Text(
                        'No Thai vocabulary discovered yet.\nInvestigate scenes to log entries.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: SyndicateColors.textMuted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: words.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return _buildWordCard(words[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordCard(CasebookWordEntry entry) {
    final token = widget.tokenDictionary[entry.wordId];
    final isExpanded = _expandedWordId == entry.wordId;
    final int opacityPercent = (entry.inkOpacity * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SyndicateColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: entry.peekedDuringInterrogation
              ? SyndicateColors.alertCrimson
              : SyndicateColors.surfaceBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Thai word rendered with real ink opacity
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Opacity(
                      key: ValueKey('ink_word_${entry.wordId}'),
                      opacity: entry.inkOpacity.clamp(0.2, 1.0),
                      child: Text(
                        entry.th,
                        style: SyndicateTheme.thaiStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: SyndicateColors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: SyndicateColors.background,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Ink: $opacityPercent%',
                        style: TextStyle(
                          fontSize: 9,
                          color: entry.inkOpacity > 0.6 ? SyndicateColors.successEmerald : SyndicateColors.neonAmber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: SyndicateColors.background,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'SRS: ${entry.srsInterval}d',
                        style: const TextStyle(fontSize: 9, color: SyndicateColors.neonCyan),
                      ),
                    ),
                  ],
                ),
              ),
              if (token != null && token.syllables.isNotEmpty)
                IconButton(
                  key: ValueKey('xray_button_${entry.wordId}'),
                  icon: Icon(
                    isExpanded ? Icons.visibility_off : Icons.visibility,
                    size: 18,
                    color: SyndicateColors.neonCyan,
                  ),
                  onPressed: () {
                    setState(() {
                      _expandedWordId = isExpanded ? null : entry.wordId;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Meaning: ${entry.confirmedEn}',
            style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 8),

          // Editable Player Hypothesis
          TextFormField(
            key: ValueKey('hypothesis_field_${entry.wordId}'),
            initialValue: entry.playerHypothesis,
            decoration: InputDecoration(
              labelText: 'Detective Hypothesis',
              labelStyle: const TextStyle(color: SyndicateColors.textMuted, fontSize: 11),
              isDense: true,
              filled: true,
              fillColor: SyndicateColors.background,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
            ),
            style: const TextStyle(color: SyndicateColors.textPrimary, fontSize: 12),
            onChanged: (val) {
              widget.casebookService.updateHypothesis(entry.wordId, val);
            },
          ),

          // Expanded Syllable X-Ray view
          if (isExpanded && token != null && token.syllables.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final syllable in token.syllables)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: SyllableXrayCompassWidget(
                  syllable: syllable,
                  fontSize: 20,
                  showCompass: false,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
