part of 'comments_cubit.dart';

@immutable
sealed class CommentsState {}

final class CommentsInitial extends CommentsState {}

final class CommentsLoading extends CommentsState {}

final class CommentsLoaded extends CommentsState {
  final List<CommentEntity> comments;
  final CommentEntity? reply;
  final bool sending;
  final Set<String> pending;
  final String? error;
  CommentsLoaded(this.comments,
      {this.reply, this.sending = false, this.pending = const {}, this.error});
  late final byId = {for (final c in comments) c.id: c};
  late final ordered = _order();

  List<CommentEntity> _order() {
    final children = <String, List<CommentEntity>>{};
    final roots = <CommentEntity>[];
    for (final comment in comments) {
      final parent = comment.parentId;
      if (parent == null || !byId.containsKey(parent)) {
        roots.add(comment);
      } else {
        (children[parent] ??= []).add(comment);
      }
    }
    final seen = <String>{};
    final result = <CommentEntity>[];
    // Roots arrive newest first. Show replies oldest first at a fixed indent.
    final stack = [...comments.reversed, ...roots.reversed];
    while (stack.isNotEmpty) {
      final entry = stack.removeLast();
      if (!seen.add(entry.id)) continue;
      result.add(entry);
      stack.addAll(children[entry.id] ?? const []);
    }
    return result;
  }
}

final class CommentsError extends CommentsState {
  final String message;
  CommentsError(this.message);
}

final class CommentAddedSuccess extends CommentsState {}
