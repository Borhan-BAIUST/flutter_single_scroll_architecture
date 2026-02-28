part of 'auth_bloc.dart';

// initial         → app started, session not checked yet
// loading         → checking session / logging in / logging out
// authenticated   → login success; carries UserModel
// unauthenticated → not logged in
// error           → something went wrong; carries message
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated(UserModel user) = _Authenticated;
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.error(String message) = _Error;
}
