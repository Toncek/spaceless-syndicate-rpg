import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/services/ambient_sound_service.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:mocktail/mocktail.dart';

class MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  setUpAll(() {
    registerFallbackValue(ReleaseMode.loop);
    registerFallbackValue(AssetSource('dummy.mp3'));
  });

  group('AmbientSoundService', () {
    late MockAudioPlayer player1;
    late MockAudioPlayer player2;
    late AmbientSoundService service;

    setUp(() {
      player1 = MockAudioPlayer();
      player2 = MockAudioPlayer();
      
      when(() => player1.setReleaseMode(any())).thenAnswer((_) async {});
      when(() => player1.setVolume(any())).thenAnswer((_) async {});
      when(() => player1.play(any())).thenAnswer((_) async {});
      when(() => player1.stop()).thenAnswer((_) async {});
      when(() => player1.pause()).thenAnswer((_) async {});
      when(() => player1.resume()).thenAnswer((_) async {});
      when(() => player1.dispose()).thenAnswer((_) async {});

      when(() => player2.setReleaseMode(any())).thenAnswer((_) async {});
      when(() => player2.setVolume(any())).thenAnswer((_) async {});
      when(() => player2.play(any())).thenAnswer((_) async {});
      when(() => player2.stop()).thenAnswer((_) async {});
      when(() => player2.pause()).thenAnswer((_) async {});
      when(() => player2.resume()).thenAnswer((_) async {});
      when(() => player2.dispose()).thenAnswer((_) async {});

      service = AmbientSoundService(
        isTestMode: true,
        player1: player1,
        player2: player2,
      );
    });

    tearDown(() {
      service.dispose();
    });

    test('plays ambient sound on player1 first', () async {
      await service.playAmbient('test_track.mp3', crossfadeDuration: Duration.zero);

      verify(() => player1.setReleaseMode(ReleaseMode.loop)).called(1);
      verify(() => player1.setVolume(0.0)).called(1);
      verify(() => player1.play(any(that: isA<AssetSource>()))).called(1);
      
      // Because crossfade is zero, it should immediately set volume to 1.0
      verify(() => player1.setVolume(1.0)).called(1);
    });

    test('crossfades from player1 to player2', () async {
      // Start first track
      await service.playAmbient('track1.mp3', crossfadeDuration: Duration.zero);
      verify(() => player1.play(any())).called(1);
      
      // Start second track, should play on player2
      await service.playAmbient('track2.mp3', crossfadeDuration: const Duration(milliseconds: 100));
      
      verify(() => player2.setReleaseMode(ReleaseMode.loop)).called(1);
      verify(() => player2.setVolume(0.0)).called(1);
      verify(() => player2.play(any())).called(1);
      
      // Wait for crossfade to complete
      await Future.delayed(const Duration(milliseconds: 150));
      
      // Final volumes after crossfade
      verify(() => player2.setVolume(1.0)).called(greaterThanOrEqualTo(1));
      verify(() => player1.stop()).called(1);
    });

    test('mutes and restores on app lifecycle changes', () async {
      await service.playAmbient('track1.mp3', crossfadeDuration: Duration.zero);
      
      service.didChangeAppLifecycleState(AppLifecycleState.paused);
      verify(() => player1.pause()).called(1);
      verify(() => player2.pause()).called(1);

      service.didChangeAppLifecycleState(AppLifecycleState.resumed);
      verify(() => player1.resume()).called(1);
      // player2 was not fading, so it might not be resumed, but we can check active player
    });
    
    test('stops all sounds', () async {
      await service.playAmbient('track1.mp3', crossfadeDuration: Duration.zero);
      await service.stop();
      
      verify(() => player1.stop()).called(1);
      verify(() => player2.stop()).called(1);
    });
  });
}
