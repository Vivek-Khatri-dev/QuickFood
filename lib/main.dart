import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/constants/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';

// Screens
import 'features/splash/splash_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/customer/restaurant_detail/restaurant_detail_screen.dart';
import 'features/customer/cart/cart_screen.dart';
import 'features/customer/checkout/checkout_screen.dart';
import 'features/customer/order_tracking/order_tracking_screen.dart';
import 'features/seller/dashboard/seller_dashboard_screen.dart';
import 'features/seller/orders/seller_orders_screen.dart';
import 'features/rider/dashboard/rider_dashboard_screen.dart';

// Scaffolds with bottom nav
import 'shared/widgets/customer_scaffold.dart';
import 'shared/widgets/seller_scaffold.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  Get.put(AuthService(), permanent: true);
  Get.put(CartService(),  permanent: true);
  runApp(const QuickFoodApp());
}

class QuickFoodApp extends StatelessWidget {
  const QuickFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title:                  'QuickFood',
      debugShowCheckedModeBanner: false,
      theme:                  AppTheme.lightTheme,
      initialRoute:           AppRoutes.splash,
      getPages: [
        GetPage(name: AppRoutes.splash,
            page: () => const SplashScreen()),
        GetPage(name: AppRoutes.onboarding,
            page: () => const OnboardingScreen()),
        GetPage(name: AppRoutes.login,
            page: () => const LoginScreen()),
        GetPage(name: AppRoutes.register,
            page: () => const RegisterScreen()),

        // Customer — wrapped with bottom nav
        GetPage(name: AppRoutes.customerHome,
            page: () => const CustomerScaffold()),

        // Individual screens (no bottom nav needed)
        GetPage(name: AppRoutes.restaurantDetail,
            page: () => const RestaurantDetailScreen()),
        GetPage(name: AppRoutes.cart,
            page: () => const CartScreen()),
        GetPage(name: AppRoutes.checkout,
            page: () => const CheckoutScreen()),
        GetPage(name: AppRoutes.orderTracking,
            page: () => const OrderTrackingScreen()),

        // Seller — wrapped with bottom nav
        GetPage(name: AppRoutes.sellerDash,
            page: () => const SellerScaffold()),
        GetPage(name: AppRoutes.sellerOrders,
            page: () => const SellerOrdersScreen()),

        // Rider
        GetPage(name: AppRoutes.riderDash,
            page: () => const RiderDashboardScreen()),


      ],
    );
  }
}