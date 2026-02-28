import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/api_client.dart';
import '../models/user_model.dart';

class AuthRepository {
  final _client = ApiClient();

  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'auth_user_id';

  /// Login with username/password. Returns the JWT token on success.
  /// Fakestore test credentials: username=mor_2314, password=83r5^_
  Future<String> login({
    required String username,
    required String password,
  }) async {
    final response = await _client.dio.post(
      '/auth/login',
      data: {'username': username, 'password': password},
    );
    final token = response.data['token'] as String;
    // Persist token and a fixed user id (Fakestore always returns user 1)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setInt(_userIdKey, 1);
    return token;
  }

  Future<String?> getSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }
  Future<UserModel> fetchUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_userIdKey) ?? 1;
    final response = await _client.dio.get('/users/$userId');
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
  }
}
