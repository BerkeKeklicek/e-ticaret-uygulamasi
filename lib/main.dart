import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/shop_store.dart';
import 'views/main_layout/main_layout_screen.dart';
import 'views/welcome/welcome_screen.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/cart_viewmodel.dart';
import 'viewmodels/product_viewmodel.dart';
import 'viewmodels/favorites_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/order_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Bootstrap());
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  Future<AuthViewModel> _start() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final auth = AuthViewModel();
    await auth.restore();
    return auth;
  }

  late Future<AuthViewModel> _session = _start();

  @override
  Widget build(BuildContext context) => FutureBuilder<AuthViewModel>(
    future: _session,
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return MaterialApp(
          home: Scaffold(
            body: Center(
              child:
                  snapshot.hasError
                      ? TextButton(
                        onPressed: () => setState(() => _session = _start()),
                        child: const Text('Oturum yüklenemedi. Tekrar dene'),
                      )
                      : const CircularProgressIndicator(),
            ),
          ),
        );
      }
      return ChangeNotifierProvider.value(
        value: snapshot.requireData,
        child: const SessionRoot(),
      );
    },
  );
}

class SessionRoot extends StatelessWidget {
  const SessionRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final owner = context.select<AuthViewModel, String?>((auth) => auth.owner);
    if (owner == null) return const MyApp();
    // Replace the navigator and all account-specific models together.
    return MultiProvider(
      key: ValueKey(owner),
      providers: [
        ChangeNotifierProvider(create: (_) => ShopStore(owner)),
        ChangeNotifierProvider(
          create: (context) => CartViewModel(context.read<ShopStore>()),
        ),
        ChangeNotifierProvider(
          create: (context) => OrderViewModel(context.read<ShopStore>()),
        ),
        ChangeNotifierProvider(create: (_) => ProductViewModel()),
        ChangeNotifierProvider(create: (_) => FavoritesViewModel(owner)),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
      ],
      child: const MyApp(signedIn: true),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.signedIn = false});
  final bool signedIn;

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
          home: signedIn ? const MainLayoutScreen() : const WelcomeScreen(),
        );
      },
    );
  }
}
