import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/widgets/doulapp_glass.dart';
import '../../domain/entities/post_image.dart';
import '../../domain/entities/post_type.dart';
import '../../domain/entities/post_visibility.dart';
import '../../domain/usecases/create_post.dart';
import '../bloc/create_post_bloc.dart';
import '../bloc/create_post_event.dart';
import '../bloc/create_post_state.dart';
import '../services/post_image_picker.dart';
import '../widgets/community_message_view.dart';

/// «Escribir»: compartir una experiencia, una pregunta o un mensaje.
///
/// Al publicar se cierra devolviendo `true`, para que el feed se actualice.
/// Quién puede verla se elige con el ojo de la esquina superior derecha.
class CreatePostPage extends StatefulWidget {
  final PostImagePicker? imagePicker;

  const CreatePostPage({super.key, this.imagePicker});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  late final TextEditingController _body;
  late final PostImagePicker _picker;

  @override
  void initState() {
    super.initState();
    _body = TextEditingController(
      text: context.read<CreatePostBloc>().state.body,
    );
    _picker = widget.imagePicker ?? ImagePickerPostImagePicker();
  }

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop(false);
    } else {
      context.go(AppRoutes.community);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreatePostBloc, CreatePostState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == CreatePostStatus.success,
      listener: (context, state) {
        if (context.canPop()) {
          context.pop(true);
        } else {
          context.go(AppRoutes.community);
        }
      },
      builder: (context, state) {
        final showForm =
            state.status != CreatePostStatus.loadingCategories &&
            state.status != CreatePostStatus.categoriesFailure;
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 68,
            leadingWidth: 68,
            titleSpacing: 4,
            leading: Center(
              child: _RoundGlassButton(
                key: const Key('create_post_close'),
                tooltip: 'Cerrar sin publicar',
                icon: Icons.close_rounded,
                onPressed: _close,
              ),
            ),
            title: const Text(
              'Escribir',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            actions: [
              if (showForm)
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: _RoundGlassButton(
                    key: const Key('create_post_visibility_button'),
                    tooltip: 'Quién puede verla: ${state.visibility.label}',
                    icon: state.visibility == PostVisibility.public
                        ? Icons.public_rounded
                        : Icons.visibility_outlined,
                    onPressed: state.isSubmitting
                        ? null
                        : () => _showVisibilitySheet(context),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: switch (state.status) {
              CreatePostStatus.loadingCategories => const Center(
                key: Key('create_post_loading'),
                child: CircularProgressIndicator(),
              ),
              CreatePostStatus.categoriesFailure => CommunityMessageView(
                icon: Icons.cloud_off_rounded,
                title: 'No pudimos preparar el formulario',
                message: state.errorMessage ?? '',
                actionLabel: 'Reintentar',
                actionKey: const Key('create_post_retry'),
                onAction: () => context.read<CreatePostBloc>().add(
                  const CreatePostStarted(),
                ),
              ),
              _ => _Form(
                state: state,
                controller: _body,
                onPickImage: _pickImage,
              ),
            },
          ),
        );
      },
    );
  }

  Future<void> _pickImage() async {
    final bloc = context.read<CreatePostBloc>();
    final image = await _picker.pickImage();
    if (!mounted || image == null) return;
    bloc.add(CreatePostImageAdded(image));
  }

  Future<void> _showVisibilitySheet(BuildContext context) {
    final bloc = context.read<CreatePostBloc>();
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => BlocProvider.value(
        value: bloc,
        child: BlocBuilder<CreatePostBloc, CreatePostState>(
          builder: (context, state) => _SheetFrame(
            title: '¿Quién puede verla?',
            children: [
              for (final visibility in PostVisibility.values)
                _VisibilityOption(
                  visibility: visibility,
                  selected: state.visibility == visibility,
                  onTap: () {
                    bloc.add(CreatePostVisibilityChanged(visibility));
                    Navigator.of(sheetContext).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  final CreatePostState state;
  final TextEditingController controller;
  final Future<void> Function() onPickImage;

  const _Form({
    required this.state,
    required this.controller,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CreatePostBloc>();
    final textTheme = Theme.of(context).textTheme;
    final enabled = !state.isSubmitting && !state.hasMediaUploadFailure;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DoulappGlassCard(
                  blur: false,
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      for (final type in PostType.values) ...[
                        if (type != PostType.values.first)
                          const SizedBox(width: 8),
                        Expanded(
                          child: _TypeChip(
                            type: type,
                            selected: state.type == type,
                            onTap: enabled
                                ? () => bloc.add(CreatePostTypeChanged(type))
                                : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                DoulappGlassCard(
                  blur: false,
                  padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                  child: Row(
                    children: [
                      const _IconBadge(Icons.layers_outlined),
                      const SizedBox(width: 10),
                      Text(
                        'Categoría',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CategoryPicker(state: state, enabled: enabled),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                DoulappGlassCard(
                  blur: false,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const _IconBadge(Icons.edit_outlined),
                          const SizedBox(width: 10),
                          Text(
                            'Tu mensaje',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: const Key('create_post_body'),
                        controller: controller,
                        enabled: enabled,
                        minLines: 6,
                        maxLines: 10,
                        maxLength: CreatePost.maxBodyLength,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText:
                              'Escribe con tus palabras. Aquí nadie te juzga.',
                          counterText: '',
                          filled: true,
                          fillColor: const Color(0x99FFFFFF),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: const BorderSide(
                              color: Color(0xEFFFFFFF),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: const BorderSide(
                              color: Color(0xEFFFFFFF),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: const BorderSide(
                              color: AppColors.sageLight,
                              width: 1.4,
                            ),
                          ),
                        ),
                        onChanged: (value) =>
                            bloc.add(CreatePostBodyChanged(value)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _PostImagesSection(
                  images: state.images,
                  canAddMore: state.canAddMoreImages,
                  enabled: !state.isSubmitting,
                  onAdd: onPickImage,
                  onRemove: (index) => bloc.add(CreatePostImageRemoved(index)),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.errorMessage != null) ...[
                Text(
                  state.errorMessage!,
                  key: const Key('create_post_error'),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  key: const Key('create_post_submit'),
                  style: doulappPrimaryButtonStyle(),
                  onPressed: state.isSubmitting
                      ? null
                      : () => bloc.add(
                          state.hasMediaUploadFailure
                              ? const CreatePostMediaRetryRequested()
                              : const CreatePostSubmitted(),
                        ),
                  icon: state.isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_outlined, color: Colors.white),
                  label: Text(
                    state.hasMediaUploadFailure
                        ? 'Reintentar subida'
                        : 'Publicar',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (state.hasMediaUploadFailure) ...[
                const SizedBox(height: 6),
                TextButton(
                  key: const Key('create_post_continue_without_media'),
                  onPressed: state.isSubmitting
                      ? null
                      : () => bloc.add(
                          const CreatePostContinueWithoutMediaRequested(),
                        ),
                  child: const Text('Continuar sin imágenes'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  final PostType type;
  final bool selected;
  final VoidCallback? onTap;

  const _TypeChip({required this.type, required this.selected, this.onTap});

  IconData get _icon => switch (type) {
    PostType.experience => Icons.spa_outlined,
    PostType.question => Icons.help_outline_rounded,
    PostType.message => Icons.mail_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('create_post_type_${type.code}'),
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: selected
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF9251D5), Color(0xFF7130B8)],
                    )
                  : null,
              color: selected ? null : const Color(0xB3FFFFFF),
              border: Border.all(color: const Color(0xCCFFFFFF)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x146A329B),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_icon, size: 19, color: fg),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    type.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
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

class _CategoryPicker extends StatelessWidget {
  final CreatePostState state;
  final bool enabled;

  const _CategoryPicker({required this.state, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final selected = state.categories
        .where((c) => state.selectedCategoryIds.contains(c.id))
        .toList();
    final label = switch (selected.length) {
      0 => 'Elige una',
      1 => selected.first.name,
      _ => '${selected.first.name} +${selected.length - 1}',
    };

    return Material(
      color: const Color(0xC7FFFFFF),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        key: const Key('create_post_category_picker'),
        borderRadius: BorderRadius.circular(999),
        onTap: enabled ? () => _showCategorySheet(context) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(
                selected.isEmpty
                    ? Icons.add_circle_outline_rounded
                    : Icons.favorite_border_rounded,
                size: 20,
                color: AppColors.sage,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected.isEmpty ? AppColors.inkSoft : AppColors.ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCategorySheet(BuildContext context) {
    final bloc = context.read<CreatePostBloc>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => BlocProvider.value(
        value: bloc,
        child: BlocBuilder<CreatePostBloc, CreatePostState>(
          builder: (context, state) => _SheetFrame(
            title: 'Categorías',
            subtitle: 'Elige una o más para que otras madres te encuentren.',
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in state.categories)
                    FilterChip(
                      key: Key('create_post_category_${category.id}'),
                      label: Text(category.name),
                      selected: state.selectedCategoryIds.contains(category.id),
                      selectedColor: AppColors.primaryContainer,
                      checkmarkColor: AppColors.sageDark,
                      onSelected: (_) =>
                          bloc.add(CreatePostCategoryToggled(category.id)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  key: const Key('create_post_category_done'),
                  style: doulappPrimaryButtonStyle(),
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text(
                    'Listo',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostImagesSection extends StatelessWidget {
  final List<PostImage> images;
  final bool canAddMore;
  final bool enabled;
  final Future<void> Function() onAdd;
  final ValueChanged<int> onRemove;

  const _PostImagesSection({
    required this.images,
    required this.canAddMore,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (images.isNotEmpty) ...[
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final image = images[index];
                return Stack(
                  key: Key('create_post_image_preview_$index'),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      child: Image.memory(
                        image.bytes,
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        cacheWidth: 288,
                        errorBuilder: (_, _, _) => Container(
                          width: 96,
                          height: 96,
                          color: AppColors.beige,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image_outlined,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Material(
                        color: AppColors.ink.withValues(alpha: 0.72),
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: Key('create_post_image_remove_$index'),
                          customBorder: const CircleBorder(),
                          onTap: enabled ? () => onRemove(index) : null,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        Center(
          child: OutlinedButton.icon(
            key: const Key('create_post_add_image'),
            onPressed: enabled && canAddMore ? onAdd : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.sage,
              backgroundColor: const Color(0x80FFFFFF),
              side: const BorderSide(color: AppColors.sageMid, width: 1.2),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 24),
            label: Text(
              images.isEmpty ? 'Agregar imagen' : 'Agregar otra imagen',
            ),
          ),
        ),
      ],
    );
  }
}

class _RoundGlassButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  const _RoundGlassButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xDFFFFFFF),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F6A329B),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.sageDark, size: 24),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  const _IconBadge(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: AppColors.sageDark),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> children;

  const _SheetFrame({
    required this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: DoulappGlassCard(
          blur: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _VisibilityOption extends StatelessWidget {
  final PostVisibility visibility;
  final bool selected;
  final VoidCallback onTap;

  const _VisibilityOption({
    required this.visibility,
    required this.selected,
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
          key: Key('create_post_visibility_${visibility.code}'),
          borderRadius: BorderRadius.circular(AppRadii.sm),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primaryContainer.withValues(alpha: 0.6)
                  : const Color(0x99FFFFFF),
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(
                color: selected ? AppColors.sage : AppColors.lineSoft,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  visibility == PostVisibility.public
                      ? Icons.public_rounded
                      : Icons.groups_outlined,
                  size: 22,
                  color: selected ? AppColors.sage : AppColors.inkMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(visibility.label, style: textTheme.titleSmall),
                      Text(
                        visibility.description,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_rounded, color: AppColors.sage),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
