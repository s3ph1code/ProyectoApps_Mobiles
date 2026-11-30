import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../moderation/domain/usecases/resolve_moderator.dart';
import '../entities/activity.dart';
import '../entities/activity_draft.dart';
import '../repositories/activities_repository.dart';

/// Cambia el contenido de un microdescanso existente. Solo moderadoras y
/// administradoras.
class UpdateActivity implements UseCase<Activity, UpdateActivityParams> {
  final ResolveModerator resolveModerator;
  final ActivitiesRepository repository;

  UpdateActivity({required this.resolveModerator, required this.repository});

  @override
  Future<Either<Failure, Activity>> call(UpdateActivityParams params) async {
    final invalid = params.draft.validate();
    if (invalid != null) return Left(invalid);

    final access = await resolveModerator(const NoParams());
    return access.fold(
      (failure) => Left(failure),
      (_) => repository.updateActivity(
        activityId: params.activityId,
        draft: params.draft.normalized,
      ),
    );
  }
}

class UpdateActivityParams extends Equatable {
  final String activityId;
  final ActivityDraft draft;

  const UpdateActivityParams({required this.activityId, required this.draft});

  @override
  List<Object?> get props => [activityId, draft];
}
