import 'package:equatable/equatable.dart';

import '../../domain/entities/post.dart';

sealed class SavedPostsState extends Equatable {
  const SavedPostsState();

  @override
  List<Object?> get props => [];
}

class SavedPostsLoading extends SavedPostsState {
  const SavedPostsLoading();
}

/// Las publicaciones guardadas, de la más reciente a la más antigua.
///
/// [savedIds] es lo que miran los botones de guardar del feed y del detalle.
/// [noticeMessage] avisa de un cambio que no se pudo guardar.
class SavedPostsLoaded extends SavedPostsState {
  final List<Post> posts;
  final Set<String> savedIds;
  final String? noticeMessage;

  const SavedPostsLoaded({
    required this.posts,
    required this.savedIds,
    this.noticeMessage,
  });

  bool get isEmpty => posts.isEmpty;

  bool isSaved(String postId) => savedIds.contains(postId);

  SavedPostsLoaded copyWith({
    List<Post>? posts,
    Set<String>? savedIds,
    String? Function()? noticeMessage,
  }) {
    return SavedPostsLoaded(
      posts: posts ?? this.posts,
      savedIds: savedIds ?? this.savedIds,
      noticeMessage: noticeMessage != null
          ? noticeMessage()
          : this.noticeMessage,
    );
  }

  @override
  List<Object?> get props => [posts, savedIds, noticeMessage];
}

class SavedPostsFailure extends SavedPostsState {
  final String message;

  const SavedPostsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
