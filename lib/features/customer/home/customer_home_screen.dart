import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/restaurant_model.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import 'customer_home_controller.dart';

// ── Food Categories ───────────────────────────────────────────────────────────
class FoodCategories {
  static const List<Map<String, String>> all = [
    {'id': 'all',      'label': 'All',       'emoji': '🍽️'},
    {'id': 'desi',     'label': 'Desi',      'emoji': '🍛'},
    {'id': 'chinese',  'label': 'Chinese',   'emoji': '🍜'},
    {'id': 'fastfood', 'label': 'Fast Food', 'emoji': '🍔'},
    {'id': 'pizza',    'label': 'Pizza',     'emoji': '🍕'},
    {'id': 'bbq',      'label': 'BBQ',       'emoji': '🥩'},
    {'id': 'desserts', 'label': 'Desserts',  'emoji': '🍰'},
    {'id': 'drinks',   'label': 'Drinks',    'emoji': '🥤'},
    {'id': 'healthy',  'label': 'Healthy',   'emoji': '🥗'},
  ];
}

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl   = Get.put(CustomerHomeController());
    final auth   = Get.find<AuthService>();
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(ctrl, auth, isWide),
            _buildSearchBar(ctrl),
            _buildCategoryBar(ctrl),
            Expanded(child: _buildRestaurantList(ctrl, isWide)),
          ],
        ),
      ),
    );
  }

  // ── Top bar ────────────────────────────────────────────────────────────────
  Widget _buildTopBar(
      CustomerHomeController ctrl, AuthService auth, bool isWide) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFB71C1C), Color(0xFFE53935)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                  'Hey ${ctrl.userName} 👋',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontSize:   20,
                    fontWeight: FontWeight.w700,
                  ),
                )),
                const SizedBox(height: 2),
                Obx(() => Row(
                  children: [
                    const Icon(Icons.location_on,
                        color: Colors.white70, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      ctrl.userCity.isEmpty
                          ? 'Set your city'
                          : ctrl.userCity,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                    ),
                  ],
                )),
              ],
            ),
          ),

          // Cart icon — customers only
          Obx(() {
            final role = auth.currentUser.value?.role;
            if (role != UserRole.customer) {
              return const SizedBox.shrink();
            }
            return Row(
              children: [
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.cart),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.shopping_bag_outlined,
                        color: Colors.white, size: 22),
                  ),
                ),
                const SizedBox(width: 10),
              ],
            );
          }),

          // Avatar
          Obx(() {
            final name = auth.currentUser.value?.fullName ?? 'U';
            return GestureDetector(
              onTap: () => _showProfileMenu(auth),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white.withOpacity(0.25),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize:   16,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showProfileMenu(AuthService auth) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                  fontSize: 18, fontWeight: FontWeight.w700),
            )),
            const SizedBox(height: 4),
            Obx(() => Text(
              auth.currentUser.value?.email ?? '',
              style: const TextStyle(
                  color: AppColors.textSecondary),
            )),
            const SizedBox(height: 8),
            Obx(() => Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.customerColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                auth.currentUser.value?.city ?? '',
                style: const TextStyle(
                  color:      AppColors.customerColor,
                  fontWeight: FontWeight.w600,
                  fontSize:   13,
                ),
              ),
            )),
            const SizedBox(height: 24),
            ListTile(
              leading:
              const Icon(Icons.logout, color: AppColors.error),
              title: const Text('Logout',
                  style: TextStyle(color: AppColors.error)),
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

  // ── Search bar ─────────────────────────────────────────────────────────────
  Widget _buildSearchBar(CustomerHomeController ctrl) {
    return Container(
      color:   AppColors.primary,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: TextField(
        onChanged: ctrl.onSearch,
        style:     const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText:  AppStrings.search,
          hintStyle: const TextStyle(
              color: AppColors.textSecondary, fontSize: 14),
          prefixIcon: const Icon(Icons.search,
              color: AppColors.textSecondary, size: 20),
          filled:      true,
          fillColor:   Colors.white,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:   BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ── Category chips ─────────────────────────────────────────────────────────
  Widget _buildCategoryBar(CustomerHomeController ctrl) {
    return Container(
      height: 56,
      color:  Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: FoodCategories.all.length,
        itemBuilder: (_, i) {
          final cat = FoodCategories.all[i];
          return Obx(() {
            final selected =
                ctrl.selectedCategory.value == cat['id'];
            return GestureDetector(
              onTap: () => ctrl.onCategorySelected(cat['id']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin:  const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary
                      : AppColors.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(cat['emoji']!,
                        style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      cat['label']!,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontSize:   13,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  // ── Restaurant list ────────────────────────────────────────────────────────
  Widget _buildRestaurantList(
      CustomerHomeController ctrl, bool isWide) {
    return Obx(() {
      if (ctrl.isLoading.value) {
        return const Center(
          child:
          CircularProgressIndicator(color: AppColors.primary),
        );
      }

      if (ctrl.filteredRestaurants.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.no_food_outlined,
                  size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              const Text(
                'No restaurants found',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text(
                'Try a different category or city',
                style: TextStyle(
                    color: AppColors.textLight, fontSize: 13),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color:     AppColors.primary,
        onRefresh: ctrl.refreshRestaurants,
        child: isWide
            ? GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:  2,
            childAspectRatio: 1.55,
            crossAxisSpacing: 16,
            mainAxisSpacing:  16,
          ),
          itemCount: ctrl.filteredRestaurants.length,
          itemBuilder: (_, i) => _RestaurantCard(
              restaurant: ctrl.filteredRestaurants[i]),
        )
            : ListView.builder(
          padding:   const EdgeInsets.all(16),
          itemCount: ctrl.filteredRestaurants.length,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _RestaurantCard(
                restaurant: ctrl.filteredRestaurants[i]),
          ),
        ),
      );
    });
  }
}

// ── Restaurant Card ───────────────────────────────────────────────────────────
class _RestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  const _RestaurantCard({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(
        AppRoutes.restaurantDetail,
        arguments: restaurant,
      ),
      child: Container(
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color:      Colors.black.withOpacity(0.07),
              blurRadius: 12,
              offset:     const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16)),
              child: Stack(
                children: [
                  Container(
                    height: 120,
                    width:  double.infinity,
                    color:  _categoryColor(restaurant.category)
                        .withOpacity(0.15),
                    child: Center(
                      child: Text(
                        _categoryEmoji(restaurant.category),
                        style: const TextStyle(fontSize: 48),
                      ),
                    ),
                  ),
                  if (!restaurant.isOpen)
                    Container(
                      height: 120,
                      color:  Colors.black.withOpacity(0.5),
                      child: const Center(
                        child: Text(
                          'CLOSED',
                          style: TextStyle(
                            color:       Colors.white,
                            fontWeight:  FontWeight.w800,
                            fontSize:    18,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 10, left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: restaurant.type == 'home_kitchen'
                            ? AppColors.riderColor
                            : AppColors.sellerColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        restaurant.type == 'home_kitchen'
                            ? '🏠 Home Kitchen'
                            : '🍽️ Restaurant',
                        style: const TextStyle(
                            color:      Colors.white,
                            fontSize:   11,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    style: const TextStyle(
                      fontSize:   15,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurant.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color:    AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Color(0xFFFFB300), size: 16),
                      const SizedBox(width: 3),
                      Text(
                        restaurant.rating == 0
                            ? 'New'
                            : restaurant.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize:   13,
                          fontWeight: FontWeight.w600,
                          color:      AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        ' (${restaurant.totalRatings})',
                        style: const TextStyle(
                            fontSize: 12,
                            color:    AppColors.textSecondary),
                      ),
                      const Spacer(),
                      const Icon(Icons.access_time_rounded,
                          size:  14,
                          color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Text(
                        '${restaurant.deliveryTimeMinutes} min',
                        style: const TextStyle(
                            fontSize: 12,
                            color:    AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'desi':     return AppColors.secondary;
      case 'chinese':  return Colors.red;
      case 'fastfood': return AppColors.accent;
      case 'pizza':    return Colors.deepOrange;
      case 'bbq':      return Colors.brown;
      case 'desserts': return Colors.pink;
      case 'drinks':   return Colors.blue;
      case 'healthy':  return Colors.green;
      default:         return AppColors.primary;
    }
  }

  String _categoryEmoji(String cat) {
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