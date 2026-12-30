import 'package:chat_app/core/app_constants/story_constants.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/social/domain/entities/story_entity.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/stories/image_story.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StoryBodyViewerScreen extends StatelessWidget {
  const StoryBodyViewerScreen({
    super.key,
    required this.story,
  });

  final StoryEntity story;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
            child: DecoratedBox(
                decoration: BoxDecoration(
                    color: Color(story.backgroundColor),
                    gradient: StoryConstants.gradient(story.gradientColors)))),
        if (story.imageUrl == null)
          const Positioned.fill(
              child: DecoratedBox(decoration: StoryConstants.shade)),
        if (story.imageUrl != null)
          Positioned.fill(
            child: ImageStory(imageUrl: story.imageUrl!),
          ),
        if (story.imageUrl != null && story.text != null)
          Positioned.fill(
            child: Container(color: ColorsLight.black.withValues(alpha: 0.4)),
          ),
        if (story.text != null)
          Center(
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 82),
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                        width: MediaQuery.sizeOf(context).width - 36,
                        child: Text(story.text!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                                color: story.imageUrl == null
                                    ? StoryConstants.ink(story.backgroundColor,
                                        story.gradientColors)
                                    : Colors.white))))),
          ),
      ],
    );
  }
}
