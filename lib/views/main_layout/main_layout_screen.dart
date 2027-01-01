import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../store_ui.dart';
import '../home/home_screen.dart';
import '../cart/cart_screen.dart';
import '../favorites/favorites_screen.dart';
import '../profile/profile_screen.dart';

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});
  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  final pages = PageController();
  int current = 0;
  void go(int index) => pages.jumpToPage(index);
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartViewModel, int>((m) => m.itemCount);
    Widget bag(IconData icon) => Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: pine,
      child: Icon(icon),
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: PageView(
              controller: pages,
              onPageChanged: (i) => setState(() => current = i),
              children: [
                HomeScreen(onCartUpdated: () => go(2)),
                FavoritesScreen(onCartUpdated: () => go(2)),
                CartScreen(
                  onOrderCompleted: () => go(3),
                  onExplore: () => go(0),
                ),
                const ProfileScreen(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith(
            (s) =>
                type(12, color: s.contains(WidgetState.selected) ? pine : soft),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? pine : soft,
              size: 23,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: current,
          onDestinationSelected: go,
          height: 72,
          backgroundColor: Colors.white,
          indicatorColor: mist,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Keşfet',
            ),
            const NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favoriler',
            ),
            NavigationDestination(
              icon: bag(Icons.shopping_bag_outlined),
              selectedIcon: bag(Icons.shopping_bag),
              label: 'Sepet',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
