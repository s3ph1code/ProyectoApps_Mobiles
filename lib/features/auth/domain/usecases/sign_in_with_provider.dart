import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/social_provider.dart';
import '../repositories/auth_repository.dart';

/// Inicia el flujo OAuth con un proveedor externo (Google, Facebook). Solo
/// lanza el flujo: la sesión llega después por [AuthRepository.authStateChanges]
/// cuando el navegador devuelve el control a la app.
class SignInWithProvider implements UseCase<void, SocialProvider> {
  final AuthRepository repository;

  SignInWithProvider(this.repository);

  @override
  Future<Either<Failure, void>> call(SocialProvider params) {
    return repository.signInWithProvider(params);
  }
}
