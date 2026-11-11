import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CasebookWordEntry {
  final String wordId;
  final String th;
  final String confirmedEn;
  String playerHypothesis;
  double inkOpacity; // 0.2 (faded) to 1.0 (mastered)
  int srsInterval; // SRS interval counter in steps / days
  int repetitions;
  double easeFactor;
  int consultationCount;
  bool peekedDuringInterrogation;
  DateTime? lastReviewedAt;

  CasebookWordEntry({
    required this.wordId,
    required this.th,
    required this.confirmedEn,
    this.playerHypothesis = '',
    this.inkOpacity = 0.4,
    this.srsInterval = 1,
    this.repetitions = 0,
    this.easeFactor = 2.0,
    this.consultationCount = 0,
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
      'repetitions': repetitions,
      'easeFactor': easeFactor,
      'consultationCount': consultationCount,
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
      repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
      easeFactor: (json['easeFactor'] as num?)?.toDouble() ?? 2.0,
      consultationCount: (json['consultationCount'] as num?)?.toInt() ?? 0,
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
  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('casebook_entries');
    if (data != null) {
      try {
        final decoded = jsonDecode(data) as Map<String, dynamic>;
        _entries.clear();
        for (final entry in decoded.entries) {
          _entries[entry.key] = CasebookWordEntry.fromJson(entry.value as Map<String, dynamic>);
        }
        notifyListeners();
      } catch (e) {
        debugPrint('Error loading casebook: $e');
      }
    }
  }

  Future<void> saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _entries.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString('casebook_entries', jsonEncode(data));
  }

  void _notifyAndSave() {
    notifyListeners();
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      saveToPrefs();
    }
  }

  void restoreFromBackup(List<CasebookWordEntry> backupEntries) {
    _entries.clear();
    for (final entry in backupEntries) {
      _entries[entry.wordId] = entry;
    }
    _notifyAndSave();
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
      _notifyAndSave();
    }
  }

  /// Updates player's self-formulated hypothesis for what the word means.
  void updateHypothesis(String wordId, String hypothesis) {
    final entry = _entries[wordId];
    if (entry != null) {
      entry.playerHypothesis = hypothesis;
      _notifyAndSave();
    }
  }

  /// Correct recall without peeking strengthens memory ink and calculates next SM-2 interval.
  void recordRecallWithoutPeeking(String wordId) {
    final entry = _entries[wordId];
    if (entry != null) {
      // Quality score (0-5). We assume correct recall without peeking is quality 4 or 5.
      int quality = 4;

      entry.srsInterval = (entry.srsInterval * entry.easeFactor).round();

      entry.repetitions++;
      entry.easeFactor = entry.easeFactor + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
      if (entry.easeFactor < 1.3) {
        entry.easeFactor = 1.3;
      }

      entry.inkOpacity = (entry.inkOpacity + 0.25).clamp(0.2, 1.0);
      entry.peekedDuringInterrogation = false;
      entry.lastReviewedAt = DateTime.now();
      _notifyAndSave();
    }
  }

  /// Consulting the Casebook mid-interrogation schedules near-term practice (`srsInterval = 1`)
  /// and queues a Street Interception review without destroying accumulated mastery
  /// (`repetitions`, `easeFactor`, and `inkOpacity` are preserved).
  void recordCasebookPeek(String wordId, {bool isInterrogationActive = true}) {
    final entry = _entries[wordId];
    if (entry != null) {
      entry.consultationCount++;
      entry.lastReviewedAt = DateTime.now();
      if (isInterrogationActive) {
        entry.srsInterval = 1;
        entry.peekedDuringInterrogation = true;
        _hasPendingStreetInterception = true;
      }
      _notifyAndSave();
    }
  }

  /// Non-destructive vocabulary lookup / hint consultation outside high-stakes interrogation.
  /// Tracks `consultationCount` and optionally schedules next-step practice without
  /// reducing `inkOpacity`, `repetitions`, or `easeFactor` and without triggering
  /// a Street Interception penalty.
  void recordHelpfulLookup(String wordId, {bool schedulePractice = false}) {
    final entry = _entries[wordId];
    if (entry != null) {
      entry.consultationCount++;
      entry.lastReviewedAt = DateTime.now();
      if (schedulePractice && entry.srsInterval > 1) {
        entry.srsInterval = 1;
      }
      _notifyAndSave();
    }
  }

  /// Clears the street interception alert after the encounter is completed or avoided.
  void clearStreetInterception() {
    _hasPendingStreetInterception = false;
    for (final entry in _entries.values) {
      entry.peekedDuringInterrogation = false;
    }
    _notifyAndSave();
  }
}
