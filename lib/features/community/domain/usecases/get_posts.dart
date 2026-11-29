import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../repositories/community_repository.dart';

/// Una página del feed. Una categoría vacía o en blanco significa «Todas».
class GetPosts implements UseCase<List<Post>, GetPostsParams> {
  static const pageSize = 20;

  final CommunityRepository repository;

  GetPosts(this.repository);

  @override
  Future<Either<Failure, List<Post>>> call(GetPostsParams params) {
    final categoryId = params.categoryId?.trim();
    final several = params.categoryIds
        ?.map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    return repository.getPosts(
      categoryId: (categoryId == null || categoryId.isEmpty)
          ? null
          : categoryId,
      categoryIds: (several == null || several.isEmpty) ? null : several,
      offset: params.offset < 0 ? 0 : params.offset,
      limit: pageSize,
    );
  }
}

class GetPostsParams extends Equatable {
  final String? categoryId;

  /// Varias categorías a la vez: los temas que sigue la usuaria. Se ignora si
  /// hay [categoryId].
  final List<String>? categoryIds;

  /// Cuántas publicaciones ya se mostraron; la página empieza ahí.
  final int offset;

  const GetPostsParams({this.categoryId, this.categoryIds, this.offset = 0});

  @override
  List<Object?> get props => [categoryId, categoryIds, offset];
}
