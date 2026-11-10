import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

/// Service to handle ambient sound playback (market bustle, rain, neon transit hum).
/// Provides crossfade transitions between scenes and manages lifecycle states.
class AmbientSoundService with WidgetsBindingObserver {
  /// We use two players to crossfade between two tracks.
  final AudioPlayer _player1;
  final AudioPlayer _player2;

  AudioPlayer? _activePlayer;
  AudioPlayer? _fadingPlayer;
  
  String? _currentTrackPath;
  Timer? _crossfadeTimer;
  
  bool _isPausedByLifecycle = false;
  double _currentMaxVolume = 1.0;
  
  /// Testing override
  final bool _isTestMode;

  AmbientSoundService({
    bool isTestMode = false,
    AudioPlayer? player1,
    AudioPlayer? player2,
  })  : _isTestMode = isTestMode,
        _player1 = player1 ?? AudioPlayer(),
        _player2 = player2 ?? AudioPlayer() {
    if (!_isTestMode) {
      WidgetsBinding.instance.addObserver(this);
    }
  }

  /// Sets the volume of the ambient sound (0.0 to 1.0)
  void setVolume(double volume) {
    _currentMaxVolume = volume.clamp(0.0, 1.0);
    _activePlayer?.setVolume(_currentMaxVolume);
  }
  
  /// Plays a new ambient track. Crossfades if another track is currently playing.
  Future<void> playAmbient(String trackPath, {Duration crossfadeDuration = const Duration(seconds: 2)}) async {
    if (_currentTrackPath == trackPath) {
      return; // Already playing this track
    }
    
    _currentTrackPath = trackPath;
    _crossfadeTimer?.cancel();
    
    final newActivePlayer = (_activePlayer == _player1) ? _player2 : _player1;
    _fadingPlayer = _activePlayer;
    _activePlayer = newActivePlayer;
    
    // Setup new player
    await _activePlayer?.setReleaseMode(ReleaseMode.loop);
    await _activePlayer?.setVolume(0.0);
    await _activePlayer?.play(AssetSource(trackPath));
    
    _startCrossfade(crossfadeDuration);
  }
  
  void _startCrossfade(Duration duration) {
    if (duration == Duration.zero) {
      _activePlayer?.setVolume(_currentMaxVolume);
      _fadingPlayer?.stop();
      return;
    }
    
    final stepDuration = const Duration(milliseconds: 50);
    final steps = duration.inMilliseconds ~/ stepDuration.inMilliseconds;
    if (steps <= 0) {
      _activePlayer?.setVolume(_currentMaxVolume);
      _fadingPlayer?.stop();
      return;
    }
    
    int currentStep = 0;
    
    _crossfadeTimer = Timer.periodic(stepDuration, (timer) {
      currentStep++;
      final progress = currentStep / steps;
      
      final fadeInVolume = progress * _currentMaxVolume;
      final fadeOutVolume = (1.0 - progress) * _currentMaxVolume;
      
      _activePlayer?.setVolume(fadeInVolume);
      _fadingPlayer?.setVolume(fadeOutVolume);
      
      if (currentStep >= steps) {
        timer.cancel();
        _fadingPlayer?.stop();
        _fadingPlayer = null;
      }
    });
  }

  /// Stops all ambient sound
  Future<void> stop() async {
    _currentTrackPath = null;
    _crossfadeTimer?.cancel();
    await _player1.stop();
    await _player2.stop();
    _activePlayer = null;
    _fadingPlayer = null;
  }
  
  /// Disposes resources
  void dispose() {
    if (!_isTestMode) {
      WidgetsBinding.instance.removeObserver(this);
    }
    _crossfadeTimer?.cancel();
    _player1.dispose();
    _player2.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.hidden) {
      if (!_isPausedByLifecycle) {
        _isPausedByLifecycle = true;
        _crossfadeTimer?.cancel();
        _player1.pause();
        _player2.pause();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_isPausedByLifecycle) {
        _isPausedByLifecycle = false;
        if (_activePlayer != null) {
          _activePlayer!.resume();
        }
        if (_fadingPlayer != null) {
          _fadingPlayer!.resume();
          // Ideally we'd resume the crossfade, but for simplicity, we just snap or let the volume be what it was
        }
      }
    }
  }
}
