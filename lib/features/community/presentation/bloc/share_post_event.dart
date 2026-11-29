import 'package:equatable/equatable.dart';

import '../../domain/entities/share_channel.dart';

sealed class SharePostEvent extends Equatable {
  const SharePostEvent();

  @override
  List<Object?> get props => [];
}

/// Comparte la referencia de una publicación por [channel].
class PostShareRequested extends SharePostEvent {
  final String postId;
  final ShareChannel channel;

  const PostShareRequested({required this.postId, required this.channel});

  @override
  List<Object?> get props => [postId, channel];
}

/// Quita el aviso (ya se mostró).
class SharePostNoticeDismissed extends SharePostEvent {
  const SharePostNoticeDismissed();
}
