import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey       = GlobalKey<FormState>();
  final _nameCtrl      = TextEditingController();
  final _emailCtrl     = TextEditingController();
  final _passwordCtrl  = TextEditingController();
  final _phoneCtrl     = TextEditingController();
  final _cityCtrl      = TextEditingController();
  final _countryCtrl   = TextEditingController();
  bool  _obscure       = true;

  // Role as plain String — no enum
  String _selectedRole = 'customer';

  late final AuthService _auth;

  @override
  void initState() {
    super.initState();
    _auth = Get.find<AuthService>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _auth.isLoading.value = false;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _auth.register(
      fullName: _nameCtrl.text,
      email:    _emailCtrl.text,
      password: _passwordCtrl.text,
      phone:    _phoneCtrl.text,
      city:     _cityCtrl.text,
      country:  _countryCtrl.text,
      role:     _selectedRole,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation:       0,
        leading: IconButton(
          icon:     const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize:   28,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Fill in your details to get started',
                  style: TextStyle(
                    fontSize: 15,
                    color:    AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),

                // Role selector
                const Text(
                  'I am a...',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize:   14,
                    color:      AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _RoleChip(
                      label:      'Customer',
                      icon:       Icons.person_rounded,
                      value:      'customer',
                      selected:   _selectedRole == 'customer',
                      onTap:      () => setState(
                              () => _selectedRole = 'customer'),
                    ),
                    const SizedBox(width: 8),
                    _RoleChip(
                      label:      'Seller',
                      icon:       Icons.store_rounded,
                      value:      'seller',
                      selected:   _selectedRole == 'seller',
                      onTap:      () => setState(
                              () => _selectedRole = 'seller'),
                    ),
                    const SizedBox(width: 8),
                    _RoleChip(
                      label:      'Rider',
                      icon:       Icons.delivery_dining_rounded,
                      value:      'rider',
                      selected:   _selectedRole == 'rider',
                      onTap:      () => setState(
                              () => _selectedRole = 'rider'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Full Name
                _buildField(
                  controller:  _nameCtrl,
                  label:       'Full Name',
                  icon:        Icons.person_outline,
                  action:      TextInputAction.next,
                  validator:   (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter your name'
                      : null,
                ),
                const SizedBox(height: 16),

                // Email
                _buildField(
                  controller:  _emailCtrl,
                  label:       'Email',
                  icon:        Icons.email_outlined,
                  type:        TextInputType.emailAddress,
                  action:      TextInputAction.next,
                  validator:   (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!GetUtils.isEmail(v.trim())) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller:     _passwordCtrl,
                  obscureText:    _obscure,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText:  'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    filled:    true,
                    fillColor: Colors.white,
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (v.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Phone
                _buildField(
                  controller: _phoneCtrl,
                  label:      'Phone Number',
                  icon:       Icons.phone_outlined,
                  type:       TextInputType.phone,
                  action:     TextInputAction.next,
                  validator:  (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter your phone number'
                      : null,
                ),
                const SizedBox(height: 16),

                // City
                _buildField(
                  controller: _cityCtrl,
                  label:      'City',
                  icon:       Icons.location_city_outlined,
                  action:     TextInputAction.next,
                  validator:  (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter your city'
                      : null,
                ),
                const SizedBox(height: 16),

                // Country
                _buildField(
                  controller: _countryCtrl,
                  label:      'Country',
                  icon:       Icons.flag_outlined,
                  action:     TextInputAction.done,
                  onSubmit:   (_) => _submit(),
                  validator:  (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter your country'
                      : null,
                ),
                const SizedBox(height: 32),

                // Register Button
                Obx(() => SizedBox(
                  width:  double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _auth.isLoading.value
                        ? null
                        : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                    ),
                    child: _auth.isLoading.value
                        ? const SizedBox(
                      width:  22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color:       Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : const Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize:   16,
                        fontWeight: FontWeight.w700,
                        color:      Colors.white,
                      ),
                    ),
                  ),
                )),
                const SizedBox(height: 24),

                Center(
                  child: GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.login),
                    child: RichText(
                      text: const TextSpan(
                        text: 'Already have an account? ',
                        style: TextStyle(
                            color: AppColors.textSecondary),
                        children: [
                          TextSpan(
                            text: 'Login',
                            style: TextStyle(
                              color:      AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String                label,
    required IconData              icon,
    TextInputType                  type   = TextInputType.text,
    TextInputAction                action = TextInputAction.next,
    String? Function(String?)?     validator,
    void Function(String)?         onSubmit,
  }) {
    return TextFormField(
      controller:      controller,
      keyboardType:    type,
      textInputAction: action,
      onFieldSubmitted: onSubmit,
      decoration: InputDecoration(
        labelText:  label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12)),
        filled:    true,
        fillColor: Colors.white,
      ),
      validator: validator,
    );
  }
}

// ── Role Chip ─────────────────────────────────────────────────────────────────
class _RoleChip extends StatelessWidget {
  final String   label;
  final IconData icon;
  final String   value;
  final bool     selected;
  final VoidCallback onTap;

  const _RoleChip({
    required this.label,
    required this.icon,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
              vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : Colors.grey.shade300,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected
                    ? Colors.white
                    : AppColors.textSecondary,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize:   12,
                  fontWeight: FontWeight.w600,
                  color:      selected
                      ? Colors.white
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}