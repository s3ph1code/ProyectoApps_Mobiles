/// Cómo se acompaña una publicación sin escribir. Los códigos son los de la
/// restricción `reaction_type` de la tabla `reactions`.
enum ReactionType {
  support('support', 'Te apoyo'),
  thanks('thanks', 'Gracias'),
  same('same', 'Me pasa igual');

  const ReactionType(this.code, this.label);

  final String code;

  /// Etiqueta que lee la usuaria.
  final String label;

  /// `null` cuando no hay reacción o el código no es de los que la app
  /// conoce: antes eso que mostrar una reacción equivocada.
  static ReactionType? fromCode(String? code) {
    if (code == null) return null;
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }
}
