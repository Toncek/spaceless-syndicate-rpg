import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/story_state_models.dart';

class StoryProgressRepository {
  static const String storageKey = 'story_progress_state_v2';

  StoryState _cachedState;

  StoryProgressRepository({StoryState? initialState})
      : _cachedState = initialState ?? StoryState.initial();

  StoryState get currentState => _cachedState;

  /// Loads `StoryState` from `SharedPreferences`.
  /// If no saved state exists yet, or if stored data is corrupt, preserves `_cachedState`
  /// without wiping valid local data.
  Future<StoryState> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(storageKey);
      if (rawJson == null || rawJson.trim().isEmpty) {
        return _cachedState;
      }
      final parsed = tryParseStoryStateJson(rawJson);
      if (parsed != null) {
        _cachedState = parsed;
      }
      return _cachedState;
    } catch (e) {
      debugPrint('StoryProgressRepository.load error: $e');
      return _cachedState;
    }
  }

  /// Persists `state` to `SharedPreferences` and updates the in-memory cache.
  Future<void> save(StoryState state) async {
    _cachedState = state;
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_cachedState.toJson());
      await prefs.setString(storageKey, encoded);
    } catch (e) {
      debugPrint('StoryProgressRepository.save error: $e');
    }
  }

  /// Attempts to import a raw JSON string into `StoryState` and persist it.
  /// Returns `false` if the input is corrupt or invalid, leaving existing valid state intact.
  Future<bool> importRawJsonSafely(String rawJson) async {
    final parsed = tryParseStoryStateJson(rawJson);
    if (parsed == null) {
      return false;
    }
    await save(parsed);
    return true;
  }

  static StoryState? tryParseStoryStateJson(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return StoryState.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }
}
