import 'package:just_audio/just_audio.dart';

class GlobalAudioController {

  static AudioPlayer? _currentPlayer;

  static Future<void> play(AudioPlayer player) async {

    if (_currentPlayer != null &&
        _currentPlayer != player) {

      await _currentPlayer!.pause();
    }

    _currentPlayer = player;

    await player.play();
  }
}