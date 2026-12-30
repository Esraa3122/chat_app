import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class VoiceRecorder {
  late final _recorder = AudioRecorder();
  File? file;
  bool _used = false;

  Future<bool> hasPermission() async {
    _used = true;
    return _recorder.hasPermission();
  }

  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    file =
        File('${dir.path}/echat-${DateTime.now().microsecondsSinceEpoch}.m4a');
    await _recorder.start(
      const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 44100,
          numChannels: 1),
      path: file!.path,
    );
  }

  Stream<double> get levels => _recorder
      .onAmplitudeChanged(const Duration(milliseconds: 110))
      .map((a) => ((a.current + 50) / 50).clamp(.04, 1.0).toDouble());

  Future<File?> finish() async {
    final path = await _recorder.stop();
    return path == null ? null : File(path);
  }

  Future<void> clear() async {
    final previous = file;
    file = null;
    try {
      if (_used && await _recorder.isRecording()) await _recorder.cancel();
    } catch (_) {
      // An interrupted recording can already be closed by Android.
    }
    if (previous != null) {
      try {
        if (await previous.exists()) await previous.delete();
      } on FileSystemException {
        // The OS can also clear temporary files.
      }
    }
  }

  Future<void> dispose() async {
    await clear();
    if (_used) await _recorder.dispose();
  }
}
