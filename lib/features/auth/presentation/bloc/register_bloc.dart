import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/auth_params.dart';
import '../../domain/usecases/sign_in_with_provider.dart';
import '../../domain/usecases/sign_up_with_email.dart';
import 'register_event.dart';
import 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final SignUpWithEmail signUp;
  final SignInWithProvider signInWithProvider;

  RegisterBloc({required this.signUp, required this.signInWithProvider})
    : super(const RegisterInitial()) {
    on<RegisterSubmitted>(_onSubmitted);
    on<RegisterProviderPressed>(_onProviderPressed);
  }

  Future<void> _onSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    final displayName = event.displayName.trim();
    final email = event.email.trim();
    final password = event.password;

    if (displayName.isEmpty) {
      emit(RegisterFailure(const MissingNameFailure().message));
      return;
    }

    if (email.isEmpty || !email.contains('@')) {
      emit(RegisterFailure(const InvalidEmailFailure().message));
      return;
    }

    if (password.length < 8) {
      emit(RegisterFailure(const WeakPasswordFailure().message));
      return;
    }

    emit(const RegisterLoading());

    final result = await signUp(
      SignUpParams(email: email, password: password, displayName: displayName),
    );

    result.fold(
      (failure) => emit(RegisterFailure(failure.message)),
      (user) => emit(RegisterSuccess(user)),
    );
  }

  Future<void> _onProviderPressed(
    RegisterProviderPressed event,
    Emitter<RegisterState> emit,
  ) async {
    emit(const RegisterLoading());

    final result = await signInWithProvider(event.provider);

    // En el éxito solo se abrió el navegador: la sesión llega luego por
    // `authStateChanges` y el router redirige solo.
    result.fold(
      (failure) => emit(RegisterFailure(failure.message)),
      (_) => emit(const RegisterInitial()),
    );
  }
}
