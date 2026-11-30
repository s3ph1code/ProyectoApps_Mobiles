import 'package:bloc_test/bloc_test.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_editor_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_editor_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_editor_state.dart';
import 'package:doulapp/features/activities/presentation/bloc/manage_activities_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/manage_activities_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/manage_activities_state.dart';
import 'package:doulapp/features/activities/presentation/pages/activity_editor_page.dart';
import 'package:doulapp/features/activities/presentation/pages/manage_activities_page.dart';
import 'package:doulapp/features/administration/domain/entities/managed_user.dart';
import 'package:doulapp/features/administration/presentation/bloc/role_admin_bloc.dart';
import 'package:doulapp/features/administration/presentation/bloc/role_admin_event.dart';
import 'package:doulapp/features/administration/presentation/bloc/role_admin_state.dart';
import 'package:doulapp/features/administration/presentation/pages/role_admin_page.dart';
import 'package:doulapp/features/moderation/domain/entities/content_report.dart';
import 'package:doulapp/features/moderation/domain/entities/report_reason.dart';
import 'package:doulapp/features/moderation/domain/entities/report_status.dart';
import 'package:doulapp/features/moderation/domain/entities/reported_content.dart';
import 'package:doulapp/features/moderation/presentation/bloc/moderation_bloc.dart';
import 'package:doulapp/features/moderation/presentation/bloc/moderation_event.dart';
import 'package:doulapp/features/moderation/presentation/bloc/moderation_state.dart';
import 'package:doulapp/features/moderation/presentation/bloc/report_detail_bloc.dart';
import 'package:doulapp/features/moderation/presentation/bloc/report_detail_event.dart';
import 'package:doulapp/features/moderation/presentation/bloc/report_detail_state.dart';
import 'package:doulapp/features/moderation/presentation/pages/moderation_page.dart';
import 'package:doulapp/features/moderation/presentation/pages/report_detail_page.dart';
import 'package:doulapp/core/widgets/coming_soon.dart';
import 'package:doulapp/core/widgets/placeholder_page.dart';
import 'package:doulapp/features/activities/domain/entities/activity.dart';
import 'package:doulapp/features/activities/domain/entities/activity_category.dart';
import 'package:doulapp/features/activities/domain/entities/activity_modality.dart';
import 'package:doulapp/features/activities/presentation/bloc/activities_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/activities_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/activities_state.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_detail_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_detail_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_detail_state.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_session_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_session_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/activity_session_state.dart';
import 'package:doulapp/features/activities/presentation/bloc/saved_activities_bloc.dart';
import 'package:doulapp/features/activities/presentation/bloc/saved_activities_event.dart';
import 'package:doulapp/features/activities/presentation/bloc/saved_activities_state.dart';
import 'package:doulapp/features/activities/presentation/pages/activities_page.dart';
import 'package:doulapp/features/activities/presentation/pages/activity_detail_page.dart';
import 'package:doulapp/features/activities/presentation/pages/activity_session_page.dart';
import 'package:doulapp/features/activities/presentation/pages/saved_activities_page.dart';
import 'package:doulapp/features/activities/presentation/services/link_opener.dart';
import 'package:doulapp/features/auth/presentation/bloc/forgot_password_bloc.dart';
import 'package:doulapp/features/auth/presentation/bloc/forgot_password_event.dart';
import 'package:doulapp/features/auth/presentation/bloc/forgot_password_state.dart';
import 'package:doulapp/features/auth/presentation/bloc/login_bloc.dart';
import 'package:doulapp/features/auth/presentation/bloc/login_event.dart';
import 'package:doulapp/features/auth/presentation/bloc/login_state.dart';
import 'package:doulapp/features/auth/presentation/bloc/register_bloc.dart';
import 'package:doulapp/features/auth/presentation/bloc/register_event.dart';
import 'package:doulapp/features/auth/presentation/bloc/register_state.dart';
import 'package:doulapp/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:doulapp/features/auth/presentation/pages/login_page.dart';
import 'package:doulapp/features/auth/presentation/pages/register_page.dart';
import 'package:doulapp/features/community/domain/entities/community_category.dart';
import 'package:doulapp/features/community/domain/entities/post.dart';
import 'package:doulapp/features/community/domain/entities/post_comment.dart';
import 'package:doulapp/features/community/domain/entities/post_type.dart';
import 'package:doulapp/features/community/domain/entities/post_visibility.dart';
import 'package:doulapp/features/community/domain/entities/reaction_type.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_event.dart';
import 'package:doulapp/features/community/presentation/bloc/comments_state.dart';
import 'package:doulapp/features/community/presentation/bloc/create_post_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/create_post_event.dart';
import 'package:doulapp/features/community/presentation/bloc/create_post_state.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_event.dart';
import 'package:doulapp/features/community/presentation/bloc/saved_posts_state.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_event.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_state.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_event.dart';
import 'package:doulapp/features/community/presentation/bloc/topics_state.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_event.dart';
import 'package:doulapp/features/community/presentation/bloc/reaction_state.dart';
import 'package:doulapp/features/community/presentation/bloc/feed_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/feed_event.dart';
import 'package:doulapp/features/community/presentation/bloc/feed_state.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_event.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_state.dart';
import 'package:doulapp/features/community/presentation/pages/create_post_page.dart';
import 'package:doulapp/features/community/presentation/pages/feed_page.dart';
import 'package:doulapp/features/community/presentation/pages/post_detail_page.dart';
import 'package:doulapp/features/community/presentation/pages/saved_posts_page.dart';
import 'package:doulapp/features/community/presentation/pages/topics_page.dart';
import 'package:doulapp/features/for_me/presentation/pages/for_me_page.dart';
import 'package:doulapp/features/home/presentation/pages/home_page.dart';
import 'package:doulapp/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:doulapp/features/preferences/domain/entities/profile_visibility.dart';
import 'package:doulapp/features/preferences/domain/entities/user_preferences.dart';
import 'package:doulapp/features/preferences/presentation/bloc/preferences_bloc.dart';
import 'package:doulapp/features/preferences/presentation/bloc/preferences_event.dart';
import 'package:doulapp/features/preferences/presentation/bloc/preferences_state.dart';
import 'package:doulapp/features/preferences/presentation/pages/notifications_page.dart';
import 'package:doulapp/features/preferences/presentation/pages/privacy_page.dart';
import 'package:doulapp/features/profile/domain/entities/account_status.dart';
import 'package:doulapp/features/profile/domain/entities/app_role.dart';
import 'package:doulapp/features/profile/domain/entities/profile.dart';
import 'package:doulapp/features/profile/presentation/bloc/avatar_bloc.dart';
import 'package:doulapp/features/profile/presentation/bloc/avatar_event.dart';
import 'package:doulapp/features/profile/presentation/bloc/avatar_state.dart';
import 'package:doulapp/features/profile/presentation/bloc/edit_profile_bloc.dart';
import 'package:doulapp/features/profile/presentation/bloc/edit_profile_event.dart';
import 'package:doulapp/features/profile/presentation/bloc/edit_profile_state.dart';
import 'package:doulapp/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:doulapp/features/profile/presentation/bloc/profile_event.dart';
import 'package:doulapp/features/profile/presentation/bloc/profile_state.dart';
import 'package:doulapp/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:doulapp/features/profile/presentation/pages/profile_page.dart';
import 'package:doulapp/features/splash/presentation/pages/splash_page.dart';
import 'package:doulapp/features/support/presentation/pages/support_page.dart';
import 'package:doulapp/features/wellbeing/domain/entities/mood_checkin.dart';
import 'package:doulapp/features/wellbeing/domain/entities/need_option.dart';
import 'package:doulapp/features/wellbeing/domain/entities/recommendation.dart';
import 'package:doulapp/features/wellbeing/presentation/bloc/mood_checkin_bloc.dart';
import 'package:doulapp/features/wellbeing/presentation/bloc/mood_checkin_event.dart';
import 'package:doulapp/features/wellbeing/presentation/bloc/mood_checkin_state.dart';
import 'package:doulapp/features/wellbeing/presentation/bloc/mood_history_bloc.dart';
import 'package:doulapp/features/wellbeing/presentation/bloc/mood_history_event.dart';
import 'package:doulapp/features/wellbeing/presentation/bloc/mood_history_state.dart';
import 'package:doulapp/features/wellbeing/presentation/bloc/needs_bloc.dart';
import 'package:doulapp/features/wellbeing/presentation/bloc/needs_event.dart';
import 'package:doulapp/features/wellbeing/presentation/bloc/needs_state.dart';
import 'package:doulapp/features/wellbeing/presentation/pages/mood_checkin_page.dart';
import 'package:doulapp/features/wellbeing/presentation/pages/mood_history_page.dart';
import 'package:doulapp/features/wellbeing/presentation/pages/needs_selection_page.dart';
import 'package:doulapp/features/wellbeing/presentation/pages/recommendations_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLoginBloc extends MockBloc<LoginEvent, LoginState>
    implements LoginBloc {}

