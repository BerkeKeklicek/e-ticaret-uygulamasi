// ignore_for_file: use_build_context_synchronously, deprecated_member_use, unused_import

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../models/product.dart';

class ProductDetailsOverlay extends StatefulWidget {
  final Map<String, dynamic> product;
  final bool showFavoriteButton;
  final VoidCallback? onCartUpdated;

  const ProductDetailsOverlay({
    super.key,
    required this.product,
    this.showFavoriteButton = true,
    this.onCartUpdated,
  });

  @override
  State<ProductDetailsOverlay> createState() => _ProductDetailsOverlayState();
}

class _ProductDetailsOverlayState extends State<ProductDetailsOverlay> {
  int selectedQuantity = 1;

  @override
  Widget build(BuildContext context) {
    return Consumer2<CartViewModel, FavoritesViewModel>(
      builder: (context, cartViewModel, favoritesViewModel, child) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: double.infinity,
            height: 0.8.sh,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              children: [
                _buildImageSection(favoritesViewModel),

                Expanded(child: _buildDetailsSection(cartViewModel)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageSection(FavoritesViewModel favoritesViewModel) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 0.4.sh,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            child: Image.network(
              widget.product['image'],
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade300,
                  child: Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 80.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
              ),
            ),
          ),
        ),

        Positioned(
          top: 16.h,
          right: 16.w,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.close, size: 24.sp),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),

        if (widget.showFavoriteButton)
          Positioned(
            top: 16.h,
            left: 16.w,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  favoritesViewModel.isFavorite(widget.product['id'])
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color:
                      favoritesViewModel.isFavorite(widget.product['id'])
                          ? Colors.red
                          : Colors.grey,
                  size: 24.sp,
                ),
                onPressed: () {
                  if (favoritesViewModel.isFavorite(widget.product['id'])) {
                    favoritesViewModel.removeFromFavorites(
                      widget.product['id'],
                    );
                  } else {
                    final product = Product.fromJson(widget.product);
                    favoritesViewModel.addToFavorites(product);
                  }
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDetailsSection(CartViewModel cartViewModel) {
    return Container(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.product['title'],
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 8.h),

          Text(
            '\$${widget.product['price'].toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF6D5DF6),
            ),
          ),
          SizedBox(height: 16.h),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFF6D5DF6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              widget.product['category'],
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: const Color(0xFF6D5DF6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 16.h),

          Text(
            'Açıklama',
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            widget.product['description'] ?? 'Açıklama bulunmuyor.',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
          ),
          SizedBox(height: 20.h),

          Row(
            children: [
              Text(
                'Miktar:',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 16.w),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.remove, size: 20.sp),
                      onPressed:
                          selectedQuantity > 1
                              ? () => setState(() => selectedQuantity--)
                              : null,
                    ),
                    Text(
                      selectedQuantity.toString(),
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add, size: 20.sp),
                      onPressed: () => setState(() => selectedQuantity++),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),

          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton(
              onPressed: () async {
                final amount = selectedQuantity;
                final saved = await cartViewModel.addToCart(
                  widget.product,
                  quantity: amount,
                );
                if (!context.mounted) return;
                if (!saved) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ürün sepete eklenemedi.')),
                  );
                  return;
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$amount adet ürün sepete eklendi!'),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );

                widget.onCartUpdated?.call();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6D5DF6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Sepete Ekle',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
