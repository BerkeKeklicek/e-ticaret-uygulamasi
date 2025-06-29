// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:eticaret/register_screen.dart';
import 'package:eticaret/login_screen.dart';
import 'package:eticaret/main_layout_screen.dart';
import 'package:eticaret/welcome_screen.dart';
import 'package:eticaret/user_service.dart';
import 'cart_cubit.dart';
import 'favorites_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    try {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    } catch (e) {
      // ignore: avoid_print
      print('SQLite başlatılamadı: $e');
    }
  }

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<CartCubit>(create: (_) => CartCubit()),
        BlocProvider<FavoritesCubit>(create: (_) => FavoritesCubit()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget _initialScreen = const Center(
    child: CircularProgressIndicator(color: Color(0xFF6D5DF6)),
  );

  @override
  void initState() {
    super.initState();
    _checkInitialScreen();
  }

  Future<void> _checkInitialScreen() async {
    final prefs = await SharedPreferences.getInstance();
    final bool hasLaunchedBefore = prefs.getBool('hasLaunchedBefore') ?? false;
    final bool isGuest = prefs.getBool('isGuest') ?? false;
    final userService = UserService();
    final loggedInUser = await userService.getLoggedInUser();

    setState(() {
      if (!hasLaunchedBefore) {
        _initialScreen = const WelcomeScreen();
        prefs.setBool('hasLaunchedBefore', true);
      } else {
        if (loggedInUser != null || isGuest) {
          _initialScreen = const MainLayoutScreen();
        } else {
          _initialScreen = const WelcomeScreen();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MaterialApp(
          title: 'E-Ticaret Uygulaması',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: const Color(0xFFFCFDF2),
            visualDensity: VisualDensity.adaptivePlatformDensity,
            fontFamily: GoogleFonts.poppins().fontFamily,
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6D5DF6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                textStyle: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
              hintStyle: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
              contentPadding: EdgeInsets.symmetric(
                vertical: 12.h,
                horizontal: 15.w,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(
                  color: Color(0xFF3D8BFF),
                  width: 1.5,
                ),
              ),
            ),
          ),
          home: _initialScreen,
        );
      },
      child: _initialScreen,
    );
  }
}
