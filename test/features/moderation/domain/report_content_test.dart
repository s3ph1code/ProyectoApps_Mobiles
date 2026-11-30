import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/auth/domain/entities/auth_user.dart';
import 'package:doulapp/features/auth/domain/usecases/get_current_user.dart';
import 'package:doulapp/features/moderation/domain/entities/content_report.dart';
import 'package:doulapp/features/moderation/domain/entities/report_reason.dart';
import 'package:doulapp/features/moderation/domain/entities/report_status.dart';
import 'package:doulapp/features/moderation/domain/entities/reported_content.dart';
import 'package:doulapp/features/moderation/domain/repositories/moderation_repository.dart';
import 'package:doulapp/features/moderation/domain/usecases/report_content.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockModerationRepository extends Mock implements ModerationRepository {}

void main() {
  late MockGetCurrentUser getCurrentUser;
  late MockModerationRepository repository;
  late ReportContent useCase;

  const currentUser = AuthUser(id: 'user-1', email: 'ana@doulapp.co');

  final createdReport = ContentReport(
    id: 'rep-99',
    reason: ReportReason.spam,
    details: 'Publicidad repetida',
    status: ReportStatus.pending,
    createdAt: DateTime.utc(2026, 11, 20, 10),
    content: const ReportedContent(
      kind: ReportedContentKind.post,
      id: 'post-1',
      body: 'Compra ahora',
      authorId: 'author-2',
    ),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(ReportReason.spam);
  });

  setUp(() {
    getCurrentUser = MockGetCurrentUser();
    repository = MockModerationRepository();
    useCase = ReportContent(
      getCurrentUser: getCurrentUser,
      repository: repository,
    );

    when(
      () => getCurrentUser(any()),
    ).thenAnswer((_) async => const Right(currentUser));
    when(
      () => repository.createReport(
        postId: any(named: 'postId'),
        commentId: any(named: 'commentId'),
        reason: any(named: 'reason'),
        details: any(named: 'details'),
        contentAuthorId: any(named: 'contentAuthorId'),
        contentBody: any(named: 'contentBody'),
        contentAuthorName: any(named: 'contentAuthorName'),
      ),
    ).thenAnswer((_) async => Right(createdReport));
  });

  test('reporta una publicación ajena en estado pending', () async {
    final result = await useCase(
      const ReportContentParams(
        postId: 'post-1',
        reason: ReportReason.spam,
        details: '  Publicidad repetida  ',
        contentAuthorId: 'author-2',
        contentBody: 'Compra ahora',
      ),
    );

    expect(result, Right<Failure, ContentReport>(createdReport));
    verify(
      () => repository.createReport(
        postId: 'post-1',
        commentId: null,
        reason: ReportReason.spam,
        details: 'Publicidad repetida',
        contentAuthorId: 'author-2',
        contentBody: 'Compra ahora',
        contentAuthorName: null,
      ),
    ).called(1);
  });

  test('reporta un comentario ajeno sin detalles opcionales', () async {
    final result = await useCase(
      const ReportContentParams(
        commentId: 'comment-1',
        reason: ReportReason.harassment,
        details: '   ',
        contentAuthorId: 'author-2',
      ),
    );

    expect(result.isRight(), isTrue);
    verify(
      () => repository.createReport(
        postId: null,
        commentId: 'comment-1',
        reason: ReportReason.harassment,
        details: null,
        contentAuthorId: 'author-2',
        contentBody: '',
        contentAuthorName: null,
      ),
    ).called(1);
  });

  test('rechaza un reporte que apunta a publicación y comentario a la vez', () async {
    final result = await useCase(
      const ReportContentParams(
        postId: 'post-1',
        commentId: 'comment-1',
        reason: ReportReason.inappropriate,
        contentAuthorId: 'author-2',
      ),
    );

    expect(
      result,
      const Left<Failure, ContentReport>(InvalidReportTargetFailure()),
    );
    verifyZeroInteractions(repository);
  });

  test('rechaza un reporte sin publicación ni comentario', () async {
    final result = await useCase(
      const ReportContentParams(
        reason: ReportReason.other,
        contentAuthorId: 'author-2',
      ),
    );

    expect(
      result,
      const Left<Failure, ContentReport>(InvalidReportTargetFailure()),
    );
    verifyZeroInteractions(repository);
  });

  test('impide reportar contenido propio', () async {
    final result = await useCase(
      const ReportContentParams(
        postId: 'post-1',
        reason: ReportReason.spam,
        contentAuthorId: 'user-1',
      ),
    );

    expect(
      result,
      const Left<Failure, ContentReport>(CannotReportOwnContentFailure()),
    );
    verifyZeroInteractions(repository);
  });

  test('sin sesión activa devuelve UnauthenticatedFailure', () async {
    when(
      () => getCurrentUser(any()),
    ).thenAnswer((_) async => const Right(null));

    final result = await useCase(
      const ReportContentParams(
        postId: 'post-1',
        reason: ReportReason.misinformation,
        contentAuthorId: 'author-2',
      ),
    );

    expect(
      result,
      const Left<Failure, ContentReport>(UnauthenticatedFailure()),
    );
    verifyZeroInteractions(repository);
  });

  test('rechaza detalles mayores a 500 caracteres', () async {
    final result = await useCase(
      ReportContentParams(
        postId: 'post-1',
        reason: ReportReason.other,
        details: 'a' * 501,
        contentAuthorId: 'author-2',
      ),
    );

    expect(
      result,
      const Left<Failure, ContentReport>(ReportDetailsTooLongFailure()),
    );
    verifyZeroInteractions(repository);
  });
}
