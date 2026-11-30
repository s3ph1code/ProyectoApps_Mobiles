import 'package:equatable/equatable.dart';

import '../../domain/entities/post_image.dart';
import '../../domain/entities/post_type.dart';
import '../../domain/entities/post_visibility.dart';

sealed class CreatePostEvent extends Equatable {
  const CreatePostEvent();

  @override
  List<Object?> get props => [];
}

/// Abre el formulario (o reintenta): trae las categorías.
class CreatePostStarted extends CreatePostEvent {
  const CreatePostStarted();
}

class CreatePostTypeChanged extends CreatePostEvent {
  final PostType type;

  const CreatePostTypeChanged(this.type);

  @override
  List<Object?> get props => [type];
}

class CreatePostCategoryToggled extends CreatePostEvent {
  final String categoryId;

  const CreatePostCategoryToggled(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class CreatePostVisibilityChanged extends CreatePostEvent {
  final PostVisibility visibility;

  const CreatePostVisibilityChanged(this.visibility);

  @override
  List<Object?> get props => [visibility];
}

class CreatePostBodyChanged extends CreatePostEvent {
  final String body;

  const CreatePostBodyChanged(this.body);

  @override
  List<Object?> get props => [body];
}

class CreatePostSubmitted extends CreatePostEvent {
  const CreatePostSubmitted();
}

class CreatePostImageAdded extends CreatePostEvent {
  final PostImage image;

  const CreatePostImageAdded(this.image);

  @override
  List<Object?> get props => [image];
}

class CreatePostImageRemoved extends CreatePostEvent {
  final int index;

  const CreatePostImageRemoved(this.index);

  @override
  List<Object?> get props => [index];
}

/// Reintenta subir las imágenes de una publicación que ya se guardó.
class CreatePostMediaRetryRequested extends CreatePostEvent {
  const CreatePostMediaRetryRequested();
}

/// Continúa al feed conservando la publicación ya guardada sin sus imágenes.
class CreatePostContinueWithoutMediaRequested extends CreatePostEvent {
  const CreatePostContinueWithoutMediaRequested();
}
