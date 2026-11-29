import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_comment.dart';
import '../repositories/community_repository.dart';

/// Comenta una publicación, o responde a otro comentario. Valida antes de
/// enviar para que la usuaria sepa qué corregir sin esperar al servidor (que
/// valida lo mismo).
class AddComment implements UseCase<PostComment, AddCommentParams> {
  static const maxBodyLength = 1000;

  final CommunityRepository repository;

  AddComment(this.repository);

  @override
  Future<Either<Failure, PostComment>> call(AddCommentParams params) {
    final body = params.body.trim();

    if (body.isEmpty) {
      return Future.value(const Left(EmptyCommentBodyFailure()));
    }
    if (body.length > maxBodyLength) {
      return Future.value(const Left(CommentBodyTooLongFailure()));
    }

    return repository.addComment(
      postId: params.postId,
      body: body,
      parentCommentId: params.parentCommentId,
    );
  }
}

class AddCommentParams extends Equatable {
  final String postId;
  final String body;

  /// `null` comenta la publicación; con valor responde a ese comentario.
  final String? parentCommentId;

  const AddCommentParams({
    required this.postId,
    required this.body,
    this.parentCommentId,
  });

  @override
  List<Object?> get props => [postId, body, parentCommentId];
}
