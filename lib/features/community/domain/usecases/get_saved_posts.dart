import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../repositories/community_repository.dart';

/// Las publicaciones que la usuaria guardó para volver a leerlas.
class GetSavedPosts implements UseCase<List<Post>, NoParams> {
  final CommunityRepository repository;

  GetSavedPosts(this.repository);

  @override
  Future<Either<Failure, List<Post>>> call(NoParams params) {
    return repository.getSavedPosts();
  }
}
