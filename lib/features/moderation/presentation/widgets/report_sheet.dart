import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../domain/entities/report_reason.dart';
import '../../domain/usecases/report_content.dart';
import '../bloc/report_bloc.dart';
import '../bloc/report_event.dart';
import '../bloc/report_state.dart';

/// Hoja inferior reutilizable para reportar una publicación o un comentario.
///
/// Espera un [ReportBloc] arriba en el árbol. Usa [ReportSheet.show] para
/// abrirla como modal con su propio bloc.
class ReportSheet extends StatefulWidget {
  final String? postId;
  final String? commentId;
  final String contentAuthorId;
  final String contentBody;
  final String? contentAuthorName;

  const ReportSheet({
    super.key,
    this.postId,
    this.commentId,
    required this.contentAuthorId,
    this.contentBody = '',
    this.contentAuthorName,
  });

  /// Abre la hoja inferior para reportar contenido, cerrando el bloc al salir.
  static Future<bool?> show(
    BuildContext context, {
    required ReportBloc bloc,
    String? postId,
    String? commentId,
    required String contentAuthorId,
    String contentBody = '',
    String? contentAuthorName,
  }) async {
    try {
      return await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocProvider<ReportBloc>.value(
          value: bloc,
          child: ReportSheet(
            postId: postId,
            commentId: commentId,
            contentAuthorId: contentAuthorId,
            contentBody: contentBody,
            contentAuthorName: contentAuthorName,
          ),
        ),
      );
    } finally {
      await bloc.close();
    }
  }

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  late final TextEditingController _details;

  @override
  void initState() {
    super.initState();
    _details = TextEditingController(
      text: context.read<ReportBloc>().state.details,
    );
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  String get _title =>
      widget.commentId != null ? 'Reportar comentario' : 'Reportar publicación';

  void _submit() {
    context.read<ReportBloc>().add(
      ReportSubmitted(
        postId: widget.postId,
        commentId: widget.commentId,
        contentAuthorId: widget.contentAuthorId,
        contentBody: widget.contentBody,
        contentAuthorName: widget.contentAuthorName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: BlocBuilder<ReportBloc, ReportState>(
          builder: (context, state) {
            if (state.isSuccess) {
              return _ReportConfirmationView(
                onClose: () => Navigator.of(context).pop(true),
              );
            }

            final textTheme = Theme.of(context).textTheme;
            final enabled = !state.isSubmitting;

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _title,
                    key: const Key('report_sheet_title'),
                    style: textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Cuéntanos qué pasó. Tu aviso es confidencial y ayudará al '
                    'equipo a cuidar la comunidad.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final reason in ReportReason.values)
                    _ReasonOption(
                      reason: reason,
                      selected: state.reason == reason,
                      enabled: enabled,
                      onTap: () => context.read<ReportBloc>().add(
                        ReportReasonChanged(reason),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('report_details_field'),
                    controller: _details,
                    enabled: enabled,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: ReportContent.maxDetailsLength,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Detalles adicionales (opcional)',
                    ),
                    onChanged: (value) => context.read<ReportBloc>().add(
                      ReportDetailsChanged(value),
                    ),
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      state.errorMessage!,
                      key: const Key('report_error_message'),
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    key: const Key('report_submit_button'),
                    onPressed: enabled ? _submit : null,
                    child: state.isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            state.isFailure ? 'Reintentar' : 'Enviar reporte',
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ReasonOption extends StatelessWidget {
  final ReportReason reason;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _ReasonOption({
    required this.reason,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('report_reason_${reason.code}'),
          borderRadius: BorderRadius.circular(AppRadii.sm),
          onTap: enabled ? onTap : null,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.sage.withValues(alpha: 0.10)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(
                color: selected ? AppColors.sage : AppColors.lineSoft,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: selected ? AppColors.sage : AppColors.inkMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(reason.label, style: textTheme.titleSmall),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportConfirmationView extends StatelessWidget {
  final VoidCallback onClose;

  const _ReportConfirmationView({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      key: const Key('report_confirmation_view'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 30,
              color: AppColors.success,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Gracias por avisarnos',
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Recibimos tu reporte y el equipo de moderación lo revisará pronto '
          'para mantener un espacio seguro.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          key: const Key('report_done_button'),
          onPressed: onClose,
          child: const Text('Entendido'),
        ),
      ],
    );
  }
}
