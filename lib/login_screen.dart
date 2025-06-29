// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'register_screen.dart';
import 'main_layout_screen.dart';
import 'welcome_screen.dart';
import 'package:eticaret/user_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final sifreController = TextEditingController();
  bool sifreGoster = false;
  bool uyeOlHover = false;
  final UserService _userService = UserService();
  bool isLoggingIn = false;

  @override
  void dispose() {
    emailController.dispose();
    sifreController.dispose();
    super.dispose();
  }

  Future<void> _performLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => isLoggingIn = true);
    final success = await _userService.loginUser(
      emailController.text.trim(),
      sifreController.text,
    );
    setState(() => isLoggingIn = false);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Giriş başarılı! Ana sayfaya yönlendiriliyorsunuz.',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const MainLayoutScreen()),
            (Route<dynamic> route) => false,
          );
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('E-posta veya şifre hatalı!'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var ekran = MediaQuery.of(context);
    final double yukseklik = ekran.size.height;
    final double genislik = ekran.size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 24.sp),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const WelcomeScreen()),
            );
          },
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6D5DF6), Colors.black],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: genislik * 0.05,
              vertical: yukseklik * 0.03,
            ),
            child: Card(
              elevation: 12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.r),
              ),
              color: Colors.white.withOpacity(0.98),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: genislik * 0.07,
                  vertical: yukseklik * 0.04,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Giriş Yap',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: genislik * 0.08,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: yukseklik * 0.01),
                      Text(
                        "Hesabınıza giriş yapmak için bilgilerinizi girin",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: genislik * 0.045,
                          color: Colors.black54,
                        ),
                      ),
                      SizedBox(height: yukseklik * 0.04),

                      Text(
                        'E-posta',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: GoogleFonts.poppins(fontSize: 16.sp),
                        decoration: const InputDecoration(
                          hintText: 'ornek@email.com',
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'E-posta alanı boş bırakılamaz!';
                          }
                          if (!RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          ).hasMatch(v)) {
                            return 'Geçerli bir e-posta adresi giriniz!';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: yukseklik * 0.025),

                      Text(
                        'Şifre',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TextFormField(
                        controller: sifreController,
                        obscureText: !sifreGoster,
                        style: GoogleFonts.poppins(fontSize: 16.sp),
                        decoration: InputDecoration(
                          hintText: 'Şifreniz',
                          suffixIcon: IconButton(
                            icon: Icon(
                              sifreGoster
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 20.sp,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              setState(() {
                                sifreGoster = !sifreGoster;
                              });
                            },
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Şifre alanı boş bırakılamaz!';
                          }
                          if (v.length < 8) {
                            return 'Şifre en az 8 karakter olmalı!';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: yukseklik * 0.03),

                      Container(
                        constraints: BoxConstraints(
                          minHeight: 55.h,
                          maxHeight: 70.h,
                        ),
                        child: ElevatedButton(
                          onPressed: isLoggingIn ? null : _performLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3D8BFF),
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
                          child:
                              isLoggingIn
                                  ? SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                  : Text(
                                    'Giriş Yap',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                        ),
                      ),
                      SizedBox(height: yukseklik * 0.03),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Hesabınız yok mu? ',
                            style: GoogleFonts.poppins(fontSize: 15.sp),
                          ),
                          MouseRegion(
                            onEnter: (_) => setState(() => uyeOlHover = true),
                            onExit: (_) => setState(() => uyeOlHover = false),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RegisterScreen(),
                                  ),
                                );
                              },
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF3D8BFF),
                                  fontWeight: FontWeight.bold,
                                  decoration:
                                      uyeOlHover
                                          ? TextDecoration.underline
                                          : TextDecoration.none,
                                  fontSize: 17.sp,
                                  letterSpacing: uyeOlHover ? 0.5.w : 0,
                                  shadows:
                                      uyeOlHover
                                          ? [
                                            Shadow(
                                              color: const Color(
                                                0xFF3D8BFF,
                                              ).withOpacity(0.2),
                                              blurRadius: 8.r,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                          : [],
                                ),
                                child: const Text('Üye Ol'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
