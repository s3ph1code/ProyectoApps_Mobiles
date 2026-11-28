import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:doulapp/core/error/failures.dart';
import 'package:doulapp/features/auth/domain/entities/auth_user.dart';
import 'package:doulapp/features/auth/domain/usecases/auth_params.dart';
import 'package:doulapp/features/auth/domain/entities/social_provider.dart';
import 'package:doulapp/features/auth/domain/usecases/sign_in_with_provider.dart';
import 'package:doulapp/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:doulapp/features/auth/presentation/bloc/register_bloc.dart';
import 'package:doulapp/features/auth/presentation/bloc/register_event.dart';
import 'package:doulapp/features/auth/presentation/bloc/register_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSignUpWithEmail extends Mock implements SignUpWithEmail {}

class MockSignInWithProvider extends Mock implements SignInWithProvider {}

void main() {
  late MockSignUpWithEmail signUp;
  late MockSignInWithProvider signInWithProvider;

  const user = AuthUser(id: 'uuid-1', email: 'ana@icesi.edu.co');

  setUpAll(() {
    registerFallbackValue(
      const SignUpParams(
        email: 'ana@icesi.edu.co',
        password: 'password123',
        displayName: 'Ana',
      ),
    );
    registerFallbackValue(SocialProvider.google);
  });

  setUp(() {
    signUp = MockSignUpWithEmail();
    signInWithProvider = MockSignInWithProvider();
  });

  RegisterBloc buildBloc() =>
      RegisterBloc(signUp: signUp, signInWithProvider: signInWithProvider);

  group('RegisterSubmitted', () {
    blocTest<RegisterBloc, RegisterState>(
      'emite [RegisterLoading, RegisterSuccess] cuando el registro es exitoso',
      build: () {
        when(
          () => signUp(
            const SignUpParams(
              email: 'ana@icesi.edu.co',
              password: 'password123',
              displayName: 'Ana',
            ),
          ),
        ).thenAnswer((_) async => const Right(user));
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          displayName: '  Ana  ',
          email: '  ana@icesi.edu.co  ',
          password: 'password123',
        ),
      ),
      expect: () => [
        const RegisterLoading(),
        const RegisterSuccess(user),
      ],
    );

    blocTest<RegisterBloc, RegisterState>(
      'emite [RegisterFailure] sin llamar al caso de uso si falta el nombre',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          displayName: '   ',
          email: 'ana@icesi.edu.co',
          password: 'password123',
        ),
      ),
      expect: () => [
        RegisterFailure(const MissingNameFailure().message),
      ],
      verify: (_) {
        verifyNever(() => signUp(any()));
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'emite [RegisterFailure] sin llamar al caso de uso si el correo es inválido',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          displayName: 'Ana',
          email: 'sin-arroba',
          password: 'password123',
        ),
      ),
      expect: () => [
        RegisterFailure(const InvalidEmailFailure().message),
      ],
      verify: (_) {
        verifyNever(() => signUp(any()));
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'emite [RegisterFailure] sin llamar al caso de uso si la contraseña tiene menos de 8 caracteres',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          displayName: 'Ana',
          email: 'ana@icesi.edu.co',
          password: '1234567',
        ),
      ),
      expect: () => [
        RegisterFailure(const WeakPasswordFailure().message),
      ],
      verify: (_) {
        verifyNever(() => signUp(any()));
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'emite [RegisterLoading, RegisterFailure] cuando el correo ya está registrado',
      build: () {
        when(() => signUp(any())).thenAnswer(
          (_) async => const Left(EmailAlreadyRegisteredFailure()),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          displayName: 'Ana',
          email: 'ana@icesi.edu.co',
          password: 'password123',
        ),
      ),
      expect: () => [
        const RegisterLoading(),
        RegisterFailure(const EmailAlreadyRegisteredFailure().message),
      ],
    );
  });

  group('RegisterProviderPressed', () {
    blocTest<RegisterBloc, RegisterState>(
      'emite [RegisterLoading, RegisterInitial] cuando el flujo OAuth se abre',
      build: () {
        when(
          () => signInWithProvider(any()),
        ).thenAnswer((_) async => const Right(null));
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const RegisterProviderPressed(SocialProvider.google)),
      expect: () => [const RegisterLoading(), const RegisterInitial()],
      verify: (_) =>
          verify(() => signInWithProvider(SocialProvider.google)).called(1),
    );

    blocTest<RegisterBloc, RegisterState>(
      'emite [RegisterLoading, RegisterFailure] cuando el proveedor falla',
      build: () {
        when(
          () => signInWithProvider(any()),
        ).thenAnswer((_) async => const Left(ServerFailure()));
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const RegisterProviderPressed(SocialProvider.facebook)),
      expect: () => [
        const RegisterLoading(),
        RegisterFailure(const ServerFailure().message),
      ],
    );
  });
}
