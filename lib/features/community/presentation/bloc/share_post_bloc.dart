import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/post_link.dart';
import '../../domain/entities/share_channel.dart';
import '../../domain/usecases/share_post.dart';
import '../services/share_target.dart';
import 'share_post_event.dart';
import 'share_post_state.dart';

/// Compartir la referencia de una publicación y dejar constancia de por dónde.
///
/// Primero se comparte y después se registra: si el registro falla la usuaria
/// ya tiene el enlace, así que el aviso habla de lo que no se pudo guardar.
class SharePostBloc extends Bloc<SharePostEvent, SharePostState> {
  final SharePost sharePost;
  final ShareTarget target;

  SharePostBloc({required this.sharePost, required this.target})
    : super(const SharePostState()) {
    on<PostShareRequested>(_onShareRequested);
    on<SharePostNoticeDismissed>(_onNoticeDismissed);
  }

  Future<void> _onShareRequested(
    PostShareRequested event,
    Emitter<SharePostState> emit,
  ) async {
    if (state.isSharing) return;
    emit(const SharePostState(isSharing: true));

    final link = PostLink.forPost(event.postId);
    final shared = switch (event.channel) {
      ShareChannel.link => await target.copy(link),
      ShareChannel.whatsapp => await target.openWhatsApp(link),
      ShareChannel.other => await target.copy(link),
    };

    if (!shared) {
      emit(
        SharePostState(
          noticeMessage: event.channel == ShareChannel.whatsapp
              ? 'No pudimos abrir WhatsApp. Prueba copiando el enlace.'
              : 'No pudimos copiar el enlace. Inténtalo de nuevo.',
          isError: true,
          retryPostId: event.postId,
          retryChannel: event.channel,
        ),
      );
      return;
    }

    final result = await sharePost(
      SharePostParams(postId: event.postId, channel: event.channel),
    );

    result.fold(
      (failure) => emit(
        SharePostState(
          noticeMessage:
              'Compartimos el enlace, pero no pudimos registrarlo. '
              'Inténtalo de nuevo.',
          isError: true,
          retryPostId: event.postId,
          retryChannel: event.channel,
        ),
      ),
      (_) => emit(
        SharePostState(
          noticeMessage: event.channel == ShareChannel.whatsapp
              ? 'Abrimos WhatsApp con el enlace.'
              : 'Enlace copiado.',
        ),
      ),
    );
  }

  void _onNoticeDismissed(
    SharePostNoticeDismissed event,
    Emitter<SharePostState> emit,
  ) {
    emit(const SharePostState());
  }
}
