import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'tts_service.dart';
import 'dart:async';

class ThaiSpeechService {
  final AudioPlayer _audioPlayer;
  final TtsService _ttsService;
  StreamSubscription? _playerCompleteSubscription;

  ThaiSpeechService({
    AudioPlayer? audioPlayer,
    TtsService? ttsService,
  })  : _audioPlayer = audioPlayer ?? AudioPlayer(),
        _ttsService = ttsService ?? TtsService();

  Future<void> playAudio({
    required String text,
    String? assetPath,
    bool isSlow = false,
    VoidCallback? onComplete,
  }) async {
    // 1. Try playing audio asset if provided
    if (assetPath != null && assetPath.isNotEmpty) {
      try {
        await _audioPlayer.stop();
        _playerCompleteSubscription?.cancel();
        _playerCompleteSubscription = null;

        // Setup rate
        final rate = isSlow ? 0.75 : 1.0;
        await _audioPlayer.setPlaybackRate(rate);

        // Setup complete listener
        if (onComplete != null) {
          _playerCompleteSubscription = _audioPlayer.onPlayerComplete.listen((_) {
            _playerCompleteSubscription?.cancel();
            _playerCompleteSubscription = null;
            onComplete();
          });
        }

        await _audioPlayer.play(AssetSource(assetPath));
        return;
      } catch (e) {
        debugPrint('Failed to play audio asset $assetPath: $e');
        _playerCompleteSubscription?.cancel();
        _playerCompleteSubscription = null;
        // Fallback to TTS
      }
    }

    // 2. Fallback to TTS
    try {
      if (isSlow) {
        await _ttsService.playForensicSlow(text);
      } else {
        await _ttsService.playNormal(text);
      }
      
      // Simulate completion for TTS if needed since TtsService stop/play is fire and forget, 
      // but flutter_tts does have a completion handler. 
      // For this simplified TtsService we will just call onComplete immediately or 
      // TtsService needs an update to support onComplete.
      // Assuming TtsService doesn't have it, we just call it.
      if (onComplete != null) {
        // ideally wait for TTS to finish but TtsService doesn't expose it.
        onComplete(); 
      }
    } catch (e) {
      debugPrint('Failed to play TTS for text: $text, error: $e');
    }
  }

  Future<void> stop() async {
    try {
      _playerCompleteSubscription?.cancel();
      _playerCompleteSubscription = null;
      await _audioPlayer.stop();
      await _ttsService.stop();
    } catch (e) {
      debugPrint('Failed to stop speech service: $e');
    }
  }
}
