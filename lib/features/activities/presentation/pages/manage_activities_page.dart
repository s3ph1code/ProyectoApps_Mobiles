import '../../../../core/widgets/doulapp_back.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/activity.dart';
import '../bloc/manage_activities_bloc.dart';
import '../bloc/manage_activities_event.dart';
import '../bloc/manage_activities_state.dart';

/// Perfil → Gestionar microdescansos (moderación y administración).
///
/// Lista publicadas y borradores; tocar una abre el formulario y el botón de
/// la tarjeta la publica o la despublica.
class ManageActivitiesPage extends StatelessWidget {
  const ManageActivitiesPage({super.key});

  Future<void> _openEditor(BuildContext context, [Activity? activity]) async {
    final bloc = context.read<ManageActivitiesBloc>();
    final saved = await context.push<Activity>(
      AppRoutes.activityEditor,
      extra: activity,
    );
    if (saved != null && !bloc.isClosed) {
      bloc.add(ManageActivitiesActivitySaved(saved));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ManageActivitiesBloc, ManageActivitiesState>(
      listenWhen: (previous, current) =>
          previous.noticeId != current.noticeId && current.notice != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(state.notice!),
              backgroundColor: state.noticeIsError ? AppColors.error : null,
            ),
          );
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: const DoulappBack(fallback: AppRoutes.profile),
            title: const Text('Gestionar microdescansos'),
          ),
          floatingActionButton: state.status == ManageActivitiesStatus.ready
              ? FloatingActionButton.extended(
                  key: const Key('manage_activities_new'),
                  onPressed: () => _openEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nueva actividad'),
                )
              : null,
          body: SafeArea(
            child: _Body(state: state, onEdit: _openEditor),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  final ManageActivitiesState state;
  final Future<void> Function(BuildContext, [Activity?]) onEdit;

  const _Body({required this.state, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      ManageActivitiesStatus.loading => const LoadingView(
        key: Key('manage_activities_loading'),
      ),
      ManageActivitiesStatus.forbidden => const EmptyStateView(
        icon: Icons.lock_outline_rounded,
        title: 'Esta sección es para el equipo',
        message:
            'Solo moderación y administración pueden gestionar microdescansos.',
      ),
      ManageActivitiesStatus.failure => ErrorStateView(
        title: 'No pudimos cargar las actividades',
        message: state.errorMessage,
        onRetry: () => context.read<ManageActivitiesBloc>().add(
          const ManageActivitiesRefreshed(),
        ),
      ),
      ManageActivitiesStatus.ready when state.activities.isEmpty =>
        const EmptyStateView(
          icon: Icons.spa_outlined,
          title: 'Aún no hay microdescansos',
          message: 'Crea el primero con «Nueva actividad».',
        ),
      ManageActivitiesStatus.ready => RefreshIndicator(
        onRefresh: () async => context.read<ManageActivitiesBloc>().add(
          const ManageActivitiesRefreshed(),
        ),
        child: ListView.separated(
          key: const Key('manage_activities_list'),
          // Espacio abajo para que el botón flotante no tape la última.
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          itemCount: state.activities.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final activity = state.activities[index];
            return _ActivityTile(
              activity: activity,
              categoryName: state.categoryName(activity.categoryId),
              busy: state.busyIds.contains(activity.id),
              onEdit: () => onEdit(context, activity),
            );
          },
        ),
      ),
    };
  }
}

class _ActivityTile extends StatelessWidget {
  final Activity activity;
  final String categoryName;
  final bool busy;
  final VoidCallback onEdit;

  const _ActivityTile({
    required this.activity,
    required this.categoryName,
    required this.busy,
    required this.onEdit,
  });

  /// El tema da a los TextButton el ancho completo; aquí van lado a lado.
  static final _compact = TextButton.styleFrom(
    minimumSize: const Size(0, 44),
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final details = [
      if (categoryName.isNotEmpty) categoryName,
      activity.modality.label,
      '${activity.durationMinutes} min',
    ].join(' · ');

    return Material(
      key: Key('manage_activity_${activity.id}'),
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      activity.title,
                      style: textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(isPublished: activity.isPublished),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                details,
                style: textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    key: Key('manage_activity_edit_${activity.id}'),
                    style: _compact,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar'),
                  ),
                  TextButton.icon(
                    key: Key('manage_activity_toggle_${activity.id}'),
                    style: _compact,
                    onPressed: busy
                        ? null
                        : () => context.read<ManageActivitiesBloc>().add(
                            ManageActivitiesPublishToggled(activity),
                          ),
                    icon: busy
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            activity.isPublished
                                ? Icons.visibility_off_outlined
                                : Icons.publish_rounded,
                            size: 18,
                          ),
                    label: Text(
                      activity.isPublished ? 'Despublicar' : 'Publicar',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool isPublished;

  const _StatusChip({required this.isPublished});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPublished ? AppColors.primaryContainer : AppColors.beige,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Text(
        isPublished ? 'Publicada' : 'Borrador',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: isPublished ? AppColors.sageDark : AppColors.inkSoft,
        ),
      ),
    );
  }
}
