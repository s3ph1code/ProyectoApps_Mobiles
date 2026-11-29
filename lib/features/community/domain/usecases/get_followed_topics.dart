import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/community_repository.dart';

/// Los ids de las categorías que la usuaria sigue.
class GetFollowedTopics implements UseCase<Set<String>, NoParams> {
  final CommunityRepository repository;

  GetFollowedTopics(this.repository);

  @override
  Future<Either<Failure, Set<String>>> call(NoParams params) {
    return repository.getFollowedTopicIds();
  }
}
