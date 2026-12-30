import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/post_details/presentation/manager/comments_cubit/comments_cubit.dart';
import 'package:chat_app/features/profile/presentation/manager/cubit/profile_cubit.dart';
import 'package:chat_app/features/social/domain/entities/social_entity.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CommentInputBottomBar extends StatelessWidget {
  final SocialEntity post;
  const CommentInputBottomBar({super.key, required this.post});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<ProfileCubit>().currentUser;
    final cubit = context.read<CommentsCubit>();
    final color = context.color.textColor;
    return BlocBuilder<CommentsCubit, CommentsState>(builder: (context, state) {
      final loaded = state is CommentsLoaded ? state : null;
      final reply = loaded?.reply;
      final image = user?.profilePicUrl ?? '';
      return Material(
          color: context.color.mainColor,
          child: SafeArea(
              top: false,
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    if (loaded?.error != null)
                      Text(loaded!.error!,
                          style: const TextStyle(color: Colors.redAccent)),
                    if (reply != null)
                      Row(children: [
                        const Icon(Icons.reply, color: ColorsDark.blueLight2),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(
                                "${'replying_to_comment'.tr()} ${reply.userName} · ${reply.commentText}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: color))),
                        IconButton(
                            onPressed: () => cubit.replyTo(null),
                            tooltip: 'cancel_comment_reply'.tr(),
                            icon: const Icon(Icons.close))
                      ]),
                    Row(children: [
                      CircleAvatar(
                          radius: 18,
                          foregroundImage: image.isEmpty
                              ? null
                              : CachedNetworkImageProvider(image),
                          child: const Icon(Icons.person)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: TextField(
                              controller: cubit.commentController,
                              focusNode: cubit.focusNode,
                              readOnly: loaded?.sending == true,
                              minLines: 1,
                              maxLines: 3,
                              style: TextStyle(color: color),
                              decoration: InputDecoration(
                                  hintText: 'leave_a_comment'.tr(),
                                  hintStyle: TextStyle(
                                      color: context.scheme.onSurfaceVariant),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  suffixIcon: loaded?.sending == true
                                      ? const Padding(
                                          padding: EdgeInsets.all(14),
                                          child: SizedBox.square(
                                              dimension: 16,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2)))
                                      : ValueListenableBuilder<TextEditingValue>(
                                          valueListenable:
                                              cubit.commentController,
                                          builder: (context, value, child) => TextButton(
                                              onPressed: user == null ||
                                                      loaded == null ||
                                                      value.text.trim().isEmpty
                                                  ? null
                                                  : () => cubit.addComment(
                                                      value.text, post, user),
                                              child:
                                                  Text((reply == null ? 'post' : 'comment_reply').tr()))))))
                    ])
                  ]))));
    });
  }
}
