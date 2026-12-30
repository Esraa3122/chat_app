import 'package:flutter/material.dart';

String voiceTime(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

class VoiceWave extends StatelessWidget {
  final List<double> levels;
  final double progress;
  final Color color;
  final bool live;
  const VoiceWave(
      {super.key,
      required this.levels,
      required this.progress,
      required this.color,
      this.live = false});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, size) {
      final count = (size.maxWidth / 3.7).floor().clamp(0, 48);
      return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(count, (i) {
            final dots = live && i >= levels.length;
            final value = levels.isEmpty
                ? .12
                : levels[live
                    ? i.clamp(0, levels.length - 1)
                    : (i * levels.length / count).floor()];
            return Container(
                width: dots ? 1.4 : 2.2,
                height: dots ? 1.4 : 3 + value * 18,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: i < progress * count
                      ? color
                      : color.withValues(alpha: .78),
                ));
          }));
    });
  }
}
