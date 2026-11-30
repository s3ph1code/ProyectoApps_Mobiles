import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/moderation/domain/entities/content_report.dart';
import 'package:doulapp/features/moderation/domain/entities/report_reason.dart';
import 'package:doulapp/features/moderation/domain/entities/report_status.dart';
import 'package:doulapp/features/moderation/domain/entities/reported_content.dart';
import 'package:doulapp/features/moderation/domain/usecases/report_content.dart';
import 'package:doulapp/features/moderation/presentation/bloc/report_bloc.dart';
import 'package:doulapp/features/moderation/presentation/bloc/report_event.dart';
import 'package:doulapp/features/moderation/presentation/bloc/report_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockReportContent extends Mock implements ReportContent {}

void main() {
  late MockReportContent reportContent;

  final submittedReport = ContentReport(
    id: 'rep-1',
    reason: ReportReason.harassment,
    details: 'Comentario ofensivo',
    status: ReportStatus.pending,
    createdAt: DateTime.utc(2026, 11, 20),
    content: const ReportedContent(
      kind: ReportedContentKind.comment,
      id: 'comment-1',
      body: 'Algo feo',
      authorId: 'author-2',
    ),
  );

  setUpAll(() {
    registerFallbackValue(
      const ReportContentParams(
        postId: 'p1',
        reason: ReportReason.spam,
        contentAuthorId: 'author-2',
      ),
    );
  });

  setUp(() {
    reportContent = MockReportContent();
    when(
      () => reportContent(any()),
    ).thenAnswer((_) async => Right(submittedReport));
  });

  ReportBloc build() => ReportBloc(reportContent: reportContent);

  blocTest<ReportBloc, ReportState>(
    'sin motivo elegido avisa y no llama al caso de uso',
    build: build,
    act: (bloc) => bloc.add(
      const ReportSubmitted(postId: 'post-1', contentAuthorId: 'author-2'),
    ),
    expect: () => [
      ReportState(
        status: ReportSubmitStatus.failure,
        errorMessage: const ReportReasonRequiredFailure().message,
      ),
    ],
    verify: (_) => verifyZeroInteractions(reportContent),
  );

  blocTest<ReportBloc, ReportState>(
    'envía el reporte con motivo y detalles y termina en éxito',
    build: build,
    act: (bloc) => bloc
      ..add(const ReportReasonChanged(ReportReason.harassment))
      ..add(const ReportDetailsChanged('Comentario ofensivo'))
      ..add(
        const ReportSubmitted(
          commentId: 'comment-1',
          contentAuthorId: 'author-2',
          contentBody: 'Algo feo',
        ),
      ),
    expect: () => [
      const ReportState(reason: ReportReason.harassment),
      const ReportState(
        reason: ReportReason.harassment,
        details: 'Comentario ofensivo',
      ),
      const ReportState(
        reason: ReportReason.harassment,
        details: 'Comentario ofensivo',
        status: ReportSubmitStatus.submitting,
      ),
      ReportState(
        reason: ReportReason.harassment,
        details: 'Comentario ofensivo',
        status: ReportSubmitStatus.success,
        submittedReport: submittedReport,
      ),
    ],
  );

  blocTest<ReportBloc, ReportState>(
    'si falla el envío conserva motivo y detalles para reintentar',
    build: build,
    setUp: () {
      var attempt = 0;
      when(() => reportContent(any())).thenAnswer((_) async {
        attempt++;
        if (attempt == 1) return const Left(NetworkFailure());
        return Right(submittedReport);
      });
    },
    seed: () => const ReportState(
      reason: ReportReason.harassment,
      details: 'Comentario ofensivo',
    ),
    act: (bloc) async {
      bloc.add(
        const ReportSubmitted(
          commentId: 'comment-1',
          contentAuthorId: 'author-2',
        ),
      );
      await bloc.stream.firstWhere((s) => s.isFailure);
      bloc.add(
        const ReportSubmitted(
          commentId: 'comment-1',
          contentAuthorId: 'author-2',
        ),
      );
    },
    expect: () => [
      const ReportState(
        reason: ReportReason.harassment,
        details: 'Comentario ofensivo',
        status: ReportSubmitStatus.submitting,
      ),
      ReportState(
        reason: ReportReason.harassment,
        details: 'Comentario ofensivo',
        status: ReportSubmitStatus.failure,
        errorMessage: const NetworkFailure().message,
      ),
      const ReportState(
        reason: ReportReason.harassment,
        details: 'Comentario ofensivo',
        status: ReportSubmitStatus.submitting,
      ),
      ReportState(
        reason: ReportReason.harassment,
        details: 'Comentario ofensivo',
        status: ReportSubmitStatus.success,
        submittedReport: submittedReport,
      ),
    ],
    verify: (_) => verify(() => reportContent(any())).called(2),
  );
}
