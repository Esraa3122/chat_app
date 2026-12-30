import 'package:image_picker/image_picker.dart';
import 'package:chat_app/config/themes/message_entity_extension.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/message/domain/entities/message_entity.dart';
import 'package:chat_app/features/message/presentation/manager/message_cubit/message_cubit.dart';
import 'package:chat_app/features/message/presentation/screens/message_screen.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/reply_message_widget.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/voice_composer.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SendingMessagesContainer extends StatelessWidget {
  const SendingMessagesContainer({
    super.key,
    required this.widget,
    required this.focusNode,
  });

  final MessageScreen widget;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    final messageCubit = context.read<MessageCubit>();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      color: context.color.mainColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BlocBuilder<MessageCubit, MessageState>(
            buildWhen: (previous, current) => current is MessageLoadedState,
            builder: (context, state) {
              if (state is MessageLoadedState && state.replyMessage != null) {
                final MessageEntity currentReply = state.replyMessage!;
                return Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    margin: EdgeInsets.only(bottom: 8.h),
                    decoration: BoxDecoration(
                      color: context.color.textColor!.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border(
                        left: BorderSide(
                          color: ColorsDark.blueLight1,
                          width: 4.w,
                        ),
                      ),
                    ),
                    child: ReplyMessageWidget(
                      message: currentReply.toReplyDisplay,
                      friendName: state.friendData?.name ?? "friend".tr(),
                      onCancelReply: () => messageCubit.cancelReply(),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          VoiceComposer(
            controller: messageCubit.controller,
            onSendText: () => messageCubit.sendTextMessage(
                roomId: widget.roomId, friendId: widget.friendId),
            onSendVoice: (message) => messageCubit.sendVoiceMessage(
                message, widget.roomId, widget.friendId),
            focusNode: focusNode,
            toggleMenu: messageCubit.toggleMenu,
            menuOpen: () => messageCubit.isMenuOpen,
            onCamera: () => messageCubit.sendImageMessage(
                roomId: widget.roomId,
                friendId: widget.friendId,
                source: ImageSource.camera),
          ),
        ],
      ),
    );
  }
}
