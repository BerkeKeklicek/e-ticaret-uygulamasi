// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eticaret/login_screen.dart';
import 'package:eticaret/update_profile_overlay.dart';
import 'dart:convert';
import 'package:eticaret/user_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  String _userName = '';
  String _userSurname = '';
  String _userEmail = '';
  List<Map<String, dynamic>> _orderHistory = [];
  bool _isOrderHistoryExpanded = false;
  bool _isLoggedIn = false;
  bool _isLoadingLogout = false;
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _loadUserProfileAndOrders();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserProfileAndOrders();
  }

  Future<void> _loadUserProfileAndOrders() async {
    final loggedInEmail = await _userService.getLoggedInUser();
    setState(() {
      _isLoggedIn = loggedInEmail != null;
    });
    final prefs = await SharedPreferences.getInstance();
    if (_isLoggedIn) {
      setState(() {
        _userName = prefs.getString('name') ?? 'Ad';
        _userSurname = prefs.getString('surname') ?? 'Soyad';
        _userEmail = prefs.getString('email') ?? 'e-posta@ornek.com';
        final String? orderHistoryJson = prefs.getString(
          'orderHistory_${loggedInEmail?.toLowerCase()}',
        );
        if (orderHistoryJson != null) {
          _orderHistory =
              (json.decode(orderHistoryJson) as List)
                  .map((e) => e as Map<String, dynamic>)
                  .toList();
        } else {
          _orderHistory = [];
        }
      });
    } else {
      setState(() {
        _userName = '';
        _userSurname = '';
        _userEmail = '';
        _orderHistory = [];
      });
    }
  }

  void refreshProfileData() {
    _loadUserProfileAndOrders();
  }

  Future<void> _logout() async {
    setState(() {
      _isLoadingLogout = true;
    });
    await _userService.logout();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isGuest', false);
    await prefs.remove('name');
    await prefs.remove('surname');
    await prefs.remove('email');
    await prefs.remove('phone');
    await prefs.remove('aboutMe');
    await prefs.remove('orderHistory');
    await prefs.remove('dob');
    setState(() {
      _isLoadingLogout = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: Colors.white,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Çıkış başarılı!',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) => false,
        );
      });
    }
  }

  void _showUpdateProfileOverlay() {
    showDialog(
      context: context,
      useSafeArea: true,
      builder: (BuildContext context) {
        return UpdateProfileOverlay(
          onProfileUpdated: _loadUserProfileAndOrders,
        );
      },
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.6),
    );
  }

  Future<void> saveOrderHistory(List<Map<String, dynamic>> orders) async {
    final loggedInEmail = await _userService.getLoggedInUser();
    if (loggedInEmail == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'orderHistory_${loggedInEmail.toLowerCase()}',
      json.encode(orders),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 60.r,
            backgroundColor: const Color(0xFF6D5DF6).withOpacity(0.2),
            child: Icon(
              Icons.person,
              size: 60.sp,
              color: const Color(0xFF6D5DF6),
            ),
          ),
          SizedBox(height: 15.h),
          _isLoggedIn
              ? Text(
                '$_userName $_userSurname',
                style: GoogleFonts.poppins(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              )
              : Text(
                'Misafir Kullanıcı',
                style: GoogleFonts.poppins(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
          SizedBox(height: 5.h),
          if (_isLoggedIn)
            Text(
              _userEmail,
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                color: Colors.grey.shade700,
              ),
            ),
          SizedBox(height: 20.h),
          _isLoggedIn
              ? Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
                margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                child: Padding(
                  padding: EdgeInsets.all(15.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sipariş Geçmişi',
                        style: GoogleFonts.poppins(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      _orderHistory.isEmpty
                          ? Text(
                            'Henüz bir siparişiniz bulunmamaktadır.',
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              color: Colors.black54,
                            ),
                          )
                          : ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount:
                                _isOrderHistoryExpanded
                                    ? _orderHistory.length
                                    : (_orderHistory.length > 2
                                        ? 2
                                        : _orderHistory.length),
                            itemBuilder: (context, index) {
                              final order = _orderHistory[index];
                              final orderDate = DateTime.parse(order['date']);
                              return Card(
                                margin: EdgeInsets.symmetric(vertical: 5.h),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: ExpansionTile(
                                  leading: Icon(
                                    Icons.receipt_long,
                                    color: const Color(0xFF6D5DF6),
                                  ),
                                  title: Text(
                                    'Sipariş ID: #${order['orderId'].substring(order['orderId'].length - 6)}',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Tarih: ${orderDate.day.toString().padLeft(2, '0')}.${orderDate.month.toString().padLeft(2, '0')}.${orderDate.year} - Toplam: \$${order['totalPrice']}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.sp,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 8.h,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children:
                                            (order['items'] as List<dynamic>).map<
                                              Widget
                                            >((item) {
                                              return Padding(
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 4.h,
                                                ),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8.r,
                                                          ),
                                                      child: Image.network(
                                                        item['image'],
                                                        width: 50.w,
                                                        height: 50.h,
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) {
                                                          return Container(
                                                            width: 50.w,
                                                            height: 50.h,
                                                            color:
                                                                Colors
                                                                    .grey
                                                                    .shade300,
                                                            child: Center(
                                                              child: Icon(
                                                                Icons
                                                                    .broken_image,
                                                                size: 25.sp,
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                    SizedBox(width: 10.w),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            item['title'],
                                                            style:
                                                                GoogleFonts.poppins(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  fontSize:
                                                                      14.sp,
                                                                ),
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                          Text(
                                                            'Adet: ${item['quantity']} x \$${item['priceAtPurchase']}',
                                                            style: GoogleFonts.poppins(
                                                              fontSize: 12.sp,
                                                              color:
                                                                  Colors
                                                                      .grey[600],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      if (_orderHistory.length > 2)
                        Align(
                          alignment: Alignment.center,
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                _isOrderHistoryExpanded =
                                    !_isOrderHistoryExpanded;
                              });
                            },
                            child: Text(
                              _isOrderHistoryExpanded
                                  ? 'Daha Az Göster'
                                  : 'Daha Fazla Göster',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF6D5DF6),
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              )
              : Container(),
          SizedBox(height: 20.h),
          if (_isLoggedIn)
            Container(
              constraints: BoxConstraints(minHeight: 55.h, maxHeight: 70.h),
              child: ElevatedButton(
                onPressed: _showUpdateProfileOverlay,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  backgroundColor: const Color(0xFF6D5DF6),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    vertical: 15.h,
                    horizontal: 20.w,
                  ),
                ),
                child: Text(
                  'Hesap Bilgilerini Güncelle',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          SizedBox(height: _isLoggedIn ? 20.h : 0),
          Container(
            constraints: BoxConstraints(minHeight: 55.h, maxHeight: 70.h),
            child: ElevatedButton(
              onPressed:
                  _isLoadingLogout
                      ? null
                      : () {
                        if (_isLoggedIn) {
                          _logout();
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        }
                      },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
                backgroundColor:
                    _isLoggedIn ? Colors.redAccent : const Color(0xFF6D5DF6),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 20.w),
              ),
              child:
                  _isLoadingLogout
                      ? CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3.w,
                      )
                      : Text(
                        _isLoggedIn
                            ? 'Çıkış Yap'
                            : 'Giriş Yapmak İçin Tıklayın',
                        style: GoogleFonts.poppins(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }
}
