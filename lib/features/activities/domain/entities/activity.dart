import 'package:equatable/equatable.dart';

import 'activity_modality.dart';

/// Un microdescanso: una pausa breve de autocuidado.
class Activity extends Equatable {
  final String id;
  final String categoryId;
  final String title;
  final String description;
  final ActivityModality modality;
  final int durationMinutes;

  /// Los pasos de la actividad (`content_text`). La lista no los trae; el
  /// detalle sí.
  final String? contentText;

  /// Enlace externo opcional (`external_url`).
  final String? externalUrl;

  /// Si las usuarias la ven. Solo el personal (moderación y administración)
  /// llega a ver los borradores.
  final bool isPublished;

  const Activity({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.modality,
    required this.durationMinutes,
    this.contentText,
    this.externalUrl,
    this.isPublished = true,
  });

  @override
  List<Object?> get props => [
    id,
    categoryId,
    title,
    description,
    modality,
    durationMinutes,
    contentText,
    externalUrl,
    isPublished,
  ];
}
