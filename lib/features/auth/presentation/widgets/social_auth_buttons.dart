import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/social_provider.dart';

/// Separador «O continúa con» entre el acceso por correo y los proveedores.
class OrDivider extends StatelessWidget {
  final String label;

  const OrDivider({super.key, this.label = 'O continúa con'});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.line, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            label,
            style: GoogleFonts.inter(fontSize: 14, color: AppColors.inkSoft),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.line, height: 1)),
      ],
    );
  }
}

/// Fila con los botones de los proveedores externos. La usan el acceso y el
/// registro: en OAuth, entrar y crear la cuenta son la misma operación.
class SocialAuthButtons extends StatelessWidget {
  /// Qué hacer al elegir un proveedor; `null` deshabilita los botones.
  final void Function(SocialProvider provider)? onSelected;

  /// Prefijo de las claves de prueba: `login` o `register`.
  final String keyPrefix;

  const SocialAuthButtons({
    super.key,
    required this.onSelected,
    required this.keyPrefix,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SocialAuthButton(
            key: Key('${keyPrefix}_google_button'),
            provider: SocialProvider.google,
            asset: 'assets/brands/google.png',
            fallbackIcon: Icons.g_mobiledata_rounded,
            onPressed: onSelected == null
                ? null
                : () => onSelected!(SocialProvider.google),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: SocialAuthButton(
            key: Key('${keyPrefix}_facebook_button'),
            provider: SocialProvider.facebook,
            asset: 'assets/brands/facebook.png',
            fallbackIcon: Icons.facebook_rounded,
            onPressed: onSelected == null
                ? null
                : () => onSelected!(SocialProvider.facebook),
          ),
        ),
      ],
    );
  }
}

/// Botón blanco para entrar con un proveedor externo.
///
/// El logotipo sale de [asset]. Las guías de identidad de Google y de Meta
/// exigen usar sus archivos originales, así que no se dibuja aquí: mientras el
/// archivo no esté en `assets/brands/`, se muestra un icono neutro.
class SocialAuthButton extends StatelessWidget {
  final SocialProvider provider;
  final String asset;
  final IconData fallbackIcon;
  final VoidCallback? onPressed;

  const SocialAuthButton({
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
