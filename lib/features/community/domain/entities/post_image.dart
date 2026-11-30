import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Una imagen elegida por la usuaria para adjuntar a una publicación.
class PostImage extends Equatable {
  final Uint8List bytes;
  final String mimeType;
  final String? fileName;

  const PostImage({
    required this.bytes,
    required this.mimeType,
    this.fileName,
  });

  @override
  List<Object?> get props => [bytes, mimeType, fileName];
}
