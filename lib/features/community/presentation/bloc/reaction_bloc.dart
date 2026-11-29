import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/remove_reaction.dart';
import '../../domain/usecases/set_reaction.dart';
import 'reaction_event.dart';
import 'reaction_state.dart';

/// Reaccionar a una publicación. El cambio se muestra al instante y, si el
/// servidor lo rechaza, vuelve a como estaba con un aviso.
class ReactionBloc extends Bloc<ReactionEvent, ReactionState> {
  final SetReaction setReaction;
  final RemoveReaction removeReaction;

  ReactionBloc({required this.setReaction, required this.removeReaction})
    : super(const ReactionState()) {
    on<ReactionToggled>(_onToggled);
    on<ReactionNoticeDismissed>(_onNoticeDismissed);
  }

  Future<void> _onToggled(
    ReactionToggled event,
    Emitter<ReactionState> emit,
  ) async {
    final postId = event.post.id;
    // Lo que se ve ahora: lo que cambió en esta pantalla o, si no, lo que
    // trajo el feed.
    final before =
        state.reactionFor(postId) ??
        PostReaction(
          mine: event.post.myReaction,
          count: event.post.reactionCount,
        );

    final removing = before.mine == event.type;
    final after = removing
        ? PostReaction(count: before.count - 1)
        : PostReaction(
            mine: event.type,
            // Reemplazar una reacción no cambia el total.
            count: before.mine == null ? before.count + 1 : before.count,
          );

    emit(
      state.copyWith(
        changed: {...state.changed, postId: after},
        noticeMessage: () => null,
      ),
    );

    final result = removing
        ? await removeReaction(RemoveReactionParams(postId: postId))
        : await setReaction(
            SetReactionParams(postId: postId, type: event.type),
          );

    result.fold(
      (failure) => emit(
        state.copyWith(
          changed: {...state.changed, postId: before},
          noticeMessage: () => _noticeFor(removing),
        ),
      ),
      (_) {},
    );
  }

  void _onNoticeDismissed(
    ReactionNoticeDismissed event,
    Emitter<ReactionState> emit,
  ) {
    emit(state.copyWith(noticeMessage: () => null));
  }

  String _noticeFor(bool removing) => removing
      ? 'No pudimos quitar tu reacción. Inténtalo de nuevo.'
      : 'No pudimos guardar tu reacción. Inténtalo de nuevo.';
}
