import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/services/cloudinary_service.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/message/data/data_sources/voice_recorder.dart';
import 'package:chat_app/features/message/presentation/manager/voice_cubit/voice_cubit.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/chat_input.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/voice_player.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/voice_wave.dart';
import 'package:chat_app/injection_container.dart';
import 'package:easy_localization/easy_localization.dart'
    show StringTranslateExtension;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VoiceScope extends StatelessWidget {
  final Widget child;
  const VoiceScope({super.key, required this.child});

  static void record(BuildContext context) {
    final cubit = context.read<VoiceCubit>();
    if (cubit.state.phase != VoicePhase.idle) return;
    FocusScope.of(context).unfocus();
    VoicePlayer.stopPlayback();
    cubit.start();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
      create: (_) => VoiceCubit(getIt<CloudinaryService>(), VoiceRecorder()),
      child: child);
}

class VoiceComposer extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSendText, onCamera, toggleMenu;
  final bool Function() menuOpen;
  final Future<void> Function(String) onSendVoice;
  const VoiceComposer(
      {super.key,
      required this.controller,
      required this.focusNode,
      required this.onSendText,
      required this.onSendVoice,
      required this.onCamera,
      required this.toggleMenu,
      required this.menuOpen});
  @override
  State<VoiceComposer> createState() => _VoiceComposerState();
}

class _VoiceComposerState extends State<VoiceComposer>
    with WidgetsBindingObserver {
  late final cubit = context.read<VoiceCubit>();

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
    super.dispose();
  }

  void _menu() {
    widget.focusNode.unfocus();
    widget.toggleMenu();
    setState(() {});
  }

  void _record() {
    if (widget.menuOpen()) widget.toggleMenu();
    VoiceScope.record(context);
  }

  Future<void> _send() async {
    if (cubit.state.phase == VoicePhase.idle) {
      if (widget.menuOpen()) _menu();
      if (widget.controller.text.trim().isNotEmpty) widget.onSendText();
      return;
    }
    if (cubit.state.phase == VoicePhase.recording) await cubit.finish();
    if (mounted && cubit.state.phase == VoicePhase.preview) {
      VoicePlayer.stopPlayback();
      await cubit.send(widget.onSendVoice);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VoiceCubit, VoiceState>(builder: (context, state) {
        final idle = state.phase == VoicePhase.idle;
        final recording = state.phase == VoicePhase.recording;
        final preview = state.phase == VoicePhase.preview;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final color = context.color.textColor!;
        return Column(mainAxisSize: MainAxisSize.min, children: [
          if (state.error != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(state.error!.tr(),
                    style: TextStyle(color: color, fontSize: 13))),
          Row(children: [
            Expanded(
                child: idle
                    ? ChatInput(
                        controller: widget.controller,
                        focusNode: widget.focusNode,
                        onCamera: widget.onCamera,
                        open: widget.menuOpen(),
                        onMenu: _menu)
                    : recording || preview
                        ? _DraftBar(state: state)
                        : Column(mainAxisSize: MainAxisSize.min, children: [
                            if (state.phase == VoicePhase.uploading ||
                                state.phase == VoicePhase.sending)
                              Text(
                                  (state.phase == VoicePhase.uploading
                                          ? 'uploading'
                                          : 'voice_sending')
                                      .tr(),
                                  style: TextStyle(color: color)),
                            const SizedBox(height: 5),
                            LinearProgressIndicator(
                                value:
                                    state.progress > 0 ? state.progress : null),
                          ])),
            const SizedBox(width: 9),
            ValueListenableBuilder<TextEditingValue>(
                valueListenable: widget.controller,
                builder: (context, text, child) {
                  final mic = idle && text.text.trim().isEmpty;
                  final busy = !idle && !recording && !preview;
                  final label = mic
                      ? 'record'
                      : preview && state.error != null
                          ? 'feed_retry'
                          : 'voice_send';
                  // Keep this gesture detector mounted through a long press.
                  return Semantics(
                      button: true,
                      label: label.tr(),
                      child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: busy
                              ? null
                              : mic
                                  ? _record
                                  : _send,
                          onLongPressStart: (_) {
                            if (mic) _record();
                          },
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
                          child: Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        ColorsDark.blueLight1,
                                        ColorsDark.blueLight2
                                      ]),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Color(0x2423acf4),
                                        blurRadius: 9,
                                        offset: Offset(0, 3))
                                  ]),
                              child: busy
                                  ? const Padding(
                                      padding: EdgeInsets.all(12),
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 2))
                                  : mic
                                      ? const Icon(Icons.mic_rounded,
                                          color: Colors.white, size: 25)
                                      : const Icon(Icons.near_me_rounded,
                                          color: Colors.white, size: 24))));
                })
          ]),
          if (preview || recording)
            Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('voice_notice'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: color.withValues(alpha: .72), fontSize: 11))),
        ]);
      });
}

class _DraftBar extends StatelessWidget {
  final VoiceState state;
  const _DraftBar({required this.state});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VoiceCubit>();
    return Row(children: [
      IconButton(
          tooltip: 'voice_discard'.tr(),
          onPressed: cubit.cancel,
          icon: const Icon(Icons.delete_outline_rounded,
              color: Color(0xffdf545e), size: 24)),
      const SizedBox(width: 6),
      Expanded(
          child: Container(
              height: 48,
              decoration: BoxDecoration(
                  color: ColorsDark.blueLight1,
                  borderRadius: BorderRadius.circular(8)),
              child: state.phase == VoicePhase.preview
                  ? VoicePlayer(
                      local: true,
                      source: cubit.draft!.path,
                      seconds: state.seconds,
                      levels: state.levels,
                      color: Colors.white)
                  : Row(children: [
                      IconButton(
                          tooltip: 'voice_preview'.tr(),
                          onPressed: cubit.finish,
                          icon: const Icon(Icons.pause_circle_filled_rounded,
                              color: Colors.white, size: 24)),
                      Expanded(
                          child: VoiceWave(
                              levels: state.levels,
                              progress: 1,
                              color: Colors.white,
                              live: true)),
                      Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(voiceTime(state.seconds),
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)))
                    ])))
    ]);
  }
}