class MockRegisterBloc extends MockBloc<RegisterEvent, RegisterState>
    implements RegisterBloc {}

class MockForgotBloc extends MockBloc<ForgotPasswordEvent, ForgotPasswordState>
    implements ForgotPasswordBloc {}

class MockProfileBloc extends MockBloc<ProfileEvent, ProfileState>
    implements ProfileBloc {}

class MockAvatarBloc extends MockBloc<AvatarEvent, AvatarState>
    implements AvatarBloc {}

class MockEditProfileBloc extends MockBloc<EditProfileEvent, EditProfileState>
    implements EditProfileBloc {}

class MockPreferencesBloc extends MockBloc<PreferencesEvent, PreferencesState>
    implements PreferencesBloc {}

class MockMoodCheckinBloc extends MockBloc<MoodCheckinEvent, MoodCheckinState>
    implements MoodCheckinBloc {}

class MockMoodHistoryBloc extends MockBloc<MoodHistoryEvent, MoodHistoryState>
    implements MoodHistoryBloc {}

class MockNeedsBloc extends MockBloc<NeedsEvent, NeedsState>
    implements NeedsBloc {}

class MockActivitiesBloc extends MockBloc<ActivitiesEvent, ActivitiesState>
    implements ActivitiesBloc {}

class MockActivityDetailBloc
    extends MockBloc<ActivityDetailEvent, ActivityDetailState>
    implements ActivityDetailBloc {}

