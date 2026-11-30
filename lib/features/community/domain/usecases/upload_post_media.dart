import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_image.dart';
import '../entities/post_media_item.dart';
import '../repositories/community_repository.dart';

/// Valida y sube hasta [maxImages] imágenes (JPG o PNG, máximo [maxBytes]
/// cada una) y las enlaza a una publicación en `media_assets` y `post_media`.
class UploadPostMedia
    implements UseCase<List<PostMediaItem>, UploadPostMediaParams> {
  static const maxImages = 3;
  static const maxBytes = 5 * 1024 * 1024;
  static const allowedMimeTypes = {'image/jpeg', 'image/png'};

  final CommunityRepository repository;

  UploadPostMedia(this.repository);

  /// Valida una sola imagen antes de agregarla al borrador. Devuelve `null` si
  /// cumple las reglas de formato y tamaño.
  static Failure? validateImage(PostImage image) {
    if (image.bytes.isEmpty || !allowedMimeTypes.contains(image.mimeType)) {
      return const PostMediaTypeNotAllowedFailure();
    }
    if (image.bytes.length > maxBytes) {
      return const PostMediaTooLargeFailure();
    }
    return null;
  }

  /// Valida la lista completa de imágenes antes de subirlas.
  static Failure? validateImages(List<PostImage> images) {
    if (images.length > maxImages) {
      return const PostMediaTooManyFailure();
    }
    for (final image in images) {
      final error = validateImage(image);
      if (error != null) return error;
    }
    return null;
  }

  @override
  Future<Either<Failure, List<PostMediaItem>>> call(
    UploadPostMediaParams params,
  ) {
    if (params.images.isEmpty) {
      return Future.value(const Right(<PostMediaItem>[]));
    }

    final validationError = validateImages(params.images);
    if (validationError != null) {
      return Future.value(Left(validationError));
    }

    return repository.uploadPostMedia(
      postId: params.postId,
      images: params.images,
    );
  }
}

class UploadPostMediaParams extends Equatable {
  final String postId;
  final List<PostImage> images;

  const UploadPostMediaParams({required this.postId, required this.images});

  @override
  List<Object?> get props => [postId, images];
}
