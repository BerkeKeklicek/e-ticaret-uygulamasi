// ignore_for_file: unused_element, deprecated_member_use, unused_import, avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'package:eticaret/product_details_overlay.dart';
import 'package:eticaret/product_service.dart';
import 'package:eticaret/payment_screen.dart';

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

  List<String> categories = ['Tümü'];
  String? selectedCategory = 'Tümü';
  String? selectedCategoryKey;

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
    {
      'image':
          'https://images.unsplash.com/photo-1607083206869-4c7672e72a8a?w=800&h=300&fit=crop&crop=center',
      'title': 'Sezon Sonu İndirimi',
      'subtitle': 'Tüm Ürünlerde %70',
      'color': const Color(0xFFFF8E53),
      'badge': 'SON',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1607083206869-4c7672e72a8a?w=800&h=300&fit=crop&crop=center',
      'title': 'Öğrenci İndirimi',
      'subtitle': 'Öğrenci Kartına Özel',
      'color': const Color(0xFF9B59B6),
      'badge': 'ÖĞRENCİ',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1607083206869-4c7672e72a8a?w=800&h=300&fit=crop&crop=center',
      'title': 'Hafta Sonu Özel',
      'subtitle': 'Cumartesi-Pazar %40',
      'color': const Color(0xFFE74C3C),
      'badge': 'HAFTASONU',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1607083206869-4c7672e72a8a?w=800&h=300&fit=crop&crop=center',
      'title': 'İlk Alışveriş İndirimi',
      'subtitle': 'Yeni Üyeler %25',
      'color': const Color(0xFF2ECC71),
      'badge': 'İLK',
    },
  ];

  List<Map<String, dynamic>> campaignImages = [];
  bool isLoadingCampaigns = true;

  List<Map<String, dynamic>> allProducts = [];
  List<Map<String, dynamic>> displayedProducts = [];
  String searchQuery = '';
  String sortOption = 'default';

  final ProductService _productService = ProductService();
  bool isLoadingProducts = true;
  String? productError;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _applyFiltersAndSorting();
    _loadCampaignImages();
  }

  Future<void> _fetchProducts() async {
    setState(() {
      isLoadingProducts = true;
      productError = null;
    });
    try {
      allProducts = await _productService.fetchProducts();
      final Set<String> apiCategories =
          allProducts.map((e) => e['category'] as String).toSet();
      final Set<String> translated =
          apiCategories.map((cat) => categoryTranslations[cat] ?? cat).toSet();
      categories = ['Tümü', ...translated];
      selectedCategory = 'Tümü';
      selectedCategoryKey = null;
      _applyFiltersAndSorting();
    } catch (e) {
      String errorMessage = 'Ürünler yüklenemedi.';

      // Hata mesajını temizle (Exception: prefix'ini kaldır)
      if (e.toString().startsWith('Exception: ')) {
        errorMessage = e.toString().substring(11);
      } else {
        errorMessage = e.toString();
      }

      productError = errorMessage;

      // Kullanıcıya hata mesajını göster
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 20.sp),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    errorMessage,
                    style: GoogleFonts.poppins(fontSize: 14.sp),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            duration: const Duration(seconds: 5),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Tekrar Dene',
              textColor: Colors.white,
              onPressed: () => _fetchProducts(),
            ),
          ),
        );
      }
    } finally {
      setState(() {
        isLoadingProducts = false;
      });
    }
  }

  void _applyFiltersAndSorting() {
    List<Map<String, dynamic>> tempProducts = List.from(allProducts);
    if (selectedCategory != null && selectedCategory != 'Tümü') {
      final keys =
          categoryTranslations.entries
              .where((entry) => entry.value == selectedCategory)
              .map((entry) => entry.key)
              .toList();
      tempProducts =
          tempProducts
              .where((product) => keys.contains(product['category']))
              .toList();
    }

    if (searchQuery.isNotEmpty) {
      tempProducts =
          tempProducts.where((product) {
            return product['title'].toLowerCase().contains(
              searchQuery.toLowerCase(),
            );
          }).toList();
    }

    switch (sortOption) {
      case 'az':
        tempProducts.sort((a, b) => a['title'].compareTo(b['title']));
        break;
      case 'za':
        tempProducts.sort((a, b) => b['title'].compareTo(a['title']));
        break;
      case 'price_asc':
        tempProducts.sort(
          (a, b) => (a['price'] as num).compareTo(b['price'] as num),
        );
        break;
      case 'price_desc':
        tempProducts.sort(
          (a, b) => (b['price'] as num).compareTo(a['price'] as num),
        );
        break;
      default:
        break;
    }

    setState(() {
      displayedProducts = tempProducts;
    });
  }

  Future<void> _loadCampaignImages() async {
    try {
      // Unsplash API yerine direkt default kampanyaları kullan
      setState(() {
        campaignImages = defaultCampaigns;
        isLoadingCampaigns = false;
      });
      print('🎨 Kampanya resimleri yüklendi (varsayılan)');
    } catch (e) {
      print('💥 Kampanya resimleri beklenmeyen hata: $e');
      setState(() {
        campaignImages = defaultCampaigns;
        isLoadingCampaigns = false;
      });
    }
  }

  void _showProductDetailsOverlay(
    BuildContext context,
    Map<String, dynamic> product,
  ) {
    showDialog(
      context: context,
      useSafeArea: true,
      builder: (BuildContext context) {
        return ProductDetailsOverlay(
          product: product,
          onCartUpdated: widget.onCartUpdated,
          showFavoriteButton: true,
        );
      },
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.6),
    );
  }

  void _showCouponInfoPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Container(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_offer,
                      color: const Color(0xFF3D8BFF),
                      size: 30.sp,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      'Kupon Fırsatları',
                      style: GoogleFonts.poppins(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                Container(
                  padding: EdgeInsets.all(15.w),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.discount, color: Colors.blue, size: 24.sp),
                          SizedBox(width: 8.w),
                          Text(
                            'KUPON10',
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        '• 10€ indirim',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        '• Minimum 20€ alışverişte geçerli',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 15.h),
                Container(
                  padding: EdgeInsets.all(15.w),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.discount,
                            color: Colors.green,
                            size: 24.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'KUPON50',
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        '• 50€ indirim',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        '• Minimum 100€ alışverişte geçerli',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  '💡 Kuponları ödeme ekranında kullanabilirsiniz!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3D8BFF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    child: Text(
                      'Anladım',
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final couponBanner = {
      'image': null,
      'title': 'Kupon Fırsatı!',
      'subtitle': "KUPON10 ile 10€, KUPON50 ile 50€ indirim!",
      'color': const Color(0xFF3D8BFF),
      'badge': 'KUPON',
    };
    final List<Map<String, dynamic>> allCampaigns = [
      couponBanner,
      ...campaignImages,
    ];
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            color: const Color(0xFF6D5DF6).withOpacity(0.1),
            child:
                isLoadingCampaigns
                    ? SizedBox(
                      height: 150.h,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: const Color(0xFF6D5DF6),
                        ),
                      ),
                    )
                    : CarouselSlider(
                      options: CarouselOptions(
                        height: 150.h,
                        autoPlay: true,
                        enlargeCenterPage: true,
                        viewportFraction:
                            MediaQuery.of(context).size.width > 600 ? 0.7 : 0.9,
                        autoPlayInterval: const Duration(seconds: 4),
                        autoPlayAnimationDuration: const Duration(
                          milliseconds: 800,
                        ),
                        autoPlayCurve: Curves.fastOutSlowIn,
                      ),
                      items:
                          allCampaigns.map((campaign) {
                            if (campaign['badge'] == 'KUPON') {
                              return GestureDetector(
                                onTap: () => _showCouponInfoPopup(context),
                                child: Builder(
                                  builder: (BuildContext context) {
                                    return Container(
                                      width: 0.9.sw,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 5.w,
                                      ),
                                      decoration: BoxDecoration(
                                        color: campaign['color'],
                                        borderRadius: BorderRadius.circular(
                                          15.r,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.15,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(18.w),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              campaign['title'],
                                              style: GoogleFonts.poppins(
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            SizedBox(height: 8.h),
                                            Text(
                                              campaign['subtitle'],
                                              style: GoogleFonts.poppins(
                                                fontSize: 12.sp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            }
                            return Builder(
                              builder: (BuildContext context) {
                                return Container(
                                  width: 0.9.sw,
                                  margin: EdgeInsets.symmetric(horizontal: 5.w),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(15.r),
                                    child: Stack(
                                      children: [
                                        Image.network(
                                          campaign['image'],
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: 150.h,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return Container(
                                              color: campaign['color']
                                                  .withOpacity(0.3),
                                              child: Center(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.broken_image,
                                                      size: 50.sp,
                                                      color: campaign['color'],
                                                    ),
                                                    Text(
                                                      'Resim Yüklenemedi',
                                                      style: GoogleFonts.poppins(
                                                        fontSize: 12.sp,
                                                        color:
                                                            campaign['color'],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                          loadingBuilder: (
                                            context,
                                            child,
                                            loadingProgress,
                                          ) {
                                            if (loadingProgress == null) {
                                              return child;
                                            }
                                            return Container(
                                              color: campaign['color']
                                                  .withOpacity(0.1),
                                              child: Center(
                                                child: CircularProgressIndicator(
                                                  value:
                                                      loadingProgress
                                                                  .expectedTotalBytes !=
                                                              null
                                                          ? loadingProgress
                                                                  .cumulativeBytesLoaded /
                                                              loadingProgress
                                                                  .expectedTotalBytes!
                                                          : null,
                                                  color: campaign['color'],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Colors.black.withOpacity(0.6),
                                                Colors.black.withOpacity(0.3),
                                                Colors.transparent,
                                              ],
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          left: 20.w,
                                          bottom: 20.h,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                campaign['title'],
                                                style: GoogleFonts.poppins(
                                                  fontSize:
                                                      MediaQuery.of(
                                                                context,
                                                              ).size.width >
                                                              600
                                                          ? 22.sp
                                                          : 18.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                  shadows: [
                                                    Shadow(
                                                      offset: const Offset(
                                                        1,
                                                        1,
                                                      ),
                                                      blurRadius: 3,
                                                      color: Colors.black
                                                          .withOpacity(0.5),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(height: 5.h),
                                              Text(
                                                campaign['subtitle'],
                                                style: GoogleFonts.poppins(
                                                  fontSize:
                                                      MediaQuery.of(
                                                                context,
                                                              ).size.width >
                                                              600
                                                          ? 16.sp
                                                          : 14.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.white
                                                      .withOpacity(0.9),
                                                  shadows: [
                                                    Shadow(
                                                      offset: const Offset(
                                                        1,
                                                        1,
                                                      ),
                                                      blurRadius: 2,
                                                      color: Colors.black
                                                          .withOpacity(0.3),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Positioned(
                                          top: 15.h,
                                          right: 15.w,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12.w,
                                              vertical: 6.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: campaign['color']
                                                  .withOpacity(0.9),
                                              borderRadius:
                                                  BorderRadius.circular(20.r),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: campaign['color']
                                                      .withOpacity(0.3),
                                                  blurRadius: 4,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Text(
                                              campaign['badge'],
                                              style: GoogleFonts.poppins(
                                                fontSize:
                                                    MediaQuery.of(
                                                              context,
                                                            ).size.width >
                                                            600
                                                        ? 12.sp
                                                        : 10.sp,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                    ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 15.h)),

        SliverToBoxAdapter(
          child: SizedBox(
            height: 50.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              itemCount: categories.length,
              physics: const AlwaysScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  child: ChoiceChip(
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 15.sp,
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFF3D8BFF),
                    onSelected: (bool selected) {
                      setState(() {
                        selectedCategory = category;
                        _applyFiltersAndSorting();
                      });
                    },
                    backgroundColor: Colors.grey[200],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25.r),
                      side: BorderSide(
                        color:
                            isSelected
                                ? const Color(0xFF3D8BFF)
                                : Colors.grey.shade400,
                        width: 1.5,
                      ),
                    ),
                    elevation: isSelected ? 4 : 1,
                    shadowColor:
                        isSelected
                            ? const Color(0xFF3D8BFF).withOpacity(0.4)
                            : Colors.black.withOpacity(0.1),
                  ),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 15.h)),

        SliverAppBar(
          pinned: true,
          floating: false,
          toolbarHeight: 70.h,
          titleSpacing: 0,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 4,
          title: Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Ürün Ara...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.grey,
                        size: 24.sp,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 12.h,
                        horizontal: 15.w,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15.r),
                        borderSide: const BorderSide(
                          color: Color(0xFF3D8BFF),
                          width: 1.5,
                        ),
                      ),
                    ),
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      color: Colors.black87,
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                        _applyFiltersAndSorting();
                      });
                    },
                  ),
                ),
                SizedBox(width: 10.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(color: Colors.grey.shade300, width: 1.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: sortOption,
                      icon: Icon(
                        Icons.sort,
                        color: Colors.black87,
                        size: 26.sp,
                      ),
                      elevation: 8,
                      style: GoogleFonts.poppins(
                        color: Colors.black87,
                        fontSize: 15.sp,
                      ),
                      onChanged: (String? newValue) {
                        setState(() {
                          sortOption = newValue!;
                          _applyFiltersAndSorting();
                        });
                      },
                      items: const <DropdownMenuItem<String>>[
                        DropdownMenuItem(
                          value: 'default',
                          child: Text(
                            'Varsayılan',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'az',
                          child: Text(
                            'A-Z',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'za',
                          child: Text(
                            'Z-A',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'price_asc',
                          child: Text(
                            'Fiyat Artan',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'price_desc',
                          child: Text(
                            'Fiyat Azalan',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 15.h)),

        if (isLoadingProducts)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 200.h,
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (productError != null)
          SliverToBoxAdapter(
            child: Center(
              child: Text(
                'Ürünler yüklenemedi:\n$productError',
                style: GoogleFonts.poppins(fontSize: 16.sp, color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),
          )
        else if (displayedProducts.isEmpty)
          SliverToBoxAdapter(
            child: Center(
              child: Text(
                'Ürün bulunamadı.',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          )
        else
          SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 0.6,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final product = displayedProducts[index];
              return Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                color: Colors.white,
                shadowColor: Colors.black.withOpacity(0.15),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20.r),
                  onTap: () => _showProductDetailsOverlay(context, product),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: ClipRRect(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20.r),
                          ),
                          child: Image.network(
                            product['image'],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade300,
                                child: Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 50.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.grey.shade200,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    value:
                                        loadingProgress.expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                    .cumulativeBytesLoaded /
                                                loadingProgress
                                                    .expectedTotalBytes!
                                            : null,
                                    color: const Color(0xFF6D5DF6),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: EdgeInsets.all(10.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['title'],
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15.sp,
                                  color: Colors.black87,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }, childCount: displayedProducts.length),
          ),
      ],
    );
  }
}

extension on Widget {
  SliverToBoxAdapter toSliver() => SliverToBoxAdapter(child: this);
}
