import 'dart:math' as math;

import 'package:chat_app/config/themes/app_theme.dart';
import 'package:chat_app/config/themes/color_extension.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/chats/presentation/screens/widgets/chat_item.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/message_buble.dart';
import 'package:chat_app/features/message_groups/presentation/screens/widgets/group_message_buble.dart';
import 'package:chat_app/features/profile/presentation/screens/widgets/profile_data.dart';
import 'package:chat_app/shared_widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void expectReadable(Color ink, Color paper) {
  final a = Color.alphaBlend(ink, paper).computeLuminance();
  final b = paper.computeLuminance();
  expect((math.max(a, b) + .05) / (math.min(a, b) + .05),
      greaterThanOrEqualTo(4.5),
      reason: 'Insufficient text contrast for $ink over $paper');
}

void main() {
  for (final theme in [themeLight(), themeDark()]) {
    final scheme = theme.colorScheme;
    test('Body, hint and reply colors are readable in ${scheme.brightness}',
        () {
      expect(
          theme.brightness,
          theme.extension<MyColor>() == MyColor.dark
              ? Brightness.dark
              : Brightness.light);
      final backgrounds = [
        scheme.surface,
        scheme.surfaceContainer,
        scheme.surfaceContainerHighest,
        theme.extension<MyColor>()!.chatBackgroundColor!
      ];
      for (final background in backgrounds) {
        expectReadable(theme.textTheme.bodyMedium!.color!, background);
        expectReadable(scheme.onSurface, background);
        expectReadable(scheme.onSurfaceVariant, background);
        expectReadable(scheme.primary, background);
      }
      expectReadable(scheme.onPrimary, scheme.primary);
      expectReadable(scheme.error, scheme.surface);
    });
  }

  testWidgets(
      'Switching modes updates existing chats, groups, profile and fields',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final mode = ValueNotifier(ThemeMode.light);
    addTearDown(mode.dispose);
    final field = TextEditingController(text: 'Typed text');
    addTearDown(field.dispose);
    final page = Scaffold(
        body: ListView(children: [
      const Text('Inherited text'),
      const ChatsItem(
          name: 'Salma',
          message: 'Inbox preview',
          time: '09:10',
          unreadCount: 2),
      const MessageBuble(
          message: 'Received', time: '09:11', replyMessage: null, type: 'text'),
      const MessageBubleForMe(
          message: 'Sent',
          time: '09:12',
          replyMessage: null,
          type: 'text',
          isRead: true),
      const GroupMessageBuble(
          message: 'رسالة المجموعة',
          time: '09:13',
          senderName: 'مريم',
          avatarUrl: '',
          text: 'مريم',
          replySenderName: '',
          type: 'text'),
      const ProfileData(title: 'Name', value: 'Sam'),
      CustomTextFormFieldWidget(
          hint: 'Email',
          controller: field,
          withBorders: true,
          validator: (_) => null),
    ]));
    await tester.pumpWidget(ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => ValueListenableBuilder<ThemeMode>(
              valueListenable: mode,
              builder: (_, value, child) => MaterialApp(
                  theme: themeLight(),
                  darkTheme: themeDark(),
                  themeMode: value,
                  home: child),
              child: page,
            )));
    for (final value in [ThemeMode.light, ThemeMode.dark, ThemeMode.light]) {
      mode.value = value;
      await tester.pumpAndSettle();
      final theme = Theme.of(tester.element(find.text('Received')));
      final scheme = theme.colorScheme;
      expect(theme.brightness,
          value == ThemeMode.dark ? Brightness.dark : Brightness.light);
      expect(theme.extension<MyColor>()!.textColor, scheme.onSurface);
      for (final text in [
        'Received',
        'رسالة المجموعة',
        '09:11',
        '09:13',
        'Sam',
        'Inbox preview'
      ]) {
        final ink = tester.widget<Text>(find.text(text)).style!.color!;
        expectReadable(ink, scheme.surfaceContainer);
      }
      expectReadable(tester.widget<Text>(find.text('Sent')).style!.color!,
          ColorsDark.bublechat);
      expectReadable(
          tester.widget<EditableText>(find.byType(EditableText)).style.color!,
          scheme.surface);
      expectReadable(
          tester
              .widget<TextField>(find.byType(TextField))
              .decoration!
              .hintStyle!
              .color!,
          scheme.surface);
      expect(field.text, 'Typed text');
      expect(tester.takeException(), isNull);
    }
  });
}
