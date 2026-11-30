import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/report_content.dart';
import 'report_event.dart';
import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportContent reportContent;

  ReportBloc({required this.reportContent}) : super(const ReportState()) {
    on<ReportReasonChanged>(
      (event, emit) => emit(
        state.copyWith(
          reason: event.reason,
          status: ReportSubmitStatus.editing,
          clearError: true,
        ),
      ),
    );
    on<ReportDetailsChanged>(
      (event, emit) => emit(
        state.copyWith(
          details: event.details,
          status: state.isFailure ? ReportSubmitStatus.editing : state.status,
          clearError: true,
        ),
      ),
    );
    on<ReportSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    ReportSubmitted event,
    Emitter<ReportState> emit,
  ) async {
    if (state.isSubmitting) return;

    final selected = state.reason;
    if (selected == null) {
      emit(
        state.copyWith(
          status: ReportSubmitStatus.failure,
          errorMessage: const ReportReasonRequiredFailure().message,
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: ReportSubmitStatus.submitting, clearError: true),
    );

    final result = await reportContent(
      ReportContentParams(
        postId: event.postId,
        commentId: event.commentId,
        reason: selected,
        details: state.details,
        contentAuthorId: event.contentAuthorId,
        contentBody: event.contentBody,
        contentAuthorName: event.contentAuthorName,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ReportSubmitStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (report) => emit(
        state.copyWith(
          status: ReportSubmitStatus.success,
          submittedReport: report,
          clearError: true,
        ),
      ),
    );
  }
}
