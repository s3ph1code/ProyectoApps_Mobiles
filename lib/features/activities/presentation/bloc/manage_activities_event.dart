import 'package:equatable/equatable.dart';

import '../../domain/entities/activity.dart';

sealed class ManageActivitiesEvent extends Equatable {
  const ManageActivitiesEvent();

  @override
  List<Object?> get props => [];
}

/// Al abrir la pantalla: carga actividades y categorías.
class ManageActivitiesStarted extends ManageActivitiesEvent {
  const ManageActivitiesStarted();
}

/// Deslizar para actualizar o reintentar tras un error.
class ManageActivitiesRefreshed extends ManageActivitiesEvent {
  const ManageActivitiesRefreshed();
}

/// Publicar un borrador o despublicar una actividad visible.
class ManageActivitiesPublishToggled extends ManageActivitiesEvent {
  final Activity activity;

  const ManageActivitiesPublishToggled(this.activity);

  @override
  List<Object?> get props => [activity];
}

/// El formulario guardó [activity]: se reemplaza o se agrega a la lista sin
/// volver a pedirla.
class ManageActivitiesActivitySaved extends ManageActivitiesEvent {
  final Activity activity;

  const ManageActivitiesActivitySaved(this.activity);

  @override
  List<Object?> get props => [activity];
}