class MockActivitySessionBloc
    extends MockBloc<ActivitySessionEvent, ActivitySessionState>
    implements ActivitySessionBloc {}

class MockSavedActivitiesBloc
    extends MockBloc<SavedActivitiesEvent, SavedActivitiesState>
    implements SavedActivitiesBloc {}

class MockFeedBloc extends MockBloc<FeedEvent, FeedState> implements FeedBloc {}

class MockPostDetailBloc extends MockBloc<PostDetailEvent, PostDetailState>
    implements PostDetailBloc {}

class MockCommentsBloc extends MockBloc<CommentsEvent, CommentsState>
    implements CommentsBloc {}

class MockReactionBloc extends MockBloc<ReactionEvent, ReactionState>
    implements ReactionBloc {}

class MockSavedPostsBloc extends MockBloc<SavedPostsEvent, SavedPostsState>
    implements SavedPostsBloc {}

class MockTopicsBloc extends MockBloc<TopicsEvent, TopicsState>
    implements TopicsBloc {}

class MockSharePostBloc extends MockBloc<SharePostEvent, SharePostState>
    implements SharePostBloc {}

/// Temas cargados con [followed] seguidos.
MockTopicsBloc topicsBlocCon(
  List<CommunityCategory> categories, {
  Set<String> followed = const {},
}) {
  final bloc = MockTopicsBloc();
  when(
    () => bloc.state,
  ).thenReturn(TopicsLoaded(categories: categories, followedIds: followed));
  return bloc;
}

MockSharePostBloc sharePostBlocVacio() {
  final bloc = MockSharePostBloc();
  when(() => bloc.state).thenReturn(const SharePostState());
  return bloc;
}

/// Guardadas ya cargadas, con [savedIds] marcadas.
MockSavedPostsBloc savedPostsBlocCon(List<Post> posts) {
  final bloc = MockSavedPostsBloc();
  when(() => bloc.state).thenReturn(
    SavedPostsLoaded(posts: posts, savedIds: posts.map((p) => p.id).toSet()),
  );
  return bloc;
}

