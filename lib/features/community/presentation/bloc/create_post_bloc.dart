import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/create_post.dart';
import '../../domain/usecases/get_community_categories.dart';
import '../../domain/usecases/upload_post_media.dart';
import 'create_post_event.dart';
import 'create_post_state.dart';

class CreatePostBloc extends Bloc<CreatePostEvent, CreatePostState> {
  final GetCommunityCategories getCommunityCategories;
  final CreatePost createPost;
  final UploadPostMedia? uploadPostMedia;

  CreatePostBloc({
    required this.getCommunityCategories,
    required this.createPost,
    this.uploadPostMedia,
  }) : super(const CreatePostState()) {
    on<CreatePostStarted>(_onStarted);
    on<CreatePostTypeChanged>(
      (event, emit) => emit(state.copyWith(type: event.type, clearError: true)),
    );
    on<CreatePostVisibilityChanged>(
      (event, emit) =>
          emit(state.copyWith(visibility: event.visibility, clearError: true)),
    );
    on<CreatePostBodyChanged>(
      (event, emit) => emit(state.copyWith(body: event.body, clearError: true)),
    );
    on<CreatePostCategoryToggled>(_onCategoryToggled);
    on<CreatePostImageAdded>(_onImageAdded);
    on<CreatePostImageRemoved>(_onImageRemoved);
    on<CreatePostSubmitted>(_onSubmitted);
    on<CreatePostMediaRetryRequested>(_onMediaRetryRequested);
    on<CreatePostContinueWithoutMediaRequested>(_onContinueWithoutMedia);
  }

  Future<void> _onStarted(
    CreatePostStarted event,
    Emitter<CreatePostState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CreatePostStatus.loadingCategories,
        clearError: true,
      ),
    );

    final result = await getCommunityCategories(const NoParams());

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CreatePostStatus.categoriesFailure,
          errorMessage: failure.message,
        ),
      ),
      (categories) => emit(
        state.copyWith(
          status: CreatePostStatus.editing,
          categories: categories,
          clearError: true,
        ),
      ),
    );
  }

  void _onCategoryToggled(
    CreatePostCategoryToggled event,
    Emitter<CreatePostState> emit,
  ) {
    final selected = {...state.selectedCategoryIds};
    if (!selected.remove(event.categoryId)) selected.add(event.categoryId);
    emit(state.copyWith(selectedCategoryIds: selected, clearError: true));
  }

  void _onImageAdded(
    CreatePostImageAdded event,
    Emitter<CreatePostState> emit,
  ) {
    if (state.isSubmitting) return;

    if (state.images.length >= UploadPostMedia.maxImages) {
      emit(
        state.copyWith(
          errorMessage: const PostMediaTooManyFailure().message,
        ),
      );
      return;
    }

    final validationError = UploadPostMedia.validateImage(event.image);
    if (validationError != null) {
      emit(state.copyWith(errorMessage: validationError.message));
      return;
    }

    emit(
      state.copyWith(
        images: [...state.images, event.image],
        clearError: true,
      ),
    );
  }

  void _onImageRemoved(
    CreatePostImageRemoved event,
    Emitter<CreatePostState> emit,
  ) {
    if (state.isSubmitting) return;
    if (event.index < 0 || event.index >= state.images.length) return;

    final updated = [...state.images]..removeAt(event.index);
    emit(state.copyWith(images: updated, clearError: true));
  }

  Future<void> _onSubmitted(
    CreatePostSubmitted event,
    Emitter<CreatePostState> emit,
  ) async {
    if (state.status == CreatePostStatus.mediaUploadFailure &&
        state.createdPost != null) {
      emit(
        state.copyWith(status: CreatePostStatus.submitting, clearError: true),
      );
      await _uploadImages(state.createdPost!, emit);
      return;
    }
    if (state.status != CreatePostStatus.editing) return;

    emit(state.copyWith(status: CreatePostStatus.submitting, clearError: true));

    final result = await createPost(
      CreatePostParams(
        type: state.type,
        body: state.body,
        visibility: state.visibility,
        categoryIds: state.selectedCategoryIds.toList(),
      ),
    );

    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: CreatePostStatus.editing,
          errorMessage: failure.message,
        ),
      ),
      (post) async {
        if (state.images.isEmpty || uploadPostMedia == null) {
          emit(
            state.copyWith(
              status: CreatePostStatus.success,
              createdPost: post,
            ),
          );
          return;
        }
        await _uploadImages(post, emit);
      },
    );
  }

  Future<void> _onMediaRetryRequested(
    CreatePostMediaRetryRequested event,
    Emitter<CreatePostState> emit,
  ) async {
    final post = state.createdPost;
    if (post == null || state.isSubmitting) return;
    if (state.images.isEmpty) {
      emit(state.copyWith(status: CreatePostStatus.success, clearError: true));
      return;
    }
    emit(state.copyWith(status: CreatePostStatus.submitting, clearError: true));
    await _uploadImages(post, emit);
  }

  void _onContinueWithoutMedia(
    CreatePostContinueWithoutMediaRequested event,
    Emitter<CreatePostState> emit,
  ) {
    if (state.createdPost == null || state.isSubmitting) return;
    emit(state.copyWith(status: CreatePostStatus.success, clearError: true));
  }

  Future<void> _uploadImages(Post post, Emitter<CreatePostState> emit) async {
    final uploader = uploadPostMedia;
    if (uploader == null || state.images.isEmpty) {
      emit(
        state.copyWith(
          status: CreatePostStatus.success,
          createdPost: post,
          clearError: true,
        ),
      );
      return;
    }

    final uploadResult = await uploader(
      UploadPostMediaParams(postId: post.id, images: state.images),
    );

    uploadResult.fold(
      (failure) => emit(
        state.copyWith(
          status: CreatePostStatus.mediaUploadFailure,
          createdPost: post,
          errorMessage:
              'Tu publicación ya se guardó, pero no pudimos subir las imágenes. '
              '${failure.message}',
        ),
      ),
      (media) => emit(
        state.copyWith(
          status: CreatePostStatus.success,
          createdPost: post.copyWith(media: media),
          clearError: true,
        ),
      ),
    );
  }
}
