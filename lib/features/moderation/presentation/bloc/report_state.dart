import 'package:equatable/equatable.dart';

import '../../domain/entities/content_report.dart';
import '../../domain/entities/report_reason.dart';

enum ReportSubmitStatus { editing, submitting, success, failure }

class ReportState extends Equatable {
  final ReportReason? reason;
  final String details;
  final ReportSubmitStatus status;
  final String? errorMessage;
  final ContentReport? submittedReport;

  const ReportState({
    this.reason,
    this.details = '',
    this.status = ReportSubmitStatus.editing,
    this.errorMessage,
    this.submittedReport,
  });

  bool get isSubmitting => status == ReportSubmitStatus.submitting;
  bool get isSuccess => status == ReportSubmitStatus.success;
  bool get isFailure => status == ReportSubmitStatus.failure;

  ReportState copyWith({
    ReportReason? reason,
    String? details,
    ReportSubmitStatus? status,
    String? errorMessage,
    bool clearError = false,
    ContentReport? submittedReport,
  }) => ReportState(
    reason: reason ?? this.reason,
    details: details ?? this.details,
    status: status ?? this.status,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    submittedReport: submittedReport ?? this.submittedReport,
  );

  @override
  List<Object?> get props => [
    reason,
    details,
    status,
    errorMessage,
    submittedReport,
  ];
}
