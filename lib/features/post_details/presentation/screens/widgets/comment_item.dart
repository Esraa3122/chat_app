import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/post_details/domain/entities/comment_entity.dart';
import 'package:chat_app/features/post_details/presentation/manager/comments_cubit/comments_cubit.dart';
import 'package:chat_app/features/profile/presentation/manager/cubit/profile_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CommentItem extends StatelessWidget {
  final CommentEntity comment;
  final CommentEntity? parent;
  final bool busy;
  const CommentItem(
      {super.key,
      required this.comment,
      required this.parent,
      required this.busy});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CommentsCubit>();
    final uid = context.watch<ProfileCubit>().currentUser?.uid;
    final liked = comment.likedBy.contains(uid);
    final color = context.color.textColor!;
    final avatar = Text(
        comment.userName.isEmpty
            ? '?'
            : comment.userName.characters.first.toUpperCase(),
        style: const TextStyle(color: Colors.white));
    return Padding(
        padding: EdgeInsetsDirectional.only(
            start: parent == null ? 0 : 32.w, bottom: 10.h),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
              radius: 18.r,
              backgroundColor: context.color.circleAvatarBackgroundColor,
              child: comment.userImage.isEmpty
                  ? avatar
                  : ClipOval(
                      child: CachedNetworkImage(
                          imageUrl: comment.userImage,
                          width: 36.r,
                          height: 36.r,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => avatar,
                          errorWidget: (_, __, ___) => avatar))),
          SizedBox(width: 10.w),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(comment.userName,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp)),
                if (parent != null)
                  Text('↳ ${parent!.userName} · ${parent!.commentText}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: ColorsDark.blueLight2, fontSize: 12.sp)),
                Text(comment.commentText,
                    style: TextStyle(color: color, fontSize: 14.sp)),
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                  TextButton(
                      onPressed:
                          uid == null ? null : () => cubit.replyTo(comment),
                      child: Text('comment_reply'.tr())),
                  TextButton.icon(
                      onPressed: uid == null || busy
                          ? null
                          : () => cubit.toggleLike(comment),
                      icon: busy
                          ? const SizedBox.square(
                              dimension: 14,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Icon(liked ? Icons.favorite : Icons.favorite_border,
                              size: 17,
                              color: liked ? Colors.redAccent : color),
                      label: Text(
                          '${(liked ? 'unlike_comment' : 'like').tr()} · ${comment.likedBy.length}',
                          style: TextStyle(
                              color: liked ? Colors.redAccent : color))),
                ])
              ]))
        ]));
  }
}
