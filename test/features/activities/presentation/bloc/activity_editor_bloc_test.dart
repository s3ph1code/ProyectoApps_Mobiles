import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/core/usecase/usecase.dart';
import 'package:doulapp/features/activities/domain/entities/activity.dart';
import 'package:doulapp/features/activities/domain/entities/activity_category.dart';
import 'package:doulapp/features/activities/domain/entities/activity_draft.dart';
import 'package:doulapp/features/activities/domain/entities/activity_modality.dart';
import 'package:doulapp/features/activities/domain/usecases/create_activity.dart';
import 'package:doulapp/features/activities/domain/usecases/get_activity_categories.dart';
import 'package:doulapp/features/activities/domain/usecases/update_activity.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_editor_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_editor_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_editor_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetActivityCategories extends Mock implements GetActivityCategories {}

class MockCreateActivity extends Mock implements CreateActivity {}

class MockUpdateActivity extends Mock implements UpdateActivity {}

void main() {
  late MockGetActivityCategories getCategories;
  late MockCreateActivity create;
  late MockUpdateActivity update;

  const categories = [
    ActivityCategory(id: 'cat-1', name: 'Respiración', slug: 'respiracion'),
  ];
  const draft = ActivityDraft(
    categoryId: 'cat-1',
    title: 'Pausa',
    description: 'd',
    modality: ActivityModality.practice,
    durationMinutes: 2,
  );
  const saved = Activity(
    id: 'a',
    categoryId: 'cat-1',
    title: 'Pausa',
    description: 'd',
    modality: ActivityModality.practice,
    durationMinutes: 2,
    isPublished: false,
  );

  setUpAll(() {
    registerFallbackValue(draft);
    registerFallbackValue(
      const UpdateActivityParams(activityId: 'x', draft: draft),
    );
  });

  setUp(() {
    getCategories = MockGetActivityCategories();
    create = MockCreateActivity();
    update = MockUpdateActivity();
  });

  ActivityEditorBloc build({Activity? initial}) => ActivityEditorBloc(
    initial: initial,
    getActivityCategories: getCategories,
    createActivity: create,
    updateActivity: update,
  );

  const ready = ActivityEditorState(
    status: ActivityEditorStatus.ready,
    categories: categories,
  );

  blocTest<ActivityEditorBloc, ActivityEditorState>(
    'al abrir carga las categorías',
    setUp: () => when(
      () => getCategories(const NoParams()),
    ).thenAnswer((_) async => const Right(categories)),
    build: build,
    act: (bloc) => bloc.add(const ActivityEditorStarted()),
    expect: () => [ready],
  );

  blocTest<ActivityEditorBloc, ActivityEditorState>(
    'sin initial crea la actividad y termina en success',
    setUp: () =>
        when(() => create(any())).thenAnswer((_) async => const Right(saved)),
    build: build,
    seed: () => ready,
    act: (bloc) => bloc.add(const ActivityEditorSubmitted(draft)),
    expect: () => [
      const ActivityEditorState(
        status: ActivityEditorStatus.submitting,
        categories: categories,
      ),
      const ActivityEditorState(
        status: ActivityEditorStatus.success,
        categories: categories,
        saved: saved,
      ),
    ],
    verify: (_) => verifyNever(() => update(any())),
  );

  blocTest<ActivityEditorBloc, ActivityEditorState>(
    'con initial actualiza esa actividad',
    setUp: () =>
        when(() => update(any())).thenAnswer((_) async => const Right(saved)),
    build: () => build(initial: saved),
    seed: () => ready,
    act: (bloc) => bloc.add(const ActivityEditorSubmitted(draft)),
    skip: 1,
    expect: () => [
      const ActivityEditorState(
        status: ActivityEditorStatus.success,
        categories: categories,
        saved: saved,
      ),
    ],
    verify: (_) {
      verify(
        () => update(const UpdateActivityParams(activityId: 'a', draft: draft)),
      ).called(1);
      verifyNever(() => create(any()));
    },
  );

  blocTest<ActivityEditorBloc, ActivityEditorState>(
    'si falta algo vuelve a ready con el aviso',
    setUp: () => when(
      () => create(any()),
    ).thenAnswer((_) async => const Left(ActivityTitleRequiredFailure())),
    build: build,
    seed: () => ready,
    act: (bloc) => bloc.add(const ActivityEditorSubmitted(draft)),
    skip: 1,
    expect: () => [
      ActivityEditorState(
        status: ActivityEditorStatus.ready,
        categories: categories,
        errorMessage: const ActivityTitleRequiredFailure().message,
      ),
    ],
  );
}
