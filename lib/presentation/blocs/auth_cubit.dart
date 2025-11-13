import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_model.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;

  AuthCubit(this.loginUseCase) : super(const AuthInitial());

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    try {
      final authEntity = await loginUseCase(email, password);
      emit(
        AuthAuthenticated(
          user: UserModel(
            id: 'user_id',
            email: email,
            name: 'User',
            createdAt: DateTime.now(),
          ),
          accessToken: authEntity.accessToken,
        ),
      );
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    emit(const AuthLoading());
    try {
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}

