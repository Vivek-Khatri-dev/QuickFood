import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/order_model.dart';
import '../../../services/seller_service.dart';

class SellerOrdersScreen extends StatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  State<SellerOrdersScreen> createState() =>
      _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseDatabase _db            = FirebaseDatabase.instance;
  final RxList<OrderModel> activeOrders = <OrderModel>[].obs;
  final RxList<OrderModel> pastOrders   = <OrderModel>[].obs;
  final RxBool isLoading                = true.obs;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _startListening();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _startListening() {
    final seller = Get.find<SellerService>();

    if (seller.myRestaurant.value == null) {
      ever(seller.myRestaurant, (restaurant) {
        if (restaurant != null) {
          _listenOrders(restaurant.id);
        }
      });
      seller.loadMyRestaurant();
    } else {
      _listenOrders(seller.myRestaurant.value!.id);
    }
  }

  void _listenOrders(String rid) {
    _db.ref('restaurant_orders/$rid').onValue.listen(
          (event) {
        if (!event.snapshot.exists ||
            event.snapshot.value == null) {
          activeOrders.clear();
          pastOrders.clear();
          isLoading.value = false;
          return;
        }

        try {
          final data = Map<String, dynamic>.from(
              event.snapshot.value as Map);

          final all = data.values
              .map((v) => OrderModel.fromMap(
            Map<String, dynamic>.from(v as Map),
          ))
              .toList()
            ..sort((a, b) =>
                b.createdAt.compareTo(a.createdAt));

          activeOrders.value = all
              .where((o) =>
          o.status == OrderStatus.pending ||
              o.status == OrderStatus.accepted ||
              o.status == OrderStatus.preparing ||
              o.status == OrderStatus.picked_up)
              .toList();

          pastOrders.value = all
              .where((o) =>
          o.status == OrderStatus.delivered ||
              o.status == OrderStatus.cancelled)
              .toList();
        } catch (e) {
          debugPrint('Error parsing orders: $e');
        }

        isLoading.value = false;
      },
      onError: (e) {
        debugPrint('Orders listener error: $e');
        isLoading.value = false;
      },
    );
  }

  Future<void> _updateStatus(
      OrderModel order, OrderStatus newStatus) async {
    try {
      final seller = Get.find<SellerService>();
      final rid    = seller.myRestaurant.value?.id;
      if (rid == null) return;

      final updates = <String, dynamic>{
        'restaurant_orders/$rid/${order.id}/status':
        newStatus.name,
        'orders/${order.id}/status':
        newStatus.name,
        'pending_orders/${order.id}/status':
        newStatus.name,
      };

      await _db.ref().update(updates);

      Get.snackbar(
        'Updated ✅',
        'Order is now ${newStatus.name}',
        backgroundColor: AppColors.success,
        colorText:       Colors.white,
        snackPosition:   SnackPosition.BOTTOM,
        margin:          const EdgeInsets.all(16),
      );
    } catch (e) {
      debugPrint('Update status error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Orders'),
        bottom: TabBar(
          controller:           _tabController,
          indicatorColor:       Colors.white,
          labelColor:           Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: Obx(() {
        if (isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
                color: AppColors.sellerColor),
          );
        }
        return TabBarView(
          controller: _tabController,
          children: [
            _buildList(activeOrders, isActive: true),
            _buildList(pastOrders,   isActive: false),
          ],
        );
      }),
    );
  }

  Widget _buildList(RxList<OrderModel> orders,
      {required bool isActive}) {
    return Obx(() {
      if (orders.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                isActive
                    ? 'No active orders right now'
                    : 'No past orders yet',
                style: const TextStyle(
                    color:    AppColors.textSecondary,
                    fontSize: 15),
              ),
              if (isActive) ...[
                const SizedBox(height: 8),
                const Text(
                  'New orders appear here automatically',
                  style: TextStyle(
                      color:    AppColors.textLight,
                      fontSize: 13),
                ),
              ],
            ],
          ),
        );
      }

      return RefreshIndicator(
        color:     AppColors.sellerColor,
        onRefresh: () async => _startListening(),
        child: ListView.builder(
          padding:   const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (_, i) => _OrderCard(
            order:       orders[i],
            isActive:    isActive,
            onAccept:    () => _updateStatus(
                orders[i], OrderStatus.accepted),
            onPreparing: () => _updateStatus(
                orders[i], OrderStatus.preparing),
            onCancel:    () => _updateStatus(
                orders[i], OrderStatus.cancelled),
          ),
        ),
      );
    });
  }
}

// ── Order Card ────────────────────────────────────────────────────────────────
class _OrderCard extends StatelessWidget {
  final OrderModel   order;
  final bool         isActive;
  final VoidCallback onAccept;
  final VoidCallback onPreparing;
  final VoidCallback onCancel;

