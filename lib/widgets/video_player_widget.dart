import 'package:flutter/material.dart';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerWidget extends StatefulWidget {
  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    required this.color,
    required this.isLocal
  });

  final String videoUrl;
  final Color color;
  final bool isLocal;

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {

  late final CachedVideoPlayerPlus _player;

  @override
  void initState() {
    super.initState();

    _player = CachedVideoPlayerPlus.networkUrl(
      Uri.parse(widget.videoUrl), // ✅ use passed URL
      invalidateCacheIfOlderThan: const Duration(minutes: 69),
    );

    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    await _player.initialize();

    if (!mounted) return;

    await _player.controller.setLooping(true);

    setState(() {});
  }

  void _togglePlayPause() {
    final controller = _player.controller;

    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }

    setState(() {});
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    if (!_player.isInitialized) {
      return  Center(
        child: LoadingAnimationWidget.staggeredDotsWave(
          color: Colors.white54,
          size: 20,
        ),
      );
    }

    final controller = _player.controller;

    return AspectRatio(
      aspectRatio: controller.value.aspectRatio, // ✅ dynamic ratio
      child: Stack(
        alignment: Alignment.center,
        children: [

          /// Actual Video
          VideoPlayer(controller),

          /// Play / Pause Overlay
          GestureDetector(
            onTap: _togglePlayPause,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: controller.value.isPlaying ? 0 : 1,
              child: Icon(
                controller.value.isPlaying
                    ? Icons.pause_circle
                    : Icons.play_circle,
                size: 70,
                color: widget.color.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}