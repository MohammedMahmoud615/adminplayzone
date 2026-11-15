part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object> get props => [];
}

final class LoginSubmitted extends LoginEvent {
  final LoginEntity loginEntity;

  const LoginSubmitted({
    required this.loginEntity,
  });

  @override
  List<Object> get props => [loginEntity];
}