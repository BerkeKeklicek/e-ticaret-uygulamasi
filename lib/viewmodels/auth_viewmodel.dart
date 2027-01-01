import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class AuthViewModel extends ChangeNotifier {
  final UserService _service = UserService();
  User? _user;
  bool _guest = false;
  bool _busy = false;
  String? _error;

  User? get currentUser => _user;
  bool get isLoading => _busy;
  bool get isLoggedIn => _user != null;
  String? get error => _error;
  String? get owner =>
      _user == null ? (_guest ? 'guest' : null) : 'account:${_user!.email}';

  Future<void> restore() async {
    await _service.migrate();
    final key = await _service.getLoggedInUser();
    _user = key == null ? null : await _service.getUserProfile(key);
    final prefs = await SharedPreferences.getInstance();
    _guest = _user == null && (prefs.getBool('isGuest') ?? false);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } catch (_) {
      _error = 'İşlem tamamlanamadı. Lütfen tekrar deneyin.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) => _run(() async {
    final user = await _service.login(email, password);
    if (user == null) {
      _error = 'E-posta veya şifre hatalı.';
      return;
    }
    _user = user;
    _guest = false;
  });

  Future<void> register(String name, String email, String password) =>
      _run(() async {
        if (await _service.register(name, email, password) == null) {
          _error = 'Kayıt yapılamadı. E-posta adresini kontrol edin.';
        }
      });

  Future<void> enterGuest() => _run(() async {
    await _service.logout();
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool('isGuest', true)) throw StateError('Misafir');
    _user = null;
    _guest = true;
  });

  Future<void> logout() => _run(() async {
    await _service.logout();
    _user = null;
    _guest = false;
  });
}
