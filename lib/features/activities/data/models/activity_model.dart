import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_draft.dart';
import '../../domain/entities/activity_modality.dart';

class ActivityModel extends Activity {
  const ActivityModel({
    required super.id,
    required super.categoryId,
    required super.title,
    required super.description,
    required super.modality,
    required super.durationMinutes,
    super.contentText,
    super.externalUrl,
    super.isPublished,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      modality: ActivityModality.fromCode(json['modality'] as String),
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      contentText: json['content_text'] as String?,
      externalUrl: json['external_url'] as String?,
      isPublished: json['is_published'] as bool? ?? true,
    );
  }

  /// Columnas de `activities` que se escriben al crear o editar.
  static Map<String, dynamic> draftToJson(ActivityDraft draft) {
    return {
      'category_id': draft.categoryId,
      'title': draft.title,
      'description': draft.description,
      'modality': draft.modality.code,
      'duration_minutes': draft.durationMinutes,
      'content_text': draft.contentText,
      'external_url': draft.externalUrl,
      'is_published': draft.isPublished,
    };
  }
}
