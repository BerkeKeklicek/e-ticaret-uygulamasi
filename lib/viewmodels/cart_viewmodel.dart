import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/cart_item.dart';

class CartViewModel extends ChangeNotifier {
  List<CartItem> _cartItems = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice =>
      _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  bool get isEmpty => _cartItems.isEmpty;

  CartViewModel() {
    loadCart();
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Public methods
  Future<void> loadCart() async {
    try {
      _setLoading(true);
      _setError(null);

      final prefs = await SharedPreferences.getInstance();
      final String? cartJson = prefs.getString('cartItems');

      if (cartJson != null) {
        final List<dynamic> jsonList = json.decode(cartJson);
        _cartItems = jsonList.map((json) => CartItem.fromJson(json)).toList();
      } else {
        _cartItems = [];
      }
    } catch (e) {
      _setError('Sepet yüklenirken hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addToCart(Map<String, dynamic> product) async {
    try {
      _setError(null);

      final existingIndex = _cartItems.indexWhere(
        (item) => item.id == product['id'],
      );

      if (existingIndex != -1) {
        _cartItems[existingIndex].quantity++;
      } else {
        final newItem = CartItem.fromJson(product);
        _cartItems.add(newItem);
      }

      await _saveCart();
    } catch (e) {
      _setError('Ürün sepete eklenirken hata oluştu: $e');
    }
  }

  Future<void> removeFromCart(int productId) async {
    try {
      _setError(null);

      final index = _cartItems.indexWhere((item) => item.id == productId);

      if (index != -1) {
        if (_cartItems[index].quantity > 1) {
          _cartItems[index].quantity--;
        } else {
          _cartItems.removeAt(index);
        }
      }

      await _saveCart();
    } catch (e) {
      _setError('Ürün sepetten kaldırılırken hata oluştu: $e');
    }
  }

  Future<void> removeAllFromCart(int productId) async {
    try {
      _setError(null);

      _cartItems.removeWhere((item) => item.id == productId);
      await _saveCart();
    } catch (e) {
      _setError('Ürün sepetten kaldırılırken hata oluştu: $e');
    }
  }

  Future<void> clearCart() async {
    try {
      _setError(null);

      _cartItems.clear();
      await _saveCart();
    } catch (e) {
      _setError('Sepet temizlenirken hata oluştu: $e');
    }
  }

  Future<void> incrementQuantity(int productId) async {
    try {
      _setError(null);

      final index = _cartItems.indexWhere((item) => item.id == productId);

      if (index != -1) {
        _cartItems[index].quantity++;
        await _saveCart();
      }
    } catch (e) {
      _setError('Ürün miktarı artırılırken hata oluştu: $e');
    }
  }

  Future<void> decrementQuantity(int productId) async {
    try {
      _setError(null);

      final index = _cartItems.indexWhere((item) => item.id == productId);

      if (index != -1) {
        if (_cartItems[index].quantity > 1) {
          _cartItems[index].quantity--;
          await _saveCart();
        } else {
          await removeFromCart(productId);
        }
      }
    } catch (e) {
      _setError('Ürün miktarı azaltılırken hata oluştu: $e');
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = json.encode(
      _cartItems.map((item) => item.toJson()).toList(),
    );
    await prefs.setString('cartItems', cartJson);
    notifyListeners();
  }
}
