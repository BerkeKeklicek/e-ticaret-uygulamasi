import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class ProfileViewModel extends ChangeNotifier {
  final UserService _userService = UserService();
  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isEditing = false;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEditing => _isEditing;

  ProfileViewModel() {
    loadUserProfile();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void setEditing(bool editing) {
    _isEditing = editing;
    notifyListeners();
  }

  Future<void> loadUserProfile() async {
    _setLoading(true);
    _setError(null);
    try {
      final loggedInUser = await _userService.getLoggedInUser();
      if (loggedInUser != null) {
        _currentUser = await _userService.getUserProfile(loggedInUser);
      }
    } catch (e) {
      _setError('Profil yüklenirken hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? address,
    String? profileImage,
  }) async {
    if (_currentUser == null) return;

    _setLoading(true);
    _setError(null);
    try {
      final updatedUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        phone: phone ?? _currentUser!.phone,
        address: address ?? _currentUser!.address,
        profileImage: profileImage ?? _currentUser!.profileImage,
      );

      await _userService.saveUserProfile(updatedUser);
      _currentUser = updatedUser;
      _isEditing = false;
    } catch (e) {
      _setError('Profil güncellenirken hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updatePassword(
    String currentPassword,
    String newPassword,
  ) async {
    if (_currentUser == null) return;

    _setLoading(true);
    _setError(null);
    try {
      final success = await _userService.updatePassword(
        _currentUser!.email,
        newPassword,
      );
      if (!success) {
        _setError('Şifre güncellenemedi. Mevcut şifrenizi kontrol edin.');
      }
    } catch (e) {
      _setError('Şifre güncellenirken hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _userService.logout();
      _currentUser = null;
    } catch (e) {
      _setError('Çıkış yapılırken hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _setError(null);
  }
}
