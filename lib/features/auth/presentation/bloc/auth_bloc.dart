import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';
part 'auth_bloc.freezed.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;

  AuthBloc(this._repo) : super(const AuthState.initial()) {
    on<_CheckSession>(_onCheckSession);
    on<_Login>(_onLogin);
    on<_Logout>(_onLogout);
  }

  /// On app start: if a token exists, load the user profile directly.
  Future<void> _onCheckSession(_CheckSession event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    try {
      final token = await _repo.getSavedToken();
      if (token == null) {
        emit(const AuthState.unauthenticated());
        return;
      }
      final user = await _repo.fetchUserProfile();
      emit(AuthState.authenticated(user));
    } catch (_) {
      // Token may be expired/invalid – clear and ask to login again
      await _repo.logout();
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> _onLogin(_Login event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    try {
      await _repo.login(username: event.username, password: event.password);
      final user = await _repo.fetchUserProfile();
      emit(AuthState.authenticated(user));
    } catch (e) {
      emit(AuthState.error(_friendlyError(e)));
    }
  }

  Future<void> _onLogout(_Logout event, Emitter<AuthState> emit) async {
    print('>>> Logout triggered');
    await _repo.logout();
    emit(const AuthState.unauthenticated());
  }

  String _friendlyError(Object e) {
    return 'Login failed. Please check your credentials.';
  }
}
