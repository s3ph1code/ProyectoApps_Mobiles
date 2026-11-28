import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/social_provider.dart';
import '../bloc/login_bloc.dart';
import '../bloc/login_event.dart';
import '../bloc/login_state.dart';

/// Borde suave de los campos del formulario de acceso.
const _fieldBorder = Color(0xFFE6DCF5);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(
      LoginSubmitted(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
  }

  void _continueWith(SocialProvider provider) {
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(LoginProviderPressed(provider));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo pastel con formas orgánicas.
          Image.asset(
            'assets/images/login_background.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFFFDF2FA), AppColors.cream, Color(0xFFEDE6F9)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: BlocConsumer<LoginBloc, LoginState>(
              listener: (context, state) {
                if (state is LoginSuccess) context.go(AppRoutes.postAuth);
              },
              builder: (context, state) {
                final isLoading = state is LoginLoading;
                final error = state is LoginFailure ? state.message : null;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - AppSpacing.xxl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _HeaderArea(),
                            const SizedBox(height: AppSpacing.xl),
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.screenHMargin,
                              ),
                              child: _TitleBlock(),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.screenHMargin,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (error != null) ...[
                                    _ErrorBanner(message: error),
                                    const SizedBox(height: AppSpacing.lg),
                                  ],
                                  _FormCard(
                                    emailController: _emailController,
                                    passwordController: _passwordController,
                                    obscurePassword: _obscurePassword,
                                    isLoading: isLoading,
                                    onToggleObscure: () => setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    ),
                                    onSubmit: _submit,
                                    onForgot: () =>
                                        context.go(AppRoutes.forgotPassword),
                                  ),
                                  const SizedBox(height: AppSpacing.xxl),
                                  const _OrDivider(),
                                  const SizedBox(height: AppSpacing.lg),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _SocialButton(
                                          key: const Key('login_google_button'),
                                          provider: SocialProvider.google,
                                          asset: 'assets/brands/google.png',
                                          fallbackIcon:
                                              Icons.g_mobiledata_rounded,
                                          onPressed: isLoading
                                              ? null
                                              : () => _continueWith(
                                                  SocialProvider.google,
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: _SocialButton(
                                          key: const Key(
                                            'login_facebook_button',
                                          ),
                                          provider: SocialProvider.facebook,
                                          asset: 'assets/brands/facebook.png',
                                          fallbackIcon: Icons.facebook_rounded,
                                          onPressed: isLoading
                                              ? null
                                              : () => _continueWith(
                                                  SocialProvider.facebook,
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
                                  _RegisterRow(
                                    onPressed: isLoading
                                        ? null
                                        : () => context.go(AppRoutes.register),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Zona superior: la ilustración de maternidad arriba a la derecha y la marca
/// apoyada abajo a la izquierda, como en el diseño de referencia.
class _HeaderArea extends StatelessWidget {
  const _HeaderArea();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final heroWidth = (width * 0.64).clamp(170.0, 300.0);
    // La ilustración es 390 × 350.
    final heroHeight = heroWidth * 350 / 390;

    return SizedBox(
      height: heroHeight + AppSpacing.sm,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -AppSpacing.lg,
            top: 0,
            child: Image.asset(
              'assets/images/login_hero.png',
              width: heroWidth,
              height: heroHeight,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => SizedBox(
                width: heroWidth,
                height: heroHeight,
              ),
            ),
          ),
          const Positioned(
            left: AppSpacing.screenHMargin,
            bottom: 0,
            child: _BrandRow(),
          ),
        ],
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.spa_rounded, size: 32, color: AppColors.sage),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'Doulapp',
          style: GoogleFonts.inter(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
            letterSpacing: -0.6,
          ),
        ),
      ],
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock();

  @override
  Widget build(BuildContext context) {
    final title = GoogleFonts.inter(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      height: 1.15,
      letterSpacing: -0.9,
      color: AppColors.ink,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'Bienvenida a '),
              TextSpan(
                text: 'Doulapp',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.sageLight,
                  decorationThickness: 3,
                ),
              ),
            ],
          ),
          style: title,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Un espacio para cuidarte, escucharte y pedir apoyo cuando lo '
          'necesites.',
          style: GoogleFonts.inter(
            fontSize: 15.5,
            height: 1.45,
            color: AppColors.inkSoft,
          ),
        ),
      ],
    );
  }
}

