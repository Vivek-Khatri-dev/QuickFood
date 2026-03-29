import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../models/order_model.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final Rx<OrderModel?> order = Rx<OrderModel?>(null);
  final RxBool isLoading      = true.obs;

  late String orderId;

  @override
  void initState() {
    super.initState();
    orderId = Get.arguments as String;
    _listenToOrder();
  }

  void _listenToOrder() {
    _db.ref('orders/$orderId').onValue.listen((event) {
      if (event.snapshot.exists && event.snapshot.value != null) {
        order.value = OrderModel.fromMap(
          Map<String, dynamic>.from(event.snapshot.value as Map),
        );
      }
      isLoading.value = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Track Order'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white, size: 18),
          onPressed: () =>
              Get.offAllNamed(AppRoutes.customerHome),
        ),
      ),
      body: Obx(() {
        if (isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
                color: AppColors.primary),
          );
        }
        if (order.value == null) {
          return const Center(child: Text('Order not found'));
        }
        return _buildContent(order.value!);
      }),
    );
  }

  Widget _buildContent(OrderModel o) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Status card
          Container(
            width:   double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _statusColor(o.status),
                  _statusColor(o.status).withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(
                  _statusIcon(o.status),
                  color: Colors.white,
                  size:  56,
                ),
                const SizedBox(height: 16),
                Text(
                  _statusTitle(o.status),
                  style: const TextStyle(
                    color:      Colors.white,
                    fontSize:   22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _statusDescription(o.status),
                  style: TextStyle(
                    color:    Colors.white.withOpacity(0.85),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (o.riderName != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                            Icons.delivery_dining_rounded,
                            color: Colors.white,
                            size:  18),
                        const SizedBox(width: 8),
                        Text(
                          'Rider: ${o.riderName}',
                          style: const TextStyle(
                            color:      Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Progress steps
          _buildProgressSteps(o.status),
          const SizedBox(height: 20),

          // Order details
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:        Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Order Details',
                  style: TextStyle(
                    fontSize:   16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ...o.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Text(
                        '${item.quantity}x',
                        style: const TextStyle(
                          color:    AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.name,
                          style:
                          const TextStyle(fontSize: 13),
                        ),
                      ),
                      Text(
                        'PKR ${item.total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize:   13,
                        ),
                      ),
                    ],
                  ),
                )),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Paid',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize:   15,
                      ),
                    ),
                    Text(
                      'PKR ${o.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize:   16,
                        color:      AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Delivery address
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:        Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                      Icons.location_on_rounded,
                      color: AppColors.primary,
                      size:  22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Delivery Address',
                        style: TextStyle(
                          color:    AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        o.deliveryAddress,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize:   14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Progress steps ─────────────────────────────────────────────────────────
  Widget _buildProgressSteps(OrderStatus status) {
    final steps = [
      {'label': 'Order Placed',    'status': OrderStatus.pending},
      {'label': 'Accepted',        'status': OrderStatus.accepted},
      {'label': 'Preparing',       'status': OrderStatus.preparing},
      {'label': 'On the way',      'status': OrderStatus.picked_up},
      {'label': 'Delivered',       'status': OrderStatus.delivered},
    ];

    final currentIndex = steps.indexWhere(
            (s) => s['status'] == status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: List.generate(steps.length, (i) {
          final isDone    = i <= currentIndex;
          final isActive  = i == currentIndex;
          final isLast    = i == steps.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Circle + line
              Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width:  28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDone
                          ? AppColors.primary
                          : AppColors.cardBg,
                      border: Border.all(
                        color: isDone
                            ? AppColors.primary
                            : Colors.grey.shade300,
                        width: 2,
                      ),
                    ),
                    child: isDone
                        ? const Icon(Icons.check,
                        color: Colors.white, size: 14)
                        : null,
                  ),
                  if (!isLast)
                    Container(
                      width:  2,
                      height: 32,
                      color: isDone && i < currentIndex
                          ? AppColors.primary
                          : Colors.grey.shade200,
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  steps[i]['label'] as String,
                  style: TextStyle(
                    fontSize:   14,
                    fontWeight: isActive
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: isDone
                        ? AppColors.textPrimary
                        : AppColors.textLight,
                  ),
                ),
              ),
              if (isActive) ...[
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Current',
                    style: TextStyle(
                      color:      AppColors.primary,
                      fontSize:   11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          );
        }),
      ),
    );
  }

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:   return AppColors.warning;
      case OrderStatus.accepted:  return AppColors.info;
      case OrderStatus.preparing: return AppColors.secondary;
      case OrderStatus.picked_up: return AppColors.riderColor;
      case OrderStatus.delivered: return AppColors.success;
      case OrderStatus.cancelled: return AppColors.error;
    }
  }

  IconData _statusIcon(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:   return Icons.receipt_long_rounded;
      case OrderStatus.accepted:  return Icons.thumb_up_rounded;
      case OrderStatus.preparing: return Icons.kitchen_rounded;
      case OrderStatus.picked_up: return Icons.delivery_dining_rounded;
      case OrderStatus.delivered: return Icons.check_circle_rounded;
      case OrderStatus.cancelled: return Icons.cancel_rounded;
    }
  }

  String _statusTitle(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:   return 'Order Placed!';
      case OrderStatus.accepted:  return 'Order Accepted';
      case OrderStatus.preparing: return 'Being Prepared';
      case OrderStatus.picked_up: return 'On the Way!';
      case OrderStatus.delivered: return 'Delivered!';
      case OrderStatus.cancelled: return 'Order Cancelled';
    }
  }

  String _statusDescription(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return 'Waiting for restaurant to confirm';
      case OrderStatus.accepted:
        return 'Restaurant has accepted your order';
      case OrderStatus.preparing:
        return 'Your food is being prepared';
      case OrderStatus.picked_up:
        return 'Rider is heading to your location';
      case OrderStatus.delivered:
        return 'Enjoy your meal!';
      case OrderStatus.cancelled:
        return 'Your order was cancelled';
    }
  }
}