import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/community/domain/usecases/get_post_by_id.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_bloc.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_event.dart';
import 'package:doulapp/features/community/presentation/bloc/post_detail_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fixtures.dart';

class MockGetPostById extends Mock implements GetPostById {}

void main() {
  late MockGetPostById getPostById;

  final post = makePost('p0');

  PostDetailBloc build() => PostDetailBloc(getPostById: getPostById);

  setUp(() {
    getPostById = MockGetPostById();
    when(
      () => getPostById(const GetPostByIdParams(postId: 'p0')),
    ).thenAnswer((_) async => Right(post));
  });

  blocTest<PostDetailBloc, PostDetailState>(
    'carga la publicación',
    build: build,
    act: (bloc) => bloc.add(const PostDetailRequested('p0')),
    expect: () => [const PostDetailLoading(), PostDetailLoaded(post: post)],
  );

  blocTest<PostDetailBloc, PostDetailState>(
    'si la publicación ya no existe lo dice',
    build: build,
    setUp: () => when(
      () => getPostById(const GetPostByIdParams(postId: 'p0')),
    ).thenAnswer((_) async => const Left(PostNotFoundFailure())),
    act: (bloc) => bloc.add(const PostDetailRequested('p0')),
    expect: () => [
      const PostDetailLoading(),
      PostDetailFailure(const PostNotFoundFailure().message),
    ],
  );

  blocTest<PostDetailBloc, PostDetailState>(
    'si falla la consulta muestra el error para reintentar',
    build: build,
    setUp: () => when(
      () => getPostById(const GetPostByIdParams(postId: 'p0')),
    ).thenAnswer((_) async => const Left(NetworkFailure())),
    act: (bloc) => bloc.add(const PostDetailRequested('p0')),
    expect: () => [
      const PostDetailLoading(),
      PostDetailFailure(const NetworkFailure().message),
    ],
  );
}
