import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_datasource.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource remoteDataSource;

  NotificationsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() {
    return _guard(remoteDataSource.fetchNotifications);
  }

  @override
  Future<Either<Failure, int>> getUnreadCount() {
    return _guard(remoteDataSource.fetchUnreadCount);
  }

  @override
  Future<Either<Failure, void>> markNotificationRead(String notificationId) {
    return _guard(() => remoteDataSource.markAsRead(notificationId));
  }

  @override
  Future<Either<Failure, void>> markAllNotificationsRead() {
    return _guard(remoteDataSource.markAllAsRead);
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on UnauthenticatedException {
      return const Left(UnauthenticatedFailure());
    } on AuthException {
      return const Left(UnauthenticatedFailure());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException {
      return const Left(ServerFailure());
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }
}
