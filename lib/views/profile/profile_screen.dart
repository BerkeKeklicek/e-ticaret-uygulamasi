import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/order_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../store_ui.dart';
import 'update_profile_overlay.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final user = profile.currentUser;
    final orders = context.watch<OrderViewModel>();
    final saved = context.watch<FavoritesViewModel>().count;
    final name = user?.name.trim() ?? 'Misafir';
    final letters =
        name
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .take(2)
            .map((w) => w.characters.first)
            .join()
            .toUpperCase();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        Heading('Profilim', trailing: ifUser(context, user != null)),
        Panel(
          color: ink,
          padding: 20,
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: leaf,
                    child: Text(letters, style: type(22)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: type(
                            21,
                            color: Colors.white,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'Misafir oturumu',
                          style: type(14, color: mist, weight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(color: Color(0xff395853), height: 34),
              Row(
                children: [
                  Expanded(
                    child: stat(
                      Icons.receipt_long_outlined,
                      orders.count,
                      'sipariş',
                    ),
                  ),
                  Expanded(child: stat(Icons.favorite_border, saved, 'favori')),
                ],
              ),
            ],
          ),
        ),
        if (user != null && (user.address ?? '').isNotEmpty) ...[
          const SizedBox(height: 14),
          Panel(
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: mist,
                  child: Icon(Icons.location_on_outlined, color: pine),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Teslimat adresi', style: type(15)),
                      const SizedBox(height: 4),
                      Text(
                        user.address!,
                        style: type(14, color: soft, weight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 26),
        Text('Siparişlerim', style: type(21, weight: FontWeight.w800)),
        const SizedBox(height: 12),
        if (orders.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (orders.error != null)
          Notice(Icons.warning_amber, orders.error!, action: orders.loadOrders)
        else if (orders.isEmpty)
          const Panel(
            child: Notice(
              Icons.receipt_long_outlined,
              'İlk siparişin burada görünecek.',
            ),
          )
        else
          for (final order in orders.orders)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                padding: 4,
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  tilePadding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
                  leading:
                      order.items.isEmpty
                          ? null
                          : Photo(order.items.first.image, size: 54),
                  title: Text(
                    '${order.orderDate.day.toString().padLeft(2, '0')}.${order.orderDate.month.toString().padLeft(2, '0')}.${order.orderDate.year}   ·   ${money(order.totalAmount)}',
                    style: type(15, weight: FontWeight.w700),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      '${order.items.fold<int>(0, (sum, i) => sum + i.quantity)} ürün  •  ${order.status}',
                      style: type(13, color: pine),
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
                  children: [
                    AmountLine('Sipariş no', order.id),
                    for (final i in order.items)
                      AmountLine(
                        '${i.quantity} × ${i.title}',
                        money(i.totalPrice),
                      ),
                  ],
                ),
              ),
            ),
        TextButton.icon(
          onPressed: () async {
            final auth = context.read<AuthViewModel>();
            await auth.logout();
            if (context.mounted && auth.error != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(auth.error!)));
            }
          },
          icon: const Icon(Icons.logout, size: 19),
          label: const Text('Çıkış yap'),
        ),
      ],
    );
  }

  Widget? ifUser(BuildContext context, bool signedIn) =>
      signedIn
          ? TextButton.icon(
            onPressed:
                () => showDialog(
                  context: context,
                  builder: (_) => const UpdateProfileOverlay(),
                ),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Düzenle'),
          )
          : null;
  Widget stat(IconData icon, int value, String title) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(icon, color: leaf, size: 20),
      const SizedBox(width: 7),
      Text('$value $title', style: type(15, color: Colors.white)),
    ],
  );
}
