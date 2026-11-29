import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/reaction_bloc.dart';
import '../bloc/reaction_event.dart';
import '../bloc/reaction_state.dart';

/// Muestra en un SnackBar la reacción que no se pudo guardar y la da por
/// avisada, para que el mensaje no se repita.
class ReactionNoticeListener extends StatelessWidget {
  final Widget child;

  const ReactionNoticeListener({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReactionBloc, ReactionState>(
      listenWhen: (previous, current) =>
          current.noticeMessage != null &&
          previous.noticeMessage != current.noticeMessage,
      listener: (context, state) {
        final notice = state.noticeMessage;
        if (notice == null) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(notice), duration: const Duration(seconds: 3)),
        );
        context.read<ReactionBloc>().add(const ReactionNoticeDismissed());
      },
      child: child,
    );
  }
}
