import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/exceptions.dart' as app;
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/community/data/datasources/community_remote_datasource.dart';
import 'package:doulapp/features/community/data/models/post_media_model.dart';
import 'package:doulapp/features/community/data/repositories/community_repository_impl.dart';
import 'package:doulapp/features/community/domain/entities/post_image.dart';
import 'package:doulapp/features/community/domain/entities/post_media_item.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class MockCommunityDataSource extends Mock
    implements CommunityRemoteDataSource {}

void main() {
  final jpg = PostImage(
    bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
    mimeType: 'image/jpeg',
  );
  final png = PostImage(
    bytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
    mimeType: 'image/png',
  );

  group('CommunityRemoteDataSourceImpl.uploadPostMedia', () {
    late List<http.Request> requests;
    late CommunityRemoteDataSourceImpl dataSource;

    void useServer({int storageStatus = 200}) {
      requests = [];
      var mediaCounter = 0;
      final client = supabase.SupabaseClient(
        'http://localhost:54321',
        'public-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          const headers = {'content-type': 'application/json; charset=utf-8'};

          if (request.url.path.startsWith('/storage/')) {
            return http.Response(
              jsonEncode({'Key': 'post-media/ok', 'message': 'ok'}),
              storageStatus,
              request: request,
              headers: headers,
            );
          }

          if (request.url.path == '/rest/v1/media_assets') {
            mediaCounter++;
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'id': 'media-$mediaCounter',
                'storage_key': body['storage_key'],
                'mime_type': body['mime_type'],
                'size_bytes': body['size_bytes'],
              }),
              200,
              request: request,
              headers: headers,
            );
          }

          if (request.url.path == '/rest/v1/post_media') {
            return http.Response(
              jsonEncode([]),
              201,
              request: request,
              headers: headers,
            );
          }

          return http.Response(
            jsonEncode([]),
            200,
            request: request,
            headers: headers,
          );
        }),
      );
      dataSource = CommunityRemoteDataSourceImpl(client: client);
    }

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

    test('sube a post-media en la carpeta de la usuaria e inserta media_assets y post_media', () async {
      useServer();
      await signIn();

      final result = await dataSource.uploadPostMedia(
        postId: 'post-42',
        images: [jpg, png],
      );

      final storageUploads = requests
          .where((r) => r.url.path.startsWith('/storage/'))
          .toList();
      expect(storageUploads, hasLength(2));
      expect(
        storageUploads[0].url.path,
        matches(RegExp(r'^/storage/v1/object/post-media/user-1/post-42/\d+_0\.jpg$')),
      );
      expect(
        storageUploads[1].url.path,
        matches(RegExp(r'^/storage/v1/object/post-media/user-1/post-42/\d+_1\.png$')),
      );

      final assetInserts = requests
          .where((r) => r.url.path == '/rest/v1/media_assets')
          .toList();
      expect(assetInserts, hasLength(2));
      final firstAsset =
          jsonDecode(assetInserts[0].body) as Map<String, dynamic>;
      expect(firstAsset['owner_id'], 'user-1');
      expect(firstAsset['media_type'], 'image');
      expect(firstAsset['mime_type'], 'image/jpeg');
      expect(firstAsset['size_bytes'], jpg.bytes.length);

      final postMediaInserts = requests
          .where((r) => r.url.path == '/rest/v1/post_media')
          .toList();
      expect(postMediaInserts, hasLength(2));
      expect(jsonDecode(postMediaInserts[0].body), {
        'post_id': 'post-42',
        'media_id': 'media-1',
        'position': 0,
      });
      expect(jsonDecode(postMediaInserts[1].body), {
        'post_id': 'post-42',
        'media_id': 'media-2',
        'position': 1,
      });

      expect(result, hasLength(2));
      expect(result[0].id, 'media-1');
      expect(result[0].url, contains('/post-media/user-1/post-42/'));
      expect(result[1].position, 1);
    });

    test('sin sesión lanza UnauthenticatedException', () async {
      useServer();

      expect(
        () => dataSource.uploadPostMedia(postId: 'post-42', images: [jpg]),
        throwsA(isA<app.UnauthenticatedException>()),
      );
    });

    test('si Storage falla lanza ServerException y no inserta en tablas', () async {
      useServer(storageStatus: 413);
      await signIn();

      await expectLater(
        dataSource.uploadPostMedia(postId: 'post-42', images: [jpg]),
        throwsA(isA<app.ServerException>()),
      );
      expect(
        requests.where((r) => r.url.path == '/rest/v1/media_assets'),
        isEmpty,
      );
      expect(
        requests.where((r) => r.url.path == '/rest/v1/post_media'),
        isEmpty,
      );
    });

    test('fetchPosts resuelve las URLs públicas de media desde post_feed', () async {
      final client = supabase.SupabaseClient(
        'http://localhost:54321',
        'public-key',
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode([
              {
                'id': 'p1',
                'author_id': 'u1',
                'author_name': 'Ana',
                'author_avatar_url': null,
                'post_type': 'experience',
                'body': 'Con foto',
                'visibility': 'community',
                'status': 'published',
                'created_at': '2026-11-20T10:00:00+00:00',
                'categories': <dynamic>[],
                'media': [
                  {
                    'id': 'm1',
                    'storage_key': 'u1/p1/foto.jpg',
                    'mime_type': 'image/jpeg',
                    'size_bytes': 1234,
                    'position': 0,
                  },
                ],
                'reaction_count': 0,
                'comment_count': 0,
              },
            ]),
            200,
            request: request,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      final ds = CommunityRemoteDataSourceImpl(client: client);

      final posts = await ds.fetchPosts(offset: 0, limit: 10);

      expect(posts.single.media, hasLength(1));
      expect(
        posts.single.media.single.url,
        'http://localhost:54321/storage/v1/object/public/post-media/u1/p1/foto.jpg',
      );
    });
  });

  group('CommunityRepositoryImpl.uploadPostMedia', () {
    late MockCommunityDataSource dataSource;
    late CommunityRepositoryImpl repository;

    const items = [
      PostMediaModel(
        id: 'm1',
        url: 'http://localhost/post-media/u1/p1/0.jpg',
        storageKey: 'u1/p1/0.jpg',
        mimeType: 'image/jpeg',
        sizeBytes: 4,
      ),
    ];

    setUp(() {
      dataSource = MockCommunityDataSource();
      repository = CommunityRepositoryImpl(remoteDataSource: dataSource);
    });

    test('devuelve las imágenes subidas', () async {
      when(
        () => dataSource.uploadPostMedia(postId: 'p1', images: [jpg]),
      ).thenAnswer((_) async => items);

      final result = await repository.uploadPostMedia(
        postId: 'p1',
        images: [jpg],
      );

      expect(result, const Right<Failure, List<PostMediaItem>>(items));
    });

    test('mapea ServerException a ServerFailure', () async {
      when(
        () => dataSource.uploadPostMedia(
          postId: any(named: 'postId'),
          images: any(named: 'images'),
        ),
      ).thenThrow(const app.ServerException('boom'));

      final result = await repository.uploadPostMedia(
        postId: 'p1',
        images: [jpg],
      );

      expect(result, const Left<Failure, dynamic>(ServerFailure()));
    });
  });
}
