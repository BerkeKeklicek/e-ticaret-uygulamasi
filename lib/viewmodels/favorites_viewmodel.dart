import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product.dart';

class FavoritesViewModel extends ChangeNotifier {
  List<Product> _favorites = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Product> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _favorites.isEmpty;
  int get count => _favorites.length;

  FavoritesViewModel() {
    loadFavorites();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    _setLoading(true);
    _setError(null);
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? favoritesJson = prefs.getString('favorites');

      if (favoritesJson != null) {
        final List<dynamic> jsonList = json.decode(favoritesJson);
        _favorites = jsonList.map((json) => Product.fromJson(json)).toList();
      } else {
        _favorites = [];
      }
    } catch (e) {
      _setError('Favoriler yüklenirken hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addToFavorites(Product product) async {
    try {
      _setError(null);

      if (!_favorites.any((item) => item.id == product.id)) {
        final favoriteProduct = product.copyWith(isFavorite: true);
        _favorites.add(favoriteProduct);
        await _saveFavorites();
      }
    } catch (e) {
      _setError('Favorilere eklenirken hata oluştu: $e');
    }
  }

  Future<void> removeFromFavorites(int productId) async {
    try {
      _setError(null);

      _favorites.removeWhere((item) => item.id == productId);
      await _saveFavorites();
    } catch (e) {
      _setError('Favorilerden kaldırılırken hata oluştu: $e');
    }
  }

  Future<void> clearFavorites() async {
    try {
      _setError(null);

      _favorites.clear();
      await _saveFavorites();
    } catch (e) {
      _setError('Favoriler temizlenirken hata oluştu: $e');
    }
  }

  bool isFavorite(int productId) {
    return _favorites.any((item) => item.id == productId);
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = json.encode(
      _favorites.map((item) => item.toJson()).toList(),
    );
    await prefs.setString('favorites', favoritesJson);
    notifyListeners();
  }
}
