import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/theme/app_theme.dart';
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
import 'package:doulapp/features/community/presentation/pages/create_post_page.dart';
import 'package:doulapp/features/community/presentation/services/post_image_picker.dart';
import 'package:doulapp/features/community/presentation/widgets/post_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fixtures.dart';

class MockGetCommunityCategories extends Mock
    implements GetCommunityCategories {}

class MockCreatePost extends Mock implements CreatePost {}

class MockUploadPostMedia extends Mock implements UploadPostMedia {}

class _FakePicker implements PostImagePicker {
  final List<PostImage?> queue;
  var _index = 0;

  _FakePicker(this.queue);

  @override
  Future<PostImage?> pickImage() async {
    if (_index >= queue.length) return null;
    return queue[_index++];
  }
}

void main() {
  // PNG válido mínimo de 1×1 píxel para que Image.memory decodifique sin error.
  final validPngBytes = Uint8List.fromList([
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0A,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0x00,
    0x01,
    0x00,
    0x00,
    0x05,
    0x00,
    0x01,
    0x0D,
    0x0A,
    0x2D,
    0xB4,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]);
  final validPng = PostImage(bytes: validPngBytes, mimeType: 'image/png');

  late MockGetCommunityCategories getCategories;
  late MockCreatePost createPost;
  late MockUploadPostMedia uploadPostMedia;

  void usePhone(WidgetTester t) {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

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
    when(
      () => createPost(any()),
    ).thenAnswer((_) async => Right(makePost('p-new')));
    when(
      () => uploadPostMedia(any()),
    ).thenAnswer((_) async => const Right(<PostMediaItem>[]));
  });

  testWidgets(
    'permite adjuntar vista previa y quitar una imagen en CreatePostPage',
    (t) async {
      usePhone(t);
      final bloc = CreatePostBloc(
        getCommunityCategories: getCategories,
        createPost: createPost,
        uploadPostMedia: uploadPostMedia,
      )..add(const CreatePostStarted());
      addTearDown(bloc.close);

      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider.value(
            value: bloc,
            child: CreatePostPage(imagePicker: _FakePicker([validPng])),
          ),
        ),
      );
      await t.pumpAndSettle();

      expect(find.text('Agregar imagen'), findsOneWidget);

      await t.ensureVisible(find.byKey(const Key('create_post_add_image')));
      await t.tap(find.byKey(const Key('create_post_add_image')));
      await t.pumpAndSettle();

      expect(
        find.byKey(const Key('create_post_image_preview_0')),
        findsOneWidget,
      );
      expect(find.text('Agregar otra imagen'), findsOneWidget);

      await t.tap(find.byKey(const Key('create_post_image_remove_0')));
      await t.pumpAndSettle();

      expect(
        find.byKey(const Key('create_post_image_preview_0')),
        findsNothing,
      );
      expect(find.text('Agregar imagen'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('muestra mensaje claro si la imagen supera el tamaño permitido', (
    t,
  ) async {
    usePhone(t);
    final huge = PostImage(
      bytes: Uint8List(UploadPostMedia.maxBytes + 1),
      mimeType: 'image/png',
    );
    final bloc = CreatePostBloc(
      getCommunityCategories: getCategories,
      createPost: createPost,
      uploadPostMedia: uploadPostMedia,
    )..add(const CreatePostStarted());
    addTearDown(bloc.close);

    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider.value(
          value: bloc,
          child: CreatePostPage(imagePicker: _FakePicker([huge])),
        ),
      ),
    );
    await t.pumpAndSettle();

    await t.ensureVisible(find.byKey(const Key('create_post_add_image')));
    await t.tap(find.byKey(const Key('create_post_add_image')));
    await t.pumpAndSettle();

    expect(find.text(const PostMediaTooLargeFailure().message), findsOneWidget);
    expect(find.byKey(const Key('create_post_image_preview_0')), findsNothing);
  });

  testWidgets(
    'si falla la subida ofrece Reintentar subida y Continuar sin imágenes',
    (t) async {
      usePhone(t);
      when(
        () => uploadPostMedia(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure()));

      final bloc = CreatePostBloc(
        getCommunityCategories: getCategories,
        createPost: createPost,
        uploadPostMedia: uploadPostMedia,
      )..add(const CreatePostStarted());
      addTearDown(bloc.close);

      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider.value(
            value: bloc,
            child: CreatePostPage(imagePicker: _FakePicker([validPng])),
          ),
        ),
      );
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('create_post_category_picker')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('create_post_category_cat-1')));
      await t.tap(find.byKey(const Key('create_post_category_done')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('create_post_body')), 'Con foto');
      await t.ensureVisible(find.byKey(const Key('create_post_add_image')));
      await t.tap(find.byKey(const Key('create_post_add_image')));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('create_post_submit')));
      await t.pumpAndSettle();

      expect(find.text('Reintentar subida'), findsOneWidget);
      expect(find.text('Continuar sin imágenes'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'PostCard muestra las imágenes adjuntas en el feed y en el detalle',
    (t) async {
      usePhone(t);
      final postWithMedia = makePost('p-media').copyWith(
        media: const [
          PostMediaItem(
            id: 'm1',
            url: 'http://localhost/post-media/u1/p-media/0.jpg',
            storageKey: 'u1/p-media/0.jpg',
            mimeType: 'image/jpeg',
            sizeBytes: 100,
            position: 0,
          ),
          PostMediaItem(
            id: 'm2',
            url: 'http://localhost/post-media/u1/p-media/1.png',
            storageKey: 'u1/p-media/1.png',
            mimeType: 'image/png',
            sizeBytes: 120,
            position: 1,
          ),
        ],
      );

      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ListView(
              children: [
                PostCard(post: postWithMedia),
                const SizedBox(height: 16),
                PostCard(post: postWithMedia, expanded: true),
              ],
            ),
          ),
        ),
      );
      await t.pump();

      expect(
        find.byKey(const Key('post_media_gallery_p-media')),
        findsNWidgets(2),
      );
      expect(find.byKey(const Key('post_media_item_m1')), findsNWidgets(2));
      expect(find.byKey(const Key('post_media_item_m2')), findsNWidgets(2));
      expect(t.takeException(), isNull);
    },
  );
}
