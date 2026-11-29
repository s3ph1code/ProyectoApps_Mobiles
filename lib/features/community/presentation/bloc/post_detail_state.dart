import 'package:equatable/equatable.dart';

import '../../domain/entities/post.dart';

sealed class PostDetailState extends Equatable {
  const PostDetailState();

  @override
  List<Object?> get props => [];
}

class PostDetailLoading extends PostDetailState {
  const PostDetailLoading();
}

class PostDetailLoaded extends PostDetailState {
  final Post post;

  const PostDetailLoaded({required this.post});

  @override
  List<Object?> get props => [post];
}

class PostDetailFailure extends PostDetailState {
  final String message;

  const PostDetailFailure(this.message);

  @override
  List<Object?> get props => [message];
}