/// Un ReactionBloc con una reacción puesta: así la barra se mide con el chip
/// elegido, que es el estado más ancho.
MockReactionBloc reactionBlocConReaccion(String postId) {
  final bloc = MockReactionBloc();
  when(() => bloc.state).thenReturn(
    ReactionState(
      changed: {
        postId: const PostReaction(mine: ReactionType.same, count: 1280),
      },
    ),
  );
  return bloc;
}

class MockModerationBloc extends MockBloc<ModerationEvent, ModerationState>
    implements ModerationBloc {}

class MockReportDetailBloc
    extends MockBloc<ReportDetailEvent, ReportDetailState>
    implements ReportDetailBloc {}

class MockRoleAdminBloc extends MockBloc<RoleAdminEvent, RoleAdminState>
    implements RoleAdminBloc {}

class MockManageActivitiesBloc
    extends MockBloc<ManageActivitiesEvent, ManageActivitiesState>
    implements ManageActivitiesBloc {}

class MockActivityEditorBloc
    extends MockBloc<ActivityEditorEvent, ActivityEditorState>
    implements ActivityEditorBloc {}

class MockCreatePostBloc extends MockBloc<CreatePostEvent, CreatePostState>
    implements CreatePostBloc {}

class _FakeLinkOpener implements LinkOpener {
  const _FakeLinkOpener();

  @override
  Future<bool> open(String url) async => true;
}

