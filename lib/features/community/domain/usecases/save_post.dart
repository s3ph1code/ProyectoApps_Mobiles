import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/community_repository.dart';

/// Guarda una publicación para leerla después.
class SavePost implements UseCase<void, SavePostParams> {
  final CommunityRepository repository;

  SavePost(this.repository);

  @override
  Future<Either<Failure, void>> call(SavePostParams params) {
    final postId = params.postId.trim();
    if (postId.isEmpty) {
      return Future.value(const Left(PostNotFoundFailure()));
    }

    return repository.savePost(postId);
  }
}

class SavePostParams extends Equatable {
  final String postId;

  const SavePostParams({required this.postId});

  @override
  List<Object?> get props => [postId];
}
