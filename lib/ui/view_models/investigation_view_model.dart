import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/case_models.dart';
import '../../data/models/specialist_profile.dart';
import '../../data/models/story_schema_v2.dart';
import '../../data/models/story_state_models.dart';
import '../../data/repositories/case_repository.dart';
import '../../services/srs_casebook_service.dart';
import '../../services/story_engine.dart';
import '../../services/story_progress_repository.dart';
import '../../services/tts_service.dart';

final caseRepositoryProvider =
    Provider<CaseRepository>((ref) => CaseRepository());
final srsCasebookServiceProvider =
    ChangeNotifierProvider<SrsCasebookService>((ref) => SrsCasebookService());
final ttsServiceProvider = Provider<TtsService>((ref) => TtsService());
final storyProgressRepositoryProvider = Provider<StoryProgressRepository>(
  (ref) => StoryProgressRepository(),
);
final storyEngineProvider = Provider<StoryEngine>(
  (ref) => const StoryEngine(),
);

final investigationViewModelProvider =
    ChangeNotifierProvider<InvestigationViewModel>((ref) {
  final caseRepo = ref.watch(caseRepositoryProvider);
  final srsService = ref.watch(srsCasebookServiceProvider);
  final ttsService = ref.watch(ttsServiceProvider);
  final storyProgressRepo = ref.watch(storyProgressRepositoryProvider);
  final storyEngine = ref.watch(storyEngineProvider);
  return InvestigationViewModel(
    caseRepository: caseRepo,
    casebookService: srsService,
    ttsService: ttsService,
    storyProgressRepository: storyProgressRepo,
    storyEngine: storyEngine,
  );
});

class InvestigationViewModel extends ChangeNotifier {
  final CaseRepository caseRepository;
  final SrsCasebookService casebookService;
  final TtsService ttsService;
  final StoryProgressRepository storyProgressRepository;
  final StoryEngine storyEngine;

  CaseFile? _currentCase;
  CaseNode? _currentNode;
  SpecialistType _activeSpecialist = SpecialistType.CRYPTOGRAPHER;
  final Set<String> _solvedHotspotIds = {};
  bool _isLoading = false;
  bool _disposed = false;

  final Set<int> _unlockedActs = {1};
  late StoryState _storyState;

