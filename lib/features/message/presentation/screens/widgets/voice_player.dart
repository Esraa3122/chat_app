import 'dart:async';

import 'package:chat_app/features/message/presentation/screens/widgets/voice_wave.dart';
import 'package:easy_localization/easy_localization.dart'
    show StringTranslateExtension;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class VoicePlayer extends StatefulWidget {
  static void stopPlayback() => _VoicePlayerState.pauseCurrent();
  final String source;
  final int seconds;
  final List<double> levels;
  final bool local;
  final Color color;

  const VoicePlayer(
      {super.key,
      required this.source,
      required this.seconds,
      required this.levels,
      required this.color,
      this.local = false});

  @override
  State<VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends State<VoicePlayer> with WidgetsBindingObserver {
  static _VoicePlayerState? _active;
  AudioPlayer? _player;
  StreamSubscription<Duration>? _position;
  StreamSubscription<PlayerState>? _status;
  StreamSubscription<PlayerException>? _errors;
  bool _loading = false, _playing = false, _failed = false;
  Duration _elapsed = Duration.zero;
  double _speed = 1;
  Duration get _duration =>
      _player?.duration ?? Duration(seconds: widget.seconds);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) pause();
  }

  static void pauseCurrent() => _active?.pause();

  void pause() {
    if (_active == this) _active = null;
    _player?.pause();
  }

  void _fail() {
    if (!mounted) return;
    pause();
    setState(() {
      _failed = true;
      _loading = false;
      _playing = false;
    });
  }

  Future<void> _toggle() async {
    if (_loading) return;
    if (_playing) {
      pause();
      return;
    }
    _active?.pause();
    _active = this;
    setState(() => _loading = true);
    try {
      final player = _player ??= AudioPlayer();
      _position ??= player.positionStream.listen((position) {
        if (mounted) setState(() => _elapsed = position);
      });
      _status ??= player.playerStateStream.listen((status) {
        if (!mounted) return;
        final ended = status.processingState == ProcessingState.completed;
        if (ended && status.playing) player.pause();
        setState(() => _playing = status.playing && !ended);
      });
      _errors ??= player.errorStream.listen((_) => _fail());
      if (_failed || player.processingState == ProcessingState.idle) {
        if (widget.local) {
          await player.setFilePath(widget.source);
        } else {
          await player.setUrl(widget.source);
        }
      }
      if (!mounted) return;
      if (player.processingState == ProcessingState.completed) {
        await player.seek(Duration.zero);
      }
      if (!mounted) return;
      await player.setSpeed(_speed);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = false;
      });
      if (_active == this) await player.play();
    } catch (_) {
      _fail();
    }
  }

  @override
  void dispose() {
    if (_active == this) _active = null;
    WidgetsBinding.instance.removeObserver(this);
    _position?.cancel();
    _status?.cancel();
    _errors?.cancel();
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ms = _duration.inMilliseconds;
    final fraction =
        ms > 0 ? (_elapsed.inMilliseconds / ms).clamp(0.0, 1.0) : 0.0;
    final color = widget.color;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        IconButton(
            constraints: const BoxConstraints.tightFor(width: 38, height: 44),
            padding: EdgeInsets.zero,
            tooltip: (_failed
                    ? 'feed_retry'
                    : _playing
                        ? 'voice_pause'
                        : 'voice_play')
                .tr(),
            onPressed: _loading ? null : _toggle,
            icon: _loading
                ? SizedBox.square(
                    dimension: 17,
                    child:
                        CircularProgressIndicator(strokeWidth: 2, color: color))
                : Icon(
                    _failed
                        ? Icons.refresh_rounded
                        : _playing
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                    size: 30,
                    color: color)),
        Expanded(
            child: LayoutBuilder(
                builder: (context, box) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) {
                      if (_player == null || box.maxWidth <= 0 || _loading) {
                        return;
                      }
                      final ratio = details.localPosition.dx / box.maxWidth;
                      final rtl =
                          Directionality.of(context) == TextDirection.rtl;
                      _player!
                          .seek(Duration(
                              milliseconds:
                                  ((rtl ? 1 - ratio : ratio) * ms).round()))
                          .catchError((_) => _fail());
                    },
                    child: SizedBox(
                        height: 36,
                        child: VoiceWave(
                            levels: widget.levels,
                            progress: fraction,
                            color: color))))),
        const SizedBox(width: 6),
        Text(
            voiceTime(_elapsed == Duration.zero
                ? widget.seconds
                : _elapsed.inSeconds),
            style: TextStyle(fontSize: 12, color: color)),
        TextButton(
            style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(42, 38),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: color),
            onPressed: () async {
              setState(() => _speed = _speed == 1
                  ? 1.5
                  : _speed == 1.5
                      ? 2
                      : 1);
              try {
                await _player?.setSpeed(_speed);
              } catch (_) {
                _fail();
              }
            },
            child: Text(_speed == 1.5 ? '1.5×' : '${_speed.toInt()}×',
                style: const TextStyle(fontSize: 12))),
      ]),
      if (_failed)
        Text('voice_play_failed'.tr(),
            style: TextStyle(color: color, fontSize: 12)),
    ]);
  }
}
