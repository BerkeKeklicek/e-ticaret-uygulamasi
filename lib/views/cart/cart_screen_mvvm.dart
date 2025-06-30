import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../models/cart_item.dart';
import '../payment/payment_screen.dart';

class CartScreenMVVM extends StatelessWidget {
  final VoidCallback? onCartUpdated;

  const CartScreenMVVM({super.key, this.onCartUpdated});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartViewModel>(
      builder: (context, cartViewModel, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Sepetim',
              style: GoogleFonts.poppins(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            centerTitle: false,
            elevation: 0,
            backgroundColor: const Color(0xFF6D5DF6),
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, size: 28.sp),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: _buildBody(cartViewModel),
          bottomNavigationBar: _buildBottomBar(cartViewModel),
        );
      },
    );
  }

  Widget _buildBody(CartViewModel cartViewModel) {
    if (cartViewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (cartViewModel.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
            SizedBox(height: 16.h),
            Text(
              cartViewModel.error!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 16.sp, color: Colors.red),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () => cartViewModel.loadCart(),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (cartViewModel.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'Sepetinizde ürün bulunmamaktadır.',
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

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: cartViewModel.cartItems.length,
      itemBuilder: (context, index) {
        final item = cartViewModel.cartItems[index];
        return _buildCartItem(cartViewModel, item);
      },
    );
  }

  Widget _buildCartItem(CartViewModel cartViewModel, CartItem item) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.only(bottom: 12.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ürün resmi
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.network(
                item.image,
                width: 80.w,
                height: 80.h,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 80.w,
                    height: 80.h,
                    color: Colors.grey.shade300,
                    child: Icon(
                      Icons.broken_image,
                      size: 30.sp,
                      color: Colors.grey.shade600,
                    ),
                  );
                },
              ),
            ),
            SizedBox(width: 12.w),

            // Ürün bilgileri
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '\$${item.price.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      color: const Color(0xFF6D5DF6),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),

                  // Miktar kontrolleri
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.remove_circle_outline,
                          color: Colors.red.shade400,
                          size: 24.sp,
                        ),
                        onPressed: () {
                          if (item.quantity > 1) {
                            cartViewModel.decrementQuantity(item.id);
                          } else {
                            cartViewModel.removeFromCart(item.id);
                          }
                        },
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          item.quantity.toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.add_circle_outline,
                          color: const Color(0xFF6D5DF6),
                          size: 24.sp,
                        ),
                        onPressed:
                            () => cartViewModel.incrementQuantity(item.id),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          color: Colors.red.shade400,
                          size: 24.sp,
                        ),
                        onPressed:
                            () => cartViewModel.removeAllFromCart(item.id),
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
  }

  Widget _buildBottomBar(CartViewModel cartViewModel) {
    if (cartViewModel.isEmpty) return const SizedBox.shrink();

    return Builder(
      builder:
          (context) => Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Toplam fiyat
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Toplam:',
                        style: GoogleFonts.poppins(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${cartViewModel.totalPrice.toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF6D5DF6),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  // Ödeme butonu
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: ElevatedButton(
                      onPressed: () => _navigateToPayment(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6D5DF6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Ödemeye Geç',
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
            ),
          ),
    );
  }

  void _navigateToPayment(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (newContext) => PaymentScreen(
              onOrderCompleted: () {
                onCartUpdated?.call();
                Navigator.pop(newContext);
              },
            ),
      ),
    );
  }
}
