import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/menu_item_model.dart';
import '../models/order_model.dart';
import '../models/restaurant_model.dart';
import 'auth_service.dart';

class CartService extends GetxService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final AuthService _auth    = Get.find<AuthService>();

  final RxList<CartItem> items          = <CartItem>[].obs;
  final Rx<RestaurantModel?> restaurant = Rx<RestaurantModel?>(null);
  final RxBool isPlacingOrder           = false.obs;

  double get subtotal =>
      items.fold(0, (sum, i) => sum + i.total);

  int get totalItems =>
      items.fold(0, (sum, i) => sum + i.quantity);

  void setRestaurant(RestaurantModel r) {
    if (restaurant.value?.id != r.id) {
      items.clear();
    }
    restaurant.value = r;
  }

  void addItem(MenuItemModel menuItem) {
    final index =
    items.indexWhere((i) => i.menuItemId == menuItem.id);
    if (index >= 0) {
      items[index].quantity++;
      items.refresh();
    } else {
      items.add(CartItem(
        menuItemId: menuItem.id,
        name:       menuItem.name,
        price:      menuItem.price,
        quantity:   1,
      ));
    }
  }

  void removeItem(MenuItemModel menuItem) {
    final index =
    items.indexWhere((i) => i.menuItemId == menuItem.id);
    if (index >= 0) {
      if (items[index].quantity > 1) {
        items[index].quantity--;
        items.refresh();
      } else {
        items.removeAt(index);
      }
    }
  }

  int quantityOf(String menuItemId) {
    final index =
    items.indexWhere((i) => i.menuItemId == menuItemId);
    return index >= 0 ? items[index].quantity : 0;
  }

  void clearCart() {
    items.clear();
    restaurant.value = null;
  }

  Future<bool> placeOrder({
    required String deliveryAddress,
    required String phone,
  }) async {
    try {
      isPlacingOrder.value = true;

      final user = _auth.currentUser.value;
      final rest = restaurant.value;

      if (user == null) {
        Get.snackbar(
          'Error', 'Please log in again',
          backgroundColor: Colors.red,
          colorText:       Colors.white,
          snackPosition:   SnackPosition.BOTTOM,
        );
        return false;
      }

      if (rest == null || items.isEmpty) return false;

      final id             = _db.ref('orders').push().key!;
      const double deliveryFee = 50.0;
      final double sub         = subtotal;
      final double total       = sub + deliveryFee;

      final order = OrderModel(
        id:                   id,
        customerId:           user.uid,
        customerName:         user.fullName,
        customerPhone:        phone.trim(),
        deliveryAddress:      deliveryAddress.trim(),
        restaurantId:         rest.id,
        restaurantName:       rest.name,
        city:                 user.city,
        items:                items.toList(),
        subtotal:             sub,
        deliveryCharge:       deliveryFee,
        total:                total,
        status:               OrderStatus.pending,
        sellerDeliveryCharge: 50.0,
        createdAt:            DateTime.now(),
      );

      final orderMap = order.toMap();

      // 1. Save to main orders
      await _db.ref('orders/$id').set(orderMap);
      debugPrint('✅ Saved to orders/$id');

      // 2. Save to restaurant orders for seller
      await _db
          .ref('restaurant_orders/${rest.id}/$id')
          .set(orderMap);
      debugPrint(
          '✅ Saved to restaurant_orders/${rest.id}/$id');

      // 3. Save to pending_orders for riders
      // IMPORTANT: riderId saved as '' not null
      // Firebase drops null fields entirely
      // Empty string '' is kept and our filter catches it
      await _db.ref('pending_orders/$id').set({
        'orderId':           id,
        'restaurantId':      rest.id,
        'restaurantName':    rest.name,
        'restaurantAddress': rest.address,
        'customerName':      user.fullName,
        'customerAddress':   deliveryAddress.trim(),
        'customerPhone':     phone.trim(),
        'city':              user.city,
        'distanceKm':        5.0,
        'riderEarning':      50,
        'status':            'pending',
        'riderId':           '',
        'riderName':         '',
        'items':
        items.map((i) => i.toMap()).toList(),
        'total':             total,
        'createdAt':
        DateTime.now().toIso8601String(),
      });
      debugPrint('✅ Saved to pending_orders/$id');

      clearCart();
      return true;
    } catch (e) {
      debugPrint('❌ Place order error: $e');
      Get.snackbar(
        'Order Failed',
        'Could not place order. Try again.',
        backgroundColor: Colors.red,
        colorText:       Colors.white,
        snackPosition:   SnackPosition.BOTTOM,
        margin:          const EdgeInsets.all(16),
      );
      return false;
    } finally {
      isPlacingOrder.value = false;
    }
  }
}