import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/services/cloudinary_service.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/message/data/data_sources/voice_recorder.dart';
import 'package:chat_app/features/message/presentation/manager/voice_cubit/voice_cubit.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/send_icon.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/voice_player.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/voice_wave.dart';
import 'package:chat_app/injection_container.dart';
import 'package:easy_localization/easy_localization.dart'
    show StringTranslateExtension;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VoiceComposer extends StatefulWidget {
  final TextEditingController controller;
  final Widget input;
  final VoidCallback onSendText;
  final Future<void> Function(String) onSendVoice;
  const VoiceComposer(
      {super.key,
      required this.controller,
      required this.input,
      required this.onSendText,
      required this.onSendVoice});

  @override
  State<VoiceComposer> createState() => _VoiceComposerState();
}

class _VoiceComposerState extends State<VoiceComposer>
    with WidgetsBindingObserver {
  late final cubit = VoiceCubit(getIt<CloudinaryService>(), VoiceRecorder());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (cubit.state.phase != VoicePhase.preview) cubit.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    cubit.close();
    super.dispose();
  }

  void _record() {
    if (cubit.state.phase != VoicePhase.idle) return;
    FocusScope.of(context).unfocus();
    VoicePlayer.stopPlayback();
    cubit.start();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VoiceCubit, VoiceState>(
        bloc: cubit,
        builder: (context, state) {
          final phase = state.phase;
          final idle = phase == VoicePhase.idle;
          final recording = phase == VoicePhase.recording;
          final preview = phase == VoicePhase.preview;
          final busy =
              phase == VoicePhase.uploading || phase == VoicePhase.sending;
          final color = context.color.textColor!;
          final rtl = Directionality.of(context) == TextDirection.rtl;
          return Column(mainAxisSize: MainAxisSize.min, children: [
            if (state.error != null)
              Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(state.error!.tr(),
                      style: TextStyle(color: color, fontSize: 13))),
            Row(children: [
              Expanded(
                  child: idle
                      ? widget.input
                      : preview
                          ? Row(children: [
                              IconButton(
                                  tooltip: 'voice_discard'.tr(),
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      color: Colors.redAccent),
                                  onPressed: cubit.cancel),
                              Expanded(
                                  child: VoicePlayer(
                                      local: true,
                                      source: cubit.draft!.path,
                                      seconds: state.seconds,
                                      levels: state.levels,
                                      color: color))
                            ])
                          : busy
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                      Text(
                                          (phase == VoicePhase.uploading
                                                  ? 'uploading'
                                                  : 'voice_sending')
                                              .tr(),
                                          style: TextStyle(color: color)),
                                      const SizedBox(height: 5),
                                      LinearProgressIndicator(
                                          value: state.progress > 0
                                              ? state.progress
                                              : null),
                                    ])
                              : recording
                                  ? Row(children: [
                                      IconButton(
                                          tooltip: 'voice_discard'.tr(),
                                          onPressed: cubit.cancel,
                                          icon: const Icon(Icons.delete_outline,
                                              color: Colors.redAccent)),
                                      Text(voiceTime(state.seconds),
                                          style: TextStyle(
                                              color: color,
                                              fontWeight: FontWeight.bold)),
                                      const SizedBox(width: 10),
                                      Expanded(
                                          child: VoiceWave(
                                              levels: state.levels,
                                              progress: 1,
                                              color: ColorsDark.blueLight2)),
                                    ])
                                  : const LinearProgressIndicator()),
              const SizedBox(width: 8),
              ValueListenableBuilder<TextEditingValue>(
                  valueListenable: widget.controller,
                  builder: (context, text, child) {
                    if (preview || (idle && text.text.trim().isNotEmpty)) {
                      return Semantics(
                          button: true,
                          label: (preview && state.error != null
                                  ? 'feed_retry'
                                  : 'voice_send')
                              .tr(),
                          child: InkWell(
                              onTap: preview
                                  ? () => cubit.send(widget.onSendVoice)
                                  : widget.onSendText,
                              child: const SendIcon()));
                    }
                    return Semantics(
                        label: (recording ? 'voice_stop' : 'record').tr(),
                        button: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (cubit.state.phase == VoicePhase.recording) {
                              cubit.finish();
                            } else {
                              _record();
                            }
                          },
                          onLongPressStart: (_) => _record(),
                          onLongPressMoveUpdate: (details) {
                            if ((rtl ? 1 : -1) * details.offsetFromOrigin.dx >
                                    70 &&
                                (cubit.state.phase == VoicePhase.recording ||
                                    cubit.state.phase == VoicePhase.starting)) {
                              cubit.cancel();
                            }
                          },
                          onLongPressEnd: (_) => cubit.finish(),
                          onLongPressCancel: () {
                            if (cubit.state.phase == VoicePhase.starting) {
                              cubit.cancel();
                            }
                          },
                          child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                      colors: recording
                                          ? const [
                                              Color(0xffff7b78),
                                              Color(0xffd32f48)
                                            ]
                                          : const [
                                              ColorsDark.blueLight1,
                                              ColorsDark.blueLight2
                                            ])),
                              child: idle || recording
                                  ? Icon(
                                      recording
                                          ? Icons.stop_rounded
                                          : Icons.mic_rounded,
                                      color: Colors.white)
                                  : const Padding(
                                      padding: EdgeInsets.all(13),
                                      child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2))),
                        ));
                  }),
            ]),
            if (preview)
              Text('voice_notice'.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: color, fontSize: 12)),
            if (recording)
              Text('voice_slide'.tr(),
                  style: TextStyle(color: color, fontSize: 12)),
          ]);
        });
  }
}
