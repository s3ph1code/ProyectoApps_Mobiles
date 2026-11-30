import '../../../../core/widgets/doulapp_glass.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../domain/entities/social_provider.dart';
import '../bloc/register_bloc.dart';
import '../bloc/register_event.dart';
import '../bloc/register_state.dart';
import '../widgets/social_auth_buttons.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;
  String? _localError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();

    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password != confirmPassword) {
      setState(() {
        _localError =
            'Las contraseñas no coinciden. Revisa que ambas sean iguales.';
      });
      return;
    }

    if (!_acceptedTerms) {
      setState(() {
        _localError = 'Para crear tu cuenta, acepta los términos y la política de privacidad.';
      });
      return;
    }

    setState(() => _localError = null);

    context.read<RegisterBloc>().add(
      RegisterSubmitted(
        displayName: _nameController.text,
        email: _emailController.text,
        password: password,
      ),
    );
  }

  void _continueWith(SocialProvider provider) {
    FocusScope.of(context).unfocus();
    context.read<RegisterBloc>().add(RegisterProviderPressed(provider));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<RegisterBloc, RegisterState>(
          listener: (context, state) {
            if (state is RegisterSuccess) {
              context.go(AppRoutes.onboarding);
            }
          },
          builder: (context, state) {
            final isLoading = state is RegisterLoading;
            final blocError = state is RegisterFailure ? state.message : null;
            final errorMessage = _localError ?? blocError;

            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 56,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Crear tu cuenta',
                            style: textTheme.displaySmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Solo lo esencial. Puedes completar el resto después.',
                            style: textTheme.bodyMedium,
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          if (errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xF5FFFFFF),
                                    Color(0xC9F5E6FF),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.md,
                                ),
                                border: Border.all(color: AppColors.error),
                              ),
                              child: Text(
                                errorMessage,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          Text('Nombre', style: textTheme.titleMedium),
                          const SizedBox(height: 8),
                          TextField(
                            key: const Key('register_name_field'),
                            controller: _nameController,
                            enabled: !isLoading,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              hintText: 'Tu nombre o un apodo',
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Correo electrónico',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            key: const Key('register_email_field'),
                            controller: _emailController,
                            enabled: !isLoading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              hintText: 'tucorreo@ejemplo.com',
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text('Contraseña', style: textTheme.titleMedium),
                          const SizedBox(height: 8),
                          TextField(
                            key: const Key('register_password_field'),
                            controller: _passwordController,
                            enabled: !isLoading,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: 'Mínimo 8 caracteres',
                              suffixIcon: IconButton(
                                onPressed: isLoading
                                    ? null
                                    : () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.inkSoft,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Confirmar contraseña',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            key: const Key('register_confirm_password_field'),
                            controller: _confirmPasswordController,
                            enabled: !isLoading,
                            obscureText: _obscureConfirmPassword,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              hintText: 'Repite tu contraseña',
                              suffixIcon: IconButton(
                                onPressed: isLoading
                                    ? null
                                    : () => setState(
                                        () => _obscureConfirmPassword =
                                            !_obscureConfirmPassword,
                                      ),
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.inkSoft,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          InkWell(
                            key: const Key('register_terms_toggle'),
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                            onTap: isLoading
                                ? null
                                : () => setState(
                                    () => _acceptedTerms = !_acceptedTerms,
                                  ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Checkbox(
                                    key: const Key('register_terms_checkbox'),
                                    value: _acceptedTerms,
                                    activeColor: AppColors.sage,
                                    onChanged: isLoading
                                        ? null
                                        : (value) => setState(
                                            () =>
                                                _acceptedTerms = value ?? false,
                                          ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Text(
                                        'Acepto los términos y condiciones y la política de privacidad.',
                                        style: textTheme.bodySmall,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            key: const Key('register_submit_button'),
                            style: doulappPrimaryButtonStyle(),
                            onPressed: isLoading ? null : _submit,
                            child: isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Crear mi cuenta'),
                          ),
                          const SizedBox(height: 24),
                          const OrDivider(label: 'O regístrate con'),
                          const SizedBox(height: 16),
                          SocialAuthButtons(
                            keyPrefix: 'register',
                            onSelected: isLoading ? null : _continueWith,
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            key: const Key('register_to_login_button'),
                            onPressed: isLoading
                                ? null
                                : () => context.go(AppRoutes.login),
                            child: const Text(
                              '¿Ya tienes una cuenta? Iniciar sesión',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
