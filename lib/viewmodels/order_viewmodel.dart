import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/order.dart';
import '../models/cart_item.dart';

class OrderViewModel extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _orders.isEmpty;
  int get count => _orders.length;

  OrderViewModel() {
    loadOrders();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> loadOrders() async {
    _setLoading(true);
    _setError(null);
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? ordersJson = prefs.getString('orders');

      if (ordersJson != null) {
        final List<dynamic> jsonList = json.decode(ordersJson);
        _orders = jsonList.map((json) => Order.fromJson(json)).toList();
        // Siparişleri tarihe göre sırala (en yeni önce)
        _orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      } else {
        _orders = [];
      }
    } catch (e) {
      _setError('Siparişler yüklenirken hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createOrder({
    required List<CartItem> items,
    required double totalAmount,
    required String shippingAddress,
    required String paymentMethod,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final order = Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        items: items,
        totalAmount: totalAmount,
        status: 'Beklemede',
        orderDate: DateTime.now(),
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
      );

      _orders.add(order);
      await _saveOrders();
    } catch (e) {
      _setError('Sipariş oluşturulurken hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    _setLoading(true);
    _setError(null);
    try {
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex != -1) {
        final updatedOrder = Order(
          id: _orders[orderIndex].id,
          items: _orders[orderIndex].items,
          totalAmount: _orders[orderIndex].totalAmount,
          status: newStatus,
          orderDate: _orders[orderIndex].orderDate,
          shippingAddress: _orders[orderIndex].shippingAddress,
          paymentMethod: _orders[orderIndex].paymentMethod,
        );

        _orders[orderIndex] = updatedOrder;
        await _saveOrders();
      }
    } catch (e) {
      _setError('Sipariş durumu güncellenirken hata oluştu: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, 'İptal Edildi');
  }

  Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  List<Order> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  Future<void> _saveOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = json.encode(
      _orders.map((order) => order.toJson()).toList(),
    );
    await prefs.setString('orders', ordersJson);
    notifyListeners();
  }

  void clearError() {
    _setError(null);
  }
}
