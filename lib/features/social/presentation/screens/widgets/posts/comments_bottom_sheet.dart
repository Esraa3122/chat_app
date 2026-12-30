import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/post_details/presentation/screens/widgets/comment_input_bottom_bar.dart';
import 'package:chat_app/features/post_details/presentation/screens/widgets/comments_list.dart';
import 'package:chat_app/features/social/domain/entities/social_entity.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CommentsBottomSheet extends StatelessWidget {
  final SocialEntity post;
  const CommentsBottomSheet({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.r),
              child: CustomTextWidget(
                text: "comments".tr(),
                textStyle: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontDetails.boldFontWeight,
                  color: context.color.textColor,
                ),
              ),
            ),
            Expanded(child: CommentsList(postId: post.id)),
            CommentInputBottomBar(post: post),
          ],
        ),
      ),
    );
  }
}
