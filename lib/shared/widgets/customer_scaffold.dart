import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../features/customer/home/customer_home_screen.dart';
import '../../features/customer/order_tracking/order_history_screen.dart';
import '../../services/cart_service.dart';

class CustomerScaffold extends StatefulWidget {
  const CustomerScaffold({super.key});

  @override
  State<CustomerScaffold> createState() => _CustomerScaffoldState();
}

class _CustomerScaffoldState extends State<CustomerScaffold> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<CartService>()) {
      Get.put(CartService());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index:    _currentIndex,
        children: const [
          CustomerHomeScreen(),
          OrderHistoryScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex:        _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor:   AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type:                BottomNavigationBarType.fixed,
        backgroundColor:     Colors.white,
        elevation:           8,
        items: const [
          BottomNavigationBarItem(
            icon:  Icon(Icons.home_rounded),
            label: 'Home',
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