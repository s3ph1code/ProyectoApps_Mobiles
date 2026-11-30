import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/exceptions.dart' as app;
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/moderation/data/datasources/moderation_remote_datasource.dart';
import 'package:doulapp/features/moderation/data/models/content_report_model.dart';
import 'package:doulapp/features/moderation/data/repositories/moderation_repository_impl.dart';
import 'package:doulapp/features/moderation/domain/entities/report_reason.dart';
import 'package:doulapp/features/moderation/domain/entities/report_status.dart';
import 'package:doulapp/features/moderation/domain/entities/reported_content.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class MockModerationDataSource extends Mock
    implements ModerationRemoteDataSource {}

void main() {
  setUpAll(() => registerFallbackValue(ReportReason.spam));

  group('ModerationRemoteDataSourceImpl.createReport', () {
    late http.Request? lastRequest;
    late ModerationRemoteDataSourceImpl dataSource;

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
      dataSource = ModerationRemoteDataSourceImpl(client: client);
    }

    Future<void> signIn({String userId = 'reporter-1'}) {
      return dataSource.client.auth.recoverSession(
        jsonEncode({
          'access_token': 'token-de-prueba',
          'token_type': 'bearer',
          'refresh_token': 'refresh-de-prueba',
          'user': {'id': userId},
        }),
      );
    }

    setUp(() => lastRequest = null);

    test('inserta reporte de publicación con reporter_id y status pending', () async {
      useResponse({
        'id': 'rep-10',
        'post_id': 'post-1',
        'comment_id': null,
        'reason_code': 'spam',
        'details': 'Enlace sospechoso',
        'status': 'pending',
        'created_at': '2026-11-20T12:00:00+00:00',
      });
      await signIn();

      final report = await dataSource.createReport(
        postId: 'post-1',
        reason: ReportReason.spam,
        details: 'Enlace sospechoso',
        contentAuthorId: 'author-2',
        contentBody: 'Mira esto',
        contentAuthorName: 'Laura',
      );

      expect(lastRequest!.method, 'POST');
      expect(lastRequest!.url.path, '/rest/v1/content_reports');
      final body = jsonDecode(lastRequest!.body) as Map<String, dynamic>;
      expect(body, {
        'reporter_id': 'reporter-1',
        'post_id': 'post-1',
        'reason_code': 'spam',
        'details': 'Enlace sospechoso',
        'status': 'pending',
      });
      expect(body.containsKey('comment_id'), isFalse);
      expect(report.id, 'rep-10');
      expect(report.status, ReportStatus.pending);
      expect(report.reason, ReportReason.spam);
      expect(report.content.kind, ReportedContentKind.post);
      expect(report.content.id, 'post-1');
    });

    test('inserta reporte de comentario sin post_id ni details vacíos', () async {
      useResponse({
        'id': 'rep-11',
        'post_id': null,
        'comment_id': 'comment-5',
        'reason_code': 'harassment',
        'details': null,
        'status': 'pending',
        'created_at': '2026-11-20T12:30:00+00:00',
      });
      await signIn();

      final report = await dataSource.createReport(
        commentId: 'comment-5',
        reason: ReportReason.harassment,
        contentAuthorId: 'author-3',
      );

      final body = jsonDecode(lastRequest!.body) as Map<String, dynamic>;
      expect(body, {
        'reporter_id': 'reporter-1',
        'comment_id': 'comment-5',
        'reason_code': 'harassment',
        'status': 'pending',
      });
      expect(body.containsKey('post_id'), isFalse);
      expect(body.containsKey('details'), isFalse);
      expect(report.content.kind, ReportedContentKind.comment);
      expect(report.content.id, 'comment-5');
    });

    test('sin sesión lanza UnauthenticatedException', () async {
      useResponse({});

      expect(
        () => dataSource.createReport(
          postId: 'post-1',
          reason: ReportReason.other,
          contentAuthorId: 'author-2',
        ),
        throwsA(isA<app.UnauthenticatedException>()),
      );
    });

    test('error de Supabase lanza ServerException', () async {
      useResponse({'code': '23514', 'message': 'violates check'}, status: 400);
      await signIn();

      expect(
        () => dataSource.createReport(
          postId: 'post-1',
          reason: ReportReason.other,
          contentAuthorId: 'author-2',
        ),
        throwsA(isA<app.ServerException>()),
      );
    });
  });

  group('ModerationRepositoryImpl.createReport', () {
    late MockModerationDataSource dataSource;
    late ModerationRepositoryImpl repository;

    final createdModel = ContentReportModel(
      id: 'rep-10',
      reason: ReportReason.misinformation,
      status: ReportStatus.pending,
      createdAt: DateTime.utc(2026, 11, 20),
      content: const ReportedContent(
        kind: ReportedContentKind.post,
        id: 'post-1',
        body: 'Texto',
        authorId: 'author-2',
      ),
    );

    setUp(() {
      dataSource = MockModerationDataSource();
      repository = ModerationRepositoryImpl(remoteDataSource: dataSource);
    });

    test('devuelve Right con el reporte creado', () async {
      when(
        () => dataSource.createReport(
          postId: 'post-1',
          commentId: null,
          reason: ReportReason.misinformation,
          details: null,
          contentAuthorId: 'author-2',
          contentBody: 'Texto',
          contentAuthorName: null,
        ),
      ).thenAnswer((_) async => createdModel);

      final result = await repository.createReport(
        postId: 'post-1',
        reason: ReportReason.misinformation,
        contentAuthorId: 'author-2',
        contentBody: 'Texto',
      );

      expect(result, Right<Failure, ContentReportModel>(createdModel));
    });

    test('mapea NetworkException a NetworkFailure', () async {
      when(
        () => dataSource.createReport(
          postId: any(named: 'postId'),
          commentId: any(named: 'commentId'),
          reason: any(named: 'reason'),
          details: any(named: 'details'),
          contentAuthorId: any(named: 'contentAuthorId'),
          contentBody: any(named: 'contentBody'),
          contentAuthorName: any(named: 'contentAuthorName'),
        ),
      ).thenThrow(const app.NetworkException('sin red'));

      final result = await repository.createReport(
        postId: 'post-1',
        reason: ReportReason.spam,
        contentAuthorId: 'author-2',
      );

      expect(result, const Left<Failure, dynamic>(NetworkFailure()));
    });
  });
}
