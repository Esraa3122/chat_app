import 'package:chat_app/features/social/presentation/manager/social_cubit/social_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/add&edit_post/post_editor.dart';
import 'package:chat_app/features/social/domain/entities/social_entity.dart';
import 'package:flutter/material.dart';

class EditPostBottomSheetContent extends StatefulWidget {
  final SocialEntity post;
  const EditPostBottomSheetContent({super.key, required this.post});

  @override
  State<EditPostBottomSheetContent> createState() =>
      _EditPostBottomSheetContentState();
}

class _EditPostBottomSheetContentState
    extends State<EditPostBottomSheetContent> {
  @override
  void initState() {
    super.initState();
    context.read<SocialCubit>().initEditData(widget.post);
  }

  @override
  Widget build(BuildContext context) {
    return PostEditor(
      editing: true,
      name: widget.post.userName,
      avatar: widget.post.userImage,
      onSubmit: (text) =>
          context.read<SocialCubit>().updatePost(widget.post, text),
    );
  }
}
