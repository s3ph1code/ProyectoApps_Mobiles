import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_category.dart';
import '../../domain/entities/activity_draft.dart';
import '../../domain/entities/activity_session.dart';
import '../../domain/repositories/activities_repository.dart';
import '../datasources/activities_remote_datasource.dart';
import '../models/activity_model.dart';

class ActivitiesRepositoryImpl implements ActivitiesRepository {
  final ActivitiesRemoteDataSource remoteDataSource;

  ActivitiesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ActivityCategory>>> getCategories() {
    return _guard(remoteDataSource.fetchCategories);
  }

  @override
  Future<Either<Failure, List<Activity>>> getActivities({String? categoryId}) {
    return _guard(
      () => remoteDataSource.fetchActivities(categoryId: categoryId),
    );
  }

  @override
  Future<Either<Failure, Activity>> getActivityById(String activityId) {
    return _guard(() => remoteDataSource.fetchActivityById(activityId));
  }

  @override
  Future<Either<Failure, ActivitySession>> startSession({
    required String userId,
    required String activityId,
  }) {
    return _guard(
      () => remoteDataSource.insertSession(
        userId: userId,
        activityId: activityId,
      ),
    );
  }

  @override
  Future<Either<Failure, ActivitySession>> finishSession({
    required String sessionId,
    required int elapsedSeconds,
  }) {
    return _guard(
      () => remoteDataSource.updateSessionStatus(
        sessionId: sessionId,
        status: 'completed',
        elapsedSeconds: elapsedSeconds,
        completedAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  Future<Either<Failure, ActivitySession>> abandonSession({
    required String sessionId,
    required int elapsedSeconds,
  }) {
    return _guard(
      () => remoteDataSource.updateSessionStatus(
        sessionId: sessionId,
        status: 'abandoned',
        elapsedSeconds: elapsedSeconds,
      ),
    );
  }

  @override
  Future<Either<Failure, List<Activity>>> getSavedActivities({
    required String userId,
  }) {
    return _guard(() => remoteDataSource.fetchSavedActivities(userId: userId));
  }

  @override
  Future<Either<Failure, void>> saveActivity({
    required String userId,
    required String activityId,
  }) {
    return _guard(
      () => remoteDataSource.insertSavedActivity(
        userId: userId,
        activityId: activityId,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> unsaveActivity({
    required String userId,
    required String activityId,
  }) {
    return _guard(
      () => remoteDataSource.deleteSavedActivity(
        userId: userId,
        activityId: activityId,
      ),
    );
  }

  @override
  Future<Either<Failure, List<Activity>>> getManagedActivities() {
    return _guard(remoteDataSource.fetchAllActivities);
  }

  @override
  Future<Either<Failure, Activity>> createActivity(ActivityDraft draft) {
    return _guard(() => remoteDataSource.insertActivity(draft));
  }

  @override
  Future<Either<Failure, Activity>> updateActivity({
    required String activityId,
    required ActivityDraft draft,
  }) {
    return _guard(
      () => remoteDataSource.updateActivity(
        activityId: activityId,
        values: ActivityModel.draftToJson(draft),
      ),
    );
  }

  @override
  Future<Either<Failure, Activity>> setActivityPublished({
    required String activityId,
    required bool isPublished,
  }) {
    return _guard(
      () => remoteDataSource.updateActivity(
        activityId: activityId,
        values: {'is_published': isPublished},
      ),
    );
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on NotFoundException {
      return const Left(ActivityNotFoundFailure());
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
