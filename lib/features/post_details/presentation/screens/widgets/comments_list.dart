import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/features/post_details/presentation/manager/comments_cubit/comments_cubit.dart';
import 'package:chat_app/features/post_details/presentation/screens/widgets/comment_item.dart';
import 'package:chat_app/shared_widgets/custom_loading.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CommentsList extends StatelessWidget {
  final String postId;
  final bool embedded;
  const CommentsList({super.key, required this.postId, this.embedded = false});
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CommentsCubit, CommentsState>(builder: (context, state) {
        if (state is CommentsError) {
          return Center(
              child: TextButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: Text('feed_retry'.tr()),
                  onPressed: () =>
                      context.read<CommentsCubit>().fetchComments(postId)));
        }
        if (state is! CommentsLoaded) {
          return const Center(child: CustomLoading());
        }
        if (state.comments.isEmpty) {
          return Center(
              child: Text('no_comments_be_the_first_to_comment'.tr(),
                  style: TextStyle(color: context.color.textColor)));
        }
        return ListView.builder(
            padding: embedded
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 16),
            shrinkWrap: embedded,
            physics: embedded ? const NeverScrollableScrollPhysics() : null,
            itemCount: state.ordered.length,
            itemBuilder: (context, index) {
              final comment = state.ordered[index];
              return CommentItem(
                  key: ValueKey(comment.id),
                  comment: comment,
                  parent: state.byId[comment.parentId],
                  busy: state.pending.contains(comment.id));
            });
      });
}
