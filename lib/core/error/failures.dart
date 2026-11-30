import 'package:equatable/equatable.dart';

/// Resultado de error que viaja de los repositorios hacia la presentación.
///
/// `message` ya está escrito en español y listo para mostrarse: explica qué
/// pasó y qué hacer. El BLoC lo reenvía tal cual, la UI no lo reescribe.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure()
    : super(
        'El correo o la contraseña no coinciden. Revísalos e inténtalo otra vez.',
      );
}

class EmailAlreadyRegisteredFailure extends Failure {
  const EmailAlreadyRegisteredFailure()
    : super('Ese correo ya tiene una cuenta. Inicia sesión o usa otro correo.');
}

class WeakPasswordFailure extends Failure {
  const WeakPasswordFailure()
    : super('La contraseña necesita al menos 8 caracteres.');
}

class InvalidEmailFailure extends Failure {
  const InvalidEmailFailure() : super('Ese correo no tiene un formato válido.');
}

class EmailNotConfirmedFailure extends Failure {
  const EmailNotConfirmedFailure()
    : super(
        'Falta confirmar tu correo. Abre el enlace que te enviamos y vuelve a entrar.',
      );
}

class TooManyAttemptsFailure extends Failure {
  const TooManyAttemptsFailure()
    : super(
        'Hubo demasiados intentos seguidos. Espera un momento y vuelve a probar.',
      );
}

class MissingNameFailure extends Failure {
  const MissingNameFailure()
    : super('Escribe cómo te gustaría que te llamemos.');
}

class NameTooLongFailure extends Failure {
  const NameTooLongFailure()
    : super('El nombre puede tener hasta 100 caracteres. Acórtalo un poco.');
}

class BioTooLongFailure extends Failure {
  const BioTooLongFailure()
    : super('Sobre ti puede tener hasta 280 caracteres. Acórtalo un poco.');
}

class AvatarTypeNotAllowedFailure extends Failure {
  const AvatarTypeNotAllowedFailure()
    : super('Esa imagen no es válida. Usa una foto JPG, PNG o WebP.');
}

class AvatarTooLargeFailure extends Failure {
  const AvatarTooLargeFailure()
    : super('La foto pesa más de 2 MB. Elige una más liviana.');
}

class MoodScoreRequiredFailure extends Failure {
  const MoodScoreRequiredFailure()
    : super('Elige cómo te sientes para poder guardar tu registro.');
}

class MoodNoteTooLongFailure extends Failure {
  const MoodNoteTooLongFailure()
    : super('La nota puede tener hasta 500 caracteres. Acórtala un poco.');
}

class ActivityNotFoundFailure extends Failure {
  const ActivityNotFoundFailure()
    : super('Esa actividad ya no está disponible. Elige otra de la lista.');
}

class ActivityTitleRequiredFailure extends Failure {
  const ActivityTitleRequiredFailure()
    : super('Escribe un título para la actividad.');
}

class ActivityTitleTooLongFailure extends Failure {
  const ActivityTitleTooLongFailure()
    : super('El título puede tener hasta 120 caracteres. Acórtalo un poco.');
}

class ActivityDescriptionRequiredFailure extends Failure {
  const ActivityDescriptionRequiredFailure()
    : super('Escribe una descripción breve para que se entienda la pausa.');
}

class ActivityCategoryRequiredFailure extends Failure {
  const ActivityCategoryRequiredFailure()
    : super('Elige una categoría para la actividad.');
}

class ActivityDurationInvalidFailure extends Failure {
  const ActivityDurationInvalidFailure()
    : super('La duración debe ser un número de minutos mayor a 0.');
}

class ActivityUrlInvalidFailure extends Failure {
  const ActivityUrlInvalidFailure()
    : super('El enlace debe empezar por http:// o https://.');
}

class NeedSelectionRequiredFailure extends Failure {
  const NeedSelectionRequiredFailure()
    : super('Elige al menos una opción para ver sugerencias.');
}

