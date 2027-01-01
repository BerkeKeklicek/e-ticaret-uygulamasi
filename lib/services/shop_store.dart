import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/order.dart';

/// One account, one snapshot. Checkout never saves the order and cart separately.
class ShopStore extends ChangeNotifier {
  ShopStore(String owner) : _key = 'shop.v1:$owner' {
    reload();
  }

  final String _key;
  List<CartItem> _cart = const [];
  List<Order> _orders = const [];
  List<CartItem> get cart => _cart;
  List<Order> get orders => _orders;
  bool loading = true;
  bool _disposed = false;
  String? error;
  bool _ready = false;
  Future<void> _tail = Future.value();

  void _publish() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> _enqueue(Future<void> Function() task) {
    final result = _tail.then((_) async {
      try {
        await task();
        error = null;
        return true;
      } catch (_) {
        error = 'Sepet veya sipariş işlemi tamamlanamadı. Tekrar deneyin.';
        return false;
      } finally {
        loading = false;
        _publish();
      }
    });
    _tail = result.then<void>((_) {});
    return result;
  }

  Future<bool> reload() => _enqueue(() async {
    _ready = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final data = jsonDecode(prefs.getString(_key) ?? '{}') as Map;
    final cart = (data['cart'] as List? ?? []).map((e) => CartItem.fromJson(e));
    final orders = (data['orders'] as List? ?? []).map(
      (e) => Order.fromJson(e),
    );
    final items = List<CartItem>.unmodifiable(cart);
    _orders = List<Order>.unmodifiable(orders);
    _cart = items;
    _ready = true;
  });

  @protected
  Future<bool> write(String data) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(_key, data);
  }

  Future<void> _commit(List<CartItem> items, List<Order> history) async {
    if (!_ready) throw StateError('Kayıt yüklenemedi');
    final data = jsonEncode({'cart': items, 'orders': history});
    if (!await write(data)) throw StateError('Kayıt başarısız');
    _cart = List.unmodifiable(items);
    _orders = List.unmodifiable(history);
  }

  Future<bool> editCart(void Function(List<CartItem>) edit) =>
      _enqueue(() async {
        final next = [..._cart];
        edit(next);
        await _commit(next, _orders);
      });

  Future<bool> checkout({
    required List<CartItem> expected,
    required double total,
    required String address,
    required String method,
  }) => _enqueue(() async {
    if (_cart.isEmpty ||
        !listEquals(_cart, expected) ||
        !total.isFinite ||
        total < 0 ||
        address.trim().isEmpty) {
      throw StateError('Geçersiz sipariş');
    }
    final now = DateTime.now();
    final order = Order(
      id: now.microsecondsSinceEpoch.toString(),
      items: List.unmodifiable(_cart),
      totalAmount: total,
      status: 'Beklemede',
      orderDate: now,
      shippingAddress: address.trim(),
      paymentMethod: method,
    );
    await _commit([], [order, ..._orders]);
  });

  Future<bool> changeStatus(String id, String status) => _enqueue(() async {
    final next = [..._orders];
    final index = next.indexWhere((o) => o.id == id);
    if (index < 0) throw StateError('Sipariş bulunamadı');
    next[index] = Order.fromJson({...next[index].toJson(), 'status': status});
    await _commit(_cart, next);
  });

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

abstract class ShopViewModel extends ChangeNotifier {
  ShopViewModel(this.store) {
    store.addListener(notifyListeners);
  }
  final ShopStore store;
  bool get isLoading => store.loading;
  String? get error => store.error;

  @override
  void dispose() {
    store.removeListener(notifyListeners);
    super.dispose();
  }
}
