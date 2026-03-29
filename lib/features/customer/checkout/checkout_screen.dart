import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../services/cart_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _addressCtrl  = TextEditingController();
  final _phoneCtrl    = TextEditingController();

  @override
  void initState() {
    super.initState();
    final auth = Get.find<AuthService>();
    _phoneCtrl.text = auth.currentUser.value?.phone ?? '';
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart   = Get.find<CartService>();
    final auth   = Get.find<AuthService>();
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 16,
                  vertical:   16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Delivery details section
                    _sectionTitle('Delivery Details'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:        Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          // Name (read only)
                          Obx(() => _ReadOnlyField(
                            icon:  Icons.person_outline_rounded,
                            label: 'Name',
                            value: auth.currentUser.value
                                ?.fullName ??
                                '',
                          )),
                          const SizedBox(height: 12),

                          // Phone
                          TextFormField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            validator: (v) => v!.trim().isEmpty
                                ? 'Phone is required'
                                : null,
                            decoration: const InputDecoration(
                              labelText: 'Phone Number',
                              prefixIcon: Icon(
                                  Icons.phone_outlined,
                                  size: 20,
                                  color: AppColors.textSecondary),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Address
                          TextFormField(
                            controller:  _addressCtrl,
                            maxLines:    2,
                            validator:   (v) => v!.trim().isEmpty
                                ? 'Delivery address is required'
                                : null,
                            decoration: const InputDecoration(
                              labelText: 'Delivery Address',
                              prefixIcon: Icon(
                                  Icons.location_on_outlined,
                                  size: 20,
                                  color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Order summary
                    _sectionTitle('Order Summary'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:        Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Obx(() => Column(
                            children: cart.items
                                .map((item) => Padding(
                              padding:
                              const EdgeInsets.only(
                                  bottom: 8),
                              child: Row(
                                children: [
                                  Text(
                                    '${item.quantity}x',
                                    style: const TextStyle(
                                      color: AppColors
                                          .textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(
                                      width: 8),
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style:
                                      const TextStyle(
                                        fontSize:   13,
                                        fontWeight:
                                        FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'PKR ${item.total.toStringAsFixed(0)}',
                                    style:
                                    const TextStyle(
                                      fontSize:   13,
                                      fontWeight:
                                      FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ))
                                .toList(),
                          )),
                          const Divider(height: 20),
                          Obx(() => Column(
                            children: [
                              _SummaryRow(
                                label: 'Subtotal',
                                value:
                                'PKR ${cart.subtotal.toStringAsFixed(0)}',
                              ),
                              const SizedBox(height: 6),
                              const _SummaryRow(
                                label: 'Delivery charge',
                                value: 'PKR 50 (min)',
                              ),
                              const SizedBox(height: 6),
                              _SummaryRow(
                                label: 'Total',
                                value:
                                'PKR ${(cart.subtotal + 50).toStringAsFixed(0)}+',
                                bold:  true,
                              ),
                            ],
                          )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Payment method
                    _sectionTitle('Payment Method'),
                    const SizedBox(height: 12),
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
                              color: AppColors.success
                                  .withOpacity(0.1),
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.money_rounded,
                                color: AppColors.success,
                                size: 24),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cash on Delivery',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize:   14,
                                ),
                              ),
                              Text(
                                'Pay when your order arrives',
                                style: TextStyle(
                                  color:    AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Container(
                            width:  20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary,
                              border: Border.all(
                                  color: AppColors.primary,
                                  width: 2),
                            ),
                            child: const Icon(Icons.check,
                                color: Colors.white, size: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Place order button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              color: Colors.white,
              child: Obx(() => ElevatedButton(
                onPressed: cart.isPlacingOrder.value
                    ? null
                    : () => _placeOrder(cart),
                style: ElevatedButton.styleFrom(
                  minimumSize:
                  const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: cart.isPlacingOrder.value
                    ? const SizedBox(
                  width:  24,
                  height: 24,
                  child:  CircularProgressIndicator(
                    color:       Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                    : const Text(
                  'Place Order',
                  style: TextStyle(
                    fontSize:   16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _placeOrder(CartService cart) async {
    if (!_formKey.currentState!.validate()) return;

    final success = await cart.placeOrder(
      deliveryAddress: _addressCtrl.text,
      phone:           _phoneCtrl.text,
    );

    if (success) {
      Get.offAllNamed(AppRoutes.customerHome);
      Get.snackbar(
        'Order Placed! 🎉',
        'Your order is confirmed. A rider will pick it up soon.',
        backgroundColor: AppColors.success,
        colorText:       Colors.white,
        snackPosition:   SnackPosition.BOTTOM,
        margin:          const EdgeInsets.all(16),
        duration:        const Duration(seconds: 4),
      );
    } else {
      Get.snackbar(
        'Failed',
        'Could not place order. Please try again.',
        backgroundColor: AppColors.error,
        colorText:       Colors.white,
        snackPosition:   SnackPosition.BOTTOM,
        margin:          const EdgeInsets.all(16),
      );
    }
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(
      fontSize:   16,
      fontWeight: FontWeight.w700,
      color:      AppColors.textPrimary,
    ),
  );
}

// ── Read Only Field ───────────────────────────────────────────────────────────
class _ReadOnlyField extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;

  const _ReadOnlyField({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color:        AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color:    AppColors.textPrimary,
            ),
          ),
        ],
      ),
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
            fontWeight:
            bold ? FontWeight.w700 : FontWeight.w400,
            color: bold
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize:   bold ? 15 : 13,
            fontWeight:
            bold ? FontWeight.w800 : FontWeight.w600,
            color: bold
                ? AppColors.primary
                : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}