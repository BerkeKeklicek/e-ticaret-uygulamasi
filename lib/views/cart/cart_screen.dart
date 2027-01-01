import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../payment/payment_screen.dart';
import '../store_ui.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.onOrderCompleted, this.onExplore});
  final VoidCallback? onOrderCompleted, onExplore;
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartViewModel>();
    final ready = !cart.isLoading && cart.error == null && !cart.isEmpty;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
            children: [
              Heading(
                'Sepetim',
                trailing: Text(
                  '${cart.itemCount} ürün',
                  style: type(14, color: soft),
                ),
              ),
              if (cart.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (cart.error != null)
                Notice(Icons.warning_amber, cart.error!, action: cart.loadCart)
              else if (cart.isEmpty)
                Notice(
                  Icons.shopping_bag_outlined,
                  'Sepetin henüz boş.',
                  label: 'Ürünleri keşfet',
                  action: onExplore,
                )
              else ...[
                const Panel(
                  color: mist,
                  padding: 14,
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        color: pine,
                        size: 21,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tüm siparişlerde ücretsiz kargo',
                          style: TextStyle(
                            color: pine,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (final item in cart.cartItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Panel(
                      padding: 12,
                      child: Row(
                        children: [
                          Photo(
                            item.image,
                            size:
                                MediaQuery.sizeOf(context).width < 360
                                    ? 60
                                    : 86,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: type(15),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Ürünü kaldır',
                                      onPressed:
                                          () => cart.removeAllFromCart(item.id),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: soft,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      money(item.totalPrice),
                                      style: type(
                                        17,
                                        color: pine,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                    StepperControl(
                                      item.quantity,
                                      () => cart.decrementQuantity(item.id),
                                      () => cart.incrementQuantity(item.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sipariş özeti',
                        style: type(18, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      AmountLine('Ara toplam', money(cart.totalPrice)),
                      const AmountLine('Kargo', 'Ücretsiz', tint: true),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Icon(
                            Icons.local_offer_outlined,
                            size: 19,
                            color: pine,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Kuponunu ödeme adımında seçebilirsin.',
                              style: type(
                                13,
                                color: soft,
                                weight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (ready)
          ActionBar(
            'Ödemeye geç',
            cart.totalPrice,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => PaymentScreen(onOrderCompleted: onOrderCompleted),
              ),
            ),
          ),
      ],
    );
  }
}
