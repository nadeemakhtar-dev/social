import 'package:flutter/material.dart';

class WaveformProgress extends StatelessWidget {
  final double progress;
  final Color color;

  const WaveformProgress({
    super.key,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    const bars = 40;

    return Row(
      children: List.generate(bars, (index) {
        final played = index / bars < progress;

        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 1),
            height: 4 + (index % 5) * 3,
            decoration: BoxDecoration(
              color: played ? color : color.withOpacity(.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}