class PostNotFoundFailure extends Failure {
  const PostNotFoundFailure()
    : super('Esa publicación ya no está disponible. Vuelve a la comunidad.');
}

class EmptyPostBodyFailure extends Failure {
  const EmptyPostBodyFailure() : super('Escribe algo antes de publicar.');
}

class PostBodyTooLongFailure extends Failure {
  const PostBodyTooLongFailure()
    : super(
        'La publicación puede tener hasta 2000 caracteres. Acórtala un poco.',
      );
}

class PostCategoryRequiredFailure extends Failure {
  const PostCategoryRequiredFailure()
    : super(
        'Elige al menos una categoría para que otras madres te encuentren.',
      );
}

class EmptyCommentBodyFailure extends Failure {
  const EmptyCommentBodyFailure() : super('Escribe algo antes de enviar.');
}

class CommentBodyTooLongFailure extends Failure {
  const CommentBodyTooLongFailure()
    : super(
        'El comentario puede tener hasta 1000 caracteres. Acórtalo un poco.',
      );
}

class TopicNotFoundFailure extends Failure {
  const TopicNotFoundFailure()
    : super('Ese tema ya no está disponible. Elige otro de la lista.');
}

class UnauthenticatedFailure extends Failure {
  const UnauthenticatedFailure()
    : super('Tu sesión terminó. Inicia sesión para continuar.');
}

class NetworkFailure extends Failure {
  const NetworkFailure()
    : super('No hay conexión. Revisa tu internet y vuelve a intentarlo.');
}

class ServerFailure extends Failure {
  const ServerFailure()
    : super('El servicio no respondió. Inténtalo en un momento.');
}

class InvalidSessionFailure extends Failure {
  const InvalidSessionFailure()
    : super('No se encontró la sesión de la actividad.');
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure()
    : super('Algo no funcionó como esperábamos. Inténtalo de nuevo.');
}

class CannotBlockSelfFailure extends Failure {
  const CannotBlockSelfFailure() : super('No puedes bloquearte a ti misma.');
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure() : super('No tienes permiso para moderar contenido.');
}

class AdminForbiddenFailure extends Failure {
  const AdminForbiddenFailure()
    : super('Solo la administración puede gestionar roles.');
}

class RoleNotManageableFailure extends Failure {
  const RoleNotManageableFailure()
    : super('Desde aquí solo se asigna o quita el rol de moderadora.');
}

class CannotRemoveOwnAdminFailure extends Failure {
  const CannotRemoveOwnAdminFailure()
    : super('No puedes quitarte a ti misma el rol de administradora.');
}

class SearchTooShortFailure extends Failure {
  const SearchTooShortFailure()
    : super('Escribe al menos 2 letras para buscar.');
}

class InvalidReportTargetFailure extends Failure {
  const InvalidReportTargetFailure()
    : super('El reporte debe indicar una publicación o un comentario.');
}

class CannotReportOwnContentFailure extends Failure {
  const CannotReportOwnContentFailure()
    : super('No puedes reportar tu propio contenido.');
}

class ReportReasonRequiredFailure extends Failure {
  const ReportReasonRequiredFailure()
    : super('Elige un motivo para enviar el reporte.');
}

class ReportDetailsTooLongFailure extends Failure {
  const ReportDetailsTooLongFailure()
    : super(
        'Los detalles pueden tener hasta 500 caracteres. Acórtalos un poco.',
      );
}

class PostMediaTooManyFailure extends Failure {
  const PostMediaTooManyFailure()
    : super('Puedes adjuntar hasta 3 imágenes por publicación.');
}

class PostMediaTypeNotAllowedFailure extends Failure {
  const PostMediaTypeNotAllowedFailure()
    : super('Solo puedes adjuntar imágenes en formato JPG o PNG.');
}

class PostMediaTooLargeFailure extends Failure {
  const PostMediaTooLargeFailure()
    : super('Cada imagen puede pesar hasta 5 MB. Elige una más liviana.');
}
