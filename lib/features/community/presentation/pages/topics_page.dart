import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/doulapp_back.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../domain/entities/community_category.dart';
import '../bloc/topics_bloc.dart';
import '../bloc/topics_event.dart';
import '../bloc/topics_state.dart';
import '../widgets/community_message_view.dart';

/// «Mis temas»: elegir qué temas de la comunidad seguir.
class TopicsPage extends StatelessWidget {
  const TopicsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const DoulappBack(fallback: AppRoutes.community),
        title: const Text('Mis temas'),
      ),
      body: SafeArea(
        child: BlocConsumer<TopicsBloc, TopicsState>(
          listenWhen: (previous, current) =>
              current is TopicsLoaded && current.noticeMessage != null,
          listener: (context, state) {
            if (state is! TopicsLoaded) return;
            final notice = state.noticeMessage;
            if (notice == null) return;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(notice),
                duration: const Duration(seconds: 3),
              ),
            );
            context.read<TopicsBloc>().add(const TopicsNoticeDismissed());
          },
          builder: (context, state) => switch (state) {
            TopicsLoading() => const Center(
              key: Key('topics_loading'),
              child: CircularProgressIndicator(),
            ),
            TopicsFailure(:final message) => CommunityMessageView(
              icon: Icons.cloud_off_rounded,
              title: 'No pudimos cargar los temas',
              message: message,
              actionLabel: 'Reintentar',
              actionKey: const Key('topics_retry'),
              onAction: () =>
                  context.read<TopicsBloc>().add(const TopicsRequested()),
            ),
            TopicsLoaded() => _TopicsList(state: state),
          },
        ),
      ),
    );
  }
}

class _TopicsList extends StatelessWidget {
  final TopicsLoaded state;

  const _TopicsList({required this.state});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final followed = state.followedIds.length;

    return ListView(
      key: const Key('topics_list'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(
          'Sigue los temas que te interesan y filtra la comunidad por ellos '
          'cuando quieras.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
        ),
        const SizedBox(height: 16),
        Text(
          followed == 0
              ? 'Aún no sigues ningún tema'
              : 'Sigues $followed ${followed == 1 ? 'tema' : 'temas'}',
          key: const Key('topics_summary'),
          style: textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        for (final category in state.categories) ...[
          _TopicTile(
            category: category,
            followed: state.isFollowed(category.id),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _TopicTile extends StatelessWidget {
  final CommunityCategory category;
  final bool followed;

  const _TopicTile({required this.category, required this.followed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        key: Key('topic_${category.id}'),
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: () =>
            context.read<TopicsBloc>().add(TopicFollowToggled(category.id)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(
              color: followed ? AppColors.sage : AppColors.lineSoft,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  category.name,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                followed
                    ? Icons.check_circle_rounded
                    : Icons.add_circle_outline_rounded,
                size: 22,
                color: followed ? AppColors.sageDark : AppColors.inkSoft,
                semanticLabel: followed ? 'Siguiendo' : 'Seguir',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
