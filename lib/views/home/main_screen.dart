import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../home/home_screen.dart';
import '../search/search_screen.dart';
import '../profile/profile_screen.dart';
import '../admin/admin_main_screen.dart';
import '../../config/theme.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const SearchScreen(isInTabView: true),
    const ProfileScreen(isInTabView: true),
  ];

  @override
  Widget build(BuildContext context) {
    print('🏠 [MAIN_SCREEN] Building MainScreen...');
    final user = ref.watch(currentUserProvider);
    print('🏠 [MAIN_SCREEN] Current user: ${user?.email ?? 'null'}');
    print('🏠 [MAIN_SCREEN] User role: ${user?.role ?? 'null'}');

    // Check if user is admin and redirect to admin interface
    if (user?.role == UserRole.admin) {
      print('🏠 [MAIN_SCREEN] Admin user detected, redirecting to AdminMainScreen');
      return const AdminMainScreen();
    }

    print('🏠 [MAIN_SCREEN] Regular user, showing main navigation with ${_screens.length} screens');
    print('🏠 [MAIN_SCREEN] Current tab index: $_currentIndex');

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          print('🏠 [MAIN_SCREEN] Tab changed from $_currentIndex to $index');
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: AppTheme.primaryGreen,
        unselectedItemColor: AppTheme.textSecondary,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(IconlyLight.home),
            activeIcon: Icon(IconlyBold.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(IconlyLight.search),
            activeIcon: Icon(IconlyBold.search),
            label: 'Search',
          ),
          const BottomNavigationBarItem(
            icon: Icon(IconlyLight.profile),
            activeIcon: Icon(IconlyBold.profile),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
