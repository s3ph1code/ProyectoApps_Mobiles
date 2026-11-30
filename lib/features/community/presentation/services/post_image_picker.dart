import 'dart:typed_data';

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
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    return PostImage(
      bytes: bytes,
      mimeType: detectPostImageMimeType(bytes) ?? file.mimeType ?? 'unknown',
      fileName: file.name,
    );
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
