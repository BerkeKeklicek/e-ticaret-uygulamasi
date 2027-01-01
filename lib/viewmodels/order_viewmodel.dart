import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/shop_store.dart';

class OrderViewModel extends ShopViewModel {
  OrderViewModel(super.store);

  List<Order> get orders => store.orders;
  bool get isEmpty => orders.isEmpty;
  int get count => orders.length;
  Future<bool> loadOrders() => store.reload();

  Future<bool> createOrder({
    required List<CartItem> items,
    required double totalAmount,
    required String shippingAddress,
    required String paymentMethod,
  }) => store.checkout(
    expected: items,
    total: totalAmount,
    address: shippingAddress,
    method: paymentMethod,
  );

  Future<bool> updateOrderStatus(String id, String status) =>
      store.changeStatus(id, status);

  Future<bool> cancelOrder(String id) => updateOrderStatus(id, 'İptal Edildi');

  Order? getOrderById(String id) => orders.where((o) => o.id == id).firstOrNull;

  List<Order> getOrdersByStatus(String status) =>
      orders.where((o) => o.status == status).toList();
}
