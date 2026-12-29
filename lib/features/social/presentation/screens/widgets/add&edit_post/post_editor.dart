import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/features/social/presentation/manager/social_cubit/social_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/config/app/upload_image/presentation/screens/widgets/image_pick.dart';
import 'package:chat_app/core/enum/alert_enum.dart';
import 'package:chat_app/core/services/alert_service.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/add&edit_post/action_item_add_post_bottom_sheet.dart';
import 'package:image_picker/image_picker.dart';

class PostEditor extends StatefulWidget {
  final String name;
  final String? avatar;
  final bool editing;
  final ValueChanged<String>? onSubmit;

  const PostEditor(
      {super.key,
      required this.name,
      required this.avatar,
      required this.onSubmit,
      this.editing = false});

  @override
  State<PostEditor> createState() => _PostEditorState();
}

class _PostEditorState extends State<PostEditor> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final cubit = context.read<SocialCubit>();
    return BlocConsumer<SocialCubit, SocialState>(
      listener: (context, state) {
        if (state is SocialActionSuccess) {
          Navigator.of(context).pop();
          AlertService().showAlert(
              context: context,
              subtitle: (widget.editing
                      ? 'the_post_has_been_successfully_edited'
                      : 'post_added_successfully')
                  .tr(),
              status: AlertStatus.success);
        } else if (state is SocialError) {
          AlertService().showAlert(
              context: context,
              subtitle: state.message,
              status: AlertStatus.error);
        }
      },
      builder: (context, state) {
        final busy = state is SocialLoading ||
            state is SocialImageUploading ||
            state is SocialLocationLoading;
        final hasPhoto = cubit.uploadedImageUrl?.isNotEmpty ?? false;
        return SafeArea(
          top: false,
          child: Form(
              key: formKey,
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(
                              (widget.editing ? 'edit_post' : 'create_new_post')
                                  .tr(),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 21,
                                  color: color.textColor))),
                      IconButton(
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        icon: Icon(Icons.close_rounded,
                            color: color.textColor, size: 19),
                        style: IconButton.styleFrom(
                            backgroundColor: color.chatBackgroundColor),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    _AuthorLine(
                        name: widget.name,
                        avatar: widget.avatar,
                        location: cubit.currentLocation),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: cubit.textController,
                      minLines: hasPhoto ? 2 : 4,
                      maxLines: 7,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (text) => (text?.trim().isEmpty ?? true)
                          ? 'post_missing'.tr()
                          : null,
                      style: TextStyle(
                          color: color.textColor, fontSize: 16, height: 1.45),
                      decoration: InputDecoration(
                        hintText: 'Whats_on_your_mind'.tr(),
                        hintStyle: TextStyle(
                            color: color.textColor!.withValues(alpha: .55)),
                        filled: true,
                        fillColor: color.chatBackgroundColor,
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(16)),
                        focusedBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: ColorsDark.blueLight2),
                            borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    if (hasPhoto) ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: CachedNetworkImage(
                            width: double.infinity,
                            height: 148,
                            fit: BoxFit.cover,
                            imageUrl: cubit.uploadedImageUrl!,
                            placeholder: (context, url) => const Center(
                                child:
                                    CircularProgressIndicator(strokeWidth: 2)),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.broken_image_outlined),
                          )),
                    ],
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: ActionItemAddPostBottomSheet(
                        onTap: busy
                            ? null
                            : () async {
                                final image = await PickImageUtils()
                                    .pickImage(ImageSource.gallery);
                                if (mounted && image != null) {
                                  cubit.uploadSelectedImage(image);
                                }
                              },
                        icon: Icons.image_outlined,
                        color: color.mainColor == ColorsDark.mainColor
                            ? ColorsDark.blueLight1
                            : ColorsDark.bublechat,
                        loading: state is SocialImageUploading,
                        text: (state is SocialImageUploading
                                ? 'uploading'
                                : hasPhoto
                                    ? 'post_replace'
                                    : 'photo')
                            .tr(),
                      )),
                      const SizedBox(width: 10),
                      Expanded(
                          child: ActionItemAddPostBottomSheet(
                        onTap: busy ? null : cubit.fetchLocation,
                        icon: Icons.location_on_outlined,
                        color: const Color(0xff119976),
                        loading: state is SocialLocationLoading,
                        text: (state is SocialLocationLoading
                                ? 'selecting'
                                : cubit.currentLocation.isEmpty
                                    ? 'location'
                                    : 'post_change_location')
                            .tr(),
                      )),
                    ]),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: busy || widget.onSubmit == null
                          ? null
                          : () {
                              if (formKey.currentState!.validate()) {
                                widget.onSubmit!(cubit.textController.text);
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: ColorsDark.bublechat,
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        disabledBackgroundColor:
                            ColorsDark.bublechat.withValues(alpha: .48),
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: state is SocialLoading
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : Icon(
                              widget.editing
                                  ? Icons.check_rounded
                                  : Icons.send_rounded,
                              size: 19),
                      label: Text(
                          (widget.editing ? 'save_changes' : 'post').tr(),
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ])),
        );
      },
    );
  }
}

class _AuthorLine extends StatelessWidget {
  final String name, location;
  final String? avatar;
  const _AuthorLine(
      {required this.name, required this.avatar, required this.location});
  @override
  Widget build(BuildContext context) {
    final fallback = Text(
        name.isEmpty ? '…' : name.characters.first.toUpperCase(),
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold));
    return Row(children: [
      CircleAvatar(
          radius: 21,
          backgroundColor: ColorsDark.bublechat,
          child: avatar?.isNotEmpty == true
              ? ClipOval(
                  child: CachedNetworkImage(
                      imageUrl: avatar!,
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                      errorWidget: (_, url, error) => Center(child: fallback)))
              : fallback),
      const SizedBox(width: 12),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: context.color.textColor)),
        if (location.isNotEmpty)
          Text(location,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 13,
                  color: context.color.textColor!.withValues(alpha: .68))),
      ])),
    ]);
  }
}
