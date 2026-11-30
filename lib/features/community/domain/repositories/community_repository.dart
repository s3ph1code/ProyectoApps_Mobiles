import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/community_category.dart';
import '../entities/post.dart';
import '../entities/post_comment.dart';
import '../entities/post_image.dart';
import '../entities/post_media_item.dart';
import '../entities/post_type.dart';
import '../entities/post_visibility.dart';
import '../entities/reaction_type.dart';
import '../entities/share_channel.dart';

abstract class CommunityRepository {
  Future<Either<Failure, List<CommunityCategory>>> getCategories();

  /// Publicaciones visibles, de la más reciente a la más antigua.
  ///
  /// [categoryId] filtra por una categoría; [categoryIds] por cualquiera de
  /// varias (los temas que sigue la usuaria). Si se pasan las dos, manda
  /// [categoryId].
  Future<Either<Failure, List<Post>>> getPosts({
    String? categoryId,
    List<String>? categoryIds,
    required int offset,
    required int limit,
  });

  Future<Either<Failure, Post>> getPostById(String postId);

  /// Comentarios publicados, del más antiguo al más reciente.
  Future<Either<Failure, List<PostComment>>> getComments(String postId);

  /// Comenta como la usuaria de la sesión y devuelve el comentario creado.
  /// Con [parentCommentId] el comentario es una respuesta.
  Future<Either<Failure, PostComment>> addComment({
    required String postId,
    required String body,
    String? parentCommentId,
  });

  /// Deja la reacción de la usuaria en la publicación, reemplazando la que
  /// hubiera: una sola reacción por publicación.
  Future<Either<Failure, void>> setReaction({
    required String postId,
    required ReactionType type,
  });

  /// Quita la reacción de la usuaria en la publicación.
  Future<Either<Failure, void>> removeReaction(String postId);

  /// Las publicaciones guardadas por la usuaria, de la más reciente a la más
  /// antigua.
  Future<Either<Failure, List<Post>>> getSavedPosts();

  Future<Either<Failure, void>> savePost(String postId);

  Future<Either<Failure, void>> unsavePost(String postId);

  /// Los ids de las categorías que la usuaria sigue.
  Future<Either<Failure, Set<String>>> getFollowedTopicIds();

  Future<Either<Failure, void>> followTopic(String categoryId);

  Future<Either<Failure, void>> unfollowTopic(String categoryId);

  /// Deja constancia de que la usuaria compartió la publicación.
  Future<Either<Failure, void>> sharePost({
    required String postId,
    required ShareChannel channel,
  });

  /// Publica como la usuaria de la sesión y devuelve la publicación creada.
  Future<Either<Failure, Post>> createPost({
    required PostType type,
    required String body,
    required PostVisibility visibility,
    required List<String> categoryIds,
  });

  /// Sube imágenes al almacenamiento y las enlaza a la publicación mediante
  /// `media_assets` y `post_media`.
  Future<Either<Failure, List<PostMediaItem>>> uploadPostMedia({
    required String postId,
    required List<PostImage> images,
  });
}
