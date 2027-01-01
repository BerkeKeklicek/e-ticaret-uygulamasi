import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/order_viewmodel.dart';

class PaymentScreen extends StatefulWidget {
  final VoidCallback? onOrderCompleted;

  const PaymentScreen({super.key, this.onOrderCompleted});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  String _selectedPaymentMethod = 'credit_card';
  String? _selectedCoupon;
  bool _isProcessing = false;

  final List<Map<String, String>> _coupons = [
    {'code': 'KUPON10', 'discount': '10', 'minAmount': '20'},
    {'code': 'KUPON50', 'discount': '50', 'minAmount': '100'},
  ];

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<CartViewModel, OrderViewModel>(
      builder: (context, cartViewModel, orderViewModel, child) {
        final subtotal = cartViewModel.totalPrice;
        final discount = _calculateDiscount(subtotal);
        final total = subtotal - discount;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Ödeme',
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
          body:
              _isProcessing
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                    padding: EdgeInsets.all(16.w),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPaymentMethodSection(),
                          SizedBox(height: 20.h),

                          _buildCouponSection(subtotal),
                          SizedBox(height: 20.h),

                          if (_selectedPaymentMethod == 'credit_card')
                            _buildCardDetailsSection(),

                          _buildDeliverySection(),
                          SizedBox(height: 20.h),

                          _buildOrderSummary(subtotal, discount, total),
                          SizedBox(height: 20.h),

                          _buildPaymentButton(
                            cartViewModel,
                            orderViewModel,
                            total,
                          ),
                        ],
                      ),
                    ),
                  ),
        );
      },
    );
  }

  Widget _buildPaymentMethodSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ödeme Yöntemi',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            RadioListTile<String>(
              title: Row(
                children: [
                  Icon(Icons.credit_card, color: const Color(0xFF6D5DF6)),
                  SizedBox(width: 8.w),
                  Text('Kredi Kartı', style: GoogleFonts.poppins()),
                ],
              ),
              value: 'credit_card',
              groupValue: _selectedPaymentMethod,
              onChanged:
                  (value) => setState(() => _selectedPaymentMethod = value!),
            ),
            RadioListTile<String>(
              title: Row(
                children: [
                  Icon(Icons.account_balance, color: const Color(0xFF6D5DF6)),
                  SizedBox(width: 8.w),
                  Text('Banka Kartı', style: GoogleFonts.poppins()),
                ],
              ),
              value: 'debit_card',
              groupValue: _selectedPaymentMethod,
              onChanged:
                  (value) => setState(() => _selectedPaymentMethod = value!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponSection(double subtotal) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kupon Kodu',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            DropdownButtonFormField<String>(
              value: _selectedCoupon,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                hintText: 'Kupon seçin',
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Kupon yok')),
                ..._coupons.map(
                  (coupon) => DropdownMenuItem(
                    value: coupon['code'],
                    child: Text(
                      '${coupon['code']} - %${coupon['discount']} indirim',
                    ),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _selectedCoupon = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardDetailsSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kart Bilgileri',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: _cardNumberController,
              decoration: InputDecoration(
                labelText: 'Kart Numarası',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kart numarası gerekli';
                }
                return null;
              },
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _expiryController,
                    decoration: InputDecoration(
                      labelText: 'Son Kullanma (MM/YY)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Son kullanma tarihi gerekli';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TextFormField(
                    controller: _cvvController,
                    decoration: InputDecoration(
                      labelText: 'CVV',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'CVV gerekli';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliverySection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Teslimat Bilgileri',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Ad Soyad',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ad soyad gerekli';
                }
                return null;
              },
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: _addressController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Adres',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Adres gerekli';
                }
                return null;
              },
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Telefon',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Telefon gerekli';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(double subtotal, double discount, double total) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sipariş Özeti',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Ara Toplam:', style: GoogleFonts.poppins()),
                Text(
                  '\$${subtotal.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(),
                ),
              ],
            ),
            if (discount > 0) ...[
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'İndirim:',
                    style: GoogleFonts.poppins(color: Colors.green),
                  ),
                  Text(
                    '-\$${discount.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(color: Colors.green),
                  ),
                ],
              ),
            ],
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Kargo:', style: GoogleFonts.poppins()),
                Text('\$0.00', style: GoogleFonts.poppins()),
              ],
            ),
            Divider(height: 20.h),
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
                  '\$${total.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF6D5DF6),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentButton(
    CartViewModel cartViewModel,
    OrderViewModel orderViewModel,
    double total,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: () => _processPayment(cartViewModel, orderViewModel, total),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6D5DF6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Text(
          'Ödemeyi Tamamla',
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  double _calculateDiscount(double subtotal) {
    if (_selectedCoupon == null) return 0;

    final coupon = _coupons.firstWhere((c) => c['code'] == _selectedCoupon);
    final discountPercent = double.parse(coupon['discount']!);
    final minAmount = double.parse(coupon['minAmount']!);

    if (subtotal < minAmount) return 0;

    return subtotal * (discountPercent / 100);
  }

  Future<void> _processPayment(
    CartViewModel cartViewModel,
    OrderViewModel orderViewModel,
    double total,
  ) async {
    if (_isProcessing ||
        cartViewModel.isEmpty ||
        !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final saved = await orderViewModel.createOrder(
        items: cartViewModel.cartItems,
        totalAmount: total,
        shippingAddress: _addressController.text,
        paymentMethod: _selectedPaymentMethod,
      );

      if (!saved) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sipariş kaydedilemedi. Sepetinizi kontrol edin.'),
            ),
          );
        }
        return;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Siparişiniz başarıyla oluşturuldu!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        widget.onOrderCompleted?.call();
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Ödeme tamamlanamadı. Tekrar deneyin.'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }
}
