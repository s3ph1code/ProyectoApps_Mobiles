import 'package:equatable/equatable.dart';

import '../../domain/entities/social_provider.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

/// La usuaria pulsó un botón de inicio de sesión social (Google, Facebook).
class LoginProviderPressed extends LoginEvent {
  final SocialProvider provider;

  const LoginProviderPressed(this.provider);

  @override
  List<Object?> get props => [provider];
}

class LoginSubmitted extends LoginEvent {
  final String email;
  final String password;

  const LoginSubmitted({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}
