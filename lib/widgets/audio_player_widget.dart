import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:social/providers/audioController.dart';
import 'package:social/widgets/audio_waveform_progress.dart';

class AudioPlayerWidget extends StatefulWidget {
  const AudioPlayerWidget({
    super.key,
    required this.audioUrl,
    required this.color,
  });

  final String audioUrl;
  final Color color;

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final controller = AudioController();

  @override
  void initState() {
    super.initState();
    controller.init(widget.audioUrl);
  }




  @override
  void dispose() {
    controller.disposePlayer();
    super.dispose();
  }

  String format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final progress = controller.duration.inMilliseconds == 0
            ? 0.0
            : controller.position.inMilliseconds /
                controller.duration.inMilliseconds;

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              /// Play button
              GestureDetector(
                onTap: controller.toggle,
                child: Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color,
                  ),
                child: controller.buffering
    ? const SizedBox(
        height: 18,
        width: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      )
    : Icon(
        controller.playing ? Icons.pause : Icons.play_arrow,
        size: 20,
        color: Colors.white,
      ),
                ),
              ),

              const SizedBox(width: 10),

              /// Waveform
             Expanded(
  child: LayoutBuilder(
    builder: (context, constraints) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (details) {
          final dx = details.localPosition.dx;
          final percent = dx / constraints.maxWidth;
          controller.seek(percent.clamp(0, 1));
        },
        child: WaveformProgress(
          progress: progress.clamp(0, 1),
          color: widget.color,
        ),
      );
    },
  ),
),

              const SizedBox(width: 8),

              /// Time
              Text(
                format(controller.position),
                style: TextStyle(
                  fontSize: 12,
                  color: widget.color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}