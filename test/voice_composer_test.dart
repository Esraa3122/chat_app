import 'package:chat_app/features/message/presentation/manager/message_cubit/message_cubit.dart';
import 'package:chat_app/features/message/presentation/manager/voice_cubit/voice_cubit.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/attachmenu_menu.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/message_buble.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/voice_composer.dart';
import 'package:chat_app/features/message/domain/entities/voice_note.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'more_screens_test.dart'
    show ReviewApp, TestTranslations, setUpMoreTests;

class _Voice extends Cubit<VoiceState> implements VoiceCubit {
  _Voice() : super(const VoiceState(VoicePhase.idle));
  @override
  Future<void> start() async =>
      emit(const VoiceState(VoicePhase.recording, seconds: 5, levels: samples));
  @override
  Future<void> cancel() async => emit(const VoiceState(VoicePhase.idle));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Chat extends Cubit<MessageState> implements MessageCubit {
  _Chat() : super(MessageLoadedState(messages: const []));
  @override
  bool isMenuOpen = false;
  @override
  void toggleMenu() {
    isMenuOpen = !isMenuOpen;
    emit(MessageLoadedState(messages: const []));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const samples = [
  .23,
  .49,
  .18,
  .66,
  .98,
  .42,
  .25,
  .64,
  .85,
  .53,
  .41,
  .65,
  .88,
  .51,
  .31,
  .63,
  .95,
  .53,
  .14,
  .55,
  .88,
  .35,
  .64,
  .46
];
void main() {
  setUpMoreTests();
  for (final lang in ['en', 'ar']) {
    testWidgets('Mic and attachments share the recording bar in $lang',
        (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = TextEditingController();
      final node = FocusNode();
      final voice = _Voice();
      final chat = _Chat();
      addTearDown(controller.dispose);
      addTearDown(node.dispose);
      addTearDown(voice.close);
      addTearDown(chat.close);
      final router = GoRouter(routes: [
        GoRoute(
            path: '/',
            builder: (context, state) => MultiBlocProvider(
                    providers: [
                      BlocProvider<MessageCubit>.value(value: chat),
                      BlocProvider<VoiceCubit>.value(value: voice)
                    ],
                    child: Scaffold(
                        backgroundColor: const Color(0xffefeff2),
                        body: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              MessageBubleForMe(
                                  message: const VoiceNote(
                                          'https://res.cloudinary.com/sample/video/upload/v1/test.m4a',
                                          5,
                                          samples)
                                      .encode(),
                                  time: '10:16',
                                  isRead: false,
                                  type: 'voice',
                                  replyMessage: null),
                              BlocBuilder<MessageCubit, MessageState>(
                                  builder: (context, state) => chat.isMenuOpen
                                      ? const AttachmentMenu(
                                          roomId: 'demo', friendId: 'example')
                                      : const SizedBox.shrink()),
                              Container(
                                  color:
                                      Theme.of(context).scaffoldBackgroundColor,
                                  padding: const EdgeInsets.all(14),
                                  child: VoiceComposer(
                                      controller: controller,
                                      focusNode: node,
                                      onSendVoice: (_) async {},
                                      onCamera: () {},
                                      onSendText: () {},
                                      toggleMenu: chat.toggleMenu,
                                      menuOpen: () => chat.isMenuOpen))
                            ]))))
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(EasyLocalization(
          path: 'assets/languages',
          supportedLocales: const [Locale('en'), Locale('ar')],
          startLocale: Locale(lang),
          saveLocale: false,
          assetLoader: TestTranslations(),
          child: ReviewApp(router, dark: lang == 'ar')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.camera_alt_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.mic_rounded));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.pause_circle_filled_rounded), findsOneWidget);
      expect(find.byIcon(Icons.near_me_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.attach_file_rounded));
      await tester.pumpAndSettle();
      expect(chat.isMenuOpen, isTrue);
      await tester.tap(find.descendant(
          of: find.byType(AttachmentMenu),
          matching: find.byIcon(Icons.mic_rounded)));
      await tester.pumpAndSettle();
      expect(voice.state.phase, VoicePhase.recording);
      expect(chat.isMenuOpen, isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
