/// Tipo de aviso dentro de la aplicación; coincide con
/// `notifications.notification_type`.
enum NotificationType {
  comment('comment', 'Comentario'),
  reply('reply', 'Respuesta'),
  reaction('reaction', 'Reacción'),
  system('system', 'Aviso'),
  reminder('reminder', 'Recordatorio');

  const NotificationType(this.code, this.label);

  final String code;
  final String label;

  static NotificationType fromCode(String code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return system;
  }
}
