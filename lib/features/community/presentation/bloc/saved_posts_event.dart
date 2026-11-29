import 'package:equatable/equatable.dart';

import '../../domain/entities/post.dart';

sealed class SavedPostsEvent extends Equatable {
  const SavedPostsEvent();

  @override
  List<Object?> get props => [];
}

/// Carga (o reintenta) las publicaciones guardadas.
class SavedPostsRequested extends SavedPostsEvent {
  const SavedPostsRequested();
}

/// Guarda la publicación si no estaba guardada, o la quita si lo estaba.
class PostSaveToggled extends SavedPostsEvent {
  final Post post;

  const PostSaveToggled(this.post);

  @override
  List<Object?> get props => [post];
}

/// Quita el aviso (ya se mostró).
class SavedPostsNoticeDismissed extends SavedPostsEvent {
  const SavedPostsNoticeDismissed();
}
