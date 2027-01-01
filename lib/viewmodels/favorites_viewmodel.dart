import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel(String owner) : _key = 'favorites.v1:$owner' {
    loadFavorites();
  }

  final String _key;
  List<Product> _favorites = const [];
  bool _disposed = false;
  bool _loading = true;
  bool _ready = false;
  String? _error;
  Future<void> _pending = Future.value();

  List<Product> get favorites => _favorites;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isEmpty => _favorites.isEmpty;
  int get count => _favorites.length;

  bool isFavorite(int id) => _favorites.any((item) => item.id == id);

  Future<void> _queue(Future<void> Function(SharedPreferences) task) {
    return _pending = _pending.then((_) async {
      try {
        await task(await SharedPreferences.getInstance());
        _error = null;
      } catch (_) {
        _error = 'Favoriler güncellenemedi. Tekrar deneyin.';
      } finally {
        _loading = false;
        if (!_disposed) notifyListeners();
      }
    });
  }

  Future<void> loadFavorites() => _queue((prefs) async {
    _ready = false;
    await prefs.reload();
    final data = jsonDecode(prefs.getString(_key) ?? '[]') as List;
    _favorites = List.unmodifiable(data.map((e) => Product.fromJson(e)));
    _ready = true;
  });

  Future<void> _save(void Function(List<Product>) change) =>
      _queue((prefs) async {
        if (!_ready) throw StateError('Favoriler yüklenemedi.');
        final next = [..._favorites];
        change(next);
        if (!await prefs.setString(_key, jsonEncode(next))) {
          throw StateError('Kayıt başarısız.');
        }
        _favorites = List.unmodifiable(next);
      });

  Future<void> addToFavorites(Product product) => _save((next) {
    if (!isFavorite(product.id)) next.add(product.copyWith(isFavorite: true));
  });

  Future<void> removeFromFavorites(int productId) =>
      _save((next) => next.removeWhere((item) => item.id == productId));

  Future<void> clearFavorites() => _save((next) => next.clear());

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
