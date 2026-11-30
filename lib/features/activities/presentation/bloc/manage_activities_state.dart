import 'package:equatable/equatable.dart';

import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_category.dart';

enum ManageActivitiesStatus { loading, ready, failure, forbidden }

class ManageActivitiesState extends Equatable {
  final ManageActivitiesStatus status;
  final List<Activity> activities;
  final List<ActivityCategory> categories;

  /// Actividades con un cambio de publicación en curso.
  final Set<String> busyIds;

  /// Mensaje breve para un aviso (SnackBar). [noticeId] cambia con cada
  /// aviso nuevo, aunque el texto se repita.
  final String? notice;
  final bool noticeIsError;
  final int noticeId;

  final String? errorMessage;

  const ManageActivitiesState({
    this.status = ManageActivitiesStatus.loading,
    this.activities = const [],
    this.categories = const [],
    this.busyIds = const {},
    this.notice,
    this.noticeIsError = false,
    this.noticeId = 0,
    this.errorMessage,
  });

  /// Nombre de la categoría para mostrar en la tarjeta; vacío si no está.
  String categoryName(String categoryId) {
    for (final category in categories) {
      if (category.id == categoryId) return category.name;
    }
    return '';
  }

  ManageActivitiesState copyWith({
    ManageActivitiesStatus? status,
    List<Activity>? activities,
    List<ActivityCategory>? categories,
    Set<String>? busyIds,
    String? notice,
    bool? noticeIsError,
    int? noticeId,
    String? errorMessage,
  }) {
    return ManageActivitiesState(
      status: status ?? this.status,
      activities: activities ?? this.activities,
      categories: categories ?? this.categories,
      busyIds: busyIds ?? this.busyIds,
      notice: notice ?? this.notice,
      noticeIsError: noticeIsError ?? this.noticeIsError,
      noticeId: noticeId ?? this.noticeId,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    activities,
    categories,
    busyIds,
    notice,
    noticeIsError,
    noticeId,
    errorMessage,
  ];
}
