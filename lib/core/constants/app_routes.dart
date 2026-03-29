class AppRoutes {
  static const String splash           = '/';
  static const String onboarding       = '/onboarding';
  static const String login            = '/login';
  static const String register         = '/register';

  // Customer
  static const String customerHome     = '/customer/home';
  static const String restaurantDetail = '/customer/restaurant';
  static const String cart             = '/customer/cart';
  static const String checkout         = '/customer/checkout';
  static const String orderTracking    = '/customer/tracking';
  static const String orderHistory     = '/customer/orders';

  // Seller
  static const String sellerDash       = '/seller/dashboard';
  static const String sellerOrders     = '/seller/orders';
  static const String menuManager      = '/seller/menu';
  static const String sellerProfile    = '/seller/profile';

  // Rider
  static const String riderDash        = '/rider/dashboard';
  static const String activeDelivery   = '/rider/delivery';
  static const String riderEarnings    = '/rider/earnings';
}