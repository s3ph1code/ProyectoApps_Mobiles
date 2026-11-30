import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../moderation/domain/usecases/resolve_moderator.dart';
import '../entities/activity.dart';
import '../entities/activity_draft.dart';
import '../repositories/activities_repository.dart';

/// Crea un microdescanso, como borrador o ya publicado. Solo moderadoras y
/// administradoras ([AppRole.canModerate]).
class CreateActivity implements UseCase<Activity, ActivityDraft> {
  final ResolveModerator resolveModerator;
  final ActivitiesRepository repository;

  CreateActivity({required this.resolveModerator, required this.repository});

  @override
  Future<Either<Failure, Activity>> call(ActivityDraft draft) async {
    final invalid = draft.validate();
    if (invalid != null) return Left(invalid);

    final access = await resolveModerator(const NoParams());
    return access.fold(
      (failure) => Left(failure),
      (_) => repository.createActivity(draft.normalized),
    );
  }
}
