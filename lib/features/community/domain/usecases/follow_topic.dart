import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/community_repository.dart';

/// Empieza a seguir una categoría de la comunidad.
class FollowTopic implements UseCase<void, TopicParams> {
  final CommunityRepository repository;

  FollowTopic(this.repository);

  @override
  Future<Either<Failure, void>> call(TopicParams params) {
    final categoryId = params.categoryId.trim();
    if (categoryId.isEmpty) {
      return Future.value(const Left(TopicNotFoundFailure()));
    }

    return repository.followTopic(categoryId);
  }
}

class TopicParams extends Equatable {
  final String categoryId;

  const TopicParams({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}
