import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../moderation/domain/usecases/resolve_moderator.dart';
import '../entities/activity.dart';
import '../repositories/activities_repository.dart';

/// Todas las actividades, publicadas y borradores, para quien gestiona el
/// contenido. Solo moderadoras y administradoras.
class GetManagedActivities implements UseCase<List<Activity>, NoParams> {
  final ResolveModerator resolveModerator;
  final ActivitiesRepository repository;

  GetManagedActivities({
    required this.resolveModerator,
    required this.repository,
  });

  @override
  Future<Either<Failure, List<Activity>>> call(NoParams params) async {
    final access = await resolveModerator(const NoParams());
    return access.fold(
      (failure) => Left(failure),
      (_) => repository.getManagedActivities(),
    );
  }
}
