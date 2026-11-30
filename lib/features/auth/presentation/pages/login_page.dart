import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radii.dart';
import '../../domain/entities/social_provider.dart';
import '../bloc/login_bloc.dart';
import '../bloc/login_event.dart';
import '../bloc/login_state.dart';
import '../widgets/social_auth_buttons.dart';

/// Paleta del acceso: tonos pastel con acentos violeta, definidos aquí para no
/// alterar el tema del resto de la aplicación.
class _Pal {
  _Pal._();
  static const bgTop = Color(0xFFF2E9F9);
  static const bgMid = Color(0xFFFBEAF4);
  static const bgBottom = Color(0xFFF3E9FB);
  static const primary = Color(0xFF8B5CF6);
  static const primaryDark = Color(0xFF6D4EDC);
  static const lilac = Color(0xFFC084FC);
  static const ink = Color(0xFF3B235A);
  static const inkSoft = Color(0xFF7A6A8F);
  static const border = Color(0xFFDCCBF3);
}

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
    final media = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: _Pal.bgTop,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_Pal.bgTop, _Pal.bgMid, _Pal.bgBottom],
            stops: [0, 0.5, 1],
          ),
        ),
        child: SafeArea(
          child: BlocConsumer<LoginBloc, LoginState>(
            listener: (context, state) {
              if (state is LoginSuccess) context.go(AppRoutes.postAuth);
            },
            builder: (context, state) {
              final isLoading = state is LoginLoading;
              final error = state is LoginFailure ? state.message : null;

              // En pantallas bajas o con el teclado abierto, la ilustración
              // cede espacio al formulario en lugar de empujarlo fuera.
              final alto = media.size.height;
              final tecladoAbierto = media.viewInsets.bottom > 0;
              final heroAncho = media.size.width.clamp(0.0, 430.0);
              var heroAlto = heroAncho * 500 / 760;
              if (tecladoAbierto) {
                heroAlto *= 0.45;
              } else if (alto < 700) {
                heroAlto *= 0.78;
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 28),
                child: Column(
                  children: [
                    _Hero(width: heroAncho, height: heroAlto),
                    const SizedBox(height: 10),
                    const _Titulo(),
                    const SizedBox(height: 26),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        children: [
                          if (error != null) ...[
                            _AvisoError(message: error),
                            const SizedBox(height: 16),
                          ],
                          _Formulario(
                            emailController: _emailController,
                            passwordController: _passwordController,
                            obscurePassword: _obscurePassword,
                            isLoading: isLoading,
                            onToggleObscure: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            onSubmit: _submit,
                            onForgot: () => context.go(AppRoutes.forgotPassword),
                            onGoogle: () => _continueWith(SocialProvider.google),
                          ),
                          const SizedBox(height: 22),
                          _PieCrearCuenta(
                            onPressed: isLoading
                                ? null
                                // push: «Atrás» vuelve al login en vez de
                                // cerrar la app.
                                : () => context.push(AppRoutes.register),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Ilustración de maternidad que abre la pantalla, con el emblema de Doulapp
/// integrado en la propia imagen.
class _Hero extends StatelessWidget {
  final double width;
  final double height;

  const _Hero({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        'assets/images/login_hero.png',
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        children: [
          Text(
            'Bienvenida a Doulapp',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 31,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.8,
              color: _Pal.ink,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Un espacio para cuidarte, escucharte y pedir apoyo cuando lo '
            'necesites.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 15.5,
              height: 1.5,
              color: _Pal.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta con todo el acceso: correo, contraseña, entrar y Google.
class _Formulario extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isLoading;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;
  final VoidCallback onForgot;
  final VoidCallback onGoogle;

  const _Formulario({
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isLoading,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.onForgot,
    required this.onGoogle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: _Pal.primaryDark.withValues(alpha: 0.09),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Etiqueta('Correo electrónico'),
          const SizedBox(height: 10),
          TextField(
            key: const Key('login_email_field'),
            controller: emailController,
            enabled: !isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            style: GoogleFonts.inter(fontSize: 15.5, color: _Pal.ink),
            decoration: _decoracion(
              hint: 'tucorreo@ejemplo.com',
              icon: Icons.mail_outline_rounded,
            ),
          ),
          const SizedBox(height: 18),
          const _Etiqueta('Contraseña'),
          const SizedBox(height: 10),
          TextField(
            key: const Key('login_password_field'),
            controller: passwordController,
            enabled: !isLoading,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => isLoading ? null : onSubmit(),
            style: GoogleFonts.inter(fontSize: 15.5, color: _Pal.ink),
            decoration: _decoracion(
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
                  color: _Pal.inkSoft,
                  size: 22,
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
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                foregroundColor: _Pal.primaryDark,
              ),
              child: Text(
                '¿Olvidaste tu contraseña?',
                style: GoogleFonts.inter(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: _Pal.primaryDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          _BotonPrincipal(
            key: const Key('login_submit_button'),
            label: 'Iniciar sesión',
            loading: isLoading,
            onPressed: isLoading ? null : onSubmit,
          ),
          const SizedBox(height: 22),
          const OrDivider(),
          const SizedBox(height: 18),
          SocialAuthButtons(
            keyPrefix: 'login',
            onSelected: isLoading ? null : (_) => onGoogle(),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoracion({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    OutlineInputBorder borde(Color color, double ancho) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.full),
      borderSide: BorderSide(color: color, width: ancho),
    );

    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.9),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 10, right: 6),
        child: Icon(icon, color: _Pal.primary, size: 22),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 48),
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      hintStyle: GoogleFonts.inter(
        fontSize: 15.5,
        color: _Pal.inkSoft.withValues(alpha: 0.75),
      ),
      border: borde(_Pal.border, 1),
      enabledBorder: borde(_Pal.border, 1),
      focusedBorder: borde(_Pal.primary, 1.6),
      errorBorder: borde(const Color(0xFFD1557F), 1),
      focusedErrorBorder: borde(const Color(0xFFD1557F), 1.6),
      disabledBorder: borde(_Pal.border, 1),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final String texto;

  const _Etiqueta(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Text(
        texto,
        style: GoogleFonts.inter(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: _Pal.ink,
        ),
      ),
    );
  }
}

/// Botón de entrar: píldora con degradado violeta y flecha.
class _BotonPrincipal extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  const _BotonPrincipal({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final activo = onPressed != null;

    return Opacity(
      opacity: activo ? 1 : 0.65,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.full),
          boxShadow: activo
              ? [
                  BoxShadow(
                    color: _Pal.primaryDark.withValues(alpha: 0.34),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ]
              : null,
        ),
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
                  colors: [_Pal.lilac, _Pal.primary, _Pal.primaryDark],
                  stops: [0, 0.45, 1],
                ),
              ),
              child: Center(
                child: loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: GoogleFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 21,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PieCrearCuenta extends StatelessWidget {
  final VoidCallback? onPressed;

  const _PieCrearCuenta({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '¿No tienes una cuenta?',
          style: GoogleFonts.inter(fontSize: 15, color: _Pal.inkSoft),
        ),
        TextButton(
          key: const Key('login_to_register_button'),
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(
            'Crear cuenta',
            style: GoogleFonts.inter(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: _Pal.primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _AvisoError extends StatelessWidget {
  final String message;

  const _AvisoError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8F0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD1557F).withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFC14B74),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(
                fontSize: 14.5,
                height: 1.4,
                color: const Color(0xFFA33D61),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
