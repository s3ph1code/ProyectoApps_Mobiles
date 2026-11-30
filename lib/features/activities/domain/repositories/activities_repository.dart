import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/activity.dart';
import '../entities/activity_category.dart';
import '../entities/activity_draft.dart';
import '../entities/activity_session.dart';

abstract class ActivitiesRepository {
  /// Las categorías activas, en orden alfabético.
  Future<Either<Failure, List<ActivityCategory>>> getCategories();

  /// Las actividades publicadas; con [categoryId] solo las de esa categoría.
  Future<Either<Failure, List<Activity>>> getActivities({String? categoryId});

  /// Una actividad publicada por su id, con sus pasos y su enlace.
  Future<Either<Failure, Activity>> getActivityById(String activityId);

  /// Crea una sesión en estado 'in_progress' para la actividad.
  Future<Either<Failure, ActivitySession>> startSession({
    required String userId,
    required String activityId,
  });

  /// Finaliza la sesión marcándola como 'completed' y registrando el tiempo.
  Future<Either<Failure, ActivitySession>> finishSession({
    required String sessionId,
    required int elapsedSeconds,
  });

  /// Abandona la sesión marcándola como 'abandoned' y registrando el tiempo.
  Future<Either<Failure, ActivitySession>> abandonSession({
    required String sessionId,
    required int elapsedSeconds,
  });

  /// Las actividades guardadas por la usuaria [userId], de la más reciente a la más antigua.
  Future<Either<Failure, List<Activity>>> getSavedActivities({
    required String userId,
  });

  /// Guarda una actividad en la lista personal de [userId].
  Future<Either<Failure, void>> saveActivity({
    required String userId,
    required String activityId,
  });

  /// Quita una actividad de la lista personal de [userId].
  Future<Either<Failure, void>> unsaveActivity({
    required String userId,
    required String activityId,
  });

  /// Todas las actividades, también los borradores, ordenadas por título.
  /// La RLS solo las entrega completas al personal.
  Future<Either<Failure, List<Activity>>> getManagedActivities();

  /// Crea una actividad a partir de [draft] y la devuelve tal como quedó.
  Future<Either<Failure, Activity>> createActivity(ActivityDraft draft);

  /// Reemplaza el contenido de la actividad [activityId] por el de [draft].
  Future<Either<Failure, Activity>> updateActivity({
    required String activityId,
    required ActivityDraft draft,
  });

  /// Publica o despublica la actividad [activityId].
  Future<Either<Failure, Activity>> setActivityPublished({
    required String activityId,
    required bool isPublished,
  });
}
