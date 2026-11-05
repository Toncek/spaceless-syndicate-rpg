import 'package:flutter/foundation.dart';

class CasebookWordEntry {
  final String wordId;
  final String th;
  final String confirmedEn;
  String playerHypothesis;
  double inkOpacity; // 0.2 (faded) to 1.0 (mastered)
  int srsInterval; // SRS interval counter in steps / days
  bool peekedDuringInterrogation;
  DateTime? lastReviewedAt;

  CasebookWordEntry({
    required this.wordId,
    required this.th,
    required this.confirmedEn,
    this.playerHypothesis = '',
    this.inkOpacity = 0.4,
    this.srsInterval = 1,
    this.peekedDuringInterrogation = false,
    this.lastReviewedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'wordId': wordId,
      'th': th,
      'confirmedEn': confirmedEn,
      'playerHypothesis': playerHypothesis,
      'inkOpacity': inkOpacity,
      'srsInterval': srsInterval,
      'peekedDuringInterrogation': peekedDuringInterrogation,
      'lastReviewedAt': lastReviewedAt?.toIso8601String(),
    };
  }

  factory CasebookWordEntry.fromJson(Map<String, dynamic> json) {
    return CasebookWordEntry(
      wordId: (json['wordId'] ?? '').toString(),
      th: (json['th'] ?? '').toString(),
      confirmedEn: (json['confirmedEn'] ?? '').toString(),
      playerHypothesis: (json['playerHypothesis'] ?? '').toString(),
      inkOpacity: (json['inkOpacity'] as num?)?.toDouble() ?? 0.4,
      srsInterval: (json['srsInterval'] as num?)?.toInt() ?? 1,
      peekedDuringInterrogation: json['peekedDuringInterrogation'] as bool? ?? false,
      lastReviewedAt: json['lastReviewedAt'] != null
          ? DateTime.tryParse(json['lastReviewedAt'].toString())
          : null,
    );
  }
}

class SrsCasebookService extends ChangeNotifier {
  final Map<String, CasebookWordEntry> _entries = {};
  bool _hasPendingStreetInterception = false;

  bool get hasPendingStreetInterception => _hasPendingStreetInterception;
  List<CasebookWordEntry> get allWords => _entries.values.toList();

  /// Returns words that have decayed in memory or were peeked during active dialogue.
  List<CasebookWordEntry> get decayedOrPeekedWords {
    return _entries.values
        .where((w) => w.inkOpacity < 0.6 || w.srsInterval <= 1 || w.peekedDuringInterrogation)
        .toList();
  }

  CasebookWordEntry? getEntry(String wordId) => _entries[wordId];
  
  /// Restores casebook entries from a cloud backup
  void restoreFromBackup(List<CasebookWordEntry> backupEntries) {
    _entries.clear();
    for (final entry in backupEntries) {
      _entries[entry.wordId] = entry;
    }
    notifyListeners();
  }

  /// Registers or discovers a new Thai word in the Casebook.
  void registerWord({
    required String wordId,
    required String th,
    required String confirmedEn,
    double initialOpacity = 0.4,
  }) {
    if (!_entries.containsKey(wordId)) {
      _entries[wordId] = CasebookWordEntry(
        wordId: wordId,
        th: th,
        confirmedEn: confirmedEn,
        inkOpacity: initialOpacity.clamp(0.2, 1.0),
        srsInterval: 1,
      );
      notifyListeners();
    }
  }

  /// Updates player's self-formulated hypothesis for what the word means.
  void updateHypothesis(String wordId, String hypothesis) {
    final entry = _entries[wordId];
    if (entry != null) {
      entry.playerHypothesis = hypothesis;
      notifyListeners();
    }
  }

  /// Correct recall without peeking strengthens memory ink and doubles interval.
  void recordRecallWithoutPeeking(String wordId) {
    final entry = _entries[wordId];
    if (entry != null) {
      entry.inkOpacity = (entry.inkOpacity + 0.25).clamp(0.2, 1.0);
      entry.srsInterval = entry.srsInterval * 2;
      entry.peekedDuringInterrogation = false;
      entry.lastReviewedAt = DateTime.now();
      notifyListeners();
    }
  }

  /// Opening the Casebook to peek at notes mid-interrogation triggers syndicate suspicion.
  void recordCasebookPeek(String wordId, {bool isInterrogationActive = true}) {
    final entry = _entries[wordId];
    if (entry != null) {
      if (isInterrogationActive) {
        entry.srsInterval = 1;
        entry.inkOpacity = (entry.inkOpacity - 0.2).clamp(0.2, 1.0);
        entry.peekedDuringInterrogation = true;
        _hasPendingStreetInterception = true;
      }
      notifyListeners();
    }
  }

  /// Clears the street interception alert after the encounter is completed or avoided.
  void clearStreetInterception() {
    _hasPendingStreetInterception = false;
    for (final entry in _entries.values) {
      entry.peekedDuringInterrogation = false;
    }
    notifyListeners();
  }
}
