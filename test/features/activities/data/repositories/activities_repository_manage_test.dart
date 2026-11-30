import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/exceptions.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/activities/data/datasources/activities_remote_datasource.dart';
import 'package:doulapp/features/activities/data/models/activity_model.dart';
import 'package:doulapp/features/activities/data/repositories/activities_repository_impl.dart';
import 'package:doulapp/features/activities/domain/entities/activity_draft.dart';
import 'package:doulapp/features/activities/domain/entities/activity_modality.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockActivitiesDataSource extends Mock
    implements ActivitiesRemoteDataSource {}

void main() {
  late MockActivitiesDataSource dataSource;
  late ActivitiesRepositoryImpl repository;

  const draft = ActivityDraft(
    categoryId: 'cat-1',
    title: 'Respiración 4-7-8',
    description: 'Una pausa.',
    modality: ActivityModality.listen,
    durationMinutes: 4,
    externalUrl: 'https://a.com',
    isPublished: true,
  );
  const model = ActivityModel(
    id: 'act-1',
    categoryId: 'cat-1',
    title: 'Respiración 4-7-8',
    description: 'Una pausa.',
    modality: ActivityModality.listen,
    durationMinutes: 4,
    isPublished: false,
  );

  setUpAll(() => registerFallbackValue(draft));

  setUp(() {
    dataSource = MockActivitiesDataSource();
    repository = ActivitiesRepositoryImpl(remoteDataSource: dataSource);
  });

  test('ActivityModel lee is_published y lo da por publicado si falta', () {
    final base = {
      'id': 'a',
      'category_id': 'c',
      'title': 't',
      'description': 'd',
      'modality': 'read',
      'duration_minutes': 2,
    };
    expect(ActivityModel.fromJson(base).isPublished, isTrue);
    expect(
      ActivityModel.fromJson({...base, 'is_published': false}).isPublished,
      isFalse,
    );
  });

  test('draftToJson escribe las columnas de activities', () {
    expect(ActivityModel.draftToJson(draft), {
      'category_id': 'cat-1',
      'title': 'Respiración 4-7-8',
      'description': 'Una pausa.',
      'modality': 'listen',
      'duration_minutes': 4,
      'content_text': null,
      'external_url': 'https://a.com',
      'is_published': true,
    });
  });

  test('getManagedActivities devuelve también los borradores', () async {
    when(
      () => dataSource.fetchAllActivities(),
    ).thenAnswer((_) async => [model]);

    final result = await repository.getManagedActivities();

    expect(result.getOrElse(() => []), [model]);
  });

  test('createActivity inserta el borrador', () async {
    when(() => dataSource.insertActivity(any())).thenAnswer((_) async => model);

    expect(await repository.createActivity(draft), const Right(model));
    verify(() => dataSource.insertActivity(draft)).called(1);
  });

  test('updateActivity envía todas las columnas del borrador', () async {
    when(
      () => dataSource.updateActivity(
        activityId: any(named: 'activityId'),
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) async => model);

    await repository.updateActivity(activityId: 'act-1', draft: draft);

    verify(
      () => dataSource.updateActivity(
        activityId: 'act-1',
        values: ActivityModel.draftToJson(draft),
      ),
    ).called(1);
  });

  test('setActivityPublished solo toca is_published', () async {
    when(
      () => dataSource.updateActivity(
        activityId: any(named: 'activityId'),
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) async => model);

    await repository.setActivityPublished(
      activityId: 'act-1',
      isPublished: false,
    );

    verify(
      () => dataSource.updateActivity(
        activityId: 'act-1',
        values: {'is_published': false},
      ),
    ).called(1);
  });

  test('si la RLS no deja tocar la fila, la actividad no está', () async {
    when(
      () => dataSource.updateActivity(
        activityId: any(named: 'activityId'),
        values: any(named: 'values'),
      ),
    ).thenThrow(const NotFoundException());

    final result = await repository.setActivityPublished(
      activityId: 'act-1',
      isPublished: true,
    );

    expect(result, const Left(ActivityNotFoundFailure()));
  });

  test('un error del servidor llega como ServerFailure', () async {
    when(
      () => dataSource.insertActivity(any()),
    ).thenThrow(const ServerException('permission denied'));

    expect(await repository.createActivity(draft), const Left(ServerFailure()));
  });
}
