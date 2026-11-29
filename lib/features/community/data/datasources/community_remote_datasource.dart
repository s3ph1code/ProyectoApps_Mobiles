import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/error/exceptions.dart';
import '../models/community_category_model.dart';
import '../models/post_comment_model.dart';
import '../models/post_model.dart';

abstract class CommunityRemoteDataSource {
  Future<List<CommunityCategoryModel>> fetchCategories();

  Future<List<PostModel>> fetchPosts({
    String? categoryId,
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

  /// Devuelve el id de la publicación creada.
  Future<String> createPost({
    required String postType,
    required String body,
    required String visibility,
    required List<String> categoryIds,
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
    required int offset,
    required int limit,
  }) {
    return _guard(() async {
      var query = client.from('post_feed').select().eq('status', 'published');

      if (categoryId != null) {
        query = query.contains('category_ids', [categoryId]);
      }

      final rows = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return rows.map(PostModel.fromJson).toList();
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

      return PostModel.fromJson(rows.first);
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
    } on SocketException catch (e) {
      throw NetworkException(e.message);
    } on TimeoutException {
      throw const NetworkException('Tiempo de espera agotado.');
    } on FormatException catch (e) {
      throw ServerException(e.message);
    }
  }
}
