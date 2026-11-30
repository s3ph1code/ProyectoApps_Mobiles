import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../auth/domain/usecases/get_current_user.dart';
import '../entities/content_report.dart';
import '../entities/report_reason.dart';
import '../repositories/moderation_repository.dart';

/// Envía un reporte de contenido comunitario en estado `pending`.
///
/// Garantiza las dos reglas de dominio antes de tocar el backend:
/// * Un reporte apunta exactamente a una publicación o a un comentario, nunca
///   a ambos ni a ninguno (`objetivo_unico`).
/// * Una usuaria no puede reportar su propio contenido.
class ReportContent implements UseCase<ContentReport, ReportContentParams> {
  static const maxDetailsLength = 500;

  final GetCurrentUser getCurrentUser;
  final ModerationRepository repository;

  ReportContent({required this.getCurrentUser, required this.repository});

  @override
  Future<Either<Failure, ContentReport>> call(
    ReportContentParams params,
  ) async {
    final postId = _normalizeId(params.postId);
    final commentId = _normalizeId(params.commentId);
    final hasPost = postId != null;
    final hasComment = commentId != null;

    if (hasPost == hasComment) {
      return const Left(InvalidReportTargetFailure());
    }

    final trimmedDetails = params.details?.trim();
    if (trimmedDetails != null && trimmedDetails.length > maxDetailsLength) {
      return const Left(ReportDetailsTooLongFailure());
    }

    final current = await getCurrentUser(const NoParams());
    return current.fold(Left.new, (user) {
      if (user == null) {
        return Future.value(const Left(UnauthenticatedFailure()));
      }
      if (user.id == params.contentAuthorId) {
        return Future.value(const Left(CannotReportOwnContentFailure()));
      }
      return repository.createReport(
        postId: postId,
        commentId: commentId,
        reason: params.reason,
        details: trimmedDetails == null || trimmedDetails.isEmpty
            ? null
            : trimmedDetails,
        contentAuthorId: params.contentAuthorId,
        contentBody: params.contentBody,
        contentAuthorName: params.contentAuthorName,
      );
    });
  }

  static String? _normalizeId(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

class ReportContentParams extends Equatable {
  final String? postId;
  final String? commentId;
  final ReportReason reason;
  final String? details;
  final String contentAuthorId;
  final String contentBody;
  final String? contentAuthorName;

  const ReportContentParams({
    this.postId,
    this.commentId,
    required this.reason,
    this.details,
    required this.contentAuthorId,
    this.contentBody = '',
    this.contentAuthorName,
  });

  @override
  List<Object?> get props => [
    postId,
    commentId,
    reason,
    details,
    contentAuthorId,
    contentBody,
    contentAuthorName,
  ];
}
