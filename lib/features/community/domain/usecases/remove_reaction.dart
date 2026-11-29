import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/community_repository.dart';

/// Quita la reacción de la usuaria en una publicación.
class RemoveReaction implements UseCase<void, RemoveReactionParams> {
  final CommunityRepository repository;

  RemoveReaction(this.repository);

  @override
  Future<Either<Failure, void>> call(RemoveReactionParams params) {
    final postId = params.postId.trim();
    if (postId.isEmpty) {
      return Future.value(const Left(PostNotFoundFailure()));
    }

    return repository.removeReaction(postId);
  }
}

class RemoveReactionParams extends Equatable {
  final String postId;

  const RemoveReactionParams({required this.postId});

  @override
  List<Object?> get props => [postId];
}
