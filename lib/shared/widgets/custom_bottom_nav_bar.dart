import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import for SystemNavigator
import 'package:flutter/cupertino.dart'; // Import for Cupertino icons
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/logger/app_logger.dart'; // Import AppLogger

class CustomBottomNavBar extends StatelessWidget {
  final Widget child;

  const CustomBottomNavBar({
    super.key,
    required this.child,
  });

  // Handle the phone's back button
  Future<bool> _onWillPop(BuildContext context) async {
    final String location = GoRouterState.of(context).uri.path;
    AppLogger.debug('📱 Back button pressed. Current location: $location');

    // If we are not on the home page, navigate to home
    if (location != '/home') {
      AppLogger.debug('📱 Not on home, navigating to /home');
      context.go('/home');
      return false; // Prevent app from closing
    }

    // If we ARE on the home page, show exit dialog
    AppLogger.debug('📱 On home, showing exit dialog');
    final bool? exit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit App?'),
        content: const Text('Are you sure you want to close the app?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // Stay in app
            child: const Text('NO'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true), // Exit app
            child: const Text('YES'),
          ),
        ],
      ),
    );

    // If user selected 'YES' (exit == true), close the app
    if (exit == true) {
      AppLogger.info('📱 User confirmed exit. Closing app.');
      await SystemNavigator.pop(); // Close the app
      return true;
    }

    // Otherwise (user selected 'NO' or dismissed dialog), stay in the app
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Use PopScope to intercept the back button
    return PopScope(
      canPop: false, // We will handle pop manually
      onPopInvoked: (didPop) async {
        if (didPop) {
          return; // Already popped (e.g., from dialog)
        }
        await _onWillPop(context);
      },
      child: Scaffold(
        body: child,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _calculateSelectedIndex(context),
          onTap: (index) => _onItemTapped(index, context),
          type: BottomNavigationBarType.fixed,
          // Added theme-aware styling
          backgroundColor: AppColors.surface(context),
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary(context),
          elevation: 8.0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.home),
              activeIcon: Icon(CupertinoIcons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.bag),
              activeIcon: Icon(CupertinoIcons.bag_fill),
              label: 'Shop',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.shopping_cart),
              activeIcon: Icon(CupertinoIcons.shopping_cart),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.person),
              activeIcon: Icon(CupertinoIcons.person_fill),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/products')) return 1;
    if (location.startsWith('/cart')) return 2;
    if (location.startsWith('/profile')) return 3;
    if (location.startsWith('/home')) return 0; // Updated to check for /home
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/products');
        break;
      case 2:
        context.go('/cart');
        break;
      case 3:
        context.go('/profile');
        break;
    }
  }
}