import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/post_image.dart';
import '../models/community_category_model.dart';
import '../models/post_comment_model.dart';
import '../models/post_media_model.dart';
import '../models/post_model.dart';

abstract class CommunityRemoteDataSource {
  Future<List<CommunityCategoryModel>> fetchCategories();

  Future<List<PostModel>> fetchPosts({
    String? categoryId,
    List<String>? categoryIds,
    required int offset,
    required int limit,
  });

  /// Lanza [NotFoundException] si la publicación no existe o no es visible.
  Future<PostModel> fetchPostById(String postId);

  Future<List<PostCommentModel>> fetchComments(String postId);

  /// Inserta el comentario como la usuaria de la sesión y lo devuelve.
  /// Lanza [UnauthenticatedException] si no hay sesión.
  Future<PostCommentModel> insertComment({
    required String postId,
    required String body,
    String? parentCommentId,
  });

  /// Guarda la reacción de la usuaria (una por publicación).
  /// Lanza [UnauthenticatedException] si no hay sesión.
  Future<void> upsertReaction({
    required String postId,
    required String reactionType,
  });

  /// Quita la reacción de la usuaria.
  /// Lanza [UnauthenticatedException] si no hay sesión.
  Future<void> deleteReaction(String postId);

  /// Las publicaciones que la usuaria guardó, de la más reciente a la más
  /// antigua. Lanza [UnauthenticatedException] si no hay sesión.
  Future<List<PostModel>> fetchSavedPosts();

  /// Guarda la publicación para la usuaria.
  /// Lanza [UnauthenticatedException] si no hay sesión.
  Future<void> insertSavedPost(String postId);

  /// Quita la publicación de las guardadas de la usuaria.
  /// Lanza [UnauthenticatedException] si no hay sesión.
  Future<void> deleteSavedPost(String postId);

  /// Los ids de las categorías que la usuaria sigue.
  /// Lanza [UnauthenticatedException] si no hay sesión.
  Future<Set<String>> fetchFollowedTopicIds();

  /// Lanza [UnauthenticatedException] si no hay sesión.
  Future<void> insertTopicFollow(String categoryId);

  /// Lanza [UnauthenticatedException] si no hay sesión.
  Future<void> deleteTopicFollow(String categoryId);

  /// Lanza [UnauthenticatedException] si no hay sesión.
  Future<void> insertPostShare({
    required String postId,
    required String channel,
  });

  /// Devuelve el id de la publicación creada.
  Future<String> createPost({
    required String postType,
    required String body,
    required String visibility,
    required List<String> categoryIds,
  });

  /// Sube imágenes al bucket `post-media`, inserta en `media_assets` y las
  /// enlaza en `post_media`. Lanza [UnauthenticatedException] si no hay sesión.
  Future<List<PostMediaModel>> uploadPostMedia({
    required String postId,
    required List<PostImage> images,
  });
}

class CommunityRemoteDataSourceImpl implements CommunityRemoteDataSource {
  final supabase.SupabaseClient client;

  CommunityRemoteDataSourceImpl({required this.client});

  @override
  Future<List<CommunityCategoryModel>> fetchCategories() {
    return _guard(() async {
      final rows = await client
          .from('community_categories')
          .select('id, name, slug')
          .eq('is_active', true)
          .order('name', ascending: true);

      return rows.map(CommunityCategoryModel.fromJson).toList();
    });
  }

  /// Filtra `status = published` de forma explícita y no solo por RLS: la
  /// autora y la moderación también ven lo oculto, y en el feed no debe salir.
  @override
  Future<List<PostModel>> fetchPosts({
    String? categoryId,
    List<String>? categoryIds,
    required int offset,
    required int limit,
  }) {
    return _guard(() async {
      var query = client.from('post_feed').select().eq('status', 'published');

      if (categoryId != null) {
        query = query.contains('category_ids', [categoryId]);
      } else if (categoryIds != null && categoryIds.isNotEmpty) {
        // Basta con que la publicación tenga una de esas categorías.
        query = query.overlaps('category_ids', categoryIds);
      }

      final rows = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return rows
          .map(
            (row) => PostModel.fromJson(row, resolveMediaUrl: _resolveMediaUrl),
          )
          .toList();
    });
  }

