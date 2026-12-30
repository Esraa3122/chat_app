import 'dart:async';
import 'dart:io';

import 'package:chat_app/core/services/cloudinary_service.dart';
import 'package:chat_app/features/message/data/data_sources/voice_recorder.dart';
import 'package:chat_app/features/message/domain/entities/voice_note.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'voice_state.dart';

class VoiceCubit extends Cubit<VoiceState> {
  final VoiceRecorder recorder;
  final CloudinaryService media;
  final _clock = Stopwatch();
  Timer? _timer;
  StreamSubscription<double>? _meter;
  final List<double> _levels = [];
  File? draft;
  String? _url;
  CancelToken? _token;
  bool _cancelled = false;
  bool _closing = false;
  Future<void>? _pendingStart;

  VoiceCubit(this.media, this.recorder)
      : super(const VoiceState(VoicePhase.idle));

  bool get _active => !_closing && !isClosed;

  Future<void> start() async {
    if (!_active || state.phase != VoicePhase.idle) return;
    _cancelled = false;
    emit(const VoiceState(VoicePhase.starting));
    _pendingStart = _start();
    await _pendingStart;
  }

  Future<void> _start() async {
    try {
      if (!await recorder.hasPermission()) {
        if (_active) {
          emit(const VoiceState(VoicePhase.idle, error: 'voice_permission'));
        }
        return;
      }
      if (!_active || _cancelled) return;
      await recorder.start();
      if (!_active || _cancelled) return;
      _clock
        ..reset()
        ..start();
      _levels.clear();
      _tick();
      _meter = recorder.levels.listen((v) {
        if (_levels.length == 32) _levels.removeAt(0);
        _levels.add(v);
      }, onError: (Object _) {});
      _timer =
          Timer.periodic(const Duration(milliseconds: 120), (_) => _tick());
    } catch (_) {
      if (_active) await _reset('voice_failed');
    } finally {
      if (_active && _cancelled) await _reset();
    }
  }

  void _tick() {
    if (!_active) return;
    if (_clock.elapsed.inSeconds >= VoiceNote.maxSeconds) {
      unawaited(finish());
      return;
    }
    emit(VoiceState(VoicePhase.recording,
        seconds: _clock.elapsed.inSeconds, levels: List.unmodifiable(_levels)));
  }

  void _stopMeter() {
    _clock.stop();
    _timer?.cancel();
    _meter?.cancel();
    _meter = null;
  }

  Future<void> finish() async {
    if (!_active) return;
    if (state.phase == VoicePhase.starting) {
      _cancelled = true;
      return;
    }
    if (state.phase != VoicePhase.recording) return;
    _stopMeter();
    emit(const VoiceState(VoicePhase.stopping));
    try {
      draft = await recorder.finish();
      if (!_active) return;
      if (draft == null ||
          _clock.elapsedMilliseconds < 500 ||
          !await draft!.exists()) {
        await _reset('voice_short');
        return;
      }
      _preview();
    } catch (_) {
      if (_active) await _reset('voice_failed');
    }
  }

  void _preview([String? error]) {
    if (_active) {
      emit(VoiceState(VoicePhase.preview,
          error: error,
          seconds: (_clock.elapsedMilliseconds / 1000)
              .ceil()
              .clamp(1, VoiceNote.maxSeconds),
          levels: List.unmodifiable(_levels)));
    }
  }

  Future<void> cancel() async {
    if (!_active) return;
    if (state.phase == VoicePhase.starting) {
      _cancelled = true;
      return;
    }
    if (state.phase == VoicePhase.recording ||
        state.phase == VoicePhase.preview) {
      await _reset();
    }
  }

  Future<void> _reset([String? error]) async {
    _stopMeter();
    if (_active) emit(const VoiceState(VoicePhase.stopping));
    draft = null;
    _url = null;
    await recorder.clear();
    if (_active) emit(VoiceState(VoicePhase.idle, error: error));
  }

  Future<void> send(Future<void> Function(String payload) sendMessage) async {
    if (!_active || state.phase != VoicePhase.preview || draft == null) return;
    final preview = state;
    try {
      emit(const VoiceState(VoicePhase.uploading));
      _token = CancelToken();
      _url ??= await media.upload(draft!, audio: true, cancelToken: _token,
          onProgress: (done, total) {
        if (_active && total > 0 && state.phase == VoicePhase.uploading) {
          emit(VoiceState(VoicePhase.uploading, progress: done / total));
        }
      });
      if (!_active) return;
      emit(const VoiceState(VoicePhase.sending));
      await sendMessage(
          VoiceNote(_url!, preview.seconds, preview.levels).encode());
      if (_active) await _reset();
    } on UploadFailure catch (e) {
      _preview(e.key);
    } catch (_) {
      _preview(_url == null ? 'media_failed' : 'voice_send_failed');
    }
  }

  @override
  Future<void> close() async {
    _closing = true;
    _stopMeter();
    _token?.cancel();
    await _pendingStart;
    await recorder.dispose();
    return super.close();
  }
}
