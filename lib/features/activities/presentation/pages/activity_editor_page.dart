import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/doulapp_back.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_draft.dart';
import '../../domain/entities/activity_modality.dart';
import '../bloc/activity_editor_bloc.dart';
import '../bloc/activity_editor_event.dart';
import '../bloc/activity_editor_state.dart';

/// Formulario para crear o editar un microdescanso.
///
/// Al guardar se cierra devolviendo la [Activity] guardada, para que la
/// lista se actualice sin volver a pedirla.
class ActivityEditorPage extends StatefulWidget {
  /// La actividad que se edita; `null` para crear una nueva.
  final Activity? initial;

  const ActivityEditorPage({super.key, this.initial});

  @override
  State<ActivityEditorPage> createState() => _ActivityEditorPageState();
}

class _ActivityEditorPageState extends State<ActivityEditorPage> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _duration;
  late final TextEditingController _content;
  late final TextEditingController _url;
  late String _categoryId;
  late ActivityModality _modality;
  late bool _publish;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _title = TextEditingController(text: initial?.title ?? '');
    _description = TextEditingController(text: initial?.description ?? '');
    _duration = TextEditingController(
      text: initial == null ? '' : '${initial.durationMinutes}',
    );
    _content = TextEditingController(text: initial?.contentText ?? '');
    _url = TextEditingController(text: initial?.externalUrl ?? '');
    _categoryId = initial?.categoryId ?? '';
    _modality = initial?.modality ?? ActivityModality.practice;
    _publish = initial?.isPublished ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _duration.dispose();
    _content.dispose();
    _url.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ActivityEditorBloc>().add(
      ActivityEditorSubmitted(
        ActivityDraft(
          categoryId: _categoryId,
          title: _title.text,
          description: _description.text,
          modality: _modality,
          // Un texto que no es número llega como 0 y el caso de uso explica
          // qué hace falta.
          durationMinutes: int.tryParse(_duration.text.trim()) ?? 0,
          contentText: _content.text,
          externalUrl: _url.text,
          isPublished: _publish,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActivityEditorBloc, ActivityEditorState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == ActivityEditorStatus.success,
      listener: (context, state) => context.pop(state.saved),
      builder: (context, state) {
        final submitting = state.status == ActivityEditorStatus.submitting;

        return Scaffold(
          appBar: AppBar(
            leading: const DoulappBack(fallback: AppRoutes.manageActivities),
            title: Text(_isEditing ? 'Editar actividad' : 'Nueva actividad'),
          ),
          body: SafeArea(
            child: state.status == ActivityEditorStatus.loading
                ? const LoadingView()
                : Column(
                    children: [
                      Expanded(child: _form(context, state)),
                      _bottomBar(context, state, submitting),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _form(BuildContext context, ActivityEditorState state) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      key: const Key('activity_editor_form'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        TextField(
          key: const Key('activity_editor_title'),
          controller: _title,
          maxLength: ActivityDraft.maxTitleLength,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Título'),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('activity_editor_description'),
          controller: _description,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Descripción breve'),
        ),
        const SizedBox(height: 20),
        Text('Categoría', style: textTheme.titleSmall),
        const SizedBox(height: 8),
        if (state.categories.isEmpty)
          Text('No hay categorías disponibles.', style: textTheme.bodySmall)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in state.categories)
                ChoiceChip(
                  key: Key('activity_editor_category_${category.id}'),
                  label: Text(category.name),
                  selected: category.id == _categoryId,
                  onSelected: (_) => setState(() => _categoryId = category.id),
                ),
            ],
          ),
        const SizedBox(height: 20),
        Text('Modalidad', style: textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final modality in ActivityModality.values)
              ChoiceChip(
                key: Key('activity_editor_modality_${modality.code}'),
                label: Text(modality.label),
                selected: modality == _modality,
                onSelected: (_) => setState(() => _modality = modality),
              ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          key: const Key('activity_editor_duration'),
          controller: _duration,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Duración (minutos)'),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('activity_editor_content'),
          controller: _content,
          minLines: 3,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Pasos o contenido (opcional)',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('activity_editor_url'),
          controller: _url,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Enlace externo (opcional)',
            hintText: 'https://',
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          key: const Key('activity_editor_publish'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Publicada'),
          subtitle: Text(
            _publish
                ? 'Las usuarias la verán en Microdescansos.'
                : 'Queda como borrador; solo la ve el equipo.',
          ),
          value: _publish,
          onChanged: (value) => setState(() => _publish = value),
        ),
      ],
    );
  }

  Widget _bottomBar(
    BuildContext context,
    ActivityEditorState state,
    bool submitting,
  ) {
    final error = state.errorMessage;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xF5FFFFFF), Color(0xC9F5E6FF)],
        ),
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            Text(
              error,
              key: const Key('activity_editor_error'),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: 8),
          ],
          FilledButton(
            key: const Key('activity_editor_save'),
            onPressed: submitting ? null : _submit,
            child: submitting
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isEditing ? 'Guardar cambios' : 'Crear actividad'),
          ),
        ],
      ),
    );
  }
}
