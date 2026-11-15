import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/auth/domain/entities/login_entity.dart';
import 'package:adminplayzone/features/auth/domain/use_cases/login_user_case.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUserCase loginUserCase;

  LoginBloc({
    required this.loginUserCase,
  }) : super(LoginInitial()) {
    on<LoginSubmitted>(_login);
  }

  Future<void> _login(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());

    final result = await loginUserCase(event.loginEntity);

    result.fold(
      (failure) {
        if (failure is NoInternetFailure) {
          emit(LoginNoInternet());
        } else {
          emit(
            LoginError(
              message: failure.message,
            ),
          );
        }
      },
      (success) {
        emit(Loginloaded());
      },
    );
  }
}