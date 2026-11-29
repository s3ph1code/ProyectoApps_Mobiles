import 'package:equatable/equatable.dart';

import '../../domain/entities/post_comment.dart';

sealed class CommentsState extends Equatable {
  const CommentsState();

  @override
  List<Object?> get props => [];
}

class CommentsLoading extends CommentsState {
  const CommentsLoading();
}

/// Comentarios de una publicación, ya ordenados como conversación.
///
/// [replyingTo] es el comentario que se está respondiendo (`null` cuando se
/// comenta la publicación). [sendError] guarda el fallo del último envío: la
/// pantalla conserva el texto para que se pueda reintentar.
class CommentsLoaded extends CommentsState {
  final String postId;
  final List<PostComment> comments;
  final PostComment? replyingTo;
  final bool isSending;
  final String? sendError;

  const CommentsLoaded({
    required this.postId,
    required this.comments,
    this.replyingTo,
    this.isSending = false,
    this.sendError,
  });

  bool get isEmpty => comments.isEmpty;

  CommentsLoaded copyWith({
    List<PostComment>? comments,
    PostComment? replyingTo,
    bool clearReplyingTo = false,
    bool? isSending,
    String? sendError,
    bool clearSendError = false,
  }) {
    return CommentsLoaded(
      postId: postId,
      comments: comments ?? this.comments,
      replyingTo: clearReplyingTo ? null : (replyingTo ?? this.replyingTo),
      isSending: isSending ?? this.isSending,
      sendError: clearSendError ? null : (sendError ?? this.sendError),
    );
  }

  @override
  List<Object?> get props => [
    postId,
    comments,
    replyingTo,
    isSending,
    sendError,
  ];
}

class CommentsFailure extends CommentsState {
  final String message;

  const CommentsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
