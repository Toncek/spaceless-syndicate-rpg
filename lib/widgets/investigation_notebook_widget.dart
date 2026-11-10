import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ui/theme/syndicate_theme.dart';
import '../services/language_service.dart';

class InvestigationNotebookWidget extends ConsumerStatefulWidget {
  const InvestigationNotebookWidget({super.key});

  @override
  ConsumerState<InvestigationNotebookWidget> createState() => _InvestigationNotebookWidgetState();
}

class _InvestigationNotebookWidgetState extends ConsumerState<InvestigationNotebookWidget> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final Map<String, Map<String, String>> _localStrings = {
    'tab_clues': {
      'en': 'Clues',
      'sk': 'Stopy',
    },
    'tab_suspects': {
      'en': 'Suspects',
      'sk': 'Podozriví',
    },
    'tab_timeline': {
      'en': 'Timeline',
      'sk': 'Časová os',
    },
    'empty_clues': {
      'en': 'No clues found yet.',
      'sk': 'Zatiaľ sa nenašli žiadne stopy.',
    },
    'empty_suspects': {
      'en': 'No suspects identified.',
      'sk': 'Neboli identifikovaní žiadni podozriví.',
    },
    'empty_timeline': {
      'en': 'No timeline events recorded.',
      'sk': 'Nezaznamenali sa žiadne udalosti časovej osi.',
    },
    'clue_1_title': {
      'en': 'Neon Sign Anomaly',
      'sk': 'Anomália neónového nápisu',
    },
    'clue_1_desc': {
      'en': 'Found a mismatched font style indicating a forged shop sign.',
      'sk': 'Našiel sa nezhodný štýl písma, čo naznačuje sfalšovaný vývesný štít.',
    },
    'inspect_clue': {
      'en': 'Inspect',
      'sk': 'Preskúmať',
    },
  };

  String _getString(String key, String lang) {
    return _localStrings[key]?[lang] ?? _localStrings[key]?['en'] ?? key;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showClueModal(BuildContext context, String lang, String titleKey, String descKey) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _getString(titleKey, lang),
          style: const TextStyle(color: SyndicateColors.neonCyan),
        ),
        content: Text(
          _getString(descKey, lang),
          style: const TextStyle(color: SyndicateColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close', style: TextStyle(color: SyndicateColors.neonAmber)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(appLanguageProvider);

    return Container(
      decoration: BoxDecoration(
        color: SyndicateColors.background,
        border: Border.all(color: SyndicateColors.neonCyan, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicatorColor: SyndicateColors.neonCyan,
            labelColor: SyndicateColors.neonCyan,
            unselectedLabelColor: SyndicateColors.textMuted,
            tabs: [
              Tab(text: _getString('tab_clues', lang)),
              Tab(text: _getString('tab_suspects', lang)),
              Tab(text: _getString('tab_timeline', lang)),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCluesTab(lang),
                Center(child: Text(_getString('empty_suspects', lang), style: const TextStyle(color: SyndicateColors.textSecondary))),
                Center(child: Text(_getString('empty_timeline', lang), style: const TextStyle(color: SyndicateColors.textSecondary))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCluesTab(String lang) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            title: Text(
              _getString('clue_1_title', lang),
              style: const TextStyle(color: SyndicateColors.textPrimary),
            ),
            subtitle: Text(
              _getString('clue_1_desc', lang),
              style: const TextStyle(color: SyndicateColors.textSecondary),
            ),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: SyndicateColors.neonCyan,
                foregroundColor: SyndicateColors.background,
              ),
              onPressed: () => _showClueModal(context, lang, 'clue_1_title', 'clue_1_desc'),
              child: Text(_getString('inspect_clue', lang)),
            ),
          ),
        ),
      ],
    );
  }
}
