import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/community/domain/entities/post_image.dart';
import 'package:doulapp/features/community/domain/entities/post_media_item.dart';
import 'package:doulapp/features/community/domain/entities/post_type.dart';
import 'package:doulapp/features/community/domain/entities/post_visibility.dart';
import 'package:doulapp/features/community/domain/usecases/create_post.dart';
import 'package:doulapp/features/community/domain/usecases/get_community_categories.dart';
import 'package:doulapp/features/community/domain/usecases/upload_post_media.dart';
import 'package:doulapp/features/community/presentation/bloc/create_post_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/create_post_event.dart';
import 'package:doulapp/features/community/presentation/bloc/create_post_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fixtures.dart';

class MockGetCommunityCategories extends Mock
    implements GetCommunityCategories {}

class MockCreatePost extends Mock implements CreatePost {}

class MockUploadPostMedia extends Mock implements UploadPostMedia {}

void main() {
  late MockGetCommunityCategories getCategories;
  late MockCreatePost createPost;
  late MockUploadPostMedia uploadPostMedia;

  final jpg = PostImage(
    bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
    mimeType: 'image/jpeg',
  );
  final png = PostImage(
    bytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
    mimeType: 'image/png',
  );
  final created = makePost('nuevo');
  const uploaded = [
    PostMediaItem(
      id: 'm1',
      url: 'http://localhost/post-media/u1/nuevo/0.jpg',
      storageKey: 'u1/nuevo/0.jpg',
      mimeType: 'image/jpeg',
      sizeBytes: 4,
    ),
  ];

  final filled = CreatePostState(
    status: CreatePostStatus.editing,
    categories: testCategories,
    selectedCategoryIds: const {'cat-1'},
    body: 'Comparto este momento',
    images: [jpg],
  );

  CreatePostBloc build() => CreatePostBloc(
    getCommunityCategories: getCategories,
    createPost: createPost,
    uploadPostMedia: uploadPostMedia,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const CreatePostParams(
        type: PostType.message,
        body: '',
        visibility: PostVisibility.community,
        categoryIds: [],
      ),
    );
    registerFallbackValue(const UploadPostMediaParams(postId: 'p', images: []));
  });

  setUp(() {
    getCategories = MockGetCommunityCategories();
    createPost = MockCreatePost();
    uploadPostMedia = MockUploadPostMedia();
    when(
      () => getCategories(any()),
    ).thenAnswer((_) async => const Right(testCategories));
    when(() => createPost(any())).thenAnswer((_) async => Right(created));
    when(
      () => uploadPostMedia(any()),
    ).thenAnswer((_) async => const Right(uploaded));
  });

  blocTest<CreatePostBloc, CreatePostState>(
    'agrega y quita imágenes válidas del borrador',
    build: build,
    seed: () => const CreatePostState(status: CreatePostStatus.editing),
    act: (bloc) => bloc
      ..add(CreatePostImageAdded(jpg))
      ..add(CreatePostImageAdded(png))
      ..add(const CreatePostImageRemoved(0)),
    expect: () => [
      CreatePostState(status: CreatePostStatus.editing, images: [jpg]),
      CreatePostState(status: CreatePostStatus.editing, images: [jpg, png]),
      CreatePostState(status: CreatePostStatus.editing, images: [png]),
    ],
  );

  blocTest<CreatePostBloc, CreatePostState>(
    'rechaza una imagen no permitida con mensaje claro sin agregarla',
    build: build,
    seed: () => const CreatePostState(status: CreatePostStatus.editing),
    act: (bloc) => bloc.add(
      CreatePostImageAdded(
        PostImage(bytes: Uint8List.fromList([1, 2, 3]), mimeType: 'image/webp'),
      ),
    ),
    expect: () => [
      CreatePostState(
        status: CreatePostStatus.editing,
        errorMessage: const PostMediaTypeNotAllowedFailure().message,
      ),
    ],
  );

  blocTest<CreatePostBloc, CreatePostState>(
    'rechaza una cuarta imagen cuando ya hay 3',
    build: build,
    seed: () => CreatePostState(
      status: CreatePostStatus.editing,
      images: [jpg, png, jpg],
    ),
    act: (bloc) => bloc.add(CreatePostImageAdded(png)),
    expect: () => [
      CreatePostState(
        status: CreatePostStatus.editing,
        images: [jpg, png, jpg],
        errorMessage: const PostMediaTooManyFailure().message,
      ),
    ],
  );

  blocTest<CreatePostBloc, CreatePostState>(
    'publica y sube las imágenes adjuntas antes de cerrar en éxito',
    build: build,
    seed: () => filled,
    act: (bloc) => bloc.add(const CreatePostSubmitted()),
    expect: () => [
      filled.copyWith(status: CreatePostStatus.submitting),
      filled.copyWith(
        status: CreatePostStatus.success,
        createdPost: created.copyWith(media: uploaded),
      ),
    ],
    verify: (_) {
      verify(() => createPost(any())).called(1);
      verify(
        () => uploadPostMedia(
          UploadPostMediaParams(postId: created.id, images: [jpg]),
        ),
      ).called(1);
    },
  );

  blocTest<CreatePostBloc, CreatePostState>(
    'si falla la subida conserva la publicación y reintentar no la duplica',
    build: build,
    seed: () => filled,
    setUp: () {
      var uploads = 0;
      when(() => uploadPostMedia(any())).thenAnswer((_) async {
        uploads++;
        if (uploads == 1) return const Left(NetworkFailure());
        return const Right(uploaded);
      });
    },
    act: (bloc) async {
      bloc.add(const CreatePostSubmitted());
      await bloc.stream.firstWhere((s) => s.hasMediaUploadFailure);
      bloc.add(const CreatePostMediaRetryRequested());
    },
    expect: () => [
      filled.copyWith(status: CreatePostStatus.submitting),
      filled.copyWith(
        status: CreatePostStatus.mediaUploadFailure,
        createdPost: created,
        errorMessage:
            'Tu publicación ya se guardó, pero no pudimos subir las imágenes. '
            '${const NetworkFailure().message}',
      ),
      filled.copyWith(
        status: CreatePostStatus.submitting,
        createdPost: created,
      ),
      filled.copyWith(
        status: CreatePostStatus.success,
        createdPost: created.copyWith(media: uploaded),
      ),
    ],
    verify: (_) {
      verify(() => createPost(any())).called(1);
      verify(() => uploadPostMedia(any())).called(2);
    },
  );

  blocTest<CreatePostBloc, CreatePostState>(
    'continuar sin imágenes cierra en éxito conservando la publicación guardada',
    build: build,
    seed: () => filled.copyWith(
      status: CreatePostStatus.mediaUploadFailure,
      createdPost: created,
      errorMessage: 'Error',
    ),
    act: (bloc) => bloc.add(const CreatePostContinueWithoutMediaRequested()),
    expect: () => [
      filled.copyWith(status: CreatePostStatus.success, createdPost: created),
    ],
  );
}
