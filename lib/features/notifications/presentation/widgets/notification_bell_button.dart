import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../bloc/notifications_bloc.dart';
import '../bloc/notifications_state.dart';

enum _BellVariant { circular, appBar }

/// Icono de notificaciones con el contador de avisos no leídos.
///
/// Si hay un [NotificationsBloc] arriba en el árbol toma el contador de su
/// estado automáticamente; también acepta [unreadCount] explícito para pruebas.
class NotificationBellButton extends StatelessWidget {
  final VoidCallback onTap;
  final int? unreadCount;
  final _BellVariant _variant;

  const NotificationBellButton.circular({
    super.key,
    required this.onTap,
    this.unreadCount,
  }) : _variant = _BellVariant.circular;

  const NotificationBellButton.appBar({
    super.key,
    required this.onTap,
    this.unreadCount,
  }) : _variant = _BellVariant.appBar;

  @override
  Widget build(BuildContext context) {
    final bloc = _maybeBloc(context);
    if (unreadCount != null || bloc == null) {
      return _buildButton(unreadCount ?? 0);
    }

    return BlocBuilder<NotificationsBloc, NotificationsState>(
      bloc: bloc,
      buildWhen: (previous, current) =>
          previous.unreadCount != current.unreadCount,
      builder: (context, state) => _buildButton(state.unreadCount),
    );
  }

  NotificationsBloc? _maybeBloc(BuildContext context) {
    try {
      return context.read<NotificationsBloc>();
    } catch (_) {
      return null;
    }
  }

  Widget _buildButton(int count) {
    final hasUnread = count > 0;
    final badgeLabel = count > 99 ? '99+' : '$count';
    final icon = Icon(
      hasUnread
          ? Icons.notifications_rounded
          : Icons.notifications_none_rounded,
      size: _variant == _BellVariant.circular ? 20 : 24,
      color: AppColors.ink,
    );

    final badgedIcon = Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        if (hasUnread)
          Positioned(
            right: -6,
            top: -5,
            child: Container(
              key: const Key('notifications_unread_badge'),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                badgeLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
      ],
    );

    final semanticLabel = hasUnread
        ? 'Notificaciones, $count sin leer'
        : 'Notificaciones';

    if (_variant == _BellVariant.circular) {
      return Semantics(
        button: true,
        label: semanticLabel,
        child: Material(
          color: const Color(0xCCFFFFFF),
          shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(child: badgedIcon),
            ),
          ),
        ),
      );
    }

    return IconButton(
      tooltip: semanticLabel,
      onPressed: onTap,
      icon: badgedIcon,
    );
  }
}
