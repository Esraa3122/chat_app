import 'package:chat_app/features/post_details/domain/use_case/toggle_comment_like_usecase.dart';
import 'dart:async';

import 'package:chat_app/features/post_details/domain/entities/comment_entity.dart';
import 'package:chat_app/features/post_details/domain/use_case/add_comment_usecase.dart';
import 'package:chat_app/features/post_details/domain/use_case/get_comments_usecase.dart';
import 'package:chat_app/features/sign_up/domain/entities/user_entity.dart';
import 'package:chat_app/features/social/domain/entities/social_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'comments_state.dart';

class CommentsCubit extends Cubit<CommentsState> {
  final GetCommentsUseCase getCommentsUseCase;
  final AddCommentUseCase addCommentUseCase;
  StreamSubscription? _commentsSubscription;

  final TextEditingController commentController = TextEditingController();
  List<CommentEntity> allComments = [];

  final ToggleCommentLikeUseCase toggleLikeUseCase;
  final focusNode = FocusNode();
  final _busy = <String>{};
  CommentEntity? _reply;
  bool _sending = false;

  CommentsCubit(
      {required this.getCommentsUseCase,
      required this.addCommentUseCase,
      required this.toggleLikeUseCase})
      : super(CommentsInitial());

  void _refresh([String? error]) {
    if (!isClosed) {
      emit(CommentsLoaded(allComments,
          reply: _reply,
          sending: _sending,
          pending: Set.unmodifiable(_busy),
          error: error));
    }
  }

  void fetchComments(String postId) {
    emit(CommentsLoading());
    _commentsSubscription?.cancel();
    _commentsSubscription = getCommentsUseCase(postId).listen((result) {
      if (isClosed) return;
      result.fold((failure) => emit(CommentsError(failure.massage)),
          (comments) {
        allComments = comments;
        _refresh();
      });
    });
  }

  void replyTo(CommentEntity? comment) {
    if (_sending) return;
    _reply = comment;
    _refresh();
    if (comment != null) focusNode.requestFocus();
  }

  Future<void> toggleLike(CommentEntity comment) async {
    if (!_busy.add(comment.id)) return;
    _refresh();
    final result = await toggleLikeUseCase(comment.postId, comment.id);
    _busy.remove(comment.id);
    result.fold((failure) => _refresh(failure.massage), (_) => _refresh());
  }

  Future<void> addComment(
      String text, SocialEntity post, UserEntity currentUser) async {
    if (_sending || text.trim().isEmpty || state is! CommentsLoaded) return;
    _sending = true;
    _refresh();
    final now = DateTime.now();
    final comment = CommentEntity(
        id: '${currentUser.uid}_${now.microsecondsSinceEpoch}',
        postId: post.id,
        userId: currentUser.uid,
        userName: currentUser.name,
        userImage: currentUser.profilePicUrl ?? '',
        commentText: text.trim(),
        parentId: _reply?.id,
        time: now);
    final result = await addCommentUseCase(comment);
    if (isClosed) return;
    _sending = false;
    result.fold((failure) => _refresh(failure.massage), (_) {
      commentController.clear();
      _reply = null;
      _refresh();
    });
  }

  @override
  Future<void> close() {
    focusNode.dispose();
    commentController.dispose();
    _commentsSubscription?.cancel();
    return super.close();
  }
}
