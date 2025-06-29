// ignore_for_file: deprecated_member_use, prefer_final_fields, unused_field, use_build_context_synchronously, unused_element

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:eticaret/user_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cart_cubit.dart';
import 'favorites_cubit.dart';
import 'main_layout_screen.dart';

class Coupon {
  final String code;
  final String type;
  final double value;
  final double minLimit;
  Coupon({
    required this.code,
    required this.type,
    required this.value,
    required this.minLimit,
  });
}

final List<Coupon> availableCoupons = [
  Coupon(code: 'KUPON10', type: 'amount', value: 10, minLimit: 20),
  Coupon(code: 'KUPON50', type: 'amount', value: 50, minLimit: 100),
];

class PaymentScreen extends StatefulWidget {
  final VoidCallback? onOrderCompleted;

  const PaymentScreen({super.key, this.onOrderCompleted});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _cardHolderNameController =
      TextEditingController();
  final TextEditingController _expiryDateController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  bool _isLoading = false;
  String _couponCode = '';
  Coupon? _appliedCoupon;
  double _discount = 0.0;
  String? _couponMessage;
  final TextEditingController _couponController = TextEditingController();

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardHolderNameController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  String? _validateCardNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kart numarası boş olamaz';
    }
    String cleanedValue = value.replaceAll(' ', '');
    if (cleanedValue.length != 16 ||
        !RegExp(r'^[0-9]+$').hasMatch(cleanedValue)) {
      return 'Geçerli bir 16 haneli kart numarası giriniz';
    }
    return null;
  }

  String? _validateCardHolderName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kart sahibi adı boş olamaz';
    }
    if (value.length < 3) {
      return 'Kart sahibi adı en az 3 karakter olmalı';
    }
    return null;
  }

  String? _validateExpiryDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Son kullanma tarihi boş olamaz';
    }
    if (!RegExp(r'^(0[1-9]|1[0-2])\/([0-9]{2})$').hasMatch(value)) {
      return 'MM/YY formatında giriniz (örn: 12/25)';
    }

    List<String> parts = value.split('/');
    int month = int.parse(parts[0]);
    int year = int.parse(parts[1]) + 2000;

    DateTime now = DateTime.now();
    DateTime expiryDate = DateTime(year, month, 1);

    if (expiryDate.isBefore(now) &&
        !(expiryDate.year == now.year && expiryDate.month == now.month)) {
      return 'Kartın süresi dolmuş';
    }
    return null;
  }

  String? _validateCvv(String? value) {
    if (value == null || value.isEmpty) {
      return 'CVV boş olamaz';
    }
    if (value.length != 3) {
      return 'CVV 3 haneli olmalı';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Geçerli bir CVV giriniz';
    }
    return null;
  }

  void _processPayment() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      await Future.delayed(const Duration(seconds: 2));
      final cartState = context.read<CartCubit>().state;
      final cartItems = cartState.items;
      double totalOrderPrice = 0.0;
      List<Map<String, dynamic>> itemsForOrderHistory = [];
      for (var item in cartItems) {
        final int quantity = item['quantity'] ?? 1;
        itemsForOrderHistory.add({
          'id': item['id'],
          'title': item['title'],
          'image': item['image'],
          'priceAtPurchase': item['price'],
          'quantity': quantity,
        });
        totalOrderPrice += (item['price'] ?? 0) * quantity;
      }
      double discountedTotal = totalOrderPrice - _discount;
      if (discountedTotal < 0) discountedTotal = 0;
      final newOrder = {
        'orderId': DateTime.now().millisecondsSinceEpoch.toString(),
        'date': DateTime.now().toIso8601String(),
        'totalPrice': discountedTotal.toStringAsFixed(2),
        'items': itemsForOrderHistory,
        'coupon': _appliedCoupon?.code,
        'discount': _discount,
      };

      final prefs = await SharedPreferences.getInstance();
      final userService = UserService();
      final loggedInEmail = await userService.getLoggedInUser();
      String orderHistoryKey = 'orderHistory';
      // ignore: unused_local_variable
      String usedCouponsKey = 'used_coupons';
      if (loggedInEmail != null) {
        orderHistoryKey = 'orderHistory_${loggedInEmail.toLowerCase()}';
        usedCouponsKey = 'used_coupons_${loggedInEmail.toLowerCase()}';
      }
      final String? orderHistoryJson = prefs.getString(orderHistoryKey);
      List<dynamic> existingOrders = [];
      if (orderHistoryJson != null) {
        existingOrders = json.decode(orderHistoryJson) as List;
      }
      existingOrders.add(newOrder);

      await prefs.setString(orderHistoryKey, json.encode(existingOrders));
      await prefs.setString('cartItems', json.encode([]));

      if (mounted) {
        context.read<CartCubit>().clearCart();
        final favoritesCubit = context.read<FavoritesCubit>();
        for (var item in cartItems) {
          favoritesCubit.removeFavorite(item['id'].toString());
        }
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 24.sp,
                ),
                SizedBox(width: 10.w),
                Text(
                  'Ödeme başarıyla tamamlandı!',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16.sp,
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
        if (widget.onOrderCompleted != null) {
          widget.onOrderCompleted!();
        }
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const MainLayoutScreen(initialIndex: 0),
              ),
            );
          }
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lütfen tüm alanları doğru doldurunuz.'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _applyCoupon(double totalPrice) async {
    final cartState = context.read<CartCubit>().state;
    final cartItems = cartState.items;
    double currentTotal = 0.0;
    for (var item in cartItems) {
      currentTotal += (item['price'] ?? 0) * (item['quantity'] ?? 1);
    }
    final code = _couponController.text.trim().toUpperCase();

    Coupon coupon;
    try {
      coupon = availableCoupons.firstWhere((c) => c.code == code);
    } catch (e) {
      setState(() {
        _appliedCoupon = null;
        _discount = 0.0;
        _couponMessage = 'Geçersiz kupon kodu!';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Geçersiz kupon kodu!'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final userService = UserService();
    final loggedInEmail = await userService.getLoggedInUser();
    final prefs = await SharedPreferences.getInstance();
    String usedCouponsKey = 'used_coupons';
    if (loggedInEmail != null) {
      usedCouponsKey = 'used_coupons_${loggedInEmail.toLowerCase()}';
    }
    final List<String> usedCoupons = prefs.getStringList(usedCouponsKey) ?? [];
    if (usedCoupons.contains(code)) {
      setState(() {
        _appliedCoupon = null;
        _discount = 0.0;
        _couponMessage = 'Bu kuponu zaten kullandınız!';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu kuponu zaten kullandınız!'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    if (currentTotal < coupon.minLimit) {
      setState(() {
        _appliedCoupon = null;
        _discount = 0.0;
        _couponMessage =
            '${coupon.code} kuponunu kullanmak için en az ${coupon.minLimit.toStringAsFixed(2)}€ alışveriş yapmalısınız!';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${coupon.code} kuponunu kullanmak için en az ${coupon.minLimit.toStringAsFixed(2)}€ alışveriş yapmalısınız!',
          ),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    double discount = coupon.value;
    if (discount > currentTotal) discount = currentTotal;
    setState(() {
      _appliedCoupon = coupon;
      _discount = discount;
      _couponMessage = 'Kupon uygulandı: -${discount.toStringAsFixed(2)}€';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kupon uygulandı: -${discount.toStringAsFixed(2)}€'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cartState) {
        final cartItems = cartState.items;
        double totalPrice = 0.0;
        for (var item in cartItems) {
          totalPrice += (item['price'] ?? 0) * (item['quantity'] ?? 1);
        }
        double discountedTotal = totalPrice - _discount;
        if (discountedTotal < 0) discountedTotal = 0;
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
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    margin: EdgeInsets.only(bottom: 18.h),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 16.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Toplam:',
                                style: GoogleFonts.poppins(
                                  fontSize: 15.sp,
                                  color: Colors.grey[700],
                                ),
                              ),
                              if (_appliedCoupon != null)
                                Text(
                                  '\$${totalPrice.toStringAsFixed(2)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15.sp,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              Text(
                                '\$${discountedTotal.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF6D5DF6),
                                ),
                              ),
                            ],
                          ),
                          if (_appliedCoupon != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: Colors.green.shade200,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.discount,
                                    color: Colors.green,
                                    size: 18.sp,
                                  ),
                                  SizedBox(width: 5.w),
                                  Text(
                                    _appliedCoupon!.code,
                                    style: GoogleFonts.poppins(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    'Kredi Kartı Bilgileri',
                    style: GoogleFonts.poppins(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  TextFormField(
                    controller: _cardNumberController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                      CardNumberInputFormatter(),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Kart Numarası',
                      hintText: 'XXXX XXXX XXXX XXXX',
                      labelStyle: GoogleFonts.poppins(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      prefixIcon: Icon(Icons.credit_card, size: 24.sp),
                    ),
                    validator: _validateCardNumber,
                  ),
                  SizedBox(height: 20.h),
                  TextFormField(
                    controller: _cardHolderNameController,
                    keyboardType: TextInputType.name,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[a-zA-ZğüşöçıİĞÜŞÖÇ\s]'),
                      ),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Kart Sahibi Adı Soyadı',
                      hintText: 'Ad Soyad',
                      labelStyle: GoogleFonts.poppins(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      prefixIcon: Icon(Icons.person, size: 24.sp),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Kart sahibi adı boş olamaz';
                      }
                      if (value.length < 3) {
                        return 'Kart sahibi adı en az 3 karakter olmalı';
                      }
                      if (!RegExp(
                        r'^[a-zA-ZğüşöçıİĞÜŞÖÇ\s]+[0-9]*',
                      ).hasMatch(value)) {
                        return 'Sadece harf ve boşluk giriniz';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _expiryDateController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                            ExpiryDateInputFormatter(),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Son Kullanma Tarihi',
                            hintText: 'MM/YY',
                            labelStyle: GoogleFonts.poppins(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            prefixIcon: Icon(Icons.calendar_today, size: 24.sp),
                          ),
                          validator: _validateExpiryDate,
                        ),
                      ),
                      SizedBox(width: 20.w),
                      Expanded(
                        child: TextFormField(
                          controller: _cvvController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: InputDecoration(
                            labelText: 'CVV',
                            hintText: 'XXX',
                            labelStyle: GoogleFonts.poppins(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            prefixIcon: Icon(Icons.lock, size: 24.sp),
                          ),
                          validator: _validateCvv,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'Kupon Kodu',
                    style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _couponController,
                          enabled: _appliedCoupon == null,
                          decoration: InputDecoration(
                            hintText: 'Kupon kodunu girin',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 10.h,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      if (_appliedCoupon == null)
                        ElevatedButton(
                          onPressed: () => _applyCoupon(totalPrice),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6D5DF6),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                          ),
                          child: Text(
                            'Uygula',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      if (_appliedCoupon != null)
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _appliedCoupon = null;
                              _discount = 0.0;
                              _couponMessage = null;
                              _couponController.clear();
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade400,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                          ),
                          child: Text(
                            'Kuponu Kaldır',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (_couponMessage != null && _appliedCoupon == null) ...[
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              _couponMessage!,
                              style: GoogleFonts.poppins(
                                color: Colors.red,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: 30.h),
                  Container(
                    constraints: BoxConstraints(
                      minHeight: 55.h,
                      maxHeight: 70.h,
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _processPayment,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                        backgroundColor: const Color(0xFF6D5DF6),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade400,
                        disabledForegroundColor: Colors.white.withOpacity(0.7),
                        padding: EdgeInsets.symmetric(
                          vertical: 15.h,
                          horizontal: 20.w,
                        ),
                      ),
                      child:
                          _isLoading
                              ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 24.sp,
                                    height: 24.sp,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.w,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Text(
                                    'Ödeme Yapılıyor...',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              )
                              : Text(
                                'Ödemeyi Tamamla',
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }
    var newText = StringBuffer();
    for (int i = 0; i < newValue.text.length; i++) {
      newText.write(newValue.text[i]);
      if ((i + 1) % 4 == 0 && (i + 1) != newValue.text.length) {
        newText.write(' ');
      }
    }
    return newValue.copyWith(
      text: newText.toString(),
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

class ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;
    String cleanedText = newText.replaceAll(RegExp(r'\D'), '');

    if (newText.length > 5) {
      return oldValue;
    }

    if (cleanedText.isNotEmpty) {
      int month =
          int.tryParse(
            cleanedText.substring(
              0,
              cleanedText.length > 2 ? 2 : cleanedText.length,
            ),
          ) ??
          0;

      if (cleanedText.length == 1 && int.parse(cleanedText) > 1) {
        cleanedText = '0$cleanedText';
      }

      if (cleanedText.length >= 2) {
        month = int.tryParse(cleanedText.substring(0, 2)) ?? 0;
        if (month == 0 || month > 12) {
          return oldValue;
        }
      }

      if (cleanedText.length >= 2 && !newText.contains('/')) {
        newText = '${cleanedText.substring(0, 2)}/${cleanedText.substring(2)}';
      } else if (cleanedText.length > 2 && newText.contains('/')) {
        newText = '${cleanedText.substring(0, 2)}/${cleanedText.substring(2)}';
      }
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
