import 'package:chat_app/core/error/failures.dart';
import 'package:chat_app/features/post_details/domain/repositories/comments_repository.dart';
import 'package:dartz/dartz.dart';

class ToggleCommentLikeUseCase {
  final CommentsRepository repository;
  ToggleCommentLikeUseCase(this.repository);
  Future<Either<Failure, void>> call(String postId, String commentId) =>
      repository.toggleLike(postId, commentId);
}
