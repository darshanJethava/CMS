import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Authentication state shared across the entire app via Provider.
/// Exposes the current user, loading flag, and error message.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  String get role => _currentUser?.role ?? '';

  /// Attempts login with email and password.
  /// Returns true on success, false on failure.
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _currentUser = await _authService.login(email, password);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logs the user out and clears all session data
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Tries to restore a session from SharedPreferences on app start
  Future<void> tryRestoreSession() async {
    _setLoading(true);
    try {
      _currentUser = await _authService.restoreSession();
    } catch (_) {
      _currentUser = null;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Clears any lingering error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

