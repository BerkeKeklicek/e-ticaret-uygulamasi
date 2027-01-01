// ignore_for_file: unused_element, deprecated_member_use, unused_import, avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:eticaret/views/product/product_details_overlay.dart';
import 'package:eticaret/views/payment/payment_screen.dart';
import '../../viewmodels/product_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onCartUpdated;

  const HomeScreen({super.key, this.onCartUpdated});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<String, String> categoryTranslations = {
    'electronics': 'Elektronik',
    'jewelery': 'Mücevher',
    "men's clothing": 'Giyim',
    "women's clothing": 'Giyim',
  };

  String searchQuery = '';
  String sortOption = 'default';

  final List<Map<String, dynamic>> defaultCampaigns = [
    {
      'image':
          'https://images.unsplash.com/photo-1607082349566-187342175e2f?w=800&h=300&fit=crop&crop=center',
      'title': 'Bahar İndirimleri',
      'subtitle': '%50\'ye Varan İndirimler',
      'color': const Color(0xFF6D5DF6),
      'badge': 'YENİ',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&h=300&fit=crop&crop=center',
      'title': 'Yeni Gelenleri Keşfet',
      'subtitle': 'En Yeni Ürünler',
      'color': const Color(0xFF3D8BFF),
      'badge': 'FIRSAT',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1607083206968-13611e3d76db?w=800&h=300&fit=crop&crop=center',
      'title': 'Sadece Bugüne Özel',
      'subtitle': 'Sınırlı Süre Fırsatı',
      'color': const Color(0xFFFF6B6B),
      'badge': 'KAÇIRMA',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1607083206869-4c7672e72a8a?w=800&h=300&fit=crop&crop=center',
      'title': 'Kaçırılmayacak Fırsat',
      'subtitle': 'Flash İndirimler',
      'color': const Color(0xFF4ECDC4),
      'badge': 'İNDİRİM',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductViewModel>(
      builder: (context, productViewModel, child) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchBar(productViewModel),

              _buildCategoryFilters(productViewModel),

              _buildCampaignSlider(),

              Consumer<FavoritesViewModel>(
                builder:
                    (context, favorites, _) => _buildProductList(
                      productViewModel,
                      context.read<CartViewModel>(),
                      favorites,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(ProductViewModel productViewModel) {
    return Container(
      margin: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
          productViewModel.setSearchQuery(value);
        },
        decoration: InputDecoration(
          hintText: 'Ürün ara...',
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 12.h,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilters(ProductViewModel productViewModel) {
    return Container(
      height: 50.h,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: productViewModel.categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildCategoryChip(
              'Tümü',
              productViewModel.selectedCategory.isEmpty,
              () {
                productViewModel.setSelectedCategory('');
              },
            );
          }
          final category = productViewModel.categories[index - 1];
          return _buildCategoryChip(
            category,
            productViewModel.selectedCategory == category,
            () {
              productViewModel.setSelectedCategory(category);
            },
          );
        },
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(right: 8.w),
      child: FilterChip(
        label: Text(
          label,
          style: GoogleFonts.poppins(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: Colors.grey.shade200,
        selectedColor: const Color(0xFF6D5DF6),
        checkmarkColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
      ),
    );
  }

  Widget _buildCampaignSlider() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 16.h),
      child: CarouselSlider(
        options: CarouselOptions(
          height: 150.h,
          viewportFraction: 0.9,
          autoPlay: true,
          autoPlayInterval: const Duration(seconds: 3),
          autoPlayAnimationDuration: const Duration(milliseconds: 800),
        ),
        items:
            defaultCampaigns.map((campaign) {
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.r),
                  image: DecorationImage(
                    image: NetworkImage(campaign['image']),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.black.withOpacity(0.3),
                      BlendMode.darken,
                    ),
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15.r),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        campaign['color'].withOpacity(0.8),
                        campaign['color'].withOpacity(0.6),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            campaign['badge'],
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          campaign['title'],
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          campaign['subtitle'],
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildProductList(
    ProductViewModel productViewModel,
    CartViewModel cartViewModel,
    FavoritesViewModel favoritesViewModel,
  ) {
    if (productViewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (productViewModel.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
            SizedBox(height: 16.h),
            Text(
              productViewModel.error!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 16.sp, color: Colors.red),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () => productViewModel.refreshProducts(),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    final products = productViewModel.filteredProducts;

    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 80.sp, color: Colors.grey.shade400),
            SizedBox(height: 16.h),
            Text(
              'Aradığınız kriterlere uygun ürün bulunamadı.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(product, cartViewModel, favoritesViewModel);
      },
    );
  }

  Widget _buildProductCard(
    dynamic product,
    CartViewModel cartViewModel,
    FavoritesViewModel favoritesViewModel,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15.r),
        onTap:
            () =>
                _showProductDetails(product, cartViewModel, favoritesViewModel),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(15.r),
                    ),
                    child: Image.network(
                      product.image,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade300,
                          child: Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 40.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: IconButton(
                      icon: Icon(
                        favoritesViewModel.isFavorite(product.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color:
                            favoritesViewModel.isFavorite(product.id)
                                ? Colors.red
                                : Colors.white,
                        size: 24.sp,
                      ),
                      onPressed: () {
                        if (favoritesViewModel.isFavorite(product.id)) {
                          favoritesViewModel.removeFromFavorites(product.id);
                        } else {
                          favoritesViewModel.addToFavorites(product);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final saved = await cartViewModel.addToCart(
                            product.toJson(),
                          );
                          if (!mounted) return;
                          if (!saved) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Ürün sepete eklenemedi.'),
                              ),
                            );
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Ürün sepete eklendi!'),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(milliseconds: 800),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6D5DF6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                        ),
                        child: Text(
                          'Sepete Ekle',
                          style: GoogleFonts.poppins(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProductDetails(
    dynamic product,
    CartViewModel cartViewModel,
    FavoritesViewModel favoritesViewModel,
  ) {
    showDialog(
      context: context,
      useSafeArea: true,
      builder: (BuildContext context) {
        return ProductDetailsOverlay(
          product: product.toJson(),
          showFavoriteButton: true,
          onCartUpdated: widget.onCartUpdated,
        );
      },
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.6),
    );
  }
}
