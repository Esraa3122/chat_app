import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/core/utils/date_helper.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/post_details/presentation/screens/widgets/comments_list.dart';
import 'package:chat_app/features/social/domain/entities/social_entity.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PostDetailsContent extends StatelessWidget {
  final SocialEntity post;
  const PostDetailsContent({super.key, required this.post});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextWidget(
          text: post.userName,
          textStyle: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontDetails.boldFontWeight,
            color: context.color.textColor,
          ),
        ),
        SizedBox(height: 15.h),
        RichText(
          text: TextSpan(
            style: TextStyle(fontSize: FontDetails.fontSizeS, height: 1.5.h),
            children: DateHelper.buildTextSpans(post.postText, context),
          ),
        ),
        SizedBox(height: 10.h),
        CustomTextWidget(
          text: "${'posted'.tr()} ${DateHelper.formatTimeAgo(post.time)}",
          textStyle:
              TextStyle(fontSize: 12.sp, color: ColorsLight.mainTextColor),
        ),
        SizedBox(height: 25.h),
        CommentsList(postId: post.id, embedded: true),
      ],
    );
  }
}
