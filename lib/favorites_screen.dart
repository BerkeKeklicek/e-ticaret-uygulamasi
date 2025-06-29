// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eticaret/product_details_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'favorites_cubit.dart';

class FavoritesScreen extends StatefulWidget {
  final VoidCallback? onCartUpdated;

  const FavoritesScreen({super.key, this.onCartUpdated});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 10.h),
        Expanded(
          child: BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, state) {
              final favoriteProducts = state.favoriteProducts;
              if (favoriteProducts.isEmpty) {
                return Center(
                  child: Text(
                    'Henüz favori ürününüz bulunmamaktadır.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: EdgeInsets.all(10.w),
                itemCount: favoriteProducts.length,
                itemBuilder: (context, index) {
                  final product = favoriteProducts[index];
                  return Card(
                    elevation: 6,
                    margin: EdgeInsets.symmetric(
                      vertical: 8.h,
                      horizontal: 5.w,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15.r),
                      onTap: () => _showProductDetailsOverlay(context, product),
                      child: Padding(
                        padding: EdgeInsets.all(10.w),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10.r),
                              child: Image.network(
                                product['image'],
                                width: 90.w,
                                height: 90.h,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 90.w,
                                    height: 90.h,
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
                                loadingBuilder: (
                                  context,
                                  child,
                                  loadingProgress,
                                ) {
                                  if (loadingProgress == null) return child;
                                  return Center(
                                    child: CircularProgressIndicator(
                                      color: const Color(0xFF6D5DF6),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product['title'],
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.sp,
                                      color: Colors.black87,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 5.h),
                                  Text(
                                    '\$${product['price'].toStringAsFixed(2)}',
                                    style: GoogleFonts.poppins(
                                      color: Colors.green[700],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18.sp,
                                    ),
                                  ),
                                  SizedBox(height: 5.h),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 18.sp,
                                      ),
                                      SizedBox(width: 2.w),
                                      Text(
                                        '${product['rating']['rate']} (${product['rating']['count']})',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12.sp,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 28.sp,
                              ),
                              onPressed: () {
                                context.read<FavoritesCubit>().removeFavorite(
                                  product['id'].toString(),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Ürün favorilerden kaldırıldı!',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(milliseconds: 800),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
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
          showFavoriteButton: false,
          onCartUpdated: widget.onCartUpdated,
        );
      },
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.6),
    ).then((_) {});
  }
}
