import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/auth_service.dart';
import '../../../services/rider_service.dart';

class RiderDashboardScreen extends StatelessWidget {
  const RiderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<RiderService>()) {
      Get.put(RiderService());
    }
    final rider  = Get.find<RiderService>();
    final auth   = Get.find<AuthService>();
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(auth, rider),
            Expanded(
              child: Obx(() {
                if (rider.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.riderColor),
                  );
                }
                return RefreshIndicator(
                  color:     AppColors.riderColor,
                  onRefresh: rider.manualRefresh,
                  child: SingleChildScrollView(
                    physics:
                    const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 32 : 16,
                      vertical:   16,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildOnlineToggle(rider),
                        const SizedBox(height: 20),
                        _buildStatsRow(rider),
                        const SizedBox(height: 24),
                        _buildActiveDelivery(rider),
                        _buildAvailableOrders(rider),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(AuthService auth, RiderService rider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D6E4F), Color(0xFF1D9E75)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                  'Hey ${auth.currentUser.value?.fullName.split(' ').first ?? 'Rider'} 🏍️',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontSize:   18,
                    fontWeight: FontWeight.w700,
                  ),
                )),
                Obx(() => Text(
                  auth.currentUser.value?.city ?? '',
                  style: const TextStyle(
                      color:    Colors.white70,
                      fontSize: 13),
                )),
              ],
            ),
          ),
          Obx(() => Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Colors.white,
                    size:  16),
                const SizedBox(width: 6),
                Text(
                  'PKR ${rider.todayEarnings.value.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize:   13,
                  ),
                ),
              ],
            ),
          )),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _showProfileMenu(auth),
            child: Obx(() {
              final name =
                  auth.currentUser.value?.fullName ?? 'R';
              return CircleAvatar(
                radius:          20,
                backgroundColor: Colors.white.withOpacity(0.25),
                child: Text(
                  name.isNotEmpty
                      ? name[0].toUpperCase()
                      : 'R',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Online toggle ──────────────────────────────────────────────────────────
  Widget _buildOnlineToggle(RiderService rider) {
    return Obx(() {
      final isOnline = rider.isOnline.value;
      return GestureDetector(
        onTap: rider.toggleOnlineStatus,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width:    double.infinity,
          padding:  const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isOnline
                  ? [AppColors.riderColor,
                const Color(0xFF0D6E4F)]
                  : [Colors.grey.shade400,
                Colors.grey.shade500],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: (isOnline
                    ? AppColors.riderColor
                    : Colors.grey)
                    .withOpacity(0.3),
                blurRadius: 12,
                offset:     const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width:  56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isOnline
                      ? Icons.delivery_dining_rounded
                      : Icons.bedtime_outlined,
                  color: Colors.white,
                  size:  28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOnline
                          ? 'You are Online'
                          : 'You are Offline',
                      style: const TextStyle(
                        color:      Colors.white,
                        fontSize:   18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      isOnline
                          ? 'Accepting delivery requests'
                          : 'Tap to go online & earn',
                      style: TextStyle(
                        color:    Colors.white.withOpacity(0.8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width:  52,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 300),
                  alignment: isOnline
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width:  24,
                    height: 24,
                    margin: const EdgeInsets.symmetric(
                        horizontal: 2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ── Stats row ──────────────────────────────────────────────────────────────
  Widget _buildStatsRow(RiderService rider) {
    return Obx(() => Row(
      children: [
        _StatCard(
          label:    'Today',
          value:    '${rider.todayDeliveries.value}',
          subLabel: 'deliveries',
          icon:     Icons.check_circle_outline_rounded,
          color:    AppColors.riderColor,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label:    'Earnings',
          value:
          'PKR ${rider.todayEarnings.value.toStringAsFixed(0)}',
          subLabel: 'today',
          icon:     Icons.account_balance_wallet_outlined,
          color:    AppColors.accent,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label:    'Rating',
          value:    rider.rating.value == 0
              ? 'New'
              : rider.rating.value.toStringAsFixed(1),
          subLabel: 'score',
          icon:     Icons.star_rounded,
          color:    AppColors.warning,
        ),
      ],
    ));
  }

  // ── Active delivery ────────────────────────────────────────────────────────
  Widget _buildActiveDelivery(RiderService rider) {
    return Obx(() {
      final active = rider.activeDelivery.value;
      if (active == null) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Active Delivery',
            style: TextStyle(
              fontSize:   18,
              fontWeight: FontWeight.w700,
              color:      AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:        Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color:
                  AppColors.riderColor.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.riderColor
                      .withOpacity(0.1),
                  blurRadius: 12,
                  offset:     const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.riderColor
                            .withOpacity(0.1),
                        borderRadius:
                        BorderRadius.circular(12),
                      ),
                      child: const Icon(
                          Icons.delivery_dining_rounded,
                          color: AppColors.riderColor,
                          size:  24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            active['restaurantName']
                                ?.toString() ??
                                'Restaurant',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize:   15,
                            ),
                          ),
                          Text(
                            'Order #${(active['orderId']?.toString() ?? '------').substring(0, 6).toUpperCase()}',
                            style: const TextStyle(
                              color:    AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.riderColor
                            .withOpacity(0.1),
                        borderRadius:
                        BorderRadius.circular(8),
                      ),
                      child: Text(
                        'PKR ${active['riderEarning']?.toString() ?? '50'}',
                        style: const TextStyle(
                          color:      AppColors.riderColor,
                          fontWeight: FontWeight.w700,
                          fontSize:   13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:        AppColors.cardBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.store_rounded,
                              size:  16,
                              color: AppColors.sellerColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              active['restaurantAddress']
                                  ?.toString() ??
                                  'Restaurant address',
                              style: const TextStyle(
                                  fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: 6),
                        child: Divider(height: 1),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.home_rounded,
                              size:  16,
                              color: AppColors.customerColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              active['customerAddress']
                                  ?.toString() ??
                                  'Customer address',
                              style: const TextStyle(
                                  fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _DeliveryStep(
                  icon:   Icons.store_rounded,
                  label:  'Pick up from restaurant',
                  isDone: active['pickedUp'] == true,
                ),
                const SizedBox(height: 8),
                _DeliveryStep(
                  icon:   Icons.home_rounded,
                  label:  'Deliver to customer',
                  isDone: active['delivered'] == true,
                ),
                const SizedBox(height: 16),
                if (active['pickedUp'] != true)
                  SizedBox(
                    width:  double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          rider.markPickedUp(
                              active['orderId']
                                  ?.toString()),
                      icon: const Icon(
                          Icons.store_rounded,
                          size: 18),
                      label:
                      const Text('Confirm Pickup'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.info,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                if (active['pickedUp'] == true &&
                    active['delivered'] != true)
                  SizedBox(
                    width:  double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          rider.markDelivered(
                              active['orderId']
                                  ?.toString()),
                      icon: const Icon(
                          Icons.check_rounded,
                          size: 18),
                      label: const Text(
                          'Confirm Delivery'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        AppColors.riderColor,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      );
    });
  }

  // ── Available orders ───────────────────────────────────────────────────────
  Widget _buildAvailableOrders(RiderService rider) {
    return Obx(() {
      if (!rider.isOnline.value) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color:        Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(Icons.wifi_off_rounded,
                  size: 48, color: Colors.grey[300]),
              const SizedBox(height: 12),
              const Text(
                'Go online to see available orders',
                style: TextStyle(
                    color:    AppColors.textSecondary,
                    fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }

      if (rider.availableOrders.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color:        Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(Icons.hourglass_empty_rounded,
                  size: 48, color: Colors.grey[300]),
              const SizedBox(height: 12),
              const Text(
                'No orders available right now',
                style: TextStyle(
                    color:    AppColors.textSecondary,
                    fontSize: 14),
              ),
              const SizedBox(height: 4),
              const Text(
                'Checking every 5 seconds automatically',
                style: TextStyle(
                    color:    AppColors.textLight,
                    fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: rider.manualRefresh,
                  icon: const Icon(
                      Icons.refresh_rounded,
                      color: AppColors.riderColor),
                  label: const Text(
                    'Refresh Now',
                    style: TextStyle(
                        color: AppColors.riderColor),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                        color: AppColors.riderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Available Orders',
                style: TextStyle(
                  fontSize:   18,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.riderColor
                      .withOpacity(0.1),
                  borderRadius:
                  BorderRadius.circular(10),
                ),
                child: Text(
                  '${rider.availableOrders.length}',
                  style: const TextStyle(
                    color:      AppColors.riderColor,
                    fontWeight: FontWeight.w700,
                    fontSize:   13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...rider.availableOrders.map(
                (order) => _OrderRequestCard(
              order:    order,
              onAccept: () => rider.acceptOrder(order),
            ),
          ),
        ],
      );
    });
  }

  void _showProfileMenu(AuthService auth) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width:  40,
              height: 4,
              decoration: BoxDecoration(
                color:        Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Obx(() => Text(
              auth.currentUser.value?.fullName ?? '',
              style: const TextStyle(
                  fontSize:   18,
                  fontWeight: FontWeight.w700),
            )),
            const SizedBox(height: 4),
            Obx(() => Text(
              auth.currentUser.value?.email ?? '',
              style: const TextStyle(
                  color: AppColors.textSecondary),
            )),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.logout,
                  color: AppColors.error),
              title: const Text('Logout',
                  style:
                  TextStyle(color: AppColors.error)),
              onTap: () {
                Get.back();
                auth.logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Order Request Card ────────────────────────────────────────────────────────
class _OrderRequestCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback          onAccept;

  const _OrderRequestCard({
    required this.order,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.riderColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset:     const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Restaurant
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.riderColor
                      .withOpacity(0.1),
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.riderColor,
                    size:  22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['restaurantName']
                          ?.toString() ??
                          'Restaurant',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize:   15,
                      ),
                    ),
                    Text(
                      order['restaurantAddress']
                          ?.toString() ??
                          '',
                      style: const TextStyle(
                        color:    AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Customer address
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color:        AppColors.cardBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded,
                    size:  16,
                    color: AppColors.customerColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Deliver to: ${order['customerAddress']?.toString() ?? 'Customer address'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color:    AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Info chips
          Row(
            children: [
              _InfoChip(
                icon:  Icons.route_rounded,
                label:
                '${(order['distanceKm'] ?? 5).toStringAsFixed(1)} km',
                color: AppColors.info,
              ),
              const SizedBox(width: 8),
              _InfoChip(
                icon:  Icons.account_balance_wallet_outlined,
                label:
                'PKR ${order['riderEarning'] ?? 50}',
                color: AppColors.riderColor,
              ),
              const SizedBox(width: 8),
              _InfoChip(
                icon:  Icons.shopping_bag_outlined,
                label:
                'PKR ${(order['total'] ?? 0).toStringAsFixed(0)}',
                color: AppColors.sellerColor,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Accept button — full width, NOT inside Row
          SizedBox(
            width:  double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: onAccept,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.riderColor,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Accept Order',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize:   15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Delivery Step ─────────────────────────────────────────────────────────────
class _DeliveryStep extends StatelessWidget {
  final IconData icon;
  final String   label;
  final bool     isDone;

  const _DeliveryStep({
    required this.icon,
    required this.label,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width:  32,
          height: 32,
          decoration: BoxDecoration(
            color: isDone
                ? AppColors.success.withOpacity(0.1)
                : AppColors.cardBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isDone ? Icons.check_rounded : icon,
            size:  16,
            color: isDone
                ? AppColors.success
                : AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize:   13,
              fontWeight: isDone
                  ? FontWeight.w600
                  : FontWeight.w400,
              color:      isDone
                  ? AppColors.success
                  : AppColors.textPrimary,
              decoration: isDone
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
        ),
        if (isDone)
          const Icon(Icons.check_circle_rounded,
              color: AppColors.success, size: 16),
      ],
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String   label;
  final String   value;
  final String   subLabel;
  final IconData icon;
  final Color    color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.subLabel,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color:      Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset:     const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize:   15,
                fontWeight: FontWeight.w800,
                color:      color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subLabel,
              style: const TextStyle(
                fontSize: 11,
                color:    AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Info Chip ─────────────────────────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String   label;
  final Color    color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color:      color,
              fontSize:   11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}