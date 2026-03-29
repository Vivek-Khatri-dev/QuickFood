import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import '../../../models/restaurant_model.dart';
import '../../../services/auth_service.dart';

class CustomerHomeController extends GetxController {
  final FirebaseDatabase _db  = FirebaseDatabase.instance;
  final AuthService _auth     = Get.find<AuthService>();

  final RxList<RestaurantModel> allRestaurants      = <RestaurantModel>[].obs;
  final RxList<RestaurantModel> filteredRestaurants = <RestaurantModel>[].obs;
  final RxString selectedCategory = 'all'.obs;
  final RxString searchQuery      = ''.obs;
  final RxBool isLoading          = true.obs;

  String get userCity => _auth.currentUser.value?.city ?? '';
  String get userName =>
      _auth.currentUser.value?.fullName.split(' ').first ?? 'there';

  @override
  void onInit() {
    super.onInit();
    fetchRestaurants();
    debounce(
      searchQuery,
          (_) => _applyFilters(),
      time: const Duration(milliseconds: 400),
    );
  }

  Future<void> fetchRestaurants() async {
    try {
      isLoading.value = true;
      final snap = await _db.ref('restaurants').get();

      if (snap.exists && snap.value != null) {
        final data = Map<String, dynamic>.from(snap.value as Map);
        allRestaurants.value = data.entries
            .map((e) => RestaurantModel.fromMap(
          Map<String, dynamic>.from(e.value as Map),
        ))
            .where((r) =>
        r.city.toLowerCase() == userCity.toLowerCase())
            .toList();
      } else {
        allRestaurants.value = [];
      }
    } catch (e) {
      allRestaurants.value = [];
    } finally {
      isLoading.value = false;
      _applyFilters();
    }
  }

  void onCategorySelected(String categoryId) {
    selectedCategory.value = categoryId;
    _applyFilters();
  }

  void onSearch(String query) {
    searchQuery.value = query;
  }

  void _applyFilters() {
    var list = allRestaurants.toList();

    if (selectedCategory.value != 'all') {
      list = list
          .where((r) => r.category == selectedCategory.value)
          .toList();
    }

    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      list = list
          .where((r) =>
      r.name.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q))
          .toList();
    }

    filteredRestaurants.value = list;
  }

  Future<void> refreshRestaurants() async {
    await fetchRestaurants();
  }
}