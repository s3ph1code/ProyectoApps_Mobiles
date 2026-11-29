/// El enlace con el que se comparte una publicación.
///
/// No lleva el texto de la publicación: es una referencia. Quien la reciba
/// necesita Doulapp y una sesión para leerla, así que compartirla no saca de
/// la app lo que se escribió en la comunidad.
class PostLink {
  PostLink._();

  /// Dominio de la app. Es el que se publicará con la app; mientras no exista
  /// el enlace sirve como referencia y no como página que se pueda abrir.
  static const host = 'https://doulapp.app';

  static String forPost(String postId) => '$host/community/posts/$postId';
}
