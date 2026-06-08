import 'package:flutter/foundation.dart';

import '../core/error_message_helper.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/api_exception.dart';
import '../services/auth_api.dart';
import '../services/token_storage.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient _client;
  final AuthApi _authApi;
  final TokenStorage _storage;

  AuthProvider(this._client, this._authApi, this._storage);

  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Auto-login flow saat aplikasi dibuka:
  /// 1. Cek token lokal
  /// 2. Verify token ke server
  /// 3. Jika 401 → coba refresh token
  /// 4. Jika refresh gagal → force logout
  Future<void> tryAutoLogin() async {
    _setLoading(true);
    try {
      final savedToken = await _storage.getToken();
      final userJson = await _storage.getUserSnapshot();

      // Tidak ada token tersimpan → belum login
      if (savedToken == null || savedToken.isEmpty || userJson == null) {
        return;
      }

      // Set token untuk request
      _client.setToken(savedToken);
      _token = savedToken;
      _user = User.fromJson(userJson);

      // Verify token ke server
      try {
        final verifiedUser = await _authApi.verifyToken();
        _user = verifiedUser;
        notifyListeners();
      } on ApiException catch (e) {
        if (e.statusCode == 401 || e.statusCode == 422) {
          // Token expired → coba refresh
          final refreshed = await _tryRefreshToken();
          if (!refreshed) {
            // Refresh gagal → force logout
            await _forceLogout();
          }
        } else {
          // Error lain (server down, dll) — tetap gunakan data lokal
          // agar user tidak ter-logout karena masalah koneksi
          notifyListeners();
        }
      } catch (_) {
        // Network error — tetap gunakan data lokal
        notifyListeners();
      }
    } finally {
      _setLoading(false);
    }
  }

  /// Coba refresh access token menggunakan refresh token.
  /// Returns true jika berhasil, false jika gagal.
  Future<bool> _tryRefreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return false;

      final result = await _authApi.refreshToken(refreshToken);
      final newAccessToken = (result['access_token'] ?? '').toString();

      if (newAccessToken.isEmpty) return false;

      // Update token
      _token = newAccessToken;
      _client.setToken(_token);
      await _storage.updateAccessToken(newAccessToken);

      // Update user info jika tersedia
      if (result['user'] != null) {
        _user = User.fromJson((result['user'] as Map).cast<String, dynamic>());
      }

      notifyListeners();
      return true;
    } on ApiException catch (e) {
      // 401/422 berarti refresh token juga expired
      if (e.statusCode == 401 || e.statusCode == 422) return false;
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _clearError();
    _setLoading(true);
    try {
      await _authApi.register(name: name, email: email, password: password);
    } catch (e) {
      _errorMessage = friendlyErrorMessage(
        e,
        fallback: 'Pendaftaran belum berhasil. Coba lagi nanti.',
      );
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _clearError();
    _setLoading(true);
    try {
      final session = await _authApi.login(email: email, password: password);
      _token = session.token;
      _user = session.user;
      _client.setToken(_token);
      await _storage.saveSession(
        token: _token!,
        refreshToken: session.refreshToken,
        userId: _user!.userId,
        userName: _user!.name,
        userEmail: _user!.email,
      );
      notifyListeners();
    } catch (e) {
      _errorMessage = friendlyErrorMessage(
        e,
        fallback: 'Masuk gagal. Periksa email dan password kamu.',
      );
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    _clearError();
    _setLoading(true);
    try {
      final updatedUser =
          await _authApi.updateProfile(name: name, email: email);
      _user = updatedUser;

      if (_token != null && _token!.isNotEmpty) {
        final refreshToken = await _storage.getRefreshToken();
        await _storage.saveSession(
          token: _token!,
          refreshToken: refreshToken ?? '',
          userId: _user!.userId,
          userName: _user!.name,
          userEmail: _user!.email,
        );
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = friendlyErrorMessage(
        e,
        fallback: 'Profil belum bisa diperbarui. Coba lagi nanti.',
      );
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    _client.setToken(null);
    await _storage.clear();
    notifyListeners();
  }

  /// Force logout — dipanggil saat token & refresh token keduanya expired.
  Future<void> _forceLogout() async {
    _token = null;
    _user = null;
    _client.setToken(null);
    await _storage.clear();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
