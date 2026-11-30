import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/app_notification.dart';

abstract class NotificationsRepository {
  /// Lista de avisos de la usuaria de la sesión, del más reciente al más antiguo.
  Future<Either<Failure, List<AppNotification>>> getNotifications();

  /// Número de avisos no leídos de la usuaria de la sesión.
  Future<Either<Failure, int>> getUnreadCount();

  /// Marca un aviso como leído.
  Future<Either<Failure, void>> markNotificationRead(String notificationId);

  /// Marca todos los avisos pendientes de la usuaria como leídos.
  Future<Either<Failure, void>> markAllNotificationsRead();
}
