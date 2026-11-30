import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

class MarkAllNotificationsRead implements UseCase<void, NoParams> {
  final NotificationsRepository repository;

  MarkAllNotificationsRead(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) {
    return repository.markAllNotificationsRead();
  }
}
