// ignore_for_file: use_build_context_synchronously, unused_local_variable

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:eticaret/user_service.dart';

class UpdateProfileOverlay extends StatefulWidget {
  final VoidCallback onProfileUpdated;

  const UpdateProfileOverlay({super.key, required this.onProfileUpdated});

  @override
  State<UpdateProfileOverlay> createState() => _UpdateProfileOverlayState();
}

class _UpdateProfileOverlayState extends State<UpdateProfileOverlay> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final surnameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final dobController = TextEditingController();
  DateTime? _selectedDate;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    nameController.dispose();
    surnameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      nameController.text = prefs.getString('name') ?? '';
      surnameController.text = prefs.getString('surname') ?? '';
      emailController.text = prefs.getString('email') ?? '';
      phoneController.text = prefs.getString('phone') ?? '';

      final String? dobString = prefs.getString('dob');
      if (dobString != null && dobString.isNotEmpty) {
        _selectedDate = DateTime.tryParse(dobString);
        if (_selectedDate != null) {
          dobController.text = DateFormat('dd.MM.yyyy').format(_selectedDate!);
        }
      } else {
        dobController.text = '';
      }
      _isLoading = false;
    });
  }

  Future<void> _updateProfile() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      final oldEmail = prefs.getString('email') ?? '';
      final newEmail = emailController.text.trim().toLowerCase();
      final users = prefs.getStringList('users') ?? [];
      // ignore: duplicate_ignore
      // ignore: unused_local_variable
      final password = '';
      final updatedUsers =
          users
              .where((u) => !u.split('|')[0].contains(oldEmail.toLowerCase()))
              .toList();
      final oldUser = users.firstWhere(
        (u) => u.split('|')[0] == oldEmail.toLowerCase(),
        orElse: () => '',
      );
      String userPassword = '';
      if (oldUser.isNotEmpty && oldUser.split('|').length > 1) {
        userPassword = oldUser.split('|')[1];
      }
      updatedUsers.add('$newEmail|$userPassword');
      await prefs.setStringList('users', updatedUsers);
      await prefs.setString('logged_in_user', newEmail);
      await prefs.setString('name', nameController.text);
      await prefs.setString('surname', surnameController.text);
      await prefs.setString('email', newEmail);
      await prefs.setString('phone', phoneController.text);
      if (_selectedDate != null) {
        await prefs.setString('dob', _selectedDate!.toIso8601String());
      } else {
        await prefs.remove('dob');
      }
      final oldEmailKey = oldEmail.toLowerCase();
      final oldName = prefs.getString('profile_${oldEmailKey}_name') ?? '';
      final oldSurname =
          prefs.getString('profile_${oldEmailKey}_surname') ?? '';
      final oldPhone = prefs.getString('profile_${oldEmailKey}_phone') ?? '';
      final oldDob = prefs.getString('profile_${oldEmailKey}_dob') ?? '';
      final newEmailKey = newEmail;
      await prefs.setString('profile_${newEmailKey}_name', nameController.text);
      await prefs.setString(
        'profile_${newEmailKey}_surname',
        surnameController.text,
      );
      await prefs.setString('profile_${newEmailKey}_email', newEmailKey);
      await prefs.setString(
        'profile_${newEmailKey}_phone',
        phoneController.text,
      );
      if (_selectedDate != null) {
        await prefs.setString(
          'profile_${newEmailKey}_dob',
          _selectedDate!.toIso8601String(),
        );
      } else {
        await prefs.remove('profile_${newEmailKey}_dob');
      }
      await prefs.remove('profile_${oldEmailKey}_name');
      await prefs.remove('profile_${oldEmailKey}_surname');
      await prefs.remove('profile_${oldEmailKey}_email');
      await prefs.remove('profile_${oldEmailKey}_phone');
      await prefs.remove('profile_${oldEmailKey}_dob');
      final userService = UserService();
      await userService.saveUserProfile(newEmail, {
        'name': nameController.text,
        'surname': surnameController.text,
        'email': newEmail,
        'phone': phoneController.text,
        'dob': _selectedDate != null ? _selectedDate!.toIso8601String() : '',
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profil başarıyla güncellendi!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
      widget.onProfileUpdated();
      Navigator.of(context).pop();
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6D5DF6),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF3D8BFF),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        dobController.text = DateFormat('dd.MM.yyyy').format(_selectedDate!);
      });
    }
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType inputType = TextInputType.text,
    String? Function(String?)? validator,
    // ignore: unused_element_parameter
    bool obscure = false,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    bool readOnly = false,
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
          keyboardType: inputType,
          style: GoogleFonts.poppins(fontSize: 16.sp),
          decoration: InputDecoration(
            hintText: 'Lütfen $label girin',
            suffixIcon: suffixIcon,
          ),
          validator: validator,
          inputFormatters: inputFormatters,
          readOnly: readOnly,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      titlePadding: EdgeInsets.zero,
      contentPadding: EdgeInsets.zero,
      insetPadding: EdgeInsets.all(16.w),
      backgroundColor: Colors.transparent,
      content: Container(
        width: 0.9.sw,
        height: 0.8.sh,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child:
            _isLoading
                ? Center(
                  child: CircularProgressIndicator(
                    color: const Color(0xFF6D5DF6),
                  ),
                )
                : Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 20.h,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            icon: Icon(
                              Icons.close,
                              size: 28.sp,
                              color: Colors.grey,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        Text(
                          'Hesap Bilgilerini Güncelle',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 20.h),
                        _buildTextField(
                          'Ad',
                          nameController,
                          validator: (v) {
                            return null;
                          },
                        ),
                        SizedBox(height: 15.h),
                        _buildTextField(
                          'Soyad',
                          surnameController,
                          validator: (v) {
                            return null;
                          },
                        ),
                        SizedBox(height: 15.h),
                        _buildTextField(
                          'E-posta',
                          emailController,
                          inputType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v != null &&
                                v.isNotEmpty &&
                                !RegExp(
                                  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                ).hasMatch(v)) {
                              return 'Geçerli bir e-posta adresi giriniz!';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15.h),
                        _buildTextField(
                          'Telefon',
                          phoneController,
                          inputType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            PhoneNumberFormatter(),
                          ],
                          readOnly: true,
                          validator: (v) {
                            if (v != null && v.isNotEmpty) {
                              String cleanedNumber = v.replaceAll(
                                RegExp(r'\D'),
                                '',
                              );
                              if (cleanedNumber.length != 10 ||
                                  !cleanedNumber.startsWith('5')) {
                                return 'Geçerli bir telefon numarası giriniz (örn: 5XX XXX XX XX)!';
                              }
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15.h),
                        Column(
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
                              controller: dobController,
                              style: GoogleFonts.poppins(fontSize: 16.sp),
                              decoration: InputDecoration(
                                hintText: 'Doğum tarihi giriniz',
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 20.sp,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () => _selectDate(context),
                                ),
                              ),
                              onTap: () => _selectDate(context),
                            ),
                          ],
                        ),
                        SizedBox(height: 25.h),
                        ElevatedButton(
                          onPressed: _updateProfile,
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(double.infinity, 55.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                            backgroundColor: const Color(0xFF6D5DF6),
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            'Güncelle',
                            style: GoogleFonts.poppins(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      ),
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
