import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class AudioController extends ChangeNotifier {
  final AudioPlayer player = AudioPlayer();

  Duration position = Duration.zero;
  Duration duration = Duration.zero;

  bool playing = false;
  bool buffering = false;

  Future<void> init(String url) async {
    try {
      duration = await player.setUrl(url) ?? Duration.zero;

      /// position updates
      player.positionStream.listen((p) {
        position = p;
        notifyListeners();
      });

      /// duration updates
      player.durationStream.listen((d) {
        if (d != null) {
          duration = d;
          notifyListeners();
        }
      });

      /// state updates
      player.playerStateStream.listen((state) async {
  playing = state.playing;

  buffering = state.processingState == ProcessingState.buffering ||
      state.processingState == ProcessingState.loading;

  /// FIX: reset player when audio finishes
  if (state.processingState == ProcessingState.completed) {
    await player.seek(Duration.zero);
    await player.pause();

    playing = false;
    position = Duration.zero;
  }

  notifyListeners();
});
    } catch (e) {
      debugPrint("Audio load error: $e");
    }
  }

  Future<void> toggle() async {
  if (buffering) return;

  if (player.playing) {
    await player.pause();
  } else {
    /// restart if finished
    if (position >= duration) {
      await player.seek(Duration.zero);
    }

    await player.play();
  }
}

  Future<void> seek(double value) async {
    if (duration == Duration.zero) return;

    final newPos = Duration(
      milliseconds: (duration.inMilliseconds * value).toInt(),
    );

    await player.seek(newPos);
  }

  void disposePlayer() {
    player.dispose();
  }
}