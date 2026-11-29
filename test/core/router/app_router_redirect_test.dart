import 'package:doulapp/core/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sin sesión', () {
    test('deja ver el inicio de sesión y el registro', () {
      for (final route in [
        AppRoutes.splash,
        AppRoutes.login,
        AppRoutes.register,
      ]) {
        expect(
          AppRouter.redirectFor(isAuthenticated: false, location: route),
          isNull,
          reason: route,
        );
      }
    });

    test('envía al inicio de sesión desde las rutas privadas', () {
      for (final route in [
        AppRoutes.home,
        AppRoutes.forMe,
        AppRoutes.support,
        AppRoutes.profile,
        AppRoutes.editProfile,
        AppRoutes.notifications,
        AppRoutes.privacy,
        AppRoutes.onboarding,
        AppRoutes.moodCheckin,
        AppRoutes.moodHistory,
        AppRoutes.needs,
        AppRoutes.recommendations,
        AppRoutes.activities,
        AppRoutes.savedActivities,
      ]) {
        expect(
          AppRouter.redirectFor(isAuthenticated: false, location: route),
          AppRoutes.login,
          reason: route,
        );
      }
    });
  });

  group('con sesión', () {
    test('tras iniciar sesión llega a la pantalla de inicio', () {
      expect(AppRoutes.postAuth, AppRoutes.home);
    });

    test('no se queda en el inicio de sesión ni en recuperar contraseña', () {
      for (final route in [AppRoutes.login, AppRoutes.forgotPassword]) {
        expect(
          AppRouter.redirectFor(isAuthenticated: true, location: route),
          AppRoutes.home,
          reason: route,
        );
      }
    });

    test('al crear la cuenta (también con Google) pasa por la bienvenida', () {
      expect(
        AppRouter.redirectFor(
          isAuthenticated: true,
          location: AppRoutes.register,
        ),
        AppRoutes.onboarding,
      );
    });

    test('deja ver el inicio, el perfil y el onboarding', () {
      for (final route in [
        AppRoutes.splash,
        AppRoutes.home,
        AppRoutes.profile,
        AppRoutes.onboarding,
      ]) {
        expect(
          AppRouter.redirectFor(isAuthenticated: true, location: route),
          isNull,
          reason: route,
        );
      }
    });
  });
}
