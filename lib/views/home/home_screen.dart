import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/product_viewmodel.dart';
import '../product/product_details_overlay.dart';
import '../store_ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onCartUpdated});
  final VoidCallback? onCartUpdated;
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  String sort = 'Önerilen';
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final model = context.watch<ProductViewModel>();
    final items = model.filteredProducts.toList();
    if (sort == 'Artan fiyat') items.sort((a, b) => a.price.compareTo(b.price));
    if (sort == 'Azalan fiyat') {
      items.sort((a, b) => b.price.compareTo(a.price));
    }
    if (sort == 'En yüksek puan') {
      items.sort((a, b) => b.rating.compareTo(a.rating));
    }
    final featured =
        model.products.where((p) => p.id == 3).firstOrNull ??
        model.products.firstOrNull;
    final categories = ['', ...model.categories];
    return RefreshIndicator(
      onRefresh: model.refreshProducts,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Brand(),
                      PopupMenuButton<String>(
                        tooltip: 'Sırala',
                        initialValue: sort,
                        icon: const Icon(Icons.tune_rounded, color: ink),
                        onSelected: (value) => setState(() => sort = value),
                        itemBuilder:
                            (_) => [
                              for (final s in [
                                'Önerilen',
                                'Artan fiyat',
                                'Azalan fiyat',
                                'En yüksek puan',
                              ])
                                PopupMenuItem(value: s, child: Text(s)),
                            ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    initialValue: model.searchQuery,
                    onChanged: model.setSearchQuery,
                    decoration: const InputDecoration(
                      hintText: 'Ürün veya marka ara',
                      prefixIcon: Icon(Icons.search_rounded, color: soft),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (featured != null &&
                      model.searchQuery.isEmpty &&
                      model.selectedCategory.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Material(
                        color: ink,
                        borderRadius: BorderRadius.circular(22),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap:
                              () => showProduct(
                                context,
                                featured,
                                widget.onCartUpdated,
                              ),
                          child: Stack(
                            alignment: Alignment.centerRight,
                            children: [
                              const Positioned(
                                right: -28,
                                top: -20,
                                child: CircleAvatar(
                                  radius: 96,
                                  backgroundColor: Color(0xff286357),
                                ),
                              ),
                              const Positioned(
                                right: -1,
                                child: CircleAvatar(
                                  radius: 70,
                                  backgroundColor: leaf,
                                ),
                              ),
                              Positioned(
                                right: 10,
                                child: Transform.rotate(
                                  angle: .1,
                                  child: Photo(
                                    featured.image,
                                    size: 122,
                                    bg: Colors.transparent,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  19,
                                  20,
                                  130,
                                  18,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'GÜNÜN SEÇİMİ',
                                      style: type(
                                        11,
                                        color: leaf,
                                        spacing: 1.6,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Günlük stil,\nsade çizgiler.',
                                      style: type(
                                        24,
                                        color: Colors.white,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Ürünü incele',
                                            style: type(14, color: leaf),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.arrow_forward,
                                          color: leaf,
                                          size: 18,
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
                    ),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, i) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final key = categories[i];
                        final selected = model.selectedCategory == key;
                        return ChoiceChip(
                          label: Text(key.isEmpty ? 'Tümü' : category(key)),
                          selected: selected,
                          showCheckmark: false,
                          backgroundColor: Colors.white,
                          selectedColor: pine,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          labelStyle: type(
                            13,
                            color: selected ? Colors.white : ink,
                          ),
                          onSelected: (_) => model.setSelectedCategory(key),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          model.searchQuery.isNotEmpty
                              ? 'Arama sonuçları'
                              : sort == 'Önerilen'
                              ? 'Senin için'
                              : sort,
                          style: type(21, weight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        '${items.length} ürün',
                        style: type(13, color: soft),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
            sliver:
                model.isLoading
                    ? const SliverToBoxAdapter(
                      child: Center(child: CircularProgressIndicator()),
                    )
                    : model.error != null
                    ? SliverToBoxAdapter(
                      child: Notice(
                        Icons.cloud_off,
                        model.error!,
                        action: model.refreshProducts,
                      ),
                    )
                    : items.isEmpty
                    ? const SliverToBoxAdapter(
                      child: Notice(
                        Icons.search_off,
                        'Eşleşen ürün bulunamadı.',
                      ),
                    )
                    : ProductGrid(items, widget.onCartUpdated),
          ),
        ],
      ),
    );
  }
}
