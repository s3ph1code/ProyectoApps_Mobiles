import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/community/domain/entities/post_image.dart';
import 'package:doulapp/features/community/domain/entities/post_media_item.dart';
import 'package:doulapp/features/community/domain/repositories/community_repository.dart';
import 'package:doulapp/features/community/domain/usecases/upload_post_media.dart';
import 'package:doulapp/features/community/presentation/services/post_image_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCommunityRepository extends Mock implements CommunityRepository {}

void main() {
  late MockCommunityRepository repository;
  late UploadPostMedia useCase;

  final jpgBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2]);
  final pngBytes = Uint8List.fromList([
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ]);
  final validJpg = PostImage(bytes: jpgBytes, mimeType: 'image/jpeg');
  final validPng = PostImage(bytes: pngBytes, mimeType: 'image/png');

  const uploaded = [
    PostMediaItem(
      id: 'm1',
      url: 'http://localhost/post-media/u1/p1/1_0.jpg',
      storageKey: 'u1/p1/1_0.jpg',
      mimeType: 'image/jpeg',
      sizeBytes: 6,
      position: 0,
    ),
  ];

  setUp(() {
    repository = MockCommunityRepository();
    useCase = UploadPostMedia(repository);
    when(
      () => repository.uploadPostMedia(
        postId: any(named: 'postId'),
        images: any(named: 'images'),
      ),
    ).thenAnswer((_) async => const Right(uploaded));
  });

  group('UploadPostMedia', () {
    test('sube hasta 3 imágenes válidas JPG o PNG', () async {
      final result = await useCase(
        UploadPostMediaParams(
          postId: 'p1',
          images: [validJpg, validPng, validJpg],
        ),
      );

      expect(result, const Right<Failure, List<PostMediaItem>>(uploaded));
      verify(
        () => repository.uploadPostMedia(
          postId: 'p1',
          images: [validJpg, validPng, validJpg],
        ),
      ).called(1);
    });

    test('con lista vacía devuelve lista vacía sin llamar al repositorio', () async {
      final result = await useCase(
        const UploadPostMediaParams(postId: 'p1', images: []),
      );

      expect(result, const Right<Failure, List<PostMediaItem>>([]));
      verifyZeroInteractions(repository);
    });

    test('rechaza más de 3 imágenes', () async {
      final result = await useCase(
        UploadPostMediaParams(
          postId: 'p1',
          images: [validJpg, validPng, validJpg, validPng],
        ),
      );

      expect(
        result,
        const Left<Failure, List<PostMediaItem>>(PostMediaTooManyFailure()),
      );
      verifyZeroInteractions(repository);
    });

    test('rechaza formatos distintos a JPG o PNG', () async {
      final webp = PostImage(
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        mimeType: 'image/webp',
      );
      final result = await useCase(
        UploadPostMediaParams(postId: 'p1', images: [webp]),
      );

      expect(
        result,
        const Left<Failure, List<PostMediaItem>>(
          PostMediaTypeNotAllowedFailure(),
        ),
      );
      verifyZeroInteractions(repository);
    });

    test('rechaza imágenes vacías', () async {
      final empty = PostImage(bytes: Uint8List(0), mimeType: 'image/jpeg');
      final result = await useCase(
        UploadPostMediaParams(postId: 'p1', images: [empty]),
      );

      expect(
        result,
        const Left<Failure, List<PostMediaItem>>(
          PostMediaTypeNotAllowedFailure(),
        ),
      );
      verifyZeroInteractions(repository);
    });

    test('rechaza imágenes mayores a 5 MB', () async {
      final huge = PostImage(
        bytes: Uint8List(UploadPostMedia.maxBytes + 1),
        mimeType: 'image/png',
      );
      final result = await useCase(
        UploadPostMediaParams(postId: 'p1', images: [huge]),
      );

      expect(
        result,
        const Left<Failure, List<PostMediaItem>>(PostMediaTooLargeFailure()),
      );
      verifyZeroInteractions(repository);
    });
  });

  group('detectPostImageMimeType', () {
    test('reconoce JPG y PNG por sus bytes iniciales e ignora otros', () {
      expect(detectPostImageMimeType(jpgBytes), 'image/jpeg');
      expect(detectPostImageMimeType(pngBytes), 'image/png');
      expect(
        detectPostImageMimeType(Uint8List.fromList('RIFFxxxxWEBP'.codeUnits)),
        isNull,
      );
      expect(detectPostImageMimeType(Uint8List(0)), isNull);
    });
  });
}
