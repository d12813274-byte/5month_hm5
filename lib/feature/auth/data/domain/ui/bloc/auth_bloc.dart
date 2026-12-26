import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/ui/bloc/auth_event.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/ui/bloc/auth_state.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/usecase/login_use_case.dart';
import 'package:injectable/injectable.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.loginUseCase}) : super(const AuthInitial()) {
    on<LoginEvent>(_loginEvent);
  }

  final LoginUseCase loginUseCase;

  FutureOr<void> _loginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final result = await loginUseCase.call(event.login, event.password);
      if (result) {
        emit(const AuthSuccess(true));
        return;
      }
      emit(const AuthFailure("Авторизация не пройдена"));
    } catch (e) {
      emit(AuthFailure("Авторизация не пройдена ${e.toString()}"));
    }
  }
}
