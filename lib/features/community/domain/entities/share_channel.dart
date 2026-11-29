/// Por dónde se compartió una publicación. Los códigos son los de la
/// restricción `channel` de la tabla `post_shares`.
enum ShareChannel {
  link('link', 'Copiar enlace'),
  whatsapp('whatsapp', 'Compartir por WhatsApp'),
  other('other', 'Otro');

  const ShareChannel(this.code, this.label);

  final String code;

  /// Etiqueta que lee la usuaria.
  final String label;

  static ShareChannel fromCode(String code) {
    for (final channel in values) {
      if (channel.code == code) return channel;
    }
    return other;
  }
}
