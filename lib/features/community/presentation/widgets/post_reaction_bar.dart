import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/reaction_type.dart';
import '../bloc/reaction_bloc.dart';
import '../bloc/reaction_event.dart';
import '../bloc/reaction_state.dart';

/// Las tres formas de acompañar una publicación sin escribir, con el total.
///
/// Va en `Wrap` para que quepa en pantallas angostas en lugar de desbordarse.
class PostReactionBar extends StatelessWidget {
  final Post post;

  const PostReactionBar({super.key, required this.post});

  static const _icons = {
    ReactionType.support: Icons.volunteer_activism_outlined,
    ReactionType.thanks: Icons.favorite_border_rounded,
    ReactionType.same: Icons.group_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReactionBloc, ReactionState>(
      buildWhen: (previous, current) =>
          previous.reactionFor(post.id) != current.reactionFor(post.id),
      builder: (context, state) {
        final current =
            state.reactionFor(post.id) ??
            PostReaction(mine: post.myReaction, count: post.reactionCount);

        return Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Total(key: Key('post_reactions_${post.id}'), count: current.count),
            for (final type in ReactionType.values)
              _ReactionChip(
                key: Key('post_reaction_${type.code}_${post.id}'),
                type: type,
                icon: _icons[type]!,
                selected: current.mine == type,
                onTap: () => context.read<ReactionBloc>().add(
                  ReactionToggled(post: post, type: type),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Total extends StatelessWidget {
  final int count;

  const _Total({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count ${count == 1 ? 'reacción' : 'reacciones'}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(right: 2),
        child: Text(
          '$count',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft),
        ),
      ),
    );
  }
}

class _ReactionChip extends StatelessWidget {
  final ReactionType type;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ReactionChip({
    super.key,
    required this.type,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.sageDark : AppColors.inkSoft;

    return Semantics(
      button: true,
      selected: selected,
      label: type.label,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? AppColors.sage.withValues(alpha: 0.18)
            : AppColors.beige.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadii.full),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.full),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: color),
                const SizedBox(width: 5),
                Text(
                  type.label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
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
