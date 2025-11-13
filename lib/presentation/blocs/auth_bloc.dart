import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/errors/exceptions.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../domain/entities/user_model.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final IsAuthenticatedUseCase isAuthenticatedUseCase;
  final AuthLocalDataSource localDataSource;

  AuthBloc({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.isAuthenticatedUseCase,
    required this.localDataSource,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final isAuthenticated = await isAuthenticatedUseCase.call();
      if (isAuthenticated) {
        final accessToken = await localDataSource.getAccessToken();
        emit(
          AuthAuthenticated(
            user: UserModel(
              id: 'user_id',
              email: 'user@example.com',
              name: 'User',
              createdAt: DateTime.now(),
            ),
            accessToken: accessToken ?? '',
          ),
        );
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final authEntity = await loginUseCase.call(event.email, event.password);
      await localDataSource.cacheAccessToken(authEntity.accessToken);
      await localDataSource.cacheRefreshToken(authEntity.refreshToken);

      emit(
        AuthAuthenticated(
          user: UserModel(
            id: 'user_id',
            email: event.email,
            name: 'User',
            createdAt: DateTime.now(),
          ),
          accessToken: authEntity.accessToken,
        ),
      );
    } on ServerException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await logoutUseCase.call();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
