import 'package:flutter/material.dart';

class StoryConstants {
  // Each first color is also a fallback for older app versions.
  static const gradients = <int, List<int>>{
    0xff122b67: [0xff122b67, 0xff274db0, 0xff067788],
    0xff311755: [0xff311755, 0xff6e32a1, 0xffab3177],
    0xff771b4f: [0xff771b4f, 0xffa32c50, 0xffb44b32],
    0xff013a49: [0xff013a49, 0xff036263, 0xff177154],
    0xff17172d: [0xff17172d, 0xff343369, 0xff633a84],
    0xff502139: [0xff502139, 0xff834234, 0xff985321],
    0xffffcfbc: [0xffffcfbc, 0xfff8bde3, 0xffc2bbfe],
    0xffb6ede2: [0xffb6ede2, 0xffbce5ff, 0xffcfc4ff],
    0xffffe8ab: [0xffffe8ab, 0xffffc797, 0xffffabb5],
    0xffd4eaa4: [0xffd4eaa4, 0xfface3ca, 0xff8bdada],
    0xffe1d4ff: [0xffe1d4ff, 0xffc1bdff, 0xff9ec8ff],
    0xff101923: [0xff101923, 0xff202f44, 0xff435268],
  };

  static LinearGradient? gradient(List<int> stops) => stops.length < 2
      ? null
      : LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: stops.map(Color.new).toList());

  static Color ink(int fallback, List<int> stops) {
    final middle = stops.isEmpty ? fallback : stops[stops.length ~/ 2];
    return Color(middle).computeLuminance() > .35
        ? const Color(0xff18213a)
        : Colors.white;
  }

  static const shade = BoxDecoration(
      gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
        Color(0x99000000),
        Colors.transparent,
        Colors.transparent,
        Color(0x99000000)
      ],
          stops: [
        0,
        .22,
        .75,
        1
      ]));
}
