import 'package:equatable/equatable.dart';

import '../../domain/entities/reaction_type.dart';

/// Cómo quedó una publicación después de reaccionar: la reacción de la
/// usuaria y el total que se muestra.
class PostReaction extends Equatable {
  final ReactionType? mine;
  final int count;

  const PostReaction({this.mine, required this.count});

  @override
  List<Object?> get props => [mine, count];
}

/// Las reacciones que cambiaron en esta pantalla.
///
/// Solo guarda las publicaciones que la usuaria tocó: las demás se muestran
/// con lo que trajo el feed. [noticeMessage] avisa de un cambio que no se
/// pudo guardar.
class ReactionState extends Equatable {
  final Map<String, PostReaction> changed;
  final String? noticeMessage;

  const ReactionState({this.changed = const {}, this.noticeMessage});

  /// La reacción y el total de [postId], o `null` si no cambió aquí.
  PostReaction? reactionFor(String postId) => changed[postId];

  ReactionState copyWith({
    Map<String, PostReaction>? changed,
    String? Function()? noticeMessage,
  }) {
    return ReactionState(
      changed: changed ?? this.changed,
      noticeMessage: noticeMessage != null
          ? noticeMessage()
          : this.noticeMessage,
    );
  }

  @override
  List<Object?> get props => [changed, noticeMessage];
}
