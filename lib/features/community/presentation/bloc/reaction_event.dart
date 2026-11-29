import 'package:equatable/equatable.dart';

import '../../domain/entities/post.dart';
import '../../domain/entities/reaction_type.dart';

sealed class ReactionEvent extends Equatable {
  const ReactionEvent();

  @override
  List<Object?> get props => [];
}

/// La usuaria tocó una reacción de [post]. Si ya era la suya se quita; si
/// tenía otra se reemplaza. [post] trae el punto de partida (su reacción y su
/// total) para las publicaciones que aún no cambiaron en esta pantalla.
class ReactionToggled extends ReactionEvent {
  final Post post;
  final ReactionType type;

  const ReactionToggled({required this.post, required this.type});

  @override
  List<Object?> get props => [post, type];
}

/// Quita el aviso de error (ya se mostró).
class ReactionNoticeDismissed extends ReactionEvent {
  const ReactionNoticeDismissed();
}
