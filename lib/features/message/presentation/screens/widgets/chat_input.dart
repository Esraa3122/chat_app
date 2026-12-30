import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onCamera;
  final VoidCallback onMenu;
  final bool open;
  const ChatInput(
      {super.key,
      required this.controller,
      required this.focusNode,
      required this.onCamera,
      required this.onMenu,
      required this.open});

  @override
  Widget build(BuildContext context) {
    final color = context.color.textColor!;
    final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: color.withValues(alpha: .13)));
    return Row(children: [
      if (open)
        IconButton(
            tooltip: 'voice_attachments'.tr(),
            onPressed: onMenu,
            icon: const Icon(Icons.add, color: ColorsDark.blueLight2)),
      Expanded(
          child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.multiline,
              minLines: 1,
              maxLines: 4,
              onTap: open ? onMenu : null,
              style: TextStyle(color: color, fontSize: 15),
              decoration: InputDecoration(
                  hintText: 'type_a_message'.tr(),
                  hintStyle: TextStyle(
                      color: context.scheme.onSurfaceVariant, fontSize: 14),
                  fillColor: color.withValues(alpha: .055),
                  filled: open,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                  enabledBorder: open
                      ? border.copyWith(borderSide: BorderSide.none)
                      : border,
                  focusedBorder: border.copyWith(
                      borderSide:
                          const BorderSide(color: ColorsDark.blueLight1)),
                  suffixIcon: open
                      ? null
                      : Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                              tooltip: 'camera'.tr(),
                              onPressed: onCamera,
                              constraints: const BoxConstraints.tightFor(
                                  width: 36, height: 46),
                              padding: EdgeInsets.zero,
                              icon: Icon(Icons.camera_alt_rounded,
                                  size: 21,
                                  color: context.scheme.onSurfaceVariant)),
                          IconButton(
                              tooltip: 'voice_attachments'.tr(),
                              onPressed: onMenu,
                              constraints: const BoxConstraints.tightFor(
                                  width: 38, height: 46),
                              padding: EdgeInsets.zero,
                              icon: Transform.rotate(
                                  angle: .72,
                                  child: Icon(Icons.attach_file_rounded,
                                      size: 22,
                                      color: context.scheme.onSurfaceVariant))),
                        ])))),
    ]);
  }
}
