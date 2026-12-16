import '../models/user.dart';
import 'api_client.dart';

class AuthService {
  const AuthService(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthResult> register({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await _apiClient.post(
      '/auth/register',
      body: {
        'email': email.trim(),
        'password': password,
        if (fullName != null && fullName.trim().isNotEmpty)
          'full_name': fullName.trim(),
      },
    );
    return AuthResult.fromJson(response as Map<String, dynamic>);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/auth/login',
      body: {
        'email': email.trim(),
        'password': password,
      },
    );
    return AuthResult.fromJson(response as Map<String, dynamic>);
  }

  Future<UserModel> fetchCurrentUser() async {
    final response = await _apiClient.get('/auth/me');
    return UserModel.fromJson(response as Map<String, dynamic>);
  }
}
