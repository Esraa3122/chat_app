part of 'voice_cubit.dart';

enum VoicePhase {
  idle,
  starting,
  recording,
  stopping,
  preview,
  uploading,
  sending
}

class VoiceState {
  final VoicePhase phase;
  final int seconds;
  final List<double> levels;
  final double progress;
  final String? error;
  const VoiceState(this.phase,
      {this.seconds = 0,
      this.levels = const [],
      this.progress = 0,
      this.error});
}
