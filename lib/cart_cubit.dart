import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CartState {
  final int itemCount;
  final List<Map<String, dynamic>> items;
  CartState({required this.itemCount, required this.items});
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState(itemCount: 0, items: [])) {
    loadCart();
  }

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartJson = prefs.getString('cartItems');
    List<Map<String, dynamic>> cartItems = [];
    int count = 0;
    if (cartJson != null) {
      cartItems =
          (json.decode(cartJson) as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
      for (var item in cartItems) {
        if (item.containsKey('quantity')) {
          count += (item['quantity'] as int);
        }
      }
    }
    emit(CartState(itemCount: count, items: cartItems));
  }

  Future<void> addToCart(Map<String, dynamic> product) async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartJson = prefs.getString('cartItems');
    List<Map<String, dynamic>> cartItems = [];
    if (cartJson != null) {
      cartItems =
          (json.decode(cartJson) as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
    }
    final index = cartItems.indexWhere((item) => item['id'] == product['id']);
    if (index != -1) {
      cartItems[index]['quantity'] = (cartItems[index]['quantity'] as int) + 1;
    } else {
      final newProduct = Map<String, dynamic>.from(product);
      newProduct['quantity'] = 1;
      cartItems.add(newProduct);
    }
    await prefs.setString('cartItems', json.encode(cartItems));
    await loadCart();
  }

  Future<void> removeFromCart(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartJson = prefs.getString('cartItems');
    List<Map<String, dynamic>> cartItems = [];
    if (cartJson != null) {
      cartItems =
          (json.decode(cartJson) as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
    }
    final index = cartItems.indexWhere((item) => item['id'] == productId);
    if (index != -1) {
      if ((cartItems[index]['quantity'] ?? 1) > 1) {
        cartItems[index]['quantity'] =
            (cartItems[index]['quantity'] as int) - 1;
      } else {
        cartItems.removeAt(index);
      }
    }
    await prefs.setString('cartItems', json.encode(cartItems));
    await loadCart();
  }

  Future<void> removeAllFromCart(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartJson = prefs.getString('cartItems');
    List<Map<String, dynamic>> cartItems = [];
    if (cartJson != null) {
      cartItems =
          (json.decode(cartJson) as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
    }
    cartItems.removeWhere((item) => item['id'] == productId);
    await prefs.setString('cartItems', json.encode(cartItems));
    await loadCart();
  }

  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cartItems', json.encode([]));
    await loadCart();
  }
}
