import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/share_post_bloc.dart';
import '../bloc/share_post_event.dart';
import '../bloc/share_post_state.dart';

/// Cuenta en un SnackBar cómo salió lo de compartir. Si falló, el aviso trae
/// «Reintentar».
class ShareNoticeListener extends StatelessWidget {
  final Widget child;

  const ShareNoticeListener({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SharePostBloc, SharePostState>(
      listenWhen: (previous, current) =>
          current.noticeMessage != null &&
          previous.noticeMessage != current.noticeMessage,
      listener: (context, state) {
        final notice = state.noticeMessage;
        if (notice == null) return;

        final bloc = context.read<SharePostBloc>();
        final postId = state.retryPostId;
        final channel = state.retryChannel;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(notice),
            duration: Duration(seconds: state.isError ? 5 : 2),
            action: state.canRetry
                ? SnackBarAction(
                    label: 'Reintentar',
                    onPressed: () => bloc.add(
                      PostShareRequested(postId: postId!, channel: channel!),
                    ),
                  )
                : null,
          ),
        );
        bloc.add(const SharePostNoticeDismissed());
      },
      child: child,
    );
  }
}
