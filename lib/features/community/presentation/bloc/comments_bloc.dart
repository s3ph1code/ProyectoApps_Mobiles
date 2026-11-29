import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/add_comment.dart';
import '../../domain/usecases/get_post_comments.dart';
import 'comments_event.dart';
import 'comments_state.dart';

/// Los comentarios de una publicación: leerlos, comentar y responder.
class CommentsBloc extends Bloc<CommentsEvent, CommentsState> {
  final GetPostComments getPostComments;
  final AddComment addComment;

  CommentsBloc({required this.getPostComments, required this.addComment})
    : super(const CommentsLoading()) {
    on<CommentsRequested>(_onRequested);
    on<CommentReplyStarted>(_onReplyStarted);
    on<CommentReplyCancelled>(_onReplyCancelled);
    on<CommentSubmitted>(_onSubmitted);
    on<CommentSendErrorDismissed>(_onSendErrorDismissed);
  }

  Future<void> _onRequested(
    CommentsRequested event,
    Emitter<CommentsState> emit,
  ) async {
    emit(const CommentsLoading());

    final result = await getPostComments(
      GetPostCommentsParams(postId: event.postId),
    );

    result.fold(
      (failure) => emit(CommentsFailure(failure.message)),
      (comments) =>
          emit(CommentsLoaded(postId: event.postId, comments: comments)),
    );
  }

  void _onReplyStarted(
    CommentReplyStarted event,
    Emitter<CommentsState> emit,
  ) {
    final current = state;
    if (current is! CommentsLoaded) return;

    emit(current.copyWith(replyingTo: event.comment, clearSendError: true));
  }

  void _onReplyCancelled(
    CommentReplyCancelled event,
    Emitter<CommentsState> emit,
  ) {
    final current = state;
    if (current is! CommentsLoaded) return;

    emit(current.copyWith(clearReplyingTo: true, clearSendError: true));
  }

  Future<void> _onSubmitted(
    CommentSubmitted event,
    Emitter<CommentsState> emit,
  ) async {
    final current = state;
    if (current is! CommentsLoaded || current.isSending) return;

    final replyingTo = current.replyingTo;
    // Una sola anidación: responder a una respuesta cuelga del comentario
    // original, no de la respuesta.
    final parentCommentId = replyingTo == null
        ? null
        : (replyingTo.parentCommentId ?? replyingTo.id);

    emit(current.copyWith(isSending: true, clearSendError: true));

    final result = await addComment(
      AddCommentParams(
        postId: current.postId,
        body: event.body,
        parentCommentId: parentCommentId,
      ),
    );

    result.fold(
      // El texto lo conserva la pantalla: aquí solo se cuenta qué pasó, con el
      // destinatario intacto para que reintentar envíe lo mismo.
      (failure) => emit(
        current.copyWith(isSending: false, sendError: failure.message),
      ),
      (comment) => emit(
        current.copyWith(
          comments: GetPostComments.threadComments([
            ...current.comments,
            comment,
          ]),
          clearReplyingTo: true,
          isSending: false,
          clearSendError: true,
        ),
      ),
    );
  }

  void _onSendErrorDismissed(
    CommentSendErrorDismissed event,
    Emitter<CommentsState> emit,
  ) {
    final current = state;
    if (current is! CommentsLoaded) return;

    emit(current.copyWith(clearSendError: true));
  }
}
