import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../features/seller/dashboard/seller_dashboard_screen.dart';
import '../../features/seller/orders/seller_orders_screen.dart';
import '../../services/seller_service.dart';

class SellerScaffold extends StatefulWidget {
  const SellerScaffold({super.key});

  @override
  State<SellerScaffold> createState() => _SellerScaffoldState();
}

class _SellerScaffoldState extends State<SellerScaffold> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<SellerService>()) {
      Get.put(SellerService());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          SellerDashboardScreen(),
          SellerOrdersScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex:        _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor:   AppColors.sellerColor,
        unselectedItemColor: AppColors.textSecondary,
        type:                BottomNavigationBarType.fixed,
        backgroundColor:     Colors.white,
        elevation:           8,
        items: const [
          BottomNavigationBarItem(
            icon:  Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon:  Icon(Icons.receipt_long_rounded),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}