import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _scaleCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnim = CurvedAnimation(
      parent: _scaleCtrl,
      curve:  Curves.elasticOut,
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeCtrl,
      curve:  Curves.easeIn,
    );

    _scaleCtrl.forward();
    Future.delayed(
      const Duration(milliseconds: 300),
          () => _fadeCtrl.forward(),
    );

    // Navigate after 2.5 seconds
    Future.delayed(
      const Duration(milliseconds: 2500),
      _navigate,
    );
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      Get.offAllNamed(AppRoutes.onboarding);
      return;
    }

    // User is logged in — load their role and redirect
    try {
      final snap = await FirebaseDatabase.instance
          .ref('users/${firebaseUser.uid}')
          .get();

      if (snap.exists && snap.value != null) {
        final data = Map<String, dynamic>.from(snap.value as Map);
        final user = UserModel.fromMap(data);

        // Update AuthService
        Get.find<AuthService>().currentUser.value = user;

        switch (user.role) {
          case UserRole.customer:
            Get.offAllNamed(AppRoutes.customerHome);
            break;
          case UserRole.seller:
            Get.offAllNamed(AppRoutes.sellerDash);
            break;
          case UserRole.rider:
            Get.offAllNamed(AppRoutes.riderDash);
            break;
        }
      } else {
        Get.offAllNamed(AppRoutes.onboarding);
      }
    } catch (e) {
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width:  double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin:  Alignment.topLeft,
            end:    Alignment.bottomRight,
            colors: [
              Color(0xFFB71C1C),
              Color(0xFFE53935),
              Color(0xFFFF6F00),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            ScaleTransition(
              scale: _scaleAnim,
              child: Container(
                width:  100,
                height: 100,
                decoration: BoxDecoration(
                  color:        Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color:      Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      offset:     const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.fastfood_rounded,
                  size:  52,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // App name
            FadeTransition(
              opacity: _fadeAnim,
              child: const Column(
                children: [
                  Text(
                    'QuickFood',
                    style: TextStyle(
                      color:      Colors.white,
                      fontSize:   36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Food at your doorstep',
                    style: TextStyle(
                      color:    Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 80),

            // Loading indicator
            FadeTransition(
              opacity: _fadeAnim,
              child: SizedBox(
                width:  32,
                height: 32,
                child:  CircularProgressIndicator(
                  color:       Colors.white.withOpacity(0.7),
                  strokeWidth: 2.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}