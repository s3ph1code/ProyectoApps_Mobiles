import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/post.dart';
import '../bloc/saved_posts_bloc.dart';
import '../bloc/saved_posts_event.dart';
import '../bloc/saved_posts_state.dart';

/// Guardar una publicación o quitarla de guardadas, con el estado a la vista.
///
/// Mientras la lista de guardadas no haya cargado el botón no responde: así
/// no se guarda a ciegas algo que ya estaba guardado.
class SavePostButton extends StatelessWidget {
  final Post post;

  const SavePostButton({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SavedPostsBloc, SavedPostsState>(
      buildWhen: (previous, current) =>
          _isSaved(previous) != _isSaved(current) ||
          (previous is SavedPostsLoaded) != (current is SavedPostsLoaded),
      builder: (context, state) {
        final loaded = state is SavedPostsLoaded;
        final saved = _isSaved(state);

        return IconButton(
          key: Key('post_save_${post.id}'),
          onPressed: loaded
              ? () => context.read<SavedPostsBloc>().add(PostSaveToggled(post))
              : null,
          icon: Icon(
            saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            size: 22,
          ),
          color: saved ? AppColors.sageDark : AppColors.inkSoft,
          tooltip: saved ? 'Quitar de guardadas' : 'Guardar',
          visualDensity: VisualDensity.compact,
        );
      },
    );
  }

  bool _isSaved(SavedPostsState state) =>
      state is SavedPostsLoaded && state.isSaved(post.id);
}
