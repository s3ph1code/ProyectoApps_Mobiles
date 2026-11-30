import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/post_comment.dart';
import '../utils/community_format.dart';

/// Un comentario. Las respuestas van sangradas bajo su comentario original y
/// no ofrecen «Responder»: la conversación tiene un solo nivel.
class CommentTile extends StatelessWidget {
  final PostComment comment;
  final VoidCallback? onReply;

  /// Menú «⋯» de la esquina para comentarios ajenos (reportar / bloquear).
  final Widget? menu;

  const CommentTile({
    super.key,
    required this.comment,
    this.onReply,
    this.menu,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isReply = comment.isReply;

    return Padding(
      key: Key('comment_${comment.id}'),
      padding: EdgeInsets.only(left: isReply ? 28 : 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isReply
              ? AppColors.beige.withValues(alpha: 0.45)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.lineSoft),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isReply) ...[
                  const Icon(
                    Icons.subdirectory_arrow_right_rounded,
                    size: 16,
                    color: AppColors.inkSoft,
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    authorLabel(comment.authorName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatPostDate(comment.createdAt),
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.inkSoft,
                  ),
                ),
                if (menu != null) menu!,
              ],
            ),
            const SizedBox(height: 6),
            Text(comment.body, style: textTheme.bodyMedium),
            if (onReply != null) ...[
              const SizedBox(height: 2),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: Key('comment_reply_${comment.id}'),
                  onPressed: onReply,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 36),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.reply_rounded, size: 18),
                  label: const Text('Responder'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
