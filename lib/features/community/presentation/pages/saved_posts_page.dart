import '../../../../core/widgets/doulapp_back.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../bloc/saved_posts_bloc.dart';
import '../bloc/saved_posts_event.dart';
import '../bloc/saved_posts_state.dart';
import '../widgets/community_message_view.dart';
import '../widgets/post_card.dart';

/// «Guardadas»: las publicaciones que la usuaria quiere volver a leer.
class SavedPostsPage extends StatelessWidget {
  const SavedPostsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const DoulappBack(fallback: AppRoutes.community),
        title: const Text('Guardadas'),
      ),
      body: SafeArea(
        child: BlocConsumer<SavedPostsBloc, SavedPostsState>(
          listenWhen: (previous, current) =>
              current is SavedPostsLoaded && current.noticeMessage != null,
          listener: (context, state) {
            if (state is! SavedPostsLoaded) return;
            final notice = state.noticeMessage;
            if (notice == null) return;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(notice),
                duration: const Duration(seconds: 3),
              ),
            );
            context.read<SavedPostsBloc>().add(
              const SavedPostsNoticeDismissed(),
            );
          },
          builder: (context, state) => switch (state) {
            SavedPostsLoading() => const Center(
              key: Key('saved_posts_loading'),
              child: CircularProgressIndicator(),
            ),
            SavedPostsFailure(:final message) => CommunityMessageView(
              icon: Icons.cloud_off_rounded,
              title: 'No pudimos abrir tus guardadas',
              message: message,
              actionLabel: 'Reintentar',
              actionKey: const Key('saved_posts_retry'),
              onAction: () => context.read<SavedPostsBloc>().add(
                const SavedPostsRequested(),
              ),
            ),
            SavedPostsLoaded(:final posts) =>
              posts.isEmpty
                  ? const _EmptySaved()
                  : ListView.separated(
                      key: const Key('saved_posts_list'),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                      itemCount: posts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return PostCard(
                          key: Key('saved_post_${post.id}'),
                          post: post,
                          showSaveButton: true,
                          onTap: () =>
                              context.push(AppRoutes.postDetailPath(post.id)),
                        );
                      },
                    ),
          },
        ),
      ),
    );
  }
}

class _EmptySaved extends StatelessWidget {
  const _EmptySaved();

  @override
  Widget build(BuildContext context) {
    return CommunityMessageView(
      key: const Key('saved_posts_empty'),
      icon: Icons.bookmark_border_rounded,
      title: 'Aún no has guardado publicaciones',
      message:
          'Cuando algo te sirva, guárdalo y lo encuentras aquí cuando lo '
          'necesites.',
      actionLabel: 'Ir a la comunidad',
      actionKey: const Key('saved_posts_go_community'),
      onAction: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.community);
        }
      },
    );
  }
}
