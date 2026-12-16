import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required ApiClient apiClient,
    required AuthService authService,
    required StorageService storageService,
  })  : _apiClient = apiClient,
        _authService = authService,
        _storageService = storageService;

  final ApiClient _apiClient;
  final AuthService _authService;
  final StorageService _storageService;

  UserModel? _user;
  bool _isInitializing = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    _isInitializing = true;
    notifyListeners();

    try {
      final token = await _storageService.readToken();
      final cachedUser = await _storageService.readUser();

      if (token == null || token.isEmpty) {
        _user = null;
        _apiClient.setToken(null);
      } else {
        _apiClient.setToken(token);
        _user = cachedUser;
        try {
          final freshUser = await _authService.fetchCurrentUser();
          _user = freshUser;
          await _storageService.saveSession(token, freshUser);
        } on ApiException catch (e) {
          if (e.isUnauthorized) {
            await _clearAuth();
          }
          // On transient network errors, retain cached session so user can retry.
        }
      }
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(email: email, password: password);
      await _persistAuth(result);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unexpected error while signing in.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    String? fullName,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.register(
        email: email,
        password: password,
        fullName: fullName,
      );
      await _persistAuth(result);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unexpected error while creating account.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _clearAuth();
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> _persistAuth(AuthResult result) async {
    _apiClient.setToken(result.accessToken);
    _user = result.user;
    await _storageService.saveSession(result.accessToken, result.user);
  }

  Future<void> _clearAuth() async {
    _apiClient.setToken(null);
    _user = null;
    await _storageService.clearSession();
  }
}
