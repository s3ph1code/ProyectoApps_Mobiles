import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/doulapp_back.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/post_comment.dart';
import '../bloc/comments_bloc.dart';
import '../bloc/comments_event.dart';
import '../bloc/comments_state.dart';
import '../bloc/post_detail_bloc.dart';
import '../bloc/post_detail_event.dart';
import '../bloc/post_detail_state.dart';
import '../widgets/comment_composer.dart';
import '../widgets/comment_tile.dart';
import '../widgets/community_message_view.dart';
import '../widgets/post_card.dart';
import '../widgets/reaction_notice_listener.dart';
import '../widgets/share_notice_listener.dart';

/// Una publicación completa, sus comentarios y el cuadro para participar.
class PostDetailPage extends StatelessWidget {
  final String postId;

  /// Arma el menú «⋯» de la publicación; `null` no lo muestra.
  final Widget? Function(BuildContext context, Post post)? postMenuBuilder;

  /// Arma el menú «⋯» de cada comentario; `null` no lo muestra.
  final Widget? Function(BuildContext context, PostComment comment)?
  commentMenuBuilder;

  const PostDetailPage({
    super.key,
    required this.postId,
    this.postMenuBuilder,
    this.commentMenuBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const DoulappBack(fallback: AppRoutes.community),
        title: const Text('Publicación'),
      ),
      // El cuadro de comentar sube con el teclado.
      body: SafeArea(
        child: ShareNoticeListener(
          child: ReactionNoticeListener(
            child: BlocBuilder<PostDetailBloc, PostDetailState>(
              builder: (context, state) => switch (state) {
                PostDetailLoading() => const Center(
                  key: Key('post_detail_loading'),
                  child: CircularProgressIndicator(),
                ),
                PostDetailFailure(:final message) => CommunityMessageView(
                  icon: Icons.cloud_off_rounded,
                  title: 'No pudimos abrir la publicación',
                  message: message,
                  actionLabel: 'Reintentar',
                  actionKey: const Key('post_detail_retry'),
                  onAction: () => context.read<PostDetailBloc>().add(
                    PostDetailRequested(postId),
                  ),
                ),
                PostDetailLoaded(:final post) => _PostWithComments(
                  postId: postId,
                  post: post,
                  menu: postMenuBuilder?.call(context, post),
                  commentMenuBuilder: commentMenuBuilder,
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PostWithComments extends StatelessWidget {
  final String postId;
  final Post post;
  final Widget? menu;
  final Widget? Function(BuildContext context, PostComment comment)?
  commentMenuBuilder;

  const _PostWithComments({
    required this.postId,
    required this.post,
    this.menu,
    this.commentMenuBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CommentsBloc, CommentsState>(
      listenWhen: (previous, current) =>
          current is CommentsLoaded && current.sendError != null,
      listener: (context, state) {
        if (state is! CommentsLoaded) return;
        final error = state.sendError;
        if (error == null) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), duration: const Duration(seconds: 4)),
        );
        context.read<CommentsBloc>().add(const CommentSendErrorDismissed());
      },
      builder: (context, state) {
        final loaded = state is CommentsLoaded ? state : null;

        return Column(
          children: [
            Expanded(
              child: ListView(
                key: const Key('post_detail_list'),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  PostCard(
                    post: post,
                    expanded: true,
                    showReactions: true,
                    showSaveButton: true,
                    showShareButton: true,
                    commentCount: loaded?.comments.length,
                    menu: menu,
                  ),
                  const SizedBox(height: 24),
                  _CommentsSection(
                    postId: postId,
                    state: state,
                    commentMenuBuilder: commentMenuBuilder,
                  ),
                ],
              ),
            ),
            if (loaded != null) const CommentComposer(),
          ],
        );
      },
    );
  }
}

class _CommentsSection extends StatelessWidget {
  final String postId;
  final CommentsState state;
  final Widget? Function(BuildContext context, PostComment comment)?
  commentMenuBuilder;

  const _CommentsSection({
    required this.postId,
    required this.state,
    this.commentMenuBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return switch (state) {
      CommentsLoading() => const Padding(
        key: Key('comments_loading'),
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      ),
      CommentsFailure(:final message) => CommunityMessageView(
        key: const Key('comments_error'),
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No pudimos cargar los comentarios',
        message: message,
        actionLabel: 'Reintentar',
        actionKey: const Key('comments_retry'),
        onAction: () =>
            context.read<CommentsBloc>().add(CommentsRequested(postId)),
      ),
      CommentsLoaded(:final comments) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            comments.isEmpty
                ? 'Comentarios'
                : 'Comentarios (${comments.length})',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (comments.isEmpty)
            Text(
              'Aún no hay comentarios. Puedes ser la primera en acompañar.',
              key: const Key('post_detail_no_comments'),
              style: textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
            )
          else
            for (final comment in comments) ...[
              CommentTile(
                comment: comment,
                menu: commentMenuBuilder?.call(context, comment),
                // Una sola anidación: solo los comentarios originales se
                // pueden responder.
                onReply: comment.isReply
                    ? null
                    : () => context.read<CommentsBloc>().add(
                        CommentReplyStarted(comment),
                      ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    };
  }
}
