import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/community_repository.dart';
import 'follow_topic.dart';

/// Deja de seguir una categoría de la comunidad.
class UnfollowTopic implements UseCase<void, TopicParams> {
  final CommunityRepository repository;

  UnfollowTopic(this.repository);

  @override
  Future<Either<Failure, void>> call(TopicParams params) {
    final categoryId = params.categoryId.trim();
    if (categoryId.isEmpty) {
      return Future.value(const Left(TopicNotFoundFailure()));
    }

    return repository.unfollowTopic(categoryId);
  }
}
