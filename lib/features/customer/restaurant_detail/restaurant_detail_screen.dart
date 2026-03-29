import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../models/menu_item_model.dart';
import '../../../models/restaurant_model.dart';
import '../../../services/cart_service.dart';

class RestaurantDetailScreen extends StatelessWidget {
  const RestaurantDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RestaurantModel restaurant = Get.arguments as RestaurantModel;

    if (!Get.isRegistered<CartService>()) {
      Get.put(CartService());
    }
    final cart = Get.find<CartService>();
    cart.setRestaurant(restaurant);

    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(restaurant, cart),
          Expanded(
            child: _MenuSection(
              restaurant: restaurant,
              cart:       cart,
              isWide:     isWide,
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildCartBar(cart),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(RestaurantModel r, CartService cart) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end:   Alignment.bottomRight,
          colors: [Color(0xFFB71C1C), Color(0xFFFF6F00)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Back button row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            // Restaurant info
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        _emoji(r.category),
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.name,
                          style: const TextStyle(
                            color:      Colors.white,
                            fontSize:   20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          r.description,
                          style: TextStyle(
                            color:    Colors.white.withOpacity(0.8),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _Chip(
                              icon:  Icons.star_rounded,
                              label: r.rating == 0
                                  ? 'New'
                                  : r.rating.toStringAsFixed(1),
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 8),
                            _Chip(
                              icon:  Icons.access_time_rounded,
                              label: '${r.deliveryTimeMinutes} min',
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            _Chip(
                              icon:  Icons.local_shipping_outlined,
                              label: 'PKR 50+',
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Cart bar ───────────────────────────────────────────────────────────────
  Widget _buildCartBar(CartService cart) {
    return Obx(() {
      if (cart.items.isEmpty) return const SizedBox.shrink();
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color:  Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () => Get.toNamed(AppRoutes.cart),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:         Colors.white.withOpacity(0.2),
                  borderRadius:  BorderRadius.circular(8),
                ),
                child: Text(
                  '${cart.totalItems} items',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize:   13,
                  ),
                ),
              ),
              const Text(
                'View Cart',
                style: TextStyle(
                  fontSize:   16,
                  fontWeight: FontWeight.w700,
                  color:      Colors.white,
                ),
              ),
              Text(
                'PKR ${cart.subtotal.toStringAsFixed(0)}',
                style: const TextStyle(
                  color:      Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize:   13,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  String _emoji(String cat) {
    switch (cat) {
      case 'desi':     return '🍛';
      case 'chinese':  return '🍜';
      case 'fastfood': return '🍔';
      case 'pizza':    return '🍕';
      case 'bbq':      return '🥩';
      case 'desserts': return '🍰';
      case 'drinks':   return '🥤';
      case 'healthy':  return '🥗';
      default:         return '🍽️';
    }
  }
}

// ── Menu Section ──────────────────────────────────────────────────────────────
class _MenuSection extends StatefulWidget {
  final RestaurantModel restaurant;
  final CartService     cart;
  final bool            isWide;

  const _MenuSection({
    required this.restaurant,
    required this.cart,
    required this.isWide,
  });

  @override
  State<_MenuSection> createState() => _MenuSectionState();
}

class _MenuSectionState extends State<_MenuSection> {
  List<MenuItemModel> _menuItems = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    try {
      final snap = await FirebaseDatabase.instance
          .ref('menu_items/${widget.restaurant.id}')
          .get();

      if (snap.exists && snap.value != null) {
        final data = Map<String, dynamic>.from(snap.value as Map);
        setState(() {
          _menuItems = data.values
              .map((v) => MenuItemModel.fromMap(
            Map<String, dynamic>.from(v as Map),
          ))
              .where((i) => i.isAvailable)
              .toList();
        });
      }
    } catch (e) {
      debugPrint('Load menu error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_menuItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.no_food_outlined,
                size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text(
              'Menu not available yet',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    // Group by category
    final Map<String, List<MenuItemModel>> grouped = {};
    for (final item in _menuItems) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: widget.isWide ? 32 : 16,
        vertical:   16,
      ),
      children: grouped.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                entry.key[0].toUpperCase() + entry.key.substring(1),
                style: const TextStyle(
                  fontSize:   16,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.textPrimary,
                ),
              ),
            ),
            ...entry.value.map((item) => _MenuItemCard(
              item: item,
              cart: widget.cart,
            )),
          ],
        );
      }).toList(),
    );
  }
}

// ── Menu Item Card ────────────────────────────────────────────────────────────
class _MenuItemCard extends StatelessWidget {
  final MenuItemModel item;
  final CartService   cart;

  const _MenuItemCard({required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(14),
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
          // Food emoji
          Container(
            width:  56,
            height: 56,
            decoration: BoxDecoration(
              color:        AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('🍽️', style: TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 12),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize:   14,
                    fontWeight: FontWeight.w700,
                    color:      AppColors.textPrimary,
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color:    AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  'PKR ${item.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize:   14,
                    fontWeight: FontWeight.w700,
                    color:      AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          // Quantity control
          Obx(() {
            final qty = cart.quantityOf(item.id);
            return qty == 0
                ? GestureDetector(
              onTap: () => cart.addItem(item),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color:        AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add,
                    color: Colors.white, size: 20),
              ),
            )
                : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => cart.removeItem(item),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color:        AppColors.cardBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.remove,
                        size: 18,
                        color: AppColors.textPrimary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10),
                  child: Text(
                    '$qty',
                    style: const TextStyle(
                      fontSize:   16,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.textPrimary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => cart.addItem(item),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color:        AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add,
                        size: 18, color: Colors.white),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// ── Small chip widget ─────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final IconData icon;
  final String   label;
  final Color    color;

  const _Chip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:        Colors.white.withOpacity(0.2),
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