import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/case_models.dart';
import '../../data/models/specialist_profile.dart';
import '../../data/repositories/case_repository.dart';
import '../../services/srs_casebook_service.dart';
import '../../services/tts_service.dart';

final caseRepositoryProvider = Provider<CaseRepository>((ref) => CaseRepository());
final srsCasebookServiceProvider = ChangeNotifierProvider<SrsCasebookService>((ref) => SrsCasebookService());
final ttsServiceProvider = Provider<TtsService>((ref) => TtsService());

final investigationViewModelProvider = ChangeNotifierProvider<InvestigationViewModel>((ref) {
  final caseRepo = ref.watch(caseRepositoryProvider);
  final srsService = ref.watch(srsCasebookServiceProvider);
  final ttsService = ref.watch(ttsServiceProvider);
  return InvestigationViewModel(
    caseRepository: caseRepo,
    casebookService: srsService,
    ttsService: ttsService,
  );
});

class InvestigationViewModel extends ChangeNotifier {
  final CaseRepository caseRepository;
  final SrsCasebookService casebookService;
  final TtsService ttsService;

  CaseFile? _currentCase;
  CaseNode? _currentNode;
  SpecialistType _activeSpecialist = SpecialistType.CRYPTOGRAPHER;
  final Set<String> _solvedHotspotIds = {};
  bool _isLoading = false;
  bool _disposed = false;
  
  final Set<int> _unlockedActs = {1};

  InvestigationViewModel({
    required this.caseRepository,
    required this.casebookService,
    required this.ttsService,
  });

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

  bool isActUnlocked(int act) => _unlockedActs.contains(act);

  void unlockAct(int act) {
    _unlockedActs.add(act);
    notifyListeners();
  }
  
  void restoreFromBackup({
    required Set<int> unlockedActs,
    required Set<String> solvedHotspotIds,
    required SpecialistType activeSpecialist,
  }) {
    _unlockedActs.clear();
    _unlockedActs.addAll(unlockedActs);
    
    _solvedHotspotIds.clear();
    _solvedHotspotIds.addAll(solvedHotspotIds);
    
    _activeSpecialist = activeSpecialist;
    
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
    }

    // Register tokens in SRS Casebook
    for (final node in caseFile.nodes) {
      for (final hotspot in node.hotspots) {
        for (final token in hotspot.tokens) {
          casebookService.registerWord(
            wordId: token.id,
            th: token.th,
            confirmedEn: token.en,
          );
        }
      }
    }
    notifyListeners();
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
    
    if (_currentCase != null && _areAllCurrentCaseHotspotsSolved() && _currentCase!.act < 4) {
      unlockAct(_currentCase!.act + 1);
    }
    
    notifyListeners();
  }

  bool isHotspotSolved(String hotspotId) {
    return _solvedHotspotIds.contains(hotspotId);
  }
}
