import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../usecase/usecase.dart';

import '../../features/activities/domain/entities/activity.dart';
import '../../features/activities/domain/entities/activity_modality.dart';
import '../../features/activities/presentation/bloc/activities_bloc.dart';
import '../../features/activities/presentation/bloc/activities_event.dart';
import '../../features/activities/presentation/bloc/activity_detail_bloc.dart';
import '../../features/activities/presentation/bloc/activity_editor_bloc.dart';
import '../../features/activities/presentation/bloc/activity_editor_event.dart';
import '../../features/activities/presentation/bloc/manage_activities_bloc.dart';
import '../../features/activities/presentation/bloc/manage_activities_event.dart';
import '../../features/activities/presentation/bloc/activity_detail_event.dart';
import '../../features/activities/presentation/bloc/activity_session_bloc.dart';
import '../../features/activities/presentation/bloc/activity_session_event.dart';
import '../../features/activities/presentation/bloc/saved_activities_bloc.dart';
import '../../features/activities/presentation/bloc/saved_activities_event.dart';
import '../../features/activities/presentation/pages/activities_page.dart';
import '../../features/activities/presentation/pages/activity_detail_page.dart';
import '../../features/activities/presentation/pages/activity_editor_page.dart';
import '../../features/activities/presentation/pages/manage_activities_page.dart';
import '../../features/activities/presentation/pages/activity_session_page.dart';
import '../../features/activities/presentation/pages/saved_activities_page.dart';
import '../../features/activities/presentation/services/link_opener.dart';
import '../../features/auth/presentation/bloc/forgot_password_bloc.dart';
import '../../features/auth/presentation/bloc/login_bloc.dart';
import '../../features/auth/presentation/bloc/register_bloc.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/administration/domain/usecases/resolve_administrator.dart';
import '../../features/administration/presentation/bloc/role_admin_bloc.dart';
import '../../features/administration/presentation/bloc/role_admin_event.dart';
import '../../features/administration/presentation/pages/role_admin_page.dart';
import '../../features/blocking/presentation/bloc/block_user_bloc.dart';
import '../../features/blocking/presentation/bloc/block_user_state.dart';
import '../../features/blocking/presentation/bloc/blocked_users_bloc.dart';
import '../../features/blocking/presentation/bloc/blocked_users_event.dart';
import '../../features/blocking/presentation/pages/blocked_users_page.dart';
import '../../features/blocking/presentation/widgets/block_user_menu.dart';
import '../../features/community/presentation/bloc/comments_bloc.dart';
import '../../features/community/presentation/bloc/comments_event.dart';
import '../../features/community/domain/entities/post.dart';
import '../../features/community/domain/entities/post_comment.dart';
import '../../features/community/presentation/bloc/create_post_bloc.dart';
import '../../features/community/presentation/bloc/create_post_event.dart';
import '../../features/community/presentation/bloc/feed_bloc.dart';
import '../../features/community/presentation/bloc/feed_event.dart';
import '../../features/community/presentation/bloc/post_detail_bloc.dart';
import '../../features/community/presentation/bloc/reaction_bloc.dart';
import '../../features/community/presentation/bloc/saved_posts_bloc.dart';
import '../../features/community/presentation/bloc/share_post_bloc.dart';
import '../../features/community/presentation/bloc/topics_bloc.dart';
import '../../features/community/presentation/bloc/topics_event.dart';
import '../../features/community/presentation/bloc/saved_posts_event.dart';
import '../../features/community/presentation/bloc/post_detail_event.dart';
import '../../features/community/presentation/pages/create_post_page.dart';
import '../../features/community/presentation/pages/feed_page.dart';
import '../../features/community/presentation/pages/post_detail_page.dart';
import '../../features/community/presentation/pages/saved_posts_page.dart';
import '../../features/community/presentation/pages/topics_page.dart';
import '../../features/community/presentation/services/post_image_picker.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/moderation/domain/entities/content_report.dart';
import '../../features/moderation/domain/usecases/resolve_moderator.dart';
import '../../features/moderation/presentation/bloc/moderation_bloc.dart';
import '../../features/moderation/presentation/bloc/moderation_event.dart';
import '../../features/moderation/presentation/bloc/report_bloc.dart';
import '../../features/moderation/presentation/bloc/report_detail_bloc.dart';
import '../../features/moderation/presentation/pages/moderation_page.dart';
import '../../features/moderation/presentation/pages/report_detail_page.dart';
import '../../features/moderation/presentation/widgets/report_sheet.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/notifications/presentation/bloc/notifications_event.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart'
    as in_app_notifications;
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/preferences/presentation/bloc/preferences_bloc.dart';
import '../../features/preferences/presentation/bloc/preferences_event.dart';
import '../../features/preferences/presentation/pages/notifications_page.dart';
import '../../features/preferences/presentation/pages/privacy_page.dart';
import '../../features/profile/presentation/bloc/avatar_bloc.dart';
import '../../features/profile/presentation/bloc/edit_profile_bloc.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/bloc/profile_event.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/support/presentation/pages/support_page.dart';
import '../../features/wellbeing/presentation/bloc/mood_checkin_bloc.dart';
import '../../features/wellbeing/presentation/bloc/needs_bloc.dart';
import '../../features/wellbeing/presentation/bloc/needs_event.dart';
import '../../features/wellbeing/presentation/bloc/mood_history_bloc.dart';
import '../../features/wellbeing/presentation/bloc/mood_history_event.dart';
import '../../features/wellbeing/presentation/pages/mood_checkin_page.dart';
import '../../features/wellbeing/presentation/pages/needs_selection_page.dart';
import '../../features/wellbeing/presentation/pages/recommendations_page.dart';
import '../../features/wellbeing/presentation/pages/mood_history_page.dart';
import '../../injection_container.dart';
import '../widgets/app_shell.dart';
import 'session_notifier.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const forMe = '/for-me';
  static const support = '/support';
  static const activities = '/activities';
  static const moodCheckin = '/wellbeing/checkin';
  static const moodHistory = '/wellbeing/history';
  static const needs = '/wellbeing/needs';
  static const recommendations = '/wellbeing/recommendations';
  static const activityDetail = '/activities/:id';
  static const activitySession = '/activities/:id/session';
  static const savedActivities = '/activities/saved';
  static const community = '/community';
  static const createPost = '/community/new';
  static const savedPosts = '/community/saved';
  static const topics = '/community/topics';
  static const postDetail = '/community/posts/:id';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const notifications = '/profile/notifications';
  static const notificationsInbox = '/notifications';
  static const privacy = '/profile/privacy';
  static const blockedUsers = '/profile/privacy/blocked';
  static const moderation = '/profile/moderation';
  static const administration = '/profile/administration';
  static const reportDetail = '/profile/moderation/report';
  static const manageActivities = '/profile/manage-activities';
  static const activityEditor = '/profile/manage-activities/edit';

  static String activityDetailPath(String id) => '/activities/$id';
  static String activitySessionPath(String id) => '/activities/$id/session';
  static String postDetailPath(String id) => '/community/posts/$id';

  /// A dónde llega la usuaria después de iniciar sesión o terminar el
  /// onboarding: la pantalla de inicio.
  static const postAuth = home;
}