/// Pinta cada pantalla en un teléfono de 390 × 844 y falla si algo se
/// desborda. La fuente de pruebas es más ancha que Inter, así que si cabe
/// aquí, cabe en el dispositivo.
void main() {
  final profile = Profile(
    id: 'uuid-1',
    displayName: 'Karla Mendoza',
    bio: 'Tomando un día a la vez.',
    accountStatus: AccountStatus.active,
    createdAt: DateTime.utc(2026, 2, 1),
    updatedAt: DateTime.utc(2026, 2, 1),
  );

  Future<void> pumpOnPhone(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: page));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('splash', (tester) async {
    await pumpOnPhone(
      tester,
      const SplashPage(nextRoute: '/', duration: Duration(hours: 1)),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('login', (tester) async {
    final bloc = MockLoginBloc();
    when(() => bloc.state).thenReturn(const LoginInitial());
    await pumpOnPhone(
      tester,
      BlocProvider<LoginBloc>.value(value: bloc, child: const LoginPage()),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('registro con un error visible', (tester) async {
    final bloc = MockRegisterBloc();
    when(() => bloc.state).thenReturn(
      const RegisterFailure('Ese correo ya tiene una cuenta. Inicia sesión.'),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<RegisterBloc>.value(
        value: bloc,
        child: const RegisterPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('recuperar acceso', (tester) async {
    final bloc = MockForgotBloc();
    when(
      () => bloc.state,
    ).thenReturn(const ForgotPasswordSuccess('ana@icesi.edu.co'));
    await pumpOnPhone(
      tester,
      BlocProvider<ForgotPasswordBloc>.value(
        value: bloc,
        child: const ForgotPasswordPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding', (tester) async {
    await pumpOnPhone(tester, const OnboardingPage());
    expect(tester.takeException(), isNull);
  });

  testWidgets('inicio', (tester) async {
    final bloc = MockProfileBloc();
    when(
      () => bloc.state,
    ).thenReturn(ProfileLoaded(profile: profile, email: 'karla@icesi.edu.co'));
    await pumpOnPhone(
      tester,
      BlocProvider<ProfileBloc>.value(value: bloc, child: const HomePage()),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('perfil', (tester) async {
    final bloc = MockProfileBloc();
    when(() => bloc.state).thenReturn(
      ProfileLoaded(
        profile: profile,
        email: 'karla@icesi.edu.co',
        roles: const [AppRole.user, AppRole.admin],
      ),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<ProfileBloc>.value(value: bloc, child: const ProfilePage()),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('editar perfil con un error visible', (tester) async {
    final profileBloc = MockProfileBloc();
    final editBloc = MockEditProfileBloc();
    final avatarBloc = MockAvatarBloc();
    when(() => avatarBloc.state).thenReturn(const AvatarInitial());
    when(
      () => profileBloc.state,
    ).thenReturn(ProfileLoaded(profile: profile, email: 'karla@icesi.edu.co'));
    when(() => editBloc.state).thenReturn(
      const EditProfileFailure('El nombre puede tener hasta 100 caracteres.'),
    );
    await pumpOnPhone(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<ProfileBloc>.value(value: profileBloc),
          BlocProvider<EditProfileBloc>.value(value: editBloc),
          BlocProvider<AvatarBloc>.value(value: avatarBloc),
        ],
        child: const EditProfilePage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('pestaña sin módulo', (tester) async {
    await pumpOnPhone(tester, const ComingSoonPage(title: 'Para mí'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('pestaña Para mí', (tester) async {
    await pumpOnPhone(tester, const ForMePage());
    expect(tester.takeException(), isNull);
  });

  testWidgets('pestaña Red de apoyo', (tester) async {
    await pumpOnPhone(tester, const SupportPage());
    expect(tester.takeException(), isNull);
  });

  testWidgets('pantalla de placeholder de función', (tester) async {
    await pumpOnPhone(
      tester,
      const FeaturePlaceholderPage(
        title: 'Microdescansos',
        subtitle: 'Pausas breves para respirar y descansar.',
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('sesión de microdescanso en curso (390×844)', (tester) async {
    final bloc = MockActivitySessionBloc();
    const activity = Activity(
      id: 'act-1',
      categoryId: 'cat-1',
      title: 'Respiración 4-7-8',
      description: 'Una pausa para bajar el ritmo.',
      contentText: 'Inhala en 4, sostén en 7 y exhala en 8.',
      modality: ActivityModality.practice,
      durationMinutes: 3,
    );
    when(() => bloc.state).thenReturn(
      const ActivitySessionActive(activity: activity, elapsedSeconds: 45),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<ActivitySessionBloc>.value(
        value: bloc,
        child: const ActivitySessionPage(activity: activity),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('actividades guardadas (390×844)', (tester) async {
    final bloc = MockSavedActivitiesBloc();
    const activity = Activity(
      id: 'act-1',
      categoryId: 'cat-1',
      title: 'Respiración diafragmática',
      description: 'Una pausa para conectar con tu respiración.',
      modality: ActivityModality.practice,
      durationMinutes: 5,
    );
    when(() => bloc.state).thenReturn(
      const SavedActivitiesLoaded(activities: [activity], savedIds: {'act-1'}),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<SavedActivitiesBloc>.value(
        value: bloc,
        child: const SavedActivitiesPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('notificaciones (390×844)', (tester) async {
    final bloc = MockPreferencesBloc();
    when(() => bloc.state).thenReturn(
      const PreferencesLoaded(
        preferences: UserPreferences(
          profileVisibility: ProfileVisibility.community,
          allowNotifications: true,
          wellbeingReminders: true,
          languageCode: 'es',
        ),
      ),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<PreferencesBloc>.value(
        value: bloc,
        child: const NotificationsPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('privacidad (390×844)', (tester) async {
    final bloc = MockPreferencesBloc();
    when(() => bloc.state).thenReturn(
      const PreferencesLoaded(
        preferences: UserPreferences(
          profileVisibility: ProfileVisibility.community,
          allowNotifications: true,
          wellbeingReminders: true,
          languageCode: 'es',
        ),
      ),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<PreferencesBloc>.value(
        value: bloc,
        child: const PrivacyPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('check-in de ánimo (390×844)', (tester) async {
    final bloc = MockMoodCheckinBloc();
    when(() => bloc.state).thenReturn(const MoodCheckinInitial());
    await pumpOnPhone(
      tester,
      BlocProvider<MoodCheckinBloc>.value(
        value: bloc,
        child: const MoodCheckinPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('historial de check-ins (390×844)', (tester) async {
    final bloc = MockMoodHistoryBloc();
    when(() => bloc.state).thenReturn(
      MoodHistoryLoaded([
        MoodCheckin(
          id: 'mc-1',
          moodScore: 4,
          note: 'Dormí un poco mejor hoy.',
          recordedAt: DateTime.utc(2026, 3, 1, 14, 30),
        ),
      ]),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<MoodHistoryBloc>.value(
        value: bloc,
        child: const MoodHistoryPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('selección de necesidades (390×844)', (tester) async {
    final bloc = MockNeedsBloc();
    when(() => bloc.state).thenReturn(
      const NeedsOptionsReady(
        options: [
          NeedOption(id: 'n1', code: 'rest', label: 'Necesito descansar'),
          NeedOption(id: 'n2', code: 'calm', label: 'Bajar la ansiedad'),
        ],
        selectedIds: {'n1'},
      ),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<NeedsBloc>.value(
        value: bloc,
        child: const NeedsSelectionPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('recomendaciones (390×844)', (tester) async {
    final bloc = MockNeedsBloc();
    when(() => bloc.state).thenReturn(
      const NeedsRecommendationsReady([
        Recommendation(
          id: 'r1',
          message: 'Haz una pausa de tres minutos para respirar despacio.',
          priority: 1,
          activityId: 'act-1',
          destinationCode: 'activities',
        ),
      ]),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<NeedsBloc>.value(
        value: bloc,
        child: const RecommendationsPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('catálogo de microdescansos (390×844)', (tester) async {
    final bloc = MockActivitiesBloc();
    const activity = Activity(
      id: 'act-1',
      categoryId: 'cat-1',
      title: 'Respiración 4-7-8',
      description: 'Una pausa para bajar el ritmo.',
      modality: ActivityModality.practice,
      durationMinutes: 3,
    );
    when(() => bloc.state).thenReturn(
      const ActivitiesLoaded(
        categories: [
          ActivityCategory(id: 'cat-1', name: 'Respiración', slug: 'resp'),
        ],
        activities: [activity],
      ),
    );
    await pumpOnPhone(
      tester,
      BlocProvider<ActivitiesBloc>.value(
        value: bloc,
        child: const ActivitiesPage(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('detalle de microdescanso (390×844)', (tester) async {
    final bloc = MockActivityDetailBloc();
    const activity = Activity(
      id: 'act-1',
      categoryId: 'cat-1',
      title: 'Respiración 4-7-8',
      description: 'Una pausa para bajar el ritmo.',
      contentText: 'Inhala en 4, sostén en 7 y exhala en 8.',
      externalUrl: 'https://ejemplo.org/guia',
      modality: ActivityModality.practice,
      durationMinutes: 3,
    );
    when(() => bloc.state).thenReturn(const ActivityDetailLoaded(activity));
    await pumpOnPhone(
      tester,
      BlocProvider<ActivityDetailBloc>.value(
        value: bloc,
        child: const ActivityDetailPage(
          activityId: 'act-1',
          linkOpener: _FakeLinkOpener(),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  group('comunidad', () {
    const categories = [
      CommunityCategory(
        id: 'c1',
        name: 'Primeras semanas',
        slug: 'primeras-semanas',
      ),
      CommunityCategory(
        id: 'c2',
        name: 'Cuerpo y recuperación',
        slug: 'cuerpo',
      ),
      CommunityCategory(id: 'c3', name: 'Sueño y cansancio', slug: 'sueno'),
    ];
    final post = Post(
      id: 'p1',
      authorId: 'a1',
      authorName: 'María Fernanda de los Ángeles Rodríguez',
      type: PostType.experience,
      body: 'Le pedí a mi hermana que viniera dos tardes por semana. ' * 6,
      visibility: PostVisibility.community,
      createdAt: DateTime.utc(2026, 3, 3),
      categories: categories,
      reactionCount: 1280,
      commentCount: 342,
    );

    testWidgets('feed (390×844)', (tester) async {
      final bloc = MockFeedBloc();
      when(() => bloc.state).thenReturn(
        FeedLoaded(
          categories: categories,
          posts: [post, post],
          hasMore: true,
          isLoadingMore: true,
        ),
      );
      await pumpOnPhone(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider<FeedBloc>.value(value: bloc),
            BlocProvider<ReactionBloc>.value(
              value: reactionBlocConReaccion('p1'),
            ),
            BlocProvider<SavedPostsBloc>.value(
              value: savedPostsBlocCon([post]),
            ),
            BlocProvider<TopicsBloc>.value(
              value: topicsBlocCon(categories, followed: const {'c1'}),
            ),
            BlocProvider<SharePostBloc>.value(value: sharePostBlocVacio()),
          ],
          child: const FeedPage(),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    /// Detalle con la conversación cargada; [replyingTo] ocupa una línea más
    /// arriba del cuadro de escribir.
    Future<void> pumpDetail(
      WidgetTester tester, {
      PostComment? replyingTo,
    }) async {
      final comments = [
        PostComment(
          id: 'k1',
          postId: 'p1',
          authorId: 'a2',
          authorName: 'Alejandra Valentina Gómez Restrepo',
          body: 'Qué bueno que te diste ese espacio.',
          createdAt: DateTime.utc(2026, 3, 4),
        ),
        PostComment(
          id: 'k2',
          postId: 'p1',
          authorId: 'a3',
          parentCommentId: 'k1',
          body: 'Igual yo.',
          createdAt: DateTime.utc(2026, 3, 5),
        ),
      ];

      final bloc = MockPostDetailBloc();
      when(() => bloc.state).thenReturn(PostDetailLoaded(post: post));
      final commentsBloc = MockCommentsBloc();
      when(() => commentsBloc.state).thenReturn(
        CommentsLoaded(
          postId: 'p1',
          comments: comments,
          replyingTo: replyingTo,
        ),
      );

      await pumpOnPhone(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider<PostDetailBloc>.value(value: bloc),
            BlocProvider<CommentsBloc>.value(value: commentsBloc),
            BlocProvider<ReactionBloc>.value(
              value: reactionBlocConReaccion('p1'),
            ),
            BlocProvider<SavedPostsBloc>.value(
              value: savedPostsBlocCon([post]),
            ),
            BlocProvider<SharePostBloc>.value(value: sharePostBlocVacio()),
          ],
          child: const PostDetailPage(postId: 'p1'),
        ),
      );
    }

    testWidgets('detalle de publicación (390×844)', (tester) async {
      await pumpDetail(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('detalle respondiendo a un comentario (390×844)', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        replyingTo: PostComment(
          id: 'k1',
          postId: 'p1',
          authorId: 'a2',
          authorName: 'Alejandra Valentina Gómez Restrepo',
          body: 'Qué bueno que te diste ese espacio.',
          createdAt: DateTime.utc(2026, 3, 4),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('mis temas (390×844)', (tester) async {
      await pumpOnPhone(
        tester,
        BlocProvider<TopicsBloc>.value(
          value: topicsBlocCon(categories, followed: const {'c1', 'c3'}),
          child: const TopicsPage(),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('guardadas (390×844)', (tester) async {
      await pumpOnPhone(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider<SavedPostsBloc>.value(
              value: savedPostsBlocCon([post, post]),
            ),
            BlocProvider<ReactionBloc>.value(
              value: reactionBlocConReaccion('p1'),
            ),
          ],
          child: const SavedPostsPage(),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('guardadas vacías (390×844)', (tester) async {
      await pumpOnPhone(
        tester,
        BlocProvider<SavedPostsBloc>.value(
          value: savedPostsBlocCon(const []),
          child: const SavedPostsPage(),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('escribir con un error visible (390×844)', (tester) async {
      final bloc = MockCreatePostBloc();
      when(() => bloc.state).thenReturn(
        const CreatePostState(
          status: CreatePostStatus.editing,
          categories: categories,
          selectedCategoryIds: {'c1', 'c3'},
          body: 'Hola',
          errorMessage:
              'Elige al menos una categoría para que otras madres te encuentren.',
        ),
      );
      await pumpOnPhone(
        tester,
        BlocProvider<CreatePostBloc>.value(
          value: bloc,
          child: const CreatePostPage(),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('moderación y administración', () {
    final longReport = ContentReport(
      id: 'rep-1',
      reason: ReportReason.harassment,
      details: 'Insulta a otra usuaria en varios comentarios seguidos. ' * 4,
      status: ReportStatus.pending,
      createdAt: DateTime.utc(2026, 11, 20, 10),
      reporterName: 'María Fernanda de los Ángeles Rodríguez',
      content: ReportedContent(
        kind: ReportedContentKind.post,
        id: 'post-1',
        body: 'Texto de la publicación reportada, bastante largo. ' * 8,
        authorId: 'author-1',
        authorName: 'Ana Lucía Gómez de la Torre',
      ),
    );

    testWidgets('moderación: lista de reportes (390×844)', (tester) async {
      final bloc = MockModerationBloc();
      when(() => bloc.state).thenReturn(
        ModerationLoaded(
          filter: ReportStatus.pending,
          reports: [longReport, longReport, longReport],
        ),
      );
      await pumpOnPhone(
        tester,
        BlocProvider<ModerationBloc>.value(
          value: bloc,
          child: const ModerationPage(),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('moderación: detalle de un reporte (390×844)', (tester) async {
      final bloc = MockReportDetailBloc();
      when(
        () => bloc.state,
      ).thenReturn(ReportDetailState(report: longReport, isWorking: true));
      await pumpOnPhone(
        tester,
        BlocProvider<ReportDetailBloc>.value(
          value: bloc,
          child: const ReportDetailPage(),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('administración: roles del equipo (390×844)', (tester) async {
      final bloc = MockRoleAdminBloc();
      when(() => bloc.state).thenReturn(
        const RoleAdminState(
          status: RoleAdminStatus.ready,
          query: 'María',
          workingUserId: 'u2',
          users: [
            ManagedUser(
              id: 'u1',
              displayName: 'María Fernanda de los Ángeles Rodríguez',
              roles: [AppRole.user, AppRole.moderator],
            ),
            ManagedUser(
              id: 'u2',
              displayName: 'Ana Lucía Gómez de la Torre',
              roles: [AppRole.user],
            ),
            ManagedUser(
              id: 'u3',
              displayName: 'Administración Doulapp',
              roles: [AppRole.user, AppRole.admin],
            ),
          ],
        ),
      );
      await pumpOnPhone(
        tester,
        BlocProvider<RoleAdminBloc>.value(
          value: bloc,
          child: const RoleAdminPage(),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    const activityCategories = [
      ActivityCategory(id: 'c1', name: 'Respiración', slug: 'respiracion'),
      ActivityCategory(
        id: 'c2',
        name: 'Movimiento suave y estiramientos',
        slug: 'movimiento',
      ),
      ActivityCategory(id: 'c3', name: 'Descanso', slug: 'descanso'),
    ];
    const longActivity = Activity(
      id: 'a1',
      categoryId: 'c2',
      title:
          'Estiramiento suave de cuello y hombros después de amamantar en la noche',
      description: 'Una pausa breve.',
      modality: ActivityModality.practice,
      durationMinutes: 15,
      isPublished: false,
    );

    testWidgets('gestionar microdescansos (390×844)', (tester) async {
      final bloc = MockManageActivitiesBloc();
      when(() => bloc.state).thenReturn(
        const ManageActivitiesState(
          status: ManageActivitiesStatus.ready,
          categories: activityCategories,
          busyIds: {'a1'},
          activities: [
            longActivity,
            Activity(
              id: 'a2',
              categoryId: 'c1',
              title: 'Respiración 4-7-8',
              description: 'd',
              modality: ActivityModality.listen,
              durationMinutes: 3,
            ),
          ],
        ),
      );
      await pumpOnPhone(
        tester,
        BlocProvider<ManageActivitiesBloc>.value(
          value: bloc,
          child: const ManageActivitiesPage(),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('editar microdescanso con un error visible (390×844)', (
      tester,
    ) async {
      final bloc = MockActivityEditorBloc();
      when(() => bloc.state).thenReturn(
        const ActivityEditorState(
          status: ActivityEditorStatus.ready,
          categories: activityCategories,
          errorMessage: 'La duración debe ser un número de minutos mayor a 0.',
        ),
      );
      await pumpOnPhone(
        tester,
        BlocProvider<ActivityEditorBloc>.value(
          value: bloc,
          child: const ActivityEditorPage(initial: longActivity),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
