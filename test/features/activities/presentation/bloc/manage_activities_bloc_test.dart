import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/activities/domain/entities/activity.dart';
import 'package:doulapp/features/activities/domain/entities/activity_category.dart';
import 'package:doulapp/features/activities/domain/entities/activity_modality.dart';
import 'package:doulapp/features/activities/domain/usecases/get_activity_categories.dart';
import 'package:doulapp/features/activities/domain/usecases/get_managed_activities.dart';
import 'package:doulapp/features/activities/domain/usecases/set_activity_published.dart';
import 'package:doulapp/features/activities/presentation/bloc/manage_activities_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/manage_activities_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/manage_activities_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetManagedActivities extends Mock implements GetManagedActivities {}

class MockGetActivityCategories extends Mock implements GetActivityCategories {}

class MockSetActivityPublished extends Mock implements SetActivityPublished {}

void main() {
  late MockGetManagedActivities getManaged;
  late MockGetActivityCategories getCategories;
  late MockSetActivityPublished setPublished;

  const categories = [
    ActivityCategory(id: 'cat-1', name: 'Respiración', slug: 'respiracion'),
  ];
  const published = Activity(
    id: 'a',
    categoryId: 'cat-1',
    title: 'Agua y pausa',
    description: 'd',
    modality: ActivityModality.practice,
    durationMinutes: 2,
  );
  const draft = Activity(
    id: 'b',
    categoryId: 'cat-1',
    title: 'Ba respiración',
    description: 'd',
    modality: ActivityModality.read,
    durationMinutes: 3,
    isPublished: false,
  );

  setUpAll(() {
    registerFallbackValue(
      const SetActivityPublishedParams(activityId: 'x', isPublished: true),
    );
  });

  setUp(() {
    getManaged = MockGetManagedActivities();
    getCategories = MockGetActivityCategories();
    setPublished = MockSetActivityPublished();
    when(
      () => getCategories(const NoParams()),
    ).thenAnswer((_) async => const Right(categories));
  });

  ManageActivitiesBloc build() => ManageActivitiesBloc(
    getManagedActivities: getManaged,
    getActivityCategories: getCategories,
    setActivityPublished: setPublished,
  );

  const loaded = ManageActivitiesState(
    status: ManageActivitiesStatus.ready,
    activities: [published, draft],
    categories: categories,
  );

  blocTest<ManageActivitiesBloc, ManageActivitiesState>(
    'al empezar carga publicadas, borradores y categorías',
    setUp: () => when(
      () => getManaged(const NoParams()),
    ).thenAnswer((_) async => const Right([published, draft])),
    build: build,
    act: (bloc) => bloc.add(const ManageActivitiesStarted()),
    expect: () => [const ManageActivitiesState(), loaded],
    verify: (bloc) => expect(bloc.state.categoryName('cat-1'), 'Respiración'),
  );

  blocTest<ManageActivitiesBloc, ManageActivitiesState>(
    'sin rol de personal queda en forbidden',
    setUp: () => when(
      () => getManaged(const NoParams()),
    ).thenAnswer((_) async => const Left(ForbiddenFailure())),
    build: build,
    act: (bloc) => bloc.add(const ManageActivitiesStarted()),
    expect: () => [
      const ManageActivitiesState(),
      const ManageActivitiesState(status: ManageActivitiesStatus.forbidden),
    ],
  );

  blocTest<ManageActivitiesBloc, ManageActivitiesState>(
    'si falla la carga muestra el mensaje',
    setUp: () => when(
      () => getManaged(const NoParams()),
    ).thenAnswer((_) async => const Left(NetworkFailure())),
    build: build,
    act: (bloc) => bloc.add(const ManageActivitiesStarted()),
    expect: () => [
      const ManageActivitiesState(),
      ManageActivitiesState(
        status: ManageActivitiesStatus.failure,
        errorMessage: const NetworkFailure().message,
      ),
    ],
  );

  blocTest<ManageActivitiesBloc, ManageActivitiesState>(
    'publicar un borrador lo reemplaza en la lista y avisa',
    setUp: () =>
        when(
          () => setPublished(
            const SetActivityPublishedParams(
              activityId: 'b',
              isPublished: true,
            ),
          ),
        ).thenAnswer(
          (_) async => const Right(
            Activity(
              id: 'b',
              categoryId: 'cat-1',
              title: 'Ba respiración',
              description: 'd',
              modality: ActivityModality.read,
              durationMinutes: 3,
            ),
          ),
        ),
    build: build,
    seed: () => loaded,
    act: (bloc) => bloc.add(const ManageActivitiesPublishToggled(draft)),
    skip: 1,
    verify: (bloc) {
      final state = bloc.state;
      expect(state.busyIds, isEmpty);
      expect(state.activities.firstWhere((a) => a.id == 'b').isPublished, true);
      expect(state.notice, 'Publicada. Las usuarias ya la ven.');
      expect(state.noticeIsError, isFalse);
    },
  );

  blocTest<ManageActivitiesBloc, ManageActivitiesState>(
    'despublicar marca la actividad como ocupada mientras se guarda',
    setUp: () => when(
      () => setPublished(any()),
    ).thenAnswer((_) async => const Left(ServerFailure())),
    build: build,
    seed: () => loaded,
    act: (bloc) => bloc.add(const ManageActivitiesPublishToggled(published)),
    expect: () => [
      loaded.copyWith(busyIds: {'a'}),
      loaded.copyWith(
        busyIds: {},
        notice: const ServerFailure().message,
        noticeIsError: true,
        noticeId: 1,
      ),
    ],
  );

  blocTest<ManageActivitiesBloc, ManageActivitiesState>(
    'lo guardado en el formulario se agrega ordenado por título',
    build: build,
    seed: () => loaded,
    act: (bloc) => bloc.add(
      const ManageActivitiesActivitySaved(
        Activity(
          id: 'c',
          categoryId: 'cat-1',
          title: 'Abrazo propio',
          description: 'd',
          modality: ActivityModality.practice,
          durationMinutes: 1,
          isPublished: false,
        ),
      ),
    ),
    verify: (bloc) {
      expect(bloc.state.activities.map((a) => a.id), ['c', 'a', 'b']);
      expect(bloc.state.notice, 'Cambios guardados.');
    },
  );
}
