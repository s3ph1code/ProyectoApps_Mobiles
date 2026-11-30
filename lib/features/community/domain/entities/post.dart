import 'package:equatable/equatable.dart';

import 'community_category.dart';
import 'post_media_item.dart';
import 'post_type.dart';
import 'post_visibility.dart';
import 'reaction_type.dart';

/// Una publicación de la comunidad, con lo que el feed necesita mostrar.
class Post extends Equatable {
  final String id;
  final String authorId;

  /// `null` cuando la autora tiene el perfil privado o ya no existe.
  final String? authorName;
  final String? authorAvatarUrl;
  final PostType type;
  final String body;
  final PostVisibility visibility;
  final DateTime createdAt;
  final List<CommunityCategory> categories;
  final List<PostMediaItem> media;
  final int reactionCount;
  final int commentCount;

  /// La reacción de quien consulta, o `null` si no reaccionó.
  final ReactionType? myReaction;

  const Post({
    required this.id,
    required this.authorId,
    this.authorName,
    this.authorAvatarUrl,
    required this.type,
    required this.body,
    required this.visibility,
    required this.createdAt,
    this.categories = const [],
    this.media = const [],
    this.reactionCount = 0,
    this.commentCount = 0,
    this.myReaction,
  });

  Post copyWith({List<PostMediaItem>? media}) => Post(
    id: id,
    authorId: authorId,
    authorName: authorName,
    authorAvatarUrl: authorAvatarUrl,
    type: type,
    body: body,
    visibility: visibility,
    createdAt: createdAt,
    categories: categories,
    media: media ?? this.media,
    reactionCount: reactionCount,
    commentCount: commentCount,
    myReaction: myReaction,
  );

  @override
  List<Object?> get props => [
    id,
    authorId,
    authorName,
    authorAvatarUrl,
    type,
    body,
    visibility,
    createdAt,
    categories,
    media,
    reactionCount,
    commentCount,
    myReaction,
  ];
}
