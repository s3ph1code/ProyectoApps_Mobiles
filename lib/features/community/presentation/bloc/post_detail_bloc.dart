import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_post_by_id.dart';
import 'post_detail_event.dart';
import 'post_detail_state.dart';

/// La publicación del detalle. Sus comentarios los lleva `CommentsBloc`.
class PostDetailBloc extends Bloc<PostDetailEvent, PostDetailState> {
  final GetPostById getPostById;

  PostDetailBloc({required this.getPostById})
    : super(const PostDetailLoading()) {
    on<PostDetailRequested>(_onRequested);
  }

  Future<void> _onRequested(
    PostDetailRequested event,
    Emitter<PostDetailState> emit,
  ) async {
    emit(const PostDetailLoading());

    final result = await getPostById(GetPostByIdParams(postId: event.postId));

    result.fold(
      (failure) => emit(PostDetailFailure(failure.message)),
      (post) => emit(PostDetailLoaded(post: post)),
    );
  }
}
