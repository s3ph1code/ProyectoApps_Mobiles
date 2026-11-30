import 'package:bloc_test/bloc_test.dart';
import 'package:doulapp/core/router/app_router.dart';
import 'package:doulapp/features/activities/domain/entities/activity.dart';
import 'package:doulapp/features/activities/domain/entities/activity_category.dart';
import 'package:doulapp/features/activities/domain/entities/activity_draft.dart';
import 'package:doulapp/features/activities/domain/entities/activity_modality.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_editor_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_editor_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_editor_state.dart';
import 'package:doulapp/features/activities/presentation/bloc/manage_activities_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/manage_activities_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/manage_activities_state.dart';
import 'package:doulapp/features/activities/presentation/pages/activity_editor_page.dart';
import 'package:doulapp/features/activities/presentation/pages/manage_activities_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockManageActivitiesBloc
    extends MockBloc<ManageActivitiesEvent, ManageActivitiesState>
    implements ManageActivitiesBloc {}

class MockActivityEditorBloc
    extends MockBloc<ActivityEditorEvent, ActivityEditorState>
    implements ActivityEditorBloc {}

const categories = [
  ActivityCategory(id: 'cat-1', name: 'Respiración', slug: 'respiracion'),
  ActivityCategory(id: 'cat-2', name: 'Descanso', slug: 'descanso'),
];
const published = Activity(
  id: 'a',
  categoryId: 'cat-1',
  title: 'Respiración 4-7-8',
  description: 'd',
  modality: ActivityModality.practice,
  durationMinutes: 3,
);
const draft = Activity(
  id: 'b',
  categoryId: 'cat-2',
  title: 'Estiramiento de cuello',
  description: 'd',
  modality: ActivityModality.watch,
  durationMinutes: 5,
  isPublished: false,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const ManageActivitiesStarted());
    registerFallbackValue(const ActivityEditorStarted());
  });

  void phone(WidgetTester t) {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  group('ManageActivitiesPage', () {
    late MockManageActivitiesBloc bloc;

    setUp(() => bloc = MockManageActivitiesBloc());

    Future<void> show(WidgetTester t, ManageActivitiesState state) async {
      phone(t);
      when(() => bloc.state).thenReturn(state);
      final router = GoRouter(
        initialLocation: AppRoutes.manageActivities,
        routes: [
          GoRoute(
            path: AppRoutes.manageActivities,
            builder: (_, _) => BlocProvider<ManageActivitiesBloc>.value(
              value: bloc,
              child: const ManageActivitiesPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.activityEditor,
            builder: (_, state) => Scaffold(
              body: Text(
                state.extra is Activity
                    ? 'editar ${(state.extra! as Activity).id}'
                    : 'crear',
              ),
            ),
          ),
        ],
      );
      await t.pumpWidget(MaterialApp.router(routerConfig: router));
      await t.pump();
    }

    const ready = ManageActivitiesState(
      status: ManageActivitiesStatus.ready,
      activities: [published, draft],
      categories: categories,
    );

    testWidgets('lista publicadas y borradores con su estado', (t) async {
      await show(t, ready);

      expect(find.text('Respiración 4-7-8'), findsOneWidget);
      expect(find.text('Estiramiento de cuello'), findsOneWidget);
      expect(find.text('Publicada'), findsOneWidget);
      expect(find.text('Borrador'), findsOneWidget);
      expect(find.text('Respiración · Hacer · 3 min'), findsOneWidget);
      expect(find.text('Despublicar'), findsOneWidget);
      expect(find.text('Publicar'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('Publicar envía el cambio de esa actividad', (t) async {
      await show(t, ready);

      await t.tap(find.byKey(const Key('manage_activity_toggle_b')));

      verify(
        () => bloc.add(const ManageActivitiesPublishToggled(draft)),
      ).called(1);
    });

    testWidgets('mientras se guarda, el botón queda deshabilitado', (t) async {
      await show(t, ready.copyWith(busyIds: {'a'}));

      final button = t.widget<ButtonStyleButton>(
        find.byKey(const Key('manage_activity_toggle_a')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('Nueva actividad abre el formulario vacío', (t) async {
      await show(t, ready);

      await t.tap(find.byKey(const Key('manage_activities_new')));
      await t.pumpAndSettle();

      expect(find.text('crear'), findsOneWidget);
    });

    testWidgets('tocar una actividad abre su edición', (t) async {
      await show(t, ready);

      await t.tap(find.text('Estiramiento de cuello'));
      await t.pumpAndSettle();

      expect(find.text('editar b'), findsOneWidget);
    });

    testWidgets('sin permiso explica que es para el equipo', (t) async {
      await show(
        t,
        const ManageActivitiesState(status: ManageActivitiesStatus.forbidden),
      );

      expect(find.text('Esta sección es para el equipo'), findsOneWidget);
      expect(find.byKey(const Key('manage_activities_new')), findsNothing);
    });

    testWidgets('si falla permite reintentar', (t) async {
      await show(
        t,
        const ManageActivitiesState(
          status: ManageActivitiesStatus.failure,
          errorMessage: 'No hay conexión.',
        ),
      );

      await t.tap(find.text('Reintentar'));

      verify(() => bloc.add(const ManageActivitiesRefreshed())).called(1);
    });
  });

  group('ActivityEditorPage', () {
    late MockActivityEditorBloc bloc;

    setUp(() => bloc = MockActivityEditorBloc());

    Future<void> show(
      WidgetTester t,
      ActivityEditorState state, {
      Activity? initial,
    }) async {
      phone(t);
      when(() => bloc.state).thenReturn(state);
      await t.pumpWidget(
        MaterialApp(
          home: BlocProvider<ActivityEditorBloc>.value(
            value: bloc,
            child: ActivityEditorPage(initial: initial),
          ),
        ),
      );
      await t.pump();
    }

    const ready = ActivityEditorState(
      status: ActivityEditorStatus.ready,
      categories: categories,
    );

    testWidgets('crear: arma el borrador con lo escrito', (t) async {
      await show(t, ready);

      expect(find.text('Nueva actividad'), findsOneWidget);
      await t.enterText(
        find.byKey(const Key('activity_editor_title')),
        'Agua tibia',
      );
      await t.enterText(
        find.byKey(const Key('activity_editor_description')),
        'Un vaso de agua con calma.',
      );
      await t.tap(find.byKey(const Key('activity_editor_category_cat-2')));
      await t.tap(find.byKey(const Key('activity_editor_modality_read')));
      await t.enterText(find.byKey(const Key('activity_editor_duration')), '2');
      await t.pump();
      await t.ensureVisible(find.byKey(const Key('activity_editor_publish')));
      await t.pumpAndSettle();
      await t.tap(
        find.descendant(
          of: find.byKey(const Key('activity_editor_publish')),
          matching: find.byType(Switch),
        ),
      );
      await t.pump();
      await t.tap(find.byKey(const Key('activity_editor_save')));

      verify(
        () => bloc.add(
          const ActivityEditorSubmitted(
            ActivityDraft(
              categoryId: 'cat-2',
              title: 'Agua tibia',
              description: 'Un vaso de agua con calma.',
              modality: ActivityModality.read,
              durationMinutes: 2,
              contentText: '',
              externalUrl: '',
              isPublished: true,
            ),
          ),
        ),
      ).called(1);
      expect(t.takeException(), isNull);
    });

    testWidgets('editar: llena el formulario con la actividad', (t) async {
      await show(t, ready, initial: draft);

      expect(find.text('Editar actividad'), findsOneWidget);
      expect(find.text('Estiramiento de cuello'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('Guardar cambios'), findsOneWidget);
    });

    testWidgets('muestra el aviso cuando falta algo', (t) async {
      await show(
        t,
        const ActivityEditorState(
          status: ActivityEditorStatus.ready,
          categories: categories,
          errorMessage: 'Escribe un título para la actividad.',
        ),
      );

      expect(find.text('Escribe un título para la actividad.'), findsOneWidget);
    });

    testWidgets('mientras guarda, el botón queda deshabilitado', (t) async {
      await show(
        t,
        const ActivityEditorState(
          status: ActivityEditorStatus.submitting,
          categories: categories,
        ),
      );

      final button = t.widget<FilledButton>(
        find.byKey(const Key('activity_editor_save')),
      );
      expect(button.onPressed, isNull);
    });
  });
}
