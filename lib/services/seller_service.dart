import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/restaurant_model.dart';
import '../models/menu_item_model.dart';
import 'auth_service.dart';

class SellerService extends GetxService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final AuthService _auth    = Get.find<AuthService>();

  final Rx<RestaurantModel?> myRestaurant  = Rx<RestaurantModel?>(null);
  final RxList<MenuItemModel> menuItems    = <MenuItemModel>[].obs;
  final RxBool isLoading                   = false.obs;
  final RxBool isRestaurantLoaded          = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(_auth.currentUser, (user) {
      if (user != null && !isRestaurantLoaded.value) {
        loadMyRestaurant();
      }
    });
    if (_auth.currentUser.value != null) {
      loadMyRestaurant();
    }
  }

  Future<void> loadMyRestaurant() async {
    try {
      isLoading.value = true;
      final uid = _auth.firebaseUser.value?.uid;
      if (uid == null) {
        isLoading.value = false;
        return;
      }

      final snap = await _db.ref('restaurants').get();
      if (!snap.exists || snap.value == null) {
        isRestaurantLoaded.value = true;
        isLoading.value = false;
        return;
      }

      final data = Map<String, dynamic>.from(snap.value as Map);

      MapEntry<String, dynamic>? entry;
      for (final e in data.entries) {
        final map = Map<String, dynamic>.from(e.value as Map);
        if (map['ownerId'] == uid) {
          entry = e;
          break;
        }
      }

      if (entry != null) {
        myRestaurant.value = RestaurantModel.fromMap(
          Map<String, dynamic>.from(entry.value as Map),
        );
        await loadMenuItems();
      }

      isRestaurantLoaded.value = true;
    } catch (e) {
      debugPrint('Load restaurant error: $e');
      isRestaurantLoaded.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> registerRestaurant({
    required String name,
    required String description,
    required String category,
    required String type,
    required String address,
    required String phone,
    required int    deliveryTimeMinutes,
  }) async {
    try {
      isLoading.value = true;
      final uid  = _auth.firebaseUser.value!.uid;
      final user = _auth.currentUser.value!;
      final id   = _db.ref('restaurants').push().key!;

      final restaurant = RestaurantModel(
        id:                  id,
        ownerId:             uid,
        name:                name.trim(),
        description:         description.trim(),
        category:            category,
        type:                type,
        // Normalize city to lowercase
        city:                user.city.toLowerCase().trim(),
        country:             user.country.toLowerCase().trim(),
        address:             address.trim(),
        latitude:            0,
        longitude:           0,
        rating:              0,
        totalRatings:        0,
        isOpen:              false,
        phone:               phone.trim(),
        deliveryTimeMinutes: deliveryTimeMinutes,
        createdAt:           DateTime.now(),
      );

      await _db.ref('restaurants/$id').set(restaurant.toMap());
      myRestaurant.value = restaurant;
      return true;
    } catch (e) {
      debugPrint('Register restaurant error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleOpenStatus() async {
    try {
      final r = myRestaurant.value;
      if (r == null) return;
      final newStatus = !r.isOpen;
      await _db.ref('restaurants/${r.id}/isOpen').set(newStatus);
      myRestaurant.value = RestaurantModel.fromMap({
        ...r.toMap(),
        'isOpen': newStatus,
      });
      Get.snackbar(
        newStatus ? 'You are now Open! 🟢' : 'You are now Closed 🔴',
        newStatus
            ? 'Customers can now place orders'
            : 'No new orders will come in',
        backgroundColor:  newStatus ? AppColors.success : AppColors.error,
        colorText:        Colors.white,
        snackPosition:    SnackPosition.BOTTOM,
        margin:           const EdgeInsets.all(16),
      );
    } catch (e) {
      debugPrint('Toggle status error: $e');
    }
  }

  Future<void> loadMenuItems() async {
    try {
      final rid = myRestaurant.value?.id;
      if (rid == null) return;

      final snap = await _db.ref('menu_items/$rid').get();
      if (!snap.exists || snap.value == null) {
        menuItems.clear();
        return;
      }

      final data = Map<String, dynamic>.from(snap.value as Map);
      menuItems.value = data.values
          .map((v) => MenuItemModel.fromMap(
        Map<String, dynamic>.from(v as Map),
      ))
          .toList();
    } catch (e) {
      debugPrint('Load menu error: $e');
    }
  }

  Future<bool> addMenuItem({
    required String name,
    required String description,
    required String category,
    required double price,
    required String portionSize,
    String? imageUrl,
  }) async {
    try {
      isLoading.value = true;
      final rid = myRestaurant.value?.id;
      if (rid == null) return false;

      final id   = _db.ref('menu_items/$rid').push().key!;
      final item = MenuItemModel(
        id:           id,
        restaurantId: rid,
        name:         name.trim(),
        description:  description.trim(),
        category:     category,
        price:        price,
        portionSize:  portionSize,
        imageUrl:     imageUrl,
        isAvailable:  true,
        createdAt:    DateTime.now(),
      );

      await _db.ref('menu_items/$rid/$id').set(item.toMap());
      menuItems.add(item);
      return true;
    } catch (e) {
      debugPrint('Add menu item error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleItemAvailability(MenuItemModel item) async {
    try {
      final rid = myRestaurant.value?.id;
      if (rid == null) return;
      final newValue = !item.isAvailable;
      await _db
          .ref('menu_items/$rid/${item.id}/isAvailable')
          .set(newValue);

      final index = menuItems.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        menuItems[index] = MenuItemModel.fromMap({
          ...item.toMap(),
          'isAvailable': newValue,
        });
        menuItems.refresh();
      }
    } catch (e) {
      debugPrint('Toggle item error: $e');
    }
  }

  Future<void> deleteMenuItem(MenuItemModel item) async {
    try {
      final rid = myRestaurant.value?.id;
      if (rid == null) return;
      await _db.ref('menu_items/$rid/${item.id}').remove();
      menuItems.removeWhere((i) => i.id == item.id);
    } catch (e) {
      debugPrint('Delete item error: $e');
    }
  }
}