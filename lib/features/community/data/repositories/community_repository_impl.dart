import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/community_category.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/post_comment.dart';
import '../../domain/entities/post_image.dart';
import '../../domain/entities/post_media_item.dart';
import '../../domain/entities/post_type.dart';
import '../../domain/entities/post_visibility.dart';
import '../../domain/entities/reaction_type.dart';
import '../../domain/entities/share_channel.dart';
import '../../domain/repositories/community_repository.dart';
import '../datasources/community_remote_datasource.dart';

class CommunityRepositoryImpl implements CommunityRepository {
  final CommunityRemoteDataSource remoteDataSource;

  CommunityRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CommunityCategory>>> getCategories() {
    return _guard(remoteDataSource.fetchCategories);
  }

  @override
  Future<Either<Failure, List<Post>>> getPosts({
    String? categoryId,
    List<String>? categoryIds,
    required int offset,
    required int limit,
  }) {
    return _guard(
      () => remoteDataSource.fetchPosts(
        categoryId: categoryId,
        categoryIds: categoryIds,
        offset: offset,
        limit: limit,
      ),
    );
  }

  @override
  Future<Either<Failure, Set<String>>> getFollowedTopicIds() {
    return _guard(remoteDataSource.fetchFollowedTopicIds);
  }

  @override
  Future<Either<Failure, void>> followTopic(String categoryId) {
    return _guard(() => remoteDataSource.insertTopicFollow(categoryId));
  }

  @override
  Future<Either<Failure, void>> unfollowTopic(String categoryId) {
    return _guard(() => remoteDataSource.deleteTopicFollow(categoryId));
  }

  @override
  Future<Either<Failure, void>> sharePost({
    required String postId,
    required ShareChannel channel,
  }) {
    return _guard(
      () => remoteDataSource.insertPostShare(
        postId: postId,
        channel: channel.code,
      ),
    );
  }

  @override
  Future<Either<Failure, Post>> getPostById(String postId) {
    return _guard(() => remoteDataSource.fetchPostById(postId));
  }

  @override
  Future<Either<Failure, List<PostComment>>> getComments(String postId) {
    return _guard(() => remoteDataSource.fetchComments(postId));
  }

  @override
  Future<Either<Failure, PostComment>> addComment({
    required String postId,
    required String body,
    String? parentCommentId,
  }) {
    return _guard(
      () => remoteDataSource.insertComment(
        postId: postId,
        body: body,
        parentCommentId: parentCommentId,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> setReaction({
    required String postId,
    required ReactionType type,
  }) {
    return _guard(
      () => remoteDataSource.upsertReaction(
        postId: postId,
        reactionType: type.code,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> removeReaction(String postId) {
    return _guard(() => remoteDataSource.deleteReaction(postId));
  }

  @override
  Future<Either<Failure, List<Post>>> getSavedPosts() {
    return _guard(remoteDataSource.fetchSavedPosts);
  }

  @override
  Future<Either<Failure, void>> savePost(String postId) {
    return _guard(() => remoteDataSource.insertSavedPost(postId));
  }

  @override
  Future<Either<Failure, void>> unsavePost(String postId) {
    return _guard(() => remoteDataSource.deleteSavedPost(postId));
  }

  @override
  Future<Either<Failure, Post>> createPost({
    required PostType type,
    required String body,
    required PostVisibility visibility,
    required List<String> categoryIds,
  }) {
    return _guard(() async {
      final id = await remoteDataSource.createPost(
        postType: type.code,
        body: body,
        visibility: visibility.code,
        categoryIds: categoryIds,
      );
      return remoteDataSource.fetchPostById(id);
    });
  }

  @override
  Future<Either<Failure, List<PostMediaItem>>> uploadPostMedia({
    required String postId,
    required List<PostImage> images,
  }) {
    return _guard(
      () => remoteDataSource.uploadPostMedia(postId: postId, images: images),
    );
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on NotFoundException {
      return const Left(PostNotFoundFailure());
    } on UnauthenticatedException {
      return const Left(UnauthenticatedFailure());
    } on AuthException {
      return const Left(UnauthenticatedFailure());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException {
      return const Left(ServerFailure());
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }
}
