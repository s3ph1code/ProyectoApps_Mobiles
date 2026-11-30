import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../domain/usecases/add_comment.dart';
import '../bloc/comments_bloc.dart';
import '../bloc/comments_event.dart';
import '../bloc/comments_state.dart';
import '../utils/community_format.dart';

/// Cuadro para comentar o responder, anclado abajo para escribir con una mano.
///
/// Si el envío falla el texto se queda escrito: así se puede reintentar sin
/// volver a escribirlo.
class CommentComposer extends StatefulWidget {
  const CommentComposer({super.key});

  @override
  State<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<CommentComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final body = _controller.text.trim();
    if (body.isEmpty) return;
    context.read<CommentsBloc>().add(CommentSubmitted(body));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<CommentsBloc, CommentsState>(
      // El texto solo se borra cuando el comentario quedó publicado.
      listenWhen: (previous, current) =>
          previous is CommentsLoaded &&
          current is CommentsLoaded &&
          previous.isSending &&
          !current.isSending &&
          current.sendError == null,
      listener: (context, state) => _controller.clear(),
      builder: (context, state) {
        if (state is! CommentsLoaded) return const SizedBox.shrink();

        final replyingTo = state.replyingTo;
        final isSending = state.isSending;

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xF5FFFFFF), Color(0xC9F5E6FF)],
            ),
            border: Border(top: BorderSide(color: AppColors.lineSoft)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (replyingTo != null) ...[
                Row(
                  key: const Key('comment_replying_to'),
                  children: [
                    const Icon(
                      Icons.reply_rounded,
                      size: 16,
                      color: AppColors.sageDark,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Respondiendo a ${authorLabel(replyingTo.authorName)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.sageDark,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('comment_reply_cancel'),
                      onPressed: () => context.read<CommentsBloc>().add(
                        const CommentReplyCancelled(),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      tooltip: 'Comentar la publicación',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('comment_field'),
                      controller: _controller,
                      enabled: !isSending,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: AddComment.maxBodyLength,
                      textCapitalization: TextCapitalization.sentences,
                      keyboardType: TextInputType.multiline,
                      // El contador solo aparece cerca del límite.
                      buildCounter:
                          (
                            _, {
                            required currentLength,
                            required isFocused,
                            maxLength,
                          }) => currentLength < 900
                          ? null
                          : Text(
                              '$currentLength/${maxLength ?? ''}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.inkSoft,
                              ),
                            ),
                      decoration: InputDecoration(
                        hintText: replyingTo == null
                            ? 'Escribe un comentario'
                            : 'Escribe tu respuesta',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    // Alinea el botón con la primera línea del campo aunque
                    // crezca el texto.
                    padding: const EdgeInsets.only(bottom: 2),
                    child: isSending
                        ? const SizedBox(
                            key: Key('comment_sending'),
                            width: 48,
                            height: 48,
                            child: Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          )
                        : IconButton.filled(
                            key: const Key('comment_send'),
                            onPressed: _send,
                            icon: const Icon(Icons.send_rounded, size: 20),
                            tooltip: replyingTo == null
                                ? 'Enviar comentario'
                                : 'Enviar respuesta',
                          ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
