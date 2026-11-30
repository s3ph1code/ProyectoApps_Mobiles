import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/post_media_item.dart';
import '../utils/community_format.dart';
import 'post_reaction_bar.dart';
import 'save_post_button.dart';
import 'share_post_button.dart';

/// Tarjeta de una publicación. En el feed muestra un extracto y abre el
/// detalle; en el detalle ([expanded]) muestra el texto completo.
class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback? onTap;
  final bool expanded;

  /// Cuántos comentarios mostrar en lugar del contador de la publicación. El
  /// detalle, que ya los tiene cargados, pasa los que se están viendo para
  /// que el número cambie al comentar.
  final int? commentCount;

  /// Muestra las reacciones con las que se puede acompañar la publicación.
  /// Necesita un `ReactionBloc` arriba en el árbol.
  final bool showReactions;

  /// Muestra el control de guardar. Necesita un `SavedPostsBloc` arriba en el
  /// árbol.
  final bool showSaveButton;

  /// Muestra el control de compartir. Necesita un `SharePostBloc` arriba en
  /// el árbol.
  final bool showShareButton;

  /// Menú «⋯» de la esquina (por ejemplo, bloquear a la autora). Opcional.
  final Widget? menu;

  const PostCard({
    super.key,
    required this.post,
    this.onTap,
    this.expanded = false,
    this.commentCount,
    this.showReactions = false,
    this.showSaveButton = false,
    this.showShareButton = false,
    this.menu,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final comments = commentCount ?? post.commentCount;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _AuthorAvatar(
              name: post.authorName,
              avatarUrl: post.authorAvatarUrl,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    authorLabel(post.authorName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                  Text(
                    formatPostDate(post.createdAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            if (menu != null) menu!,
          ],
        ),
        const SizedBox(height: 12),
        _Pill(label: post.type.label, strong: true),
        const SizedBox(height: 10),
        Text(
          post.body,
          maxLines: expanded ? null : 4,
          overflow: expanded ? null : TextOverflow.ellipsis,
          style: textTheme.bodyLarge?.copyWith(
            height: 1.5,
            color: AppColors.ink,
          ),
        ),
        if (post.media.isNotEmpty) ...[
          const SizedBox(height: 12),
          _PostMediaGallery(
            postId: post.id,
            media: post.media,
            expanded: expanded,
          ),
        ],
        if (post.categories.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final category in post.categories)
                _Pill(label: category.name),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            // Con las reacciones visibles el total lo lleva la barra, que es
            // la que sabe si la usuaria acaba de reaccionar.
            if (!showReactions) ...[
              _Counter(
                key: Key('post_reactions_${post.id}'),
                icon: Icons.favorite_rounded,
                iconColor: AppColors.blush,
                count: post.reactionCount,
                label: post.reactionCount == 1 ? 'reacción' : 'reacciones',
              ),
              const SizedBox(width: 16),
            ] else ...[
              PostReactionBar(post: post),
              const SizedBox(width: 8),
            ],
            _Counter(
              key: Key('post_comments_${post.id}'),
              icon: Icons.chat_bubble_outline_rounded,
              count: comments,
              label: comments == 1 ? 'comentario' : 'comentarios',
            ),
            const Spacer(),
            if (showShareButton) SharePostButton(post: post),
            if (showSaveButton) SavePostButton(post: post),
          ],
        ),
      ],
    );

    final decoration = BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xF5FFFFFF), Color(0xC9F5E6FF)],
      ),
      borderRadius: BorderRadius.circular(AppRadii.md),
      border: Border.all(color: const Color(0xEFFFFFFF)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x176A329B),
          blurRadius: 16,
          offset: Offset(0, 5),
        ),
      ],
    );

    if (onTap == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: decoration,
        child: content,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: decoration,
          child: content,
        ),
      ),
    );
  }
}

class _PostMediaGallery extends StatelessWidget {
  final String postId;
  final List<PostMediaItem> media;
  final bool expanded;

  const _PostMediaGallery({
    required this.postId,
    required this.media,
    required this.expanded,
  });

  @override
  Widget build(BuildContext context) {
    if (expanded) {
      return Column(
        key: Key('post_media_gallery_$postId'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < media.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: _PostMediaImage(
                  key: Key('post_media_item_${media[i].id}'),
                  url: media[i].url,
                ),
              ),
            ),
          ],
        ],
      );
    }

    if (media.length == 1) {
      return ClipRRect(
        key: Key('post_media_gallery_$postId'),
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: SizedBox(
          height: 180,
          width: double.infinity,
          child: _PostMediaImage(
            key: Key('post_media_item_${media.first.id}'),
            url: media.first.url,
          ),
        ),
      );
    }

    return SizedBox(
      key: Key('post_media_gallery_$postId'),
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: media.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = media[index];
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.sm),
            child: SizedBox(
              width: 148,
              height: 132,
              child: _PostMediaImage(
                key: Key('post_media_item_${item.id}'),
                url: item.url,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PostMediaImage extends StatelessWidget {
  final String url;

  const _PostMediaImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      // Se decodifica al tamaño de pantalla: menos memoria y carga más rápida.
      cacheWidth: 1080,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppColors.beige.withValues(alpha: 0.6),
          alignment: Alignment.center,
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (_, _, _) => Container(
        color: AppColors.beige.withValues(alpha: 0.7),
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_outlined,
          size: 28,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  final String? name;
  final String? avatarUrl;

  const _AuthorAvatar({this.name, this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    final label = authorLabel(name);
    final initial = name == null || name!.trim().isEmpty
        ? null
        : label.characters.first.toUpperCase();

    final fallback = CircleAvatar(
      radius: 18,
      backgroundColor: AppColors.sage.withValues(alpha: 0.14),
      child: initial == null
          ? const Icon(Icons.person_outline, size: 20, color: AppColors.sage)
          : Text(
              initial,
              style: const TextStyle(
                color: AppColors.sageDark,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
    final url = avatarUrl;
    if (url == null || url.isEmpty) return fallback;

    return ClipOval(
      child: Image.network(
        url,
        width: 36,
        height: 36,
        cacheWidth: 108,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : fallback,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool strong;

  const _Pill({required this.label, this.strong = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: strong
            ? AppColors.sage.withValues(alpha: 0.12)
            : AppColors.beige.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: strong ? AppColors.sageDark : AppColors.inkSoft,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final Color iconColor;

  const _Counter({
    super.key,
    required this.icon,
    required this.count,
    required this.label,
    this.iconColor = AppColors.inkSoft,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count $label',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}
