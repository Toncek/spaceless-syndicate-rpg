import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/language_service.dart';
import '../../utils/app_strings.dart';
import '../widgets/tools/how_to_play_tutorial_modal.dart';

import 'package:google_fonts/google_fonts.dart';
import '../../data/models/case_models.dart';
import '../../data/models/specialist_profile.dart';
import '../theme/syndicate_theme.dart';
import '../view_models/investigation_view_model.dart';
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

    void _showToolModal(SceneHotspot hotspot, InvestigationViewModel vm) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: SingleChildScrollView(
          child: _buildToolForHotspot(hotspot, () {
            vm.markHotspotSolved(hotspot.id);
            _isInterrogationActive = false;
          }),
        ),
      ),
    ).then((_) {
      _isInterrogationActive = false;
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
            label: lang == 'sk' ? 'Prepnúť a otvoriť' : 'Switch & Open',
            textColor: Colors.white,
            onPressed: () {
              vm.selectSpecialist(hotspot.requiredSpecialist);
              _showToolModal(hotspot, vm);
            },
          ),
        ),
      );
      return;
    }

    // Set interrogation state for Spaceless Dialogues
    if (hotspot.type == 'SPACELESS_DIALOGUE') {
      _isInterrogationActive = true;
    }

_showToolModal(hotspot, vm);
  }

  Widget _buildToolForHotspot(SceneHotspot hotspot, VoidCallback onSolved) {
    final vm = ref.read(investigationViewModelProvider);

    switch (hotspot.type) {
      case 'FONT_INSPECTOR_PUZZLE':
        return FontInspectorLoupeWidget(
          corruptedFontText: hotspot.corruptedFontText,
          schoolFontReference: hotspot.schoolFontReference,
          lookAlikeGroup: hotspot.lookAlikeGroup,
          forgedCharIndex: hotspot.forgedCharIndex,
          explanationEn: hotspot.explanationEn,
          onSolved: (val) {
            if (val) onSolved();
          },
        );
      case 'KHAM_PHUAN_PUZZLE':
        return KhamPhuanOscilloscopeWidget(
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
      case 'LINE_TERMINAL':
      case 'LINE_CHAT_TERMINAL':
        return LineChatTerminalWidget(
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
      case 'TONE_CONTOUR_PUZZLE':
        return ToneContourOscilloscopeWidget(
          targetSyllable: hotspot.rawSlangPair.isNotEmpty
              ? hotspot.rawSlangPair
              : (hotspot.tokens.isNotEmpty ? hotspot.tokens.first.th : 'ข้าว'),
          targetTone: hotspot.decodedPair.isNotEmpty ? hotspot.decodedPair : 'Falling',
          onSolved: (val) {
            if (val) onSolved();
          },
        );
      case 'SPACELESS_DIALOGUE':
      default:
        return SyntacticLaserCutterWidget(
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
        title: Text(
          node.title.toUpperCase(),
          style: GoogleFonts.orbitron(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            key: const ValueKey('language_toggle_button'),
            onPressed: () => ref.read(appLanguageProvider.notifier).toggleLanguage(),
            child: const Text('🇬🇧 EN | 🇸🇰 SK', style: TextStyle(color: SyndicateColors.neonCyan)),
          ),
          IconButton(
            key: const ValueKey('help_button'),
            icon: const Icon(Icons.help_outline, color: SyndicateColors.neonCyan),
            onPressed: () => showDialog(context: context, builder: (_) => const HowToPlayTutorialModal()),
          ),
          // TTS Audio Controls
          IconButton(
            key: const ValueKey('tts_normal_button'),
            icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan),
            tooltip: 'Play Thai Audio (0.9x)',
            onPressed: () => _playTts(false),
          ),
          IconButton(
            key: const ValueKey('tts_slow_button'),
            icon: const Icon(Icons.slow_motion_video, color: SyndicateColors.neonAmber),
            tooltip: 'Forensic Slow Playback (0.55x)',
            onPressed: () => _playTts(true),
          ),
          // SRS Casebook Drawer Button
          IconButton(
            key: const ValueKey('open_casebook_button'),
            icon: const Icon(Icons.menu_book, color: SyndicateColors.neonCyan),
            tooltip: 'Open SRS Casebook',
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      body: Stack(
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
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                    Container(color: Colors.black.withValues(alpha: 0.35)),
                    Center(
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                key: ValueKey('specialist_chip_${spec.name}'),
                avatar: ClipOval(
                  child: Image.asset(
                    'assets/specialists/${spec.name.toLowerCase()}.webp',
                    width: 18,
                    height: 18,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
                label: Text(
                  AppStrings.get('specialist_${spec.name.toLowerCase()}', ref.watch(appLanguageProvider)),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : specColor,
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
