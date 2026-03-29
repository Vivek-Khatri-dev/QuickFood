import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../models/menu_item_model.dart';
import '../../../services/cart_service.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart   = Get.find<CartService>();
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Your Cart'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white, size: 18),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (cart.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_bag_outlined,
                    size: 80, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text(
                  'Your cart is empty',
                  style: TextStyle(
                    fontSize:   18,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Add items from a restaurant to get started',
                  style: TextStyle(
                      color: AppColors.textLight, fontSize: 13),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text('Browse Restaurants'),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 16,
                  vertical:   16,
                ),
                children: [
                  // Restaurant name
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:        Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.storefront_rounded,
                            color: AppColors.primary, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            cart.restaurant.value?.name ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize:   15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Cart items
                  ...cart.items.map((item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:        Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize:   14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'PKR ${item.price.toStringAsFixed(0)} each',
                                style: const TextStyle(
                                  color:    AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Quantity controls
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () =>
                                  cart.removeItem(_toMenuItem(item)),
                              child: Container(
                                padding:
                                const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.cardBg,
                                  borderRadius:
                                  BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.remove,
                                    size: 16),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12),
                              child: Text(
                                '${item.quantity}',
                                style: const TextStyle(
                                  fontSize:   16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () =>
                                  cart.addItem(_toMenuItem(item)),
                              child: Container(
                                padding:
                                const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius:
                                  BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.add,
                                    size:  16,
                                    color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'PKR ${item.total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize:   14,
                            color:      AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  )),

                  const SizedBox(height: 16),

                  // Price summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:        Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: 'Subtotal',
                          value:
                          'PKR ${cart.subtotal.toStringAsFixed(0)}',
                        ),
                        const SizedBox(height: 8),
                        const _SummaryRow(
                          label: 'Delivery charge',
                          value: 'PKR 50+',
                        ),
                        const Padding(
                          padding:
                          EdgeInsets.symmetric(vertical: 10),
                          child: Divider(),
                        ),
                        _SummaryRow(
                          label: 'Total (est.)',
                          value:
                          'PKR ${(cart.subtotal + 50).toStringAsFixed(0)}+',
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Checkout button
            Container(
              padding:
              const EdgeInsets.fromLTRB(16, 12, 16, 24),
              color: Colors.white,
              child: ElevatedButton(
                onPressed: () => Get.toNamed(AppRoutes.checkout),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Proceed to Checkout',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // Convert CartItem → MenuItemModel for add/remove operations
  MenuItemModel _toMenuItem(dynamic item) {
    return MenuItemModel(
      id:           item.menuItemId,
      restaurantId: '',
      name:         item.name,
      description:  '',
      category:     '',
      price:        item.price,
      portionSize:  '1 Plate',
      isAvailable:  true,
      createdAt:    DateTime.now(),
    );
  }
}

// ── Summary Row ───────────────────────────────────────────────────────────────
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool   bold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize:   bold ? 15 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            color:      bold
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize:   bold ? 15 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color:      bold
                ? AppColors.primary
                : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}