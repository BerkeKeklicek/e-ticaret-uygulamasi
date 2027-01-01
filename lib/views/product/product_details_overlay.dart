import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../store_ui.dart';

void showProduct(
  BuildContext context,
  Product product,
  VoidCallback? openCart,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: paper,
    showDragHandle: true,
    builder:
        (_) => ProductDetailsOverlay(product: product, onCartUpdated: openCart),
  );
}

Future<bool> addProduct(BuildContext context, Product p, int quantity) async {
  final success = await context.read<CartViewModel>().addToCart(
    p.toJson(),
    quantity: quantity,
  );
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            success ? 'Ürün sepete eklendi.' : 'Sepet güncellenemedi.',
          ),
        ),
      );
  }
  return success;
}

class Heart extends StatelessWidget {
  const Heart(this.product, {super.key});
  final Product product;
  @override
  Widget build(BuildContext context) {
    final saved = context.select<FavoritesViewModel, bool>(
      (vm) => vm.isFavorite(product.id),
    );
    return IconButton(
      tooltip: saved ? 'Favorilerden çıkar' : 'Favorilere ekle',
      icon: Icon(
        saved ? Icons.favorite : Icons.favorite_border,
        color: saved ? const Color(0xffce4848) : ink,
        size: 21,
      ),
      onPressed: () {
        final vm = context.read<FavoritesViewModel>();
        if (saved) {
          vm.removeFromFavorites(product.id);
        } else {
          vm.addToFavorites(product);
        }
      },
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid(this.items, this.openCart, {super.key});
  final List<Product> items;
  final VoidCallback? openCart;
  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: MediaQuery.sizeOf(context).width >= 650 ? 3 : 2,
      mainAxisExtent: 196 + MediaQuery.textScalerOf(context).scale(58),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
    ),
    itemCount: items.length,
    itemBuilder: (context, i) {
      final p = items[i];
      return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showProduct(context, p, openCart),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(25, 17, 25, 12),
                      child: Image.network(
                        p.image,
                        fit: BoxFit.contain,
                        errorBuilder:
                            (_, e, s) => const Icon(
                              Icons.image_not_supported_outlined,
                              color: soft,
                            ),
                      ),
                    ),
                    Positioned(top: 0, right: 0, child: Heart(p)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(13, 0, 9, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            category(p.category),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type(12, color: soft),
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Color(0xffe19613),
                        ),
                        Text(p.rating.toStringAsFixed(1), style: type(12)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      p.title,
                      style: type(14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              money(p.price),
                              style: type(17, weight: FontWeight.w800),
                            ),
                          ),
                        ),
                        IconButton.filled(
                          tooltip: 'Sepete ekle',
                          onPressed: () => addProduct(context, p, 1),
                          icon: const Icon(Icons.add, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class ProductDetailsOverlay extends StatefulWidget {
  const ProductDetailsOverlay({
    super.key,
    required this.product,
    this.onCartUpdated,
  });
  final Product product;
  final VoidCallback? onCartUpdated;
  @override
  State<ProductDetailsOverlay> createState() => _DetailsState();
}

class _DetailsState extends State<ProductDetailsOverlay> {
  int quantity = 1;
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Panel(
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  Center(child: Photo(p.image, size: 218, bg: Colors.white)),
                  Heart(p),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(category(p.category), style: type(14, color: pine)),
                const SizedBox(width: 12),
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xffe19613),
                  size: 18,
                ),
                Text(p.rating.toStringAsFixed(1), style: type(14)),
              ],
            ),
            const SizedBox(height: 8),
            Text(p.title, style: type(22, weight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(
              p.description,
              style: type(14, weight: FontWeight.w400, color: soft),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(money(quantity * p.price), style: type(24)),
                ),
                StepperControl(
                  quantity,
                  quantity == 1 ? null : () => setState(() => quantity--),
                  () => setState(() => quantity++),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed:
                    busy
                        ? null
                        : () async {
                          setState(() => busy = true);
                          final saved = await addProduct(context, p, quantity);
                          if (!context.mounted) return;
                          if (saved) {
                            Navigator.pop(context);
                            widget.onCartUpdated?.call();
                          } else {
                            setState(() => busy = false);
                          }
                        },
                child: const Text('Sepete ekle'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