  const _OrderCard({
    required this.order,
    required this.isActive,
    required this.onAccept,
    required this.onPreparing,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset:     const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _statusColor(order.status)
                  .withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _statusColor(order.status)
                        .withOpacity(0.15),
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _statusIcon(order.status),
                    color: _statusColor(order.status),
                    size:  18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.id.substring(0, 6).toUpperCase()}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize:   14,
                        ),
                      ),
                      Text(
                        _formatTime(order.createdAt),
                        style: const TextStyle(
                          color:    AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: order.status),
              ],
            ),
          ),

          // Customer info
          Padding(
            padding:
            const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Row(
              children: [
                const Icon(Icons.person_outline_rounded,
                    size:  16,
                    color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.customerName,
                    style: const TextStyle(
                      fontSize:   13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(Icons.phone_outlined,
                    size:  14,
                    color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  order.customerPhone,
                  style: const TextStyle(
                    fontSize: 12,
                    color:    AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Delivery address
          Padding(
            padding:
            const EdgeInsets.fromLTRB(14, 6, 14, 0),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size:  16,
                    color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.deliveryAddress,
                    style: const TextStyle(
                      fontSize: 12,
                      color:    AppColors.textSecondary,
                    ),
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),

          // Rider info (if assigned)
          if (order.riderId != null &&
              order.riderId!.isNotEmpty)
            Padding(
              padding:
              const EdgeInsets.fromLTRB(14, 6, 14, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.riderColor
                      .withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                        Icons.delivery_dining_rounded,
                        color: AppColors.riderColor,
                        size:  14),
                    const SizedBox(width: 6),
                    Text(
                      'Rider: ${order.riderName ?? "Assigned"}',
                      style: const TextStyle(
                        color:      AppColors.riderColor,
                        fontSize:   12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Items
          Padding(
            padding:
            const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(
              children: order.items
                  .map((item) => Padding(
                padding:
                const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Container(
                      width:  22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppColors.sellerColor
                            .withOpacity(0.1),
                        borderRadius:
                        BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          '${item.quantity}',
                          style: const TextStyle(
                            color: AppColors
                                .sellerColor,
                            fontSize:   11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                            fontSize: 13),
                      ),
                    ),
                    Text(
                      'PKR ${item.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize:   13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ))
                  .toList(),
            ),
          ),

          // Total
          Padding(
            padding:
            const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.sellerColor
                    .withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Order Total',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize:   14,
                    ),
                  ),
                  Text(
                    'PKR ${order.total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize:   16,
                      color:      AppColors.sellerColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Action buttons
          if (isActive)
            Padding(
              padding: const EdgeInsets.all(14),
              child: _buildActions(order),
            )
          else
            const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildActions(OrderModel order) {
    switch (order.status) {
      case OrderStatus.pending:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(
                      color: AppColors.error),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Reject'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sellerColor,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Accept Order'),
              ),
            ),
          ],
        );

      case OrderStatus.accepted:
        return Column(
          children: [
            // Show rider info if assigned
            if (order.riderId != null &&
                order.riderId!.isNotEmpty)
              Container(
                width:   double.infinity,
                padding: const EdgeInsets.all(10),
                margin:
                const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.riderColor
                      .withOpacity(0.1),
                  borderRadius:
                  BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    const Icon(
                        Icons.delivery_dining_rounded,
                        color: AppColors.riderColor,
                        size:  16),
                    const SizedBox(width: 8),
                    Text(
                      'Rider ${order.riderName ?? ""} is on the way',
                      style: const TextStyle(
                        color:      AppColors.riderColor,
                        fontWeight: FontWeight.w600,
                        fontSize:   13,
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onPreparing,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.info,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Mark as Preparing'),
              ),
            ),
          ],
        );

      case OrderStatus.preparing:
        return Container(
          width:   double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.info.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.kitchen_rounded,
                  color: AppColors.info, size: 18),
              SizedBox(width: 8),
              Text(
                'Preparing food — rider is coming',
                style: TextStyle(
                  color:      AppColors.info,
                  fontWeight: FontWeight.w600,
                  fontSize:   13,
                ),
              ),
            ],
          ),
        );

      case OrderStatus.picked_up:
        return Container(
          width:   double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.riderColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.delivery_dining_rounded,
                  color: AppColors.riderColor, size: 18),
              SizedBox(width: 8),
              Text(
                'Rider is on the way to customer',
                style: TextStyle(
                  color:      AppColors.riderColor,
                  fontWeight: FontWeight.w600,
                  fontSize:   13,
                ),
              ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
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
      case OrderStatus.pending:
        return Icons.hourglass_empty_rounded;
      case OrderStatus.accepted:
        return Icons.check_circle_outline_rounded;
      case OrderStatus.preparing:
        return Icons.kitchen_rounded;
      case OrderStatus.picked_up:
        return Icons.delivery_dining_rounded;
      case OrderStatus.delivered:
        return Icons.done_all_rounded;
      case OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1)  return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

// ── Status Badge ──────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _color(status);
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _label(status),
        style: TextStyle(
          color:      color,
          fontSize:   11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _label(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:   return 'PENDING';
      case OrderStatus.accepted:  return 'ACCEPTED';
      case OrderStatus.preparing: return 'PREPARING';
      case OrderStatus.picked_up: return 'ON THE WAY';
      case OrderStatus.delivered: return 'DELIVERED';
      case OrderStatus.cancelled: return 'CANCELLED';
    }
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