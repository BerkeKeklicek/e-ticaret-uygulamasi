import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class AuthViewModel extends ChangeNotifier {
  final UserService _userService = UserService();
  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isLoggedIn = false;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _isLoggedIn;

  AuthViewModel() {
    checkLoginStatus();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      _currentUser = User.fromJson(
        Map<String, dynamic>.from(await _userService.decodeUser(userJson)),
      );
      _isLoggedIn = true;
    } else {
      _currentUser = null;
      _isLoggedIn = false;
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await _userService.login(email, password);
      if (user != null) {
        _currentUser = user;
        _isLoggedIn = true;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', await _userService.encodeUser(user));
      } else {
        _setError('Giriş başarısız.');
      }
    } catch (e) {
      _setError('Giriş sırasında hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(String name, String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await _userService.register(name, email, password);
      if (user != null) {
        _currentUser = user;
        _isLoggedIn = true;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', await _userService.encodeUser(user));
      } else {
        _setError('Kayıt başarısız.');
      }
    } catch (e) {
      _setError('Kayıt sırasında hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user');
      _currentUser = null;
      _isLoggedIn = false;
    } catch (e) {
      _setError('Çıkış sırasında hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }
}
