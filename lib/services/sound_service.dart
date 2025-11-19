import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> play(String file) async {
    await _player.play(
      AssetSource("assets/sounds/$file"),
      volume: 1.0,
    );
  }

  static Future<void> playCard() => play('card.wav');
  static Future<void> playWin() => play('win.wav');
  static Future<void> playGameOver() => play('game-over.mp3');
  static Future<void> playBid() => play('bid.mp3');
}
