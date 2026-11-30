import 'package:equatable/equatable.dart';

/// Imagen adjunta ya almacenada y vinculada a una publicación (`post_media` +
/// `media_assets`).
class PostMediaItem extends Equatable {
  final String id;
  final String url;
  final String storageKey;
  final String mimeType;
  final int sizeBytes;
  final int position;
  final String? caption;

  const PostMediaItem({
    required this.id,
    required this.url,
    required this.storageKey,
    required this.mimeType,
    required this.sizeBytes,
    this.position = 0,
    this.caption,
  });

  @override
  List<Object?> get props => [
    id,
    url,
    storageKey,
    mimeType,
    sizeBytes,
    position,
    caption,
  ];
}
