import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

import '../../domain/entities/post_image.dart';

/// Elige una imagen del dispositivo para adjuntarla a una publicación.
/// Existe como abstracción para que la pantalla no dependa del plugin y se
/// pueda probar con un doble.
abstract class PostImagePicker {
  /// Devuelve `null` si la usuaria cierra el selector sin elegir nada.
  Future<PostImage?> pickImage();
}

/// Implementación con `image_picker` (dependencia ya presente en el proyecto
/// desde S2-11, sin agregar paquetes nuevos).
class ImagePickerPostImagePicker implements PostImagePicker {
  final ImagePicker _picker;

  ImagePickerPostImagePicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  @override
  Future<PostImage?> pickImage() async {
    // En Android/iOS el plugin ya reduce y comprime; en escritorio lo ignora.
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxSide.toDouble(),
      maxHeight: _maxSide.toDouble(),
      imageQuality: 85,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    final mime = detectPostImageMimeType(bytes);
    if (mime != null && bytes.length <= _maxBytesAsIs) {
      return PostImage(bytes: bytes, mimeType: mime, fileName: file.name);
    }

    // Fotos muy pesadas o en otro formato (HEIC, WEBP...): se reducen y se
    // convierten a PNG para que cumplan el límite de subida.
    final converted = await _shrinkToPng(bytes);
    if (converted == null) {
      return PostImage(
        bytes: bytes,
        mimeType: mime ?? file.mimeType ?? 'unknown',
        fileName: file.name,
      );
    }
    final baseName = file.name.contains('.')
        ? file.name.substring(0, file.name.lastIndexOf('.'))
        : file.name;
    return PostImage(
      bytes: converted,
      mimeType: 'image/png',
      fileName: '$baseName.png',
    );
  }

  static const _maxSide = 1600;
  static const _maxBytesAsIs = 4 * 1024 * 1024;

  static Future<Uint8List?> _shrinkToPng(Uint8List bytes) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final codec = await ui.instantiateImageCodecWithSize(
        buffer,
        getTargetSize: (width, height) {
          // PNG pesa más que JPG: se limita a 1080 px de lado mayor.
          const side = 1080;
          if (width <= side && height <= side) {
            return ui.TargetImageSize(width: width, height: height);
          }
          return width >= height
              ? const ui.TargetImageSize(width: side)
              : const ui.TargetImageSize(height: side);
        },
      );
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      frame.image.dispose();
      codec.dispose();
      return data?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }
}

/// Reconoce JPG y PNG por sus primeros bytes sin confiar en la extensión del
/// nombre. Devuelve `null` para cualquier otro formato.
String? detectPostImageMimeType(Uint8List bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return 'image/png';
  }
  return null;
}
