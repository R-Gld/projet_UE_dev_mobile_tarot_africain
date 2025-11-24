import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final AudioPlayer _player = AudioPlayer();

  /// Joue un son depuis les assets
  /// [file] : nom du fichier son à jouer
  static Future<void> play(String file) async {
    if (_player.state == PlayerState.playing) { return; }
    await _player.play(
      AssetSource("sounds/$file"),
      volume: 1.0,
    );
  }

  static Future<void> playCard() => play('card.wav');
  static Future<void> playWin() => play('win.wav');
  static Future<void> playGameOver() => play('game-over.wav');
  static Future<void> playBid() => play('bid.wav');
}
