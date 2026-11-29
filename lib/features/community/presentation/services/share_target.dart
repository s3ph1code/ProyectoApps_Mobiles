import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// A dónde va lo que se comparte. Existe para que la pantalla y el BLoC no
/// dependan del portapapeles ni del sistema, y se puedan probar con un doble.
abstract class ShareTarget {
  /// `false` si no se pudo copiar.
  Future<bool> copy(String text);

  /// Abre WhatsApp con el texto listo para enviar. `false` si el sistema no
  /// pudo abrirlo (por ejemplo, si WhatsApp no está instalado).
  Future<bool> openWhatsApp(String text);
}

/// Usa lo que ya trae el sistema: el portapapeles y el enlace `wa.me`. No
/// agrega dependencias nuevas al proyecto.
class SystemShareTarget implements ShareTarget {
  const SystemShareTarget();

  @override
  Future<bool> copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return true;
    } on Exception {
      return false;
    }
  }

  @override
  Future<bool> openWhatsApp(String text) async {
    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');

    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
