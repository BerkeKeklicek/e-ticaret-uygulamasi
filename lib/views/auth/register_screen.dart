// ignore_for_file: unused_import, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'login_screen.dart';
import '../welcome/welcome_screen.dart';
import '../../viewmodels/auth_viewmodel.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final adController = TextEditingController();
  final soyadController = TextEditingController();
  final emailController = TextEditingController();
  final sifreController = TextEditingController();
  final sifreTekrarController = TextEditingController();
  final telefonController = TextEditingController();
  DateTime? dogumTarihi;
  bool sozlesmeOnay = false;
  bool sozlesmeError = false;
  bool girisHover = false;
  bool _obscureSifre = true;
  bool _obscureSifreTekrar = true;

  @override
  void dispose() {
    adController.dispose();
    soyadController.dispose();
    emailController.dispose();
    sifreController.dispose();
    sifreTekrarController.dispose();
    telefonController.dispose();
    super.dispose();
  }

  void _showPrivacyPolicyDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          title: Text(
            'Gizlilik Sözleşmesi',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 20.sp,
            ),
          ),
          content: SingleChildScrollView(
            child: Text(
              'Bu gizlilik sözleşmesi, kişisel verilerinizin nasıl toplandığını, kullanıldığını, paylaşıldığını ve korunduğunu açıklar. Uygulamamızı kullanarak, bu sözleşmenin şartlarını kabul etmiş olursunuz. Verileriniz, hizmet kalitesini artırmak, size özel teklifler sunmak ve yasal yükümlülüklerimizi yerine getirmek amacıyla kullanılmaktadır. Üçüncü taraf hizmet sağlayıcılarla yalnızca gerekli olduğu durumlarda ve gizlilik standartlarına uygun olarak veri paylaşılabilir. Verilerinizin güvenliği için en son teknolojiler kullanılmaktadır. Herhangi bir sorunuz olursa lütfen bizimle iletişime geçmekten çekinmeyin.',
              style: GoogleFonts.poppins(fontSize: 14.sp),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Kapat',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF3D8BFF),
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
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
                        'Kayıt Ol',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: genislik * 0.08,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: yukseklik * 0.01),
                      Text(
                        "Türkiye'nin en büyük e-ticaret sitesine kayıt olun ve tüm özelliklerden yararlanın",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: genislik * 0.045,
                          color: Colors.black54,
                        ),
                      ),
                      SizedBox(height: yukseklik * 0.04),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Ad *',
                              'Adınız',
                              adController,
                              textCapitalization: TextCapitalization.words,
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: _buildTextField(
                              'Soyad *',
                              'Soyadınız',
                              soyadController,
                              textCapitalization: TextCapitalization.words,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: yukseklik * 0.025),

                      _buildTextField(
                        'E-posta *',
                        'ornek@email.com',
                        emailController,
                        inputType: TextInputType.emailAddress,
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

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Şifre *',
                              'En az 8 karakter',
                              sifreController,
                              obscure: _obscureSifre,
                              inputFormatters: [
                                FilteringTextInputFormatter.deny(RegExp(r'\s')),
                              ],
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureSifre
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  size: 20.sp,
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureSifre = !_obscureSifre;
                                  });
                                },
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Şifre alanı boş bırakılamaz!';
                                }
                                if (v.length < 8) {
                                  return 'Şifre en az 8 karakter olmalı!';
                                }
                                if (!RegExp(
                                  r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9]).{8,}$',
                                ).hasMatch(v)) {
                                  return 'Şifre en az bir büyük, bir küçük harf ve sayı içermelidir!';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: _buildTextField(
                              'Şifre Tekrar *',
                              'Şifrenizi tekrar girin',
                              sifreTekrarController,
                              obscure: _obscureSifreTekrar,
                              inputFormatters: [
                                FilteringTextInputFormatter.deny(RegExp(r'\s')),
                              ],
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureSifreTekrar
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  size: 20.sp,
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureSifreTekrar = !_obscureSifreTekrar;
                                  });
                                },
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Şifre tekrar boş bırakılamaz!';
                                }
                                if (v != sifreController.text) {
                                  return 'Şifreler eşleşmiyor!';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: yukseklik * 0.025),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Telefon *',
                              '5XX XXX XX XX',
                              telefonController,
                              inputType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                PhoneNumberFormatter(),
                              ],
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Telefon numarası boş bırakılamaz!';
                                }
                                String cleanedNumber = v.replaceAll(
                                  RegExp(r'\D'),
                                  '',
                                );
                                if (cleanedNumber.length != 10 ||
                                    !cleanedNumber.startsWith('5')) {
                                  return 'Geçerli bir telefon numarası giriniz (örn: 5XX XXX XX XX)!';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Doğum Tarihi',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                TextFormField(
                                  readOnly: true,
                                  controller: TextEditingController(
                                    text:
                                        dogumTarihi == null
                                            ? ''
                                            : '${dogumTarihi!.day.toString().padLeft(2, '0')}.${dogumTarihi!.month.toString().padLeft(2, '0')}.${dogumTarihi!.year}',
                                  ),
                                  style: GoogleFonts.poppins(fontSize: 16.sp),
                                  decoration: InputDecoration(
                                    hintText: 'gg.aa.yyyy',
                                    suffixIcon: Icon(
                                      Icons.calendar_today_outlined,
                                      size: 20.sp,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  onTap: () async {
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(FocusNode());
                                    final secilen = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime(2000, 1, 1),
                                      firstDate: DateTime(1900),
                                      lastDate: DateTime.now(),
                                      builder: (context, child) {
                                        return Theme(
                                          data: ThemeData.light().copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                                  primary: Color(0xFF6D5DF6),
                                                  onPrimary: Colors.white,
                                                  surface: Colors.white,
                                                  onSurface: Colors.black87,
                                                ),
                                            textButtonTheme:
                                                TextButtonThemeData(
                                                  style: TextButton.styleFrom(
                                                    foregroundColor:
                                                        const Color(0xFF3D8BFF),
                                                  ),
                                                ),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (secilen != null) {
                                      setState(() {
                                        dogumTarihi = secilen;
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: yukseklik * 0.025),

                      Row(
                        children: [
                          Checkbox(
                            value: sozlesmeOnay,
                            onChanged: (val) {
                              setState(() {
                                sozlesmeOnay = val ?? false;
                                if (sozlesmeOnay) sozlesmeError = false;
                              });
                            },
                            activeColor: const Color(0xFF6D5DF6),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: _showPrivacyPolicyDialog,
                              child: Text(
                                'Üyelik sözleşmesini okudum, onaylıyorum',
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  color: Colors.black87,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (sozlesmeError)
                        Padding(
                          padding: EdgeInsets.only(left: 8.w, bottom: 8.h),
                          child: Text(
                            'Üyelik sözleşmesini kabul etmelisiniz!',
                            style: GoogleFonts.poppins(
                              color: Colors.red,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                      SizedBox(height: yukseklik * 0.02),

                      Consumer<AuthViewModel>(
                        builder: (context, authViewModel, child) {
                          return Container(
                            constraints: BoxConstraints(
                              minHeight: 55.h,
                              maxHeight: 70.h,
                            ),
                            child: ElevatedButton(
                              onPressed:
                                  authViewModel.isLoading
                                      ? null
                                      : () async {
                                        setState(() {
                                          sozlesmeError = false;
                                        });

                                        if (_formKey.currentState!.validate()) {
                                          if (!sozlesmeOnay) {
                                            setState(() {
                                              sozlesmeError = true;
                                            });
                                            return;
                                          }

                                          final fullName =
                                              '${adController.text} ${soyadController.text}'
                                                  .trim();

                                          await authViewModel.register(
                                            fullName,
                                            emailController.text.trim(),
                                            sifreController.text,
                                          );

                                          if (!context.mounted) return;
                                          if (authViewModel.error == null) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: const Text(
                                                  'Kayıt başarılı! Giriş ekranına yönlendiriliyorsunuz.',
                                                ),
                                                behavior:
                                                    SnackBarBehavior.floating,
                                                duration: const Duration(
                                                  seconds: 2,
                                                ),
                                                backgroundColor: Colors.green,
                                              ),
                                            );

                                            Future.delayed(
                                              const Duration(seconds: 2),
                                              () {
                                                if (!context.mounted) return;
                                                Navigator.pushReplacement(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder:
                                                        (_) =>
                                                            const LoginScreen(),
                                                  ),
                                                );
                                              },
                                            );
                                          } else if (authViewModel.error !=
                                              null) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  authViewModel.error!,
                                                ),
                                                backgroundColor: Colors.red,
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                          }
                                        }
                                      },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF6D5DF6),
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
                                  authViewModel.isLoading
                                      ? SizedBox(
                                        height: 20.h,
                                        width: 20.w,
                                        child: const CircularProgressIndicator(
                                          color: Color(0xFF6D5DF6),
                                          strokeWidth: 2,
                                        ),
                                      )
                                      : Text(
                                        'Kayıt Ol',
                                        style: GoogleFonts.poppins(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: yukseklik * 0.03),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Zaten üye misiniz? ',
                            style: GoogleFonts.poppins(fontSize: 15.sp),
                          ),
                          MouseRegion(
                            onEnter: (_) => setState(() => girisHover = true),
                            onExit: (_) => setState(() => girisHover = false),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                );
                              },
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF3D8BFF),
                                  fontWeight: FontWeight.bold,
                                  decoration:
                                      girisHover
                                          ? TextDecoration.underline
                                          : TextDecoration.none,
                                  fontSize: 17.sp,
                                  letterSpacing: girisHover ? 0.5.w : 0,
                                  shadows:
                                      girisHover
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
                                child: const Text('Giriş Yap'),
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

  Widget _buildTextField(
    String label,
    String hint,
    TextEditingController controller, {
    TextInputType inputType = TextInputType.text,
    String? Function(String?)? validator,
    bool obscure = false,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14.sp,
          ),
        ),
        SizedBox(height: 6.h),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: inputType,
          style: GoogleFonts.poppins(fontSize: 16.sp),
          decoration: InputDecoration(hintText: hint, suffixIcon: suffixIcon),
          validator:
              validator ??
              (v) {
                if (v == null || v.isEmpty) return '$label boş bırakılamaz!';
                return null;
              },
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
        ),
      ],
    );
  }
}

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();

    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    if (text.length > 10) {
      return oldValue;
    }

    if (text.isNotEmpty && text[0] != '5' && text.length == 1) {
      return oldValue;
    }

    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      if (i == 2 || i == 5 || i == 7) {
        if (text.length > i + 1) {
          buffer.write(' ');
        }
      }
    }

    final formattedText = buffer.toString();
    return newValue.copyWith(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}
