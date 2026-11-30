import 'package:flutter/material.dart';

/// Paleta central de Doulapp.
///
/// Identidad lavanda-violeta con acentos en rosa cálido sobre crema, pensada
/// para transmitir calma, cercanía y bienestar. Los contrastes de texto sobre
/// fondo cumplen WCAG AA.
///
/// Los nombres históricos (`sage*`) se conservan para no tocar las pantallas
/// que ya los consumen; su valor es ahora la nueva paleta. Los nombres
/// semánticos (`primary`, `secondary`, contenedores) son la forma preferida
/// para el código nuevo.
class AppColors {
  AppColors._();

  // --- Violeta lavanda (acción principal) -----------------------------------
  /// Color primario. Texto blanco encima cumple AA.
  static const sage = Color(0xFF7437BD);
  static const sageLight = Color(0xFFAD92D8);
  static const sageDark = Color(0xFF53258E);

  /// Violetas del degradado de las tarjetas destacadas.
  static const sageDeep = Color(0xFF582A92);
  static const sageMid = Color(0xFF9B61DB);

  // --- Rosa cálido (acento) -------------------------------------------------
  /// Acento rosado para reacciones y detalles. Se usa con texto [ink] encima,
  /// nunca con texto blanco.
  static const blush = Color(0xFFEAA5CA);
  static const blushContainer = Color(0xFFF9DDF0);

  // --- Contenedores suaves --------------------------------------------------
  static const primaryContainer = Color(0xFFEBDDFB);

  // --- Neutros --------------------------------------------------------------
  static const cream = Color(0xFFF9F0FC);
  static const beige = Color(0xFFE9DCF6);
  static const surface = Color(0xFFFFF9FE);

  static const ink = Color(0xFF341B4E);
  static const inkSoft = Color(0xFF69577E);

  /// Texto desactivado y pestañas sin seleccionar.
  static const inkMuted = Color(0xFF786B91);

  // --- Semánticos de estado -------------------------------------------------
  static const success = Color(0xFF5FA98A);
  static const warning = Color(0xFFD9A95C);
  static const error = Color(0xFFA52A51);

  // --- Líneas finas (ink al 9 % y 5,5 %) ------------------------------------
  static const line = Color(0xFFD9C8EC);
  static const lineSoft = Color(0xFFE9DDF3);

  // --- Alias semánticos (preferidos en código nuevo) ------------------------
  static const primary = sage;
  static const secondary = sageDark;
}