  @override
  Future<PostModel> fetchPostById(String postId) {
    return _guard(() async {
      final rows = await client
          .from('post_feed')
          .select()
          .eq('id', postId)
          .eq('status', 'published')
          .limit(1);

      if (rows.isEmpty) throw const NotFoundException();

      return PostModel.fromJson(rows.first, resolveMediaUrl: _resolveMediaUrl);
    });
  }

  /// Columnas de un comentario, con la autora embebida para mostrar su nombre.
  static const _commentColumns =
      'id, post_id, author_id, parent_comment_id, body, created_at, '
      'author:profiles(display_name)';

  @override
  Future<List<PostCommentModel>> fetchComments(String postId) {
    return _guard(() async {
      final rows = await client
          .from('comments')
          .select(_commentColumns)
          .eq('post_id', postId)
          .eq('status', 'published')
          .order('created_at', ascending: true);

      return rows.map(PostCommentModel.fromJson).toList();
    });
  }

  /// `author_id` tiene que ser `auth.uid()`: es lo que exige la política de
  /// inserción de `comments`.
  @override
  Future<PostCommentModel> insertComment({
    required String postId,
    required String body,
    String? parentCommentId,
  }) {
    return _guard(() async {
      final userId = _requireUserId();

      final row = await client
          .from('comments')
          .insert({
            'post_id': postId,
            'author_id': userId,
            'parent_comment_id': parentCommentId,
            'body': body,
          })
          .select(_commentColumns)
          .single();

      return PostCommentModel.fromJson(row);
    });
  }

  /// La clave de `reactions` es `user_id` + `post_id`, así que el upsert
  /// reemplaza la reacción anterior en lugar de agregar otra.
  @override
  Future<void> upsertReaction({
    required String postId,
    required String reactionType,
  }) {
    return _guard(() async {
      final userId = _requireUserId();

      await client.from('reactions').upsert({
        'user_id': userId,
        'post_id': postId,
        'reaction_type': reactionType,
      });
    });
  }

  @override
  Future<void> deleteReaction(String postId) {
    return _guard(() async {
      final userId = _requireUserId();

      await client
          .from('reactions')
          .delete()
          .eq('user_id', userId)
          .eq('post_id', postId);
    });
  }

  /// `saved_posts` guarda los ids y el feed vive en la vista `post_feed`, que
  /// no se puede unir a la tabla desde el cliente: se piden los ids y después
  /// las publicaciones, respetando el orden en que se guardaron. Las que la
  /// moderación escondió después no vuelven, porque la vista se consulta con
  /// `status = published`.
  @override
  Future<List<PostModel>> fetchSavedPosts() {
    return _guard(() async {
      final userId = _requireUserId();

      final saved = await client
          .from('saved_posts')
          .select('post_id, created_at')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final ids = saved.map((row) => row['post_id'] as String).toList();
      if (ids.isEmpty) return <PostModel>[];

      final rows = await client
          .from('post_feed')
          .select()
          .inFilter('id', ids)
          .eq('status', 'published');

      final byId = {
        for (final row in rows)
          row['id'] as String: PostModel.fromJson(
            row,
            resolveMediaUrl: _resolveMediaUrl,
          ),
      };
      return [
        for (final id in ids)
          if (byId[id] != null) byId[id]!,
      ];
    });
  }

  @override
  Future<void> insertSavedPost(String postId) {
    return _guard(() async {
      final userId = _requireUserId();

      // upsert y no insert: volver a guardar lo ya guardado no es un error.
      await client.from('saved_posts').upsert({
        'user_id': userId,
        'post_id': postId,
      });
    });
  }

  @override
  Future<void> deleteSavedPost(String postId) {
    return _guard(() async {
      final userId = _requireUserId();

      await client
          .from('saved_posts')
          .delete()
          .eq('user_id', userId)
          .eq('post_id', postId);
    });
  }

  @override
  Future<Set<String>> fetchFollowedTopicIds() {
    return _guard(() async {
      final userId = _requireUserId();

      final rows = await client
          .from('user_topic_follows')
          .select('category_id')
          .eq('user_id', userId);

      return rows.map((row) => row['category_id'] as String).toSet();
    });
  }

