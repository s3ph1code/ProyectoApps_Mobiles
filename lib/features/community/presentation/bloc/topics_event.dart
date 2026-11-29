import 'package:equatable/equatable.dart';

sealed class TopicsEvent extends Equatable {
  const TopicsEvent();

  @override
  List<Object?> get props => [];
}

/// Carga (o reintenta) las categorías y los temas que sigue la usuaria.
class TopicsRequested extends TopicsEvent {
  const TopicsRequested();
}

/// Empieza o deja de seguir un tema.
class TopicFollowToggled extends TopicsEvent {
  final String categoryId;

  const TopicFollowToggled(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

/// Quita el aviso (ya se mostró).
class TopicsNoticeDismissed extends TopicsEvent {
  const TopicsNoticeDismissed();
}
