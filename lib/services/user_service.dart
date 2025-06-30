import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class UserService {
  static const String _userListKey = 'users';
  static const String _loggedInUserKey = 'logged_in_user';

  Future<User?> register(String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = prefs.getStringList(_userListKey) ?? [];
    final emailKey = email.toLowerCase();

    if (users.any((u) => u.split('|')[0] == emailKey)) {
      return null; // Kullanıcı zaten var
    }

    users.add('$emailKey|$password');
    await prefs.setStringList(_userListKey, users);
    await prefs.setBool('isGuest', false);

    final user = User(name: name, email: emailKey);

    await saveUserProfile(user);
    return user;
  }

  Future<User?> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = prefs.getStringList(_userListKey) ?? [];
    final emailKey = email.toLowerCase();

    final user = users.firstWhere(
      (u) => u.split('|')[0] == emailKey && u.split('|')[1] == password,
      orElse: () => '',
    );

    if (user.isNotEmpty) {
      await prefs.setString(_loggedInUserKey, emailKey);
      await prefs.setBool('isGuest', false);

      final userProfile = await getUserProfile(emailKey);
      return userProfile;
    }
    return null;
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
    return prefs.getString(_loggedInUserKey);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInUserKey);
    await prefs.remove('isGuest');
  }

  Future<bool> updatePassword(String email, String newPassword) async {
    final prefs = await SharedPreferences.getInstance();
    final users = prefs.getStringList(_userListKey) ?? [];
    final emailKey = email.toLowerCase();
    final index = users.indexWhere((u) => u.split('|')[0] == emailKey);

    if (index != -1) {
      users[index] = '$emailKey|$newPassword';
      await prefs.setStringList(_userListKey, users);
      return true;
    }
    return false;
  }

  Future<String> encodeUser(User user) async {
    return json.encode(user.toJson());
  }

  Future<Map<String, dynamic>> decodeUser(String userJson) async {
    return json.decode(userJson);
  }
}
