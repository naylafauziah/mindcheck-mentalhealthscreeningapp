import '../models/user.dart';
import 'api_client.dart';

class AuthSession {
  final String token;
  final String refreshToken;
  final User user;

  const AuthSession({
    required this.token,
    required this.refreshToken,
    required this.user,
  });
}

class AuthApi {
  final ApiClient _client;

  AuthApi(this._client);

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _client.post('/api/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final json = await _client.post('/api/auth/login', {
      'email': email,
      'password': password,
    });

    final token = (json['access_token'] ?? '').toString();
    final refreshToken = (json['refresh_token'] ?? '').toString();
    final user = User.fromJson((json['user'] as Map).cast<String, dynamic>());
    return AuthSession(token: token, refreshToken: refreshToken, user: user);
  }

  /// Verify that the current access token is still valid.
  /// Returns User info on success, throws ApiException (401) if expired.
  Future<User> verifyToken() async {
    final json = await _client.get('/api/auth/verify');
    return User.fromJson((json['user'] as Map).cast<String, dynamic>());
  }

  /// Use a refresh token to get a new access token.
  /// The refresh token must be set on ApiClient before calling this.
  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    // Temporarily set the refresh token for this request
    final previousToken = _client.currentToken;
    _client.setToken(refreshToken);
    try {
      final json = await _client.post('/api/auth/refresh', {});
      return (json as Map).cast<String, dynamic>();
    } finally {
      // Restore the previous token
      _client.setToken(previousToken);
    }
  }

  /// Update user profile
  Future<User> updateProfile({
    required String name,
    required String email,
  }) async {
    final json = await _client.patch('/api/users/profile', {
      'name': name,
      'email': email,
    });
    return User.fromJson((json as Map).cast<String, dynamic>());
  }
}
