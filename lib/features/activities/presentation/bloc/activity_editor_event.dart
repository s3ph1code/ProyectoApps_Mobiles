import 'package:equatable/equatable.dart';

import '../../domain/entities/activity_draft.dart';

sealed class ActivityEditorEvent extends Equatable {
  const ActivityEditorEvent();

  @override
  List<Object?> get props => [];
}

/// Al abrir el formulario: carga las categorías para el selector.
class ActivityEditorStarted extends ActivityEditorEvent {
  const ActivityEditorStarted();
}

/// Guardar lo escrito en el formulario.
class ActivityEditorSubmitted extends ActivityEditorEvent {
  final ActivityDraft draft;

  const ActivityEditorSubmitted(this.draft);

  @override
  List<Object?> get props => [draft];
}
