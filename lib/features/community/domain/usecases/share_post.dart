import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/share_channel.dart';
import '../repositories/community_repository.dart';

/// Registra que la usuaria compartió una publicación y por dónde.
class SharePost implements UseCase<void, SharePostParams> {
  final CommunityRepository repository;

  SharePost(this.repository);

  @override
  Future<Either<Failure, void>> call(SharePostParams params) {
    final postId = params.postId.trim();
    if (postId.isEmpty) {
      return Future.value(const Left(PostNotFoundFailure()));
    }

    return repository.sharePost(postId: postId, channel: params.channel);
  }
}

class SharePostParams extends Equatable {
  final String postId;
  final ShareChannel channel;

  const SharePostParams({required this.postId, required this.channel});

  @override
  List<Object?> get props => [postId, channel];
}
