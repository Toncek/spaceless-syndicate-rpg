import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/syndicate_theme.dart';
import '../../../data/models/case_models.dart';
import '../../../services/srs_casebook_service.dart';
import '../../../services/language_service.dart';
import '../../../utils/app_strings.dart';
import 'syllable_xray_compass_widget.dart';
import 'learning_minigame_dialog.dart';
import '../../view_models/investigation_view_model.dart';

class SrsCasebookDrawer extends ConsumerStatefulWidget {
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
  ConsumerState<SrsCasebookDrawer> createState() => _SrsCasebookDrawerState();
}

class _SrsCasebookDrawerState extends ConsumerState<SrsCasebookDrawer> {
  String? _expandedWordId;
  final Set<String> _revealedWords = {};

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

  Widget _buildMinigameDialog(BuildContext context, CaseNode node) {
    return LearningMinigameDialog(node: node);
  }

  void _navigateToAct(int actOffset) {
    final vm = ref.read(investigationViewModelProvider);
    final caseFile = vm.currentCase;
    if (caseFile != null) {
      ref.read(investigationViewModelProvider.notifier).loadAct(caseFile.act + actOffset);
      if (widget.onClose != null) widget.onClose!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.casebookService.allWords;
    final lang = ref.watch(appLanguageProvider);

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
                      AppStrings.get('srs_casebook_title', lang),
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

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () => _navigateToAct(-1),
                    icon: const Icon(Icons.arrow_back, color: SyndicateColors.neonCyan),
                    label: Text(
                      AppStrings.get('btn_prev_chapter', lang),
                      style: const TextStyle(color: SyndicateColors.neonCyan, fontSize: 10),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _navigateToAct(1),
                    icon: const Icon(Icons.arrow_forward, color: SyndicateColors.neonCyan),
                    label: Text(
                      AppStrings.get('btn_next_chapter', lang),
                      style: const TextStyle(color: SyndicateColors.neonCyan, fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                key: const ValueKey('open_learning_minigame_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.neonCyan,
                  foregroundColor: Colors.black,
                ),
                onPressed: () {
                  final vm = ref.read(investigationViewModelProvider);
                  if (vm.currentNode != null) {
                    showDialog(
                      context: context,
                      builder: (ctx) => _buildMinigameDialog(ctx, vm.currentNode!),
                    );
                  }
                },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppStrings.get('btn_practice_learn', lang),
                    maxLines: 1,
                  ),
                ),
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
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: SyndicateColors.alertCrimson, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        lang == 'sk' 
                            ? 'VAROVANIE: Prezeranie poznámok počas výsluchu resetuje SRS interval a upozorní hliadky syndikátu!' 
                            : 'WARNING: Consulting notes mid-interrogation resets SRS interval and alerts syndicate patrols!',
                        style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

            // Word list with ink opacity decay
            Expanded(
              child: words.isEmpty
                  ? Center(
                      child: Text(
                        lang == 'sk' 
                            ? 'Zatiaľ nebola objavená žiadna thajská slovná zásoba.\nPreskúmajte scény na zaznamenanie záznamov.' 
                            : 'No Thai vocabulary discovered yet.\nInvestigate scenes to log entries.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: SyndicateColors.textMuted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: words.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return _buildWordCard(words[index], lang);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordCard(CasebookWordEntry entry, String lang) {
    final token = widget.tokenDictionary[entry.wordId];
    final isExpanded = _expandedWordId == entry.wordId;
    final int opacityPercent = (entry.inkOpacity * 100).toInt();
    
    final bool isRevealed = entry.playerHypothesis.isNotEmpty || _revealedWords.contains(entry.wordId);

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
                        '${lang == 'sk' ? 'Atrament' : 'Ink'}: $opacityPercent%',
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
          
          if (isRevealed)
            Text(
              '${lang == 'sk' ? 'Význam' : 'Meaning'}: ${entry.confirmedEn}',
              style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
            )
          else
            OutlinedButton.icon(
              key: ValueKey('reveal_button_${entry.wordId}'),
              onPressed: () {
                setState(() {
                  _revealedWords.add(entry.wordId);
                });
                widget.casebookService.recordCasebookPeek(entry.wordId, isInterrogationActive: widget.isInterrogationActive);
              },
              icon: const Icon(Icons.remove_red_eye, size: 16),
              label: Text(
                lang == 'sk' 
                    ? 'Odhaliť forenzné overenie (počíta sa ako nakuknutie)' 
                    : 'Reveal Forensic Verification (Counts as Peek)',
                style: const TextStyle(fontSize: 11),
                textAlign: TextAlign.center,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: SyndicateColors.neonAmber,
                side: const BorderSide(color: SyndicateColors.neonAmber),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              ),
            ),
            
          const SizedBox(height: 8),

          // Editable Player Hypothesis
          TextFormField(
            key: ValueKey('hypothesis_field_${entry.wordId}'),
            initialValue: entry.playerHypothesis,
            decoration: InputDecoration(
              labelText: lang == 'sk' ? 'Detektívna Hypotéza' : 'Detective Hypothesis',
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
