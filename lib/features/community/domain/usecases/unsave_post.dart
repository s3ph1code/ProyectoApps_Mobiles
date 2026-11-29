import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/community_repository.dart';

/// Quita una publicación de las guardadas.
class UnsavePost implements UseCase<void, UnsavePostParams> {
  final CommunityRepository repository;

  UnsavePost(this.repository);

  @override
  Future<Either<Failure, void>> call(UnsavePostParams params) {
    final postId = params.postId.trim();
    if (postId.isEmpty) {
      return Future.value(const Left(PostNotFoundFailure()));
    }

    return repository.unsavePost(postId);
  }
}

class UnsavePostParams extends Equatable {
  final String postId;

  const UnsavePostParams({required this.postId});

  @override
  List<Object?> get props => [postId];
}
