import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/post.dart';
import '../../domain/entities/reaction_type.dart';
import '../bloc/reaction_bloc.dart';
import '../bloc/reaction_event.dart';
import '../bloc/reaction_state.dart';

/// Un solo «Me gusta» en forma de corazón.
///
/// Se guarda con el código `thanks`. El corazón aparece lleno si la usuaria
/// ya reaccionó con cualquier tipo (incluidas reacciones antiguas «Te apoyo»
/// o «Me pasa igual»), y al pulsarlo de nuevo se quita esa reacción.
class PostReactionBar extends StatelessWidget {
  final Post post;
  const PostReactionBar({super.key, required this.post});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ReactionBloc, ReactionState>(
        buildWhen: (a, b) => a.reactionFor(post.id) != b.reactionFor(post.id),
        builder: (context, state) {
          final current =
              state.reactionFor(post.id) ??
              PostReaction(mine: post.myReaction, count: post.reactionCount);
          final liked = current.mine != null;
          final reducedMotion =
              MediaQuery.maybeDisableAnimationsOf(context) ?? false;
          const heartColor = Color(0xFFC92854);

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                selected: liked,
                label: liked ? 'Quitar me gusta' : 'Me gusta',
                excludeSemantics: true,
                child: Material(
                  color: liked ? const Color(0xFFFBE1EA) : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    key: Key('post_reaction_thanks_${post.id}'),
                    borderRadius: BorderRadius.circular(24),
                    // Si ya hay una reacción, se envía la misma para quitarla.
                    onTap: () => context.read<ReactionBloc>().add(
                      ReactionToggled(
                        post: post,
                        type: current.mine ?? ReactionType.thanks,
                      ),
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: 44,
                        minWidth: 44,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSwitcher(
                              duration: reducedMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 170),
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                              child: Icon(
                                liked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                key: ValueKey(liked),
                                color: heartColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${current.count}',
                              key: Key('post_reactions_${post.id}'),
                              style: const TextStyle(
                                color: heartColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
}
