import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/activity.dart';
import '../../domain/usecases/create_activity.dart';
import '../../domain/usecases/get_activity_categories.dart';
import '../../domain/usecases/update_activity.dart';
import 'activity_editor_event.dart';
import 'activity_editor_state.dart';

/// Formulario para crear un microdescanso o editar uno existente
/// ([initial] distinto de `null`).
class ActivityEditorBloc
    extends Bloc<ActivityEditorEvent, ActivityEditorState> {
  final Activity? initial;
  final GetActivityCategories getActivityCategories;
  final CreateActivity createActivity;
  final UpdateActivity updateActivity;

  ActivityEditorBloc({
    this.initial,
    required this.getActivityCategories,
    required this.createActivity,
    required this.updateActivity,
  }) : super(const ActivityEditorState()) {
    on<ActivityEditorStarted>(_onStarted);
    on<ActivityEditorSubmitted>(_onSubmitted);
  }

  bool get isEditing => initial != null;

  Future<void> _onStarted(
    ActivityEditorStarted event,
    Emitter<ActivityEditorState> emit,
  ) async {
    final result = await getActivityCategories(const NoParams());
    result.fold(
      (failure) => emit(
        ActivityEditorState(
          status: ActivityEditorStatus.ready,
          errorMessage: failure.message,
        ),
      ),
      (categories) => emit(
        ActivityEditorState(
          status: ActivityEditorStatus.ready,
          categories: categories,
        ),
      ),
    );
  }

  Future<void> _onSubmitted(
    ActivityEditorSubmitted event,
    Emitter<ActivityEditorState> emit,
  ) async {
    if (state.status == ActivityEditorStatus.submitting) return;

    emit(
      ActivityEditorState(
        status: ActivityEditorStatus.submitting,
        categories: state.categories,
      ),
    );

    final original = initial;
    final result = original == null
        ? await createActivity(event.draft)
        : await updateActivity(
            UpdateActivityParams(activityId: original.id, draft: event.draft),
          );

    result.fold(
      (failure) => emit(
        ActivityEditorState(
          status: ActivityEditorStatus.ready,
          categories: state.categories,
          errorMessage: failure.message,
        ),
      ),
      (activity) => emit(
        ActivityEditorState(
          status: ActivityEditorStatus.success,
          categories: state.categories,
          saved: activity,
        ),
      ),
    );
  }
}
