import 'package:flutter/material.dart';
import 'package:social/widgets/video_player_widget.dart';

class VideoPlayerScreen extends StatelessWidget {
  final String videoUrl;

  const VideoPlayerScreen({super.key, required this.videoUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: VideoPlayerWidget(
          videoUrl: videoUrl,
          color: Colors.white,
          isLocal: false,
        ),
      ),
    );
  }
}