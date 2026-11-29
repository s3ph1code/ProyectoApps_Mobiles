import 'package:equatable/equatable.dart';

import '../../domain/entities/share_channel.dart';

/// Lo que hay que contarle a la usuaria de lo último que compartió.
///
/// Cuando algo falla, [retryPostId] y [retryChannel] dicen qué reintentar,
/// para que el aviso pueda ofrecerlo.
class SharePostState extends Equatable {
  final bool isSharing;
  final String? noticeMessage;
  final bool isError;
  final String? retryPostId;
  final ShareChannel? retryChannel;

  const SharePostState({
    this.isSharing = false,
    this.noticeMessage,
    this.isError = false,
    this.retryPostId,
    this.retryChannel,
  });

  bool get canRetry => retryPostId != null && retryChannel != null;

  @override
  List<Object?> get props => [
    isSharing,
    noticeMessage,
    isError,
    retryPostId,
    retryChannel,
  ];
}
