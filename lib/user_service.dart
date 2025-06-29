import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static const String _userListKey = 'users';
  static const String _loggedInUserKey = 'logged_in_user';

  Future<bool> registerUser(
    String email,
    String password, {
    Map<String, String>? profile,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = prefs.getStringList(_userListKey) ?? [];
    final emailKey = email.toLowerCase();
    if (users.any((u) => u.split('|')[0] == emailKey)) {
      return false;
    }
    users.add('$emailKey|$password');
    await prefs.setStringList(_userListKey, users);
    await prefs.setBool('isGuest', false);
    if (profile != null) {
      await saveUserProfile(emailKey, profile);
    }
    return true;
  }

  Future<bool> loginUser(String email, String password) async {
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
      await _loadUserProfileToPrefs(emailKey);
      return true;
    }
    return false;
  }

  Future<void> _loadUserProfileToPrefs(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final profile = await getUserProfile(email);
    if (profile != null) {
      await prefs.setString('name', profile['name'] ?? '');
      await prefs.setString('surname', profile['surname'] ?? '');
      await prefs.setString('email', email);
      await prefs.setString('phone', profile['phone'] ?? '');
      if (profile['dob'] != null && profile['dob']!.isNotEmpty) {
        await prefs.setString('dob', profile['dob']!);
      } else {
        await prefs.remove('dob');
      }
    }
  }

  Future<void> saveUserProfile(
    String email,
    Map<String, String> profile,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final emailKey = email.toLowerCase();
    await prefs.setString('profile_${emailKey}_name', profile['name'] ?? '');
    await prefs.setString(
      'profile_${emailKey}_surname',
      profile['surname'] ?? '',
    );
    await prefs.setString('profile_${emailKey}_email', emailKey);
    await prefs.setString('profile_${emailKey}_phone', profile['phone'] ?? '');
    if (profile['dob'] != null && profile['dob']!.isNotEmpty) {
      await prefs.setString('profile_${emailKey}_dob', profile['dob']!);
    } else {
      await prefs.remove('profile_${emailKey}_dob');
    }
    await prefs.setString('name', profile['name'] ?? '');
    await prefs.setString('surname', profile['surname'] ?? '');
    await prefs.setString('email', emailKey);
    await prefs.setString('phone', profile['phone'] ?? '');
    if (profile['dob'] != null && profile['dob']!.isNotEmpty) {
      await prefs.setString('dob', profile['dob']!);
    } else {
      await prefs.remove('dob');
    }
  }

  Future<Map<String, String>?> getUserProfile(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final emailKey = email.toLowerCase();
    return {
      'name': prefs.getString('profile_${emailKey}_name') ?? '',
      'surname': prefs.getString('profile_${emailKey}_surname') ?? '',
      'email': prefs.getString('profile_${emailKey}_email') ?? emailKey,
      'phone': prefs.getString('profile_${emailKey}_phone') ?? '',
      'dob': prefs.getString('profile_${emailKey}_dob') ?? '',
    };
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

  Future<List<String>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_userListKey) ?? [];
  }
}
