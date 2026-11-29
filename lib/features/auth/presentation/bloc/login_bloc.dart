import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/auth_params.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_in_with_provider.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final SignInWithEmail signIn;
  final SignInWithProvider signInWithProvider;

  LoginBloc({required this.signIn, required this.signInWithProvider})
    : super(const LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted);
    on<LoginProviderPressed>(_onProviderPressed);
  }

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    final email = event.email.trim();
    final password = event.password;

    if (email.isEmpty || !email.contains('@')) {
      emit(LoginFailure(const InvalidEmailFailure().message));
      return;
    }

    if (password.isEmpty) {
      emit(const LoginFailure('Escribe tu contraseña para continuar.'));
      return;
    }

    emit(const LoginLoading());

    final result = await signIn(
      EmailPasswordParams(email: email, password: password),
    );

    result.fold(
      (failure) => emit(LoginFailure(failure.message)),
      (user) => emit(LoginSuccess(user)),
    );
  }

  Future<void> _onProviderPressed(
    LoginProviderPressed event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginLoading());

    final result = await signInWithProvider(event.provider);

    // En el éxito solo se abrió el navegador: la sesión llega luego por
    // `authStateChanges` y el router redirige solo. Se vuelve a Initial para
    // soltar el indicador de carga mientras la usuaria autoriza fuera de la app.
    result.fold(
      (failure) => emit(LoginFailure(failure.message)),
      (_) => emit(const LoginInitial()),
    );
  }
}
