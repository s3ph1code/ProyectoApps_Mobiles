import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

class MarkNotificationRead
    implements UseCase<void, MarkNotificationReadParams> {
  final NotificationsRepository repository;

  MarkNotificationRead(this.repository);

  @override
  Future<Either<Failure, void>> call(MarkNotificationReadParams params) {
    return repository.markNotificationRead(params.notificationId);
  }
}

class MarkNotificationReadParams extends Equatable {
  final String notificationId;

  const MarkNotificationReadParams(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}
