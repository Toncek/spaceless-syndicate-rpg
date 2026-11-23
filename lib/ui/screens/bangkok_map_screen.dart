import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/language_service.dart';
import '../../utils/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/tools/how_to_play_tutorial_modal.dart';

import 'package:google_fonts/google_fonts.dart';
import '../../data/models/case_models.dart';
import '../theme/syndicate_theme.dart';
import '../widgets/tools/story_prologue_modal.dart';
import '../view_models/investigation_view_model.dart';
import '../widgets/tools/street_interception_modal.dart';
import '../widgets/tools/cloud_backup_dialog.dart';
import 'scene_viewport_screen.dart';

class BangkokMapScreen extends ConsumerStatefulWidget {
  const BangkokMapScreen({super.key});

  @override
  ConsumerState<BangkokMapScreen> createState() => _BangkokMapScreenState();
}

class _BangkokMapScreenState extends ConsumerState<BangkokMapScreen> {
  @override
  void initState() {
    super.initState();
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final prefs = await SharedPreferences.getInstance();
        if (prefs.getBool('has_seen_tutorial_v1') != true) {
          await prefs.setBool('has_seen_tutorial_v1', true);
          if (mounted) {
            showDialog(context: context, builder: (_) => const HowToPlayTutorialModal());
          }
        }
        await ref.read(srsCasebookServiceProvider).loadFromPrefs();
        if (!mounted) return;
        final vm = ref.read(investigationViewModelProvider);
        await vm.loadStoryProgress();
        if (!mounted) return;
        if (vm.currentCase == null && !vm.isLoading) {
          final savedAct = vm.storyState.currentAct.clamp(1, 4);
          final savedChapterId = vm.storyState.currentChapterId;
          await vm.loadAct(savedAct);
          if (mounted && savedChapterId.isNotEmpty) {
            vm.navigateToNode(savedChapterId);
          }
        }
      });
    }
  }

  void _onNodeSelected(String sceneId) {
    final vm = ref.read(investigationViewModelProvider);
    final srs = ref.read(srsCasebookServiceProvider);

    // Check if moving triggers Street Interception
    if (srs.hasPendingStreetInterception) {
      final targetWord = srs.decayedOrPeekedWords.isNotEmpty
          ? srs.decayedOrPeekedWords.first
          : (srs.allWords.isNotEmpty ? srs.allWords.first : null);

      if (targetWord != null) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogCtx) => StreetInterceptionModal(
            targetWord: targetWord,
            onEncounterResolved: (success) {
              Navigator.of(dialogCtx).pop();
              if (!mounted) return;
              srs.clearStreetInterception();
              if (success) {
                srs.recordRecallWithoutPeeking(targetWord.wordId);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Linguistic cover maintained. Syndicate patrol bypassed!'),
                    backgroundColor: SyndicateColors.successEmerald,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Interception botched! Syndicate suspicion increased.'),
                    backgroundColor: SyndicateColors.alertCrimson,
                  ),
                );
              }
              vm.navigateToNode(sceneId);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SceneViewportScreen()),
              );
            },
          ),
        );
        return;
      }
    }

    vm.navigateToNode(sceneId);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SceneViewportScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(investigationViewModelProvider);
    final caseFile = vm.currentCase;

    return Scaffold(
      backgroundColor: SyndicateColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/icon/app_icon.png',
              width: 24,
              height: 24,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  AppStrings.get('bangkok_map_title', ref.watch(appLanguageProvider)).toUpperCase(),
                  style: GoogleFonts.orbitron(letterSpacing: 1.2, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            key: const ValueKey('language_toggle_button'),
            onPressed: () => ref.read(appLanguageProvider.notifier).toggleLanguage(),
            child: const Text('EN|SK', style: TextStyle(color: SyndicateColors.neonCyan)),
          ),
          IconButton(
            key: const ValueKey('help_button'),
            icon: const Icon(Icons.help_outline, color: SyndicateColors.neonCyan),
            onPressed: () => showDialog(context: context, builder: (_) => const HowToPlayTutorialModal()),
          ),
          IconButton(
            key: const ValueKey('refresh_case_button'),
            icon: const Icon(Icons.refresh, color: SyndicateColors.neonCyan),
            onPressed: () => vm.loadAct1(),
          ),
          IconButton(
            icon: const Icon(Icons.cloud_sync, color: SyndicateColors.neonCyan),
            tooltip: AppStrings.get('cloud_backup_title', ref.watch(appLanguageProvider)),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const CloudBackupDialog(),
              );
            },
          ),
        ],
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator(color: SyndicateColors.neonCyan))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // City Intel Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: SyndicateColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: SyndicateColors.neonCyan.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ref.watch(appLanguageProvider) == 'sk'
                              ? 'OPERÁCIA: ${caseFile?.titleSk.toUpperCase() ?? "ZMIZNUTÁ ÚČTOVNÁ KNIHA RÝŽE"}'
                              : 'OPERATION: ${caseFile?.title.toUpperCase() ?? "THE VANISHING LEDGER"}',
                          style: GoogleFonts.orbitron(
                            color: SyndicateColors.neonAmber,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _actSubtitle(caseFile?.act ?? 1, ref.watch(appLanguageProvider)),
                          style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 12),
                        ),
                        if (caseFile != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            caseFile.introFor(ref.watch(appLanguageProvider)),
                            style: const TextStyle(
                              color: SyndicateColors.textPrimary,
                              fontSize: 13,
                              height: 1.4,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              key: const ValueKey('open_prologue_button'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: SyndicateColors.neonCyan,
                                side: const BorderSide(color: SyndicateColors.neonCyan),
                              ),
                              icon: const Icon(Icons.auto_stories, size: 16),
                              label: Text(
                                ref.watch(appLanguageProvider) == 'sk'
                                    ? 'Čítať prológ príbehu'
                                    : 'Read Story Prologue',
                              ),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => StoryPrologueModal(
                                    caseFile: caseFile,
                                    onFinish: () => Navigator.of(ctx).pop(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Districts
                  _buildDistrictCard(
                    actNumber: 1,
                    name: 'NIGHT FOOD MARKET',
                    description: 'Investigate local vendors, alleyway radio transmitters, and encrypted chat terminals.',
                    lockReason: '',
                  ),
                  const SizedBox(height: 16),
                  _buildDistrictCard(
                    actNumber: 2,
                    name: 'NEON TRANSIT HUB',
                    description: 'MRT / BTS underground transfer lines & high-speed train manifests.',
                    lockReason: 'Requires Case 01 completion & Clearance Level 2',
                  ),
                  const SizedBox(height: 16),
                  _buildDistrictCard(
                    actNumber: 3,
                    name: 'BROADCAST TOWER',
                    description: 'State communications relay & pirated radio frequencies.',
                    lockReason: 'Requires Act 2 completion',
                  ),
                  const SizedBox(height: 16),
                  _buildDistrictCard(
                    actNumber: 4,
                    name: 'WAT MOLILOK SANCTUARY',
                    description: 'Ancient river temple holding classified Thai orthography archives.',
                    lockReason: 'Requires Act 3 completion',
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDistrictCard({
    required int actNumber,
    required String name,
    required String description,
    required String lockReason,
  }) {
    final vm = ref.watch(investigationViewModelProvider);
    final caseFile = vm.currentCase;
    final isUnlocked = vm.isActUnlocked(actNumber);
    final isActive = caseFile?.act == actNumber;

    if (!isUnlocked) {
      return _buildLockedDistrictCard(
        actNumber: actNumber,
        name: name,
        description: description,
        lockReason: lockReason,
      );
    }

    if (isActive) {
      return _buildActiveDistrictCard(caseFile, actNumber, name, description);
    }

    return _buildUnlockedInactiveDistrictCard(actNumber, name, description);
  }

  Widget _buildActiveDistrictCard(CaseFile? caseFile, int actNumber, String name, String description) {
    final nodes = caseFile?.nodes ?? [];
    
    String displayName = name;
    if (actNumber == 1) {
      displayName = AppStrings.get('district_night_food_market', ref.watch(appLanguageProvider));
    }

    return Container(
      decoration: BoxDecoration(
        color: SyndicateColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SyndicateColors.neonCyan, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
            child: Image.asset(
              'assets/scenes/district_act$actNumber.webp',
              height: 80,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: SyndicateColors.surfaceVariant,
              borderRadius: BorderRadius.zero,
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: SyndicateColors.neonCyan, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'ACT $actNumber: ${displayName.toUpperCase()}',
                    style: GoogleFonts.orbitron(
                      color: SyndicateColors.neonCyan,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    ref.watch(appLanguageProvider) == 'sk' ? 'AKTÍVNY SEKTOR' : 'ACTIVE SECTOR', 
                    style: const TextStyle(color: SyndicateColors.neonCyan, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: const Color(0xFF0C2A38),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 12),
                for (final node in nodes) ...[
                  _buildSceneNodeTile(node),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildUnlockedInactiveDistrictCard(int actNumber, String name, String description) {
    String displayName = name;
    if (actNumber == 1) {
      displayName = AppStrings.get('district_night_food_market', ref.watch(appLanguageProvider));
    }
    
    return InkWell(
      onTap: () {
        ref.read(investigationViewModelProvider.notifier).loadAct(actNumber);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final loadedCase = ref.read(investigationViewModelProvider).currentCase;
          if (loadedCase != null && (loadedCase.prologueText.isNotEmpty || loadedCase.prologueTextSk.isNotEmpty)) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (ctx) => StoryPrologueModal(
                caseFile: loadedCase,
                onFinish: () => Navigator.of(ctx).pop(),
              ),
            );
          }
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.zero,
        decoration: BoxDecoration(
          color: SyndicateColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: SyndicateColors.neonCyan.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
              child: Image.asset(
                'assets/scenes/district_act$actNumber.webp',
                height: 80,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.map, color: SyndicateColors.neonCyan, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                  Text(
                    ref.watch(appLanguageProvider) == 'sk' ? 'DEJSTVO $actNumber: ${displayName.toUpperCase()}' : 'ACT $actNumber: ${displayName.toUpperCase()}',
                    style: GoogleFonts.orbitron(color: SyndicateColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                        Text(
                          ref.watch(appLanguageProvider) == 'sk' ? 'Klepnutím nasadiť do tohto sektora' : 'Tap to deploy to this sector',
                          style: const TextStyle(color: SyndicateColors.neonCyan, fontSize: 10, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSceneNodeTile(CaseNode node) {
    final vm = ref.watch(investigationViewModelProvider);
    final isCurrent = vm.currentNode?.sceneId == node.sceneId;
    final lang = ref.watch(appLanguageProvider);

    return InkWell(
      key: ValueKey('node_tile_${node.sceneId}'),
      onTap: () => _onNodeSelected(node.sceneId),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCurrent ? SyndicateColors.neonCyan.withValues(alpha: 0.1) : SyndicateColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isCurrent ? SyndicateColors.neonCyan : SyndicateColors.surfaceBorder,
            width: isCurrent ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.asset(
                node.backgroundAsset,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    node.titleFor(lang),
                    style: TextStyle(
                      color: isCurrent ? SyndicateColors.neonCyan : SyndicateColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    node.introFor(lang),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 12, height: 1.3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '📖 ${node.hotspots.length} ${AppStrings.get('forensic_clue_minigames', lang)}',
                    style: const TextStyle(color: SyndicateColors.neonAmber, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: SyndicateColors.textMuted, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildLockedDistrictCard({
    required int actNumber,
    required String name,
    required String description,
    required String lockReason,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SyndicateColors.surface.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SyndicateColors.surfaceBorder.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, color: SyndicateColors.textMuted, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ref.watch(appLanguageProvider) == 'sk' ? 'DEJSTVO $actNumber: $name' : 'ACT $actNumber: $name',
                  style: GoogleFonts.orbitron(color: SyndicateColors.textMuted, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(color: SyndicateColors.textMuted, fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(
                  lockReason,
                  style: const TextStyle(color: SyndicateColors.neonAmber, fontSize: 10, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _actSubtitle(int act, String lang) {
    final isSk = lang == 'sk';
    switch (act) {
      case 2:
        return isSk
            ? '2. Dejstvo: Neónový dopravný uzol • OBEC Lingvistická Fáza 2 (Páry vysokej/nízkej triedy & tóny)'
            : 'Act 2: Neon Transit Hub • OBEC Linguistic Stage 2 (High/Low Pairs & Tones)';
      case 3:
        return isSk
            ? '3. Dejstvo: Vysielacia veža • OBEC Lingvistická Fáza 3 (Tónové trojice & Kham Phuan)'
            : 'Act 3: Broadcast Tower • OBEC Linguistic Stage 3 (Tone Triads & Kham Phuan)';
      case 4:
        return isSk
            ? '4. Dejstvo: Svätyňa Wat Molilok • OBEC Lingvistická Fáza 4 (Karant & právna syntax)'
            : 'Act 4: Wat Molilok Sanctuary • OBEC Linguistic Stage 4 (Karant & Legal Syntax)';
      case 1:
      default:
        return isSk
            ? '1. Dejstvo: Nočný trh s jedlom • OBEC Lingvistická Fáza 1 (Jednoslabičné slová & Traiyang)'
            : 'Act 1: Night Food Market • OBEC Linguistic Stage 1 (Monosyllables & Traiyang)';
    }
  }
}
