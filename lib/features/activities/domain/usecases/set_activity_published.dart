import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../moderation/domain/usecases/resolve_moderator.dart';
import '../entities/activity.dart';
import '../repositories/activities_repository.dart';

/// Publica o despublica un microdescanso. Al despublicarlo, las usuarias
/// dejan de verlo en la siguiente carga. Solo moderadoras y administradoras.
class SetActivityPublished
    implements UseCase<Activity, SetActivityPublishedParams> {
  final ResolveModerator resolveModerator;
  final ActivitiesRepository repository;

  SetActivityPublished({
    required this.resolveModerator,
    required this.repository,
  });

  @override
  Future<Either<Failure, Activity>> call(
    SetActivityPublishedParams params,
  ) async {
    final access = await resolveModerator(const NoParams());
    return access.fold(
      (failure) => Left(failure),
      (_) => repository.setActivityPublished(
        activityId: params.activityId,
        isPublished: params.isPublished,
      ),
    );
  }
}

class SetActivityPublishedParams extends Equatable {
  final String activityId;
  final bool isPublished;

  const SetActivityPublishedParams({
    required this.activityId,
    required this.isPublished,
  });

  @override
  List<Object?> get props => [activityId, isPublished];
}
