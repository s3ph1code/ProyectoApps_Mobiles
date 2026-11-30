import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/activities/domain/entities/activity_draft.dart';
import 'package:doulapp/features/activities/domain/entities/activity_modality.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ActivityDraft draft({
    String categoryId = 'cat-1',
    String title = 'Respiración 4-7-8',
    String description = 'Una pausa para bajar el ritmo.',
    int duration = 3,
    String? contentText,
    String? externalUrl,
  }) => ActivityDraft(
    categoryId: categoryId,
    title: title,
    description: description,
    modality: ActivityModality.practice,
    durationMinutes: duration,
    contentText: contentText,
    externalUrl: externalUrl,
  );

  group('validate', () {
    test('un borrador completo es válido', () {
      expect(draft().validate(), isNull);
    });

    test('el título es obligatorio, aunque tenga solo espacios', () {
      expect(
        draft(title: '   ').validate(),
        const ActivityTitleRequiredFailure(),
      );
    });

    test('el título no pasa de 120 caracteres', () {
      expect(
        draft(title: 'a' * 121).validate(),
        const ActivityTitleTooLongFailure(),
      );
      expect(draft(title: 'a' * 120).validate(), isNull);
    });

    test('la descripción es obligatoria', () {
      expect(
        draft(description: ' ').validate(),
        const ActivityDescriptionRequiredFailure(),
      );
    });

    test('la categoría es obligatoria', () {
      expect(
        draft(categoryId: '').validate(),
        const ActivityCategoryRequiredFailure(),
      );
    });

    test('la duración debe ser mayor a 0', () {
      expect(
        draft(duration: 0).validate(),
        const ActivityDurationInvalidFailure(),
      );
      expect(
        draft(duration: -5).validate(),
        const ActivityDurationInvalidFailure(),
      );
    });

    test('el enlace, si existe, debe ser web', () {
      expect(
        draft(externalUrl: 'ftp://x.com').validate(),
        const ActivityUrlInvalidFailure(),
      );
      expect(
        draft(externalUrl: 'no es un enlace').validate(),
        const ActivityUrlInvalidFailure(),
      );
      expect(draft(externalUrl: 'https://doulapp.test/x').validate(), isNull);
      expect(draft(externalUrl: '   ').validate(), isNull);
    });
  });

  test('normalized recorta textos y deja en null los opcionales vacíos', () {
    final normalized = draft(
      title: '  Pausa  ',
      contentText: '  ',
      externalUrl: ' https://a.com ',
    ).normalized;

    expect(normalized.title, 'Pausa');
    expect(normalized.contentText, isNull);
    expect(normalized.externalUrl, 'https://a.com');
  });
}
