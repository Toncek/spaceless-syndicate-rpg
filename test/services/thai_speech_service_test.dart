import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:spaceless_syndicate_rpg/services/tts_service.dart';
import 'package:spaceless_syndicate_rpg/services/thai_speech_service.dart';
import 'dart:async';

class MockAudioPlayer extends Mock implements AudioPlayer {}
class MockTtsService extends Mock implements TtsService {}

class FakeAssetSource extends Fake implements AssetSource {}

void main() {
  late ThaiSpeechService speechService;
  late MockAudioPlayer mockAudioPlayer;
  late MockTtsService mockTtsService;

  setUpAll(() {
    registerFallbackValue(FakeAssetSource());
  });

  setUp(() {
    mockAudioPlayer = MockAudioPlayer();
    mockTtsService = MockTtsService();

    when(() => mockAudioPlayer.stop()).thenAnswer((_) async => {});
    when(() => mockAudioPlayer.setPlaybackRate(any())).thenAnswer((_) async => {});
    when(() => mockAudioPlayer.play(any())).thenAnswer((_) async => {});
    
    when(() => mockTtsService.playNormal(any())).thenAnswer((_) async => {});
    when(() => mockTtsService.playForensicSlow(any())).thenAnswer((_) async => {});
    when(() => mockTtsService.stop()).thenAnswer((_) async => {});
    
    // Provide a default stream to prevent tests hanging when not explicitly set
    when(() => mockAudioPlayer.onPlayerComplete).thenAnswer((_) => Stream.empty());

    speechService = ThaiSpeechService(
      audioPlayer: mockAudioPlayer,
      ttsService: mockTtsService,
    );
  });

  group('ThaiSpeechService', () {
    test('plays audio asset with normal speed when assetPath is provided', () async {
      final controller = StreamController<void>();
      when(() => mockAudioPlayer.onPlayerComplete).thenAnswer((_) => controller.stream);

      bool completed = false;

      await speechService.playAudio(
        text: 'ทดสอบ',
        assetPath: 'audio/test.mp3',
        isSlow: false,
        onComplete: () {
          completed = true;
        },
      );

      verify(() => mockAudioPlayer.stop()).called(1);
      verify(() => mockAudioPlayer.setPlaybackRate(1.0)).called(1);
      verify(() => mockAudioPlayer.play(any())).called(1);
      verifyNever(() => mockTtsService.playNormal(any()));

      controller.add(null);
      await Future.delayed(Duration.zero); // Wait for microtask

      expect(completed, isTrue);

      await controller.close();
    });

    test('plays audio asset with slow speed when isSlow is true', () async {
      await speechService.playAudio(
        text: 'ทดสอบ',
        assetPath: 'audio/test.mp3',
        isSlow: true,
      );

      verify(() => mockAudioPlayer.setPlaybackRate(0.75)).called(1);
      verify(() => mockAudioPlayer.play(any())).called(1);
    });

    test('falls back to TTS playNormal when assetPath is null', () async {
      bool completed = false;

      await speechService.playAudio(
        text: 'ทดสอบ',
        assetPath: null,
        isSlow: false,
        onComplete: () {
          completed = true;
        },
      );

      verify(() => mockTtsService.playNormal('ทดสอบ')).called(1);
      verifyNever(() => mockAudioPlayer.play(any()));
      expect(completed, isTrue);
    });

    test('falls back to TTS playForensicSlow when assetPath is empty and isSlow is true', () async {
      await speechService.playAudio(
        text: 'ทดสอบ',
        assetPath: '',
        isSlow: true,
      );

      verify(() => mockTtsService.playForensicSlow('ทดสอบ')).called(1);
      verifyNever(() => mockAudioPlayer.play(any()));
    });

    test('falls back to TTS if playing audio asset fails', () async {
      when(() => mockAudioPlayer.play(any())).thenThrow(Exception('Audio failed'));

      await speechService.playAudio(
        text: 'ทดสอบ',
        assetPath: 'audio/test.mp3',
      );

      verify(() => mockAudioPlayer.play(any())).called(1);
      verify(() => mockTtsService.playNormal('ทดสอบ')).called(1);
    });

    test('stops both AudioPlayer and TtsService', () async {
      await speechService.stop();

      verify(() => mockAudioPlayer.stop()).called(1);
      verify(() => mockTtsService.stop()).called(1);
    });
  });
}
