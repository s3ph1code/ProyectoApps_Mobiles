import 'package:equatable/equatable.dart';

import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_category.dart';

enum ActivityEditorStatus { loading, ready, submitting, success }

class ActivityEditorState extends Equatable {
  final ActivityEditorStatus status;
  final List<ActivityCategory> categories;

  /// Lo que falta o lo que falló al guardar, listo para mostrarse.
  final String? errorMessage;

  /// La actividad tal como quedó guardada (solo en [ActivityEditorStatus.success]).
  final Activity? saved;

  const ActivityEditorState({
    this.status = ActivityEditorStatus.loading,
    this.categories = const [],
    this.errorMessage,
    this.saved,
  });

  @override
  List<Object?> get props => [status, categories, errorMessage, saved];
}
