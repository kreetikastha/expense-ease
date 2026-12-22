import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider with ChangeNotifier {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _keyActiveEmail = 'expense_ease_active_email';
  static const String _keyIsLoggedIn = 'expense_ease_is_logged_in';

  bool _isAuthenticated = false;
  bool _isLoading = true;
  String _userName = '';
  String _userEmail = '';

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String get userName => _userName;
  String get userEmail => _userEmail;

  AuthProvider() {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final activeEmail = await _storage.read(key: _keyActiveEmail);
      final isLoggedInStr = await _storage.read(key: _keyIsLoggedIn);

      if (activeEmail != null && activeEmail.isNotEmpty && isLoggedInStr == 'true') {
        final savedName = await _storage.read(key: 'user_name_$activeEmail');
        _userEmail = activeEmail;
        _userName = savedName ?? 'User';
        _isAuthenticated = true;
      } else {
        _isAuthenticated = false;
      }
    } catch (e) {
      debugPrint('Error checking auth status: $e');
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registers a new user account locally in secure storage
  Future<String?> register(String name, String email, String password) async {
    final formattedEmail = email.trim().toLowerCase();
    try {
      final existingPass = await _storage.read(key: 'user_pass_$formattedEmail');
      if (existingPass != null) {
        return 'An account with this email already exists. Please Sign In.';
      }

      await _storage.write(key: 'user_name_$formattedEmail', value: name.trim());
      await _storage.write(key: 'user_pass_$formattedEmail', value: password);
      await _storage.write(key: _keyActiveEmail, value: formattedEmail);
      await _storage.write(key: _keyIsLoggedIn, value: 'true');

      _userName = name.trim();
      _userEmail = formattedEmail;
      _isAuthenticated = true;
      notifyListeners();
      return null; // Null means success
    } catch (e) {
      debugPrint('Error registering user: $e');
      return 'Failed to register account. Please try again.';
    }
  }

  /// Authenticates user and returns null on success, or an error message string on failure
  Future<String?> login(String email, String password) async {
    final formattedEmail = email.trim().toLowerCase();
    try {
      final savedPass = await _storage.read(key: 'user_pass_$formattedEmail');
      final savedName = await _storage.read(key: 'user_name_$formattedEmail');

      if (savedPass == null) {
        return 'No account found with this email. Please tap "Sign Up" below to register.';
      }

      if (savedPass != password) {
        return 'Incorrect password. Note: Passwords are case-sensitive.';
      }

      // Login Successful
      await _storage.write(key: _keyActiveEmail, value: formattedEmail);
      await _storage.write(key: _keyIsLoggedIn, value: 'true');

      _userName = savedName ?? 'User';
      _userEmail = formattedEmail;
      _isAuthenticated = true;
      notifyListeners();
      return null; // Null means success
    } catch (e) {
      debugPrint('Error logging in user: $e');
      return 'An error occurred during sign in. Please try again.';
    }
  }

  Future<void> logout() async {
    try {
      await _storage.write(key: _keyIsLoggedIn, value: 'false');
      _isAuthenticated = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error logging out: $e');
    }
  }
}
