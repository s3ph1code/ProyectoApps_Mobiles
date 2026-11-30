import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_category.dart';
import '../../domain/usecases/get_activity_categories.dart';
import '../../domain/usecases/get_managed_activities.dart';
import '../../domain/usecases/set_activity_published.dart';
import 'manage_activities_event.dart';
import 'manage_activities_state.dart';

/// Perfil → Gestionar microdescansos: la lista completa (publicadas y
/// borradores) y el cambio de publicación.
class ManageActivitiesBloc
    extends Bloc<ManageActivitiesEvent, ManageActivitiesState> {
  final GetManagedActivities getManagedActivities;
  final GetActivityCategories getActivityCategories;
  final SetActivityPublished setActivityPublished;

  ManageActivitiesBloc({
    required this.getManagedActivities,
    required this.getActivityCategories,
    required this.setActivityPublished,
  }) : super(const ManageActivitiesState()) {
    on<ManageActivitiesStarted>((_, emit) => _load(emit));
    on<ManageActivitiesRefreshed>((_, emit) => _load(emit));
    on<ManageActivitiesPublishToggled>(_onToggled);
    on<ManageActivitiesActivitySaved>(_onSaved);
  }

  Future<void> _load(Emitter<ManageActivitiesState> emit) async {
    emit(
      state.copyWith(status: ManageActivitiesStatus.loading, busyIds: const {}),
    );

    final result = await getManagedActivities(const NoParams());
    // Sin categorías la lista sigue sirviendo; solo faltaría el nombre.
    final categories = (await getActivityCategories(
      const NoParams(),
    )).getOrElse(() => const <ActivityCategory>[]);

    result.fold(
      (failure) => emit(
        failure is ForbiddenFailure || failure is UnauthenticatedFailure
            ? const ManageActivitiesState(
                status: ManageActivitiesStatus.forbidden,
              )
            : ManageActivitiesState(
                status: ManageActivitiesStatus.failure,
                errorMessage: failure.message,
                noticeId: state.noticeId,
              ),
      ),
      (activities) => emit(
        ManageActivitiesState(
          status: ManageActivitiesStatus.ready,
          activities: activities,
          categories: categories,
          noticeId: state.noticeId,
        ),
      ),
    );
  }

  Future<void> _onToggled(
    ManageActivitiesPublishToggled event,
    Emitter<ManageActivitiesState> emit,
  ) async {
    final activity = event.activity;
    if (state.busyIds.contains(activity.id)) return;

    emit(state.copyWith(busyIds: {...state.busyIds, activity.id}));

    final result = await setActivityPublished(
      SetActivityPublishedParams(
        activityId: activity.id,
        isPublished: !activity.isPublished,
      ),
    );

    final busy = {...state.busyIds}..remove(activity.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          busyIds: busy,
          notice: failure.message,
          noticeIsError: true,
          noticeId: state.noticeId + 1,
        ),
      ),
      (updated) => emit(
        state.copyWith(
          busyIds: busy,
          activities: _replace(state.activities, updated),
          notice: updated.isPublished
              ? 'Publicada. Las usuarias ya la ven.'
              : 'Despublicada. Las usuarias ya no la ven.',
          noticeIsError: false,
          noticeId: state.noticeId + 1,
        ),
      ),
    );
  }

  void _onSaved(
    ManageActivitiesActivitySaved event,
    Emitter<ManageActivitiesState> emit,
  ) {
    emit(
      state.copyWith(
        activities: _replace(state.activities, event.activity),
        notice: 'Cambios guardados.',
        noticeIsError: false,
        noticeId: state.noticeId + 1,
      ),
    );
  }

  /// Reemplaza la actividad con el mismo id o la agrega, y deja la lista
  /// ordenada por título como la entrega el servidor.
  static List<Activity> _replace(List<Activity> list, Activity activity) {
    final next = [
      for (final item in list)
        if (item.id != activity.id) item,
      activity,
    ];
    next.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return next;
  }
}
