import 'dart:io';
import 'package:chat_app/core/app_constants/story_constants.dart';
import 'package:chat_app/core/enum/alert_enum.dart';
import 'package:chat_app/core/services/alert_service.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/social/domain/entities/story_entity.dart';
import 'package:chat_app/features/social/presentation/manager/story_cubit/story_cubit.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/stories/image_story.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/stories/list_of_color_story.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/stories/post_or_edit_button.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/stories/upload_image_icons_story.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class CreateOrEditStoryScreen extends StatelessWidget {
  final StoryEntity? storyToEdit;
  const CreateOrEditStoryScreen({super.key, this.storyToEdit});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoryCubit>();

    return BlocConsumer<StoryCubit, StoryState>(
      listenWhen: (previous, current) =>
          current is StoryActionSuccess || current is StoryError,
      listener: (context, state) {
        if (state is StoryError) {
          AlertService().showAlert(
              context: context,
              subtitle: state.message,
              status: AlertStatus.error);
        } else if (state is StoryActionSuccess) {
          if (GoRouter.of(context).canPop()) GoRouter.of(context).pop();
          AlertService().showAlert(
              context: context,
              subtitle: state.message,
              status: AlertStatus.success);
        }
      },
      builder: (context, state) {
        XFile? selectedImg = cubit.currentDraftImage;
        int selectedClr = cubit.currentDraftColor;

        final hasLocalImage = selectedImg != null;
        String? draftImageUrl = cubit.currentDraftImageUrl;
        final hasNetworkImage = draftImageUrl != null && !hasLocalImage;
        final hasAnyImage = hasLocalImage || hasNetworkImage;

        final ink = hasAnyImage
            ? Colors.white
            : StoryConstants.ink(selectedClr, cubit.draftGradient);
        return Scaffold(
          backgroundColor: hasAnyImage ? ColorsLight.black : Color(selectedClr),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: ColorsDark.white),
            actions: [
              PostOrEditButton(
                textController: cubit.storyTextController,
                hasAnyImage: hasAnyImage,
                cubit: cubit,
                selectedImg: selectedImg,
                hasNetworkImage: hasNetworkImage,
                selectedClr: selectedClr,
                storyToEdit: storyToEdit,
                isLoading: state is StoryActionLoading,
              ),
            ],
          ),
          extendBodyBehindAppBar: true,
          body: Stack(
            alignment: Alignment.center,
            children: [
              if (!hasAnyImage) ...[
                Positioned.fill(
                    child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        decoration: BoxDecoration(
                            gradient:
                                StoryConstants.gradient(cubit.draftGradient)))),
                const Positioned.fill(
                    child: DecoratedBox(decoration: StoryConstants.shade)),
              ],
              if (hasLocalImage)
                Positioned.fill(
                    child:
                        Image.file(File(selectedImg.path), fit: BoxFit.cover)),
              if (hasNetworkImage)
                Positioned.fill(
                  child: ImageStory(imageUrl: cubit.currentDraftImageUrl!),
                ),
              if (hasAnyImage)
                Positioned.fill(
                    child:
                        Container(color: Colors.black.withValues(alpha: 0.4))),
              Positioned.fill(
                  child: SafeArea(
                      child: Padding(
                          padding: EdgeInsets.fromLTRB(
                              18, 8, 18, hasAnyImage ? 72 : 135),
                          child: Center(
                              child: TextField(
                                  controller: cubit.storyTextController,
                                  maxLines: null,
                                  textAlign: TextAlign.center,
                                  cursorColor: ink,
                                  style: TextStyle(
                                      color: ink,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 28,
                                      height: 1.3),
                                  decoration: InputDecoration(
                                      hintText: 'write_a_story'.tr(),
                                      hintStyle: TextStyle(
                                          color: ink.withValues(alpha: .78)),
                                      filled: false,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none)))))),
              if (!hasAnyImage)
                Positioned(
                    bottom: 82 + MediaQuery.paddingOf(context).bottom,
                    left: 16,
                    right: 16,
                    child: ListOfColorStory(
                        onSelected: cubit.updateStoryColor,
                        selectedClr: selectedClr)),
              Positioned(
                bottom: 18 + MediaQuery.paddingOf(context).bottom,
                child: UploadImageIconsStory(
                    cubit: cubit, hasAnyImage: hasAnyImage),
              ),
            ],
          ),
        );
      },
    );
  }
}