class AppRouter {
  AppRouter._();

  /// Rutas a las que puede entrar quien aún no inició sesión.
  static const _publicRoutes = {
    AppRoutes.splash,
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.forgotPassword,
  };

  /// [session] activa el control de acceso: sin sesión solo se ven las rutas
  /// públicas, y con sesión iniciada no se vuelve a la pantalla de inicio de
  /// sesión. Sin [session] el router no restringe nada (útil en pruebas).
  static GoRouter createRouter({
    String initialLocation = AppRoutes.login,
    SessionNotifier? session,
  }) {
    // Un solo bloc de bloqueos para toda la comunidad: así el «Deshacer»
    // sigue funcionando aunque la pantalla donde se bloqueó ya se cerró.
    late final blockUserBloc = sl<BlockUserBloc>();

    // Un solo bloc de notificaciones in-app para mantener sincronizado el
    // contador de no leídas entre Inicio, Comunidad y la lista de avisos.
    late final notificationsBloc = sl<NotificationsBloc>();

    Widget? postMenu(BuildContext context, Post post) {
      if (post.authorId == session?.user?.id) return null;
      return BlockUserMenu(
        authorId: post.authorId,
        authorName: post.authorName,
        onReport: () => ReportSheet.show(
          context,
          bloc: sl<ReportBloc>(),
          postId: post.id,
          contentAuthorId: post.authorId,
          contentBody: post.body,
          contentAuthorName: post.authorName,
        ),
      );
    }

    Widget? commentMenu(BuildContext context, PostComment comment) {
      if (comment.authorId == session?.user?.id) return null;
      return BlockUserMenu(
        buttonKey: Key('comment_menu_${comment.id}'),
        authorId: comment.authorId,
        authorName: comment.authorName,
        onReport: () => ReportSheet.show(
          context,
          bloc: sl<ReportBloc>(),
          commentId: comment.id,
          contentAuthorId: comment.authorId,
          contentBody: comment.body,
          contentAuthorName: comment.authorName,
        ),
      );
    }

    return GoRouter(
      initialLocation: initialLocation,
      refreshListenable: session,
      redirect: session == null
          ? null
          : (context, state) => redirectFor(
              isAuthenticated: session.isAuthenticated,
              location: state.matchedLocation,
            ),
      routes: [
        // La raíz no es una pantalla: llega, por ejemplo, al volver de Google
        // en web (`/?code=…`). La portada decide a dónde seguir.
        GoRoute(path: '/', redirect: (_, _) => AppRoutes.splash),
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => SplashPage(
            nextRoute: session?.isAuthenticated ?? false
                ? AppRoutes.postAuth
                : AppRoutes.login,
          ),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<LoginBloc>(),
            child: const LoginPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<RegisterBloc>(),
            child: const RegisterPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<ForgotPasswordBloc>(),
            child: const ForgotPasswordPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => const OnboardingPage(),
        ),
        GoRoute(
          path: AppRoutes.activities,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    sl<ActivitiesBloc>()..add(const ActivitiesRequested()),
              ),
              BlocProvider(
                create: (_) =>
                    sl<SavedActivitiesBloc>()
                      ..add(const SavedActivitiesRequested()),
              ),
            ],
            child: const ActivitiesPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.moodCheckin,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<MoodCheckinBloc>(),
            child: const MoodCheckinPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.moodHistory,
          builder: (context, state) => BlocProvider(
            create: (_) =>
                sl<MoodHistoryBloc>()..add(const MoodHistoryRequested()),
            child: const MoodHistoryPage(),
          ),
        ),
        // Las dos pantallas comparten el NeedsBloc: la selección y lo que se
        // recomienda a partir de ella son una sola conversación.
        ShellRoute(
          builder: (context, state, child) => BlocProvider(
            create: (_) => sl<NeedsBloc>()..add(const NeedOptionsRequested()),
            child: child,
          ),
          routes: [
            GoRoute(
              path: AppRoutes.needs,
              builder: (context, state) => const NeedsSelectionPage(),
            ),
            GoRoute(
              path: AppRoutes.recommendations,
              builder: (context, state) => const RecommendationsPage(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.savedActivities,
          builder: (context, state) => BlocProvider(
            create: (_) =>
                sl<SavedActivitiesBloc>()
                  ..add(const SavedActivitiesRequested()),
            child: const SavedActivitiesPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.community,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => sl<FeedBloc>()..add(const FeedRequested()),
              ),
              BlocProvider(create: (_) => sl<ReactionBloc>()),
              BlocProvider(
                create: (_) =>
                    sl<SavedPostsBloc>()..add(const SavedPostsRequested()),
              ),
              BlocProvider(
                create: (_) => sl<TopicsBloc>()..add(const TopicsRequested()),
              ),
              BlocProvider(create: (_) => sl<SharePostBloc>()),
              BlocProvider.value(value: blockUserBloc),
              BlocProvider.value(
                value: notificationsBloc
                  ..add(const NotificationsUnreadCountRequested()),
              ),
            ],
            // Al bloquear (o deshacer) el feed se actualiza solo.
            child: BlocListener<BlockUserBloc, BlockUserState>(
              listenWhen: (_, current) =>
                  current is BlockUserBlocked || current is BlockUserUnblocked,
              listener: (context, _) =>
                  context.read<FeedBloc>().add(const FeedRefreshed()),
              child: FeedPage(postMenuBuilder: postMenu),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.createPost,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<CreatePostBloc>()..add(const CreatePostStarted()),
            child: CreatePostPage(imagePicker: sl<PostImagePicker>()),
          ),
        ),
        GoRoute(
          path: AppRoutes.topics,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<TopicsBloc>()..add(const TopicsRequested()),
            child: const TopicsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.savedPosts,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    sl<SavedPostsBloc>()..add(const SavedPostsRequested()),
              ),
              BlocProvider(create: (_) => sl<ReactionBloc>()),
            ],
            child: const SavedPostsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.postDetail,
          builder: (context, state) {
            final postId = state.pathParameters['id'] ?? '';
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) =>
                      sl<PostDetailBloc>()..add(PostDetailRequested(postId)),
                ),
                BlocProvider(
                  create: (_) =>
                      sl<CommentsBloc>()..add(CommentsRequested(postId)),
                ),
                BlocProvider(create: (_) => sl<ReactionBloc>()),
                BlocProvider(
                  create: (_) =>
                      sl<SavedPostsBloc>()..add(const SavedPostsRequested()),
                ),
                BlocProvider(create: (_) => sl<SharePostBloc>()),
                BlocProvider.value(value: blockUserBloc),
              ],
              // Al bloquear a la autora se vuelve al feed, como en Instagram.
              child: BlocListener<BlockUserBloc, BlockUserState>(
                listenWhen: (_, current) => current is BlockUserBlocked,
                listener: (context, _) {
                  if (context.canPop()) context.pop();
                },
                child: PostDetailPage(
                  postId: postId,
                  postMenuBuilder: postMenu,
                  commentMenuBuilder: commentMenu,
                ),
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.notificationsInbox,
          builder: (context, state) => BlocProvider.value(
            value: notificationsBloc..add(const NotificationsRequested()),
            child: const in_app_notifications.NotificationsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.activityDetail,
          builder: (context, state) {
            final activityId = state.pathParameters['id'] ?? '';
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) =>
                      sl<ActivityDetailBloc>()
                        ..add(ActivityDetailRequested(activityId)),
                ),
                BlocProvider(
                  create: (_) =>
                      sl<SavedActivitiesBloc>()
                        ..add(const SavedActivitiesRequested()),
                ),
              ],
              child: ActivityDetailPage(
                activityId: activityId,
                linkOpener: sl<LinkOpener>(),
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.activitySession,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            final activity = state.extra is Activity
                ? state.extra as Activity
                : Activity(
                    id: id,
                    categoryId: '',
                    title: 'Pausa breve',
                    description: 'Tómate este momento a tu propio ritmo.',
                    modality: ActivityModality.practice,
                    durationMinutes: 5,
                  );

            return BlocProvider(
              create: (_) =>
                  sl<ActivitySessionBloc>()
                    ..add(ActivitySessionStarted(activity)),
              child: ActivitySessionPage(activity: activity),
            );
          },
        ),
        // Pantallas principales: comparten el ProfileBloc (saludo e información
        // del perfil) y la navegación inferior.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    sl<ProfileBloc>()..add(const ProfileLoadRequested()),
              ),
              BlocProvider.value(
                value: notificationsBloc
                  ..add(const NotificationsUnreadCountRequested()),
              ),
            ],
            child: AppShell(navigationShell: navigationShell),
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => const HomePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.forMe,
                  builder: (context, state) => BlocProvider(
                    create: (_) =>
                        sl<ActivitiesBloc>()..add(const ActivitiesRequested()),
                    child: const ActivitiesPage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.support,
                  builder: (context, state) => const SupportPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profile,
                  builder: (context, state) => const ProfilePage(),
                  routes: [
                    // Dentro del shell para compartir el ProfileBloc.
                    GoRoute(
                      path: 'edit',
                      builder: (context, state) => MultiBlocProvider(
                        providers: [
                          BlocProvider(create: (_) => sl<EditProfileBloc>()),
                          BlocProvider(create: (_) => sl<AvatarBloc>()),
                        ],
                        child: const EditProfilePage(),
                      ),
                    ),
                    GoRoute(
                      path: 'notifications',
                      builder: (context, state) => BlocProvider(
                        create: (_) =>
                            sl<PreferencesBloc>()
                              ..add(const PreferencesLoadRequested()),
                        child: const NotificationsPage(),
                      ),
                    ),
                    GoRoute(
                      path: 'moderation',
                      // Solo moderadoras y administradoras; el resto vuelve al perfil.
                      redirect: (context, state) =>
                          moderationRedirect(sl<ResolveModerator>()),
                      builder: (context, state) => BlocProvider(
                        create: (_) =>
                            sl<ModerationBloc>()
                              ..add(const ModerationStarted()),
                        child: const ModerationPage(),
                      ),
                      routes: [
                        GoRoute(
                          path: 'report',
                          redirect: (context, state) async =>
                              state.extra is ContentReport
                              ? moderationRedirect(sl<ResolveModerator>())
                              : AppRoutes.moderation,
                          builder: (context, state) => BlocProvider(
                            create: (_) => sl<ReportDetailBloc>(
                              param1: state.extra! as ContentReport,
                            ),
                            child: const ReportDetailPage(),
                          ),
                        ),
                      ],
                    ),
                    GoRoute(
                      path: 'manage-activities',
                      // Solo moderadoras y administradoras; el resto vuelve al perfil.
                      redirect: (context, state) =>
                          moderationRedirect(sl<ResolveModerator>()),
                      builder: (context, state) => BlocProvider(
                        create: (_) =>
                            sl<ManageActivitiesBloc>()
                              ..add(const ManageActivitiesStarted()),
                        child: const ManageActivitiesPage(),
                      ),
                      routes: [
                        GoRoute(
                          path: 'edit',
                          redirect: (context, state) =>
                              moderationRedirect(sl<ResolveModerator>()),
                          builder: (context, state) {
                            // Sin actividad en `extra` el formulario crea una.
                            final initial = state.extra is Activity
                                ? state.extra as Activity
                                : null;
                            return BlocProvider(
                              create: (_) =>
                                  sl<ActivityEditorBloc>(param1: initial)
                                    ..add(const ActivityEditorStarted()),
                              child: ActivityEditorPage(initial: initial),
                            );
                          },
                        ),
                      ],
                    ),
                    GoRoute(
                      path: 'administration',
                      // Solo la administradora; el resto vuelve al perfil.
                      redirect: (context, state) =>
                          administrationRedirect(sl<ResolveAdministrator>()),
                      builder: (context, state) => BlocProvider(
                        create: (_) =>
                            sl<RoleAdminBloc>()..add(const RoleAdminStarted()),
                        child: const RoleAdminPage(),
                      ),
                    ),
                    GoRoute(
                      path: 'privacy',
                      builder: (context, state) => BlocProvider(
                        create: (_) =>
                            sl<PreferencesBloc>()
                              ..add(const PreferencesLoadRequested()),
                        child: const PrivacyPage(),
                      ),
                      routes: [
                        GoRoute(
                          path: 'blocked',
                          builder: (context, state) => BlocProvider(
                            create: (_) =>
                                sl<BlockedUsersBloc>()
                                  ..add(const BlockedUsersRequested()),
                            child: const BlockedUsersPage(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  /// Guardia de las rutas de moderación: `null` deja pasar a quien puede
  /// moderar y manda al perfil a cualquier otra cuenta.
  @visibleForTesting
  static Future<String?> moderationRedirect(
    ResolveModerator resolveModerator,
  ) async {
    final access = await resolveModerator(const NoParams());
    return access.isRight() ? null : AppRoutes.profile;
  }

  /// Guardia de la ruta de administración: `null` deja pasar a la
  /// administradora y manda al perfil a cualquier otra cuenta.
  @visibleForTesting
  static Future<String?> administrationRedirect(
    ResolveAdministrator resolveAdministrator,
  ) async {
    final access = await resolveAdministrator(const NoParams());
    return access.isRight() ? null : AppRoutes.profile;
  }

  /// Decide a dónde redirigir según la sesión; `null` deja pasar.
  @visibleForTesting
  static String? redirectFor({
    required bool isAuthenticated,
    required String location,
  }) {
    final isPublic = _publicRoutes.contains(location);

    if (!isAuthenticated && !isPublic) return AppRoutes.login;
    if (!isAuthenticated) return null;

    // Con sesión no tiene sentido quedarse en las pantallas de acceso. Eso
    // pasa al volver de Google: la sesión llega mientras sigue abierta la
    // pantalla desde la que se pidió.
    return switch (location) {
      AppRoutes.login || AppRoutes.forgotPassword => AppRoutes.postAuth,
      // Quien acaba de crear su cuenta (con correo o con Google desde
      // «Crear cuenta») pasa por la bienvenida.
      AppRoutes.register => AppRoutes.onboarding,
      _ => null,
    };
  }

  static final GoRouter router = createRouter(
    initialLocation: AppRoutes.splash,
    session: sl<SessionNotifier>(),
  );
}