/// Tarjeta del formulario: fondo claro translúcido, esquinas muy redondeadas y
/// una sombra apenas perceptible.
class _FormCard extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isLoading;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;
  final VoidCallback onForgot;

  const _FormCard({
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isLoading,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.onForgot,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('Correo electrónico'),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: const Key('login_email_field'),
            controller: emailController,
            enabled: !isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            decoration: _fieldDecoration(
              hint: 'tucorreo@ejemplo.com',
              icon: Icons.mail_outline_rounded,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _FieldLabel('Contraseña'),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: const Key('login_password_field'),
            controller: passwordController,
            enabled: !isLoading,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => isLoading ? null : onSubmit(),
            decoration: _fieldDecoration(
              hint: 'Tu contraseña',
              icon: Icons.lock_outline_rounded,
              suffix: IconButton(
                onPressed: isLoading ? null : onToggleObscure,
                tooltip: obscurePassword
                    ? 'Mostrar contraseña'
                    : 'Ocultar contraseña',
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.inkMuted,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const Key('login_to_forgot_button'),
              onPressed: isLoading ? null : onForgot,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                foregroundColor: AppColors.sageDark,
              ),
              child: Text(
                '¿Olvidaste tu contraseña?',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.sageDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PrimaryButton(
            key: const Key('login_submit_button'),
            label: 'Iniciar sesión',
            loading: isLoading,
            onPressed: isLoading ? null : onSubmit,
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.full),
      borderSide: BorderSide(color: color, width: width),
    );

    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Icon(icon, color: AppColors.inkMuted, size: 22),
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      hintStyle: GoogleFonts.inter(fontSize: 15, color: AppColors.inkMuted),
      border: border(_fieldBorder, 1),
      enabledBorder: border(_fieldBorder, 1),
      focusedBorder: border(AppColors.sage, 1.6),
      errorBorder: border(AppColors.error, 1),
      focusedErrorBorder: border(AppColors.error, 1.6),
      disabledBorder: border(_fieldBorder, 1),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

/// Botón principal con degradado violeta y flecha.
class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  const _PrimaryButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return Opacity(
      opacity: enabled ? 1 : 0.7,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.full),
          onTap: onPressed,
          child: Ink(
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.full),
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [AppColors.sageDeep, AppColors.sage, AppColors.sageMid],
              ),
              boxShadow: enabled ? AppShadows.glow(AppColors.sage) : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (loading)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                else ...[
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Positioned(
                    right: AppSpacing.xl,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.line, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            'O continúa con',
            style: GoogleFonts.inter(fontSize: 14, color: AppColors.inkSoft),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.line, height: 1)),
      ],
    );
  }
}

/// Botón blanco para entrar con un proveedor externo.
///
/// El logotipo sale de [asset]. Las guías de identidad de Google y de Meta
/// exigen usar sus archivos originales, así que no se dibuja aquí: mientras el
/// archivo no esté en `assets/brands/`, se muestra un icono neutro.
class _SocialButton extends StatelessWidget {
  final SocialProvider provider;
  final String asset;
  final IconData fallbackIcon;
  final VoidCallback? onPressed;

  const _SocialButton({
    super.key,
    required this.provider,
    required this.asset,
    required this.fallbackIcon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.full),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.full),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.full),
          onTap: onPressed,
          child: SizedBox(
            height: 56,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  asset,
                  width: 24,
                  height: 24,
                  errorBuilder: (_, _, _) =>
                      Icon(fallbackIcon, size: 24, color: AppColors.inkSoft),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    provider.label,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterRow extends StatelessWidget {
  final VoidCallback? onPressed;

  const _RegisterRow({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '¿No tienes una cuenta?',
          style: GoogleFonts.inter(fontSize: 15, color: AppColors.inkSoft),
        ),
        TextButton(
          key: const Key('login_to_register_button'),
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          ),
          child: Text(
            'Crear cuenta',
            style: GoogleFonts.inter(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppColors.sage,
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.blushContainer,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(
                fontSize: 14.5,
                height: 1.4,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
