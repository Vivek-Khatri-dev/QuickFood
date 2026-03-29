import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import 'auth_service.dart';

class RiderService extends GetxService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final AuthService _auth    = Get.find<AuthService>();

  final RxBool   isOnline        = false.obs;
  final RxBool   isLoading       = false.obs;
  final RxDouble todayEarnings   = 0.0.obs;
  final RxInt    todayDeliveries = 0.obs;
  final RxDouble rating          = 0.0.obs;

  final RxList<Map<String, dynamic>> availableOrders =
      <Map<String, dynamic>>[].obs;
  final Rx<Map<String, dynamic>?> activeDelivery =
  Rx<Map<String, dynamic>?>(null);

  Timer? _pollingTimer;

  @override
  void onInit() {
    super.onInit();
    ever(_auth.currentUser, (user) {
      if (user != null) {
        loadRiderStats();
      }
    });
    if (_auth.currentUser.value != null) {
      loadRiderStats();
    }
  }

  @override
  void onClose() {
    _pollingTimer?.cancel();
    super.onClose();
  }

  // ── Load stats ─────────────────────────────────────────────────────────────
  Future<void> loadRiderStats() async {
    try {
      isLoading.value = true;
      final uid = _auth.firebaseUser.value?.uid;
      if (uid == null) return;

      final snap = await _db.ref('riders/$uid').get();
      if (snap.exists && snap.value != null) {
        final data =
        Map<String, dynamic>.from(snap.value as Map);
        todayEarnings.value =
            (data['todayEarnings'] ?? 0).toDouble();
        todayDeliveries.value =
            data['todayDeliveries'] ?? 0;
        rating.value =
            (data['rating'] ?? 0).toDouble();
        isOnline.value = data['isOnline'] ?? false;

        if (data['activeDelivery'] != null) {
          activeDelivery.value =
          Map<String, dynamic>.from(
              data['activeDelivery'] as Map);
        }

        // If already online, start polling
        if (isOnline.value) {
          await _fetchOrders();
          _startPolling();
        }
      }
    } catch (e) {
      debugPrint('Load rider stats error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Start polling ──────────────────────────────────────────────────────────
  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 5),
          (_) {
        if (isOnline.value) {
          _fetchOrders();
        } else {
          _pollingTimer?.cancel();
        }
      },
    );
    debugPrint('🔄 Polling started');
  }

  // ── Fetch orders ───────────────────────────────────────────────────────────
  Future<void> _fetchOrders() async {
    try {
      final riderCity =
      (_auth.currentUser.value?.city ?? '')
          .toLowerCase()
          .trim();

      if (riderCity.isEmpty) {
        debugPrint('Rider city empty');
        return;
      }

      final snap =
      await _db.ref('pending_orders').get();

      if (!snap.exists || snap.value == null) {
        availableOrders.clear();
        return;
      }

      final data = Map<String, dynamic>.from(
          snap.value as Map);

      final orders = <Map<String, dynamic>>[];

      for (final e in data.entries) {
        final map = Map<String, dynamic>.from(
            e.value as Map);

        final orderCity =
        (map['city'] ?? '').toString().toLowerCase().trim();
        final status =
        (map['status'] ?? '').toString().toLowerCase().trim();
        final riderIdRaw = map['riderId'];
        final riderIdStr =
        (riderIdRaw?.toString() ?? '').trim();
        final noRider = riderIdRaw == null ||
            riderIdStr.isEmpty ||
            riderIdStr == 'null';
        final isAvailable = status == 'pending' ||
            status == 'accepted' ||
            status == 'preparing';

        debugPrint(
            'Order: city=$orderCity riderCity=$riderCity '
                'status=$status noRider=$noRider');

        if (orderCity == riderCity &&
            isAvailable &&
            noRider) {
          orders.add(map);
          debugPrint('✅ Order matched!');
        }
      }

      availableOrders.value = orders;
      debugPrint(
          '${orders.length} orders for rider');
    } catch (e) {
      debugPrint('Fetch orders error: $e');
    }
  }

  // ── Toggle online ──────────────────────────────────────────────────────────
  Future<void> toggleOnlineStatus() async {
    try {
      final uid = _auth.firebaseUser.value?.uid;
      if (uid == null) return;

      final newStatus = !isOnline.value;
      await _db
          .ref('riders/$uid/isOnline')
          .set(newStatus);
      isOnline.value = newStatus;

      if (newStatus) {
        await _fetchOrders();
        _startPolling();
      } else {
        _pollingTimer?.cancel();
        availableOrders.clear();
      }
    } catch (e) {
      debugPrint('Toggle online error: $e');
    }
  }

  // ── Manual refresh ─────────────────────────────────────────────────────────
  Future<void> manualRefresh() async {
    if (!isOnline.value) return;
    await _fetchOrders();
    Get.snackbar(
      'Refreshed ✓',
      '${availableOrders.length} orders found',
      backgroundColor: AppColors.riderColor,
      colorText:       Colors.white,
      snackPosition:   SnackPosition.BOTTOM,
      duration:        const Duration(seconds: 2),
      margin:          const EdgeInsets.all(16),
    );
  }

  // ── Accept order ───────────────────────────────────────────────────────────
  Future<void> acceptOrder(
      Map<String, dynamic> order) async {
    try {
      final uid  = _auth.firebaseUser.value?.uid;
      final name =
          _auth.currentUser.value?.fullName ?? '';
      if (uid == null) return;

      final orderId =
          order['orderId']?.toString() ?? '';
      final restaurantId =
          order['restaurantId']?.toString() ?? '';

      if (orderId.isEmpty) return;

      final updates = <String, dynamic>{
        'pending_orders/$orderId/riderId':   uid,
        'pending_orders/$orderId/riderName': name,
        'pending_orders/$orderId/status':    'rider_assigned',
        'orders/$orderId/riderId':           uid,
        'orders/$orderId/riderName':         name,
        'orders/$orderId/status':            'picked_up',
      };

      if (restaurantId.isNotEmpty) {
        updates['restaurant_orders/$restaurantId/$orderId/riderId']   = uid;
        updates['restaurant_orders/$restaurantId/$orderId/riderName'] = name;
        updates['restaurant_orders/$restaurantId/$orderId/status']    = 'picked_up';
      }

      await _db.ref().update(updates);

      final delivery = {
        ...order,
        'pickedUp':  false,
        'delivered': false,
        'riderName': name,
        'riderId':   uid,
      };

      await _db
          .ref('riders/$uid/activeDelivery')
          .set(delivery);
      activeDelivery.value = delivery;

      availableOrders.removeWhere(
              (o) => o['orderId']?.toString() == orderId);

      Get.snackbar(
        'Order Accepted! 🎉',
        'Head to ${order['restaurantName']} for pickup',
        backgroundColor: AppColors.riderColor,
        colorText:       Colors.white,
        snackPosition:   SnackPosition.BOTTOM,
        margin:          const EdgeInsets.all(16),
      );
    } catch (e) {
      debugPrint('Accept order error: $e');
    }
  }

  // ── Mark picked up ─────────────────────────────────────────────────────────
  Future<void> markPickedUp(String? orderId) async {
    try {
      if (orderId == null || orderId.isEmpty) return;
      final uid = _auth.firebaseUser.value?.uid;
      final restaurantId =
      (activeDelivery.value?['restaurantId'] ?? '')
          .toString();

      final updates = <String, dynamic>{
        'orders/$orderId/status':         'picked_up',
        'pending_orders/$orderId/status': 'picked_up',
      };
      if (restaurantId.isNotEmpty) {
        updates['restaurant_orders/$restaurantId/$orderId/status'] =
        'picked_up';
      }

      await _db.ref().update(updates);

      if (activeDelivery.value != null && uid != null) {
        final updated = {
          ...activeDelivery.value!,
          'pickedUp': true,
        };
        await _db
            .ref('riders/$uid/activeDelivery')
            .set(updated);
        activeDelivery.value = updated;
      }

      Get.snackbar(
        'Picked Up! 🛵',
        'Now head to the customer',
        backgroundColor: AppColors.info,
        colorText:       Colors.white,
        snackPosition:   SnackPosition.BOTTOM,
        margin:          const EdgeInsets.all(16),
      );
    } catch (e) {
      debugPrint('Mark picked up error: $e');
    }
  }

  // ── Mark delivered ─────────────────────────────────────────────────────────
  Future<void> markDelivered(String? orderId) async {
    try {
      if (orderId == null || orderId.isEmpty) return;
      final uid = _auth.firebaseUser.value?.uid;
      final restaurantId =
      (activeDelivery.value?['restaurantId'] ?? '')
          .toString();
      final earning =
      (activeDelivery.value?['riderEarning'] ?? 50)
          .toDouble();
      if (uid == null) return;

      final updates = <String, dynamic>{
        'orders/$orderId/status':         'delivered',
        'pending_orders/$orderId/status': 'delivered',
      };
      if (restaurantId.isNotEmpty) {
        updates['restaurant_orders/$restaurantId/$orderId/status'] =
        'delivered';
      }

      await _db.ref().update(updates);

      final newEarnings =
          todayEarnings.value + earning;
      final newDeliveries =
          todayDeliveries.value + 1;

      await _db.ref('riders/$uid').update({
        'todayEarnings':   newEarnings,
        'todayDeliveries': newDeliveries,
        'activeDelivery':  null,
        'isOnline':        true,
      });

      todayEarnings.value   = newEarnings;
      todayDeliveries.value = newDeliveries;
      activeDelivery.value  = null;

      Get.snackbar(
        'Delivered! 💰',
        'PKR ${earning.toStringAsFixed(0)} added to earnings',
        backgroundColor: AppColors.success,
        colorText:       Colors.white,
        snackPosition:   SnackPosition.BOTTOM,
        margin:          const EdgeInsets.all(16),
      );
    } catch (e) {
      debugPrint('Mark delivered error: $e');
    }
  }
}