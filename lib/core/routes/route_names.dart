class RouteNames {
  // Splash Route
  static const String splash = '/splash';  // <-- ADD THIS

  // Main Routes
  static const String home = '/home';      // <-- CHANGE from '/' to '/home'
  static const String products = '/products';
  static const String cart = '/cart';
  static const String profile = '/profile';
  static const String checkout = '/checkout';

  // Auth Routes
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String phoneLogin = '/phone-login';

  // Product Routes
  static const String productDetail = '/product/:id';
  static const String search = '/search';

  // Admin Routes
  static const String adminDashboard = '/admin';
  static const String adminProducts = '/admin/products';
  static const String adminAddProduct = '/admin/products/add';
  static const String adminEditProduct = '/admin/products/edit/:id';
  static const String adminOrders = '/admin/orders';
  static const String adminUsers = '/admin/users';

  // Helper methods
  static String productDetailRoute(String productId) => '/product/$productId';
  static String adminEditProductRoute(String productId) => '/admin/products/edit/$productId';
}