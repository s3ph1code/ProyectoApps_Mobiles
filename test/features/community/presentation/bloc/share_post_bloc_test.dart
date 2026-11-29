import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/community/domain/entities/post_link.dart';
import 'package:doulapp/features/community/domain/entities/share_channel.dart';
import 'package:doulapp/features/community/domain/usecases/share_post.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_event.dart';
import 'package:doulapp/features/community/presentation/bloc/share_post_state.dart';
import 'package:doulapp/features/community/presentation/services/share_target.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSharePost extends Mock implements SharePost {}

/// Un destino de prueba: anota qué se compartió y por dónde.
class FakeShareTarget implements ShareTarget {
  final bool copyWorks;
  final bool whatsappWorks;
  String? copied;
  String? sentToWhatsApp;

  FakeShareTarget({this.copyWorks = true, this.whatsappWorks = true});

  @override
  Future<bool> copy(String text) async {
    copied = text;
    return copyWorks;
  }

  @override
  Future<bool> openWhatsApp(String text) async {
    sentToWhatsApp = text;
    return whatsappWorks;
  }
}

void main() {
  late MockSharePost sharePost;
  late FakeShareTarget target;

  final link = PostLink.forPost('p1');

  SharePostBloc build() => SharePostBloc(sharePost: sharePost, target: target);

  setUpAll(
    () => registerFallbackValue(
      const SharePostParams(postId: 'p1', channel: ShareChannel.link),
    ),
  );

  setUp(() {
    sharePost = MockSharePost();
    target = FakeShareTarget();
    when(
      () => sharePost(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
  });

  test('el enlace no lleva el texto de la publicación', () {
    expect(link, contains('p1'));
    expect(link, startsWith(PostLink.host));
  });

  blocTest<SharePostBloc, SharePostState>(
    'copiar el enlace lo registra como canal link',
    build: build,
    act: (bloc) => bloc.add(
      const PostShareRequested(postId: 'p1', channel: ShareChannel.link),
    ),
    expect: () => [
      const SharePostState(isSharing: true),
      const SharePostState(noticeMessage: 'Enlace copiado.'),
    ],
    verify: (_) {
      expect(target.copied, link);
      verify(
        () => sharePost(
          const SharePostParams(postId: 'p1', channel: ShareChannel.link),
        ),
      ).called(1);
    },
  );

  blocTest<SharePostBloc, SharePostState>(
    'compartir por WhatsApp abre el enlace y lo registra',
    build: build,
    act: (bloc) => bloc.add(
      const PostShareRequested(postId: 'p1', channel: ShareChannel.whatsapp),
    ),
    expect: () => [
      const SharePostState(isSharing: true),
      const SharePostState(noticeMessage: 'Abrimos WhatsApp con el enlace.'),
    ],
    verify: (_) {
      expect(target.sentToWhatsApp, link);
      verify(
        () => sharePost(
          const SharePostParams(postId: 'p1', channel: ShareChannel.whatsapp),
        ),
      ).called(1);
    },
  );

  blocTest<SharePostBloc, SharePostState>(
    'si no se pudo abrir WhatsApp avisa, deja reintentar y no registra nada',
    build: build,
    setUp: () => target = FakeShareTarget(whatsappWorks: false),
    act: (bloc) => bloc.add(
      const PostShareRequested(postId: 'p1', channel: ShareChannel.whatsapp),
    ),
    expect: () => [
      const SharePostState(isSharing: true),
      const SharePostState(
        noticeMessage: 'No pudimos abrir WhatsApp. Prueba copiando el enlace.',
        isError: true,
        retryPostId: 'p1',
        retryChannel: ShareChannel.whatsapp,
      ),
    ],
    verify: (_) => verifyNever(() => sharePost(any())),
  );

  blocTest<SharePostBloc, SharePostState>(
    'si no se pudo registrar lo dice sin negar que se compartió',
    build: build,
    setUp: () => when(
      () => sharePost(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure())),
    act: (bloc) => bloc.add(
      const PostShareRequested(postId: 'p1', channel: ShareChannel.link),
    ),
    expect: () => [
      const SharePostState(isSharing: true),
      const SharePostState(
        noticeMessage:
            'Compartimos el enlace, pero no pudimos registrarlo. '
            'Inténtalo de nuevo.',
        isError: true,
        retryPostId: 'p1',
        retryChannel: ShareChannel.link,
      ),
    ],
  );

  blocTest<SharePostBloc, SharePostState>(
    'no comparte dos veces a la vez',
    build: build,
    seed: () => const SharePostState(isSharing: true),
    act: (bloc) => bloc.add(
      const PostShareRequested(postId: 'p1', channel: ShareChannel.link),
    ),
    expect: () => <SharePostState>[],
    verify: (_) => verifyNever(() => sharePost(any())),
  );

  blocTest<SharePostBloc, SharePostState>(
    'el aviso se puede quitar después de mostrarlo',
    build: build,
    seed: () => const SharePostState(noticeMessage: 'Enlace copiado.'),
    act: (bloc) => bloc.add(const SharePostNoticeDismissed()),
    expect: () => [const SharePostState()],
  );
}
