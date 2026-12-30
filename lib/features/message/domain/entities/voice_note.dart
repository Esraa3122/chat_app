import 'dart:convert';

import 'package:chat_app/core/services/cloudinary_service.dart';

class VoiceNote {
  final String url;
  final int seconds;
  final List<double> levels;
  const VoiceNote(this.url, this.seconds, this.levels);
  static const maxSeconds = 120;
  String encode() => jsonEncode({
        'url': url,
        'seconds': seconds,
        'levels':
            levels.take(32).map((e) => (e.clamp(0, 1) * 100).round()).toList(),
      });

  static VoiceNote? parse(String message) {
    if (message.length > 4096) return null;
    try {
      final data = jsonDecode(message);
      if (data is! Map) return null;
      final url = data['url'];
      final duration = data['seconds'];
      final samples = data['levels'];
      if (url is! String ||
          !CloudinaryService.validUrl(url, audio: true) ||
          duration is! int ||
          duration < 1 ||
          duration > maxSeconds ||
          samples is! List ||
          samples.length > 32) {
        return null;
      }
      return VoiceNote(url, duration, [
        for (final n in samples)
          if (n is int) n.clamp(0, 100) / 100
      ]);
    } on FormatException {
      return null;
    }
  }
}
