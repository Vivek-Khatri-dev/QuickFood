import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../models/order_model.dart';
import '../../../services/auth_service.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() =>
      _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final FirebaseDatabase _db       = FirebaseDatabase.instance;
  final RxList<OrderModel> orders  = <OrderModel>[].obs;
  final RxBool isLoading           = true.obs;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final uid  = Get.find<AuthService>().firebaseUser.value?.uid;
      if (uid == null) return;

      final snap = await _db.ref('orders').get();
      if (!snap.exists || snap.value == null) return;

      final data = Map<String, dynamic>.from(snap.value as Map);
      final list = data.values
          .map((v) => OrderModel.fromMap(
        Map<String, dynamic>.from(v as Map),
      ))
          .where((o) => o.customerId == uid)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      orders.value = list;
    } catch (e) {
      debugPrint('Load orders error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Orders')),
      body: Obx(() {
        if (isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
                color: AppColors.primary),
          );
        }
        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long_outlined,
                    size: 72, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text(
                  'No orders yet',
                  style: TextStyle(
                    fontSize:   18,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your order history will appear here',
                  style: TextStyle(
                      color: AppColors.textLight, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (_, i) {
            final o = orders[i];
            return GestureDetector(
              onTap: () => Get.toNamed(
                AppRoutes.orderTracking,
                arguments: o.id,
              ),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:        Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color:      Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset:     const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                          Icons.receipt_long_rounded,
                          color: AppColors.primary,
                          size:  24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            o.restaurantName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize:   14,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${o.items.length} item${o.items.length > 1 ? 's' : ''} · PKR ${o.total.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color:    AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _StatusBadge(status: o.status),
                        const SizedBox(height: 4),
                        const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size:  14,
                            color: AppColors.textLight),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _color(status);
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          color:      color,
          fontSize:   10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Color _color(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:   return AppColors.warning;
      case OrderStatus.accepted:  return AppColors.info;
      case OrderStatus.preparing: return AppColors.secondary;
      case OrderStatus.picked_up: return AppColors.riderColor;
      case OrderStatus.delivered: return AppColors.success;
      case OrderStatus.cancelled: return AppColors.error;
    }
  }
}