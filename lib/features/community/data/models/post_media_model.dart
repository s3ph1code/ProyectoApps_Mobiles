import '../../domain/entities/post_media_item.dart';

class PostMediaModel extends PostMediaItem {
  const PostMediaModel({
    required super.id,
    required super.url,
    required super.storageKey,
    required super.mimeType,
    required super.sizeBytes,
    super.position,
    super.caption,
  });

  factory PostMediaModel.fromJson(
    Map<String, dynamic> json, {
    String Function(String storageKey)? resolveUrl,
  }) {
    final storageKey = json['storage_key'] as String;
    final resolved = resolveUrl != null
        ? resolveUrl(storageKey)
        : (json['url'] as String? ?? storageKey);

    return PostMediaModel(
      id: json['id'] as String,
      url: resolved,
      storageKey: storageKey,
      mimeType: json['mime_type'] as String? ?? 'image/jpeg',
      sizeBytes: (json['size_bytes'] as num?)?.toInt() ?? 0,
      position: (json['position'] as num?)?.toInt() ?? 0,
      caption: json['caption'] as String?,
    );
  }
}
