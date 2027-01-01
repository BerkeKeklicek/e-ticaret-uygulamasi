import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'local_password.dart';

class UserService {
  static const _accounts = 'accounts.v1';
  static const _session = 'logged_in_user';

  Map<String, String> _read(SharedPreferences prefs) =>
      Map<String, String>.from(jsonDecode(prefs.getString(_accounts) ?? '{}'));

  Future<void> _save(SharedPreferences prefs, Map<String, String> data) async {
    if (!await prefs.setString(_accounts, jsonEncode(data))) {
      throw StateError('Hesap kaydedilemedi.');
    }
  }

  // Called before showing the login form. A retry keeps already migrated users.
  Future<void> migrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('users')) {
      final accounts = _read(prefs);
      for (final row in prefs.getStringList('users')!) {
        final split = row.indexOf('|');
        if (split < 1) throw const FormatException('Geçersiz hesap kaydı');
        final email = row.substring(0, split).toLowerCase();
        accounts[email] ??= await LocalPassword.encode(
          row.substring(split + 1),
        );
      }
      await _save(prefs, accounts);
      if (!await prefs.remove('users')) {
        throw StateError('Taşıma tamamlanamadı.');
      }
    }
    for (final key in ['user', 'isLoggedIn']) {
      if (prefs.containsKey(key)) await prefs.remove(key);
    }
  }

  Future<User?> register(String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = _read(prefs);
    final key = email.trim().toLowerCase();
    if (key.isEmpty || password.isEmpty || accounts.containsKey(key)) {
      return null;
    }
    final user = User(name: name, email: key);
    accounts[key] = await LocalPassword.encode(password);
    await saveUserProfile(user);
    await _save(prefs, accounts);
    return user;
  }

  Future<User?> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final key = email.trim().toLowerCase();
    final encoded = _read(prefs)[key];
    if (encoded == null || !await LocalPassword.matches(password, encoded)) {
      return null;
    }
    final profile = await getUserProfile(key);
    if (profile == null) return null;
    await prefs.remove('isGuest');
    if (!await prefs.setString(_session, key)) {
      throw StateError('Oturum açılamadı.');
    }
    return profile;
  }

  Future<void> saveUserProfile(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final emailKey = user.email.toLowerCase();

    await prefs.setString('profile_${emailKey}_name', user.name);
    await prefs.setString('profile_${emailKey}_email', emailKey);
    await prefs.setString('profile_${emailKey}_phone', user.phone ?? '');
    await prefs.setString('profile_${emailKey}_address', user.address ?? '');
    await prefs.setString('profile_${emailKey}_image', user.profileImage ?? '');
  }

  Future<User?> getUserProfile(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final emailKey = email.toLowerCase();

    final name = prefs.getString('profile_${emailKey}_name');
    if (name == null) return null;

    return User(
      name: name,
      email: prefs.getString('profile_${emailKey}_email') ?? emailKey,
      phone: prefs.getString('profile_${emailKey}_phone'),
      address: prefs.getString('profile_${emailKey}_address'),
      profileImage: prefs.getString('profile_${emailKey}_image'),
    );
  }

  Future<String?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString(_session);
    return _read(prefs).containsKey(key) ? key : null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in [_session, 'isGuest']) {
      if (prefs.containsKey(key) && !await prefs.remove(key)) {
        throw StateError('Oturum kapatılamadı.');
      }
    }
  }

  Future<bool> updatePassword(
    String email,
    String currentPassword,
    String newPassword,
  ) async {
    final key = email.trim().toLowerCase();
    if (newPassword.isEmpty || await getLoggedInUser() != key) return false;
    final prefs = await SharedPreferences.getInstance();
    final accounts = _read(prefs);
    final encoded = accounts[key];
    if (encoded == null ||
        !await LocalPassword.matches(currentPassword, encoded)) {
      return false;
    }
    accounts[key] = await LocalPassword.encode(newPassword);
    await _save(prefs, accounts);
    return true;
  }
}
