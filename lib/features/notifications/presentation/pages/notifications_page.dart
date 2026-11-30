import '../../../../core/widgets/doulapp_back.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../community/presentation/utils/community_format.dart';
import '../../../community/presentation/widgets/community_message_view.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_type.dart';
import '../bloc/notifications_bloc.dart';
import '../bloc/notifications_event.dart';
import '../bloc/notifications_state.dart';

/// Lista de avisos dentro de la aplicación (comentarios, respuestas y
/// reacciones en las publicaciones propias).
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  void _openNotification(BuildContext context, AppNotification item) {
    if (!item.isRead) {
      context.read<NotificationsBloc>().add(NotificationMarkedRead(item.id));
    }
    if (item.hasDestination) {
      context.push(AppRoutes.postDetailPath(item.postId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationsBloc, NotificationsState>(
      listenWhen: (previous, current) =>
          current.actionError != null &&
          previous.actionError != current.actionError,
      listener: (context, state) {
        final error = state.actionError;
        if (error == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), duration: const Duration(seconds: 4)),
        );
        context.read<NotificationsBloc>().add(
          const NotificationsActionErrorDismissed(),
        );
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: const DoulappBack(fallback: AppRoutes.home),
            title: const Text('Notificaciones'),
            actions: [
              if (state.hasUnread)
                TextButton(
                  key: const Key('notifications_mark_all_button'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: state.isMarkingAll
                      ? null
                      : () => context.read<NotificationsBloc>().add(
                          const NotificationsAllMarkedRead(),
                        ),
                  child: const Text('Marcar todas'),
                ),
              IconButton(
                key: const Key('notifications_preferences_button'),
                tooltip: 'Preferencias de notificaciones',
                icon: const Icon(Icons.tune_rounded),
                onPressed: () => context.push(AppRoutes.notifications),
              ),
            ],
          ),
          body: SafeArea(
            child: switch (state.status) {
              NotificationsStatus.initial ||
              NotificationsStatus.loading => const Center(
                key: Key('notifications_loading'),
                child: CircularProgressIndicator(),
              ),
              NotificationsStatus.failure => CommunityMessageView(
                icon: Icons.cloud_off_rounded,
                title: 'No pudimos cargar tus avisos',
                message: state.errorMessage ?? '',
                actionLabel: 'Reintentar',
                actionKey: const Key('notifications_retry_button'),
                onAction: () => context.read<NotificationsBloc>().add(
                  const NotificationsRequested(),
                ),
              ),
              NotificationsStatus.loaded => _NotificationsList(
                state: state,
                onTapItem: (item) => _openNotification(context, item),
              ),
            },
          ),
        );
      },
    );
  }
}

class _NotificationsList extends StatelessWidget {
  final NotificationsState state;
  final ValueChanged<AppNotification> onTapItem;

  const _NotificationsList({required this.state, required this.onTapItem});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<NotificationsBloc>();

    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(const NotificationsRefreshed());
        await bloc.stream.firstWhere((s) => !s.isReloading);
      },
      child: state.isEmpty
          ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: const CommunityMessageView(
                    key: Key('notifications_empty'),
                    icon: Icons.notifications_none_rounded,
                    title: 'Todavía no tienes avisos',
                    message:
                        'Cuando alguien comente, responda o reaccione a tus '
                        'publicaciones, lo verás aquí.',
                  ),
                ),
              ),
            )
          : ListView.separated(
              key: const Key('notifications_list'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = state.items[index];
                return _NotificationTile(
                  item: item,
                  onTap: () => onTapItem(item),
                );
              },
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification item;
  final VoidCallback onTap;

  const _NotificationTile({required this.item, required this.onTap});

  IconData get _icon => switch (item.type) {
    NotificationType.comment => Icons.chat_bubble_outline_rounded,
    NotificationType.reply => Icons.reply_rounded,
    NotificationType.reaction => Icons.favorite_rounded,
    NotificationType.reminder => Icons.spa_outlined,
    NotificationType.system => Icons.notifications_none_rounded,
  };

  Color get _iconColor => switch (item.type) {
    NotificationType.reaction => AppColors.blush,
    _ => AppColors.sageDark,
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final unread = !item.isRead;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('notification_item_${item.id}'),
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: unread
                ? AppColors.sage.withValues(alpha: 0.10)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(
              color: unread
                  ? AppColors.sage.withValues(alpha: 0.45)
                  : AppColors.lineSoft,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: unread
                      ? AppColors.sage.withValues(alpha: 0.18)
                      : AppColors.beige.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                child: Icon(_icon, size: 19, color: _iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: unread
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (unread) ...[
                          const SizedBox(width: 8),
                          Container(
                            key: Key('notification_unread_dot_${item.id}'),
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 5),
                            decoration: const BoxDecoration(
                              color: AppColors.sage,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatPostDate(item.createdAt),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
