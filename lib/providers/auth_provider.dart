import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider with ChangeNotifier {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _keyName = 'expense_ease_user_name';
  static const String _keyEmail = 'expense_ease_user_email';
  static const String _keyPassword = 'expense_ease_user_password';
  static const String _keyIsLoggedIn = 'expense_ease_is_logged_in';

  bool _isAuthenticated = false;
  bool _isLoading = true;
  bool _isRegistered = false;
  String _userName = '';
  String _userEmail = '';

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  bool get isRegistered => _isRegistered;
  String get userName => _userName;
  String get userEmail => _userEmail;

  AuthProvider() {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final savedEmail = await _storage.read(key: _keyEmail);
      final savedPassword = await _storage.read(key: _keyPassword);
      final savedName = await _storage.read(key: _keyName);
      final isLoggedInStr = await _storage.read(key: _keyIsLoggedIn);

      _isRegistered = savedEmail != null && savedPassword != null;
      _userName = savedName ?? 'User';
      _userEmail = savedEmail ?? '';
      _isAuthenticated = isLoggedInStr == 'true' && _isRegistered;
    } catch (e) {
      debugPrint('Error checking auth status: $e');
      _isAuthenticated = false;
      _isRegistered = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      await _storage.write(key: _keyName, value: name.trim());
      await _storage.write(key: _keyEmail, value: email.trim().toLowerCase());
      await _storage.write(key: _keyPassword, value: password);
      await _storage.write(key: _keyIsLoggedIn, value: 'true');

      _userName = name.trim();
      _userEmail = email.trim().toLowerCase();
      _isRegistered = true;
      _isAuthenticated = true;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error registering user: $e');
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final savedEmail = await _storage.read(key: _keyEmail);
      final savedPassword = await _storage.read(key: _keyPassword);
      final savedName = await _storage.read(key: _keyName);

      if (savedEmail == email.trim().toLowerCase() && savedPassword == password) {
        await _storage.write(key: _keyIsLoggedIn, value: 'true');
        _userName = savedName ?? 'User';
        _userEmail = savedEmail ?? '';
        _isAuthenticated = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error logging in user: $e');
      return false;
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
