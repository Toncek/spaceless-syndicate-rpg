import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts;
  bool _initialized = false;

  TtsService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  Future<void> _init() async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('th-TH');
      await _tts.setPitch(1.0);
      _initialized = true;
    } catch (e) {
      debugPrint('TTS init error (mock or unsupported platform): $e');
    }
  }

  /// Normal Thai speech rate (0.7x)
  Future<void> playNormal(String text) async {
    try {
      await _init();
      await _tts.stop();
      await _tts.setSpeechRate(0.7);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS playNormal error: $e');
    }
  }

  /// Forensic slow Thai speech rate (0.35x) for tonal and syllable inspection
  Future<void> playForensicSlow(String text) async {
    try {
      await _init();
      await _tts.stop();
      await _tts.setSpeechRate(0.35);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS playForensicSlow error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('TTS stop error: $e');
    }
  }
}