  @override
  Future<void> insertTopicFollow(String categoryId) {
    return _guard(() async {
      final userId = _requireUserId();

      // upsert y no insert: volver a seguir lo que ya se sigue no es un error.
      await client.from('user_topic_follows').upsert({
        'user_id': userId,
        'category_id': categoryId,
      });
    });
  }

  @override
  Future<void> deleteTopicFollow(String categoryId) {
    return _guard(() async {
      final userId = _requireUserId();

      await client
          .from('user_topic_follows')
          .delete()
          .eq('user_id', userId)
          .eq('category_id', categoryId);
    });
  }

  @override
  Future<void> insertPostShare({
    required String postId,
    required String channel,
  }) {
    return _guard(() async {
      final userId = _requireUserId();

      await client.from('post_shares').insert({
        'post_id': postId,
        'shared_by': userId,
        'channel': channel,
      });
    });
  }

  /// Va por la función `create_post` para que la publicación y sus
  /// categorías se guarden juntas o no se guarde nada.
  @override
  Future<String> createPost({
    required String postType,
    required String body,
    required String visibility,
    required List<String> categoryIds,
  }) {
    return _guard(() async {
      final id = await client.rpc(
        'create_post',
        params: {
          'p_post_type': postType,
          'p_body': body,
          'p_visibility': visibility,
          'p_category_ids': categoryIds,
        },
      );

      if (id is! String) {
        throw const FormatException('create_post no devolvió un id.');
      }
      return id;
    });
  }

  static const _postMediaBucket = 'post-media';
  static const _mediaExtensions = {'image/jpeg': 'jpg', 'image/png': 'png'};

  @override
  Future<List<PostMediaModel>> uploadPostMedia({
    required String postId,
    required List<PostImage> images,
  }) {
    return _guard(() async {
      final userId = _requireUserId();
      final bucket = client.storage.from(_postMediaBucket);
      final uploaded = <PostMediaModel>[];
      final stamp = DateTime.now().millisecondsSinceEpoch;

      for (var i = 0; i < images.length; i++) {
        final image = images[i];
        final ext = _mediaExtensions[image.mimeType] ?? 'jpg';
        final storageKey = '$userId/$postId/${stamp}_$i.$ext';

        await bucket.uploadBinary(
          storageKey,
          image.bytes,
          fileOptions: supabase.FileOptions(contentType: image.mimeType),
        );

        final assetRow = await client
            .from('media_assets')
            .insert({
              'owner_id': userId,
              'storage_key': storageKey,
              'media_type': 'image',
              'mime_type': image.mimeType,
              'size_bytes': image.bytes.length,
            })
            .select('id, storage_key, mime_type, size_bytes')
            .single();

        final mediaId = assetRow['id'] as String;

        await client.from('post_media').insert({
          'post_id': postId,
          'media_id': mediaId,
          'position': i,
        });

        uploaded.add(
          PostMediaModel(
            id: mediaId,
            url: bucket.getPublicUrl(storageKey),
            storageKey: storageKey,
            mimeType: assetRow['mime_type'] as String? ?? image.mimeType,
            sizeBytes:
                (assetRow['size_bytes'] as num?)?.toInt() ?? image.bytes.length,
            position: i,
          ),
        );
      }

      return uploaded;
    });
  }

  String _resolveMediaUrl(String storageKey) {
    if (storageKey.startsWith('http://') || storageKey.startsWith('https://')) {
      return storageKey;
    }
    return client.storage.from(_postMediaBucket).getPublicUrl(storageKey);
  }

  /// Quien escribe es siempre la usuaria de la sesión: las políticas de
  /// `comments` y `reactions` exigen que la fila sea suya.
  String _requireUserId() {
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw const UnauthenticatedException();
    return userId;
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on supabase.AuthException catch (e) {
      throw AuthException(e.message, code: e.code ?? e.statusCode);
    } on supabase.PostgrestException catch (e) {
      throw ServerException(e.message);
    } on supabase.StorageException catch (e) {
      throw ServerException(e.message);
    } on SocketException catch (e) {
      throw NetworkException(e.message);
    } on TimeoutException {
      throw const NetworkException('Tiempo de espera agotado.');
    } on FormatException catch (e) {
      throw ServerException(e.message);
    }
  }
}
