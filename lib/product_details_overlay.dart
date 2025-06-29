// ignore_for_file: use_build_context_synchronously, deprecated_member_use, unused_import

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cart_cubit.dart';
import 'favorites_cubit.dart';

class ProductDetailsOverlay extends StatefulWidget {
  final Map<String, dynamic> product;
  final VoidCallback? onCartUpdated;
  final bool showFavoriteButton;

  const ProductDetailsOverlay({
    super.key,
    required this.product,
    this.onCartUpdated,
    this.showFavoriteButton = true,
  });

  @override
  State<ProductDetailsOverlay> createState() => _ProductDetailsOverlayState();
}

class _ProductDetailsOverlayState extends State<ProductDetailsOverlay> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 0.9.sw,
            height: 0.8.sh,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(15.r),
                          child: Image.network(
                            widget.product['image'],
                            width: double.infinity,
                            height: 200.h,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade300,
                                height: 200.h,
                                child: Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 80.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.grey.shade200,
                                height: 200.h,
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
                        SizedBox(height: 20.h),
                        Text(
                          widget.product['title'],
                          style: GoogleFonts.poppins(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '\$${widget.product['price'].toStringAsFixed(2)}',
                              style: GoogleFonts.poppins(
                                color: Colors.green[700],
                                fontWeight: FontWeight.bold,
                                fontSize: 22.sp,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 20.sp,
                                ),
                                SizedBox(width: 5.w),
                                Text(
                                  '${widget.product['rating']['rate']} (${widget.product['rating']['count']})',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16.sp,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 15.h),
                        Text(
                          widget.product['description'],
                          style: GoogleFonts.poppins(
                            fontSize: 15.sp,
                            color: Colors.black54,
                          ),
                          textAlign: TextAlign.justify,
                        ),
                        SizedBox(height: 20.h),
                        Text(
                          'Yorumlar:',
                          style: GoogleFonts.poppins(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        if (widget.product['comments'] != null &&
                            widget.product['comments'].isNotEmpty)
                          ...widget.product['comments'].map<Widget>((comment) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: Text(
                                '• $comment',
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  color: Colors.grey[800],
                                ),
                              ),
                            );
                          }).toList()
                        else
                          Text(
                            'Henüz yorum bulunmamaktadır.',
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Column(
                  children: [
                    BlocBuilder<CartCubit, CartState>(
                      builder: (context, cartState) {
                        final isInCart = cartState.items.any(
                          (item) => item['id'] == widget.product['id'],
                        );
                        return Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                            minHeight: 55.h,
                            maxHeight: 70.h,
                          ),
                          child: ElevatedButton.icon(
                            onPressed:
                                isInCart
                                    ? null
                                    : () async {
                                      final prefs =
                                          await SharedPreferences.getInstance();
                                      final isGuest =
                                          prefs.getBool('isGuest') ?? false;
                                      if (isGuest) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Sepete eklemek için giriş yapmalısınız!',
                                            ),
                                            backgroundColor: Colors.redAccent,
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                        return;
                                      }
                                      await context.read<CartCubit>().addToCart(
                                        widget.product,
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${widget.product['title']} sepete eklendi!',
                                          ),
                                          duration: const Duration(
                                            milliseconds: 800,
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                      Navigator.pop(context);
                                    },
                            icon: Icon(Icons.shopping_cart, size: 28.sp),
                            label: Text(
                              isInCart ? 'Sepete Eklendi' : 'Sepete Ekle',
                              style: GoogleFonts.poppins(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isInCart
                                      ? Colors.grey
                                      : const Color(0xFF3D8BFF),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15.r),
                              ),
                              elevation: 8,
                              shadowColor: Colors.black.withOpacity(0.3),
                              padding: EdgeInsets.symmetric(
                                vertical: 15.h,
                                horizontal: 20.w,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    if (widget.showFavoriteButton) SizedBox(height: 10.h),
                    if (widget.showFavoriteButton)
                      BlocBuilder<FavoritesCubit, FavoritesState>(
                        builder: (context, state) {
                          final isFavorite = state.favoriteProducts.any(
                            (item) => item['id'] == widget.product['id'],
                          );
                          return Container(
                            width: double.infinity,
                            constraints: BoxConstraints(
                              minHeight: 55.h,
                              maxHeight: 70.h,
                            ),
                            child: ElevatedButton.icon(
                              onPressed:
                                  state.isLoading
                                      ? null
                                      : () async {
                                        final prefs =
                                            await SharedPreferences.getInstance();
                                        final isGuest =
                                            prefs.getBool('isGuest') ?? false;
                                        if (isGuest) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Favorilere eklemek için giriş yapmalısınız!',
                                              ),
                                              backgroundColor: Colors.redAccent,
                                              duration: Duration(seconds: 2),
                                            ),
                                          );
                                          return;
                                        }
                                        await context
                                            .read<FavoritesCubit>()
                                            .toggleFavorite(widget.product);
                                        if (mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                isFavorite
                                                    ? '${widget.product['title']} favorilerden çıkarıldı!'
                                                    : '${widget.product['title']} favorilere eklendi!',
                                              ),
                                              duration: const Duration(
                                                milliseconds: 800,
                                              ),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                            ),
                                          );
                                        }
                                      },
                              icon:
                                  state.isLoading
                                      ? SizedBox(
                                        width: 28.sp,
                                        height: 28.sp,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      )
                                      : Icon(
                                        isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        size: 28.sp,
                                      ),
                              label: Text(
                                state.isLoading
                                    ? 'İşleniyor...'
                                    : (isFavorite
                                        ? 'Çıkar'
                                        : 'Favorilere Ekle'),
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    state.isLoading
                                        ? Colors.grey
                                        : (isFavorite
                                            ? Colors.red
                                            : const Color(0xFF6D5DF6)),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15.r),
                                ),
                                elevation: 8,
                                shadowColor: Colors.black.withOpacity(0.3),
                                padding: EdgeInsets.symmetric(
                                  vertical: 15.h,
                                  horizontal: 20.w,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              icon: Icon(Icons.close, color: Colors.grey.shade700, size: 30.sp),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
