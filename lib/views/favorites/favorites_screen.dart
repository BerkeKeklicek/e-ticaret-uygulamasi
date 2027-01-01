import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../product/product_details_overlay.dart';
import '../store_ui.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, this.onCartUpdated});
  final VoidCallback? onCartUpdated;
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritesViewModel>();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          sliver: SliverToBoxAdapter(
            child: Heading(
              'Favorilerim',
              trailing: Text('${vm.count} ürün', style: type(14, color: soft)),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          sliver:
              vm.isLoading
                  ? const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  )
                  : vm.error != null
                  ? SliverToBoxAdapter(
                    child: Notice(
                      Icons.warning_amber,
                      vm.error!,
                      action: vm.loadFavorites,
                    ),
                  )
                  : vm.isEmpty
                  ? const SliverToBoxAdapter(
                    child: Notice(
                      Icons.favorite_border,
                      'Beğendiğin ürünleri kalbe dokunarak buraya ekleyebilirsin.',
                    ),
                  )
                  : ProductGrid(vm.favorites, onCartUpdated),
        ),
      ],
    );
  }
}
