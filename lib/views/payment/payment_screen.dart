import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/order_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../store_ui.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, this.onOrderCompleted});
  final VoidCallback? onOrderCompleted;
  @override
  State<PaymentScreen> createState() => _PaymentState();
}

class _PaymentState extends State<PaymentScreen> {
  final form = GlobalKey<FormState>();
  String method = 'credit_card';
  String address = '';
  bool processing = false;
  String? coupon;
  static const offers = {'KUPON10': (20, 10), 'KUPON50': (100, 50)};

  Future<void> submit(CartViewModel cart, double total) async {
    if (processing || cart.isEmpty || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() => processing = true);
    try {
      final ok = await context.read<OrderViewModel>().createOrder(
        items: cart.cartItems,
        totalAmount: total,
        shippingAddress: address,
        paymentMethod: method,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Siparişin oluşturuldu.'
                : 'Sipariş kaydedilemedi. Sepetini kontrol et.',
          ),
        ),
      );
      if (ok) {
        Navigator.pop(context);
        widget.onOrderCompleted?.call();
      }
    } finally {
      if (mounted) setState(() => processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    if (profile.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = profile.currentUser;
    final cart = context.watch<CartViewModel>();
    final subtotal = cart.totalPrice;
    final offer = offers[coupon];
    final valid = offer != null && subtotal >= offer.$1;
    final discount = valid ? (subtotal * offer.$2).round() / 100 : 0.0;
    final total = (subtotal * 100).round() / 100 - discount;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Ödeme', style: type(21, weight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Panel(
                        color: ink,
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: leaf),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Demo sipariş • Gerçek ödeme alınmaz.\nYalnızca örnek bilgiler kullan.',
                                style: type(14, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Teslimat bilgileri',
                        style: type(18, weight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: field('Ad soyad', user?.name)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: field('Telefon', user?.phone, phone: true),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      field(
                        'Teslimat adresi',
                        user?.address,
                        save: (v) => address = v!.trim(),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Ödeme yöntemi',
                        style: type(18, weight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (final key in ['credit_card', 'debit_card'])
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: key == 'credit_card' ? 5 : 0,
                                  left: key == 'debit_card' ? 5 : 0,
                                ),
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor:
                                        method == key ? mist : Colors.white,
                                    side: BorderSide(
                                      color: method == key ? pine : line,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    minimumSize: const Size(0, 52),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                  ),
                                  onPressed: () => setState(() => method = key),
                                  icon: Icon(
                                    method == key
                                        ? Icons.check_circle
                                        : Icons.credit_card,
                                    size: 19,
                                  ),
                                  label: Text(
                                    key == 'credit_card'
                                        ? 'Kredi kartı'
                                        : 'Banka kartı',
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: coupon,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(
                            Icons.local_offer_outlined,
                            color: pine,
                          ),
                          hintText: 'İndirim kuponu seç',
                        ),
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Kupon yok'),
                          ),
                          for (final e in offers.entries)
                            DropdownMenuItem(
                              value: e.key,
                              enabled: subtotal >= e.value.$1,
                              child: Text(
                                '${e.key}  ·  %${e.value.$2}  ·  min. \$${e.value.$1}',
                                style: type(
                                  14,
                                  color: subtotal >= e.value.$1 ? pine : soft,
                                ),
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => coupon = v),
                      ),
                      const SizedBox(height: 16),
                      Panel(
                        child: Column(
                          children: [
                            AmountLine(
                              'Ara toplam (${cart.itemCount} ürün)',
                              money(subtotal),
                            ),
                            const AmountLine('Kargo', 'Ücretsiz', tint: true),
                            if (valid)
                              AmountLine(
                                'Kupon indirimi',
                                '−${money(discount)}',
                                tint: true,
                              ),
                            const Divider(height: 20),
                            AmountLine(
                              'Ödenecek tutar',
                              money(total),
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ActionBar(
              processing ? 'Kaydediliyor…' : 'Siparişi tamamla',
              total,
              processing || cart.isEmpty ? null : () => submit(cart, total),
            ),
          ],
        ),
      ),
    );
  }

  Widget field(
    String label,
    String? initial, {
    bool phone = false,
    FormFieldSetter<String>? save,
  }) => TextFormField(
    initialValue: initial,
    keyboardType: phone ? TextInputType.phone : TextInputType.text,
    decoration: InputDecoration(labelText: label),
    validator: (v) => (v ?? '').trim().isEmpty ? 'Bu alan gerekli' : null,
    onSaved: save,
  );
}
