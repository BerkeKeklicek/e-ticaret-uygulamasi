// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'register_screen.dart';
import '../main_layout/main_layout_screen.dart';
import '../welcome/welcome_screen.dart';
import '../../viewmodels/auth_viewmodel.dart';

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

    final authViewModel = context.read<AuthViewModel>();
    await authViewModel.login(
      emailController.text.trim(),
      sifreController.text,
    );

    if (authViewModel.error == null && authViewModel.isLoggedIn) {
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
    } else if (authViewModel.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authViewModel.error!),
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
                  child: Consumer<AuthViewModel>(
                    builder: (context, authViewModel, child) {
                      return Column(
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
                              if (v.length < 6) {
                                return 'Şifre en az 6 karakter olmalıdır!';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: yukseklik * 0.04),

                          SizedBox(
                            height: 55.h,
                            child: ElevatedButton(
                              onPressed:
                                  authViewModel.isLoading
                                      ? null
                                      : _performLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6D5DF6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15.r),
                                ),
                              ),
                              child:
                                  authViewModel.isLoading
                                      ? SizedBox(
                                        height: 20.h,
                                        width: 20.w,
                                        child: const CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                      : Text(
                                        'Giriş Yap',
                                        style: GoogleFonts.poppins(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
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
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  color: Colors.black54,
                                ),
                              ),
                              MouseRegion(
                                onEnter:
                                    (_) => setState(() => uyeOlHover = true),
                                onExit:
                                    (_) => setState(() => uyeOlHover = false),
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => const RegisterScreen(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Üye Ol',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      color:
                                          uyeOlHover
                                              ? const Color(0xFF6D5DF6)
                                              : Colors.blue,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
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
