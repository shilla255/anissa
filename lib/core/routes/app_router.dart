import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/forget_password_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/products/presentation/pages/products_page.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../shared/widgets/custom_bottom_nav_bar.dart';
import 'route_names.dart';
import '../../features/auth/presentation/pages/phone_login_page.dart';

import '../../features/checkout/presentation/pages/checkout_page.dart'; // <-- IMPORT CHECKOUT PAGE

// NOTE: Since the Admin and Search page files were not provided,
// a simple Scaffold widget is used as a placeholder for their routes
// to ensure the router configuration is complete and runnable.




import '../../features/splash/presentation/splash_page.dart';  // <-- ADD THIS IMPORT


class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.splash,
    // Add redirect to handle '/' navigation
    redirect: (context, state) {
      // Redirect root '/' to '/home'
      if (state.uri.path == '/') {
        return RouteNames.home;
      }
      return null; // No redirect needed
    },
    routes: [
      // SPLASH ROUTE (Full Screen - No Bottom Nav)
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),

      // AUTH ROUTES (Full Screen - No Bottom Nav)
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.signup,
        builder: (context, state) => const SignupPage(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: RouteNames.phoneLogin,
        builder: (context, state) => const PhoneLoginPage(),
      ),

      // SHELL ROUTE with Bottom Navigation (Main App Pages)
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return CustomBottomNavBar(child: child);
        },
        routes: [
          // Home
          GoRoute(
            path: RouteNames.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomePage(),
            ),
          ),

          // Products/Shop
          GoRoute(
            path: RouteNames.products,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProductsPage(),
            ),
          ),

          // Cart
          GoRoute(
            path: RouteNames.cart,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CartPage(),
            ),
          ),

          // Profile
          GoRoute(
            path: RouteNames.profile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfilePage(),
            ),
          ),
        ],
      ),

      // INDEPENDENT ROUTES (Full Screen - Outside Shell)

      // Product Detail
      GoRoute(
        path: RouteNames.productDetail,
        builder: (context, state) {
          final productId = state.pathParameters['id']!;
          return ProductDetailPage(productId: productId);
        },
      ),

      // Checkout Page
      GoRoute(
        path: RouteNames.checkout,
        builder: (context, state) => const CheckoutPage(),
      ),

      // Search
      GoRoute(
        path: RouteNames.search,
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Search')),
          body: const Center(child: Text('Search Page Placeholder')),
        ),
      ),

      // ADMIN ROUTES
      GoRoute(
        path: RouteNames.adminDashboard,
        name: RouteNames.adminDashboard,
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Admin Dashboard')),
          body: const Center(child: Text('Admin Dashboard Page Placeholder')),
        ),
        routes: [
          // Admin Products List
          GoRoute(
            path: 'products',
            name: RouteNames.adminProducts,
            builder: (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Admin Products')),
              body: const Center(child: Text('Admin Products List Page Placeholder')),
            ),
            routes: [
              // Admin Add Product
              GoRoute(
                path: 'add',
                name: RouteNames.adminAddProduct,
                builder: (context, state) => Scaffold(
                  appBar: AppBar(title: const Text('Add Product')),
                  body: const Center(child: Text('Admin Add Product Page Placeholder')),
                ),
              ),
              // Admin Edit Product
              GoRoute(
                path: 'edit/:id',
                name: RouteNames.adminEditProduct,
                builder: (context, state) {
                  final productId = state.pathParameters['id']!;
                  return Scaffold(
                    appBar: AppBar(title: const Text('Edit Product')),
                    body: Center(child: Text('Admin Edit Product Page Placeholder: $productId')),
                  );
                },
              ),
            ],
          ),
          // Admin Orders
          GoRoute(
            path: 'orders',
            name: RouteNames.adminOrders,
            builder: (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Admin Orders')),
              body: const Center(child: Text('Admin Orders Page Placeholder')),
            ),
          ),
          // Admin Users
          GoRoute(
            path: 'users',
            name: RouteNames.adminUsers,
            builder: (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Admin Users')),
              body: const Center(child: Text('Admin Users Page Placeholder')),
            ),
          ),
        ],
      ),
    ],
  );
}