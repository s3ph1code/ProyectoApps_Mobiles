import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/activities/domain/entities/activity.dart';
import 'package:doulapp/features/activities/domain/entities/activity_draft.dart';
import 'package:doulapp/features/activities/domain/entities/activity_modality.dart';
import 'package:doulapp/features/activities/domain/repositories/activities_repository.dart';
import 'package:doulapp/features/activities/domain/usecases/create_activity.dart';
import 'package:doulapp/features/activities/domain/usecases/get_managed_activities.dart';
import 'package:doulapp/features/activities/domain/usecases/set_activity_published.dart';
import 'package:doulapp/features/activities/domain/usecases/update_activity.dart';
import 'package:doulapp/features/moderation/domain/entities/moderator.dart';
import 'package:doulapp/features/moderation/domain/usecases/resolve_moderator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockActivitiesRepository extends Mock implements ActivitiesRepository {}

class MockResolveModerator extends Mock implements ResolveModerator {}

void main() {
  late MockActivitiesRepository repository;
  late MockResolveModerator resolveModerator;

  const draft = ActivityDraft(
    categoryId: 'cat-1',
    title: '  Respiración 4-7-8 ',
    description: 'Una pausa para bajar el ritmo.',
    modality: ActivityModality.practice,
    durationMinutes: 3,
  );
  const activity = Activity(
    id: 'act-1',
    categoryId: 'cat-1',
    title: 'Respiración 4-7-8',
    description: 'Una pausa para bajar el ritmo.',
    modality: ActivityModality.practice,
    durationMinutes: 3,
    isPublished: false,
  );

  setUpAll(() => registerFallbackValue(draft));

  setUp(() {
    repository = MockActivitiesRepository();
    resolveModerator = MockResolveModerator();
  });

  void staff() => when(
    () => resolveModerator(const NoParams()),
  ).thenAnswer((_) async => const Right(Moderator(userId: 'mod-1')));

  void notStaff() => when(
    () => resolveModerator(const NoParams()),
  ).thenAnswer((_) async => const Left(ForbiddenFailure()));

  group('GetManagedActivities', () {
    late GetManagedActivities usecase;
    setUp(
      () => usecase = GetManagedActivities(
        resolveModerator: resolveModerator,
        repository: repository,
      ),
    );

    test('el personal recibe todas las actividades', () async {
      staff();
      when(
        () => repository.getManagedActivities(),
      ).thenAnswer((_) async => const Right([activity]));

      final result = await usecase(const NoParams());

      expect(result.getOrElse(() => []), [activity]);
    });

    test('una usuaria no llega al repositorio', () async {
      notStaff();

      final result = await usecase(const NoParams());

      expect(result, const Left(ForbiddenFailure()));
      verifyNever(() => repository.getManagedActivities());
    });
  });

  group('CreateActivity', () {
    late CreateActivity usecase;
    setUp(
      () => usecase = CreateActivity(
        resolveModerator: resolveModerator,
        repository: repository,
      ),
    );

    test('crea con el borrador ya normalizado', () async {
      staff();
      when(
        () => repository.createActivity(any()),
      ).thenAnswer((_) async => const Right(activity));

      final result = await usecase(draft);

      expect(result, const Right(activity));
      final sent =
          verify(() => repository.createActivity(captureAny())).captured.single
              as ActivityDraft;
      expect(sent.title, 'Respiración 4-7-8');
    });

    test('un borrador inválido no consulta el rol ni el repositorio', () async {
      const invalid = ActivityDraft(
        categoryId: 'cat-1',
        title: '',
        description: 'x',
        modality: ActivityModality.read,
        durationMinutes: 3,
      );

      final result = await usecase(invalid);

      expect(result, const Left(ActivityTitleRequiredFailure()));
      verifyZeroInteractions(resolveModerator);
      verifyZeroInteractions(repository);
    });

    test('una usuaria no puede crear', () async {
      notStaff();

      expect(await usecase(draft), const Left(ForbiddenFailure()));
      verifyNever(() => repository.createActivity(any()));
    });
  });

  group('UpdateActivity', () {
    late UpdateActivity usecase;
    setUp(
      () => usecase = UpdateActivity(
        resolveModerator: resolveModerator,
        repository: repository,
      ),
    );

    test('actualiza la actividad indicada', () async {
      staff();
      when(
        () => repository.updateActivity(
          activityId: any(named: 'activityId'),
          draft: any(named: 'draft'),
        ),
      ).thenAnswer((_) async => const Right(activity));

      final result = await usecase(
        const UpdateActivityParams(activityId: 'act-1', draft: draft),
      );

      expect(result, const Right(activity));
      verify(
        () => repository.updateActivity(
          activityId: 'act-1',
          draft: draft.normalized,
        ),
      ).called(1);
    });

    test('duración 0 se rechaza antes de guardar', () async {
      const invalid = ActivityDraft(
        categoryId: 'cat-1',
        title: 'Pausa',
        description: 'x',
        modality: ActivityModality.read,
        durationMinutes: 0,
      );

      final result = await usecase(
        const UpdateActivityParams(activityId: 'act-1', draft: invalid),
      );

      expect(result, const Left(ActivityDurationInvalidFailure()));
      verifyZeroInteractions(repository);
    });

    test('una usuaria no puede editar', () async {
      notStaff();

      final result = await usecase(
        const UpdateActivityParams(activityId: 'act-1', draft: draft),
      );

      expect(result, const Left(ForbiddenFailure()));
    });
  });

  group('SetActivityPublished', () {
    late SetActivityPublished usecase;
    setUp(
      () => usecase = SetActivityPublished(
        resolveModerator: resolveModerator,
        repository: repository,
      ),
    );

    test('publica o despublica', () async {
      staff();
      when(
        () => repository.setActivityPublished(
          activityId: 'act-1',
          isPublished: true,
        ),
      ).thenAnswer((_) async => const Right(activity));

      final result = await usecase(
        const SetActivityPublishedParams(
          activityId: 'act-1',
          isPublished: true,
        ),
      );

      expect(result, const Right(activity));
    });

    test('una usuaria no puede cambiar la publicación', () async {
      notStaff();

      final result = await usecase(
        const SetActivityPublishedParams(
          activityId: 'act-1',
          isPublished: false,
        ),
      );

      expect(result, const Left(ForbiddenFailure()));
      verifyZeroInteractions(repository);
    });
  });
}