  InvestigationViewModel({
    required this.caseRepository,
    required this.casebookService,
    required this.ttsService,
    StoryProgressRepository? storyProgressRepository,
    StoryEngine? storyEngine,
    StoryState? initialStoryState,
  })  : storyProgressRepository =
            storyProgressRepository ?? StoryProgressRepository(),
        storyEngine = storyEngine ?? const StoryEngine() {
    _storyState = initialStoryState ?? this.storyProgressRepository.currentState;
    _syncFromStoryState(_storyState);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  CaseFile? get currentCase => _currentCase;
  CaseNode? get currentNode => _currentNode;
  SpecialistType get activeSpecialist => _activeSpecialist;
  Set<String> get solvedHotspotIds => _solvedHotspotIds;
  bool get isLoading => _isLoading;
  Set<int> get unlockedActs => _unlockedActs;
  StoryState get storyState => _storyState;

  ChapterDefinition? get currentChapterDefinition {
    if (_currentNode == null) return null;
    return _currentNode!.toChapterDefinition(act: _currentCase?.act ?? 1);
  }

  void _syncFromStoryState(StoryState state) {
    _solvedHotspotIds
      ..clear()
      ..addAll(state.solvedClueIds);
    _unlockedActs.addAll(state.derivedUnlockedActs);
  }

  Future<void> loadStoryProgress() async {
    final loaded = await storyProgressRepository.load();
    _storyState = loaded;
    _syncFromStoryState(loaded);
    notifyListeners();
  }

  bool isActUnlocked(int act) => _unlockedActs.contains(act);

  void unlockAct(int act) {
    _unlockedActs.add(act);
    final entryChapter = StoryState.actEntryChapterMap[act];
    if (entryChapter != null) {
      final updatedUnlocked = <String>{
        ..._storyState.unlockedChapterIds,
        entryChapter,
      };
      _storyState = _storyState.copyWith(
        currentAct: act > _storyState.currentAct ? act : _storyState.currentAct,
        unlockedChapterIds: updatedUnlocked,
      );
      storyProgressRepository.save(_storyState);
    }
    notifyListeners();
  }

  void restoreFromBackup({
    required Set<int> unlockedActs,
    required Set<String> solvedHotspotIds,
    required SpecialistType activeSpecialist,
    StoryState? storyState,
  }) {
    _unlockedActs.clear();
    _unlockedActs.addAll(unlockedActs);

    _solvedHotspotIds.clear();
    _solvedHotspotIds.addAll(solvedHotspotIds);

    _activeSpecialist = activeSpecialist;

    if (storyState != null) {
      _storyState = storyState.copyWith(
        solvedClueIds: {...storyState.solvedClueIds, ...solvedHotspotIds},
      );
      _unlockedActs.addAll(_storyState.derivedUnlockedActs);
    } else {
      _storyState = StoryState.fromLegacyV1(
        unlockedActs: unlockedActs,
        solvedHotspotIds: solvedHotspotIds,
      );
    }

    storyProgressRepository.save(_storyState);
    notifyListeners();
  }

  /// Aggregates all tokens from hotspots in the case
  Map<String, ThaiToken> get tokenDictionary {
    final dict = <String, ThaiToken>{};
    if (_currentCase == null) return dict;

    for (final node in _currentCase!.nodes) {
      for (final hotspot in node.hotspots) {
        for (final token in hotspot.tokens) {
          dict[token.id] = token;
          dict['${node.sceneId}_${hotspot.id}_${token.id}'] = token;
        }
      }
    }
    return dict;
  }

  /// Initializes case from loaded CaseFile
  void setCase(CaseFile caseFile) {
    _currentCase = caseFile;
    if (caseFile.nodes.isNotEmpty) {
      _currentNode = caseFile.nodes.first;
      _enterNode(_currentNode!, persist: false);
    }

    // Register tokens in SRS Casebook
    for (final node in caseFile.nodes) {
      for (final hotspot in node.hotspots) {
        for (final token in hotspot.tokens) {
          final existing = casebookService.getEntry(token.id);
          final effectiveId = (existing == null || existing.th == token.th)
              ? token.id
              : '${node.sceneId}_${hotspot.id}_${token.id}';
          casebookService.registerWord(
            wordId: effectiveId,
            th: token.th,
            confirmedEn: token.en,
          );
        }
      }
    }
    notifyListeners();
  }

  void _enterNode(CaseNode node, {bool persist = true}) {
    final updatedUnlocked = <String>{
      ..._storyState.unlockedChapterIds,
      node.sceneId,
    };
    _storyState = _storyState.copyWith(
      currentAct: _currentCase?.act ?? _storyState.currentAct,
      currentChapterId: node.sceneId,
      unlockedChapterIds: updatedUnlocked,
    );
    if (persist) {
      storyProgressRepository.save(_storyState);
    }
  }

  Future<void> loadAct1() async {
    await loadAct(1);
  }

  Future<void> loadAct(int actNumber) async {
    if (!isActUnlocked(actNumber)) return;

    _isLoading = true;
    notifyListeners();
    try {
      CaseFile caseFile;
      if (actNumber == 1) {
        caseFile = await caseRepository.loadAct1NightMarket();
      } else if (actNumber == 2) {
        caseFile = await caseRepository.loadAct2NeonTransit();
      } else if (actNumber == 3) {
        caseFile = await caseRepository.loadAct3BroadcastTower();
      } else if (actNumber == 4) {
        caseFile = await caseRepository.loadAct4WatMolilok();
      } else {
        throw Exception('Unknown act number: $actNumber');
      }
      setCase(caseFile);
    } catch (e) {
      debugPrint('Error loading Act $actNumber case: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectSpecialist(SpecialistType specialist) {
    _activeSpecialist = specialist;
    notifyListeners();
  }

  void navigateToNode(String sceneId) {
    if (_currentCase == null) return;
    for (final node in _currentCase!.nodes) {
      if (node.sceneId == sceneId) {
        _currentNode = node;
        _enterNode(node);
        notifyListeners();
        return;
      }
    }
  }

  bool _areAllCurrentCaseHotspotsSolved() {
    if (_currentCase == null) return false;
    for (final node in _currentCase!.nodes) {
      for (final hotspot in node.hotspots) {
        if (!_solvedHotspotIds.contains(hotspot.id)) {
          return false;
        }
      }
    }
    return true;
  }

  void markHotspotSolved(String hotspotId) {
    _solvedHotspotIds.add(hotspotId);

    final chapterDef = currentChapterDefinition;
    if (chapterDef != null) {
      final transition = storyEngine.recordClueSolved(
        state: _storyState,
        chapter: chapterDef,
        clueId: hotspotId,
      );
      _storyState = transition.nextState;
      _unlockedActs.addAll(_storyState.derivedUnlockedActs);
    } else {
      _storyState = _storyState.copyWith(
        solvedClueIds: {..._storyState.solvedClueIds, hotspotId},
      );
    }

    if (_currentCase != null &&
        _areAllCurrentCaseHotspotsSolved() &&
        _currentCase!.act < 4) {
      unlockAct(_currentCase!.act + 1);
    }

    storyProgressRepository.save(_storyState);
    notifyListeners();
  }

  StoryTransitionResult selectStoryChoice(String choiceId, String optionId) {
    final chapterDef = currentChapterDefinition;
    if (chapterDef == null) {
      return StoryTransitionResult.noOp(
        _storyState,
        warnings: const ['No active chapter definition for choice selection.'],
      );
    }
    final result = storyEngine.selectChoiceOption(
      state: _storyState,
      chapter: chapterDef,
      choiceId: choiceId,
      optionId: optionId,
    );
    if (result.stateChanged) {
      _storyState = result.nextState;
      _unlockedActs.addAll(_storyState.derivedUnlockedActs);
      storyProgressRepository.save(_storyState);
      notifyListeners();
    }
    return result;
  }

  StoryTransitionResult recordPuzzleMistake({int heatPenalty = 2}) {
    final result = storyEngine.recordIncorrectAttempt(
      state: _storyState,
      heatPenalty: heatPenalty,
    );
    if (result.stateChanged) {
      _storyState = result.nextState;
      storyProgressRepository.save(_storyState);
      notifyListeners();
    }
    return result;
  }

  bool isHotspotSolved(String hotspotId) {
    return _solvedHotspotIds.contains(hotspotId);
  }

  /// Returns the deterministic campaign ending summary when Chapter 20 or the
  /// campaign is complete, or null while the investigation is still underway.
  CampaignEndingSummary? get campaignEndingSummary {
    final completed = _storyState.flagValue('campaign_completed') == true ||
        _storyState.completedChapterIds.contains('act4_criminal_court_20');
    if (!completed) return null;
    return storyEngine.evaluateCampaignEnding(_storyState);
  }
}
