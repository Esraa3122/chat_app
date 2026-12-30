import 'package:flutter/material.dart';

String voiceTime(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

class VoiceWave extends StatelessWidget {
  final List<double> levels;
  final double progress;
  final Color color;
  const VoiceWave(
      {super.key,
      required this.levels,
      required this.progress,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, size) {
      final count = (size.maxWidth / 4).floor().clamp(1, 32);
      return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(count, (i) {
            final value = levels.isEmpty
                ? .12
                : levels[(i * levels.length / count).floor()];
            return Container(
                width: 2.4,
                height: 4 + value * 24,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: i < progress * count
                      ? color
                      : color.withValues(alpha: .35),
                ));
          }));
    });
  }
}
