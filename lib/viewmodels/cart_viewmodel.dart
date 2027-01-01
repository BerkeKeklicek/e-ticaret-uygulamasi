import '../models/cart_item.dart';
import '../services/shop_store.dart';

class CartViewModel extends ShopViewModel {
  CartViewModel(super.store);

  List<CartItem> get cartItems => store.cart;
  int get itemCount => cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice =>
      cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  bool get isEmpty => cartItems.isEmpty;

  Future<bool> loadCart() => store.reload();

  Future<bool> addToCart(Map<String, dynamic> product, {int quantity = 1}) =>
      store.editCart((items) {
        if (quantity < 1) throw ArgumentError.value(quantity);
        final index = items.indexWhere((item) => item.id == product['id']);
        if (index == -1) {
          items.add(CartItem.fromJson({...product, 'quantity': quantity}));
        } else {
          items[index] = items[index].withQuantity(
            items[index].quantity + quantity,
          );
        }
      });

  Future<bool> _adjust(int id, int delta) => store.editCart((items) {
    final index = items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final count = items[index].quantity + delta;
    if (count <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].withQuantity(count);
    }
  });

  Future<bool> incrementQuantity(int id) => _adjust(id, 1);
  Future<bool> decrementQuantity(int id) => _adjust(id, -1);
  Future<bool> removeFromCart(int id) => decrementQuantity(id);
  Future<bool> removeAllFromCart(int id) =>
      store.editCart((items) => items.removeWhere((item) => item.id == id));
  Future<bool> clearCart() => store.editCart((items) => items.clear());
}
