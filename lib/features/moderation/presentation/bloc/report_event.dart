import 'package:equatable/equatable.dart';

import '../../domain/entities/report_reason.dart';

abstract class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object?> get props => [];
}

class ReportReasonChanged extends ReportEvent {
  final ReportReason reason;

  const ReportReasonChanged(this.reason);

  @override
  List<Object?> get props => [reason];
}

class ReportDetailsChanged extends ReportEvent {
  final String details;

  const ReportDetailsChanged(this.details);

  @override
  List<Object?> get props => [details];
}

class ReportSubmitted extends ReportEvent {
  final String? postId;
  final String? commentId;
  final String contentAuthorId;
  final String contentBody;
  final String? contentAuthorName;

  const ReportSubmitted({
    this.postId,
    this.commentId,
    required this.contentAuthorId,
    this.contentBody = '',
    this.contentAuthorName,
  });

  @override
  List<Object?> get props => [
    postId,
    commentId,
    contentAuthorId,
    contentBody,
    contentAuthorName,
  ];
}
