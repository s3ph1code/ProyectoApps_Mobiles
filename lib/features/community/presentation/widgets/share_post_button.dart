import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/share_channel.dart';
import '../bloc/share_post_bloc.dart';
import '../bloc/share_post_event.dart';

/// Compartir la referencia de una publicación: abre las opciones y deja que
/// el BLoC haga el resto.
class SharePostButton extends StatelessWidget {
  final Post post;

  const SharePostButton({super.key, required this.post});

  Future<void> _openOptions(BuildContext context) async {
    final bloc = context.read<SharePostBloc>();

    final channel = await showModalBottomSheet<ShareChannel>(
      context: context,
      showDragHandle: true,
      builder: (context) => _ShareOptions(),
    );
    if (channel == null) return;

    bloc.add(PostShareRequested(postId: post.id, channel: channel));
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: Key('post_share_${post.id}'),
      onPressed: () => _openOptions(context),
      icon: const Icon(Icons.ios_share_rounded, size: 20),
      color: AppColors.inkSoft,
      tooltip: 'Compartir',
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ShareOptions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Compartir la publicación', style: textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Se comparte el enlace, no el texto. Quien lo reciba necesita '
              'Doulapp para leerlo.',
              style: textTheme.bodySmall?.copyWith(color: AppColors.inkSoft),
            ),
            const SizedBox(height: 16),
            ListTile(
              key: const Key('share_option_link'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.link_rounded),
              title: Text(ShareChannel.link.label),
              onTap: () => Navigator.of(context).pop(ShareChannel.link),
            ),
            ListTile(
              key: const Key('share_option_whatsapp'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.chat_outlined),
              title: Text(ShareChannel.whatsapp.label),
              onTap: () => Navigator.of(context).pop(ShareChannel.whatsapp),
            ),
          ],
        ),
      ),
    );
  }
}
