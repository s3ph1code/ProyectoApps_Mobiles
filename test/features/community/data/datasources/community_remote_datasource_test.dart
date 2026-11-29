import 'dart:convert';

import 'package:doulapp/core/error/exceptions.dart' as app;
import 'package:doulapp/features/community/data/datasources/community_remote_datasource.dart';
import 'package:doulapp/features/community/domain/entities/post_type.dart';
import 'package:doulapp/features/community/domain/entities/reaction_type.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

void main() {
  late http.Request? lastRequest;
  late CommunityRemoteDataSourceImpl dataSource;

  void useResponse(Object body, {int status = 200}) {
    final client = supabase.SupabaseClient(
      'http://localhost:54321',
      'public-key',
      httpClient: MockClient((request) async {
        lastRequest = request;
        return http.Response(
          jsonEncode(body),
          status,
          request: request,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    dataSource = CommunityRemoteDataSourceImpl(client: client);
  }

  Map<String, dynamic> feedRow(String id) => {
    'id': id,
    'author_id': 'author-1',
    'author_name': 'Ana',
    'author_avatar_url': null,
    'post_type': 'question',
    'body': 'De noche todo pesa más.',
    'visibility': 'community',
    'status': 'published',
    'created_at': '2026-11-10T15:00:00+00:00',
    'updated_at': '2026-11-10T15:00:00+00:00',
    'categories': [
      {'id': 'cat-1', 'name': 'Emociones', 'slug': 'emociones'},
    ],
    'category_ids': ['cat-1'],
    'reaction_count': 4,
    'comment_count': 2,
  };

  /// Simula una sesión activa: `insertComment` necesita el id de la usuaria
  /// para cumplir la política de inserción (`author_id = auth.uid()`). El
  /// token no es un JWT, así que la sesión nunca se considera vencida y no se
  /// pide refrescarla.
  Future<void> signIn({String userId = 'user-1'}) {
    return dataSource.client.auth.recoverSession(
      jsonEncode({
        'access_token': 'token-de-prueba',
        'token_type': 'bearer',
        'refresh_token': 'refresh-de-prueba',
        'user': {'id': userId},
      }),
    );
  }

  Map<String, dynamic> commentRow(String id, {String? parent}) => {
    'id': id,
    'post_id': 'p1',
    'author_id': 'user-1',
    'parent_comment_id': parent,
    'body': 'Te acompaño',
    'created_at': '2026-11-10T16:00:00+00:00',
    'author': {'display_name': 'Bea'},
  };

  setUp(() => lastRequest = null);

  group('fetchCategories', () {
    test('pide solo las activas, por nombre', () async {
      useResponse([
        {'id': 'cat-1', 'name': 'Emociones', 'slug': 'emociones'},
      ]);

      final categories = await dataSource.fetchCategories();

      expect(lastRequest!.url.path, '/rest/v1/community_categories');
      expect(lastRequest!.url.queryParameters['is_active'], 'eq.true');
      expect(lastRequest!.url.queryParameters['order'], contains('name'));
      expect(categories.single.slug, 'emociones');
    });
  });

  group('fetchPosts', () {
    test(
      'lee la vista del feed, solo publicadas y las más recientes primero',
      () async {
        useResponse([feedRow('p1')]);

        final posts = await dataSource.fetchPosts(offset: 0, limit: 20);

        final query = lastRequest!.url.queryParameters;
        expect(lastRequest!.url.path, '/rest/v1/post_feed');
        expect(query['status'], 'eq.published');
        expect(query['order'], 'created_at.desc.nullslast');
        expect(query['offset'], '0');
        expect(query['limit'], '20');
        expect(query.containsKey('category_ids'), isFalse);

        final post = posts.single;
        expect(post.type, PostType.question);
        expect(post.authorName, 'Ana');
        expect(post.categories.single.name, 'Emociones');
        expect(post.reactionCount, 4);
        expect(post.commentCount, 2);
      },
    );

    test('filtra por categoría y pide la página indicada', () async {
      useResponse([]);

      await dataSource.fetchPosts(categoryId: 'cat-1', offset: 20, limit: 20);

      final query = lastRequest!.url.queryParameters;
      expect(query['category_ids'], 'cs.{"cat-1"}');
      expect(query['offset'], '20');
      expect(query['limit'], '20');
    });

    test('lanza ServerException si falla', () async {
      useResponse({'code': '500', 'message': 'boom'}, status: 500);

      expect(
        () => dataSource.fetchPosts(offset: 0, limit: 20),
        throwsA(isA<app.ServerException>()),
      );
    });
  });

  group('fetchPostById', () {
    test('busca la publicada con ese id', () async {
      useResponse([feedRow('p9')]);

      final post = await dataSource.fetchPostById('p9');

      expect(lastRequest!.url.queryParameters['id'], 'eq.p9');
      expect(lastRequest!.url.queryParameters['status'], 'eq.published');
      expect(post.id, 'p9');
    });

    test('sin filas lanza NotFoundException', () async {
      useResponse([]);

      expect(
        () => dataSource.fetchPostById('nada'),
        throwsA(isA<app.NotFoundException>()),
      );
    });
  });

  group('fetchComments', () {
    test(
      'pide los publicados de la publicación con la autora embebida',
      () async {
        useResponse([
          {
            'id': 'c1',
            'post_id': 'p1',
            'author_id': 'author-2',
            'parent_comment_id': null,
            'body': 'Te leo.',
            'created_at': '2026-11-10T16:00:00+00:00',
            'author': {'display_name': 'Bea'},
          },
          {
            'id': 'c2',
            'post_id': 'p1',
            'author_id': 'author-3',
            'parent_comment_id': 'c1',
            'body': 'Igual yo.',
            'created_at': '2026-11-10T16:05:00+00:00',
            'author': null,
          },
        ]);

        final comments = await dataSource.fetchComments('p1');

        final query = lastRequest!.url.queryParameters;
        expect(lastRequest!.url.path, '/rest/v1/comments');
        expect(query['post_id'], 'eq.p1');
        expect(query['status'], 'eq.published');
        expect(query['select'], contains('author:profiles(display_name)'));
        expect(comments.first.authorName, 'Bea');
        expect(comments.last.authorName, isNull);
        expect(comments.last.parentCommentId, 'c1');
      },
    );
  });

  group('createPost', () {
    test('llama a create_post con todos los datos y devuelve el id', () async {
      useResponse('nuevo-id');

      final id = await dataSource.createPost(
        postType: 'experience',
        body: 'Hoy salí a caminar.',
        visibility: 'public',
        categoryIds: ['cat-1', 'cat-2'],
      );

      expect(lastRequest!.method, 'POST');
      expect(lastRequest!.url.path, '/rest/v1/rpc/create_post');
      expect(jsonDecode(lastRequest!.body), {
        'p_post_type': 'experience',
        'p_body': 'Hoy salí a caminar.',
        'p_visibility': 'public',
        'p_category_ids': ['cat-1', 'cat-2'],
      });
      expect(id, 'nuevo-id');
    });

    test(
      'si el servidor rechaza la publicación lanza ServerException',
      () async {
        useResponse({
          'code': 'P0001',
          'message': 'Elige al menos una categoría',
        }, status: 400);

        expect(
          () => dataSource.createPost(
            postType: 'message',
            body: 'Hola',
            visibility: 'community',
            categoryIds: const [],
          ),
          throwsA(isA<app.ServerException>()),
        );
      },
    );
  });

  group('insertComment', () {
    test(
      'inserta como la usuaria de la sesión y devuelve el comentario',
      () async {
        useResponse(commentRow('c1'));
        await signIn();

        final comment = await dataSource.insertComment(
          postId: 'p1',
          body: 'Te acompaño',
        );

        expect(lastRequest!.method, 'POST');
        expect(lastRequest!.url.path, '/rest/v1/comments');
        expect(jsonDecode(lastRequest!.body), {
          'post_id': 'p1',
          'author_id': 'user-1',
          'parent_comment_id': null,
          'body': 'Te acompaño',
        });
        expect(
          lastRequest!.url.queryParameters['select'],
          contains('profiles'),
        );
        expect(comment.id, 'c1');
        expect(comment.authorName, 'Bea');
        expect(comment.isReply, isFalse);
      },
    );

    test('una respuesta viaja con el comentario al que responde', () async {
      useResponse(commentRow('r1', parent: 'c1'));
      await signIn();

      final comment = await dataSource.insertComment(
        postId: 'p1',
        body: 'Me pasa igual',
        parentCommentId: 'c1',
      );

      expect(jsonDecode(lastRequest!.body)['parent_comment_id'], 'c1');
      expect(comment.parentCommentId, 'c1');
      expect(comment.isReply, isTrue);
    });

    test('sin sesión no llama al servidor', () async {
      useResponse(commentRow('c1'));

      await expectLater(
        dataSource.insertComment(postId: 'p1', body: 'Hola'),
        throwsA(isA<app.UnauthenticatedException>()),
      );
      expect(lastRequest, isNull);
    });

    test(
      'si el servidor rechaza el comentario lanza ServerException',
      () async {
        useResponse({
          'code': '23514',
          'message': 'comments_body_length',
        }, status: 400);
        await signIn();

        await expectLater(
          dataSource.insertComment(postId: 'p1', body: 'Hola'),
          throwsA(isA<app.ServerException>()),
        );
      },
    );
  });

  group('reacciones', () {
    test('upsertReaction guarda una sola reacción por publicación', () async {
      useResponse([]);
      await signIn();

      await dataSource.upsertReaction(postId: 'p1', reactionType: 'support');

      expect(lastRequest!.method, 'POST');
      expect(lastRequest!.url.path, '/rest/v1/reactions');
      expect(jsonDecode(lastRequest!.body), {
        'user_id': 'user-1',
        'post_id': 'p1',
        'reaction_type': 'support',
      });
      // El upsert resuelve el conflicto en lugar de fallar.
      expect(lastRequest!.headers['Prefer'], contains('resolution=merge'));
    });

    test('deleteReaction borra solo la de la usuaria', () async {
      useResponse([]);
      await signIn();

      await dataSource.deleteReaction('p1');

      expect(lastRequest!.method, 'DELETE');
      expect(lastRequest!.url.path, '/rest/v1/reactions');
      expect(lastRequest!.url.queryParameters['user_id'], 'eq.user-1');
      expect(lastRequest!.url.queryParameters['post_id'], 'eq.p1');
    });

    test('sin sesión no llama al servidor', () async {
      useResponse([]);

      await expectLater(
        dataSource.upsertReaction(postId: 'p1', reactionType: 'support'),
        throwsA(isA<app.UnauthenticatedException>()),
      );
      await expectLater(
        dataSource.deleteReaction('p1'),
        throwsA(isA<app.UnauthenticatedException>()),
      );
      expect(lastRequest, isNull);
    });
  });

  test('el feed trae la reacción de la usuaria', () async {
    useResponse([
      {...feedRow('p1'), 'my_reaction': 'thanks'},
    ]);

    final posts = await dataSource.fetchPosts(offset: 0, limit: 20);

    expect(posts.single.myReaction, ReactionType.thanks);
  });

  test('una reacción desconocida se lee como ninguna', () async {
    useResponse([
      {...feedRow('p1'), 'my_reaction': 'abrazo'},
    ]);

    final posts = await dataSource.fetchPosts(offset: 0, limit: 20);

    expect(posts.single.myReaction, isNull);
  });
}
