import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/reaction_type.dart';
import '../repositories/community_repository.dart';

/// Deja la reacción de la usuaria en una publicación. Si ya había otra, la
/// reemplaza: hay una sola reacción por publicación.
class SetReaction implements UseCase<void, SetReactionParams> {
  final CommunityRepository repository;

  SetReaction(this.repository);

  @override
  Future<Either<Failure, void>> call(SetReactionParams params) {
    final postId = params.postId.trim();
    if (postId.isEmpty) {
      return Future.value(const Left(PostNotFoundFailure()));
    }

    return repository.setReaction(postId: postId, type: params.type);
  }
}

class SetReactionParams extends Equatable {
  final String postId;
  final ReactionType type;

  const SetReactionParams({required this.postId, required this.type});

  @override
  List<Object?> get props => [postId, type];
}
