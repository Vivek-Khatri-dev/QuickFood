import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../core/constants/app_routes.dart';

class AuthService extends GetxController {
  final FirebaseAuth     _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db   = FirebaseDatabase.instance;

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading           = false.obs;

  // Reactive Firebase user — used by RiderService / SellerService
  final Rx<User?> firebaseUser = Rx<User?>(null);
  String? get currentUid => _auth.currentUser?.uid;

  bool _navigatorReady = false;

  @override
  void onInit() {
    super.onInit();

    // Listen immediately so we never miss an emission.
    // Navigation is guarded by _navigatorReady which is set once
    // GetMaterialApp mounts (via markNavigatorReady called from main.dart
    // or via addPostFrameCallback below).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorReady = true;
    });

    _auth.authStateChanges().listen((User? user) async {
      firebaseUser.value = user;
      if (user != null) {
        await _loadUserData(user.uid);
      } else {
        currentUser.value = null;
        // Wait for navigator to be ready before navigating
        if (!_navigatorReady) {
          await Future.delayed(const Duration(milliseconds: 300));
        }
        final current = Get.currentRoute;
        if (current != AppRoutes.login    &&
            current != AppRoutes.register &&
            current != AppRoutes.splash   &&
            current != AppRoutes.onboarding) {
          Get.offAllNamed(AppRoutes.login);
        }
      }
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      // Wait for navigator to be ready if called very early on Android
      if (!_navigatorReady) {
        await Future.delayed(const Duration(milliseconds: 300));
      }
      // On Android, Firebase RTDB .get() can hang if the connection is slow.
      // A 10-second timeout ensures isLoading is always cleared.
      final snap = await _db
          .ref('users/$uid')
          .get()
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Database timeout — check internet connection'),
      );

      if (snap.exists && snap.value != null) {
        final data = Map<String, dynamic>.from(snap.value as Map);
        data['uid'] = uid;
        currentUser.value = UserModel.fromMap(data);
        _navigateByRole(currentUser.value!.role);
      } else {
        // User record missing — sign out and go to login
        await _auth.signOut();
        currentUser.value = null;
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (e) {
      debugPrint('Load user error: $e');
      // Show a helpful message instead of silently hanging
      Get.snackbar(
        'Connection Error',
        'Could not load your profile. Please check your internet and try again.',
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade100,
        colorText:       Colors.orange.shade900,
        duration:        const Duration(seconds: 4),
      );
      await _auth.signOut();
      currentUser.value = null;
      Get.offAllNamed(AppRoutes.login);
    } finally {
      // Always clear loading state so the login button is never stuck
      isLoading.value = false;
    }
  }

  void _navigateByRole(dynamic role) {
    final current = Get.currentRoute;
    final roleStr = (role is Enum) ? role.name : role.toString();
    String target;
    switch (roleStr) {
      case 'seller':
        target = AppRoutes.sellerDash;
        break;
      case 'rider':
        target = AppRoutes.riderDash;
        break;
      default:
        target = AppRoutes.customerHome;
    }
    if (current != target) {
      Get.offAllNamed(target);
    }
  }

  // ── Login ──────────────────────────────────────────────────────────────────
  Future<void> login(String email, String password) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await _auth.signInWithEmailAndPassword(
        email:    email.trim(),
        password: password.trim(),
      );
      // On success, authStateChanges fires → _loadUserData → _navigateByRole.
      // isLoading is cleared inside _loadUserData's finally block.
    } on FirebaseAuthException catch (e) {
      isLoading.value = false; // clear immediately on auth error
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'No account found with this email.';
          break;
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect password. Please try again.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;
        case 'network-request-failed':
          message = 'No internet connection.';
          break;
        default:
          message = e.message ?? 'Login failed. Please try again.';
      }
      Get.snackbar(
        'Login Failed', message,
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText:       Colors.red.shade900,
        duration:        const Duration(seconds: 4),
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error', 'Something went wrong. Please try again.',
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText:       Colors.red.shade900,
      );
    }
  }

  // ── Register ───────────────────────────────────────────────────────────────
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String city,
    required String country,
    required String role,
  }) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email:    email.trim(),
        password: password.trim(),
      );

      final user = UserModel(
        uid:             credential.user!.uid,
        fullName:        fullName.trim(),
        email:           email.trim(),
        phone:           phone.trim(),
        city:            city.trim().toLowerCase(),
        country:         country.trim().toLowerCase(),
        role:            UserRole.values.firstWhere(
              (r) => r.name == role,
          orElse: () => UserRole.customer,
        ),
        profileImageUrl: '',
        isVerified:      false,
        createdAt:       DateTime.now(),
      );

      await _db.ref('users/${credential.user!.uid}').set(user.toMap());
      currentUser.value = user;
      // authStateChanges will fire and call _loadUserData which clears isLoading

    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = 'An account already exists with this email.';
          break;
        case 'weak-password':
          message = 'Password must be at least 6 characters.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'network-request-failed':
          message = 'No internet connection.';
          break;
        default:
          message = e.message ?? 'Registration failed.';
      }
      Get.snackbar(
        'Registration Failed', message,
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText:       Colors.red.shade900,
        duration:        const Duration(seconds: 4),
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error', 'Something went wrong. Please try again.',
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText:       Colors.red.shade900,
      );
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      if (Get.isRegistered<dynamic>(tag: 'cart')) {
        try {
          Get.find<dynamic>(tag: 'cart')?.clearCart?.call();
        } catch (_) {}
      }
      currentUser.value  = null;
      firebaseUser.value = null;
      await _auth.signOut();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      debugPrint('Logout error: $e');
      Get.offAllNamed(AppRoutes.login);
    }
  }

  bool get isLoggedIn => _auth.currentUser != null;
}