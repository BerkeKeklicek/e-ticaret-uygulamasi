import 'package:eticaret/viewmodels/favorites_viewmodel.dart';
import 'package:eticaret/models/product.dart';
import 'package:eticaret/services/shop_store.dart';
import 'package:eticaret/services/user_service.dart';
import 'package:eticaret/viewmodels/auth_viewmodel.dart';
import 'package:eticaret/viewmodels/cart_viewmodel.dart';
import 'package:eticaret/viewmodels/order_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RejectWrites extends ShopStore {
  RejectWrites(super.owner);

  @override
  Future<bool> write(String data) async => false;
}

const item = {'id': 1, 'price': 12.5, 'title': 'Kitap', 'image': ''};

Future<bool> buy(ShopStore store) => OrderViewModel(store).createOrder(
  items: store.cart,
  totalAmount: 12.5,
  shippingAddress: 'Test',
  paymentMethod: 'demo',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Fake Store nested rating and locally saved rating both parse', () {
    final product = Product.fromJson({
      ...item,
      'rating': {'rate': 4.5, 'count': 15},
    });
    expect(product.rating, 4.5);
    expect(Product.fromJson(product.toJson()).rating, 4.5);
  });

  test('Favorites survive reload only for their owner', () async {
    final owner = FavoritesViewModel('account:a');
    await owner.addToFavorites(Product.fromJson(item));
    await owner.loadFavorites();
    expect(owner.isFavorite(1), isTrue);
    final guest = FavoritesViewModel('guest');
    await guest.loadFavorites();
    expect(guest.favorites, isEmpty);
  });

  test('Rapid taps add one unit at a time and calculate the total', () async {
    final cart = CartViewModel(ShopStore('a'));
    await Future.wait([cart.addToCart(item), cart.addToCart(item)]);
    await cart.addToCart(cart.cartItems.first.toJson());
    expect(cart.itemCount, 3);
    expect(cart.totalPrice, 37.5);
    await cart.removeFromCart(1);
    expect(cart.itemCount, 2);
  });

  test('Guest, accounts and legacy data stay separate', () async {
    SharedPreferences.setMockInitialValues({'cartItems': '[{"id":9}]'});
    final a = ShopStore('account:a');
    await CartViewModel(a).addToCart(item);
    for (final key in ['guest', 'account:b']) {
      final other = ShopStore(key);
      await other.reload();
      expect(other.cart, isEmpty);
    }
    final restored = ShopStore('account:a');
    await restored.reload();
    expect(restored.cart.single.id, 1);
    await buy(restored);
    final b = ShopStore('account:b');
    await b.reload();
    expect(b.orders, isEmpty);
  });

  test('Failed checkout retains cart and never publishes an order', () async {
    await CartViewModel(ShopStore('a')).addToCart(item);
    final store = RejectWrites('a');
    await store.reload();
    expect(await buy(store), isFalse);
    expect(store.orders, isEmpty);
    expect(store.cart.single.id, 1);
  });

  test(
    'Duplicate checkout is rejected and history retains its items',
    () async {
      final store = ShopStore('a');
      await CartViewModel(store).addToCart(item);
      expect(await Future.wait([buy(store), buy(store)]), [true, false]);
      expect(store.cart, isEmpty);
      expect(store.orders.single.items.single.title, 'Kitap');
      await store.reload();
      expect(store.orders.single.items.single.quantity, 1);
      expect(store.cart, isEmpty);
    },
  );

  test(
    'Migration preserves separators and checks the old password',
    () async {
      SharedPreferences.setMockInitialValues({
        'users': ['a@test.com|example|pass'],
        'profile_a@test.com_name': 'Test',
        'user': 'obsolete',
      });
      final service = UserService();
      await service.migrate();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('users'), isFalse);
      expect(prefs.containsKey('user'), isFalse);
      expect(prefs.getString('accounts.v1'), isNot(contains('example|pass')));
      expect(await service.login('A@test.com', 'example|pass'), isNotNull);
      expect(
        await service.updatePassword('a@test.com', 'wrong', 'new'),
        isFalse,
      );
      expect(
        await service.updatePassword('a@test.com', 'example|pass', 'new'),
        isTrue,
      );
      await service.logout();
      expect(await service.getLoggedInUser(), isNull);
      expect(await service.login('a@test.com', 'new'), isNotNull);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test(
    'Registration requires login and logout clears restored session',
    () async {
      final auth = AuthViewModel();
      await auth.restore();
      await auth.register('Demo', 'demo@example.com', 'demo-password');
      expect(auth.error, isNull);
      expect(auth.isLoggedIn, isFalse);
      await auth.register('Demo', 'DEMO@example.com', 'demo-password');
      expect(auth.error, isNotNull);
      await auth.login('demo@example.com', 'demo-password');
      expect(auth.isLoggedIn, isTrue);
      await auth.logout();
      await auth.restore();
      expect(auth.owner, isNull);
      await auth.enterGuest();
      expect(auth.owner, 'guest');
      await auth.logout();
      await auth.restore();
      expect(auth.owner, isNull);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  testWidgets('Cart listeners see persisted totals', (tester) async {
    final cart = CartViewModel(ShopStore('a'));
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: cart,
        child: Consumer<CartViewModel>(
          builder:
              (_, model, child) => Text(
                model.totalPrice.toStringAsFixed(2),
                textDirection: TextDirection.ltr,
              ),
        ),
      ),
    );
    expect(find.text('0.00'), findsOneWidget);
    await cart.addToCart(item);
    await tester.pump();
    expect(find.text('12.50'), findsOneWidget);
  });
}
