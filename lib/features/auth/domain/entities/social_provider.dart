/// Proveedores de identidad externos admitidos para el inicio de sesión
/// social. El código coincide con el identificador del proveedor en Supabase.
enum SocialProvider {
  google('google', 'Google'),
  facebook('facebook', 'Facebook');

  const SocialProvider(this.code, this.label);

  /// Identificador del proveedor en Supabase Auth.
  final String code;

  /// Nombre visible en los botones.
  final String label;
}
