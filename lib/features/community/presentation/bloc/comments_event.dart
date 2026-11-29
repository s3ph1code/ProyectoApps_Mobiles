import 'package:equatable/equatable.dart';

import '../../domain/entities/post_comment.dart';

sealed class CommentsEvent extends Equatable {
  const CommentsEvent();

  @override
  List<Object?> get props => [];
}

/// Carga (o reintenta) los comentarios de una publicación.
class CommentsRequested extends CommentsEvent {
  final String postId;

  const CommentsRequested(this.postId);

  @override
  List<Object?> get props => [postId];
}

/// La usuaria va a responder a [comment] en lugar de comentar la publicación.
class CommentReplyStarted extends CommentsEvent {
  final PostComment comment;

  const CommentReplyStarted(this.comment);

  @override
  List<Object?> get props => [comment];
}

/// Vuelve a comentar la publicación en lugar de responder.
class CommentReplyCancelled extends CommentsEvent {
  const CommentReplyCancelled();
}

/// Envía el texto escrito como comentario, o como respuesta si se estaba
/// respondiendo a alguien.
class CommentSubmitted extends CommentsEvent {
  final String body;

  const CommentSubmitted(this.body);

  @override
  List<Object?> get props => [body];
}

/// Quita el aviso de error del envío (ya se mostró).
class CommentSendErrorDismissed extends CommentsEvent {
  const CommentSendErrorDismissed();
}
