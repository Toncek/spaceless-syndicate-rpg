import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/language_service.dart';
import '../../utils/app_strings.dart';
import '../widgets/tools/how_to_play_tutorial_modal.dart';
import '../widgets/tools/learning_minigame_dialog.dart';

import 'package:google_fonts/google_fonts.dart';
import '../../data/models/case_models.dart';
import '../../data/models/specialist_profile.dart';
import '../../data/models/story_schema_v2.dart';
import '../theme/syndicate_theme.dart';
import '../view_models/investigation_view_model.dart';
import '../widgets/narrative/narrative_presentation_widgets.dart';
import '../widgets/tools/font_inspector_loupe_widget.dart';
import '../widgets/tools/kham_phuan_oscilloscope_widget.dart';
import '../widgets/tools/line_chat_terminal_widget.dart';
import '../widgets/tools/srs_casebook_drawer.dart';
import '../widgets/tools/syntactic_laser_cutter_widget.dart';
import '../widgets/tools/tone_contour_oscilloscope_widget.dart';

class SceneViewportScreen extends ConsumerStatefulWidget {
  const SceneViewportScreen({super.key});

  @override
  ConsumerState<SceneViewportScreen> createState() => _SceneViewportScreenState();
}

class _SceneViewportScreenState extends ConsumerState<SceneViewportScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isInterrogationActive = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (kIsWeb || const bool.fromEnvironment('dart.vm.product') || !const bool.hasEnvironment('FLUTTER_TEST')) {
        _playTts(false);
      }
    });
  }

  void _onHotspotTapped(SceneHotspot hotspot) {
    final vm = ref.read(investigationViewModelProvider);

    if (vm.activeSpecialist != hotspot.requiredSpecialist) {
      final lang = ref.read(appLanguageProvider);
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Specialist Mismatch: Required ${hotspot.requiredSpecialist.displayName} (${hotspot.requiredSpecialist.primaryToolName}). Switch specialists in the HUD.',
          ),
          backgroundColor: SyndicateColors.alertCrimson,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: lang == 'sk' ? 'Prepnúť a prejsť' : 'Switch',
            textColor: Colors.white,
            onPressed: () {
              vm.selectSpecialist(hotspot.requiredSpecialist);
            },
          ),
        ),
      );
      return;
    }

    if (hotspot.type == 'SPACELESS_DIALOGUE') {
      _isInterrogationActive = true;
    }
  }

  Widget _buildToolForHotspot(SceneHotspot hotspot, VoidCallback onSolved) {
    final vm = ref.watch(investigationViewModelProvider);
    final lang = ref.watch(appLanguageProvider);
    
    if (vm.activeSpecialist != hotspot.requiredSpecialist) {
      if (vm.isHotspotSolved(hotspot.id)) {
        return const SizedBox.shrink();
      }
      final specName = AppStrings.get('specialist_${hotspot.requiredSpecialist.name.toLowerCase()}', lang);
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: SyndicateColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: SyndicateColors.alertCrimson),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock, color: SyndicateColors.alertCrimson, size: 40),
            const SizedBox(height: 12),
            Text(
              AppStrings.format('requires_specialist', lang, [specName]),
              style: const TextStyle(color: SyndicateColors.alertCrimson, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              lang == 'sk' ? 'Na prístup k tejto stope vyberte správneho špecialistu.' : 'Select the correct specialist below to access this clue.',
              style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    Widget toolWidget;
    switch (hotspot.type) {
      case 'FONT_INSPECTOR_PUZZLE':
        toolWidget = FontInspectorLoupeWidget(
          corruptedFontText: hotspot.corruptedFontText,
          schoolFontReference: hotspot.schoolFontReference,
          lookAlikeGroup: hotspot.lookAlikeGroup,
          forgedCharIndex: hotspot.forgedCharIndex,
          explanationEn: hotspot.explanationEn,
          onSolved: (val) {
            if (val) onSolved();
          },
        );
        break;
      case 'KHAM_PHUAN_PUZZLE':
        toolWidget = KhamPhuanOscilloscopeWidget(
          rawSlangPair: hotspot.rawSlangPair,
          decodedPair: hotspot.decodedPair,
          explanationEn: hotspot.explanationEn,
          onPlayFrequency: (freq) {
            vm.ttsService.playNormal(freq);
          },
          onSolved: (val) {
            if (val) onSolved();
          },
        );
        break;
      case 'LINE_TERMINAL':
      case 'LINE_CHAT_TERMINAL':
        toolWidget = LineChatTerminalWidget(
          contactName: 'K-9 Courier',
          status: 'Online',
          rawContinuousThai: hotspot.rawContinuousThai,
          validCutIndices: hotspot.validCutIndices,
          forbiddenVowelFrameCuts: hotspot.forbiddenVowelFrameCuts,
          tokens: hotspot.tokens,
          onSolved: (val) {
            if (val) onSolved();
          },
        );
        break;
      case 'TONE_CONTOUR_PUZZLE':
        toolWidget = ToneContourOscilloscopeWidget(
          targetSyllable: hotspot.rawSlangPair.isNotEmpty
              ? hotspot.rawSlangPair
              : (hotspot.tokens.isNotEmpty ? hotspot.tokens.first.th : 'ข้าว'),
          targetTone: hotspot.decodedPair.isNotEmpty ? hotspot.decodedPair : 'Falling',
          onSolved: (val) {
            if (val) onSolved();
          },
        );
        break;
      case 'SPACELESS_DIALOGUE':
      default:
        toolWidget = SyntacticLaserCutterWidget(
          rawContinuousThai: hotspot.rawContinuousThai,
          validCutIndices: hotspot.validCutIndices,
          forbiddenVowelFrameCuts: hotspot.forbiddenVowelFrameCuts,
          tokens: hotspot.tokens,
          onConsultCasebook: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (sheetCtx) => SizedBox(
                height: MediaQuery.of(sheetCtx).size.height * 0.85,
                child: SrsCasebookDrawer(
                  casebookService: vm.casebookService,
                  tokenDictionary: vm.tokenDictionary,
                  isInterrogationActive: true,
                  onClose: () => Navigator.of(sheetCtx).pop(),
                ),
              ),
            );
          },
          onSolved: (val) {
            if (val) onSolved();
          },
        );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toolWidget,
      ],
    );
  }

  void _playTts(bool slow) {
    final vm = ref.read(investigationViewModelProvider);
    final node = vm.currentNode;
    if (node == null) return;

    // Speak continuous Thai from first dialogue hotspot or node title
    String textToSpeak = node.title;
    for (final h in node.hotspots) {
      if (h.rawContinuousThai.isNotEmpty) {
        textToSpeak = h.rawContinuousThai;
        break;
      }
    }

    if (slow) {
      vm.ttsService.playForensicSlow(textToSpeak);
    } else {
      vm.ttsService.playNormal(textToSpeak);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(investigationViewModelProvider);
    final node = vm.currentNode;

    if (node == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('SCENE VIEWPORT')),
        body: const Center(child: Text('No active investigation node selected.')),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: SyndicateColors.background,
      endDrawer: SrsCasebookDrawer(
        casebookService: vm.casebookService,
        tokenDictionary: vm.tokenDictionary,
        isInterrogationActive: _isInterrogationActive,
      ),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            node.titleFor(ref.watch(appLanguageProvider)).toUpperCase(),
            maxLines: 1,
            style: GoogleFonts.orbitron(fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('language_toggle_button'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: const Size(40, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () => ref.read(appLanguageProvider.notifier).toggleLanguage(),
            child: const Text('EN|SK', style: TextStyle(color: SyndicateColors.neonCyan, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          IconButton(
            key: const ValueKey('help_button'),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
            icon: const Icon(Icons.help_outline, color: SyndicateColors.neonCyan, size: 20),
            onPressed: () => showDialog(context: context, builder: (_) => const HowToPlayTutorialModal()),
          ),
          // TTS Audio Controls
          IconButton(
            key: const ValueKey('tts_normal_button'),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
            icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan, size: 20),
            tooltip: 'Play Thai Audio (0.9x)',
            onPressed: () => _playTts(false),
          ),
          IconButton(
            key: const ValueKey('tts_slow_button'),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
            icon: const Icon(Icons.slow_motion_video, color: SyndicateColors.neonAmber, size: 20),
            tooltip: 'Forensic Slow Playback (0.55x)',
            onPressed: () => _playTts(true),
          ),
          // SRS Casebook Drawer Button
          IconButton(
            key: const ValueKey('open_casebook_button'),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
            icon: const Icon(Icons.menu_book, color: SyndicateColors.neonCyan, size: 20),
            tooltip: 'Open SRS Casebook',
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: SyndicateColors.surface.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: SyndicateColors.neonCyan),
                    ),
                    child: Text(
                      ref.watch(appLanguageProvider) == 'sk'
                          ? 'Tip: Vyber špecialistu dole a ťukni na svietiaci bod v scéne'
                          : 'Tip: Select a specialist at the bottom and tap a glowing hotspot to inspect clues',
                      style: const TextStyle(color: SyndicateColors.textPrimary, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                // 2D Point-and-Click Viewport Backdrop & Hotspot Layer
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        children: [
                          // Scene stylized cyber-noir backdrop
                          Positioned.fill(
                            child: Image.asset(
                              node.backgroundAsset,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: const Color(0xFF0F172A),
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_city,
                                      size: 80,
                                      color: SyndicateColors.surfaceBorder.withValues(alpha: 0.4),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      node.title,
                                      style: const TextStyle(
                                        color: SyndicateColors.textMuted,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(color: Colors.black.withValues(alpha: 0.35)),

                          // Interactive Point-and-Click Hotspots
                          for (final hotspot in node.hotspots)
                            _buildHotspotMarker(hotspot, constraints.maxWidth, constraints.maxHeight),
                        ],
                      );
                    },
                  ),
                ),

                // Bottom HUD: 3-Specialist Switcher HUD
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 16,
                  child: _buildSpecialistSwitcherHUD(vm),
                ),
              ],
            ),
          ),
          Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.45),
            color: SyndicateColors.background,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                _buildChapterStoryCard(node, vm),
                const SizedBox(height: 12),
                ..._buildNarrativeDialogueAndChoices(node, vm),
                for (final hotspot in node.hotspots)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: _buildToolForHotspot(hotspot, () {
                      vm.markHotspotSolved(hotspot.id);
                    }),
                  ),
                ..._buildNarrativeEvidenceAndAftermath(node, vm),
                _buildChapterCliffhangerCard(node, vm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildNarrativeDialogueAndChoices(
    CaseNode node,
    InvestigationViewModel vm,
  ) {
    final chapterDef = vm.currentChapterDefinition;
    if (chapterDef == null) return const [];
    final lang = ref.watch(appLanguageProvider);
    final widgets = <Widget>[];

    final visibleDialogue = vm.storyEngine.visibleBeats(
      chapterDef.dialogueBeats,
      vm.storyState,
    );
    if (visibleDialogue.isNotEmpty) {
      widgets.add(
        NarrativeBeatPanel(
          sectionTitle: lang == 'sk'
              ? 'VYŠETROVACÍ DIALÓG'
              : 'INVESTIGATIVE DIALOGUE',
          beats: visibleDialogue,
          lang: lang,
          onPlayThaiTts: (thai) => vm.ttsService.playNormal(thai),
        ),
      );
    }

    final visibleChoices = vm.storyEngine.visibleChoices(
      chapterDef,
      vm.storyState,
    );
    for (final choice in visibleChoices) {
      final visibleOpts = vm.storyEngine.visibleOptions(choice, vm.storyState);
      final selectedOptId = vm.storyState.selectedOptionFor(choice.id);
      StoryBeat? responseBeat;
      if (selectedOptId != null && selectedOptId.isNotEmpty) {
        for (final opt in choice.options) {
          if (opt.id == selectedOptId && opt.responseBeatId.isNotEmpty) {
            for (final beat in [
              ...chapterDef.dialogueBeats,
              ...chapterDef.openingBeats,
              ...chapterDef.closingBeats,
            ]) {
              if (beat.id == opt.responseBeatId) {
                responseBeat = beat;
                break;
              }
            }
          }
        }
      }
      widgets.add(
        ConditionalChoicePanel(
          choice: choice,
          visibleOptions: visibleOpts,
          selectedOptionId: selectedOptId,
          committedResponseBeat: responseBeat,
          lang: lang,
          onSelectOption: (optionId) {
            vm.selectStoryChoice(choice.id, optionId);
          },
        ),
      );
    }

    return widgets;
  }

  List<Widget> _buildNarrativeEvidenceAndAftermath(
    CaseNode node,
    InvestigationViewModel vm,
  ) {
    final chapterDef = vm.currentChapterDefinition;
    if (chapterDef == null) return const [];
    final lang = ref.watch(appLanguageProvider);

    final chapterEvidence = vm.storyState.evidence.values
        .where((e) => e.sourceSceneId == node.sceneId)
        .toList();
    final allSolved = node.hotspots.isNotEmpty &&
        node.hotspots.every((h) => vm.isHotspotSolved(h.id));
    final closingBeats = allSolved && node.chapterDefinition != null
        ? vm.storyEngine.visibleBeats(
            node.chapterDefinition!.closingBeats,
            vm.storyState,
          )
        : const <StoryBeat>[];
    final showEndingSummary = allSolved &&
        node.sceneId == 'act4_criminal_court_20' &&
        vm.campaignEndingSummary != null;

    if (chapterEvidence.isEmpty && closingBeats.isEmpty && !showEndingSummary) {
      return const [];
    }

    return [
      if (chapterEvidence.isNotEmpty || closingBeats.isNotEmpty)
        EvidenceAndAftermathPanel(
          evidenceRecords: chapterEvidence,
          closingBeats: closingBeats,
          syndicateHeat: vm.storyState.syndicateHeat,
          lang: lang,
        ),
      if (showEndingSummary)
        CampaignEndingSummaryCard(
          summary: vm.campaignEndingSummary!,
          lang: lang,
        ),
    ];
  }


  Widget _buildChapterStoryCard(CaseNode node, InvestigationViewModel vm) {
    final lang = ref.watch(appLanguageProvider);
    final hasTokens = node.hotspots.any((h) => h.tokens.isNotEmpty);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SyndicateColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SyndicateColors.neonCyan.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_stories, color: SyndicateColors.neonAmber, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  node.titleFor(lang),
                  style: GoogleFonts.orbitron(
                    color: SyndicateColors.neonAmber,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan, size: 18),
                tooltip: lang == 'sk' ? 'Prehrať thajskú vetu' : 'Play Chapter Thai Audio',
                onPressed: () => _playTts(false),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            node.introFor(lang),
            style: const TextStyle(color: SyndicateColors.textPrimary, fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: SyndicateColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SyndicateColors.surfaceBorder),
            ),
            child: Text(
              '💡 ${node.tipFor(lang)}',
              style: const TextStyle(color: SyndicateColors.neonCyan, fontSize: 12, height: 1.35),
            ),
          ),
          if (hasTokens) ...[
            const SizedBox(height: 10),
            ElevatedButton.icon(
              key: const ValueKey('open_learning_minigame_inline_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: SyndicateColors.neonCyan,
                foregroundColor: Colors.black,
              ),
              icon: const Icon(Icons.school, size: 18),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppStrings.get('btn_practice_learn', lang),
                  maxLines: 1,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => LearningMinigameDialog(node: node),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChapterCliffhangerCard(CaseNode node, InvestigationViewModel vm) {
    final lang = ref.watch(appLanguageProvider);
    final allSolved = node.hotspots.isNotEmpty &&
        node.hotspots.every((h) => vm.isHotspotSolved(h.id));
    final nodes = vm.currentCase?.nodes ?? const <CaseNode>[];
    final currentIdx = nodes.indexWhere((n) => n.sceneId == node.sceneId);
    final hasPrev = currentIdx > 0;
    final hasNext = currentIdx >= 0 && currentIdx < nodes.length - 1;
    final currentAct = vm.currentCase?.act ?? 1;
    final canAdvanceAct = !hasNext &&
        allSolved &&
        currentAct < 4 &&
        vm.isActUnlocked(currentAct + 1);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SyndicateColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: allSolved ? SyndicateColors.successEmerald : SyndicateColors.surfaceBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                allSolved ? Icons.lock_open : Icons.lock_outline,
                color: allSolved ? SyndicateColors.successEmerald : SyndicateColors.textMuted,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  allSolved
                      ? (lang == 'sk' ? 'EPILÓG KAPITOLY A ROZUZLENIE' : 'CHAPTER EPILOGUE & CLIFFHANGER')
                      : (lang == 'sk'
                          ? 'Vyrieš všetky stopy vyššie a odomkni pokračovanie príbehu...'
                          : 'Solve all chapter clues above to unlock the Chapter Epilogue & Cliffhanger...'),
                  style: TextStyle(
                    color: allSolved ? SyndicateColors.successEmerald : SyndicateColors.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          if (allSolved) ...[
            const SizedBox(height: 8),
            Text(
              node.outroFor(lang),
              style: const TextStyle(color: SyndicateColors.textPrimary, fontSize: 13, height: 1.45),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (hasPrev)
                OutlinedButton.icon(
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: Text(AppStrings.get('btn_prev_chapter', lang)),
                  onPressed: () => vm.navigateToNode(nodes[currentIdx - 1].sceneId),
                ),
              if (hasNext)
                ElevatedButton.icon(
                  key: const ValueKey('next_chapter_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: allSolved ? SyndicateColors.successEmerald : SyndicateColors.neonCyan,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: Text(AppStrings.get('btn_next_chapter', lang)),
                  onPressed: () => vm.navigateToNode(nodes[currentIdx + 1].sceneId),
                ),
              if (canAdvanceAct)
                ElevatedButton.icon(
                  key: const ValueKey('next_act_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SyndicateColors.successEmerald,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: Text(
                    lang == 'sk'
                        ? 'Ďalší akt (Akt ${currentAct + 1})'
                        : 'Next Act (Act ${currentAct + 1})',
                  ),
                  onPressed: () => vm.loadAct(currentAct + 1),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHotspotMarker(SceneHotspot hotspot, double maxWidth, double maxHeight) {
    final vm = ref.watch(investigationViewModelProvider);
    final isSolved = vm.isHotspotSolved(hotspot.id);
    final isMatchingSpecialist = vm.activeSpecialist == hotspot.requiredSpecialist;

    final leftPos = (hotspot.position.x * maxWidth - 24).clamp(10.0, maxWidth - 60.0);
    final topPos = (hotspot.position.y * maxHeight - 24).clamp(10.0, maxHeight - 80.0);

    return Positioned(
      left: leftPos,
      top: topPos,
      child: GestureDetector(
        key: ValueKey('hotspot_${hotspot.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _onHotspotTapped(hotspot),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSolved
                ? SyndicateColors.successEmerald.withValues(alpha: 0.8)
                : (isMatchingSpecialist
                    ? SyndicateColors.neonCyan.withValues(alpha: 0.9)
                    : SyndicateColors.surfaceBorder),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: isSolved ? SyndicateColors.successEmerald : SyndicateColors.neonCyan,
                blurRadius: isMatchingSpecialist ? 12 : 4,
              ),
            ],
          ),
          child: Icon(
            isSolved
                ? Icons.check
                : (hotspot.type == 'FONT_INSPECTOR_PUZZLE'
                    ? Icons.search
                    : (hotspot.type == 'KHAM_PHUAN_PUZZLE'
                        ? Icons.radio
                        : (hotspot.type == 'TONE_CONTOUR_PUZZLE'
                            ? Icons.graphic_eq
                            : (hotspot.type.contains('LINE') ? Icons.chat : Icons.content_cut)))),
            color: Colors.black,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialistSwitcherHUD(InvestigationViewModel vm) {
    const specialists = SpecialistType.values;
    final lang = ref.watch(appLanguageProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: SyndicateColors.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SyndicateColors.neonCyan.withValues(alpha: 0.6), width: 1.2),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 10),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: specialists.map((spec) {
          final isSelected = vm.activeSpecialist == spec;
          Color specColor;
          switch (spec) {
            case SpecialistType.STREET_FIXER:
              specColor = SyndicateColors.neonAmber;
              break;
            case SpecialistType.PHONETIC_ANALYST:
              specColor = SyndicateColors.neonCyan;
              break;
            case SpecialistType.CRYPTOGRAPHER:
              specColor = SyndicateColors.roleSubject;
              break;
          }

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: ChoiceChip(
                key: ValueKey('specialist_chip_${spec.name}'),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                avatar: ClipOval(
                  child: Image.asset(
                    'assets/specialists/${spec.name.toLowerCase()}.webp',
                    width: 16,
                    height: 16,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppStrings.get('specialist_pill_${spec.name.toLowerCase()}', lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.black : specColor,
                    ),
                  ),
                ),
                selected: isSelected,
                selectedColor: specColor,
                backgroundColor: SyndicateColors.background,
                side: BorderSide(color: specColor),
                onSelected: (val) {
                  if (val) vm.selectSpecialist(spec);
                },
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
