import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/get_saved_posts.dart';
import '../../domain/usecases/save_post.dart';
import '../../domain/usecases/unsave_post.dart';
import 'saved_posts_event.dart';
import 'saved_posts_state.dart';

/// Las publicaciones guardadas y el botón de guardar del feed y del detalle.
/// El cambio se ve al instante y vuelve atrás si el servidor lo rechaza.
class SavedPostsBloc extends Bloc<SavedPostsEvent, SavedPostsState> {
  final GetSavedPosts getSavedPosts;
  final SavePost savePost;
  final UnsavePost unsavePost;

  SavedPostsBloc({
    required this.getSavedPosts,
    required this.savePost,
    required this.unsavePost,
  }) : super(const SavedPostsLoading()) {
    on<SavedPostsRequested>(_onRequested);
    on<PostSaveToggled>(_onSaveToggled);
    on<SavedPostsNoticeDismissed>(_onNoticeDismissed);
  }

  Future<void> _onRequested(
    SavedPostsRequested event,
    Emitter<SavedPostsState> emit,
  ) async {
    emit(const SavedPostsLoading());

    final result = await getSavedPosts(const NoParams());

    result.fold(
      (failure) => emit(SavedPostsFailure(failure.message)),
      (posts) => emit(
        SavedPostsLoaded(
          posts: posts,
          savedIds: posts.map((p) => p.id).toSet(),
        ),
      ),
    );
  }

  Future<void> _onSaveToggled(
    PostSaveToggled event,
    Emitter<SavedPostsState> emit,
  ) async {
    final current = state;
    if (current is! SavedPostsLoaded) return;

    final postId = event.post.id;
    final removing = current.isSaved(postId);

    emit(
      SavedPostsLoaded(
        posts: removing
            ? current.posts.where((p) => p.id != postId).toList()
            : [event.post, ...current.posts],
        savedIds: removing
            ? (Set<String>.from(current.savedIds)..remove(postId))
            : (Set<String>.from(current.savedIds)..add(postId)),
      ),
    );

    final result = removing
        ? await unsavePost(UnsavePostParams(postId: postId))
        : await savePost(SavePostParams(postId: postId));

    result.fold(
      // Vuelve a la lista de antes, no a una reconstruida: así no se pierde el
      // orden ni las publicaciones que no se tocaron.
      (failure) => emit(
        SavedPostsLoaded(
          posts: List<Post>.from(current.posts),
          savedIds: Set<String>.from(current.savedIds),
          noticeMessage: removing
              ? 'No pudimos quitarla de guardadas. Inténtalo de nuevo.'
              : 'No pudimos guardar la publicación. Inténtalo de nuevo.',
        ),
      ),
      (_) {},
    );
  }

  void _onNoticeDismissed(
    SavedPostsNoticeDismissed event,
    Emitter<SavedPostsState> emit,
  ) {
    final current = state;
    if (current is! SavedPostsLoaded) return;

    emit(current.copyWith(noticeMessage: () => null));
  }
}
