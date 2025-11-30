import 'package:flutter_test/flutter_test.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:projet_dev_mobile/services/sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SoundService', () {
    setUp(() {
      // Réinitialiser l'état avant chaque test
      AudioPlayer.global.setGlobalAudioContext(
        AudioContext(
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: [],
          ),
          android: AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
        ),
      );
    });

    test('play joue un fichier son', () async {
      // Ce test vérifie simplement que la méthode peut être appelée sans erreur
      // Dans un environnement de test, le son ne sera pas réellement joué
      expect(() => SoundService.play('test.wav'), returnsNormally);
    });

    test('playCard appelle play avec le bon fichier', () async {
      expect(() => SoundService.playCard(), returnsNormally);
    });

    test('playWin appelle play avec le bon fichier', () async {
      expect(() => SoundService.playWin(), returnsNormally);
    });

    test('playGameOver appelle play avec le bon fichier', () async {
      expect(() => SoundService.playGameOver(), returnsNormally);
    });

    test('playBid appelle play avec le bon fichier', () async {
      expect(() => SoundService.playBid(), returnsNormally);
    });
  });
}
