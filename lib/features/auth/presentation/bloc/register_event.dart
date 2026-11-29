import 'package:equatable/equatable.dart';

import '../../domain/entities/social_provider.dart';

sealed class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object?> get props => [];
}

class RegisterSubmitted extends RegisterEvent {
  final String email;
  final String password;
  final String displayName;

  const RegisterSubmitted({
    required this.email,
    required this.password,
    this.displayName = '',
  });

  @override
  List<Object?> get props => [email, password, displayName];
}

/// La usuaria eligió crear su cuenta con un proveedor externo. En OAuth, crear
/// la cuenta y entrar son la misma operación.
class RegisterProviderPressed extends RegisterEvent {
  final SocialProvider provider;

  const RegisterProviderPressed(this.provider);

  @override
  List<Object?> get props => [provider];
}
