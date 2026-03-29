import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/menu_item_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/seller_service.dart';

class SellerDashboardScreen extends StatelessWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<SellerService>()) {
      Get.put(SellerService());
    }
    final seller = Get.find<SellerService>();
    final auth   = Get.find<AuthService>();
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(auth, seller),
            Expanded(
              child: Obx(() {
                if (seller.isLoading.value &&
                    !seller.isRestaurantLoaded.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.sellerColor),
                  );
                }
                if (seller.myRestaurant.value == null) {
                  return _buildSetupPrompt(seller);
                }
                return _buildDashboard(seller, auth, isWide);
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(AuthService auth, SellerService seller) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE65100), Color(0xFFFF6F00)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                  'Hello, ${auth.currentUser.value?.fullName.split(' ').first ?? 'Seller'} 👋',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontSize:   18,
                    fontWeight: FontWeight.w700,
                  ),
                )),
                const Text(
                  'Seller Dashboard',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          // Open/Close toggle
          Obx(() {
            if (seller.myRestaurant.value == null) {
              return const SizedBox.shrink();
            }
            final isOpen = seller.myRestaurant.value!.isOpen;
            return GestureDetector(
              onTap: seller.toggleOpenStatus,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isOpen
                      ? Colors.white
                      : Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size:  8,
                      color: isOpen
                          ? AppColors.success
                          : Colors.white70,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isOpen ? 'Open' : 'Closed',
                      style: TextStyle(
                        color: isOpen
                            ? AppColors.textPrimary
                            : Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize:   13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(width: 12),

          // Avatar + profile menu
          GestureDetector(
            onTap: () => _showProfileMenu(auth),
            child: Obx(() {
              final name =
                  auth.currentUser.value?.fullName ?? 'S';
              return CircleAvatar(
                radius:          20,
                backgroundColor: Colors.white.withOpacity(0.25),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'S',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize:   16,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Setup prompt ───────────────────────────────────────────────────────────
  Widget _buildSetupPrompt(SellerService seller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width:  100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.sellerColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.storefront_rounded,
                  size: 52, color: AppColors.sellerColor),
            ),
            const SizedBox(height: 24),
            const Text(
              'Set up your restaurant',
              style: TextStyle(
                fontSize:   22,
                fontWeight: FontWeight.w800,
                color:      AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Register your restaurant or home kitchen\nto start receiving orders',
              textAlign: TextAlign.center,
              style: TextStyle(
                color:    AppColors.textSecondary,
                fontSize: 14,
                height:   1.5,
              ),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width:  double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => _showRegisterSheet(seller),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sellerColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                      fontSize:   16,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Main dashboard ─────────────────────────────────────────────────────────
  Widget _buildDashboard(
      SellerService seller, AuthService auth, bool isWide) {
    return RefreshIndicator(
      color:     AppColors.sellerColor,
      onRefresh: seller.loadMyRestaurant,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 32 : 16,
          vertical:   16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Restaurant info card
            _buildRestaurantCard(seller),
            const SizedBox(height: 16),

            // Open/close status banner
            _buildStatusBanner(seller),
            const SizedBox(height: 20),

            // Stats row
            _buildStatsRow(seller),
            const SizedBox(height: 24),

            // Menu header
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Menu Items',
                  style: TextStyle(
                    fontSize:   18,
                    fontWeight: FontWeight.w700,
                    color:      AppColors.textPrimary,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showAddItemSheet(seller),
                  icon: const Icon(Icons.add,
                      color: AppColors.sellerColor, size: 18),
                  label: const Text(
                    'Add Item',
                    style:
                    TextStyle(color: AppColors.sellerColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildMenuList(seller),
          ],
        ),
      ),
    );
  }

  // ── Status banner ──────────────────────────────────────────────────────────
  Widget _buildStatusBanner(SellerService seller) {
    return Obx(() {
      final isOpen =
          seller.myRestaurant.value?.isOpen ?? false;
      return GestureDetector(
        onTap: seller.toggleOpenStatus,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width:    double.infinity,
          padding:  const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: (isOpen
                ? AppColors.success
                : AppColors.error)
                .withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: (isOpen
                  ? AppColors.success
                  : AppColors.error)
                  .withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                isOpen
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: isOpen
                    ? AppColors.success
                    : AppColors.error,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isOpen
                      ? 'Your restaurant is open — customers can order'
                      : 'Tap to open your restaurant for orders',
                  style: TextStyle(
                    color: isOpen
                        ? AppColors.success
                        : AppColors.error,
                    fontSize:   13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (isOpen
                      ? AppColors.success
                      : AppColors.error)
                      .withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isOpen ? 'Close' : 'Open Now',
                  style: TextStyle(
                    color: isOpen
                        ? AppColors.success
                        : AppColors.error,
                    fontWeight: FontWeight.w700,
                    fontSize:   12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ── Restaurant card ────────────────────────────────────────────────────────
  Widget _buildRestaurantCard(SellerService seller) {
    final r = seller.myRestaurant.value!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset:     const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width:  60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.sellerColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                r.type == 'home_kitchen' ? '🏠' : '🍽️',
                style: const TextStyle(fontSize: 28),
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
                    fontSize:   16,
                    fontWeight: FontWeight.w700,
                    color:      AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  r.address,
                  style: const TextStyle(
                    fontSize: 13,
                    color:    AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _badge(r.category.toUpperCase(),
                        AppColors.sellerColor),
                    const SizedBox(width: 6),
                    _badge(
                      r.type == 'home_kitchen'
                          ? 'HOME KITCHEN'
                          : 'RESTAURANT',
                      AppColors.info,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color:      color,
          fontSize:   10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Stats ──────────────────────────────────────────────────────────────────
  Widget _buildStatsRow(SellerService seller) {
    return Obx(() => Row(
      children: [
        _StatCard(
          label: 'Menu Items',
          value: '${seller.menuItems.length}',
          icon:  Icons.restaurant_menu_rounded,
          color: AppColors.sellerColor,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Available',
          value: '${seller.menuItems.where((i) => i.isAvailable).length}',
          icon:  Icons.check_circle_outline_rounded,
          color: AppColors.success,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Rating',
          value: seller.myRestaurant.value?.rating == 0
              ? 'New'
              : seller.myRestaurant.value!.rating
              .toStringAsFixed(1),
          icon:  Icons.star_rounded,
          color: AppColors.accent,
        ),
      ],
    ));
  }

  // ── Menu list ──────────────────────────────────────────────────────────────
  Widget _buildMenuList(SellerService seller) {
    return Obx(() {
      if (seller.menuItems.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color:        Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(Icons.no_food_outlined,
                  size: 48, color: Colors.grey[300]),
              const SizedBox(height: 12),
              const Text(
                'No menu items yet',
                style: TextStyle(
                    color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () =>
                    _showAddItemSheet(seller),
                child: const Text(
                  'Add your first item',
                  style: TextStyle(
                      color: AppColors.sellerColor),
                ),
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics:    const NeverScrollableScrollPhysics(),
        itemCount:  seller.menuItems.length,
        separatorBuilder: (_, __) =>
        const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final item = seller.menuItems[i];
          return _MenuItemTile(
            item:     item,
            onToggle: () =>
                seller.toggleItemAvailability(item),
            onDelete: () => seller.deleteMenuItem(item),
          );
        },
      );
    });
  }

  // ── Register restaurant sheet ──────────────────────────────────────────────
  void _showRegisterSheet(SellerService seller) {
    final nameCtrl    = TextEditingController();
    final descCtrl    = TextEditingController();
    final addressCtrl = TextEditingController();
    final phoneCtrl   = TextEditingController();
    final timeCtrl    = TextEditingController(text: '30');
    final formKey     = GlobalKey<FormState>();
    String selCategory = 'desi';
    String selType     = 'restaurant';

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.only(
            left:   24,
            right:  24,
            top:    24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize:       MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width:  40,
                      height: 4,
                      decoration: BoxDecoration(
                        color:        Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Register Restaurant',
                    style: TextStyle(
                        fontSize:   20,
                        fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),

                  // Type selector
                  const Text('Type',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize:   13)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _TypeChip(
                        label:    '🍽️ Restaurant',
                        value:    'restaurant',
                        selected: selType,
                        onTap: (v) =>
                            setState(() => selType = v),
                      ),
                      const SizedBox(width: 10),
                      _TypeChip(
                        label:    '🏠 Home Kitchen',
                        value:    'home_kitchen',
                        selected: selType,
                        onTap: (v) =>
                            setState(() => selType = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Category selector
                  const Text('Food Category',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize:   13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing:    8,
                    runSpacing: 8,
                    children: [
                      'desi', 'chinese', 'fastfood',
                      'pizza', 'bbq', 'desserts',
                      'drinks', 'healthy',
                    ].map((cat) => _TypeChip(
                      label: cat[0].toUpperCase() +
                          cat.substring(1),
                      value:    cat,
                      selected: selCategory,
                      onTap: (v) => setState(
                              () => selCategory = v),
                    )).toList(),
                  ),
                  const SizedBox(height: 16),

                  _FormField(
                    ctrl:  nameCtrl,
                    label: 'Restaurant Name',
                    icon:  Icons.storefront_rounded,
                  ),
                  const SizedBox(height: 12),
                  _FormField(
                    ctrl:     descCtrl,
                    label:    'Description',
                    icon:     Icons.description_outlined,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  _FormField(
                    ctrl:  addressCtrl,
                    label: 'Address',
                    icon:  Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 12),
                  _FormField(
                    ctrl:         phoneCtrl,
                    label:        'Phone Number',
                    icon:         Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  _FormField(
                    ctrl:         timeCtrl,
                    label:        'Avg Delivery Time (min)',
                    icon:         Icons.access_time_rounded,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 24),

                  Obx(() => SizedBox(
                    width:  double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: seller.isLoading.value
                          ? null
                          : () async {
                        if (!formKey.currentState!
                            .validate()) return;
                        final ok = await seller
                            .registerRestaurant(
                          name:        nameCtrl.text,
                          description: descCtrl.text,
                          category:    selCategory,
                          type:        selType,
                          address:     addressCtrl.text,
                          phone:       phoneCtrl.text,
                          deliveryTimeMinutes:
                          int.tryParse(
                              timeCtrl.text) ??
                              30,
                        );
                        if (ok) {
                          Get.back();
                          Get.snackbar(
                            'Success! 🎉',
                            'Restaurant registered',
                            backgroundColor:
                            AppColors.success,
                            colorText: Colors.white,
                            snackPosition:
                            SnackPosition.BOTTOM,
                            margin: const EdgeInsets
                                .all(16),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        AppColors.sellerColor,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                      ),
                      child: seller.isLoading.value
                          ? const SizedBox(
                        width:  24,
                        height: 24,
                        child:
                        CircularProgressIndicator(
                          color:       Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                          : const Text(
                        'Register Restaurant',
                        style: TextStyle(
                          fontSize:   16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // ── Add menu item sheet ────────────────────────────────────────────────────
  void _showAddItemSheet(SellerService seller) {
    final nameCtrl        = TextEditingController();
    final descCtrl        = TextEditingController();
    final priceCtrl       = TextEditingController();
    final customPortCtrl  = TextEditingController();
    final formKey         = GlobalKey<FormState>();
    String selCategory    = 'main';
    String selPortion     = '1 Plate';
    bool   isCustomPort   = false;
    String selectedEmoji  = '🍽️';

    final List<String> foodEmojis = [
      '🍛', '🍜', '🍔', '🍕', '🥩',
      '🍰', '🥤', '🥗', '🍱', '🌮',
      '🍝', '🥘', '🫕', '🍲', '🥗',
    ];

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.only(
            left:   24,
            right:  24,
            top:    24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize:       MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width:  40,
                      height: 4,
                      decoration: BoxDecoration(
                        color:        Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Add Menu Item',
                    style: TextStyle(
                        fontSize:   20,
                        fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),

                  // Emoji picker
                  const Text('Food Icon',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize:   13)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 56,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount:       foodEmojis.length,
                      itemBuilder:     (_, i) {
                        final emoji  = foodEmojis[i];
                        final picked = selectedEmoji == emoji;
                        return GestureDetector(
                          onTap: () => setState(
                                  () => selectedEmoji = emoji),
                          child: AnimatedContainer(
                            duration: const Duration(
                                milliseconds: 200),
                            margin: const EdgeInsets.only(
                                right: 8),
                            width:  48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: picked
                                  ? AppColors.sellerColor
                                  .withOpacity(0.15)
                                  : AppColors.cardBg,
                              borderRadius:
                              BorderRadius.circular(12),
                              border: Border.all(
                                color: picked
                                    ? AppColors.sellerColor
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                emoji,
                                style: const TextStyle(
                                    fontSize: 24),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Item category
                  const Text('Category',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize:   13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing:    8,
                    runSpacing: 8,
                    children: [
                      'starter', 'main', 'rice',
                      'bread',   'dessert', 'drink',
                    ].map((cat) => _TypeChip(
                      label: cat[0].toUpperCase() +
                          cat.substring(1),
                      value:    cat,
                      selected: selCategory,
                      onTap: (v) => setState(
                              () => selCategory = v),
                    )).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Portion size
                  const Text('Portion Size',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize:   13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing:    8,
                    runSpacing: 8,
                    children: [
                      '1 Plate', 'Half Plate',
                      'Full Kg', 'Half Kg',
                      '250g',    '1 Piece',
                      '1 Litre', 'Custom',
                    ].map((p) => GestureDetector(
                      onTap: () => setState(() {
                        selPortion   = p;
                        isCustomPort = p == 'Custom';
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(
                            milliseconds: 200),
                        padding:
                        const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical:   8),
                        decoration: BoxDecoration(
                          color: selPortion == p
                              ? AppColors.sellerColor
                              : AppColors.cardBg,
                          borderRadius:
                          BorderRadius.circular(20),
                        ),
                        child: Text(
                          p,
                          style: TextStyle(
                            color: selPortion == p
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontSize:   13,
                            fontWeight: selPortion == p
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    )).toList(),
                  ),

                  // Custom portion input
                  if (isCustomPort) ...[
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: customPortCtrl,
                      onChanged:  (v) => selPortion = v,
                      decoration: const InputDecoration(
                        labelText: 'Enter custom portion',
                        prefixIcon: Icon(
                            Icons.straighten_rounded,
                            size:  20,
                            color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  _FormField(
                    ctrl:  nameCtrl,
                    label: 'Item Name',
                    icon:  Icons.fastfood_rounded,
                  ),
                  const SizedBox(height: 12),
                  _FormField(
                    ctrl:     descCtrl,
                    label:    'Description',
                    icon:     Icons.description_outlined,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  _FormField(
                    ctrl:         priceCtrl,
                    label:        'Price (PKR)',
                    icon:         Icons.attach_money_rounded,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 24),

                  Obx(() => SizedBox(
                    width:  double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: seller.isLoading.value
                          ? null
                          : () async {
                        if (!formKey.currentState!
                            .validate()) return;
                        final finalPortion =
                        isCustomPort &&
                            customPortCtrl
                                .text
                                .isNotEmpty
                            ? customPortCtrl.text
                            : selPortion;
                        final ok =
                        await seller.addMenuItem(
                          name:        nameCtrl.text,
                          description: descCtrl.text,
                          category:    selCategory,
                          price: double.tryParse(
                              priceCtrl.text) ??
                              0,
                          portionSize: finalPortion,
                          imageUrl:    selectedEmoji,
                        );
                        if (ok) {
                          Get.back();
                          Get.snackbar(
                            'Item Added ✅',
                            '${nameCtrl.text} added',
                            backgroundColor:
                            AppColors.success,
                            colorText: Colors.white,
                            snackPosition:
                            SnackPosition.BOTTOM,
                            margin: const EdgeInsets
                                .all(16),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        AppColors.sellerColor,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                      ),
                      child: seller.isLoading.value
                          ? const SizedBox(
                        width:  24,
                        height: 24,
                        child:
                        CircularProgressIndicator(
                          color:       Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                          : const Text(
                        'Add to Menu',
                        style: TextStyle(
                          fontSize:   16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // ── Profile menu ───────────────────────────────────────────────────────────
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

// ── Stat Card ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String   label;
  final String   value;
  final IconData icon;
  final Color    color;

  const _StatCard({
    required this.label,
    required this.value,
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
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize:   20,
                fontWeight: FontWeight.w800,
                color:      color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color:    AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Menu Item Tile ────────────────────────────────────────────────────────────
class _MenuItemTile extends StatelessWidget {
  final MenuItemModel item;
  final VoidCallback  onToggle;
  final VoidCallback  onDelete;

  const _MenuItemTile({
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Row(
        children: [
          Container(
            width:  52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.sellerColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                item.imageUrl ?? '🍽️',
                style: const TextStyle(fontSize: 26),
              ),
            ),
          ),
          const SizedBox(width: 12),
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
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      'PKR ${item.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize:   13,
                        color:      AppColors.sellerColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.info.withOpacity(0.1),
                        borderRadius:
                        BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.portionSize,
                        style: const TextStyle(
                          fontSize:   10,
                          color:      AppColors.info,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: item.isAvailable
                    ? AppColors.success.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.isAvailable ? 'Available' : 'Off',
                style: TextStyle(
                  color: item.isAvailable
                      ? AppColors.success
                      : AppColors.textSecondary,
                  fontSize:   12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size:  18),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Type Chip ─────────────────────────────────────────────────────────────────
class _TypeChip extends StatelessWidget {
  final String               label;
  final String               value;
  final String               selected;
  final void Function(String) onTap;

  const _TypeChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selected == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.sellerColor
              : AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : AppColors.textPrimary,
            fontSize:   13,
            fontWeight: isSelected
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ── Form Field ────────────────────────────────────────────────────────────────
class _FormField extends StatelessWidget {
  final TextEditingController ctrl;
  final String                label;
  final IconData              icon;
  final int                   maxLines;
  final TextInputType         keyboardType;

  const _FormField({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.maxLines     = 1,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller:   ctrl,
      maxLines:     maxLines,
      keyboardType: keyboardType,
      validator: (v) => v == null || v.trim().isEmpty
          ? '$label is required'
          : null,
      decoration: InputDecoration(
        labelText:  label,
        prefixIcon: Icon(icon,
            size: 20, color: AppColors.textSecondary),
      ),
    );
  }
}