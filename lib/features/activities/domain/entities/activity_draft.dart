import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import 'activity_modality.dart';

/// Lo que escribe el personal al crear o editar un microdescanso.
///
/// Los textos llegan tal cual del formulario; [normalized] los limpia y
/// [validate] dice qué falta antes de enviarlos.
class ActivityDraft extends Equatable {
  static const maxTitleLength = 120;

  final String categoryId;
  final String title;
  final String description;
  final ActivityModality modality;
  final int durationMinutes;
  final String? contentText;
  final String? externalUrl;
  final bool isPublished;

  const ActivityDraft({
    required this.categoryId,
    required this.title,
    required this.description,
    required this.modality,
    required this.durationMinutes,
    this.contentText,
    this.externalUrl,
    this.isPublished = false,
  });

  /// Quita espacios sobrantes y convierte los campos opcionales vacíos en
  /// `null`, para no guardar textos en blanco.
  ActivityDraft get normalized {
    String? optional(String? value) {
      final trimmed = value?.trim();
      return trimmed == null || trimmed.isEmpty ? null : trimmed;
    }

    return ActivityDraft(
      categoryId: categoryId.trim(),
      title: title.trim(),
      description: description.trim(),
      modality: modality,
      durationMinutes: durationMinutes,
      contentText: optional(contentText),
      externalUrl: optional(externalUrl),
      isPublished: isPublished,
    );
  }

  /// `null` si el borrador se puede guardar; si no, el primer problema que
  /// encuentra, en el orden en que aparecen los campos en el formulario.
  Failure? validate() {
    final draft = normalized;
    if (draft.title.isEmpty) return const ActivityTitleRequiredFailure();
    if (draft.title.length > maxTitleLength) {
      return const ActivityTitleTooLongFailure();
    }
    if (draft.description.isEmpty) {
      return const ActivityDescriptionRequiredFailure();
    }
    if (draft.categoryId.isEmpty) {
      return const ActivityCategoryRequiredFailure();
    }
    if (draft.durationMinutes <= 0) {
      return const ActivityDurationInvalidFailure();
    }
    final url = draft.externalUrl;
    if (url != null) {
      final uri = Uri.tryParse(url);
      final isWeb =
          uri != null &&
          (uri.scheme == 'http' || uri.scheme == 'https') &&
          uri.host.isNotEmpty;
      if (!isWeb) return const ActivityUrlInvalidFailure();
    }
    return null;
  }

  @override
  List<Object?> get props => [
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
