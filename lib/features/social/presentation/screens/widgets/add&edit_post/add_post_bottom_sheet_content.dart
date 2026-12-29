import 'package:chat_app/features/social/presentation/manager/social_cubit/social_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/add&edit_post/post_editor.dart';
import 'package:chat_app/features/profile/presentation/manager/cubit/profile_cubit.dart';
import 'package:flutter/material.dart';

class AddPostBottomSheetContent extends StatelessWidget {
  const AddPostBottomSheetContent({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<ProfileCubit>().currentUser;
    return PostEditor(
      name: user?.name ?? '',
      avatar: user?.profilePicUrl,
      onSubmit: user == null
          ? null
          : (text) => context.read<SocialCubit>().createNewPost(text, user),
    );
  }
}
